{
	@(#)spic.4gl	7.1 90/08/23
	@(#)Built by: FGLBLD Version 6.08 (01/12/1989)
	@(#)RDSQL Cursor Manipulation for SPI on Spi
}

DATABASE FGLBLD

GLOBALS "spig.4gl"

{ Module variables -- not accessible outside this file }
DEFINE
	sccs		CHAR(1)	{ Identifier string }

{ Initialize various bits and pieces }
FUNCTION wop_spi()

	DEFINE
		braindamaged	CHAR(110)

	LET sccs = "@(#)spic.4gl	7.1 90/08/23"

	{ Create dlist }
	LET ct_spi.list_number = sc_mkstr()
	IF ct_spi.list_number <= 0 THEN
		CALL fatal_error("Unable to create D-list in wop_spi")
	END IF

	{ Open menu and I/O windows; also open I/O forms and display first one }
	CALL wmn_spi(0)
	CALL wbd_spi(0)
	CALL wio_spi(0)
	CALL wi1_spi(0)
	CALL wi2_spi(0)
	CALL wi3_spi(0)
	CALL wi1_spi(2)

	{ Create null record }
	INITIALIZE nr_spi.* TO NULL
	LET cp_spi.* = nr_spi.*

	{ Create pre-defined cursors }
	{ Fetch current row from main database }
	LET braindamaged =
		" SELECT Spi.*",
		" FROM Spi",
		" WHERE Spi.Tabname = ?"
	PREPARE st_current FROM braindamaged
	DECLARE c_current CURSOR FOR st_current

	{ Fetch current row from main database for update }
	LET braindamaged =
		" SELECT Spi.*",
		" FROM Spi",
		" WHERE Spi.Tabname = ?",
		" FOR UPDATE"
	PREPARE st_update FROM braindamaged
	DECLARE c_update CURSOR FOR st_update

	{ Initialise counts etc }
	LET ct_spi.active_set = 0 { No rows selected }
	LET ct_spi.active_row = 0 { No current row }
	LET ct_spi.direction  = 0 { Query }
	LET ct_spi.query_done = 0 { No query constructed }
	LET ct_spi.op_mode    = 'D' { Display, not input, mode }
	RETURN 0 { Success }

END FUNCTION {wop_spi}

{ Clean up }
FUNCTION wcl_spi()

	DEFINE
		junk	INTEGER

	{ Destroy dlist }
	LET junk =  sc_rmstr(ct_spi.list_number)
	LET ct_spi.list_number = 0

	{ Close forms and windows }
	CALL wi3_spi(1)
	CALL wi2_spi(1)
	CALL wi1_spi(1)
	CALL wio_spi(1)
	CALL wbd_spi(1)
	CALL wmn_spi(1)

END FUNCTION {wcl_spi}

{ Create a select statement for the table }
FUNCTION cns_spi()

	DEFINE
		wh		CHAR(300),
		sl		CHAR(450),
		retval	INTEGER

	LET INT_FLAG = FALSE
	MESSAGE "Enter criteria: ESC to finish"
	CONSTRUCT wh ON 
		Spi.Tabname,
		Spi.Pkcol,
		Spi.Menuname,
		Spi.Basename
		FROM s_spi.*
	MESSAGE ""
	IF INT_FLAG THEN
		MESSAGE "Interrupt detected -- ignored"
		LET INT_FLAG = FALSE
		LET retval = FALSE
	ELSE
		LET sl =	"SELECT Spi.Tabname",
					" FROM Spi",
					" WHERE ", wh CLIPPED,
					" ORDER BY 1"
					{ Could be ORDER BY Spi.Tabname unless PK is Rowid }
		PREPARE st_select FROM sl
		LET retval = TRUE
	END IF

	RETURN retval

END FUNCTION {cns_spi}

{ Query for set of rows }
FUNCTION qry_spi(flag)

	DEFINE
		flag	CHAR(1)

	CALL wi1_spi(2)

	CLEAR FORM

	CASE
	WHEN flag = 'Q'
		{ Create new query }
		IF cns_spi() THEN
			DECLARE c_generate CURSOR FOR st_select
			LET ct_spi.query_done = TRUE
			CALL new_spi()
		END IF

	WHEN ct_spi.query_done
		{ Re-execute previous query }
		CALL new_spi()

	OTHERWISE
		ERROR "No previous query to execute"
		LET ct_spi.direction = 0 { Query }
	END CASE

	RETURN ct_spi.direction

END FUNCTION {qry_spi}

{ Generate list of rows satisfied by query condition }
FUNCTION new_spi()

	DEFINE
		pkey	CHAR(18)

	{ Remove current data from active list }
	IF sc_zapstr(ct_spi.list_number) THEN
		ERROR "Error from sc_zapstr in new_spi"
	END IF
	LET ct_spi.active_set = 0
	LET ct_spi.active_row = 0
	LET ct_spi.direction  = 0

	{ Select primary key values into temporary table }
	FOREACH c_generate INTO pkey
		IF INT_FLAG THEN
			ERROR "Interrupt detected -- SELECT stopped"
			LET INT_FLAG = FALSE
			EXIT FOREACH
		END IF
		IF sc_insstr(ct_spi.list_number, pkey) THEN
			ERROR "Error from sc_insstr in new_spi"
		END IF
	END FOREACH
	LET ct_spi.active_set = sc_cntstr(ct_spi.list_number)

	IF ct_spi.active_set > 0 THEN
		LET ct_spi.direction = csr_spi('F', 0)
	ELSE
		MESSAGE "No rows selected"
		SLEEP 2
		LET ct_spi.direction = 0 { Query }
	END IF

END FUNCTION {new_spi}

{ Change data in Spi }
FUNCTION iud_spi(flag)

	DEFINE
		flag	CHAR(1)

	WHENEVER ERROR CONTINUE
	CASE flag
	WHEN 'I'
		INSERT INTO Spi VALUES (wr_spi.*)
	WHEN 'U'
		UPDATE Spi
			SET Spi.* = wr_spi.*
			WHERE CURRENT OF c_update
	WHEN 'D'
		DELETE FROM Spi
			WHERE CURRENT OF c_update
	OTHERWISE
		ERROR "Unknown flag passed to iud_spi: ", flag
		LET STATUS = -1
	END CASE

	IF STATUS < -1 THEN
		CALL ERR_PRINT(STATUS)
	END IF

	WHENEVER ERROR STOP

END FUNCTION {iud_spi}

FUNCTION gtu_spi(pkey)

	DEFINE
		pkey	CHAR(18)

	OPEN c_update USING pkey
	IF STATUS != 0 THEN
		RETURN STATUS
	END IF
	FETCH c_update INTO wr_spi.*
	RETURN STATUS

END FUNCTION {gtu_spi}

FUNCTION edu_spi()

	WHENEVER ERROR CONTINUE
	CLOSE c_update
	WHENEVER ERROR STOP

END FUNCTION {edu_spi}

FUNCTION get_spi(pkey)

	DEFINE
		pkey	CHAR(18),
		fstatus	INTEGER

	OPEN c_current USING pkey
	LET fstatus = STATUS
	IF STATUS = 0 THEN
		FETCH c_current INTO wr_spi.*
		LET fstatus = STATUS
		CLOSE c_current
	END IF
	RETURN fstatus

END FUNCTION {get_spi}
