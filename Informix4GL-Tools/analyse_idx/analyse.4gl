########################################################################
#
# analyse.4gl: A form based utility to check indices for usefulness
#
# Jparker 6/3/94
#
########################################################################


GLOBALS

   DEFINE  lastline SMALLINT

   DEFINE  datatype ARRAY[40] OF CHAR(20), # for coltype conversions
           datetype ARRAY[16] OF CHAR(11)  # for coltype conversions

   DEFINE  SIZE_THRESH INTEGER,   # point at which NOT to try selects
           PAGESIZE    SMALLINT   # Machine dependent - set in hskpng

   DEFINE  disp_rows SMALLINT    # number of rows on screen (undefined yet)

   DEFINE  DBASE CHAR(64)

   DEFINE col_data ARRAY[100] OF RECORD
	     colname     CHAR(18),
             desc        CHAR(20),
	     occ_cnt     SMALLINT,
	     idxtype     CHAR(1),
	     clustered   CHAR(1),
	     uniq_cnt    DECIMAL,
	     joins       SMALLINT
          END RECORD,
          idx_data ARRAY[100] OF RECORD
	     idxname     CHAR(18),
	     idxtype     CHAR(1),
	     clustered   CHAR(1),
	     desc        CHAR(300)
          END RECORD,
	  max_idx, max_cols       SMALLINT

   DEFINE  ONLINE_SW SMALLINT,
	  max_parts SMALLINT

END GLOBALS

########################################################################
# Main 
########################################################################
MAIN

   DEFINE tabname CHAR(18),
	  sel_strg CHAR(550)

   #DEFER INTERRUPT

   OPTIONS NEXT KEY     CONTROL-N,
           PREVIOUS KEY CONTROL-P,
	   ACCEPT KEY   CONTROL-M,
           HELP FILE "idxhelp.msg"

   CALL hskpng()

				# I hate having to define my cursors PHYSICALLY
				# before I use them, so untidy.
   LET sel_strg = 
  "SELECT idx_src.colname, occ_cnt, uniq_vals, collength, coltype, idxtype, ",
         " clustered ",
    " FROM ""informix"".systables, idx_src, ""informix"".syscolumns, ",
         " outer ""informix"".sysindexes",
   " WHERE ""informix"".systables.tabname = idx_src.tabname",
     " AND ""informix"".systables.tabid = ""informix"".syscolumns.tabid",
     " AND ""informix"".syscolumns.colname = idx_src.colname",
     " AND ""informix"".systables.tabid=""informix"".sysindexes.tabid",
     " AND ""informix"".syscolumns.colno=""informix"".sysindexes.part1",
     " AND ""informix"".systables.tabname = ?",
   " ORDER BY occ_cnt DESC, uniq_vals DESC"

   PREPARE s3 FROM sel_strg
   DECLARE tab_curs CURSOR FOR s3

   IF ONLINE_SW THEN
      LET sel_strg = 
        "SELECT idxname, idxtype, clustered, part1, part2, part3, part4, ",
                " part5, part6, part7, part8, part9, part10, part11, part12, ",
                " part13, part14, part15, part16 "
   ELSE
      LET sel_strg = 
        "SELECT idxname, idxtype, clustered, part1, part2, part3, part4, ",
                " part5, part6, part7, part8 "
   END IF

   LET sel_strg = sel_strg CLIPPED,
          " FROM ""informix"".sysindexes, ""informix"".systables ",
         " WHERE ""informix"".sysindexes.tabid=""informix"".systables.tabid ",
           " AND ""informix"".systables.tabname = ?"

   PREPARE s4 FROM sel_strg
   DECLARE idx_curs CURSOR FOR s4

   OPEN WINDOW w_idx AT 2,2 WITH FORM "idx_form" ATTRIBUTE(BORDER)

   MESSAGE "Press CTRL-W for help."

   MENU "Main"

	COMMAND "About" "About this program (help)"
		HELP 100
		CALL showhelp(100)

	COMMAND "Source" 
		"Scan source for index usage and load into analysis table."
		HELP 101
		CALL scan_src()

	COMMAND "Catalogues" "Load system catalogues into analysis table."
		HELP 102
		CALL load_cat()
                CALL disp_status("")

	COMMAND "Table" "Check specific table."
		HELP 103
		CALL selector("systables", "tabname") RETURNING tabname
		CALL chk_tab(tabname, FALSE)

	COMMAND KEY (U) "colUmns" "Scroll through the column list" HELP 109
                CALL set_count(max_cols)
		DISPLAY ARRAY col_data TO s_coldata.*

	COMMAND "Index" "Scroll through the index list" HELP 109
                CALL set_count(max_idx)
		DISPLAY ARRAY idx_data TO s_idxdata.*

	COMMAND "Options" "Set operating parameters and thresholds."
		HELP 105
		CALL opt_menu()

	COMMAND "Report" "Print analysis of indices to $LPDEST."
		HELP 106
		CALL do_output()

	COMMAND KEY (L) "cLeanup" "Drop the analysis table, and exit."
		HELP 107
		CALL cleanup()

	COMMAND "Exit" "Outta here."
		HELP 108
		EXIT MENU
	
   END MENU

   CLOSE WINDOW w_idx

END MAIN

########################################################################
#
# Scan source code for index references.  Load into analysis table.
#
########################################################################
FUNCTION scan_src()

DEFINE os_cmd CHAR(40),
       fact1, fact2, fact3, mean_cnt, junk, curr_cnt SMALLINT,
       curr_tab, curr_col CHAR(18),
	K_fact DECIMAL,
	errcd INTEGER,
	msg CHAR(70)

   LET os_cmd = "idx_scansrc"
   RUN os_cmd RETURNING errcd
   LET errcd = errcd / 256
   IF errcd != 0 THEN
      LET msg = "Error ", errcd, " running idx_scansrc - check $PATH"
      ERROR msg
      SLEEP 2
      RETURN		# out of here
   END IF

   CALL disp_status("Loading indices found in source")

   SELECT COUNT(*)
     INTO junk
     FROM "informix".systables
    WHERE tabname = "idx_src"

   IF junk=0 THEN
      CALL disp_status ("Creating analysis table - idx_src")
      CREATE TABLE idx_src (tabname char(18), colname char(18), 
                            occ_cnt smallint, uniq_vals decimal)
   ELSE
      CALL alert("Load Alert", "Deleting old data from analysis table")
      DELETE FROM idx_src
   END IF

   LOAD FROM "/tmp/idx_scan.unl" INSERT INTO idx_src

   LET os_cmd = SQLCA.SQLERRD[3] USING "###### Raw rows loaded"
   CALL disp_status(os_cmd)

   CALL disp_status ("Matching src against syscolumns")

   DELETE FROM idx_src WHERE colname NOT IN
          (SELECT unique colname FROM "informix".syscolumns WHERE tabid > 99)
             OR idx_src.colname IS NULL

   CALL disp_status("Matching src against systables")

   DELETE FROM idx_src WHERE tabname IS NOT NULL
   AND tabname NOT IN (SELECT tabname FROM "informix".systables
                       WHERE tabid > 99)

   CALL disp_status("Final check...")

   DELETE FROM idx_src WHERE colname NOT IN
          (SELECT colname FROM "informix".syscolumns)

   SELECT COUNT(*)
     INTO curr_cnt
     FROM idx_src
    
   LET os_cmd=curr_cnt USING "#### Index references found in source"
   CALL disp_status(os_cmd)

# All rows left in idx_src are valid indices.  Problem is that some don't
# have table names.  Some are also duplicated where they do AND dont have
# table names.

   DECLARE col_curs CURSOR FOR
   SELECT colname, occ_cnt
     FROM idx_src
    WHERE tabname IS NULL

   CALL disp_status ("Pro-rating columns where tabname is null")

   PREPARE t1 FROM "SELECT tabname FROM systables, syscolumns WHERE systables.tabid=syscolumns.tabid and colname = ?"

   DECLARE t_curs CURSOR FOR t1

   FOREACH col_curs INTO curr_col, curr_cnt

# all tables that aren't mentioned should get some value use a mean
      CALL calc_mean(curr_col) RETURNING mean_cnt

# the rest get a ratio depending on what they have and what remains
      SELECT count(*), sum(occ_cnt)
        INTO fact1, fact2
        FROM idx_src
       WHERE tabname IS NOT NULL
         AND colname = curr_col

      SELECT count(*) 
        INTO fact3
        FROM systables, syscolumns
       WHERE systables.tabid=syscolumns.tabid
         AND colname = curr_col
         AND NOT EXISTS (SELECT * FROM idx_src
                              WHERE idx_src.colname = curr_col
                                AND idx_src.tabname = systables.tabname);

				# Put a limit on mean_cnt
      IF (fact3*mean_cnt) > (curr_cnt/2) THEN
         LET mean_cnt = curr_cnt / (fact1 + fact3)
      END IF

      LET K_fact = (curr_cnt-(fact3*mean_cnt))/fact2

      OPEN t_curs USING curr_col
      FOREACH t_curs INTO curr_tab

         SELECT count(*)
           INTO junk
           FROM idx_src
          WHERE tabname = curr_tab
            AND colname = curr_col

         IF junk > 0 THEN

            UPDATE idx_src
               SET occ_cnt = occ_cnt + (occ_cnt * K_fact) 
             WHERE tabname = curr_tab
               AND colname = curr_col
         ELSE
            INSERT INTO idx_src (tabname,  colname,  occ_cnt)
                         VALUES (curr_tab, curr_col, mean_cnt)
         END IF

      END FOREACH
      CLOSE t_curs
   END FOREACH
   FREE t1

   DELETE FROM idx_src WHERE tabname IS NULL
   CALL disp_status ("Source data has been loaded")

# now we are left with 'good' data.  We have a table, a column, and an
# occurence count - which should be somewhat close to reality

END FUNCTION

########################################################################
#
# Generic field selector from a table.  Max 1000 entries displayed.
#
########################################################################
FUNCTION selector(tabname, colname)

   DEFINE  selnames ARRAY[1000] OF CHAR(18),
           sel_idx SMALLINT,
	   tabname, colname CHAR(18),
	   sel_strg CHAR(200)

   LET sel_strg = "SELECT ", colname clipped, 
                   " FROM ""informix"".", tabname clipped,
    		  " WHERE tabid > 99 ",
                  " ORDER BY ", colname clipped

   PREPARE s2 FROM sel_strg
   DECLARE s1_curs CURSOR FOR s2

   FOR sel_idx = 1 TO 1000
      INITIALIZE selnames[sel_idx] TO NULL
   END FOR

   LET sel_idx=1
   FOREACH s1_curs INTO selnames[sel_idx]
      LET sel_idx = sel_idx + 1
      IF sel_idx > 1000 THEN
         ERROR "Over 1000 rows"
      END IF
   END FOREACH
   FREE s2

   CALL disp_status("Press [RETURN] to select")

   OPEN WINDOW w_sel AT 5,5 WITH FORM "selector" ATTRIBUTE(BORDER)

   CALL set_count(sel_idx-1)
   DISPLAY colname TO s_title
   DISPLAY ARRAY selnames TO s_selector.*

   ON KEY (INTERRUPT)
      LET colname = ""
      CALL disp_status("Aborted")
      LET int_flag = FALSE

   ON KEY (CONTROL-M)
      LET sel_idx = arr_curr()
      LET colname = selnames[sel_idx]
      EXIT DISPLAY

   END DISPLAY

   CLOSE WINDOW w_sel

   CALL disp_status ("")
   RETURN colname
   
END FUNCTION

########################################################################
#
# Load table info and display.
#
########################################################################
FUNCTION chk_tab(p_tabname, REPORTING)

   DEFINE p_colname, p_tabname CHAR(18),
	  p_nrows   INTEGER,
          p_rowsize SMALLINT,
          p_pages   INTEGER,
          i, idx       SMALLINT,
          parts ARRAY[16] OF SMALLINT,
	  p_collength    SMALLINT,
	  coltype        SMALLINT,
	  sql_strg       CHAR(120),
	  msg            CHAR(40),
	  junk		 SMALLINT,
	  rpt_sw	 SMALLINT,
	  REPORTING	 SMALLINT

   SELECT nrows, rowsize
     INTO p_nrows, p_rowsize
     FROM "informix".systables
    WHERE tabname = p_tabname

   IF p_rowsize > 0 THEN
      LET junk = (PAGESIZE / p_rowsize) 	# how many rows fit on a page?
      LET p_pages = (p_nrows / junk)
   END IF

   FOR idx = 1 TO 100
      INITIALIZE col_data[idx].* TO NULL
      INITIALIZE idx_data[idx].* TO NULL
   END FOR

   LET idx = 1

   OPEN tab_curs USING p_tabname
   FOREACH tab_curs INTO col_data[idx].colname, col_data[idx].occ_cnt,
	                 col_data[idx].uniq_cnt, p_collength, coltype,
	                 col_data[idx].idxtype, col_data[idx].clustered

      LET col_data[idx].desc=col_cnvrt(coltype, p_collength)


         		# how many unique values / nrows in this table?
			# warning - if table big DON'T DO IT.
			# hence check threshold
      IF p_pages < SIZE_THRESH AND col_data[idx].uniq_cnt = 0 
         AND coltype != 12 AND coltype != 13 THEN
         LET msg = p_pages USING "Reading unique values for ####### pages"
         CALL disp_status(msg)

# Method 1
          let sql_strg= "SELECT UNIQUE ", col_data[idx].colname clipped, 
                        " FROM ", p_tabname clipped, " INTO TEMP t1 WITH NO LOG"
          PREPARE t2 FROM sql_strg
          EXECUTE t2
          IF p_nrows > 0 THEN
             LET col_data[idx].uniq_cnt = SQLCA.SQLERRD[3]*100/p_nrows
          END IF
          DROP TABLE t1

# Method 2
# This is a better method theoretically - doesn't do as much i/o.  In fact it
# takes the same amount of time or more.  I suspect that there is a bunch of
# temp table i/o that's not readily visible.
#         LET sql_strg = "SELECT COUNT (DISTINCT ",
#                         col_data[idx].colname clipped,
#                        ") FROM ", 
#                         p_tabname clipped
#
#         PREPARE t2 FROM sql_strg
#         DECLARE cnt_curs2 CURSOR FOR t2
#
#         OPEN cnt_curs2 
#         FETCH cnt_curs2 INTO col_data[idx].uniq_cnt
#         LET col_data[idx].uniq_cnt = col_data[idx].uniq_cnt*100/p_nrows
#         CLOSE cnt_curs2
         
					# save it off.
         UPDATE idx_src SET uniq_vals = col_data[idx].uniq_cnt
	  WHERE tabname = p_tabname and colname = col_data[idx].colname

      END IF

      SELECT COUNT(*)-1 
        INTO col_data[idx].joins
        FROM "informix".syscolumns
       WHERE colname = col_data[idx].colname
         AND collength = p_collength

      LET idx = idx + 1

      IF idx> 100 THEN
         ERROR "Over 100 rows"
         EXIT FOREACH
      END IF

   END FOREACH

   LET max_cols = idx-1

   LET idx = 1
   OPEN idx_curs USING p_tabname
   FOREACH idx_curs INTO idx_data[idx].idxname, idx_data[idx].idxtype, 
                         idx_data[idx].clustered,
                         parts[1], parts[2], parts[3], parts[4],
                         parts[5], parts[6], parts[7], parts[8],
                         parts[9], parts[10], parts[11], parts[12],
                         parts[13], parts[14], parts[15], parts[16]

      FOR i = 1 TO max_parts

         IF parts[i] = 0 THEN
            EXIT FOR
         END IF

         SELECT colname
           INTO p_colname
           FROM syscolumns, systables
          WHERE "informix".systables.tabid = "informix".syscolumns.tabid
	    AND "informix".systables.tabname = p_tabname
            AND colno = parts[i]

         LET idx_data[idx].desc=idx_data[idx].desc clipped, " ", p_colname
      END FOR

      LET idx=idx+1

   END FOREACH

   LET max_idx = idx - 1

   CLOSE idx_curs
   
   DISPLAY p_nrows, p_rowsize, p_tabname, p_pages TO
           s_nrows, s_rowsize, s_tabname, s_page

   IF NOT REPORTING THEN
      FOR i = 1 TO disp_rows
         DISPLAY col_data[i].* TO s_coldata[i].*
      END FOR

      FOR i = 1 TO disp_rows-1
         DISPLAY idx_data[i].* TO s_idxdata[i].*
      END FOR
   ELSE
      FOR i = 1 TO max_cols
         OUTPUT TO REPORT idx_rpt(p_tabname, p_rowsize, p_nrows, p_pages,
                                  col_data[i].*, idx_data[1].*, 1)
      END FOR
      LET rpt_sw = 2
      FOR i = 1 TO max_idx
         OUTPUT TO REPORT idx_rpt(p_tabname, p_nrows, p_rowsize, p_pages,
                                  col_data[1].*, idx_data[i].*, rpt_sw)
         LET rpt_sw = 3
      END FOR
   END IF
   CALL disp_status ("")

END FUNCTION

########################################################################
#
# Allow user to enter thresholds.
#
########################################################################
FUNCTION opt_menu()

   DEFINE msg CHAR(40),
	  errcode, junk SMALLINT

   MENU "Options"

      COMMAND "Size" 
	      "Specify table size at which NOT to automatically select do reads"
	      HELP 120

              OPTIONS ACCEPT KEY ESCAPE

              LET msg = SIZE_THRESH USING "Current value #####" 
              
              PROMPT "Enter value in Pages " FOR SIZE_THRESH

              OPTIONS ACCEPT KEY CONTROL-M

      COMMAND "Database" "Specify Database" HELP 121

              OPTIONS ACCEPT KEY ESCAPE

              LET msg = "Current value ", DBASE clipped

              PROMPT "Enter new database " FOR DBASE

              OPTIONS ACCEPT KEY CONTROL-M

            CALL db_check(DBASE) RETURNING errcode
            IF errcode = 1 THEN
                 LET msg =  "Database problem ", status
               ERROR msg
               SLEEP 5
               EXIT PROGRAM -1
            END IF

            SELECT COUNT(*)
              INTO junk
              FROM "informix".systables
             WHERE tabname = "idx_src"

            IF junk=0 THEN
                       CALL disp_status ("Creating analysis table - idx_src")
                       CREATE TABLE idx_src (tabname char(18), colname char(18),
                                    occ_cnt smallint, uniq_vals decimal)
              END IF


      COMMAND "Exit" "Return to previous menu" HELP 111
              EXIT MENU
   END MENU

END FUNCTION

########################################################################
#
# Load system table and column names into idx_src.  Don't duplicate
# entries that are there from scan_src()
#
########################################################################
FUNCTION load_cat()

   DEFINE msg CHAR(40),
	  junk SMALLINT

   SELECT COUNT(*)
     INTO junk
     FROM "informix".systables
    WHERE tabname = "idx_src"

   IF junk=0 THEN
      CALL disp_status ("Creating analysis table - idx_src")
      CREATE TABLE idx_src (tabname char(18), colname char(18), 
                            occ_cnt smallint, uniq_vals decimal)
   END IF

   CALL disp_status("Loading catalog into analysis tables.")

   SELECT tabname, colname, 0 occ_cnt, 0 uniq_vals
     FROM "informix".systables, "informix".syscolumns
    WHERE "informix".systables.tabid = "informix".syscolumns.tabid
      AND NOT EXISTS (SELECT idx_src.tabname, idx_src.colname
                        FROM idx_src
                       WHERE idx_src.tabname="informix".systables.tabname
                         AND "informix".systables.tabid = 
                             "informix".syscolumns.tabid
                         AND idx_src.colname = "informix".syscolumns.colname)
    INTO temp t1 WITH NO LOG

    INSERT INTO idx_src SELECT * FROM t1
    LET msg = SQLCA.SQLERRD[3] USING "#### - rows loaded"

    DROP table t1
 
    CALL disp_status(msg)

END FUNCTION

########################################################################
#
# generate a report, accept table spec and call chk_tab with a REPORT switch
#
########################################################################
FUNCTION do_output()

   DEFINE whereinfo CHAR(80),
	  sql_strg CHAR(200),
	  p_tabname CHAR(18),
	  done, todo SMALLINT

   MESSAGE "Enter Table search criteria"

   CONSTRUCT whereinfo ON tabname FROM formonly.s_tabname

   LET sql_strg = 
      "SELECT COUNT(*) FROM ""informix"".systables WHERE ", whereinfo CLIPPED,
      " AND tabid > 99"

   PREPARE s5 FROM sql_strg
   DECLARE cnt_curs CURSOR FOR s5

   OPEN cnt_curs
   FETCH cnt_curs INTO todo
   CLOSE cnt_curs
   FREE s5

   LET sql_strg = 
      "SELECT tabname FROM ""informix"".systables WHERE ", whereinfo CLIPPED,
      " AND tabid > 99 ORDER BY tabname"

   PREPARE s6 FROM sql_strg
   DECLARE rpt_curs CURSOR FOR s6

   START REPORT idx_rpt TO "idx.output"

   LET done=0
   FOREACH rpt_curs INTO p_tabname
      CALL chk_tab(p_tabname, TRUE)
      LET done=done+1
      CALL disp_prog(done, todo)
   END FOREACH

   FINISH REPORT idx_rpt
   FREE s6

END FUNCTION

###########################################################################
# misc housekeeping - init stuff.
###########################################################################
FUNCTION hskpng()

   DEFINE errcode SMALLINT,
	  junk    SMALLINT

   LET datatype[1]  = "CHAR"
   LET datatype[2]  = "SMALLINT"
   LET datatype[3]  = "INTEGER"
   LET datatype[4]  = "FLOAT"
   LET datatype[5]  = "SMALLFLOAT"
   LET datatype[6]  = "DECIMAL"
   LET datatype[7]  = "SERIAL"
   LET datatype[8]  = "DATE"
   LET datatype[9]  = "MONEY"
   LET datatype[10] = "UNKNOWN"
   LET datatype[11] = "DATETIME"
   LET datatype[12] = "BYTE"
   LET datatype[13] = "TEXT"
   LET datatype[14] = "VARCHAR"
   LET datatype[15] = "INTERVAL"
   LET datatype[16] = "UNKNOWN"         # little room for growth
   LET datatype[17] = "UNKNOWN"
   LET datatype[18] = "UNKNOWN"
   LET datatype[19] = "UNKNOWN"
   LET datatype[20] = "UNKNOWN"

   LET datetype[1] = "YEAR"
   LET datetype[3] = "MONTH"
   LET datetype[5] = "DAY"
   LET datetype[7] = "HOUR"
   LET datetype[9] = "MINUTE"
   LET datetype[11] = "SECOND"
   LET datetype[12] = "FRACTION(1)"
   LET datetype[13] = "FRACTION(2)"
   LET datetype[14] = "FRACTION(3)"
   LET datetype[15] = "FRACTION(4)"
   LET datetype[16] = "FRACTION(5)"

   LET lastline = 21
   LET disp_rows = 5

   LET SIZE_THRESH=500
   LET PAGESIZE=2048

   LET  ONLINE_SW = 1
   LET max_parts=16
   LET DBASE = arg_val(1)

   WHILE LENGTH(DBASE) = 0
     ERROR "Please select a database"
     SLEEP 1
     CALL opt_menu()
   END WHILE

   CALL db_check(DBASE) RETURNING errcode
   IF errcode = 1 THEN
      EXIT PROGRAM -1
   END IF
  
   SELECT COUNT(*)
     INTO junk
     FROM "informix".systables
    WHERE tabname = "idx_src"

   IF junk=0 THEN
      CALL disp_status ("Creating analysis table - idx_src")
      CREATE TABLE idx_src (tabname char(18), colname char(18), 
                            occ_cnt smallint, uniq_vals decimal)
   END IF
   CALL disp_status("")

END FUNCTION

########################################################################
#
# Undo anything we've done.
#
########################################################################
FUNCTION cleanup()

CALL disp_status("Dropping analysis table")
DROP TABLE idx_src
EXIT PROGRAM

END FUNCTION

########################################################################
#
# Dislay a status message
#
########################################################################
FUNCTION disp_status(pgm_status)

DEFINE pgm_status CHAR(40)

DISPLAY pgm_status AT lastline,37 ATTRIBUTE(REVERSE)

END FUNCTION


########################################################################
#
# Display a bar of how far done. (Just like Windoze!)
#
########################################################################
FUNCTION disp_prog(done, todo)

DEFINE  done, todo      INTEGER,
        prcnt DECIMAL,
        st_ln CHAR(78),
	dsp_pcnt CHAR(5)

LET st_ln = 78 SPACES
LET prcnt=done/todo*100
LET dsp_pcnt = prcnt USING "##"
LET prcnt=prcnt*78/100
LET st_ln = prcnt SPACES, ">"
LET st_ln[39,40]=dsp_pcnt
LET st_ln[41,41]="%"

DISPLAY st_ln clipped AT lastline, 1 ATTRIBUTE(REVERSE)

END FUNCTION

###########################################################################
# Convert coltype/length into an SQL descriptor string
###########################################################################
FUNCTION col_cnvrt(coltype, collength)

   DEFINE coltype, collength, NONULL SMALLINT,
          SQL_strg CHAR(40),
          tmp_strg CHAR(4)

   LET coltype = coltype + 1            # datatype[] is offset by one
   LET NONULL  = coltype/256            # if > 256 then is NO NULLS
   LET coltype = coltype MOD 256        # lose the NO NULLS determinator

   LET SQL_strg = datatype[coltype]

   CASE coltype

      WHEN 1                            # char
         LET tmp_strg = collength using "<<<<"
         LET SQL_strg = SQL_strg clipped, " (", tmp_strg clipped, ")"

# SQL syntax supports float(n) - Informix ignores this
#      WHEN 4                           # float
#         LET SQL_strg = SQL_strg clipped, " (", ")"

      WHEN 6                            # decimal
         LET SQL_strg = SQL_strg clipped, " (", fix_nm(collength) clipped, ")"

# Syntax supports serial(starting_no) - starting_no is unavaliable
#      WHEN 7                           # serial
#         LET SQL_strg = SQL_strg clipped, " (", ")"

      WHEN 9                            # money
         LET SQL_strg = SQL_strg clipped, " (", fix_nm(collength) clipped, ")"

      WHEN 11                           # datetime
         LET SQL_strg = SQL_strg clipped, " (", fix_dt(collength) clipped, ")"

      WHEN 14                           # varchar
         LET SQL_strg = SQL_strg clipped, " (", fix_nm(collength) clipped, ")"

      WHEN 15                           # interval
         LET SQL_strg = SQL_strg clipped, " (", fix_dt(collength) clipped, ")"

   END CASE

   IF NONULL THEN
      LET SQL_strg = SQL_strg clipped, " NOT NULL"
   END IF

   RETURN SQL_strg

END FUNCTION

###########################################################################
# Turn collength into two numbers - return as string
###########################################################################
FUNCTION fix_nm(num)

DEFINE num integer,
       strg CHAR(8),
       i, j   SMALLINT,
       strg1, strg2 char(3)

   LET i = num / 256
   LET j = num MOD 256
   LET strg1 = i using "<<<"
   LET strg2 = j using "<<<"
   LET strg = strg1 clipped, ", ", strg2 clipped

   RETURN strg

END FUNCTION

###########################################################################
# Turn collength into meaningful date info - return as string
###########################################################################
FUNCTION fix_dt(num)
DEFINE num integer,
       i, j   SMALLINT,
       strg CHAR(20)

   LET i   = ((num mod 16) mod 12) + 1  # offset again
   LET j   = ((num / 16) mod 12) + 1    # offset again
   LET strg = datetype[j] clipped, " TO ", datetype[i] clipped

   RETURN strg

END FUNCTION

#######################################################################
# ensure we can open database
#######################################################################
FUNCTION db_check(dbname)

DEFINE dbname CHAR(64),
	msg CHAR(40),
       err  SMALLINT

     LET err = 0

     WHENEVER ERROR CONTINUE

     DATABASE dbname
     IF status != 0 THEN
        LET msg = "Can't open:", dbname clipped, "-", status
        ERROR msg
	SLEEP 1
        LET err = 1
     ELSE
        SET LOCK MODE TO WAIT 30

        IF STATUS THEN
           LET ONLINE_SW = 0
           LET max_parts = 8
        END IF

     END IF

     RETURN err

END FUNCTION

###################################################################
# Report section.
###################################################################

REPORT idx_rpt(rpt_rec, rpt_rec2, rpt_rec3, rpt_switch)

DEFINE rpt_rec RECORD
          tabname char(18),
          rowsize smallint,
          nrows integer,
          pages   SMALLINT
       END RECORD,
       rpt_rec2 RECORD
	  colname     CHAR(18),
          desc        CHAR(20),
	  occ_cnt     SMALLINT,
	  idxtype     CHAR(1),
	  clustered   CHAR(1),
	  uniq_cnt    DECIMAL,
	  joins       SMALLINT
       END RECORD,
       rpt_rec3 RECORD
          idxname char(18),
          idxtype char(1),
          clustered char(1),
          strg    char(300)
       END RECORD,
       rpt_switch smallint


OUTPUT
        TOP MARGIN 0
        BOTTOM MARGIN 0
        LEFT MARGIN 0

FORMAT
BEFORE GROUP OF rpt_rec.tabname
   SKIP 1 LINES
   NEED 10 LINES
   PRINT "Table : ", rpt_rec.tabname clipped
   PRINT "Rows  : ", rpt_rec.nrows, column 40, "Row Size : ", rpt_rec.rowsize
   IF rpt_rec.nrows > 0 THEN
      PRINT "Pages : ", rpt_rec.pages using "###,###,###"
   END IF
   SKIP 1 LINE
   PRINT "                   Src Idx       % Uniq  Poss.  Suit   Data"
   PRINT "Column             Hit Typ   Cl   Vals   Joins  ablty  Type"
   PRINT "___________________________________________________________________"

   SKIP 1 LINES

ON EVERY ROW

   CASE rpt_switch
      WHEN 1
         PRINT            rpt_rec2.colname clipped,
               column 20, rpt_rec2.occ_cnt using "###",
               column 25, rpt_rec2.idxtype,
               column 30, rpt_rec2.clustered,
               column 33, rpt_rec2.uniq_cnt using "###.##",
               column 42, rpt_rec2.joins using "###";
	IF rpt_rec2.occ_cnt > 0 THEN
           PRINT column 46, (rpt_rec2.occ_cnt * 
			    rpt_rec2.uniq_cnt * 
			    rpt_rec.pages * 
			    rpt_rec2.joins/100) MOD 9999.99
				USING "####.##";
        ELSE
           PRINT column 46, (rpt_rec2.uniq_cnt * 
			    rpt_rec.pages * 
			    rpt_rec2.joins/100) MOD 9999.99
				 USING "####.##";
        END IF
        PRINT column 55, rpt_rec2.desc clipped

     WHEN 2
         SKIP 1 LINE
         PRINT            rpt_rec3.idxname clipped,
               column 20, "Type: ", rpt_rec3.idxtype,
               column 30, "Clust: ", rpt_rec3.clustered
         PRINT rpt_rec3.strg WORDWRAP RIGHT MARGIN 75

     WHEN 3
         SKIP 1 LINE
         PRINT            rpt_rec3.idxname clipped,
               column 20, "Type: ", rpt_rec3.idxtype,
               column 30, "Clust: ", rpt_rec3.clustered
         PRINT rpt_rec3.strg WORDWRAP RIGHT MARGIN 75

   END CASE

AFTER GROUP OF rpt_rec.tabname
   SKIP 1 LINE

END REPORT


############################################################################
# calculate a geometric mean.
############################################################################
FUNCTION calc_mean(p_colname)

DEFINE p_colname CHAR(18),
	non_zero_val, i SMALLINT,
	db_i FLOAT(16)

   SELECT COUNT(*)
     INTO non_zero_val
     FROM idx_src
    WHERE colname = p_colname
      AND occ_cnt > 0

   DECLARE m_curs CURSOR FOR
      SELECT occ_cnt 
        FROM idx_src
       WHERE colname = p_colname
         AND occ_cnt > 0

   LET db_i = 1

   FOREACH m_curs INTO i
      LET db_i = db_i*i
   END FOREACH

# we now have db_i which is a product of all non-zero values, and
# non_zero_val which is the number of non-zero_values

   FOR i = 1 TO 9999
      IF i**non_zero_val > db_i THEN
         EXIT FOR
      END IF
   END FOR

   LET i = i - 1

   RETURN i

END FUNCTION
   
