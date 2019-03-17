--
-- idxstat.4gl
-- 
-- Program to find the index characteristics (namely number of unique rows,
-- number of rows, cardinality (= number of rows/number of unique rows),
-- number of levels of the index and the number of leaves in the index.
-- Cardinality is calculated both at the index level and its subsequent
-- column level.
-- 
-- Author: Sujit Pal                  Date: 12/12/96
--
MAIN
DEFINE
   cDBName CHAR(18),
   cTabName CHAR(18),
   nI SMALLINT,
   bDescCol SMALLINT,
   nUniqRows INTEGER,
   nCardinality FLOAT,
   nLenColl INTEGER,
   cSql CHAR(512),
   cColList CHAR(500),
   cPrtList CHAR(500),
   aIndexes ARRAY[16] OF INTEGER,
   aIdxName ARRAY[16] OF CHAR(18),
   cIdxName CHAR(18),
   nTotRows INTEGER,
   rSysTables RECORD
      tabid INTEGER,
      tabname CHAR(18)
   END RECORD,
   rSysIndexes RECORD
      idxtype CHAR(1),
      levels INTEGER,
      leaves INTEGER
   END RECORD,
   rSysColumns RECORD
      colname CHAR(18)
   END RECORD

   IF (NUM_ARGS() < 1) THEN
      DISPLAY "idxstat: Usage:"
      DISPLAY "idxstat database_name [table_name]"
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
      ORDER BY tabname
   DISPLAY "Table-Name         [U/D]Index-Name         #-rows #-uniq ",
      "cardinal levels leaves"
   DISPLAY "                   (Index columns)                       ",
      "factor"
   DISPLAY "------------------ ----------------------- ------ ------ ",
      "-------- ------ ------"
   FOREACH qTables INTO rSysTables.tabid, rSysTables.tabname
      DECLARE qIndexes CURSOR FOR
	 SELECT idxname, idxtype, part1, part2, part3, part4, part5, part6, 
	    part7, part8, part9, part10, part11, part12, part13, part14, 
	    part15, part16, levels, leaves
	 FROM sysindexes
	 WHERE tabid = rSysTables.tabid
	 ORDER BY idxtype DESC
      FOREACH qIndexes INTO cIdxName, rSysIndexes.idxtype, aIndexes[1], 
	 aIndexes[2], aIndexes[3], aIndexes[4], aIndexes[5], aIndexes[6], 
	 aIndexes[7], aIndexes[8], aIndexes[9], aIndexes[10], aIndexes[11],
	 aIndexes[12], aIndexes[13], aIndexes[14], aIndexes[15], aIndexes[16],
	 rSysIndexes.levels, rSysIndexes.leaves
	 LET cColList = NULL
	 LET cPrtList = NULL
	 FOR nI = 1 TO 16
	    LET aIdxName[nI] = NULL
	 END FOR
	 FOR nI = 1 TO 16
	    LET bDescCol = FALSE
	    IF aIndexes[nI] < 0 THEN
	       LET aIndexes[nI] = aIndexes[nI] * (-1)
	       LET bDescCol = TRUE
	    END IF
	    IF aIndexes[nI] > 0 THEN
	       SELECT colname INTO rSysColumns.colname
		  FROM syscolumns
	          WHERE tabid = rSysTables.tabid
	          AND colno = aIndexes[nI]
	       LET aIdxName[nI] = rSysColumns.colname
	       LET cColList = cColList CLIPPED, " ", 
		  rSysColumns.colname CLIPPED, ","
	       IF (bDescCol) THEN
		  LET cPrtList = cPrtList CLIPPED, " ",
		     rSysColumns.colname CLIPPED, " D,"
	       ELSE
	          LET cPrtList = cPrtList CLIPPED, " ", 
		     rSysColumns.colname CLIPPED, ","
	       END IF
	    END IF
	 END FOR
	 LET nLenColl = LENGTH(cColList CLIPPED)
	 LET cColList = cColList[1, nLenColl - 1]
	 LET nLenColl = LENGTH(cPrtList CLIPPED)
	 LET cPrtList = cPrtList[1, nLenColl - 1]
	 LET cSql = "SELECT ", cColList CLIPPED, ", COUNT(*) count FROM ", 
	    rSysTables.tabname CLIPPED, " GROUP BY ", cColList CLIPPED,
	    " ORDER BY ", cColList CLIPPED, " INTO TEMP temp_dist"
	 PREPARE pGroupBy FROM cSql
	 EXECUTE pGroupBy

	 SELECT nrows INTO nTotRows
	    FROM systables
	    WHERE tabid = rSysTables.tabid
	 SELECT COUNT(*) INTO nUniqRows 
	    FROM temp_dist
	 LET nCardinality = nTotRows / nUniqrows
	 DISPLAY rSysTables.tabname, " [", rSysIndexes.idxtype, "]", 
	    cIdxname, "  ", nTotRows USING "#####&", " ", 
	    nUniqrows USING "#####&", "  ", nCardinality USING "####&.&&", 
	    " ", rSysIndexes.levels USING "#####&", 
	    " ", rSysIndexes.leaves USING "#####&"
	 DISPLAY "                   ", "(", cPrtList CLIPPED, " )"
	 FOR nI = 1 TO 16
	    IF aIdxName[nI] IS NULL THEN
	       EXIT FOR
	    ELSE
	       LET cSql = "DROP TABLE temp_dist"
	       PREPARE pDrop1 FROM cSql
	       EXECUTE pDrop1
	       LET cColList = aIdxName[nI]
	       LET cSql = "SELECT UNIQUE ", cColList CLIPPED, " FROM ",
	          rSysTables.tabname CLIPPED, " INTO TEMP temp_dist"
	       PREPARE pUniq FROM cSql
	       EXECUTE pUniq
	    END IF
	    SELECT COUNT(*) INTO nUniqRows
	       FROM temp_dist
	    LET nCardinality = nTotRows / nUniqRows
            DISPLAY "                   ", aIdxName[nI], 
	       "            ", nUniqrows USING "#####&",
	       "  ", nCardinality USING "####&.&&"
	 END FOR
	 DISPLAY " "
	 LET cSql = "DROP TABLE temp_dist"
	 PREPARE pDrop2 FROM cSql
	 EXECUTE pDrop2

      END FOREACH
      CLOSE qIndexes
   END FOREACH
   CLOSE qTables
END MAIN
