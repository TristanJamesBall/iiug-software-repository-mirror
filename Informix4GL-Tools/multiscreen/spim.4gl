{
	@(#)spim.4gl	7.1 90/08/23
	@(#)Built by: FGLBLD Version 6.10 (09/02/1990)
	@(#)Main control program for SPI on Spi
}

DATABASE FGLBLD

GLOBALS "spig.4gl"

{ Module variables -- not accessible outside this file }
DEFINE
	sccs		CHAR(1)	{ Identifier string }

{ Dummy main program -- does the minimum reasonable work }
MAIN

	LET sccs = "@(#)spim.4gl	7.1 90/08/23"

	CALL std_options("SPI")
	DEFER INTERRUPT
	DEFER QUIT

	{ Initialise the SPI for spi -- terminate on failure }
	IF wop_spi() != 0 THEN
		EXIT PROGRAM 1
	END IF

	{ Can call mnu_spi many times }
	CALL mnu_spi()

	{ Normally call wcl_spi just once }
	CALL wcl_spi()

END MAIN

{ Simplified Perform control function }
FUNCTION mnu_spi()

	DEFINE
		offset	INTEGER,	{ Amount to jump by (next/previous) }
		junk	INTEGER

	CALL wmn_spi(2)

	LET offset = 0

	{ If re-entering this query screen }
	IF ct_spi.active_set > 0 THEN
		LET junk = csr_spi('C', offset)
	END IF

	MENU "SPI"

	COMMAND "Query" "Select set of data" HELP 1
		CASE qry_spi('Q')
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		WHEN 2	NEXT OPTION "Previous"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	COMMAND "Next" "Show next row of data" HELP 2
		LET ct_spi.direction = 1 { Forwards }
		CASE csr_spi('N', offset)
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		WHEN 2	NEXT OPTION "Previous"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	COMMAND "Previous" "Show previous row of data" HELP 3
		LET ct_spi.direction = 2 { Backwards }
		CASE csr_spi('P', offset)
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		WHEN 2	NEXT OPTION "Previous"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	COMMAND "Add" "Add new row of data" HELP 4
		CASE ins_spi()
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		WHEN 2	NEXT OPTION "Previous"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	COMMAND "Delete" "Delete current record" HELP 5
		CASE del_spi()
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		WHEN 2	NEXT OPTION "Previous"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	COMMAND "Update" "Amend current record" HELP 6
		CASE upd_spi()
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		WHEN 2	NEXT OPTION "Previous"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	COMMAND "Exit" "Exit SPI Menu" HELP 8
		LET INT_FLAG = FALSE
		MESSAGE ""
		EXIT MENU

	COMMAND KEY('0') LET offset = 10 * offset + 0
	COMMAND KEY('1') LET offset = 10 * offset + 1
	COMMAND KEY('2') LET offset = 10 * offset + 2
	COMMAND KEY('3') LET offset = 10 * offset + 3
	COMMAND KEY('4') LET offset = 10 * offset + 4
	COMMAND KEY('5') LET offset = 10 * offset + 5
	COMMAND KEY('6') LET offset = 10 * offset + 6
	COMMAND KEY('7') LET offset = 10 * offset + 7
	COMMAND KEY('8') LET offset = 10 * offset + 8
	COMMAND KEY('9') LET offset = 10 * offset + 9

	COMMAND KEY(F) { "First" "Jump to first selected row" }
		CASE csr_spi('F', offset)
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		WHEN 2	NEXT OPTION "Previous"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	COMMAND KEY(L) { "Last" "Jump to last selected row" }
		CASE csr_spi('L', offset)
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		WHEN 2	NEXT OPTION "Previous"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	COMMAND KEY(G) { "Goto" "Jump to specified row" }
		CASE csr_spi('G', offset)
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		WHEN 2	NEXT OPTION "Previous"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	COMMAND KEY(C) { "Current" "Re-fetch current row" }
		CASE csr_spi('C', offset)
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		WHEN 2	NEXT OPTION "Previous"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	COMMAND KEY('!')
		CALL shell_escape()
		{ An interrupt may have terminated the shell }
		LET INT_FLAG = FALSE 
		LET offset = 0

	COMMAND KEY(S) { "Same Query" "Re-execute enquiry" }
		CASE qry_spi('S')
		WHEN 0	NEXT OPTION "Query"
		WHEN 1	NEXT OPTION "Next"
		END CASE
		CALL check_interrupt()
		LET offset = 0

	END MENU

	CALL wio_spi(3)

END FUNCTION {do_spi}

{ Delete row }
FUNCTION del_spi()

	DEFINE
		junk			INTEGER,
		delete_failed	INTEGER

	CALL wio_spi(2)

	IF ct_spi.active_set <= 0 THEN
		ERROR "No current row to delete"
		LET ct_spi.direction = 0 { Query }
	ELSE
		{ Assume delete fails until it succeeds }
		LET delete_failed = TRUE
		CALL begin_work()
		IF gtu_spi(wr_spi.tabname) != 0 THEN
			ERROR "Current row has already been deleted"
			IF sc_delstr(ct_spi.list_number) THEN
				ERROR "Error from sc_delstr in del_spi"
			END IF
		ELSE
			CALL di1_spi()

			CALL wmn_spi(2)

			MENU "DELETE"
			COMMAND "No"
					"No, I do not wish to delete this row"
					HELP 10
				EXIT MENU
			COMMAND "Yes"
					"Yes, I really do want to delete this row"
					HELP 11
				IF INT_FLAG = TRUE THEN
					EXIT MENU
				END IF
				CALL iud_spi('D')
				IF STATUS != 0 THEN
					ERROR "Delete failed"
				ELSE
					MESSAGE "Row deleted"
					LET delete_failed = FALSE
					IF sc_delstr(ct_spi.list_number) THEN
						ERROR "Error from sc_delstr in del_spi"
					END IF
				END IF
				EXIT MENU
			END MENU
			CALL edu_spi()
			CALL end_work(delete_failed)
		END IF

		LET INT_FLAG = FALSE
		LET junk = csr_spi('D', 0)

	END IF

	RETURN ct_spi.direction

END FUNCTION {del_spi}

{ Change row }
FUNCTION upd_spi()

	DEFINE
		old_tabname	LIKE Spi.Tabname,
		junk			LIKE Spi.Tabname,
		update_failed	INTEGER

	CALL wio_spi(2)

	IF ct_spi.active_set <= 0 THEN
		ERROR "No current row to update"
	ELSE
		{ Assume update fails until it succeeds }
		LET update_failed = TRUE
		CALL begin_work()
		IF gtu_spi(wr_spi.tabname) != 0 THEN
			ERROR "Someone else has deleted/altered this row"
			IF sc_delstr(ct_spi.list_number) THEN
				ERROR "Error from sc_delstr in del_spi"
			END IF
		ELSE
			LET old_tabname = wr_spi.tabname
			{
			This call to di1_spi() is not needed if it only
			displays the current record.  If, however, it
			displays data from other tables, this call is
			necessary to show the other details.  Leave it in
			the code unless there are good reasons to remove it.
			}
			CALL di1_spi()
			MESSAGE "Edit data: press ESC when done"

			IF inp_spi('U') THEN
				CALL iud_spi('U')
				IF STATUS = 0 THEN
					MESSAGE "Record updated"
					LET update_failed = FALSE
					IF wr_spi.tabname != old_tabname THEN
						IF sc_updstr(ct_spi.list_number, wr_spi.tabname) THEN
							ERROR "Error from sc_updstr in upd_spi"
						END IF
					END IF
					LET cp_spi.* = wr_spi.*
				ELSE
					CALL ERR_PRINT(STATUS)
				END IF
			END IF
		END IF

		CALL edu_spi()
		CALL end_work(update_failed)
		LET junk = csr_spi('U', 0)

	END IF

	RETURN ct_spi.direction

END FUNCTION {upd_spi}

{ Add new row(s) }
FUNCTION ins_spi()

	DEFINE
		cpos		INTEGER,
		junk		INTEGER,
		iostatus	INTEGER,
		tabname		LIKE Spi.Tabname

	CALL wio_spi(2)

	{ Transaction will always be committed }
	CALL begin_work()

	{ Save current position to be restored }
	LET cpos = sc_numstr(ct_spi.list_number)
	IF cpos = 0 THEN
		LET cpos = 1
	END IF

	{ Loop terminates when interrupt detected }
	LET INT_FLAG = FALSE
	WHILE TRUE

		MESSAGE "Enter data: ESC to insert, INTR to abandon"
		LET wr_spi.* = nr_spi.*
		IF inp_spi('I') = FALSE THEN
			EXIT WHILE
		END IF

		CALL iud_spi('I')
		IF STATUS = 0 THEN
			IF sc_insstr(ct_spi.list_number, wr_spi.tabname) THEN
				ERROR "Error from sc_insstr in ins_spi"
			END IF
			LET cp_spi.* = wr_spi.*
			MESSAGE "Row inserted"
			SLEEP 2
		ELSE
			CALL ERR_PRINT(STATUS)
		END IF

	END WHILE

	LET INT_FLAG = FALSE
	CALL commit_work()
	CALL sc_getstr(ct_spi.list_number, 'A', cpos)	{ Restore current position }
		RETURNING iostatus, tabname
	IF iostatus < -1 THEN
		{ -1: ENOLIST is acceptable if interrupted before first entry }
		ERROR "Error from sc_getstr in ins_spi"
	END IF
	LET junk = csr_spi('I', 0)

	RETURN ct_spi.direction

END FUNCTION {ins_spi}

{ Move cursor in list -- does not use RDSQL cursors directly }
FUNCTION csr_spi(action, offset)

	DEFINE
		action		CHAR(1),
		offset		INTEGER,
		get_code	CHAR(1),
		get_jump	INTEGER,
		iostatus	INTEGER,
		fstatus		INTEGER

	CALL wi1_spi(2)

	LET get_code = 'R'	{ Relative move }
	LET get_jump = 0	{ No distance }

	IF offset = 0 THEN
		LET offset = 1
	END IF

	CASE action
	WHEN 'I'
		IF ct_spi.active_set = 0 THEN	{ No previous active list }
			LET get_code = 'F'
		ELSE
			LET get_jump = 1
		END IF
	WHEN 'D'
		IF ct_spi.direction = 1 THEN	{ Forwards }
			LET get_jump = 0
		END IF
		IF ct_spi.direction = 2 AND ct_spi.active_row != ct_spi.active_set THEN
			LET get_jump = -1
		END IF
	WHEN 'N'
		LET get_jump = offset
	WHEN 'P'
		LET get_jump = -offset
	WHEN 'F'
		LET get_code = 'F'
	WHEN 'L'
		LET get_code = 'L'
	WHEN 'U'
		LET get_code = 'C'
	WHEN 'C'
		LET get_code = 'C'
	WHEN 'G'
		LET get_code = 'A'
		LET get_jump = offset
	OTHERWISE
		ERROR "Program error in csr_spi"
		LET iostatus = sc_zapstr(ct_spi.list_number)
		LET action = 'E'
	END CASE


	{ See if we can find the correct row }
	{ NB: someone else may have deleted or changed it }
	LET fstatus = TRUE
	WHILE fstatus

		LET ct_spi.active_set = sc_cntstr(ct_spi.list_number)
		IF ct_spi.active_set <= 0 THEN
			{ No rows left in list }
			CASE action
			WHEN 'D'
				MESSAGE "All selected rows deleted"
			WHEN 'W'
				MESSAGE "One or more rows have been deleted by someone else"
			WHEN 'E'
				MESSAGE "An internal error has lost the selected data"
			WHEN 'G'
				MESSAGE "Report has been produced"
			OTHERWISE
				MESSAGE "No rows selected"
			END CASE
			LET ct_spi.direction = 0 { Query next }
			EXIT WHILE
		END IF

		{ Get key for requested row }
		CALL sc_getstr(ct_spi.list_number, get_code, get_jump)
			RETURNING iostatus, wr_spi.tabname
		IF iostatus < 0 THEN
			ERROR "Error from sc_getstr in csr_spi"
			LET iostatus = sc_zapstr(ct_spi.list_number)
			LET action = 'E'
			CONTINUE WHILE
		END IF

		LET ct_spi.active_row = sc_numstr(ct_spi.list_number)
		CASE
		WHEN ct_spi.active_row = 1 AND action = 'P'
			MESSAGE "No more rows going backwards"
			LET ct_spi.direction  = 1 { Forwards }
		WHEN ct_spi.active_row = ct_spi.active_set AND action = 'N'
			MESSAGE "No more rows going forwards"
			LET ct_spi.direction  = 2 { Backwards }
		OTHERWISE
			MESSAGE ""
		END CASE

		{ Fetch the data from Spi for Tabname }
		LET fstatus = get_spi(wr_spi.tabname)
		IF fstatus != 0 THEN
			{ It wasn't there -- so remove it from the list }
			IF sc_delstr(ct_spi.list_number) THEN
				ERROR "Error from sc_delstr in csr_spi"
				LET iostatus = sc_zapstr(ct_spi.list_number)
				LET action = 'E'
			ELSE
				{ Warn user and set up fetch of next row }
				LET action = 'W'
				LET get_code = 'R'
				IF ct_spi.direction = 1 THEN
					LET get_jump = 1
				ELSE
					LET get_jump = -1
				END IF
			END IF
		END IF

	END WHILE

	IF fstatus = 0 THEN
		CALL di1_spi()
		LET cp_spi.* = wr_spi.*
		IF action = 'W' THEN
			MESSAGE "One or more rows have been deleted by someone else"
		END IF
	ELSE
		CLEAR FORM
		LET cp_spi.* = nr_spi.*
	END IF

	LET ct_spi.active_row = sc_numstr(ct_spi.list_number)
	LET ct_spi.active_set = sc_cntstr(ct_spi.list_number)
	IF ct_spi.active_set > 0 THEN
		DISPLAY "--", ct_spi.active_row USING "&&&&/",
				ct_spi.active_set USING "&&&&", "--" AT 1, 1
	ELSE
		DISPLAY "-------------" AT 1, 1
	END IF
	RETURN ct_spi.direction

END FUNCTION {csr_spi}
