#!/bin/ksh
# Changed to /bin/ksh because sh is in different directories in various OSes.
#
##############################################################################
# create_pload.sh
#    Usage: create_pload.sh database table directory [ #files ]
#
# Creates an express load/unload job in the 'onpload' database for the table.
# Creates the 'onpload' database if it does not exist.
# Creates a device array of "#files" (1 default). The files are all in the
#  specified directory. If you desire to put the files in different places
#  (to get past the filesystem size limit) then create links to the file
#  in the specified directory before executing the load/unload jobs.
#
# Author: Gary Lively, Informix Software, Inc. - 10/03/97
#
# Modifications:
#    Please submit bug fixes, etc. to me at glively@informix.com.
#
#    GJL - 11/18/97  Added logic to support 18 character table names. The
#                    'name' column in various onpload tables is char(18)
#                    which prevents suffixing with the 'U' or 'L' for the
#                    unload/load jobname. Table names of 18 characters are
#                    reduced by either removing imbedded '_' characters or
#                    the last character is replaced with 'U' or 'L'. If this
#                    will not yield a unique name then a error is returned.
#                    The name used is echoed to stdout.
#    GJL - 03/24/98  Corrected problem with SK_QUERY value.
#    GJL - 08/21/98  Changed the session.tmpl file (column runmode) to binary
#                    mode (2) from ASCII delimited mode (130). This makes it
#                    non-portable, but 40% faster.  Change it to 130 for
#                    portability.



# MAIN

# Check usage.
[ "$2" ] || {
    echo "Usage: create_pload.sh database table directory [ #files ]"
    exit 1
}


# This function takes care of 18 character table names.
TABNAME=$2
NAME=$2
len=`echo $NAME | awk '{print length}'`

# Cut out the underscores to decrease the length.
[ $len -eq 18 ] && NAME=`echo $NAME | tr -d '_'` 

# If the length is still 18 then see if the 1st 17 chars are unique.
len=`echo $NAME | awk '{print length}'`
[ $len -eq 18 ] && {
    name17=`expr $NAME : '\(.*\).'`
    dbaccess $1 <<! 2>&1 | grep ASD | wc -l | read ntabs
        select "ASD", tabname
          from systables
         where tabname[1,17] = "$name17"
           and tabtype = 'T'
!
    # If the 1st 17 characters are unique then use them.
    if [ $ntabs -gt 1 ]
    then
        echo "$0: The tablename is too long and can't be reduced."
        exit 1
    else
        NAME=$name17
    fi
}
echo $NAME

# If the directory is not specified then exit (the compressed table name
# has been echoed.
[ "$3" ] || exit
[ -d $3 ] || {
    echo "The directory '$3' does not exist."
    exit 2
}

DIRECTORY=`echo $3 | sed 's/\//\\\\\//g'`
# Set the number of files to a default of 1.
NFILES=1
[ "$4" ] && NFILES=$4

# Try to import the onpload database, a failure means it's there.
dbimport onpload -l >/dev/null 2>&1
rm -f dbimport.out


# Check the database.
dbaccess $1 <<! >/dev/null 2>&1
!
[ $? ] || {
    echo "Database $1 not found."
    exit 3
}

# Check the table.
OWNER=`dbaccess $1 <<! 2>/dev/null | grep 'TAB' | awk '{print $2}'
select "TAB",owner from systables where tabname = "$2" and tabtype = 'T'
!
`
[ "$OWNER" ] || {
    echo "Table $2 not found."
    exit 4
}

# See if load and unload jobs for this table exist already.
dbaccess onpload <<! 2>/dev/null | grep 'EXIST' >/dev/null 2>&1  && {
select "EXIST" from device
 where name = "${NAME}L" or name = "${NAME}U"
!
    dbaccess onpload <<! >/dev/null 2>&1
        delete from formatitem where formid in
            (select formid from formats where name = "${NAME}U" or name = "${NAME}L");
        delete from mapitem    where formid in
            (select formid from maps    where name = "${NAME}U" or name = "${NAME}L");
        delete from device  where name = "${NAME}U" or name = "${NAME}L";
        delete from formats where name = "${NAME}U" or name = "${NAME}L";
        delete from maps    where name = "${NAME}U" or name = "${NAME}L";
        delete from query   where name = "${NAME}U" or name = "${NAME}L";
        delete from session where name = "${NAME}U" or name = "${NAME}L";
!
}


# Get the hostname and servername.
case `uname` in
    *SCO*) HOSTNAME=`hostname -s`;;
        *) HOSTNAME=`hostname`;;
esac
SERVERNAME=$INFORMIXSERVER

# Get the (max. of each serial key) + 1.
# Formats table
SK_FORMATL=`dbaccess onpload <<! 2>/dev/null | grep 'SK_FORMATL' | awk '{print $2 + 1}'
select "SK_FORMATL", max(formid) from formats
!
`
SK_FORMATU=`expr $SK_FORMATL + 1`

# Maps table.
SK_MAPU=`dbaccess onpload <<! 2>/dev/null | grep 'SK_MAPU' | awk '{print $2}'
select "SK_MAPU", max(formid) from maps
!
`
# If SK_MAPU is NULL make it 0.
[ "$SK_MAPU" ] || SK_MAPU=0
SK_MAPU=`expr $SK_MAPU + 1`
SK_MAPL=`expr $SK_MAPU + 1`

SK_QUERY=$SK_MAPU

# Session table.
SK_SESSIONIDL=`dbaccess onpload <<! 2>/dev/null | grep 'SK_SESSIONIDL' | awk '{print $2 + 1}'
select "SK_SESSIONIDL", max(sessionid) from session
!
`
SK_SESSIONIDU=`expr $SK_SESSIONIDL + 1`




# Device table.
FILENO=$NFILES
while [ $FILENO -gt 0 ]
do
    sed -e 's/FILENO/'$FILENO'/g' -e 's/DIRECTORY/'$DIRECTORY'/' -e 's/NAME/'$NAME'/g' -e 's/TABname/'$TABNAME'/g' device.tmpl
    FILENO=`expr $FILENO - 1` 
done >device.unl

# Formatitem table for load.
dbaccess $1 <<! 2>/dev/null | grep 'COLS' | sed -e 's/|  */|/g' -e 's/  *|/|/g' | awk '{print substr($0,5,256)}' >formatitem.unl
select "COLS${SK_FORMATL}|" a,colno,"|" b,colname,"|1|0|0|0|0||" c
  from systables t, syscolumns c
 where t.tabid = c.tabid
   and t.tabname = "$2"
   and t.tabtype = "T"
!

# Formatitem table for unload.
dbaccess $1 <<! 2>/dev/null | grep 'COLS' | sed -e 's/|  */|/g' -e 's/  *|/|/g' | awk '{print substr($0,5,256)}' >>formatitem.unl
select "COLS${SK_FORMATU}|" a,colno,"|" b,colname,"|1|0|0|0|0||" c
  from systables t, syscolumns c
 where t.tabid = c.tabid
   and t.tabname = "$2"
   and t.tabtype = "T"
!

# Format table for load.
head -1 formats.tmpl | sed -e 's/SK_FORMATL/'$SK_FORMATL'/' -e 's/NAME/'$NAME'/' >formats.unl

# Format table for unload.
tail -1 formats.tmpl | sed -e 's/SK_FORMATU/'$SK_FORMATU'/' -e 's/NAME/'$NAME'/' >>formats.unl

# Mapitem table for load.
dbaccess $1 <<! 2>/dev/null | grep 'MAPS' | sed -e 's/|  */|/g' -e 's/  *|/|/g' | awk '{print substr($0,5,256)}' >mapitem.unl
select "MAPS${SK_MAPL}|" a,colno,"|" b,colname,"|" c, colname, "|" d
  from systables t, syscolumns c
 where t.tabid = c.tabid
   and t.tabname = "$2"
   and t.tabtype = "T"
!

# Mapitem table for unload.
dbaccess $1 <<! 2>/dev/null | grep 'MAPS' | sed -e 's/|  */|/g' -e 's/  *|/|/g' | awk '{print substr($0,5,256)}' >>mapitem.unl
select "MAPS${SK_MAPU}|" a,colno,"|" b,colname,"|" c, colname, "|" d
  from systables t, syscolumns c
 where t.tabid = c.tabid
   and t.tabname = "$2"
   and t.tabtype = "T"
!

# Maps table for load.
head -1 maps.tmpl | sed -e 's/SK_MAPSL/'$SK_MAPL'/' -e 's/NAME/'$NAME'/g' -e 's/OWNER/"'$OWNER'"/' -e 's/DATABASE/'$1'/' -e 's/TABname/'$TABNAME'/g' -e 's/SK_FORMATL/'$SK_FORMATL'/' >maps.unl

# Maps table for unload.
tail -1 maps.tmpl | sed -e 's/SK_MAPSU/'$SK_MAPU'/' -e 's/NAME/'$NAME'/g' -e 's/DATABASE/'$1'/' -e 's/SK_FORMATU/'$SK_FORMATU'/' >>maps.unl

# Query table for load/unload.
sed -e 's/SK_QUERY/'$SK_QUERY'/' -e 's/NAME/'$NAME'/g' -e 's/DATABASE/'$1'/' -e 's/OWNER/"'$OWNER'"/' -e 's/TABname/'$TABNAME'/g' query.tmpl >query.unl

# Session table for load.
head -1 session.tmpl | sed -e 's/NAME/'$NAME'/g' -e 's/SK_SESSIONIDL/'$SK_SESSIONIDL'/' -e 's/DATABASE/'$1'/' -e 's/SERVERname/'$SERVERNAME'/' -e 's/HOSTname/'$HOSTNAME'/' >session.unl 

# Session table for unload.
tail -1 session.tmpl | sed -e 's/NAME/'$NAME'/g' -e 's/SK_SESSIONIDU/'$SK_SESSIONIDU'/' -e 's/DATABASE/'$1'/' -e 's/SERVERname/'$SERVERNAME'/' -e 's/HOSTname/'$HOSTNAME'/' >>session.unl 



# Load it.
for x in *.unl
do
    bn=`basename $x .unl`
    dbaccess onpload <<! >/dev/null 2>&1
        load from $x insert into $bn
!
    rm -f $x
done
