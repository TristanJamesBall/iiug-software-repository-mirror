#################################################################################
#        TEMPTAB : generate info on current temporary tables
#
#    BY      : Richard Thomas        (email ret@unlisted.net)                   #
#    SCCS    : temptab.4gl 1.2 97/09/30 15:07:02                                #
#################################################################################

DATABASE sysmaster

MAIN
  DEFINE ses RECORD
    dbase CHAR(18),
    owner CHAR(8),
    table CHAR(18),
    frags SMALLINT,
    pages INTEGER,
    rows  INTEGER
  END RECORD

  DEFINE qtext CHAR(500),
         arg1 CHAR(2),
         arg2 CHAR(18)

  LET arg1 = ARG_VAL(1)
  LET arg2 = ARG_VAL(2)

  LET qtext =
      'SELECT n.dbsname, n.owner, n.tabname,',
              ' COUNT(*), SUM(i.ti_nptotal), SUM(i.ti_nrows)',
        ' FROM systabnames n, systabinfo i',
        ' WHERE BITVAL(i.ti_flags, "0x0020") = 1',
          ' AND i.ti_partnum = n.partnum'

  IF arg1 = "-u" THEN
    LET qtext = qtext CLIPPED, ' AND n.owner = "', arg2 CLIPPED, '"'
  END IF

  IF arg1 = "-d" THEN
    LET qtext = qtext CLIPPED, ' AND n.dbsname = "', arg2 CLIPPED, '"'
  END IF

  LET qtext = qtext CLIPPED, ' GROUP BY 1,2,3'

  IF arg1 = "-s" THEN
    LET qtext = qtext CLIPPED, ' ORDER BY 5 DESC'
  ELSE
    LET qtext = qtext CLIPPED, ' ORDER BY 1,2,3'
  END IF

  WHENEVER ERROR CONTINUE

  PREPARE p_csr FROM qtext
  IF SQLCA.sqlcode != 0 THEN
    DISPLAY "An error occured parsing:"
    DISPLAY qtext
    DISPLAY "Usage:  temptab [ -s | -u username | -d dbname ]"
    EXIT PROGRAM -1
  END IF

  DECLARE x_csr CURSOR FOR p_csr

  START REPORT sesdata

  FOREACH x_csr INTO ses.*
    OUTPUT TO REPORT sesdata(ses.*)
  END FOREACH

  FINISH REPORT sesdata
END MAIN

REPORT sesdata(s)
  DEFINE s RECORD
    dbase CHAR(18),
    owner CHAR(8),
    table CHAR(18),
    frags SMALLINT,
    pages INTEGER,
    rows  INTEGER
  END RECORD

  OUTPUT
    PAGE LENGTH 3
    LEFT MARGIN 0
    RIGHT MARGIN 80
    TOP MARGIN 0
    BOTTOM MARGIN 0

  FORMAT
    FIRST PAGE HEADER
      PRINT "database:owner:tabname",
            COLUMN 45, "frags",
            COLUMN 57, "pages",
            COLUMN 70, "rows"
      PRINT "========================================",
            COLUMN 45, "=====",
            COLUMN 52, "===========",
            COLUMN 65, "==========="

    ON EVERY ROW
      PRINT s.dbase CLIPPED, ":", s.owner CLIPPED, ":",
            s.table CLIPPED,
            COLUMN 45, s.frags USING "####&",
            COLUMN 52, s.pages USING "###,###,##&",
            COLUMN 65, s.rows  USING "###,###,##&"

END REPORT
