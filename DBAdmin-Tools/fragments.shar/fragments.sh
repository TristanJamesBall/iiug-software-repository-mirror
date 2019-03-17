#!/usr/bin/ksh
# fragments.sh; Originally partitions.sh
#
# Script to list partition numbers for all tables and table-fragments
# in the current IDS system. It displays this and much more information
# about each table, as shown in the help text below (function usage()).
# 
# It then beautifies the output into equally spaced columns for
# improved readability.
# Requirements: The following scripts must be present in order for
# fragments.sh to run:
# o fragment-list.sh   which generates a raw list of basic partitions
#                       information.
# o beautify-unl.sh     which creates neat output.
# 
# Author:   Jacob Salomon
#           JakeSalomon@netscape.net
# Date:     1999/09/02
# Release:  1.1
#
# Release History:
#   Release 1.0:    1999-09-02
#       Initial Release as partitions.sh
#   Release 2.0:    2000-02-14
#     - Cleaned up typos in help text and clarified it
#     - Moved the main setup logic out of parse_params() into its own
#       function: process_params().
#     - Added option -D to monitor scan tablespaces in only specified
#       dbspaces.
#     - Added options -T ond -H to enable display of user temps and
#       system HASHTEMP tables.
#   Release 3.0     2001-05-01
#     - Added the ability to specify the multiple databases, dbspaces,
#       tables with additional options.
#       e.g. "-d stores,movies -d xyz"  is now equivalent to
#            "-d stores,movies,xyz"
#     - Changed the core logic to call new script: partition-list.sh
#       in order to use that same script as core logic for who-locks.sh.
#     - As part of the core-logic change, partitions.sh now detects
#       errors in database access and will not remove the file
#       containing error messages. In fact, it will generate a message
#       to stderr pointing to the error file.  (In fact, the discovery
#       of these her-to-fore unnoticed errors was the motivation behind
#       the revamp of the core logic.)
#     - Changed the output logic as well: Now uses a simple unload
#       rather than the previous SQL output piped to an awk script.
#     - Dropped the -H parameter for hashtemp and sorttemp tables; all
#       temp table now get lumped into same category.
#     - The -H option is now for help. Similarly, the non-parameter
#       options (-c => -C; -t => -T) have all been switched to upper-
#       case, though the lower case versions are still accepted with a
#       warning message.
#   Release 3.1     2001-11-26
#     - Added the the partition tablespaces to the output for the -S
#       option. This includes a change in partition-list.sh
#   Release 4       2008-11-20
#     - Renamed fragments.sh
#     - Fully qualified the tables as database:owner.table, the result
#       of dealing with a Mode-ANSI database for the first time in my
#       experience.
#     - Added -o option to display information only on tables owned by
#       the specified user(s)
#     - Added the -f option to include the fragmentation expression
#     - Along with the enhanced partition-list.sh, display some new
#       columns in the output:
#       o Fragmentation Strategy (E, R, I, D)
#       o Fragment Number (eval_pos)
#       o Partition Name (in case it's not the same as the dbspace)
#       o The fragmentation expression (if -f is specified)
#         HOwever, at this release, the feature is not implemented.
#   Release 4.1     2009-04-01
#     - Implemented the -f feature. At this point, you must specify a
#       value for -f - the width of the frag expression.  Due to a quirk
#       in getopts, I cannot get it to allow -f without an argument.
#-----------------------------------------------------------------------
#
# Some quickie conventions and functions:
#
program=$(basename $0)
VERSION=4.1
VERSION_DATE=2009-04-01

YES=0
NO=1
BOGUS_TABID=2147483646      # (2^31) - 2; Bogus tabid for temp tables
export BOGUS_TABID          # To be used by partition-list.sh
DASH_E=""                   # Uncomment when done debugging
DASH_E="-e"                # For debugging SQL as needed.
AWK=gawk

# Function: errmsg():
#   Display the supplied strings, with a time stamp, to whatever file
#   is currently referenced by the environment variable DB_FILE.
#   That is normally /dev/null but can be changed to debug this script.
# 
#DB_FILE=/dev/tty
#DB_FILE=/tmp/$0.$$.err
#DB_FILE=/tmp/PL.err
DB_FILE=/dev/null
DBFILE=messups
errmsg()            # For debugging - set DB_FILE if needed
{
  echo $(date)::$*  >>$DB_FILE
}

# Function: list2inlist() Convert a comma-separated list to a quoted,
# comma-separated in-list, suitable for an IN clause in in SQL.
# Parameter: The comma-separated list
#
list2inlist()
{
  list=$1               # Initial parameter - comma-separated list
  in_list=""            # Output - initially null string
  set $(echo $list | tr , " ")  # Separate into numbered shell params.
  in_list=\"$1\"        # First item in original list
  shift
  while [ $# -gt 0 ]    # Loop while list has remaining entries
  do                    # Quote and append commas 
    in_list=${in_list}," \"$1\""
    shift
  done
  in_list="("${in_list}")"  # Surround quoted list with parentheses
  echo $in_list             # Output result
}
#
usage()     # For -H option: Give some help text
{
cat <<%%
$program queries the SMI tables and the system catalogs of each
database, producing columns of data in the form:
|TableName|FT|Partition|DBspace|NRows|Xtns|NPused|NPtotl|Index|

TableName:      The qualified database:table name
PT:             Fragment Type: with the following possible values:
                S:  Single table partition i.e. non-fragmented table
                T:  Table fragment - part of a fragmented table
                I:  Index fragment - detached index or fragment thereof
                t:  Temp table (or fragment thereof)
Partition:      The hex partition number of the tablespace.
DBSpace:        Name of the dbspace containing this partition. (Easier
                than figuring it out from inspecting the partition
                number, isn't it?)
NRows:          Number of rows in the tablespace (0 for index fragment).
Xtns:           Number of extents in the tablespace
NPused:         Number of pages in the tablespace containing something
NPtot:          Number of pages allocated to the tablespace
IndexName:      For an index fragment, the name of the index.

Usage:
$program [-H] [-C] [-S] [-T] [-V]
         [-d database] [-t table] [-o owner] [-f [width] ] [-D DBspace]
Note that the -d, -t, and -D options accept multiple arguments, If you
specify more than one argument to an option, separate the arguments
with commas, not spaces.  e.g. -d stores7,myowndb . They also accept
multiple arguments if the option is repeated.
  eg. -d stores -d max,min
will display information about dstsbses stores, max, and min.
If you separate with spaces (e.g. -d stores7 myowndb) the second
parameter is likely to be ignored and may even result in an error
message.

-H : Display this help text and exit. Ignore all other options
-h : (Compatibility for the -h option. Please use -H to request the help
      page.)

-C : Include system catalogs in the listing.
     Default: Omit them, since it is very difficult to defragment system
              catalogs anyway.
-c : (Compatibility for the -C option. Please use -C to see catalogs.)

-S : Include partitions in the sysmaster and sysutils databases.
     Default: Omit partitions in sysmaster and sysutils.
-s : (Compatibility for the -s option. Please use -S to include SMI
      tables.)

-T : Include temp tables: those associated with a database (explicitly
     created by a user) as well as temp tables in the bogus databases
     HASHTEMP and SORTTEMP (created by the optimizer when joining tables
     and sorting data).
     Default: Omit these because we are seldom concerned about their
              growth.

-V : Display version number and exit, ignoring other parameters

-d : Display data only on partitions belonging to tables in the
     specified database.  You can explicitly specify sysmaster or
     sysutils here without having to use the -s option.
     Example: To specify more than one databases, use:
        $program -d stores7,sysmaster
     Default: All databases (except sysmaster and sysutils).
     Note: Specifying a database automatically enables display of
     sysmaster and sysutils

-o : Display information on tables owned by the specified user.  You
     may specify a comma-separated list of users or repeat this option
     for several users.
     Example:
        $program -o moe,larry -o curly

-f : How wide to make the column for the fragmentation expression, if
     it is wanted at all.  Default: Omit the fragmentation expression.

-t : Display data only on partitions belonging to the specified table.
     Example: To specify more than one table, use:
         $program -d table1,table2..
     You may specify the name of a temp table with this option without
     specifying -T .  It is a good idea (but not absolutely
     necessary) to specify a database (-d) when using this option  This
     is in order to avoid extraneous listings when multiple databases
     have tables with the same names.
     Default: Display data on all tables [in the specified database]
     (except the catalogs, of course. See the -C option for that).
     Note: Specifying a table name automatically enables display of
     catalogs and temp tables.

-D : Display data only on partitions in the specified dbspace[s]. 
     Example: To display data only on tablespaces that reside in this
     couple of dbspaces, use:
         $program -d dbspace1,dbspace2..
     Default: TableSpaces in all dbspaces.
     Note: Specifying a DBspace enables display of temp and hash tables
           within that DBspace.
%%
}
#
parse_params()      # Scan the command line for options and set
{                   # internal flags & variables accordingly
  # Set default flag values. These may change during parse
  #
  help_flag=$NO     # Indicate false
  cat_flag=$NO      # Exclude system catalogs
  smi_flag=$NO      # Exclude SMI and sysutils databases
  temp_flag=$NO     # Exclude temp, SORTTEMP, and HASHTEMP tables
  version_flag=$NO  # Do not simpley display version & exit
  db_list=""        # Initially null list of database - ALL databases
  own_list=""       # Initially null owner list - ALL owners
  tab_list=""       # Initially null table list - ALL tables
  sp_list=""        # Initially no DBspace list - ALL DBspaces
  default_expr_width=40 # Arbitrary: Width of expression column.
  expr_width=0      # Assume we will not display the fragmentation
                    # expression.

  # The D, d and t options expect parameters
  opt_string="HhCcSsTVd:o:t:D:f:"

  while getopts $opt_string cparm
  do
    errmsg Option $cparm with param: "$OPTARG" and OPTIND: $OPTIND
    case $cparm in
    H|h)
      help_flag=$YES        # Set to YES
      if [ $cparm = h ]
      then
        echo 1>&2 Please use -H to request the help page.
      fi
      ;;
    C|c)
      cat_flag=$YES         # Indicate user wants to include
      if [ $cparm = c ]
      then
        echo 1>&2 Please use -C to specify catalog information.
      fi
      ;;                    # system catalogs
    S|s)
      smi_flag=$YES         # Indicate user wants to include SMI tables
      if [ $cparm = s ]
      then
        echo 1>&2 Please use -S to specify SMI/sysutil information
      fi
      ;;
    T)
      temp_flag=$YES        # Include all manner of temp tables
      ;;
    V)
      version_flag=$YES     # User is simply looking for version info
      ;;
    d)                      # Capture/build list of databases
      if [ "$db_list" = "" ] # If database list is still empty
      then
        db_list="$OPTARG"   # this param is whole list of databases
      else                  # If this is additional database parameter
        db_list=${db_list},"$OPTARG"    # Append new list with comma
      fi
      smi_flag=$YES         # At least don't exclude SMI databases;
                            # we want to avoid a contradiction
      ;;
#
# parse_params() - Continued
#
    f)
      if [[ -z "$OPTARG" ]]
      then
        expr_width=$default_expr_width
      else
        expr_width="$OPTARG"
      fi
      #printf "expr_width=<%d>|\n" expr_width  #DEBUG
      ;;
    o)                      # Capture/build list of table owners
      if [ "$own_list" = "" ] # If owner list is still empty
      then
        own_list="$OPTARG"  # This param is whole list of owners
      else                  # If this is additional tables parameter
        own_list=${own_list},"$OPTARG"  # Append new list with comma
      fi
                            # In case informix is list with owners:
      cat_flag=$YES         # Don't automatically exclude catalogs;
      temp_flag=$YES        # Don't automatically exclude temp tables
      smi_flag=$YES         # we want to avoid a contradiction
      ;;
    t)                      # Capture/build list of tables
      if [ "$tab_list" = "" ] # If table list is still empty
      then
        tab_list="$OPTARG"  # this param is whole list of tables
      else                  # If this is additional tables parameter
        tab_list=${tab_list},"$OPTARG"  # Append new list with comma
      fi
      cat_flag=$YES         # Don't automatically exclude catalogs;
      temp_flag=$YES        # Don't automatically exclude temp tables
      smi_flag=$YES         # we want to avoid a contradiction
      ;;
    D)                      # Capture/build list of DBspaces
      if [ "$sp_list" = "" ] # If DBspace list is still empty
      then
        sp_list="$OPTARG"   # this param is whole list of tables
      else                  # If this is additional DBspaces parameter
        sp_list=${sp_list},"$OPTARG"    # Append new list with comma
      fi
      temp_flag=$YES        # Specifying a DBspace means ANY table,
      cat_flag=$YES         # including temps, catalogs and SMI
      smi_flag=$YES
      ;;
    *)
      echo Unrecognized option: $cparm
      usage
      ;;
    esac
  done              # Finished flagging for parameters
}   # End function parse_params()
#
process_params()    # With parameter settings analyzed, set up com-
{                   # ponents of SQL, temp files
  #--------------------------------------------------------------------
  # Option: -H (Display help text & get out)
  #
  if [ $help_flag -eq $YES ]    # Did user ask for syntax help?
  then
    usage
    exit 0
  fi    # End -H
  #--------------------------------------------------------------------
  # Option: -V (Display version info & get out)
  #
  if [ $version_flag -eq $YES ] # Did user ask for version info?
  then
    echo $program Release ${VERSION}\; Release date: $VERSION_DATE
    exit 0
  fi    # End -V
  #--------------------------------------------------------------------
  # Option: -S (Include SMI-sysmaster and sysutils databsases)
  #
  # By default, omit sysmaster and sysutils from the analysis. There
  # are some reasons to override it:
  # - User specified -S
  # - User specified a database, table or dbspace
  #
  # This section handles the [non-]specification of databases by
  # initializing, commenting-out, or building a WHERE clause to go into
  # an SMI query that retrieves the names of databases. It also manip-
  # ulates the main final query that retrieves the display data
  #
  SMI_CLAUSE1A="where name not in"
  SMI_CLAUSE2A="and database not in"
  SMI_EXCLUDE=" (\"sysmaster\", \"sysutils\", \"Partition\")"
  SMI_CLAUSE1=${SMI_CLAUSE1A}${SMI_EXCLUDE}
  SMI_CLAUSE2=${SMI_CLAUSE2A}${SMI_EXCLUDE}

  # If user wants them comment out the exclusion clause
  #
  if [ $smi_flag -eq $YES ]
  then
    SMI_CLAUSE1="--"${SMI_CLAUSE1}  # by prepending the --
    SMI_CLAUSE2="--"${SMI_CLAUSE2}  # to these exclusion clauses
  fi    # End -S
  #--------------------------------------------------------------------
  # Option: -d (Specifying one or more databases)
  #
  # Note use of the same variable - SMI_CLAUSE for the database list.
  # This is because if user specified a database list, it must automa-
  # tically allow the SMI databases. It was safer and cleaner coding to
  # use the same variable.
  #
  if [ -n "$db_list" ]      # On the other hand, if user named databases
  then                      # we need to change the where clause
    SMI_CLAUSE="where name in "$(list2inlist $db_list)
    errmsg $SMI_CLAUSE

  fi    # End -d
  #--------------------------------------------------------------------
#
# process_params() - Continued
#
  #--------------------------------------------------------------------
  # Option: -C (Include system catalogs)
  #
  # By default, we exclude system catalogs from this listing. This is
  # because if a catalog is overextended, there's not much we can do
  # about it anyway.  But the user may want it anyway. Also, the user
  # may have specified a catalog in the command line.  In either case, I
  # do NOT wish to exclude catalogs. So:
  #
  CATALOGS_CLAUSE="and tl.tabid >= 100"    # This excludes catalogs
  if [ $cat_flag -eq $YES -o -n "$tab_list" ] # but if user wants them
  then                                      # then comment out the
    CATALOGS_CLAUSE="-- "${CATALOGS_CLAUSE} # exclusion clause
  fi    # End -C
  #--------------------------------------------------------------------
  # Option: -o (Specifying one or more table owners)
  # Assumption: The user has already specified a database name. If not,
  #             then I will simply specify an owner name. But if several
  #             databases have tables with this owner, I will display
  #             the information for each table in each database with
  #             this owner.
  #
  # By default, all tables (including catalogs) are fair game.
  #
  OWNER_CLAUSE="-- (no owner list)"  # Start as a non-contributor to SQL

  if [ -n "$own_list" ] # If user specified a list of owners
  then                  # convert list to SQL-style In-list
    OWNER_CLAUSE="and tl.owner in "$(list2inlist $own_list)
  fi    # End -o
  #--------------------------------------------------------------------
  # Option: -t (Specifying one or more table names)
  # Assumption: The user has already specified a database name. If not,
  #             then I will simply specify a table name. But if multiple
  #             databases have a table with this name, I will display
  #             the information for each database's table of this name.
  #
  # Of course, by default, all tables (except catalogs) are fair game.
  #
  TABS_CLAUSE="-- (no table list)"  # Start as a non-contributor to SQL

  if [ -n "$tab_list" ] # If user specified a list of tables
  then                  # convert list to SQL-style In-list
    TABS_CLAUSE="and tl.tabname in "$(list2inlist $tab_list)
  fi    # End -t
  #--------------------------------------------------------------------
  # Option: -D (Specifying one or more DBspaces)
  #
  DBSP_CLAUSE="-- (No DBspace list)" # Start as non-contributory clause
  if [ -n "$sp_list" ]
  then
    DBSP_CLAUSE="and ds.name in "$(list2inlist $sp_list)
  fi    # End -D
  #--------------------------------------------------------------------
  # Option: -T (Include temp tables located in databases)
  #
  # Default is to exclude temp tables from the output:
  #
  TEMP_CLAUSE="and tl.part_type != \"t\" "

  # However, if the situation says no not exclude them, comment that out
  #
  if [ $temp_flag -eq $YES ]    # We need to allow temp tables
  then
    TEMP_CLAUSE="-- "${TEMP_CLAUSE}    # so comment out the exclusion
  fi    # End -T
  #--------------------------------------------------------------------
} # End function process_params()
#
# Practical program execution begins here
# --------------------------------------

TLUNL=/tmp/TL.$$.unl        # Std output file for partition-list.sh
TLERR=/tmp/TL.$$.err        # Std error  file for partition-list.sh
PLUNL=/tmp/PL.$$.unl        # Output file for the query below
PLOUT=/tmp/PL.$$.out        # Output file with left bar and heading
PL_ERROR=/tmp/partitions.$$.err

parse_params $*     # Run basic analysis of command-line options
process_params      # Set up everything else from parameters

if [ -n "$db_list" ]    # If user supplied a list of databases
then                    # then turn the list into an blank-separated,
  udb_list=$(echo $db_list | tr , " ")  # unquoted list of databases
else                    # User did not list [a] database[s]
                        # generate my own database list
  udb_list=$(
  dbaccess sysmaster - 2>>${DB_FILE} <<%%
  output to pipe "cat" without headings
  select name from sysdatabases
  $SMI_CLAUSE1
   ;
%%
  )
fi

# Whatever happened above, udb_list contains a list of database names,
# blank separated and no quotes. Now use this list a few ways:
#

# First, generate a raw partition list; I will load it later
#
#echo partition-list.sh $udb_list \>$TLUNL 2\>$TLERR    #DEBUG
#partition-list2.sh $udb_list >$TLUNL 2>$TLERR
fragment-list.sh $udb_list >$TLUNL 2>$TLERR

#wc -l $TLUNL $TLERR        #DEBUG

# Use the same bogus tabid for temps as used by partition-list.sh
#
temp_tabid=$BOGUS_TABID         # Fake tabid to use for temp tables

dbaccess $DASH_E sysmaster - 2>>$PL_ERROR 1>&2 <<%%
create temp table t_table_list
(
  database  char(64),
  owner     char(64),
  tabname   char(64),
  tabid     integer,
  partnum   integer,
  part_type char(1),
  indexname char(64),
  strategy  char(1),
  part_pos  integer,        -- sysfragments.evalpos
  part_name varchar(128,0), -- sysfragments.partition (name)
  expression lvarchar(4000) -- The fragmentation expression
) with no log;

-- First, recapture table-list info
load from $TLUNL insert into t_table_list ;

-- Next, get info about the temp table itself into the table
insert into t_table_list
select tn.dbsname,
       tn.owner,
       tn.tabname,
       $temp_tabid tabid,   -- Bogus tabid for temp tables
       tn.partnum,
       "t" ft,              -- Temp table fragment type
       "(temp)" index,      -- No index fragments for temp tables
       "t",                 -- Kluge - What is frag strategy for temps?
       -2,                  -- Kluge - should really include fragments
       "(temp_partn)",      --         position and name.
       "(tempTable)"        -- Kluge - there is no expression
  from sysmaster:systabnames tn,
       sysmaster:systabinfo  ti
 where tn.partnum = ti.ti_partnum
   and tn.dbsname = "sysmaster"
   and tn.tabname = "t_table_list"
;

-- Now run the main query:
unload to $PLUNL
select unique           -- Maybe multiple copies of this are running
    trim(tl.database) || ":"
      || trim(tl.owner) || "." || trim(tl.tabname) table,
    tl.part_type,                   -- S, T, I, or t
    hex(tl.partnum) partition,      -- Hex partition number
    ds.name dbspace,                -- Name of dbspace
    ti.ti_nrows,                    -- Row count
    ti.ti_nextns,                   -- Extent count
    ti.ti_npused,                   -- Pages used
    ti.ti_nptotal,                  -- Pages allocated
    tl.indexname,                   -- (where applicable)
    tl.strategy,                    -- For fragmented tables
    tl.part_pos,                    -- Partition position
    tl.part_name,                   -- Partition name
    tl.expression                   -- Fragmentation expression
  from  systabinfo      ti,
        sysdbspaces     ds,
        t_table_list    tl
 where ti.ti_partnum = tl.partnum   -- Join systabinfo <=> table list
   and ds.dbsnum = trunc(tl.partnum / 1048576)  -- Join on dbspace num
   $CATALOGS_CLAUSE
   $OWNER_CLAUSE
   $TABS_CLAUSE
   $TEMP_CLAUSE
   $DBSP_CLAUSE
   $SMI_CLAUSE2
 order by table, part_type desc, indexname, part_pos, partition
;
%%
#printf "Unloaded to <%s>?\n" $PLUNL    #DEBUG
#wc -l $PLUNL $PL_ERROR                 #DEBUG
#
# (main) - Continued
#
# Now we have all the data we wanted. Unreadable but it's there. Now
# let's make it a bit more readable:
#
HEADING="|"                     # Start heading line with left bar
for col_head in TableName PT Partition DBspace \
                NRows Xtns NPused NPtotl Index \
                FS Pos Part-Name
do
  HEADING=${HEADING}${col_head}"|"
done
echo $HEADING >$PLOUT           # Final output starts with heading row

# Before prepending the data with the vertical bar, play some games
# with the fragmentation expression.  Field # 13 is the fragmentation
# expression.  Display it only if user specified -f.
#
$AWK -F'|' -vExpr=${expr_width} '
BEGIN {
  if (Expr == 0)
    out_format = "|%s|%s|%s|%s|%d|%d|%d|%d|%s|%s|%s|%s|\n"  # 12 fields
  else
    out_format = "|%s|%s|%s|%s|%d|%d|%d|%d|%s|%s|%s|%s|%s|\n" #13 fields
}
$13 == "" {
  if (Expr > 0)
  {  # That is, if the user wants to see the frag expressions but this
     # table has no frag expression (simple table or round-robin) none,
     # indicate this.
     #
     $13 = "(none)"     # No fragmentation exprt
  }
}
#
# For all lines generated by fragment-list.sh:
#
{
  if (Expr == 0)        # If not printing the frag expressions
    printf (out_format,
            $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
  else
    if (length($13) <= Expr)    # If expression will fit in field
                                # then just print it
      printf (out_format,
              $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)
    else
    {  # We need to split the expression into Expr-sized pieces
       # Each piece will be Expr bytes except, maybe, the last piece
       #
       pieces = int(length($13) / Expr) + 1 # How many pieces?
       #printf("Divide into %d pieces|\n", pieces)  #DEBUG
       last_Expr = length($13) % Expr       # Size of last piece
       #printf("Last piece is <%d>|\n", last_Expr)  #DEBUG
       substr_start = 1                     # First substring offset
       for (lc = 1; lc <= pieces; lc++)
       {
         #printf("substr_start{%d}=<%d>|\n", lc, substr_start)  #DEBUG
         if (lc < pieces)       # Not on last piece yet
           piece[lc] = substr($13, substr_start, Expr)
         else                   # We are on the last piece
           piece[lc] = substr($13, substr_start, last_Expr)
         #printf("PIECE[%d]:<%s>|\n", lc, piece[lc])    #DEBUG
         substr_start += Expr       # ->Next set for next round of loop
       }
      # After building the array of pieces, print them. but only the
      # first piece gets the full tablespaces information. The remain-
      # ing pieces get blank fields (so it is still OK for a spread-
      # sheet).
      #
      #printf("piece[%d]:<%s>|\n", 1, piece[1])  #DEBUG
      printf (out_format,
              $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12,
              piece[1])
      for (lc = 2; lc <= pieces; lc++)
      {
        #printf("Piece[%d]:<%s>|\n", lc, piece[lc]) #DEBUG
        printf ("|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|\n",
                "","", "", "", "", "", "", "", "", "", "", "", 
                piece[lc])
      }
    }
}
' $PLUNL  >> ${PLOUT}
#
#printf "After the AWK command, examine file <%s>\n" $PLOUT #DEBUG
#wc -l $PLOUT                                               #DEBUG
#echo beautify-unl.sh $PLOUT                                #DEBUG

beautify-unl.sh $PLOUT

rm $TLUNL
rm $PLUNL
rm $PLOUT

cat $PL_ERROR >> $TLERR     # Consolidate error output/message files
rm $PL_ERROR                # and get rid of one original message file
#grep -q [0-9]: $TLERR       # Just find IF there was an error message
grep [0-9]: $TLERR >/dev/null # Just find IF there was an error message
found_err=$?                # Grab copy of the exit code
if [ $found_err -eq $YES ]  # If an error message appears in the file
then                        # refer user to the error file
  echo 1>&2 Warning: Database access errors detected
  echo 1>&2 See file $TLERR
else
  rm $TLERR
fi
