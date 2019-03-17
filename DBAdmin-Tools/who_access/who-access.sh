#!/usr/bin/ksh
# who-access.sh - Find out who is accessing a specified table.
#
# Author: Jacob Salomon
# Date:   07/15/1999
# Credits: Original idea from a script by:
#          Rick Bernstein, <rbernste@alarismed.com>
#
# This script fills in an inadequecy in who-lock.sh: who-lock.sh can
# only detect a user's presence on a table by detecting a lock. A user
# operating in dirty read does not always leave locks; yet there is
# enough access to prevent operations like "alter table" that require
# exclusiove access.  This script corrects the oversight by using the
# output of onstat -g opn to search for threads that have the table
# open.
#
# Parameters:
#  - database:table [database:table ...]
# Displays:
#  - List of users accessing each table.
#--------------------------------------------------------------------
# getpartnum()
# Shell function to translate a datbase/table name to a partition
# number. Bear in mind that fragmented tables will yield multiple
# partition numbers - one for each fragment in a separate dbspace
# Parameters:
# - Qualified table name in form: database:table
#
getpartnum()
{
  #echo getpartnum $1
  echo $1 | tr : " " | read DBN TBN
  #echo $DBN : $TBN
  if [ "$DBN" = "" ] || [ "$TBN" = "" ]
  then
    echo Usage: $0 database:table
    exit 3
  fi
  SQL="select hex(partnum) from systabnames"
  SQL=${SQL}" where dbsname = '$DBN' and tabname = '$TBN' ;"
  #echo $SQL 1>&2
  PARTN=$(
    dbaccess sysmaster - <<%%
    output to pipe "cat " without headings
    $SQL
%%
  )
  # Partnum comes out with upper-case letters in hex. Lower the case:
  #
  if [ "$PARTN" ]           # If I got a value back from dbaccess
  then
    LCPARTN=$(echo $PARTN | tr A-F a-f)
  else
    LCPARTN="zilch"     # Make sure there is a value
  fi
  echo $LCPARTN
}
#
# show_tab_users()
#   Shell function to display all sessions that have the given table
#   open, even if no locks have been imposed.
# Parameter: 1 qualified table name
#
show_tab_users()
{
  dbstabname=$1
  set $(getpartnum $dbstabname)      # Set $* to list of partnums
  #echo $*
  if [ $1 = "zilch" ]       # If no partitions were returned
  then
    echo No partitions correspond to qualified name: $dbstabname 1>&2
    exit 2                  # File not found
  fi
  
  # Now use these partition numbers to filter the output of
  #   onstat -g opn
  # but before I can do that I need to insert -e before each one.
  #
  grepcmd="grep"
  while [ $# -gt 0 ]
  do
    grepcmd=${grepcmd}" -e $1"
    shift
  done
  #echo $grepcmd
  
  # Now here's the plan: I am doing all this with the intention of
  # getting at the thread ID's that are accessing the partition[s]
  # I will use each TID to get at its corresponding session id.
  # But more on that later.
  #
  n_threads=0               # Initialize these values for later testing.
  n_sessions=0
  tidlist=$(onstat -g opn | $grepcmd | cut -d' ' -f1|sort|uniq)
  if [ "$tidlist" != "" ]
  then                      # If I got something from that pipeline
    #echo tidlist: $tidlist
    set $(echo $tidlist)    # set up to make a grep command of results
    n_threads=$#            # Count number of threads we just got above
  fi                        # (If no result, $n_threads stays 0)
#
  if [ $n_threads -gt 0 ]
  then
    inlist="("              # Start piecing together WHERE clause
    while [ $# -gt 1 ]      # Down to but not yet including last entry
    do
      inlist=${inlist}$1,   # Append comma separator
      shift
    done
    inlist=${inlist}$1")"   # After last entry: no comma; close paren
    
    SQL2="select us_sid from sysuserthreads"
    SQL2=${SQL2}" where us_tid in $inlist ;"
    #echo $SQL2
    session_list=$(
      dbaccess sysmaster - <<%%
      output to pipe "cat " without headings
      $SQL2
%%
    )
    #echo $session_list
    
    if [ "$session_list" != "" ]    # Got something from that pipeline?
    then                            # set up for grep command of results
      set $(echo $session_list)     # Count sessions we just got above
      n_sessions=$#                 # (No result => $n_sessions stays 0)
    fi
  fi
  
  # Now form a new grep command to scan for the session-id's
  #
  if [ $n_threads -gt 0 ] && [ $n_sessions -gt 0 ]
  then
    grep_cmd="grep"
    while [ $# -gt 0 ]
    do
      grep_cmd=${grep_cmd}" -e $1"
      shift
    done
    echo Sessions accessing table: $dbstabname
    onstat -g ses|head -5|tail -2   # First output heading lines
    onstat -g ses|$grep_cmd|/usr/bin/sort +1 -2 +0 -1 -n
    # That is: Sort first on user name, then on the session-id
  else
    echo No users on database:table: $dbstabname
  fi
  echo ""               # Output a blank line
}
#
# Actual work of the script:
# Translate the database:table name to something fit for SQL
while [ $# -gt 0 ]
do
  qualtab=$1
  shift
  show_tab_users $qualtab       # Show user sessions on that table
done
