{
	@(#)spii.4gl	7.1 90/08/23
	@(#)Built by: FGLBLD Version 6.08 (01/12/1989)
	@(#)Input function for SPI on Spi
}

DATABASE FGLBLD

GLOBALS "spig.4gl"

{ Module variables -- not accessible outside this file }
DEFINE
	defset		INTEGER,	{ 0 => default record not set }
	io_mode		CHAR(1),	{ I for input, U for update }
	sccs		CHAR(1)	{ Identifier string }

{ Help function }
FUNCTION hlp_spi()

	CASE
	WHEN INFIELD(tabname)		CALL SHOWHELP(100)
	WHEN INFIELD(pkcol)			CALL SHOWHELP(101)
	WHEN INFIELD(menuname)		CALL SHOWHELP(102)
	WHEN INFIELD(basename)		CALL SHOWHELP(103)
	WHEN INFIELD(opt_ins)		CALL SHOWHELP(104)
	WHEN INFIELD(afterfield)	CALL SHOWHELP(105)
	WHEN INFIELD(beforefield)	CALL SHOWHELP(106)
	WHEN INFIELD(controlb)		CALL SHOWHELP(107)
	WHEN INFIELD(controlp)		CALL SHOWHELP(108)
	WHEN INFIELD(opt_del)		CALL SHOWHELP(109)
	WHEN INFIELD(opt_upd)		CALL SHOWHELP(110)
	WHEN INFIELD(opt_rep)		CALL SHOWHELP(111)
	WHEN INFIELD(opt_sh)		CALL SHOWHELP(112)
	OTHERWISE
		LET sccs = "@(#)spii.4gl	7.1 90/08/23"
		ERROR "Sorry -- no help is defined for this field"
		SLEEP 3
	END CASE

END FUNCTION {hlp_spi}

{ Input function }
FUNCTION inp_spi(iucode)

	DEFINE
		io_status	INTEGER,
		io_form		INTEGER,
		field_no	INTEGER,
		iucode		CHAR(1) { 'I' Insert, 'U' Update }

	IF io_spi.io_init = FALSE THEN
		LET io_spi.io_nforms = 3
		LET io_spi.io_fldnumlo[1] = 1
		LET io_spi.io_fldnumhi[1] = 4
		LET io_spi.io_fldnumlo[2] = 5
		LET io_spi.io_fldnumhi[2] = 9
		LET io_spi.io_fldnumlo[3] = 10
		LET io_spi.io_fldnumhi[3] = 13
		LET io_spi.io_init = TRUE
	END IF

	LET io_status = 0 { IO_CONT }
	LET io_mode   = iucode
	LET io_spi.io_jumpto = NULL
	LET io_spi.io_nextform = 1

	LET ct_spi.op_mode = 'I'
	IF io_mode = 'I' THEN
		CALL sdf_spi()
	END IF

	{ Copy working record into I/O records }
	CALL cpi_spi()

	WHILE io_status = 0 { IO_CONT }
		CASE io_spi.io_nextform
		WHEN 1 LET io_status = in1_spi()
		WHEN 2 LET io_status = in2_spi()
		WHEN 3 LET io_status = in3_spi()
		OTHERWISE
			CALL fatal_error("Invalid value of io_form in inp_spi")
		END CASE
		CASE io_status
		WHEN 2 { IO_DONE }
			EXIT WHILE
		WHEN 3 { IO_INTR }
			EXIT WHILE
		WHEN 0 { IO_CONT }
			CONTINUE WHILE
		OTHERWISE
			ERROR "Can't happen" SLEEP 1
			LET io_status = 3 { IO_INTR }
		END CASE
	END WHILE

	IF io_status = 2 { IO_DONE } THEN
		# You should MODIFY this.
		# AFTER INPUT TYPE validation IS often easier here than IN an
		# AFTER INPUT clause within the INPUT statement.
		{ Copy I/O records into working record }
		LET io_status = 1 { IO_OKAY }
		CALL cpo_spi()
	ELSE
		LET INT_FLAG = FALSE
		LET io_status = FALSE
	END IF
	MESSAGE ""

	LET ct_spi.op_mode = 'D'
	RETURN io_status

END FUNCTION {inp_spi}

{ Set fc_spi.prev_field correctly }
FUNCTION spf_spi(vcode, retval)

	DEFINE
		vcode	CHAR(2),
		retval	INTEGER

	IF retval = 0 THEN
		{ Exit from multiscreen input }
		RETURN
	END IF

	IF vcode = "BF" THEN
		IF retval IS NOT NULL AND retval != fc_spi.curr_field THEN
			LET fc_spi.prev_field = fc_spi.curr_field
		END IF
	ELSE
		IF retval IS NULL OR retval != fc_spi.curr_field THEN
			LET fc_spi.prev_field = fc_spi.curr_field
		END IF
	END IF

END FUNCTION {spf_spi}

{ Set defaults }
FUNCTION sdf_spi()

	# ALL INPUT IS done WITHOUT DEFAULTS.
	# This FUNCTION IS used TO SET DEFAULTS.
	# Initialisation IS expensive -- do it just once.
	IF defset = 0 THEN
		LET defset = 1
		INITIALIZE dr_spi.tabname LIKE Spi.tabname
		INITIALIZE dr_spi.pkcol LIKE Spi.pkcol
		INITIALIZE dr_spi.menuname LIKE Spi.menuname
		INITIALIZE dr_spi.basename LIKE Spi.basename
		INITIALIZE dr_spi.opt_ins LIKE Spi.opt_ins
		INITIALIZE dr_spi.afterfield LIKE Spi.afterfield
		INITIALIZE dr_spi.beforefield LIKE Spi.beforefield
		INITIALIZE dr_spi.controlb LIKE Spi.controlb
		INITIALIZE dr_spi.controlp LIKE Spi.controlp
		INITIALIZE dr_spi.opt_del LIKE Spi.opt_del
		INITIALIZE dr_spi.opt_upd LIKE Spi.opt_upd
		INITIALIZE dr_spi.opt_rep LIKE Spi.opt_rep
		INITIALIZE dr_spi.opt_sh LIKE Spi.opt_sh
	END IF

	LET wr_spi.* = dr_spi.*

END FUNCTION {sdf_spi}

{ Copy working record into I/O records }
FUNCTION cpi_spi()

	LET i1_spi.tabname		= wr_spi.tabname
	LET i1_spi.pkcol		= wr_spi.pkcol
	LET i1_spi.menuname		= wr_spi.menuname
	LET i1_spi.basename		= wr_spi.basename

	LET i2_spi.opt_ins		= wr_spi.opt_ins
	LET i2_spi.afterfield	= wr_spi.afterfield
	LET i2_spi.beforefield	= wr_spi.beforefield
	LET i2_spi.controlb		= wr_spi.controlb
	LET i2_spi.controlp		= wr_spi.controlp

	LET i3_spi.opt_del		= wr_spi.opt_del
	LET i3_spi.opt_upd		= wr_spi.opt_upd
	LET i3_spi.opt_rep		= wr_spi.opt_rep
	LET i3_spi.opt_sh		= wr_spi.opt_sh

END FUNCTION {cpi_spi}

{ Copy I/O records into working record }
FUNCTION cpo_spi()

	LET wr_spi.tabname		= i1_spi.tabname
	LET wr_spi.pkcol		= i1_spi.pkcol
	LET wr_spi.menuname		= i1_spi.menuname
	LET wr_spi.basename		= i1_spi.basename

	LET wr_spi.opt_ins		= i2_spi.opt_ins
	LET wr_spi.afterfield	= i2_spi.afterfield
	LET wr_spi.beforefield	= i2_spi.beforefield
	LET wr_spi.controlb		= i2_spi.controlb
	LET wr_spi.controlp		= i2_spi.controlp

	LET wr_spi.opt_del		= i3_spi.opt_del
	LET wr_spi.opt_upd		= i3_spi.opt_upd
	LET wr_spi.opt_rep		= i3_spi.opt_rep
	LET wr_spi.opt_sh		= i3_spi.opt_sh

END FUNCTION {cpo_spi}

FUNCTION ffl_spi()

	DEFINE
		retval	INTEGER,
		maxfld	INTEGER,
		formno	INTEGER

	LET retval = NULL
	LET formno = io_spi.io_currform
	LET maxfld = io_spi.io_fldnumhi[formno]

	IF io_spi.io_inbound = TRUE THEN
		IF io_spi.io_jumpto IS NOT NULL THEN
			LET retval = io_spi.io_jumpto
		ELSE
			LET io_spi.io_inbound = FALSE
		END IF
		LET io_spi.io_jumpto = NULL
	ELSE
		IF fc_spi.prev_field = maxfld THEN
			LET retval = 0
			LET io_spi.io_nextform = inc_modulo(io_spi.io_currform,
											io_spi.io_nforms)
			LET io_spi.io_jumpto = NULL
		END IF
	END IF

	RETURN retval

END FUNCTION {ffl_spi}

FUNCTION lfl_spi()

	DEFINE
		retval	INTEGER,
		minfld	INTEGER,
		formno	INTEGER

	LET retval = NULL
	LET formno = io_spi.io_currform
	LET minfld = io_spi.io_fldnumlo[formno]

	IF io_spi.io_inbound = TRUE THEN
		LET io_spi.io_inbound = FALSE
	ELSE
		IF fc_spi.prev_field = minfld THEN
			LET retval = 0
			LET io_spi.io_nextform = dec_modulo(io_spi.io_currform,
										io_spi.io_nforms)
			LET formno = io_spi.io_nextform
			LET io_spi.io_jumpto = io_spi.io_fldnumhi[formno]
		END IF
	END IF

	RETURN retval

END FUNCTION {lfl_spi}

FUNCTION xfl_spi(field_no)

	DEFINE
		field_no	INTEGER,
		i			INTEGER

	FOR i = 1 TO io_spi.io_nforms
		IF (field_no >= io_spi.io_fldnumlo[i] AND
			field_no <= io_spi.io_fldnumhi[i]) THEN
			LET io_spi.io_nextform = i
			LET io_spi.io_jumpto = field_no
			EXIT FOR
		END IF
	END FOR

END FUNCTION {xfl_spi}
