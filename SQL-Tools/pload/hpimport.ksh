#!/bin/ksh
###############################################################################
# Imports large tables using HPL saved by hpexport.ksh.
# Usage: hpimport.ksh ploaddir databasename logmode (B|U|N)
# The database must have been hpexported.
#
# The dbimport is done 1st to create the database, then the schema is executed
# to create the large tables and associated objects. Last, the hpimport loads
# the large tables.
#
#

[ "$2" ] || {
    echo "Usage: $0 ploaddir databasename logmode (B|U|N)"
    exit 1
}

pload_dir=$1
dbname=$2
logmode=$3

case $logmode in
    B) logging="-l buffered";;
    U) logging="-l";;
esac

# Check for existence of the database.
dbaccess $dbname </dev/null 2>/dev/null && {
    echo "$0: $dbname exists, delete it and rerun this program."
    exit 2
}

# Check for existence of the dbexport directory.
[ -d `pwd`/${dbname}.exp ] || {
    echo "$0: The dbexport directory ${dbname}.exp does not exist"
    exit 3
}

# Speeds loads a little and index builds greatly.
export PDQPRIORITY=100 FET_BUF_SIZE=32767

# dbimport the database (small tables).
dbimport $dbname -X $logging || {
   echo "$0: dbimport failed"
   exit 4 
}

# If the schema file doesn't exist, exit.
[ -s ${dbname}_pload.exp/${dbname}.sql ] || {
    echo "$0: ${dbname}_pload.exp/${dbname}.sql nonexistent or zero size."
    exit 4
}

# Create the tables and objects for HPL.
dbaccess ${dbname} ${dbname}_pload.exp/${dbname} || {
    echo "$0: Could not run sql to create HPL loaded tables."
    exit 5
}

# hpimport the hpexported tables.
grep 'create table' ${dbname}_pload.exp/${dbname}.sql | while :
do
    # Read in the list of large tables, break when done.
    read dummy1 dummy2 tabowner dummy3 || break
    echo $dummy1 $dummy2 $tabowner

    # Split out owner from tabname.
    owner=`expr $tabowner : '\(.*\)\.'`
    tabname=`expr $tabowner : '.*\.\(.*\)'`
    name=`./create_pload.sh $dbname $tabname`

    # Load the table.
    # No exit here, redirect the oputput and check it for failures.
    onpload -j${name}L -fl 2>onpload.err || {
        echo "$0: The onpload load of $tabname failed."
    }
    # Test the HPL log for success
    grep 'Database Load Completed' /tmp/${name}L.log >/dev/null 2>&1 || {
       echo "$0: The onpload load of $tabname failed, see /tmp/${name}L.log."
    }

done
