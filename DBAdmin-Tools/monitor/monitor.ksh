#!/bin/ksh
###############################################################################
#
# Database Monitor data collection script
#
# This script collects table statistics for all databases, DBspace and
# System data
#
# This script assumes that only valid onconfig files exist in format:
#     onconfig.xxxxx
#
# The script has been modified to only use the preset ONCONFIG
# and INFORMIXSERVER values
#
# Copyright © 1998-2001 Firmdata Systems Limited
#
###############################################################################
#
###############################################################################
# Change Control
###############################################################################
# 01/02/01 # Removed use of DBINFO - Cannot handle fragmented tables
# 19/02/01 # Recoded dbspace information and corrected fragment statistical data errors
###############################################################################

# Next line added to use Nabarro Nathanson predefined configuration
. /usr/local/bin/run.elite -ipr

_DATE_=`date +%y%m%d`
_LOGDIR_=/tmp
_LOGFILE_=${_LOGDIR_}/monitor_${_DATE_}.log

# Find each databases in the server and collect table statistics
for _DB_ in `$INFORMIXDIR/bin/dbaccess - 2>> ${_LOGFILE_} <<!
  DATABASE
      sysmaster;
  OUTPUT TO PIPE cat WITHOUT HEADINGS
  SELECT
     name
  FROM
     sysdatabases
  WHERE
     name NOT LIKE 'sys%'
    AND
     name != 'monitor'
    AND
     is_logging = 1;
! `
  do
  echo "Collecting Statistics for Database ${_DB_}" >> ${_LOGFILE_}
  $INFORMIXDIR/bin/dbaccess - >> ${_LOGFILE_} 2>&1 <<!

  DATABASE monitor;

  BEGIN WORK;

  -- Create table history temp table
  CREATE TEMP TABLE t_tabhist
  (db_name	CHAR(18),
   dbspace_name	CHAR(18),
   table_name	CHAR(18),
   index_name	CHAR(18),
   type		CHAR(1),
   frag		CHAR(1),
   entries	INTEGER,
   extents	INTEGER,
   pg_used	INTEGER,
   pg_alloc	INTEGER
  ) WITH NO LOG;

  -- Insert 1st pass non-fragmented table data into temp table
  INSERT INTO
     t_tabhist
  SELECT
     '${_DB_}' db_name,
     DBINFO ('DBSPACE', partnum) dbspace_name,
     t.tabname table_name,
     ' ' index_name,
     'T' type,
     ' ' frag,
     t.nrows entries,
     COUNT(*) extents,
     t.npused pg_used,
     SUM(e.size) pg_alloc
  FROM
     sysmaster:sysextents e,
     ${_DB_}:systables t
  WHERE
     t.tabid > 99
    AND
     t.tabid NOT IN (
                     SELECT UNIQUE
                        tabid
                     FROM
                        ${_DB_}:sysfragments
                     WHERE
                        fragtype = 'T'
                    )
    AND
     t.tabname = e.tabname
    AND
     t.tabtype = 'T'
  GROUP BY
     1,2,3,4,5,6,7,9
  ;

  -- Insert 1st pass fragmented table data into temp table
  INSERT INTO
     t_tabhist
  SELECT
     '${_DB_}' db_name,
     DBINFO ('DBSPACE', f.partn) dbspace_name,
     t.tabname table_name,
     ' ' index_name,
     'T' type,
     ' ' frag,
     f.nrows entries,
     COUNT(*) extents,
     f.npused pg_used,
     SUM(e.te_size) pg_alloc
  FROM
     sysmaster:systabextents e,
     ${_DB_}:sysfragments f,
     ${_DB_}:systables t
  WHERE
     t.tabid > 99
    AND
     t.tabid = f.tabid
    AND
     f.partn = e.te_partnum
    AND
     t.tabtype = 'T'
    AND
     f.fragtype = 'T'
  GROUP BY
     1,2,3,4,5,6,7,9
  ;

  -- Insert 1st pass index data into temp table
  INSERT INTO
     t_tabhist
  SELECT
     '${_DB_}' db_name,
     'DBSPACE' dbspace_name,
     t.tabname table_name,
     i.idxname index_name,
     'I' type,
     ' ' frag,
     0 entries,
     0 extents,
     0 pg_used,
     0 pg_alloc
  FROM
     sysmaster:sysextents e,
     ${_DB_}:systables t,
     ${_DB_}:sysindexes i
  WHERE
     t.tabid > 99
    AND
     t.tabname = e.tabname
    AND
     t.tabid = i.tabid
  GROUP BY
     1,2,3,4,5,6,7,9
  ;

  -- Put pages and extents into a temp table for use later on
  SELECT
     tabname,
     SUM(size) pg_alloc,
     COUNT(*) extents
  FROM
     sysmaster:sysextents
  GROUP BY
     tabname
  ORDER BY
     tabname
  INTO TEMP
     t_tabext
  WITH NO LOG
  ;

  -- Fill in the missing blanks in Table data
  UPDATE
     t_tabhist
  SET
     frag = (
             SELECT UNIQUE
                strategy
             FROM
                ${_DB_}:sysfragments f,
                ${_DB_}:systables t
             WHERE
                t_tabhist.table_name = t.tabname
               AND
                f.tabid = t.tabid
               AND fragtype = 'T'
            )
  WHERE
     type = 'T'
  ;

  -- Fill in the missing blanks in Index data
  -- This SQL assumes that the index is not fragmented, we have a problem if it is
  UPDATE
     t_tabhist
  SET
     entries = (
                SELECT
                   SUM(nrows)
                FROM
                   ${_DB_}:sysfragments
	        WHERE
                   t_tabhist.index_name = ${_DB_}:sysfragments.indexname
               ),
     frag = (
             SELECT UNIQUE
                strategy
             FROM
                ${_DB_}:sysfragments
             WHERE
                t_tabhist.index_name = ${_DB_}:sysfragments.indexname
            ),
     dbspace_name = (
                     SELECT
                        dbspace
                     FROM
                        ${_DB_}:sysfragments
                     WHERE
                        t_tabhist.index_name = ${_DB_}:sysfragments.indexname
                    ),
     extents = (
                SELECT
                   SUM(extents)
                FROM
                   t_tabext
	        WHERE
                   t_tabhist.index_name = t_tabext.tabname
               ),
     pg_used = (
                SELECT
                   SUM(npused)
                FROM
                   ${_DB_}:sysfragments
	        WHERE
                   t_tabhist.index_name = ${_DB_}:sysfragments.indexname
               ),
     pg_alloc = (
                 SELECT
                    SUM(pg_alloc)
                 FROM
                    t_tabext
		 WHERE
                    t_tabhist.index_name = t_tabext.tabname
                )
  WHERE
     type = 'I'
  ;

  -- Delete any rows with null extents or null pages , we don't need them
  DELETE FROM
     t_tabhist
  WHERE
     extents IS NULL
    AND
     pg_used IS NULL
    AND
     pg_alloc IS NULL
  ;

  -- Set Index name to NULL if it has been set to spaces
  UPDATE
     t_tabhist
  SET
     index_name = NULL
  WHERE
     index_name = ' '
  ;

  -- Put the new data into the history table
  INSERT INTO
     tabhist
  SELECT
     0 rec_no,
     TODAY log_date,
     CURRENT HOUR TO MINUTE log_time,
     DBSERVERNAME server_name,
     db_name,
     dbspace_name,
     table_name,
     index_name,
     type,
     frag,
     entries,
     extents,
     pg_used,
     pg_alloc
  FROM
     t_tabhist
  ;

  DROP TABLE t_tabhist;
  DROP TABLE t_tabext;

  COMMIT;
!
  done
  
# Collect DBspace statistics
echo "Collecting DBspace Statistics" >> ${_LOGFILE_}
$INFORMIXDIR/bin/dbaccess - >> ${_LOGFILE_} 2>&1 <<!
DATABASE monitor;
  
BEGIN WORK;

INSERT INTO
   dbshist
SELECT
   0 rec_no,
   TODAY log_date,
   CURRENT HOUR TO MINUTE log_time,
   DBSERVERNAME server_name,
   d.name dbspace_name,
   c.chknum chunk_num,
   c.fname chunk_name,
   (c.chksize - c.nfree) pg_used,
   c.chksize pg_alloc
FROM
   sysmaster:sysdbspaces d,
   sysmaster:syschunks c
WHERE
   d.dbsnum = c.dbsnum
;

COMMIT;
!

exit
