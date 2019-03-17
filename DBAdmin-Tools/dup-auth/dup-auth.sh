#!/usr/bin/ksh
# dup-auth.sh - Replicate table authorizations in the specified
#               database.
# Author:   Jacob Salomon
#           JakeSalomon@netscape.net
# Release:  1.1
# Date:     2002-07-16
#====================================================================
# Release history:
# 1.0   2000-04-03  Initial Release
# 1.1   2002-07-16  Finally added database level permissions to the
#                   output and -a option
# 1.11  2002-07-17  Minor refinement to the integration of database and
#                   table/column level permissions. It now presents
#                   database level permissions first, followed by the
#                   integrtated table and column level permissions.
#====================================================================
# This program produces the GRANT commands that will replicate the
# current permissions on the database tables. This includes both table-
# level and column-level permissions.
#
# Required Parameters:
#   - Database name
#====================================================================

# Start with some basic setup & functions
#
program=$(basename $0)

# For debugging purposes, change DB_FILE as necesssary
#
#DB_FILE=/tmp/$0.$$.err
DB_FILE=/dev/null
errmsg()            # For debugging - set DB_FILE if needed
{
  echo $(date)::$*  >>$DB_FILE
} 
#
# make_in_list()    Shell function to transform a comma-separated
#                   list - arguments to dup-auth.sh - into the format
#                   of and IN-list for SQL.
# e.g. mylist=moe,larry,curley,shemp,joe
# make_in_list($mylist) -> ("moe","larry","curley","shemp","joe")
#
make_in_list() {
  comma_list=$1     # Copy into another variable, for clean code
  set $(echo $comma_list | tr , " ")    # Separate components into 
                                        # shell parameters, with count
  in_list="("       # In list starts with open parentheses
  while [ $# -gt 0 ]    # Loop counts down my list
  do
    in_list=${in_list}\"${1}\"  # Append quoted first item to list
    if [ $# -gt 1 ]             # If this is not last item passed
    then
      in_list=${in_list},       # put comma separator before next item
    fi
    shift                       # Make next item the current
  done                          # At loop end, list is complete, but..
  in_list=${in_list}")"         # need to close the IN list for SQL
  echo $in_list                 # Return this list to caller
}
#
usage()
{
  cat <<%%
$program    [-h] [-r] -d database 
            [-t table[,table..]] [-u user[,user..]] [-a perm[,perm..]]
            [-T table[,table..]] [-U user[,user..]] [-A perm[,perm..]]
-h : This help text
-r : Generate "revoke" commands instead of "grant" commands.
-d : REQUIRED Specify the database for which you are replicating
     permissions.
-t : Replicate permissions for only the table[s] nameed in the list
-u : Replicate permissions for only the user[s] named in the list
-a : Replicate only the named permissions ("a" is for authorization):
        select, update, insert, delete, index, alter, references,
        connect, resource, dba
-T : Generate commands for all tables except those listed (Not in list)
-U : Generate commands for all users except those listed (Not in list)
-A : Generate commands for all permissions except those listed
     (Not in list)

Note that the format of the list for the -t and -u options are in the
form of item,item,item - A comma-separated list with no embedded spaces.
EOF
%%
}

cleanup()
{
  rm $DB_TEMPLATE
  rm $TAB_TEMPLATE
  rm $COL_TEMPLATE
  rm $DB_SQL
  rm $TAB_SQL
  rm $COL_SQL
  rm $DB_UNL
  rm $TAB_UNL
  rm $COL_UNL
}
#
init_program()  # Initial setup of global variables and default options
{
  YES=0
  NO=1
  help_flag=$NO
  grant_flag=$YES
  basfname=$(basename $program .sh)

  # Set up lists and arrays to help generate SQL in a loop.
  #
  # Database Level Permission:
  # -------------------------
  db_index_list="1 2 3"         # List of indices for arrays below
  max_db_num=3                  # Highest subscript in array below

  # English names           ; systuser pattern matches
  # ---------------------   ; ---------------------------------
  db_perm[1]=\"dba\"        ; db_pattern[1]=\"D\"
  db_perm[2]=\"resource\"   ; db_pattern[2]=\"R\" 
  db_perm[3]=\"connect\"    ; db_pattern[3]=\"C\"
  #

  # Table Level Permissions:
  # -----------------------
  tp_index_list="1 2 4 5 6 7 8" # List of indices for arrays  below
  max_tp_num=8                  # Highest subscript in array below

  # English names           ; systabauth.tabauth pattern matches
  # ---------------------   ; ---------------------------------
  tab_perm[1]=\"select\"    ; tab_pattern[1]=\"[sS]\"
  tab_perm[2]=\"update\"    ; tab_pattern[2]=\"[uU]\"
  tab_perm[4]=\"insert\"    ; tab_pattern[4]=\"[iI]\"
  tab_perm[5]=\"delete\"    ; tab_pattern[5]=\"[dD]\"
  tab_perm[6]=\"index\"     ; tab_pattern[6]=\"[iI]\"
  tab_perm[7]=\"alter\"     ; tab_pattern[7]=\"[aA]\"
  tab_perm[8]=\"references\" ; tab_pattern[8]=\"[rR]\"

  # Column Level Permissions:
  # ------------------------
  cp_index_list="1 2 3"         # List of indices for arrays below
  max_cp_num=3                  # Highest subscript in array below

  # English names           ; syscolauth.colauth pattern matches
  # ---------------------   ; ---------------------------------
  col_perm[1]=\"select\"    ; col_pattern[1]=\"[sS]\"
  col_perm[2]=\"update\"    ; col_pattern[2]=\"[uU]\"
  col_perm[3]=\"references\" ; col_pattern[3]=\"[rR]\"
#
  # Define temp file names for SQL, including templates to be edited
  #
  DB_SQL=/tmp/${basfname}-$$.sql       # File for db-level auths
  DB_TEMPLATE=/tmp/${basfname}-dtempl.$$.sql    # & db-level union
  TAB_SQL=/tmp/${basfname}-tabs.$$.sql # File for SQL for table auths
  TAB_TEMPLATE=/tmp/${basfname}-ttempl.$$.sql   # & table-union
  COL_SQL=/tmp/${basfname}-cols.$$.sql # File for SQL for column auths
  COL_TEMPLATE=/tmp/${basfname}-ctempl.$$.sql   # & column-union

  >$DB_SQL                          # Make sure those files exist and
  >$TAB_SQL                         # that they are empty
  >$COL_SQL

  DB_UNL=/tmp/${basfname}-db.$$.unl     # File to unload db auths
  TAB_UNL=/tmp/${basfname}-tabs.$$.unl  # File to unload table auths
  COL_UNL=/tmp/${basfname}-cols.$$.unl  # File to unload column auths
}   # End init_program()
#
parse_params()
{
                    # No parameters have been looked at yet so
  database=""       # No database,
  table_list=""     # no table name
  user_list=""      # or user name
  perm_list=""      # No permissions specified either
  n_table_list=""   # no negated table names
  n_user_list=""    # or negated user name
  n_perm_list=""    # No negated permissions specified either

  opt_string="hrd:t:u:a:T:U:A:"
  while getopts $opt_string cparm
  do
    errmsg $cparm with param: "$OPTARG" and OPTIND: $OPTIND
    case $cparm in
    h)
      errmsg Received -h option
      help_flag=$YES
      ;;
    d)
      errmsg Received -d option with param: "$OPTARG"
      database="$OPTARG"
      ;;
    t)
      errmsg Received -t option with param: "$OPTARG"
      if [ "$table_list" = "" ] # If first encounter of this option 
      then                      # then make the argument the list
        table_list="$OPTARG"
      else                      # Secondary encounter: Append the arg-
        table_list=${table_list},"$OPTARG"  # ument to existing list
      fi
      ;;
    u)
      errmsg Received -u option with param: "$OPTARG"
      if [ "$user_list" = "" ]  # If first encounter of this option
      then                      # then make the argument the list
        user_list="$OPTARG"
      else                      # Secondary encounter: Append the arg-
        user_list=${user_list},"$OPTARG"    # ument to existing list
      fi
      ;;
    a)
      errmsg Received -a option with param: "$OPTARG"
      if [ "$perm_list" = "" ]  # If first encounter of this option 
      then                      # then make the argument the list
        perm_list="$OPTARG"
      else                      # Secondary encounter: Append the arg-
        perm_list=${perm_list},"$OPTARG"  # ument to existing list
      fi
      ;;
#
    T)
      if [ "$n_table_list" = "" ] # If first encounter of this option 
      then                      # then make the argument the list
        n_table_list="$OPTARG"
      else                      # Secondary encounter: Append the arg-
        n_table_list=${n_table_list},"$OPTARG" # ument to existing list
      fi
      ;;
    U)
      errmsg Received -U option with param: "$OPTARG"
      if [ "$n_user_list" = "" ] # If first encounter of this option 
      then                      # then make the argument the list
        n_user_list="$OPTARG"
      else                      # Secondary encounter: Append the arg-
        n_user_list=${n_user_list},"$OPTARG" # ument to existing list
      fi
      ;;
    A)
      errmsg Received -A option with param: "$OPTARG"
      if [ "$n_perm_list" = "" ] # If first encounter of this option 
      then                      # then make the argument the list
        n_perm_list="$OPTARG"
      else                      # Secondary encounter: Append the arg-
        n_perm_list=${n_perm_list},"$OPTARG" # ument to existing list
      fi
      ;;
    r)
      errmsg Received -r option
      grant_flag=$NO
      ;;
    *)
      echo Unrecognized option: $cparm 1>&2
      usage
      exit 1
      ;;
    esac
  done
}
#
process_params()    # Perform additional validation and setups.
{
  if [ $help_flag -eq $YES ]
  then              # Just wanted a help page?
    usage           # Well, you got it.
    exit 0          # Goodbye
  fi

  # Option: -d (Specify database. Required)
  # Validate the database parameter - make sure it was given on the
  # command line
  #
  if [ -z "$database" ]
  then
    echo Database not specified
    usage
    exit 2
  fi

  # Option: -t (Specify a list of tables)
  #
  TABLE_CLAUSE="--"         # Assume not supplied, then check it
  if [ -n "$table_list" ]   # Was a list of tables given?
  then                      # Build clause of table names
    TABLE_CLAUSE="and tabname in $(make_in_list $table_list)"
  fi    # End -t Option

  # Option: -u (Specify a list of user names)
  #
  USER_CLAUSE="--"          # Start as useless clause
  if [ -n "$user_list"  ]   # Was a list of users given?
  then                      # Build clause of user names
    USER_CLAUSE="and grantee in $(make_in_list $user_list)"
  fi    # End -u Option

  # Option: -a (Specify a list of permisions)
  #
  PERM_CLAUSE="--"          # Start as useless clause
  if [ -n "$perm_list"  ]   # Was a list of permissions given?
  then                      # Build clause of permission names
    PERM_CLAUSE="and permission in $(make_in_list $perm_list)"
  fi    # End -a Option

  # Option: -T (Specify a negated list of tables)
  #
  N_TABLE_CLAUSE="--"       # Assume not supplied, then check it
  if [ -n "$n_table_list" ] # Was a list of tables given?
  then                      # Build clause of table names
    N_TABLE_CLAUSE="and tabname not in $(make_in_list $n_table_list)"
  fi    # End -T Option
#
  # Option: -U (Specify a negated list of user names)
  #
  N_USER_CLAUSE="--"        # Start as useless clause
  if [ -n "$n_user_list"  ] # Was a list of users given?
  then                      # Build clause of user names
    N_USER_CLAUSE="and grantee not in $(make_in_list $n_user_list)"
  fi    # End -U Option

  # Option: -A (Specify a negated list of permisions)
  #
  N_PERM_CLAUSE="--"        # Start as useless clause
  if [ -n "$n_perm_list"  ] # Was a list of permissions given?
  then                      # Build clause of permission names
    N_PERM_CLAUSE="and permission not in $(make_in_list $n_perm_list)"
  fi    # End -A Option
}
#
# Program execution begins here
#
init_program        # Initialize variables, lists and arrays
parse_params $*     # Flag whatever options the user entered
process_params      # Setup strings based on the user's options

# Start setting up the SQL.  Database  authorizations first.
# Start with the template with place-holders for parts of the query
#
cat >$DB_TEMPLATE <<%%
select _PERM_ permission,
       username grantee,    -- Use grantee to re-use clauses
       usertype auth_flag
  from sysusers
 where usertype = _UTYPE_
%%

SEDFILE="/tmp/$program-t.$$.sed"    # Sed script file to overwrite alot

# Loop to generate correct SQL to get all database-level permissions:
#
for db_num in $db_index_list        # Turn above template file into
do                                  # useful SQL
  cat >$SEDFILE <<%%
  s/_PERM_/${db_perm[$db_num]}/
  s/_UTYPE_/${db_pattern[$db_num]}/
%%
  sed -f $SEDFILE $DB_TEMPLATE >>$DB_SQL    # Filter/replace patterns
  if [ $db_num -lt $max_db_num ]    # If not yet on last array entry
  then                              # combine most recent SQL with
    echo UNION >>$DB_SQL            # next SQL I will generate
  fi
done

# Now the last clause on the above-generated, unioned SQL:
#
cat <<%% >>$DB_SQL
  into temp temp_dbauths with no log
;
%%

# OK, I have done the database level privileges; now for table level
#
cat >$TAB_TEMPLATE <<%%
select _PERM_ permission,
       a.grantee,
       t.tabname,
       a.grantor,
       a.tabauth[_POS_,_POS_] auth_flag
  from systabauth a, systables t
 where a.tabid = t.tabid
   and a.tabauth[_POS_,_POS_] matches _PATT_
   and t.tabid >= 100
%%
#
# Loop to generate the correct SQL for all table authorizations
# Plan:
#  o Generate a SED command file for each permission type 
#  o Run the template through the sed script, append to the SQL
#
for tp_num in $tp_index_list
do
  cat >$SEDFILE <<%%    # Refresh the sed script
  s/_PERM_/${tab_perm[$tp_num]}/g
  s/_POS_/$tp_num/g
  s/_PATT_/${tab_pattern[$tp_num]}/g
%%
  sed -f $SEDFILE $TAB_TEMPLATE >>$TAB_SQL # Filter/replace the patterns
  if [ $tp_num -lt $max_tp_num ]    # Not yet on last entry of array
  then
    echo UNION >>$TAB_SQL           # combine it with next query
  fi
done
cat <<%% >>$TAB_SQL     # I still have something to add to the SQL
  into temp temp_tabauths with no log
;
%%

# OK, I have generated SQL to get table-level permissions from catalog
# systabauth. Now to do the same for column level permissions from
# catalog syscolauth.
#
cat >$COL_TEMPLATE <<%%
select  _PERM_ permission,
        grantee,
        colname, tabname,
        grantor,
        colauth[_POS_,_POS_] auth_flag
  from systables t, syscolumns c, syscolauth ca
 where  t.tabid = c.tabid
   and  t.tabid = ca.tabid
   and  c.colno = ca.colno
   and  ca.colauth[_POS_,_POS_] matches _PATT_
   and  t.tabid >= 100
%%
#
for cp_num in $cp_index_list    # Loop up arrays of column info
do
  cat >$SEDFILE <<%%    # Refresh the sed script (again)
  s/_PERM_/${col_perm[$cp_num]}/g
  s/_POS_/$cp_num/g
  s/_PATT_/${col_pattern[$cp_num]}/g
%%
  sed -f $SEDFILE $COL_TEMPLATE >>$COL_SQL # Filter/replace the patterns
  if [ $cp_num -lt $max_cp_num ]    # If this is not last entry of array
  then
    echo UNION >>$COL_SQL           # combine it with next query
  fi
done
cat <<%% >>$COL_SQL     # I still have something to add to the SQL
  into temp temp_colauths with no log
;
%%

rm $SEDFILE             # Remove last incarnation of SED script file

# Note: All SQL scripts above will be augmented in the following step.
#
# Now, the SQL scripts only create temp tables. We need to use those
# temp tables to produce the desired permissions info to the users.
# Note that I have not yet made use of the TABLE_CLAUSE and USER_CLAUSE
# that I went to such trouble to set up.  Now's my chance.
# Also, if the user specified the -r option, I should generate REVOKE
# commands instead of GRANT commands. I make that decision here.
#
if [ $grant_flag -eq $YES ]     # User requested the default GRANT
then
  cat >>$DB_SQL <<%%            # Generate DB-level grant commands
  unload to $DB_UNL delimiter "-"
  select "grant " || trim(permission)
      || " to " || trim(grantee) || " ;"
    from temp_dbauths
   where auth_flag matches "[DRC]"
     $USER_CLAUSE
     $N_USER_CLAUSE
     $PERM_CLAUSE
     $N_PERM_CLAUSE
  ;
%%
  cat >>$TAB_SQL <<%%           # Generate table-level grant commands
  unload to $TAB_UNL delimiter "-"
  select "grant " || trim(permission)
      || " on " || trim(tabname)
      || " to " || trim(grantee)
      || " as " || trim(grantor) || " ;"
    from temp_tabauths
   where auth_flag matches "[suidxar]"
     $TABLE_CLAUSE
     $N_TABLE_CLAUSE
     $USER_CLAUSE
     $N_USER_CLAUSE
     $PERM_CLAUSE
     $N_PERM_CLAUSE
  union
  select "grant " || trim(permission)
      || " on " || trim(tabname)
      || " to " || trim(grantee)
      || " as " || trim(grantor)
      || " with grant option ;"
    from temp_tabauths
   where auth_flag matches "[SUIDXAR]"
     $TABLE_CLAUSE
     $N_TABLE_CLAUSE
     $USER_CLAUSE
     $N_USER_CLAUSE
     $PERM_CLAUSE
     $N_PERM_CLAUSE
  ;
%%
  cat >>$COL_SQL <<%%           # Generate column-level grant commands
  unload to $COL_UNL delimiter "-"
  select "grant " || trim(permission) || "(" || trim(colname) || ")"
                  || " on " || trim(tabname)
                  || " to " || trim(grantee)
                  || " as " || trim(grantor) || " ;"
    from temp_colauths
    where auth_flag matches "[sur]"
     $TABLE_CLAUSE
     $N_TABLE_CLAUSE
     $USER_CLAUSE
     $N_USER_CLAUSE
     $PERM_CLAUSE
     $N_PERM_CLAUSE
  union
  select "grant " || (permission) || "(" || trim(colname) || ")"
                  || " on " || trim(tabname)
                  || " to " || trim(grantee)
                  || " as " || trim(grantor)
                  || " with grant option ;"
    from temp_colauths
    where auth_flag matches "[SUR]"
     $TABLE_CLAUSE
     $N_TABLE_CLAUSE
     $USER_CLAUSE
     $N_USER_CLAUSE
     $PERM_CLAUSE
     $N_PERM_CLAUSE
  ;
%%
#
else                            # User requested REVOKE commands
  cat >>$DB_SQL <<%%            # Generate DB-level revoke commands
  unload to $DB_UNL delimiter "-"
  select "revoke " || trim(permission)
      || " from " || trim(grantee) || " ;"
    from temp_dbauths
   where auth_flag matches "[DRC]"
     $USER_CLAUSE
     $N_USER_CLAUSE
     $PERM_CLAUSE
     $N_PERM_CLAUSE
  ;
%%
#
  cat >>$TAB_SQL <<%%           # Generate revoke on table commands
  unload to $TAB_UNL delimiter "-"
  select "revoke " || trim(permission)
      || " on " || trim(tabname)
      || " from " || trim(grantee) || " ;"
    from temp_tabauths
   where auth_flag matches "[suidxarSUIDXAR]"
     $TABLE_CLAUSE
     $N_TABLE_CLAUSE
     $USER_CLAUSE
     $N_USER_CLAUSE
     $PERM_CLAUSE
     $N_PERM_CLAUSE
  ;
%%
  # Note - There is currently no syntax in SQL for revoking a column-
  # level privelege. Hence, for tables where column privs were detected
  # we need only one comnmand - to revoke the privelege on the table
  # from that user. Hence, the "unique" qualifier and the commented-out
  # column name.
  #
  cat >>$COL_SQL <<%%           # Generate revoke on column commands
  unload to $COL_UNL delimiter "-"
  select unique 
         "revoke " || trim(permission) --|| "(" || trim(colname) || ")"
      || " on " || trim(tabname)
      || " from " || trim(grantee) || " ;"
    from temp_colauths
    where auth_flag matches "[surSUR]"
     $TABLE_CLAUSE
     $N_TABLE_CLAUSE
     $USER_CLAUSE
     $N_USER_CLAUSE
     $PERM_CLAUSE
     $N_PERM_CLAUSE
  ;
%%
fi  # if [ $grant_flag -eq $YES ]
#
# Moment of truth: Send the generated SQL to the engine
# (Kinda anti-climactic, isn't it? ;-)
#
cat $DB_SQL $TAB_SQL $COL_SQL | dbaccess $database - 

# Data has been unloaded. It needs a bit of processing:
# - Get rid of the - at the end of each line
# - Sort the data as needed.
#
SED_DASH="sed s/-//"        # sed command to drop '-' at end of lines
SED_BLANK="sed /^$/d"       # sed command to delete blank lines
SORT_DBP="sort +3 -4 +1 -2" # Sort command for db-level permissions
SORT_TAB="sort +3 -4 +5 -6 +1 -2"   # Sort for table-level perms

# First output db-level permissions:
#
cat $DB_UNL | \
    $SED_DASH | $SORT_DBP | $SED_BLANK | beautify-unl.sh -db

# Next, output table & column permissions
#
cat $TAB_UNL $COL_UNL | \
    $SED_DASH | $SORT_TAB | $SED_BLANK | beautify-unl.sh -db

# Finished. Get rid of the temp files I created.
#
cleanup
# ====================================================================
