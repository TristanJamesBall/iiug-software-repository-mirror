#!/usr/bin/ksh
# partition-list.sh - list of partitions, table names and, when appro-
#                     priate, index names.
#
# This script is was written as a preliminary function to be used by
# partitions.sh and who-locks.sh to simplify their logic.
#
# ********************* IMPORTANT NOTE ******************************
# This script accesses the system catalogs of each database in the
# server. If the user running the script does have connect privelege on
# any database, that database will be skipped in the output.  An
# attempt at a work-around was to:
#  o chown informix:infomrix ptlist.sh # Set the script ownership to
#                                      # informix:informix
#  o chmod ug+s ptlist.sh              # Set the SET-UID/GID flags
#
# This does not help.  For now, deal with it or run the script while
# logged in as (or SU'd to) user informix.
# *******************************************************************
#

# Function: dblist() - Output a list of all database in the
#           current Informix server instance
#
dblist()
{
  std_err=/dev/null
  dbaccess sysmaster - 2>${std_err} <<%% | sed -e '/^$/d'
  output to pipe "cat" without headings
  select name from sysdatabases order by 1;
%%
}

# Function: is_logging() - Tell me if a datbase is set for logging
# Parameter:
#   - The name of a database
# Returns:
#   - 0 (true)  if named database has logging,
#   - 1 (false) if database has no logging
#   - 2 (ENOEXIST) if database does not exist
#
is_logging()
{
  dbparam_name=${1:-"no_param"} # (In case parameter was omitted)

  # Note: The sed commands in the following pipeline are to eliminate
  #       blanks and empty lines.
  #
  lstatus=$(
  dbaccess sysmaster - 2>/dev/null <<%% | sed -e s/' '*// -e /^$/d 
  output to pipe "cat" without headings
  select is_logging
    from sysdatabases
   where name = "$dbparam_name";
%%
  )
# echo "lstatus($dbparam_name)" = "<$lstatus>"
  case "$lstatus" in
    1) rval=0 ;;    # Status 1 (yes) => shell-truth value of 0 (True)
    0) rval=1 ;;    # Status 0 (no)  => shell-truth value of 1 (False)
    *) rval=2 ;;    # Only error assumed: database does not exist
  esac

  return $rval      # Not echo; return value as an exit status
}
#
# Main execution starts here.
# Scheme: Build a set of queries, one query for each database, that
# lists all partitions in the database.  Then run one more for temp
# tables, which appear only in sysmaster.  Note that within each
# database, a union is also required because the partition number of
# fragmented table appears in sysfragments, not in systables.
#
# These flag masks indicate something is a temp or hash table
#
SYSTEMP=\'0x20\'
USRTEMP=\'0x40\'
HASHTEMP=\'0x80\'

# The environment variable BOGUS_TABID might have been defined &
# exported before this script mwas called. Try to use it but be
# prepared in case it has not been exported.
#
temp_tabid=${BOGUS_TABID:=2147483646}   # Bogus tabid for temp tables

# Set up some file names to use for output at various stages.
#
Q_Out=/tmp/QO.$$.out
Q_Template=/tmp/QT.$$.sql   # Name of template file to build queries
U_Total=/tmp/UT.$$.unl      # Combine unl files here
>${U_Total}                 # Create that total-unload file

ISOLATION="set isolation to dirty read;" # (If I may use this clause)

# Now, for which databases do I hunt up information?
#
if [ $# -eq 0 ]             # If caller supplied no parameters
then
  DBLIST=$(dblist)          # Get partitions info on all databases
else                        # If caller told me which databases
  DBLIST="$*"               # then hunt up only those
fi

# Create a template SQL script file to be used for each database
# that I will search.
#
cat >$Q_Template <<%%
%ISO
unload to %UNL
select "%DB" database,      -- Name of database as a constant
       tabname,
       tabid,               -- Include this to identify catalogs
       partnum,             -- Partition number - no hex now
       "S" ft,              -- Fragment type is *S*ingle table
       "(NA)" index         -- No index name in table partition
  from %DB:systables
 where partnum != 0         -- Avoid views, synonyms, bogus tables
union
select "%DB" database,      -- For fragmented tables
       tabname,
       t.tabid,             -- Include this to identify catalogs
       partn,               -- Fragmented table: Partition num is here
       fragtype ft,         -- Fragment type
       indexname index      -- Here the index name may be relevant
  from %DB:systables t, %DB:sysfragments f
 where t.tabid = f.tabid
;
%%
#
# Note 1: In the dbaccess command below (in the FOR loop) I need to go
# into each database itself. I cannot connect to sysmaster and access
# the catalogs of all other databases for a cute reason: Those databases
# may not have the same logging mode as sysmaster. It is [currently]
# an Informix restricttion that if I am connected to a logged database,
# I cannot query an unlogged database. (Error -568: Cannot reference an
# external database without logging.)
#
# Note 2: Whether or not to have dbaccess echo back the sql commands as
# it executes them: By using the variable DASH_E, I can decide whether
# or not to echo them.  Is you can see from the setting of DASH_E, I
# have opted to echo.
#
DASH_E="-e"                 # dbaccess -e option to echo SQL
#DASH_E=""                  # If SQL-echo is not desired
for dbname in $DBLIST
do
  if is_logging $dbname     # If the database has logging
  then
    ISOLATION_CLAUSE="$ISOLATION"
  else                      # No logging on this database
    ISOLATION_CLAUSE="--${ISOLATION}"   # Avoid "no transactions" error
  fi
  U_Plop=/tmp/UNL-${dbname}.$$.unl  # Unload-file for database query
  >${U_Plop}                # Make sure UNL file exists for rm command
  echo Database: ${dbname} >>$Q_Out
  sed -e s@%DB@${dbname}@g  \
      -e s@%UNL@${U_Plop}@g \
      -e s@%ISO@"${ISOLATION_CLAUSE}"@  ${Q_Template} |
  dbaccess $DASH_E $dbname - >>$Q_Out 2>&1  # (Debugging version has -e)
  cat $U_Plop >>$U_Total    # Combine UNL files
  rm $U_Plop                # Remove single-table UNL file
done
#
# The above queries have handled all tables listed in someone's system
# catalog. The job is not complete because temp tables do not appear
# there; their info can be found only in the SMI tables.  The following
# query fills that gap.
#
U_Plop=/tmp/UNL-temps.$$.unl        # Unload file for temps query
>$U_Plop                            # Make sure it exists for remove
echo Database: \(temps\) >>$Q_Out

# I have included tabid is only to locate catalogs by a tabid < 100.
# Create a bogus tabid for all temp tables to avoid mistaking a temp
# table for a catalog
#
dbaccess $DASH_E sysmaster <<%% >>$Q_Out  2>&1
set isolation to dirty read;
unload to $U_Plop
select tn.dbsname,
       tn.tabname,
       $temp_tabid tabid,   -- Bogus tabid for temp tables
       tn.partnum,
       "t" ft,              -- Temp table fragment type
       "(temp)" index       -- No index fragments for temp tables
  from sysmaster:systabnames tn,
       sysmaster:systabinfo  ti
 where tn.partnum = ti.ti_partnum
   and  (   (sysmaster:bitval(ti_flags,$SYSTEMP)  = 1)
         or (sysmaster:bitval(ti_flags,$USRTEMP)  = 1)
         or (sysmaster:bitval(ti_flags,$HASHTEMP) = 1)
        )
%%
cat $U_Plop >>$U_Total      # Combine with other UNL output
rm $U_Plop                  # Get rid of this as part of unl build

cat $U_Total                # The main output of this program

# Now clean up after ourselves
#
rm $Q_Template
rm $U_Total
grep -q [0-9]: $Q_Out       # Just find IF there was an error message
all_ok=$?                   # Grab copy of the exit code
if [ $all_ok -eq 0 ]        # If an error message appears in the file
then                        # display the entire error file
  echo 1>&2 Warning: Database access errors detected
  cat $Q_Out 1>&2
fi
rm $Q_Out
