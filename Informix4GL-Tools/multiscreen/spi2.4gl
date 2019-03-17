{
	@(#)spi2.4gl	7.1 90/08/23
	@(#)Built by: FGLBLD Version 6.08 (01/12/1989)
	@(#)Input function for SPI on Spi
}

DATABASE FGLBLD

GLOBALS "spig.4gl"

{ Module variables -- not accessible outside this file }
DEFINE
	sccs		CHAR(1)	{ Identifier string }

{ Input function }
FUNCTION in2_spi()

	DEFINE
		io_status	INTEGER,
		n			INTEGER,
		field_no	INTEGER,
		iucode		CHAR(1) { 'I' Insert, 'U' Update }

	LET io_status = 2 { IO_DONE }
	LET io_spi.io_currform = 2
	LET io_spi.io_inbound  = TRUE
	LET n = io_spi.io_currform
	LET fc_spi.min_field = io_spi.io_fldnumlo[n]
	LET fc_spi.max_field = io_spi.io_fldnumhi[n]
	LET fc_spi.prev_field = 0

	CALL wi2_spi(2)

	INPUT i2_spi.* WITHOUT DEFAULTS FROM s_spi.* HELP 20

	ON KEY (F8, CONTROL-E)
		# Alternative exit input for FGLDB
		LET io_status = 3 { IO_INTR }
		EXIT INPUT

	ON KEY (F7, CONTROL-F)
		CALL hlp_spi()

	ON KEY (F6, CONTROL-P)
		CASE
		WHEN INFIELD(opt_ins)
			LET field_no = v05_spi("^P")
		WHEN INFIELD(afterfield)
			LET field_no = v06_spi("^P")
		WHEN INFIELD(beforefield)
			LET field_no = v07_spi("^P")
		WHEN INFIELD(controlb)
			LET field_no = v08_spi("^P")
		WHEN INFIELD(controlp)
			LET field_no = v09_spi("^P")
		END CASE
		GOTO nxf_spi

	ON KEY (F5, CONTROL-B)
		CASE
		WHEN INFIELD(opt_ins)
			LET field_no = v05_spi("F5")
		WHEN INFIELD(afterfield)
			LET field_no = v06_spi("F5")
		WHEN INFIELD(beforefield)
			LET field_no = v07_spi("F5")
		WHEN INFIELD(controlb)
			LET field_no = v08_spi("F5")
		WHEN INFIELD(controlp)
			LET field_no = v09_spi("F5")
		OTHERWISE
			ERROR "No pop-up facility is defined for this field"
		END CASE
		GOTO nxf_spi

		BEFORE FIELD opt_ins
			LET field_no = v05_spi("BF")
			GOTO nxf_spi

		AFTER FIELD opt_ins
			LET field_no = v05_spi("AF")
			GOTO nxf_spi

		BEFORE FIELD afterfield
			LET field_no = v06_spi("BF")
			GOTO nxf_spi

		AFTER FIELD afterfield
			LET field_no = v06_spi("AF")
			GOTO nxf_spi

		BEFORE FIELD beforefield
			LET field_no = v07_spi("BF")
			GOTO nxf_spi

		AFTER FIELD beforefield
			LET field_no = v07_spi("AF")
			GOTO nxf_spi

		BEFORE FIELD controlb
			LET field_no = v08_spi("BF")
			GOTO nxf_spi

		AFTER FIELD controlb
			LET field_no = v08_spi("AF")
			GOTO nxf_spi

		BEFORE FIELD controlp
			LET field_no = v09_spi("BF")
			GOTO nxf_spi

		AFTER FIELD controlp
			LET field_no = v09_spi("AF")
			GOTO nxf_spi

		LABEL nxf_spi:
			IF field_no IS NOT NULL THEN
				CASE
				WHEN field_no = 0
					LET io_status = 0 { IO_CONT }
					EXIT INPUT
				WHEN field_no = 5
					NEXT FIELD  opt_ins
				WHEN field_no = 6
					NEXT FIELD  afterfield
				WHEN field_no = 7
					NEXT FIELD  beforefield
				WHEN field_no = 8
					NEXT FIELD  controlb
				WHEN field_no = 9
					NEXT FIELD  controlp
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
	WHEN io_status = 2 OR io_status = 1 { IO_NEUTRAL }
		LET io_status = 2 { IO_DONE }
		EXIT CASE
	WHEN io_status = 0 { IO_CONT }
		EXIT CASE
	OTHERWISE
		ERROR "Can't happen" SLEEP 1
		LET io_status = 2 { IO_DONE }
	END CASE

	RETURN io_status

END FUNCTION {in2_spi}

{ Validation code for Spi.opt_ins }
FUNCTION v05_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i2_spi.opt_ins = cp_spi.opt_ins
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i2_spi.opt_ins = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 5
		LET pr_spi.opt_ins = wr_spi.opt_ins
		LET retval = ffl_spi()
		# Insert code to skip opt_ins here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.opt_ins LIKE Spi.opt_ins
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di2_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v05_spi}

{ Validation code for Spi.afterfield }
FUNCTION v06_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i2_spi.afterfield = cp_spi.afterfield
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i2_spi.afterfield = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 6
		LET pr_spi.afterfield = wr_spi.afterfield
		# Insert code to skip afterfield here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.afterfield LIKE Spi.afterfield
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di2_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v06_spi}

{ Validation code for Spi.beforefield }
FUNCTION v07_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i2_spi.beforefield = cp_spi.beforefield
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i2_spi.beforefield = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 7
		LET pr_spi.beforefield = wr_spi.beforefield
		# Insert code to skip beforefield here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.beforefield LIKE Spi.beforefield
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di2_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v07_spi}

{ Validation code for Spi.controlb }
FUNCTION v08_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i2_spi.controlb = cp_spi.controlb
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i2_spi.controlb = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 8
		LET pr_spi.controlb = wr_spi.controlb
		# Insert code to skip controlb here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.controlb LIKE Spi.controlb
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di2_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v08_spi}

{ Validation code for Spi.controlp }
FUNCTION v09_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i2_spi.controlp = cp_spi.controlp
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i2_spi.controlp = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 9
		LET pr_spi.controlp = wr_spi.controlp
		LET retval = lfl_spi()
		# Insert code to skip controlp here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.controlp LIKE Spi.controlp
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di2_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v09_spi}

FUNCTION wi2_spi(cmd)

    DEFINE
		cmd		INTEGER

    CASE cmd
	WHEN 0
		OPEN FORM f_i2_spi FROM "spi2"
	WHEN 1
		CLOSE FORM f_i2_spi
	WHEN 2
		CALL wio_spi(2)
		DISPLAY FORM f_i2_spi
	WHEN 3
		CLEAR FORM
	OTHERWISE
		CALL fatal_error("Invalid command passed to wi2_spi")
    END CASE

END FUNCTION {wi2_spi}

FUNCTION di2_spi()

	IF ct_spi.op_mode = 'I' THEN
		DISPLAY BY NAME
			i2_spi.opt_ins,
			i2_spi.afterfield,
			i2_spi.beforefield,
			i2_spi.controlb,
			i2_spi.controlp
	ELSE
		DISPLAY BY NAME
			wr_spi.opt_ins,
			wr_spi.afterfield,
			wr_spi.beforefield,
			wr_spi.controlb,
			wr_spi.controlp
	END IF

END FUNCTION {di2_spi}
