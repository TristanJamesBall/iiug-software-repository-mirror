{
	@(#)spi1.4gl	7.1 90/08/23
	@(#)Built by: FGLBLD Version 6.08 (01/12/1989)
	@(#)Input function for SPI on Spi
}

DATABASE FGLBLD

GLOBALS "spig.4gl"

{ Module variables -- not accessible outside this file }
DEFINE
	sccs		CHAR(1)	{ Identifier string }

{ Input function }
FUNCTION in1_spi()

	DEFINE
		io_status	INTEGER,
		field_no	INTEGER,
		n			INTEGER,
		iucode		CHAR(1) { 'I' Insert, 'U' Update }

	LET io_status = 2 { IO_DONE }
	LET io_spi.io_currform = 1
	LET io_spi.io_inbound  = TRUE
	LET n = io_spi.io_currform
	LET fc_spi.min_field = io_spi.io_fldnumlo[n]
	LET fc_spi.max_field = io_spi.io_fldnumhi[n]
	LET fc_spi.prev_field = 0

	CALL wi1_spi(2)

	INPUT i1_spi.* WITHOUT DEFAULTS FROM s_spi.* HELP 20

	ON KEY (F8, CONTROL-E)
		# Alternative exit input for FGLDB
		LET io_status = 3 { IO_INTR }
		EXIT INPUT

	ON KEY (F7, CONTROL-F)
		CALL hlp_spi()

	ON KEY (F6, CONTROL-P)
		CASE
		WHEN INFIELD(tabname)
			LET field_no = v01_spi("^P")
		WHEN INFIELD(pkcol)
			LET field_no = v02_spi("^P")
		WHEN INFIELD(menuname)
			LET field_no = v03_spi("^P")
		WHEN INFIELD(basename)
			LET field_no = v04_spi("^P")
		END CASE
		GOTO nxf_spi

	ON KEY (F5, CONTROL-B)
		CASE
		WHEN INFIELD(tabname)
			LET field_no = v01_spi("F5")
		WHEN INFIELD(pkcol)
			LET field_no = v02_spi("F5")
		WHEN INFIELD(menuname)
			LET field_no = v03_spi("F5")
		WHEN INFIELD(basename)
			LET field_no = v04_spi("F5")
		OTHERWISE
			ERROR "No pop-up facility is defined for this field"
		END CASE
		GOTO nxf_spi

		BEFORE FIELD tabname
			LET field_no = v01_spi("BF")
			GOTO nxf_spi

		AFTER FIELD tabname
			LET field_no = v01_spi("AF")
			GOTO nxf_spi

		BEFORE FIELD pkcol
			LET field_no = v02_spi("BF")
			GOTO nxf_spi

		AFTER FIELD pkcol
			LET field_no = v02_spi("AF")
			GOTO nxf_spi

		BEFORE FIELD menuname
			LET field_no = v03_spi("BF")
			GOTO nxf_spi

		AFTER FIELD menuname
			LET field_no = v03_spi("AF")
			GOTO nxf_spi

		BEFORE FIELD basename
			LET field_no = v04_spi("BF")
			GOTO nxf_spi

		AFTER FIELD basename
			LET field_no = v04_spi("AF")
			GOTO nxf_spi

		LABEL nxf_spi:
			IF field_no IS NOT NULL THEN
				CASE
				WHEN field_no = 0
					LET io_status = 0 { IO_CONT }
					EXIT INPUT
				WHEN field_no = 1
					NEXT FIELD  tabname
				WHEN field_no = 2
					NEXT FIELD  pkcol
				WHEN field_no = 3
					NEXT FIELD  menuname
				WHEN field_no = 4
					NEXT FIELD  basename
				OTHERWISE
					CALL xfl_spi(field_no)
					LET io_status = 0 { IO_CONT }
					EXIT INPUT
				END CASE
			END IF
	END INPUT

	CASE
	WHEN INT_FLAG = TRUE OR io_status = 3
		LET io_status = 3 { IO_INTR }
		LET INT_FLAG = FALSE
	WHEN io_status = 2 OR io_status = 1
		LET io_status = 2 { IO_DONE }
		EXIT CASE
	WHEN io_status = 0 { IO_CONT }
		EXIT CASE
	OTHERWISE
		ERROR "Can't happen" SLEEP 1
		LET io_status = 2 { IO_DONE }
	END CASE

	RETURN io_status

END FUNCTION {in1_spi}

{
	Validation Functions
	********************
	Unless a non-null value is assigned to retval,
	the INPUT statement will continue in the default manner.
	Do not assign a non-null value to retval without cause.
	In general, do not set retval for BF.
}

{ Validation code for Spi.tabname }
FUNCTION v01_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i1_spi.tabname = cp_spi.tabname
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i1_spi.tabname = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 1
		LET pr_spi.tabname = wr_spi.tabname
		LET retval = ffl_spi()
		# Insert code to skip tabname here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.tabname LIKE Spi.tabname
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di1_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v01_spi}

{ Validation code for Spi.pkcol }
FUNCTION v02_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i1_spi.pkcol = cp_spi.pkcol
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i1_spi.pkcol = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 2
		LET pr_spi.pkcol = wr_spi.pkcol
		# Insert code to skip pkcol here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.pkcol LIKE Spi.pkcol
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di1_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v02_spi}

{ Validation code for Spi.menuname }
FUNCTION v03_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i1_spi.menuname = cp_spi.menuname
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i1_spi.menuname = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 3
		LET pr_spi.menuname = wr_spi.menuname
		# Insert code to skip menuname here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.menuname LIKE Spi.menuname
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di1_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v03_spi}

{ Validation code for Spi.basename }
FUNCTION v04_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i1_spi.basename = cp_spi.basename
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i1_spi.basename = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 4
		LET pr_spi.basename = wr_spi.basename
		LET retval = lfl_spi()
		# Insert code to skip basename here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.basename LIKE Spi.basename
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di1_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v04_spi}

FUNCTION wi1_spi(cmd)

    DEFINE
		cmd		INTEGER

    CASE cmd
	WHEN 0
		OPEN FORM f_i1_spi FROM "spi1"
	WHEN 1
		CLOSE FORM f_i1_spi
	WHEN 2
		CALL wio_spi(2)
		DISPLAY FORM f_i1_spi
	WHEN 3
		CLEAR FORM
	OTHERWISE
		CALL fatal_error("Invalid command passed to wi1_spi")
    END CASE

END FUNCTION {wi1_spi}

FUNCTION di1_spi()

	IF ct_spi.op_mode = 'I' THEN
		DISPLAY BY NAME
			i1_spi.tabname,
			i1_spi.pkcol,
			i1_spi.menuname,
			i1_spi.basename
	ELSE
		DISPLAY BY NAME
			wr_spi.tabname,
			wr_spi.pkcol,
			wr_spi.menuname,
			wr_spi.basename
	END IF

END FUNCTION {di1_spi}
