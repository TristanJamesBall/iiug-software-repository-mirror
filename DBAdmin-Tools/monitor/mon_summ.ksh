#!/bin/ksh
###############################################################################
#
# Database Monitor summary script
#
# This script summarises the data collected
#
#
# Copyright © 1998, 1999 Firmdata Systems Limited
#
###############################################################################
#

_DATE_=`date +%y%m%d`
_LOGDIR_=/tmp
_LOGFILE_=${_LOGDIR_}/mon_summ_${_DATE_}.log

echo "Deleting user data over 9 months old" >> ${_LOGFILE_}
$INFORMIXDIR/bin/dbaccess - >> ${_LOGFILE_} 2>&1 <<!
DATABASE monitor;

BEGIN WORK;

DELETE FROM user_count
WHERE log_date < TODAY - 270 UNITS DAY;

COMMIT;
!

echo "Summarising Table Statistics" >> ${_LOGFILE_}
$INFORMIXDIR/bin/dbaccess - >> ${_LOGFILE_} 2>&1 <<!
DATABASE monitor;

BEGIN WORK;

SELECT rec_no
FROM tabhist
WHERE EXTEND(log_date, YEAR to MONTH) < ((CURRENT YEAR to MONTH) - 6 UNITS MONTH)
INTO TEMP t_rec_no WITH NO LOG;

INSERT INTO tabsumm
SELECT	0 rec_no,
	EXTEND(log_date, YEAR to MONTH) summary_period,
	server_name,
	db_name,
	table_name,
	index_name,
	count(*) summary_records,
	ROUND(AVG(entries), 2) avg_entries,
	ROUND(AVG(extents), 2) avg_extents,
	ROUND(AVG(pg_used), 2) avg_pg_used,
	ROUND(AVG(pg_alloc), 2) avg_pg_alloc
FROM tabhist
WHERE rec_no in (SELECT rec_no FROM t_rec_no)
GROUP BY 2,3,4,5,6;

# Saving Data before deletion in case it is wanted later
UNLOAD TO /tmp/tabhist_${_DATE_}.unl
SELECT * FROM tabhist
WHERE rec_no in (SELECT rec_no FROM t_rec_no);

# Delete Data over 6 months old
DELETE FROM tabhist
WHERE rec_no in (SELECT rec_no FROM t_rec_no);

COMMIT;
!

echo "Removing old log files from /tmp" >> ${_LOGFILE_}
find /tmp -name monitor_*.log -mtime +42 -exec rm {} \;
find /tmp -name mon_sys*.log -mtime +28 -exec rm {} \;
find /tmp -name mon_summ*.log -mtime +90 -exec rm {} \;

exit
