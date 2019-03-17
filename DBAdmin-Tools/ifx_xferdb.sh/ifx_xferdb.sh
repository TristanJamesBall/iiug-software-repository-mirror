#!/bin/ksh
#
# ifx_xferdb.sh: Export a database using external tables with PIPES to a target
#	         database on either the same instance or another IDS instance 
#                (on same or different node). 
#                This script is platform and endian independent. 
#                NOT TESTED/SUPPORTED FOR WINDOWS/MAC-OS CURRENTLY.
#
# Author: Santosh Sajip
#
# args: <source_dbname> <target_dbname> [<target_informixserver>]
#
#       source_dbname: database name to be exported.
#       target_dbname: target database name.
#       target_informixserver: [optional] specified only if target database is 
#                              on a different INFORMIXSERVER.
#                              omit if source and target are on same instance.
#
# Description: 1. Creates database on target (if user specifies) with NO 
#                 LOG (search for LOG_STR if you need to change this default 
#                 mode).
#              2. Create all database objects (if user specifies).
#              3. Disables indexes, constraints, triggers on target 
#              4. Loads all the tables on the target server using external 
#                 tables and PIPES.
#              5. Re-enables indexes, constraints, triggers.
#
# REQUIREMENTS/LIMITATIONS:
#       1. *** Search for TODO in this script to change settings. ***
#       2. Assumes local and target instances are online.
#       3. Assumes dbspaces with same size as local are created on target.
#       4. sqlhosts files should contain the remote_informixserver entry and
#          the source server should be trusted for user informix on remote.
#       5. Does not handle SQL errors.
#       6. IDS creates 1 FIFO VP by default. This script runs onmode -p +N fifo 
#          to add N fifovps on the source where max(N) = 4.
#          Run this on the remote manually before starting this script.
#       7. Uses delimited format for tables with blobs and collection types, 
#	   else uses informix binary.
#       8. Supports Informix-XPS as source server.
#
#  WARNING: If you see cpus being pegged, decrease the value in the NUM_CPUVPS 
#  macro below.
#
#

LOCAL_MKNOD=mknod
RSH=rsh
####################################################################
## *** TODO: Change these based on your configuration ***
####################################################################
## remote mknod path
REMOTE_MKNOD=/bin/mknod
TIME="time -p"

# target database created (if user requests) in this dbspace
DB_DBSPACE="rootdbs"

# number of disable constraints attempts, increase if last run of
# disable returns 892 errors due to primary key/referential key
# constraint dependencies.
DISABLE_ATTEMPTS=3
####################################################################

error()
{
  echo "Error: $@" 1>&2
  exit 1
}

if [ "$#" -lt 2 ]
then
  echo
  echo "Usage: $0 <source_dbname> <target_dbname> [<target_informixserver>]"
  echo
  echo "       source_dbname: database name to be exported"
  echo "       target_dbname: target database name"
  echo "       target_informixserver: only if different that current INFORMIXSERVER"
  echo
  exit 1
fi

if [ `id | awk '{print $1;}' |  cut -d\( -f 2 | cut -d\) -f 1` != "informix" ]
then
  error "You need to run this script as user informix"
fi

MY_PID=$$

touch caniwrite.$MY_PID 2> /dev/null
if [ -f caniwrite.$MY_PID ]
then
   rm -f caniwrite.$MY_PID 2> /dev/null
else 
   error "Current directory does not have write permissions for informix"
fi

## Arguments.
src_dbname=$1
dest_dbname=$2
REMOTE_INFORMIXSERVER=$3

## source and target dbname cannot be same on the same instance
if [ $src_dbname = $dest_dbname -a "x$REMOTE_INFORMIXSERVER" = "x" ]
then 
  error "Source and target database name cannot be same on the same instance"
fi

if [ "x$INFORMIXSQLHOSTS" = "x" ]
then
  SQLHOSTS=$INFORMIXDIR/etc/sqlhosts
else
  SQLHOSTS=$INFORMIXSQLHOSTS
fi


if [ "x$REMOTE_INFORMIXSERVER" = "x" ]
then
    REMOTE_INFORMIXSERVER=""
    REMOTE_NODE=""
    REMCMD=""
else
    REMOTE_NODE=`grep "^$REMOTE_INFORMIXSERVER[	, ].*" $SQLHOSTS | awk '{print $3}'`
    REMCMD="$RSH $REMOTE_NODE -n" 
    REMOTE_INFORMIXSERVER="@$3"
fi


#if [ ! -f $LOCAL_MKNOD -o ! -f $RSH ]
#then
#   error "Edit script to change LOCAL_MKNOD or RSH PATH on local host!"
#fi

if [ "x$REMOTE_NODE" != "x" ]
then
    MKNOD_EXISTS=`$REMCMD '[ -f '$REMOTE_MKNOD' ] && echo 1' 2> /dev/null`
else
    MKNOD_EXISTS=`[ -f $REMOTE_MKNOD ] && echo 1`
fi

if [ "x${MKNOD_EXISTS}" != "x1" ]
then 
    echo "Error either due to:"
    echo "1. Edit script to change REMOTE_MKNOD <${REMOTE_MKNOD}> on remote node OR "
    echo "2. Ensure that the source node is trusted on remote node for user informix"
    exit 1
fi


IS_XPS=`onstat - | grep "Parallel Server"`
if [ "x$IS_XPS" = "x" ]
then 
  IS_XPS=0
else
  IS_XPS=1
fi

## Create as many PIPES as the num of cpuvps limited to 4 pipes.
## *** TODO: Hardcode NUM_CPUVPS here if cpu is pegged ***
if [ "$IS_XPS" = "0" ]
then
    DISK="DISK"
    PIPE="PIPE"
    VPCLASS=`onstat -c |grep "^VPCLASS[	, ].*cpu" | awk '{print $2}'` 
    if [ -z $VPCLASS ] 
    then 
       NUM_CPUVPS=1
    else 
       NUM_CPUVPS=`expr $VPCLASS : '.*num=\(.*\),' `
       if [ $NUM_CPUVPS -gt 4 ]
       then
          NUM_CPUVPS=4
       fi
    fi
    # Add FIFO VPS upto CPUVPS+1; need atleast 2 fifo vps
    FIFO_CNT=`onstat -g glo | grep fifo | wc -l`
    FIFO_CNT=`expr $FIFO_CNT - 1`        # onstat outputs 1 extra line
    if [ $FIFO_CNT -lt ${NUM_CPUVPS} -o $FIFO_CNT -eq 1 ]
    then
       onmode -p +`expr $NUM_CPUVPS - $FIFO_CNT + 1` fifo
    fi
else
    ## XPS does not support onmode -p to add FIFO vp. 
    DISK="DISK:1"
    PIPE="PIPE:1"
    NUM_CPUVPS=`onstat -c |grep "^NUMCPUVPS[	, ].*" | awk '{print $2}'` 
    if [ $NUM_CPUVPS -gt 4 ]
    then
        NUM_CPUVPS=4
    fi
    FIFO_CNT=`onstat -g glo | grep fifo | wc -l`
    FIFO_CNT=`expr $FIFO_CNT - 1`        # onstat outputs 1 extra line
    if [ $FIFO_CNT -lt ${NUM_CPUVPS} ]
    then
      error "Set NUMFIFOVPS to $NUM_CPUVPS in onconfig and bounce the source server"
    fi
fi


rm -f ifx_xferdb.log
exec 2>&1 >> ifx_xferdb.log | tee

## Create a temporary staging directory under /tmp
## WARNING: Do not change this as it removes all files from this directory!!
LOAD_DIR=/tmp/exportdb.$MY_PID
/bin/rm -rf $LOAD_DIR
mkdir -p $LOAD_DIR

if [ "x$REMOTE_NODE" != "x" ]
then
    $REMCMD "/bin/rm -rf $LOAD_DIR" 2> /dev/null
    $REMCMD "mkdir -p $LOAD_DIR" 2> /dev/null
fi


echo
echo " .. Starting export/import for ${src_dbname}$REMOTE_INFORMIXSERVER on node $REMOTE_NODE with $NUM_CPUVPS threads ......"

## Get the logging flag
dbaccess -e sysmaster<<EOF > /dev/null 2>&1
set isolation to dirty read;
unload to $LOAD_DIR/dbflag.${MY_PID} select  hex(flags) from sysdatabases where name = "$src_dbname";
EOF

IS_LOGGED=`cut -b10 $LOAD_DIR/dbflag.$MY_PID`
/bin/rm -f $LOAD_DIR/dbflag.$MY_PID


CreateSchema()
{
## Use dirty read isolation for dbschema only if the database is logged
## Database in XPS is always logged.

if [ $IS_XPS = "1" ]
then
    dbschema -q -R -d $src_dbname -ss $LOAD_DIR/${src_dbname}.${MY_PID}.sql
elif [ $IS_LOGGED = "0" ]
then
    dbschema -q -d $src_dbname -ss $LOAD_DIR/${src_dbname}.${MY_PID}.sql
else
    ## Also includes the dbspaces/chunks creation (-c)
    #dbschema -q -d ${src_dbname} -it DR -ss -c $LOAD_DIR/${src_dbname}.${MY_PID}.sql
    dbschema -q -d ${src_dbname} -it DR -ss $LOAD_DIR/${src_dbname}.${MY_PID}.sql
    if [ $IS_LOGGED = "1" ]
    then
        LOG_STR="with log ";
    elif [ $IS_LOGGED = "3" ]
    then
        LOG_STR="with buffered log";
    elif [ $IS_LOGGED = "5" ]
    then
        LOG_STR="with log mode ansi";
    fi
fi

echo " .. Creating database on target ..... "

IS_LOGGED="0"

if [ "x$REMOTE_NODE" != "x" ]
then
    CONNECT_STRING="connect to '$REMOTE_INFORMIXSERVER'"
else
    CONNECT_STRING=""
fi

## TODO: Comment this line if you want to change the (no log) database logging.
LOG_STR=""

## Create the remote database.
dbaccess -e <<EOF >> ifx_xferdb.log 2>&1

$CONNECT_STRING;
create database $dest_dbname $LOG_STR in $DB_DBSPACE; 
EOF


echo " .. Creating database objects on target ..... "

## Create all the database objects.
dbaccess -e ${dest_dbname}$REMOTE_INFORMIXSERVER $LOAD_DIR/${src_dbname}.${MY_PID}.sql  >> ifx_xferdb.log 2>&1
}


print -n " .. Create database and its objects on target? Enter y or n [default=n]: "
read reply

if [ "$reply" != "y" -o "x$reply" = "x" ]
then
  echo " .. Skipping schema creation on remote ....."
else 
  CreateSchema
fi


## Get a list of all the tables in the database.
#dbaccess -e <<EOF >> ifx_xferdb.log 2>&1
dbaccess -e <<EOF  > /dev/null 2>&1
 database $src_dbname; 
-- SET ISOLATION TO DIRTY READ;

 drop table _alltabs_;
 SELECT TRIM(tabname) tabname, tabid
 FROM systables 
 WHERE tabid > 99 and tabtype = 'T'
 order by tabid
 INTO EXTERNAL _alltabs_ 
 USING (datafiles('${DISK}:$LOAD_DIR/_ifx_tabnames.unl'));
EOF

echo " .. Disabling indexes, triggers, constraints on all tables ..... "

## Disable the constraints so INSERT can proceed without errors
## Depending on the sequence of the tabnames, some may fail.
## We'll run it again to rerun on the failed ones the next time.

cnt=1
while [ $cnt -le $DISABLE_ATTEMPTS ]
do
   for i in `cat $LOAD_DIR/_ifx_tabnames.unl`
   do
       TABNAME=`echo $i | awk -F'|' '{print $1}'`
       dbaccess -e <<! >> ifx_xferdb.log 2>&1
          database ${dest_dbname}$REMOTE_INFORMIXSERVER;
          set indexes, triggers, constraints for $TABNAME disabled;
!
   done
   cnt=`expr $cnt + 1`
done

createpipes()
{
TAB=$1
## Create as many pipes as num_cpuvps.
cnt=1
while [ $cnt -le $NUM_CPUVPS ]
do
    PIPE_NAME="${LOAD_DIR}/${TAB}_p_$cnt"
    $REMCMD $REMOTE_MKNOD ${PIPE_NAME}_dest p 2> /dev/null
    /bin/rm -f ${PIPE_NAME}_src
    $LOCAL_MKNOD ${PIPE_NAME}_src p
    cnt=`expr $cnt + 1`

    # for large #cpuvps (>6), sometime rsh fails if there is no sleep here?
    # sleep 1
done
}

## Start the real pipe read/write process
startpipes()
{
TAB=$1
cnt=1

# Put the read/write of pipe in background
while [ $cnt -le $NUM_CPUVPS ]
do
    PIPE_NAME="$LOAD_DIR/${TAB}_p_$cnt"

    if [ "x$REMOTE_NODE" != "x" ]
    then
        # TODO: Vanilla version not using gzip
        # cat ${PIPE_NAME}_src | $RSH $REMOTE_NODE cat ">>" ${PIPE_NAME}_dest &  # 2> /dev/null & 
        # Equivalent version that uses gzip; choose the one which is faster
        cat ${PIPE_NAME}_src | gzip -9 | $RSH $REMOTE_NODE 'gunzip | cat >> '${PIPE_NAME}_dest'' 2> /dev/null &
    else
        cat ${PIPE_NAME}_src > ${PIPE_NAME}_dest &
    fi

    cnt=`expr $cnt + 1`
done

cnt=1
## Wait for all pipes to be activated; 
## not having this causes load transfer to fail.
while [ $cnt -le $NUM_CPUVPS ]
do
    if [ "x$REMOTE_NODE" != "x" ]
    then
        RET_CODE=`$REMCMD '[ -p '$LOAD_DIR/${TAB}_p_${cnt}_dest' ] && echo 1' 2> /dev/null`
    else
        RET_CODE=`[ -p $LOAD_DIR/${TAB}_p_${cnt}_dest ] && echo 1`
    fi
    if [ "x${RET_CODE}" != "x1" ]
    then 
       sleep 1
       continue
    fi
    cnt=`expr $cnt + 1`
done

}

##########################################################################
## Start the database transfer process using PIPES
##########################################################################
for i in `cat $LOAD_DIR/_ifx_tabnames.unl`
do
    TABNAME=`echo $i | awk -F'|' '{print $1}'`
    echo " .. Working on table $TABNAME ..... "

    createpipes $TABNAME

    ## Decide on the format - DELIMITED (blobs/collections) or INFORMIX binary.
    if [ "$IS_XPS" = "0" ]
    then 
       dbaccess -e <<!  > /dev/null 2>&1
          DATABASE $src_dbname;

          -- Cannot use binary mode if this table has byte/text/blob/smarblob 
	  -- or collection columns.
          unload to $LOAD_DIR/${TABNAME}.cols
               select count(*)::int from syscolumns a, systables b 
               where a.tabid = b.tabid and b.tabname = "${TABNAME}" and
                     (a.coltype in (11,12) or a.extended_id in (10,11));

          unload to $LOAD_DIR/${TABNAME}.collections
               select count(*)::int from syscolumns a, systables b 
               where a.tabid = b.tabid and b.tabname = "${TABNAME}" and
                     (a.coltype in (19,20,21,23));
!

       HAS_BLOB=`cat $LOAD_DIR/${TABNAME}.cols | awk -F'|' '{print $1}'`
       HAS_COLLECTION=`cat $LOAD_DIR/${TABNAME}.collections | awk -F'|' '{print $1}'`

       ## Use Informix binary only if the table has no blob/collection columns.
       if [ $HAS_BLOB -ge "1" -o $HAS_COLLECTION -ge "1" ]
       then
          FORMAT=" " 
       else
          FORMAT=", FORMAT 'informix'"
       fi
    else
       dbaccess -e <<!  > /dev/null 2>&1
          DATABASE $src_dbname;

          -- Cannot use binary mode if this table has byte/text.
          unload to $LOAD_DIR/${TABNAME}.cols
               select count(*) from syscolumns a, systables b 
               where a.tabid = b.tabid and b.tabname = "${TABNAME}" and
                     a.coltype in (11,12);
!
       HAS_BLOB=`cat $LOAD_DIR/${TABNAME}.cols | awk -F'|' '{print $1}'`
       ## Use Informix binary mode only if the table does not have blobs.
       if [ $HAS_BLOB -ge "1" ]
       then
	  FORMAT=" "
       else 
          FORMAT=", FORMAT 'informix'"
       fi
       HAS_COLLECTION="0"
    fi

    ## TODO: If needed, hardcode DELIMITED format for all tables by
    ## uncommenting following line.
    ## FORMAT=""

    ## Kill any orphaned/left-over PIPE read/write processes on source and target nodes.
    ps -ef | grep ${TABNAME}_p_ | awk '{print $2}' | xargs kill -9 2> /dev/null
    if [ "x$REMOTE_NODE" != "x" ]
    then
         PIDS=`$REMCMD "ps -ef | grep ${TABNAME}_p_ | grep -v grep " 2> /dev/null | awk '{print $2}' `
         if [ "x$PIDS" != "x" ]
         then 
	    $REMCMD "echo "$PIDS" | xargs kill -9"  2> /dev/null
         fi
    fi

    ## Start the real pipe read/write process in background. 
    startpipes $TABNAME

   /bin/rm -f testfile.${MY_PID}

   ## PDQ not supported for Collection datatype
   if [ $HAS_COLLECTION -ge "1" ]
   then 
      COMM="drop table _${TABNAME}_ext"
   else
      COMM="set pdqpriority 90; drop table _${TABNAME}_ext"
   fi

   ## Run target load in background as INSERT will block until the 
   ## pipe is written to.
   ## Take an exclusive lock so deluxe loads are faster.
   dbaccess -e <<EOF >> ifx_xferdb.log 2>&1 &
          database ${dest_dbname}$REMOTE_INFORMIXSERVER;
	  ${COMM};
	  create EXTERNAL TABLE  _${TABNAME}_ext sameas ${TABNAME} USING
	  (DATAFILES('PIPE:$LOAD_DIR/${TABNAME}_p_%r(1..$NUM_CPUVPS)_dest') ${FORMAT} );
          lock table $TABNAME in exclusive mode;
!touch testfile.${MY_PID}
          insert into $TABNAME select * from _${TABNAME}_ext;
EOF

    ## Wait till the above INSERT starts executing
    while [ true ] 
    do
	if [ ! -f "testfile.${MY_PID}" ]
	then
	    sleep 1
	    continue
	else
	    break
	fi
    done
    
    sleep 1
    /bin/rm -f testfile.${MY_PID}

    ## Execute the transfer of data using PDQ.
    $TIME dbaccess -e <<! >> ifx_xferdb.log 2>&1
	  database $src_dbname;
          set pdqpriority 90;
          drop table _${TABNAME}_ext;
          create EXTERNAL TABLE  _${TABNAME}_ext sameas ${TABNAME} USING
          (DATAFILES('${PIPE}:$LOAD_DIR/${TABNAME}_p_%r(1..$NUM_CPUVPS)_src') ${FORMAT} );
          INSERT INTO _${TABNAME}_ext SELECT * from $TABNAME;
!

    ## Wait for the xfer to finish; 
    ## MY_TOODO: this can be changed to run multiple loads concurrently?
    wait

done  # For each table

echo " .. Enabling indexes, triggers, constraints on all tables ..... "

## Enable the constraints.
cnt=1
while [ $cnt -le 1 ]
do
   for i in `cat $LOAD_DIR/_ifx_tabnames.unl`
   do
       TABNAME=`echo $i | awk -F'|' '{print $1}'`
       $TIME dbaccess -e <<! >> ifx_xferdb.log 2>&1
          database ${dest_dbname}$REMOTE_INFORMIXSERVER;
          set pdqpriority 90;
          set indexes, triggers, constraints for $TABNAME enabled;
!
   done
   cnt=`expr $cnt + 1`
done

echo " .. Doing cleanup work ..... "

## Clean up.
## Drop the external tables from both ends ##
for i in `cat $LOAD_DIR/_ifx_tabnames.unl`
do
  TABNAME=`echo $i | awk -F'|' '{print $1}'`

dbaccess -e <<! >> ifx_xferdb.log 2>&1
  database $src_dbname;
  DROP TABLE _${TABNAME}_ext;
  database ${dest_dbname}$REMOTE_INFORMIXSERVER;
  DROP TABLE _${TABNAME}_ext;
!
done  # For each table

dbaccess -e $src_dbname <<! >> ifx_xferdb.log 2>&1
 DROP TABLE _alltabs_;
!

## Cleanup the staging directory.
/bin/rm -rf $LOAD_DIR
if [ "x$REMOTE_NODE" != "x" ]
then
    $RSH $REMOTE_NODE /bin/rm -rf $LOAD_DIR 2> /dev/null
fi

echo " .. Export of database $src_dbname done. "
echo " .. Check ifx_xferdb.log for any errors; ignore drop table errors ..... "

