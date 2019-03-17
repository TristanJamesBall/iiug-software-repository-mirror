#!/bin/ksh
###########################################################################
#
# Monitor - cpu collection script
#
# This script collects cpu usage statistics for an AIX server
#
# This was a quick solution for someone wanting apprximate system activity
#
# Copyright © 1998,1999 Firmdata Systems Limited
#
###########################################################################
#

_DATE_=`date +%y%m%d`
_LOGDIR_=/tmp
_LOGFILE_=${_LOGDIR_}/mon_sys_${_DATE_}.log
_HOST_=`hostname`
_SYSFILE_=/tmp/syshist.$$

vmstat 1 2|tail -1 > ${_SYSFILE_}

_RUNQ_=`awk '{print $1}' ${_SYSFILE_}`
_AVM_=`awk '{print $3}' ${_SYSFILE_}`
_FRE_=`awk '{print $4}' ${_SYSFILE_}`
_USR_=`awk '{print $14}' ${_SYSFILE_}`
_SYS_=`awk '{print $15}' ${_SYSFILE_}`
_IDLE_=`awk '{print $16}' ${_SYSFILE_}`
_WAIT_=`awk '{print $17}' ${_SYSFILE_}`

rm ${_SYSFILE_}

$INFORMIXDIR/bin/dbaccess - >> ${_LOGFILE_} 2>&1 <<!
DATABASE monitor;

BEGIN WORK;

INSERT INTO
   syshist
VALUES
  (0,
   TODAY,
   CURRENT HOUR TO MINUTE,
   '${_HOST_}',
   '${_USR_}',
   '${_SYS_}',
   '${_IDLE_}',
   '${_WAIT_}',
   '${_AVM_}',
   '${_FRE_}',
   '${_RUNQ_}'
  );

COMMIT;
!
  
exit
