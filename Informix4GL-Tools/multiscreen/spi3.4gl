{
	@(#)spi3.4gl	7.1 90/08/23
	@(#)Built by: FGLBLD Version 6.08 (01/12/1989)
	@(#)Input function for SPI on Spi
}

DATABASE FGLBLD

GLOBALS "spig.4gl"

{ Module variables -- not accessible outside this file }
DEFINE
	sccs		CHAR(1)	{ Identifier string }

{ Input function }
FUNCTION in3_spi()

	DEFINE
		io_status	INTEGER,
		n			INTEGER,
		field_no	INTEGER

	LET io_status = 2 { IO_DONE }
	LET io_spi.io_currform = 3
	LET io_spi.io_inbound  = TRUE
	LET n = io_spi.io_currform
	LET fc_spi.min_field = io_spi.io_fldnumlo[n]
	LET fc_spi.max_field = io_spi.io_fldnumhi[n]
	LET fc_spi.prev_field = 0

	CALL wi3_spi(2)

	INPUT i3_spi.* WITHOUT DEFAULTS FROM s_spi.* HELP 20

	ON KEY (F8, CONTROL-E)
		# Alternative exit input for FGLDB
		LET io_status = 3 { IO_CONT }
		EXIT INPUT

	ON KEY (F7, CONTROL-F)
		CALL hlp_spi()

	ON KEY (F6, CONTROL-P)
		CASE
		WHEN INFIELD(opt_del)
			LET field_no = v10_spi("^P")
		WHEN INFIELD(opt_upd)
			LET field_no = v11_spi("^P")
		WHEN INFIELD(opt_rep)
			LET field_no = v12_spi("^P")
		WHEN INFIELD(opt_sh)
			LET field_no = v13_spi("^P")
		END CASE
		GOTO nxf_spi

	ON KEY (F5, CONTROL-B)
		CASE
		WHEN INFIELD(opt_del)
			LET field_no = v10_spi("F5")
		WHEN INFIELD(opt_upd)
			LET field_no = v11_spi("F5")
		WHEN INFIELD(opt_rep)
			LET field_no = v12_spi("F5")
		WHEN INFIELD(opt_sh)
			LET field_no = v13_spi("F5")
		OTHERWISE
			ERROR "No pop-up facility is defined for this field"
		END CASE
		GOTO nxf_spi

		BEFORE FIELD opt_del
			LET field_no = v10_spi("BF")
			GOTO nxf_spi

		AFTER FIELD opt_del
			LET field_no = v10_spi("AF")
			GOTO nxf_spi

		BEFORE FIELD opt_upd
			LET field_no = v11_spi("BF")
			GOTO nxf_spi

		AFTER FIELD opt_upd
			LET field_no = v11_spi("AF")
			GOTO nxf_spi

		BEFORE FIELD opt_rep
			LET field_no = v12_spi("BF")
			GOTO nxf_spi

		AFTER FIELD opt_rep
			LET field_no = v12_spi("AF")
			GOTO nxf_spi

		BEFORE FIELD opt_sh
			LET field_no = v13_spi("BF")
			GOTO nxf_spi

		AFTER FIELD opt_sh
			LET field_no = v13_spi("AF")
			GOTO nxf_spi

		LABEL nxf_spi:
			IF field_no IS NOT NULL THEN
				CASE
				WHEN field_no = 0
					LET io_status = 0 { IO_CONT }
					EXIT INPUT
				WHEN field_no = 10
					NEXT FIELD  opt_del
				WHEN field_no = 11
					NEXT FIELD  opt_upd
				WHEN field_no = 12
					NEXT FIELD  opt_rep
				WHEN field_no = 13
					NEXT FIELD  opt_sh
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

END FUNCTION {in3_spi}

{ Validation code for Spi.opt_del }
FUNCTION v10_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i3_spi.opt_del = cp_spi.opt_del
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i3_spi.opt_del = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 10
		LET pr_spi.opt_del = wr_spi.opt_del
		LET retval = ffl_spi()
		# Insert code to skip opt_del here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.opt_del LIKE Spi.opt_del
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di3_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v10_spi}

{ Validation code for Spi.opt_upd }
FUNCTION v11_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i3_spi.opt_upd = cp_spi.opt_upd
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i3_spi.opt_upd = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 11
		LET pr_spi.opt_upd = wr_spi.opt_upd
		# Insert code to skip opt_upd here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.opt_upd LIKE Spi.opt_upd
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di3_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v11_spi}

{ Validation code for Spi.opt_rep }
FUNCTION v12_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i3_spi.opt_rep = cp_spi.opt_rep
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i3_spi.opt_rep = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 12
		LET pr_spi.opt_rep = wr_spi.opt_rep
		# Insert code to skip opt_rep here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.opt_rep LIKE Spi.opt_rep
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di3_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v12_spi}

{ Validation code for Spi.opt_sh }
FUNCTION v13_spi(vcode)

	DEFINE
		vcode	CHAR(2),	{ AF, BF, ^P or F5 }
		retval	INTEGER		{ Next field number }

	LET retval = NULL

	CASE
	WHEN vcode = "^P"
		LET i3_spi.opt_sh = cp_spi.opt_sh
		LET retval = next_field(fc_spi.*)
	WHEN vcode = "F5"
		ERROR "Sorry -- pop-up facility is not available"
		LET retval = fc_spi.curr_field
		# LET i3_spi.opt_sh = pop_xreftable()
		# LET retval = next_field(fc_spi.*)
	WHEN vcode = "BF"
		LET fc_spi.curr_field = 13
		LET pr_spi.opt_sh = wr_spi.opt_sh
		LET retval = lfl_spi()
		# Insert code to skip opt_sh here
	# WHEN vcode = "AF"
		# Normally there is no code needed here
	END CASE

	# Do not validate in BEFORE FIELD (normally)
	IF vcode != "BF" THEN
		# This validation should be normally be replaced
		# WHENEVER ERROR CONTINUE
		# VALIDATE wr_spi.opt_sh LIKE Spi.opt_sh
		# WHENEVER ERROR STOP
		# IF STATUS != 0 THEN
			# CALL ERR_PRINT(STATUS)
			# SLEEP 2
			# LET retval = fc_spi.curr_field
		# END IF
		CALL di3_spi()
	END IF

	CALL spf_spi(vcode, retval)

	RETURN retval

END FUNCTION {v13_spi}

FUNCTION wi3_spi(cmd)

    DEFINE
		cmd		INTEGER

    CASE cmd
	WHEN 0
		OPEN FORM f_i3_spi FROM "spi3"
	WHEN 1
		CLOSE FORM f_i3_spi
	WHEN 2
		CALL wio_spi(2)
		DISPLAY FORM f_i3_spi
	WHEN 3
		CLEAR FORM
	OTHERWISE
		CALL fatal_error("Invalid command passed to wi3_spi")
    END CASE

END FUNCTION {wi3_spi}

FUNCTION di3_spi()

	IF ct_spi.op_mode = 'I' THEN
		DISPLAY BY NAME
			i3_spi.opt_del,
			i3_spi.opt_upd,
			i3_spi.opt_rep,
			i3_spi.opt_sh
	ELSE
		DISPLAY BY NAME
			wr_spi.opt_del,
			wr_spi.opt_upd,
			wr_spi.opt_rep,
			wr_spi.opt_sh
	END IF

END FUNCTION {di3_spi}
