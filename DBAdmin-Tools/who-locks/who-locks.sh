#!/usr/bin/ksh
# who-locks.sh - Determine who has locked what rows in which tables
#
# Author: Jacob Salomon
#         JakeSalomon@yahoo.com
# Version: 2.1
# Change History:
# o Release 2.1:  2014-05-06
#   - Invoke fragment-list.sh instead of pertition-list.sh in order to
#     display the fully qualified table name: database:owner.table.
#     (partitions.sh does not display owner names.)
#   - Pipe to beautify-unl.pl instead of beautify-unl.sh for my neat
#     output
#   - Became aware of differences between Solaris/SunOS and other Unix
#     flavors in regard to options for grep.  Substituted variable GREP
#     for grep invocation.
# o Release 2.0: Added parameter handling capability
# --------------------------------------------------------------------
# Parameter:
# - See the usage() section
#
# Outputs to stdout.
#

# Some quickie settings
YES=0
NO=1
program=$(basename $0)
if [[ $(uname) = "SunOS" ]]
then
  GREP=/usr/xpg4/bin/grep   # Default /usr/bin/grep lacks option I use
else
  GREP=grep
fi
DASH_E=""           # Do not echo SQL statements run by dbaccess
#DASH_E="-e"         # To debug this script by echoing SQL statements,
#                   # uncomment the above line

#====================================================================
DBG_FILE=/dev/null
#DBG_FILE=/tmp/$0.$$.err
#DBG_FILE=/tmp/$(basename $0 .sh)-$$.dbg    # (Or roll your own name)
errmsg()            # For debugging - set DBG_FILE if needed
{
  echo $(date)::$*  >>$DBG_FILE
}
#====================================================================
# split_string() - Split a string by a delimiter and return the string
#                  with the components quoted and still separated by
#                  the same delimiter.
# Parameter:
#  o The delimiter
#  o The string itself.
#
split_string()
{
  in_delim=$1
  in_string=$2
  #sed_cmd="'s/${in_delim}/\"${in_delim} \"/g"
  echo $in_string |
  awk -vdlim=$in_delim '
  BEGIN {FS=dlim}
  {
    for (lc = 1; lc < NF; lc++)     # All but last component
      printf("\"%s\"%c ", $lc, FS)  # Output one component
    printf("\"%s\"\n", $lc)         # Output last component, terminate
  }
  '
}
#====================================================================
#
usage()         # For -H option: Provide soem help text
{
cat <<%%
$program queries SMI tables tnd the catalogs of individual databases
in order to get expanded information on locks, including owner
identification, database and table names, waiter info, and lock
duration.  All options that have parameters follow the same convention:
The option with a comma-separated list or repeating the option with one
or more parameters to follow. Examples below.

Usage:
$program [-H]
         [-d database] [-t table] [-u User-ID of lock owner]
         [-h host machine] [-p PID] [-w waiter id] [-W] [-D]

-H          : Display this help text and exit. Ignores other parameters
-d database : Display locks only on tables in the specified databases.
              If multiple database are specified, the parameter
              consists of a list of databases sepearted by commas.
              Eg: -d store,utils
              Also, the parameter me be repeated:
              Eg: -d store -d utils,inventory
              Default: All database.
-t table    : Display locks only on tables in the list.
              Eg: -t employee,task,project
              Eg: -t employee -t task,project
              Default: All tables.
-u owner    : Specify a login ID. Display only those locks that are
              held by the specified user[s].
              Default: All owners
-h host     : Specify a host machine - Show only those locks that are
              owned by a user running on the named [client] machine.
              (This is of arguable use for PC-based clients.)
              Default: All locks, regardless of host.
-p pid      : Process ID. Once you have identified some suspicious
              usage, you can track those locks that were created
              courtesy of only that client program by specifying its
              process ID (PID).
-w waiter   : Specify login ID of waiter. Suppose a user with the
              login ID of yutz calls you (the DBA) and says "My app is
              hanging; please see who is holding locks on the rows I
              need." You can specify the "-w yutz" option and view only
              those locks that are waited for by yutz.
-W          : Show only those locks with someone waiting on them. This
              is useful if there is a general applications slowdown and
              you suspect users are waiting too long for locked rows. 
              If you specify both the -W option and a -w list, the list
              will be ignored and $program will use this -W option only.
-D          : Show database locks. Since most database locks are
              innocuous - nearly always shared - it is a waste of screen
              (and eyeball) space to display the database locks. Hence,
              the default is to omit them.  Should it be necessary to
              display database locks eg.  someone needs to run dbexport,
              use this option to see who's in the way.
%%
}
#
# Parse_params() - Analyze the options and parameters list
#
parse_params()  # Function to handle the parameters.
                # Output: A WHERE clause
{
  EINVAL=22     # Errno for invalid argument 
  # Set flags for the parameter settings
  #
  help_flag=$NO
  dblock_flag=$NO
  wait_only_flag=$NO
  DBS_LIST=""   # No database parameters yet
  UDB_LIST=""   # Compile a blank-delimited list of databases
  dbs_list_count=0
  TBL_LIST=""   # No tables specified yet
  tbl_list_count=0
  USR_LIST=""   # No users yet
  usr_list_count=0
  PID_LIST=""   # Nor pids
  pid_list_count=0
  HOS_LIST=""   # Nor hosts
  hos_list_count=0
  WTR_LIST=""   # Nor waiters
  wtr_list_count=0

  # Note: the count variable above are not to count the actual number
  # of items in each list. They are simply constructs to count how
  # often an option of each type is used.  Their purpose is to decide
  # on placement of commas in each list.
  #
  opt_string="h:d:t:u:p:w:DHW"
  while getopts $opt_string cparm
  do
    errmsg Option $cparm with param: "$OPTARG" and OPTIND: $OPTIND
    case "$cparm" in
    H)
      help_flag=$YES
      break             # Stop now and handle this outside the loop
      ;;
    d)
      if [ "$DBS_LIST" = "" ]
      then
        DBS_LIST="("    # Initialize parenthesized list if necessary
      fi
      if [ $dbs_list_count -gt 0 ]
      then                          # If this is not first item on list
        DBS_LIST=${DBS_LIST}", "    # append comma to previous item
      fi
                                    # Now append argument[s] to list
      DBS_LIST=${DBS_LIST}$(split_string , ${OPTARG})
      UDB_LIST=${UDB_LIST}" $(echo $OPTARG | tr , ' ')"
      dbs_list_count=$(($dbs_list_count + 1))   # Bump count to avoid
                                                # unnecessary comma
      ;;
#
# Parse_params() - Continued
#
    t)
      if [ "$TBL_LIST" = "" ]
      then
        TBL_LIST="("    # Initialize parenthesized list if necessary
      fi
      if [ $tbl_list_count -gt 0 ]
      then                          # If this is not first item on list
        TBL_LIST=${TBL_LIST}", "    # append comma to previous item
      fi
                                    # Now append argument[s] to list
      TBL_LIST=${TBL_LIST}$(split_string , ${OPTARG})
      tbl_list_count=$(($tbl_list_count + 1))   # Bump count to avoid
                                                # unnecessary comma
      ;;
    u)
      if [ "$USR_LIST" = "" ]
      then
        USR_LIST="("    # Initialize parenthesized list if necessary
      fi
      if [ $usr_list_count -gt 0 ]
      then                          # If this is not first item on list
        USR_LIST=${USR_LIST}", "    # append comma to previous item
      fi
                                    # Now append argument[s] to list
      USR_LIST=${USR_LIST}$(split_string , ${OPTARG})
      usr_list_count=$(($usr_list_count + 1))   # Bump count to avoid
                                                # unnecessary comma
      ;;
    h)
      if [ "$HOS_LIST" = "" ]
      then
        HOS_LIST="("    # Initialize parenthesized list if necessary
      fi
      if [ $hos_list_count -gt 0 ]
      then                          # If this is not first item on list
        HOS_LIST=${HOS_LIST}", "    # append comma to previous item
      fi
                                    # Now append argument[s] to list
      HOS_LIST=${HOS_LIST}$(split_string , ${OPTARG})
      hos_list_count=$(($hos_list_count + 1))   # Bump count to avoid
                                                # unnecessary comma
      ;;
    p)
      if [ "$PID_LIST" = "" ]
      then
        PID_LIST="("    # Initialize parenthesized list if necessary
      fi
      if [ $pid_list_count -gt 0 ]
      then                          # If this is not first item on list
        PID_LIST=${PID_LIST}", "    # append comma to previous item
      fi
                                    # Now append argument[s] to list
      PID_LIST=${PID_LIST}$(split_string , ${OPTARG})
      pid_list_count=$(($pid_list_count + 1))   # Bump count to avoid
                                                # unnecessary comma
      ;;
#
# Parse_params() - Continued
#
    w)
      if [ "$WTR_LIST" = "" ]
      then
        WTR_LIST="("    # Initialize parenthesized list if necessary
      fi
      if [ $wtr_list_count -gt 0 ]
      then                          # If this is not first item on list
        WTR_LIST=${WTR_LIST}", "    # append comma to previous item
      fi
                                    # Now append argument[s] to list
      WTR_LIST=${WTR_LIST}$(split_string , ${OPTARG})
      wtr_list_count=$(($wtr_list_count + 1))   # Bump count to avoid
                                                # unnecessary comma
      ;;
    D)
      dblock_flag=$YES      # Include database locks in the output
      ;;
    W)
      wait_only_flag=$YES   # Display only locks that have waiters
      ;;
    *)
      echo Unrecognized option: $cparm
      usage
      exit $EINVAL
      ;;
    esac
  done

  # Finished parsing parameters and creating list, except one detail:
  # Now, about that possibly unfinished help_flag business..
  #
  if [ $help_flag -eq $YES ]
  then
    usage
    exit 0
  fi

  # About closing those lists.. Close only a list that has items.
  #
  if [ $dbs_list_count -gt 0 ]
  then
    DBS_LIST=${DBS_LIST}")"
  fi

  if [ $tbl_list_count -gt 0 ]
  then
    TBL_LIST=${TBL_LIST}")"
  fi

  if [ $usr_list_count -gt 0 ]
  then
    USR_LIST=${USR_LIST}")"
  fi
#
# Parse_params() - Continued
#
  if [ $hos_list_count -gt 0 ]
  then
    HOS_LIST=${HOS_LIST}")"
  fi

  if [ $pid_list_count -gt 0 ]
  then
    PID_LIST=${PID_LIST}")"
  fi

  if [ $wtr_list_count -gt 0 ]
  then
    WTR_LIST=${WTR_LIST}")"
  fi
}   # End function parse_params()
#
# Process_params() - Build SQL statement fragments based on the
                   # parameters analyzed in parse_params()
# Start building parts of the WHERE clause based on the flags and
# lists already set in parse_params()
#
# Help keep count of clauses in the final SQL statement that extracts
# the data the user wants.
#
process_params()
{
  clause_count=0    # This will help with placement of WHERE and AND
                    # parts of the WHERE clause.

  #* Does the user want to see database locks also? Normally, this data
  #  constitutes a waste of screen and eyeball space.
  #
  if [ $dblock_flag -eq $YES ]
  then
    DBLOCK_CLAUSE=""        # If user wants it, don't skip it
  else
    DBLOCK_CLAUSE="(tabname != \"(database)\")" # Default - omit these
    clause_count=$(($clause_count + 1))         # Bump up clause count
    clause_list[$clause_count]=$DBLOCK_CLAUSE   # Save clause in list
  fi

  #* Does the user want to view locks regardeless of waiting status of
  #  only those locks with someone waiting on them?
  #
  WAIT_ONLY_CLAUSE=""       # Default - whether/not there is a waiter
  if [ $wait_only_flag -eq $YES ]
  then                      # User wants to see only waited-on locks
    #WAIT_ONLY_CLAUSE="(trim(waiter_name) is not null)"
    WAIT_ONLY_CLAUSE="(waiter_name is not null)"
    clause_count=$(($clause_count + 1))         # Bump up clause count
    clause_list[$clause_count]=$WAIT_ONLY_CLAUSE # Save clause in list
  fi

  #* Did user specify databases(s) to scan for locks?
  #
  if [ $dbs_list_count -eq 0 ]
  then                      # (Empty database list)
    DBS_CLAUSE=""           # No: Default: all databases
  else
    DBS_CLAUSE="(database in "${DBS_LIST}")"
    clause_count=$(($clause_count + 1))         # Bump up clause count
    clause_list[$clause_count]=$DBS_CLAUSE      # Save clause in list
  fi

  #* Did user specify table(s) to scan for locks?
  #
  if [ $tbl_list_count -eq 0 ]
  then                      # (Empty table list)
    TBL_CLAUSE=""           # No: Default: all tables
  else
    TBL_CLAUSE="(tabname in "${TBL_LIST}")"
    clause_count=$(($clause_count + 1))         # Bump up clause count
    clause_list[$clause_count]=$TBL_CLAUSE      # Save clause in list
  fi
#
# Process_params (Continued)

  #* Did user specify user(s) to scan for locks?
  #
  if [ $usr_list_count -eq 0 ]
  then
    USR_CLAUSE=""           # No: Default: all users
  else
    USR_CLAUSE="(locker_name in "${USR_LIST}")"
    clause_count=$(($clause_count + 1))         # Bump up clause count
    clause_list[$clause_count]=$USR_CLAUSE      # Save clause in list
  fi

  #* Did user specify PID(s) to scan for locks?
  #
  if [ $pid_list_count -eq 0 ]
  then
    PID_CLAUSE=""           # No: Default: all front-end process-id's
  else
    PID_CLAUSE="(locker_pid in "${PID_LIST}")"
    clause_count=$(($clause_count + 1))         # Bump up clause count
    clause_list[$clause_count]=$PID_CLAUSE      # Save clause in list
  fi

  #* Did user specify host(s) to scan for locks?
  #
  if [ $hos_list_count -eq 0 ]
  then
    HOS_CLAUSE=""           # No: Default: all hosts
  else
    HOS_CLAUSE="(locker_host in "${HOS_LIST}")"
    clause_count=$(($clause_count + 1))         # Bump up clause count
    clause_list[$clause_count]=$HOS_CLAUSE      # Save clause in list
  fi

  #* Did user specify waiter name(s) to scan for locks?
  #
  if [ $wtr_list_count -eq 0 ]
  then
    WTR_CLAUSE=""           # No: Default: all waiters
  else
    WTR_CLAUSE="(waiter_name in "${WTR_LIST}")"
    clause_count=$(($clause_count + 1))         # Bump up clause count
    clause_list[$clause_count]=$WTR_CLAUSE      # Save clause in list
  fi

  # (Whew!) I now have all possible clauses to pull into the SQL
  # command (with the UNLOAD prefix). They need WHERE and AND prefixes,
  # depending on their position in the above array.  This will be done
  # by shell function where_clause(), when required.
  #
}   # End Function: process_params()
#
# where_clause() - Emit all the entries in the array where_clauses[]
#                  but prepend:
#                  WHERE to the first clause, 
#                  AND to all other clauses
# Parameters: Implicit, using the following variables:
#  o clause_list[]  Tha array holding the clauses
#  o clause_count   The number of clauses that were generated
#
where_clause()
{
  LC=1                      # Loop counter
  while [ $LC -le $clause_count ]
  do
    if [ $LC -eq 1 ]
    then
      wh_prefix="WHERE "    # WHERE for first subclause in WHERE clause
    else
      wh_prefix="  AND "    # AND for all subsequent subclauses
    fi
    echo $wh_prefix ${clause_list[$LC]}
    LC=$(( $LC + 1 ))
  done
}
#
# Main execution starts here
#
#echo "=================================================" >>${DBG_FILE}
UNLFILE=/tmp/lock-list-$$.unl
OUTFILE=/tmp/lock-list-$$.out
PTNFILE=/tmp/partition-list-$$.unl
PTNERR=/tmp/partition-list-$$.err

parse_params $*                 # Check parameters for validity
process_params                  # Set up canonical parameter lists

# Get basic partition info into a file
#
fragment-list.sh $UDB_LIST >$PTNFILE 2>$PTNERR
# Note above: If no database parameters were supplied, then $UDB_LIST
# will be a null string and is ignored in the above command.

# Begin an in-line SQL script as manipulated by environment variables
# that were set according to command-line parameters.
#
dbaccess $DASH_E sysmaster - <<%% 2>>${PTNERR}
set isolation to dirty read;

create temp table partition_list
(
  dbsname       char(18),
  owner         char(18),
  tabname       char(18),
  tabid         integer,
  partnum       integer,
  partn_type    char(1),
  index_name    char(18),
  strategy      char(1),
  part_position smallint,
  part_name     char(18),
  megastatus    char(32)
) with no log ;

load from $PTNFILE
  insert into partition_list ;

-- The following SQL is a slightly expanded version of the SQL that
-- forms the basis of the view sysmaster:syslocks, combined with the
-- basic parition information derived from partition-list.sh . The data
-- is selected into a temp table rather than derived as a view.
--
select  pl.dbsname      database,
        trim(pl.owner) || "." || trim(pl.tabname)
                        tabname,
        pl.tabid        tabid,
        pl.partnum      partnum,
        pl.partn_type   fragtype,
        pl.index_name   indexname,
        lk.rowidr       rowidlk,
        ft.txt[1,4]     type,
        tc.sid          owner,
        wtc.sid         waiter,
        lk.grtime
  from  sysmaster:syslcktab      lk,
        partition_list           pl,
        sysmaster:systxptab      tx,
        sysmaster:sysrstcb       tc,
        sysmaster:flags_text     ft,
        outer sysmaster:sysrstcb wtc
 where lk.partnum = pl.partnum
   and lk.owner   = tx.address
   and tx.owner   = tc.address
   and lk.wtlist  = wtc.address
   and ft.tabname = 'syslcktab'
   and ft.flags   = lk.type
  into temp schlocks with no log
;
--
-- The following unioned query combines the "syslocks" information
-- from the above temp table with session information.
--
select  l.database,
        l.tabname,
        l.tabid,
        l.partnum,
        l.fragtype,
        l.indexname,
        l.rowidlk,
        l.type,
        s.username      locker_name,
        l.owner         locker_session,
        s.hostname      locker_host,
        s.tty           locker_tty,
        s.pid           locker_pid,
        l.waiter        waiter_session,
        w.username      waiter_name,
        w.hostname      waiter_host,
        w.tty           waiter_tty,
        w.pid           waiter_pid,
        l.grtime
  from  schlocks                    l,
        sysmaster:syssessions       s,
        outer sysmaster:syssessions w
 where  l.owner = s.sid         -- Match up session id of lock/session
   and  l.waiter = w.sid        -- Match up waiter/other session
   and not (    (l.database = "sysmaster")
            and (l.tabname  = "informix.sysdatabases"))  -- Not database locks
union
select  d.name database,
        "(database)",   -- Distinguishing data for database locks
        l.tabid,
        l.partnum,
        l.fragtype,
        l.indexname,
        l.rowidlk,
        l.type,
        s.username      locker_name,
        l.owner         locker_session,
        s.hostname      locker_host,
        s.tty           locker_tty,
        s.pid           locker_pid,
        l.waiter        waiter_session,
        w.username      waiter_name,
        w.hostname      waiter_host,
        w.tty           waiter_tty,
        w.pid           waiter_pid,
        l.grtime
  from schlocks                     l,
       sysmaster:sysdatabases       d,
       sysmaster:syssessions        s,
       outer sysmaster:syssessions  w
 where l.owner = s.sid
   and l.waiter = w.sid
   and (    (l.database = "sysmaster")
        and (l.tabname = "informix.sysdatabases"))
   and l.rowidlk = d.rowid
  into temp t_locked_rows with no log
;

-- This final phase of the query retrieves the useful data in a
-- suitable form - hex where appropriate, the lock duration rather than
-- the lock-grant time.
--
unload to $UNLFILE
select  trim(database) || ":" || trim(tabname) tablname,
        indexname,
--      hex(partnum)  partition,
        hex(rowidlk)  lock_row,
        type,
        locker_session,
        locker_name,
        locker_host,
        locker_tty,
        locker_pid,
        waiter_session,
        waiter_name,
        waiter_host,
--      waiter_tty,
       (current day to fraction
        - extend(dbinfo('UTC_TO_DATETIME',grtime), day to fraction))
                      lock_life
  from  t_locked_rows
  $(where_clause)
  order by --database,
           --tabname,
           tablname,
           locker_name,
           locker_session,
           lock_life desc
;
%%
#
#
# Set up column headings for all that data:
#
HEAD1="|"                   # Start headings with a vertical bar
HEAD2="|"

# Note for hacks: If you want the partition number in here, 
#  1. Use the first "for" starter below and comment out the second.
#  2. Uncomment the hex(partnum) in above final query.
#
#for COL_HEAD in Table Index Partition Row-ID \
for COL_HEAD in Table Index Row-ID \
                LKTY Sess Locked-by AtHost TTY PID \
                Waiter WName WHost \
                Lock-Life
do
  HEAD1=${HEAD1}${COL_HEAD}"|"
  HEAD2=${HEAD2}$(echo $COL_HEAD | sed 's/[a-zA-Z]/-/g')"|"
done
cat >$OUTFILE <<%%
${HEAD1}
%%
# Now, output all our retrieved data to the output file
#
sed 's/^/|/' $UNLFILE >>$OUTFILE

# Finally, present it to user and delete the files.
#
beautify-unl.pl $OUTFILE
#rm $UNLFILE $OUTFILE $PTNFILE

# Now, were there any errors in all the above processing?
#
$GREP -q [0-9]: $PTNERR     # Just find IF there was an error message
found_err=$?                # Grab copy of the exit code
if [ $found_err -eq $YES ]  # If an error message appears in the file
then                        # refer the user to the error file
  echo 1>&2 Warning: Database access errors detected
  echo 1>&2 See file $PTNERR
else
  rm $PTNERR
fi
#--------------------------------------------------------------------
