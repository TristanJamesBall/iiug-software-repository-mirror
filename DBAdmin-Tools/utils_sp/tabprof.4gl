--
-- Tabprof - program to generate table usage profiles
-- Author: Sujit Pal
-- Usage:  tabprof db_name
--
DATABASE sysmaster

MAIN
   DEFINE
      cDbName CHAR(18),
      cTabName ARRAY[500] OF CHAR(18),
      nI SMALLINT, 
      nJ SMALLINT,
      nLockreqs INTEGER,
      nLockwts  INTEGER,
      nDeadlks  INTEGER,
      nIsreads INTEGER,
      nIswrites INTEGER,
      nIsrewrites INTEGER,
      nSeqscans INTEGER

   IF (NUM_ARGS() != 1) THEN
      DISPLAY "Usage: tabprof db_name"
      EXIT PROGRAM
   END IF
   LET cDbName = ARG_VAL(1)
   DATABASE cDbName
   DECLARE qTables CURSOR FOR
      SELECT tabname FROM systables
      WHERE tabtype = "T"
      AND tabid > 99
      ORDER BY tabname ASC
   LET nI = 1
   FOREACH qTables INTO cTabName[nI]
      LET nI = nI + 1
   END FOREACH
   CLOSE qTables
   DATABASE sysmaster
   DISPLAY "table                 lock_req  lock_waits   deadlocks    ",
      "ix_reads   ix_writes  ix_updates   seq_scans"
   DISPLAY " "
   FOR nJ = 1 TO nI-1
      SELECT lockreqs, lockwts, deadlks, isreads, iswrites, isrewrites, seqscans
	 INTO nLockreqs, nLockwts, nIsreads, nIswrites, nIsrewrites, nSeqscans
         FROM sysptprof
         WHERE tabname = cTabName[nJ]
         AND dbsname = cDbName
      DISPLAY cTabName[nJ], " ", nLockreqs, " ", nLockwts, " ", nDeadlks, " ",
	 nIsreads, " ", nIswrites, " ",  nIsrewrites, " ", nSeqscans
   END FOR
END MAIN
