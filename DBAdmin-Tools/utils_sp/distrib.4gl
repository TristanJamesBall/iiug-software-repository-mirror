--
-- distrib.4gl
-- 
-- Program to find distribution of data for duplicate indexes. Shows the
-- distribution graphically and generates a dup.factor metric to indicate
-- duplicacy. Better picture of the data distribution (once you get used
-- to it) than dbschema -hd
--
-- Author: Sujit Pal                  Date: 10/03/96
--
MAIN
DEFINE
   cDBName CHAR(18),
   cTabName CHAR(18),
   nI SMALLINT,
   nJ SMALLINT,
   nCount INTEGER,
   nRowId INTEGER,
   nRelCount INTEGER,
   nTotCount INTEGER,
   nMaxCount INTEGER,
   cHist CHAR(40),
   nLenColl INTEGER,
   nHistLen INTEGER,
   cSql CHAR(512),
   cColList CHAR(500),
   aIndexes ARRAY[16] OF INTEGER,
   cIdxName CHAR(18),
   nTotRows INTEGER,
   nRes SMALLFLOAT,
   nCols INTEGER,
   nCurrCols INTEGER,
   nBins INTEGER,
   nOvfLmt INTEGER,
   nAvgDups INTEGER,
   rDistdat RECORD
      bin_no INTEGER,
      n_rows INTEGER,
      n_unique INTEGER,
      dup_indx DECIMAL(5,2),
      n_ovflow INTEGER
   END RECORD,
   rSystables RECORD
      tabid INTEGER,
      tabname CHAR(18)
   END RECORD,
   rSysindexes RECORD
      part1 SMALLINT,
      part2 SMALLINT,
      part3 SMALLINT,
      part4 SMALLINT,
      part5 SMALLINT,
      part6 SMALLINT,
      part7 SMALLINT,
      part8 SMALLINT,
      part9 SMALLINT,
      part10 SMALLINT,
      part11 SMALLINT,
      part12 SMALLINT,
      part13 SMALLINT,
      part14 SMALLINT,
      part15 SMALLINT,
      part16 SMALLINT
   END RECORD,
   rSyscolumns RECORD
      colname CHAR(18)
   END RECORD

   IF (NUM_ARGS() < 1) THEN
      DISPLAY "distrib: Usage:"
      DISPLAY "distrib database_name [table_name]"
      EXIT PROGRAM
   END IF
   LET cDBName = ARG_VAL(1)
   IF (NUM_ARGS() > 1) THEN
      LET cTabName = ARG_VAL(2)
   ELSE 
      LET cTabName = "*"
   END IF
   DATABASE cDBName

   SET ISOLATION TO DIRTY READ

   DECLARE qTables CURSOR FOR 
      SELECT tabid, tabname FROM systables
      WHERE tabid > 99
      AND tabtype = "T"
      AND tabname MATCHES cTabName
   FOREACH qTables INTO rSystables.tabid, rSystables.tabname
      DECLARE qIndexes CURSOR FOR
	 SELECT idxname, part1, part2, part3, part4, part5, part6, part7, part8,
	    part9, part10, part11, part12, part13, part14, part15, part16
	 FROM sysindexes
	 WHERE idxtype = "D"
	 AND tabid = rSystables.tabid
      FOREACH qIndexes INTO cIdxName, aIndexes[1], aIndexes[2], aIndexes[3],
         aIndexes[4], aIndexes[5], aIndexes[6], aIndexes[7],
	 aIndexes[8], aIndexes[9], aIndexes[10], aIndexes[11],
	 aIndexes[12], aIndexes[13], aIndexes[14], aIndexes[15], 
	 aIndexes[16]
	 LET cColList = NULL
	 FOR nI = 1 TO 16
	    IF aIndexes[nI] < 0 THEN
	       LET aIndexes[nI] = aIndexes[nI] * (-1)
	    END IF
	    IF aIndexes[nI] > 0 THEN
	       SELECT colname INTO rSyscolumns.colname
		  FROM syscolumns
	          WHERE tabid = rSystables.tabid
	          AND colno = aIndexes[nI]
	       LET cColList = cColList CLIPPED, " ", 
		  rSyscolumns.colname CLIPPED, ","
	    END IF
	 END FOR
	 LET nLenColl = LENGTH(cColList CLIPPED)
	 LET cColList = cColList[1, nLenColl-1]
	 LET cSql = "SELECT ", cColList CLIPPED, ", COUNT(*) count FROM ", 
	    rSystables.tabname CLIPPED, " GROUP BY ", cColList CLIPPED,
	    " ORDER BY ", cColList CLIPPED, " INTO TEMP temp_dist"
	 PREPARE pGroupBy FROM cSql
	 EXECUTE pGroupBy

	 SELECT nrows INTO nTotRows
	    FROM systables
	    WHERE tabid = rSystables.tabid
	 DECLARE qDistrib CURSOR FOR
	    SELECT UNIQUE resolution FROM sysdistrib
	    WHERE tabid = rSystables.tabid
	 OPEN qDistrib
	 FETCH qDistrib INTO nRes
	 CLOSE qDistrib
	 LET nCols = ( nRes * nTotRows ) / 100
	 LET nBins = nTotRows / nCols
	 LET nOvflmt = ( 0.25 * nRes * nTotRows ) / 100

	 CREATE TEMP TABLE temp_datadist (
	    bin_no INTEGER,
	    n_rows INTEGER,
	    n_unique INTEGER,
	    dup_indx DECIMAL(5,2),
	    n_ovflow INTEGER)
	 LET cSql = "SELECT rowid, count FROM temp_dist ORDER BY rowid"
	 PREPARE pTemp FROM cSql
	 DECLARE qTemp CURSOR FOR pTemp
	 OPEN qTemp
	 LET nTotCount = 0
	 FOR nI = 1 TO nBins
	    LET rDistdat.bin_no = nI
	    LET rDistdat.n_rows = 0
	    LET rDistdat.n_unique = 0
	    LET rDistdat.dup_indx = 0.0
	    LET rDistdat.n_ovflow = 0
	    LET nAvgDups = 0
	    LET nCurrCols = nCols
            WHILE (1)
	       IF nTotCount = 0 THEN
	          FETCH qTemp INTO nRowId, nCount
	          IF (sqlca.sqlcode = NOTFOUND) THEN
		     EXIT WHILE
	          END IF
	       ELSE
		  LET nCount = nTotCount
	       END IF
	       IF (nCount > nOvfLmt) THEN
		  LET rDistdat.n_ovflow = rDistdat.n_ovflow + (nCount - nOvfLmt)
                  LET nCount = nOvfLmt
	       END IF
	       LET nTotCount = nTotCount + nCount
	       IF (nTotCount >= nCurrCols) THEN
		  LET nTotCount = nTotCount - nCurrCols
                  LET nCount = nCount - nTotCount
		  LET rDistdat.n_rows = rDistdat.n_rows + nCount
		  LET nAvgDups = nAvgDups + nCount
		  LET rDistdat.n_unique = rDistdat.n_unique + 1
		  EXIT WHILE
	       ELSE
		  LET nTotCount = 0
		  LET rDistdat.n_rows = rDistdat.n_rows + nCount
		  LET nAvgDups = nAvgDups + nCount
		  LET rDistdat.n_unique = rDistdat.n_unique + 1
	       END IF
	       LET nCurrCols = nCurrCols - nCount
	    END WHILE
	    LET nAvgDups = nAvgDups / rDistdat.n_unique
	    LET rDistdat.dup_indx = 1 - ((rDistdat.n_unique + nAvgdups )
		  / rDistdat.n_rows)
	    LET cSql = "INSERT INTO temp_datadist VALUES (?, ?, ?, ?, ?)"
	    PREPARE pIns FROM cSql
	    EXECUTE pIns USING rDistdat.*
	 END FOR
	 CLOSE qTemp
	 DISPLAY " "
         DISPLAY "Table Name: ", rSystables.tabname, " Index Name: ",
	    cIdxName CLIPPED, " ( ", cColList CLIPPED, " )"
         DISPLAY "bin  #-rows #-uniq #-ovflow dup.factor=1-(#-uniq + ",
	    "avg_seqscans)/#-rows"
         DISPLAY "---  ------ ------ -------- -----------------------",
	    "-----------------------"
	 LET cSql = "SELECT * FROM temp_datadist"
	 PREPARE pSelect FROM cSql
	 DECLARE qSelect CURSOR FOR pSelect
	 OPEN qSelect
	 WHILE (1)
	    FETCH qSelect INTO rDistdat.*
	    IF (sqlca.sqlcode = NOTFOUND) THEN
	       EXIT WHILE
	    END IF
	    LET nHistLen = rDistdat.dup_indx * 40
	    IF (nHistLen > 40) THEN
	       LET nHistLen = 40
	    END IF
	    LET cHist = NULL
	    FOR nI = 1 TO nHistLen
	       LET cHist = cHist CLIPPED, "*"
	    END FOR
            DISPLAY rDistdat.bin_no USING "##&", ": ", 
	       rDistdat.n_rows USING "#####&", " ", 
	       rDistdat.n_unique USING "#####&", " ",
	       rDistdat.n_ovflow USING "#######&", " ", 
	       rDistdat.dup_indx USING "#&.&&", ":",
	       cHist
	 END WHILE
	 CLOSE qSelect
	 LET cSql = "DROP TABLE temp_dist"
	 PREPARE pDrop1 FROM cSql
	 EXECUTE pDrop1
	 LET cSql = "DROP TABLE temp_datadist"
	 PREPARE pDrop2 FROM cSql
	 EXECUTE pDrop2
      END FOREACH
      CLOSE qIndexes
   END FOREACH
   CLOSE qTables
END MAIN
