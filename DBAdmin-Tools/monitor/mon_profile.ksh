#!/bin/ksh
###############################################################################
#
# Database Monitor table profile collection script
#
# This script collects table and server profile data 
#
# This script assumes INFORMIXDIR, INFORMIXSERVER and ONCONFIG are set
#
# Copyright © 2000,2001 Firmdata Systems Limited
#
###############################################################################
#

_DATE_=`date +%y%m%d`
_LOGDIR_=/tmp
_LOGFILE_=${_LOGDIR_}/mon_profile_${_DATE_}.log

# Find each databases in the server and collect table statistics
for _DB_ in `$INFORMIXDIR/bin/dbaccess - 2>> ${_LOGFILE_} <<!
  DATABASE sysmaster;
  OUTPUT TO PIPE cat WITHOUT HEADINGS
  SELECT name FROM sysdatabases
  WHERE name NOT LIKE 'sys%'
    AND name != 'monitor'
    AND is_logging = 1;
! `
  do
  echo "Collecting Table profile statistics for Database ${_DB_}" >> ${_LOGFILE_}
  $INFORMIXDIR/bin/dbaccess - >> ${_LOGFILE_} 2>&1 <<!
  DATABASE monitor;

  BEGIN WORK;
  
  INSERT INTO
     profhist
  SELECT
     0 rec_no,
     TODAY log_date,
     CURRENT HOUR TO MINUTE log_time,
     DBSERVERNAME server_name,
     '${_DB_}' db_name,
     DBINFO ('DBSPACE', p.partnum) dbspace_name,
     p.tabname table_name,
     lockreqs lock_requests,
     lockwts lock_waits,
     lktouts lock_timeouts,
     isreads isam_reads,
     iswrites isam_writes,
     isrewrites isam_rewrites,
     isdeletes isam_deletes,
     bufreads buffer_reads,
     bufwrites buffer_writes,
     pagreads page_reads,
     pagwrites page_writes,
     seqscans seq_scans
  FROM
     sysmaster:sysptprof p,
     ${_DB_}:systables t
  WHERE
     dbsname = '${_DB_}'
    AND
     p.tabname = t.tabname
    AND
     t.tabid > 99
  ;

  COMMIT;
!
  done
  
# Collect server statistics
echo "Collecting Server Statistics" >> ${_LOGFILE_}
$INFORMIXDIR/bin/dbaccess - >> ${_LOGFILE_} 2>&1 <<!
DATABASE monitor;
  
BEGIN WORK;
 
SELECT
   DBSERVERNAME server_name,
   0 over_locks,
   0 fg_writes,
   0 lru_writes,
   0 chunk_writes,
   0 buff_waits,
   0 seq_scans,
   0 ix_ra,
   0 ixda_ra,
   0 da_ra,
   0 rapg_used
FROM
   systables
WHERE
   tabid = 1
INTO TEMP t_svrhist WITH NO LOG;
  
UPDATE t_svrhist SET over_locks = (SELECT value FROM sysmaster:sysprofile
  				   WHERE name = 'ovlock')
WHERE 1 = 1;
  
UPDATE t_svrhist SET fg_writes = (SELECT value FROM sysmaster:sysprofile
  				  WHERE name = 'fgwrites')
WHERE 1 = 1;
  
UPDATE t_svrhist SET lru_writes = (SELECT value FROM sysmaster:sysprofile
				   WHERE name = 'lruwrites')
WHERE 1 = 1;
  
UPDATE t_svrhist SET chunk_writes = (SELECT value FROM sysmaster:sysprofile
				     WHERE name = 'chunkwrites')
WHERE 1 = 1;
  
UPDATE t_svrhist SET buff_waits = (SELECT value FROM sysmaster:sysprofile
  				   WHERE name = 'buffwts')
WHERE 1 = 1;
  
UPDATE t_svrhist SET seq_scans = (SELECT value FROM sysmaster:sysprofile
  				  WHERE name = 'seqscans')
WHERE 1 = 1;
  
UPDATE t_svrhist SET ix_ra = (SELECT value FROM sysmaster:sysprofile
			      WHERE name = 'btradata')
WHERE 1 = 1;

UPDATE t_svrhist SET ixda_ra = (SELECT value FROM sysmaster:sysprofile
  				WHERE name = 'btraidx')
WHERE 1 = 1;

UPDATE t_svrhist SET da_ra = (SELECT value FROM sysmaster:sysprofile
			      WHERE name = 'dpra')
WHERE 1 = 1;
  
UPDATE t_svrhist SET rapg_used = (SELECT value FROM sysmaster:sysprofile
  				  WHERE name = 'rapgs_used')
WHERE 1 = 1;
  
INSERT INTO
   svrhist
SELECT
   0 rec_no,
   TODAY,
   CURRENT HOUR TO MINUTE,
   server_name,
   over_locks,
   fg_writes,
   lru_writes,
   chunk_writes,
   buff_waits,
   seq_scans,
   ix_ra,
   ixda_ra,
   da_ra,
   rapg_used
FROM
   t_svrhist;
  
DROP TABLE t_svrhist;
  
COMMIT;
!

# Reset profile statistics
$INFORMIXDIR/bin/onstat -z

exit
