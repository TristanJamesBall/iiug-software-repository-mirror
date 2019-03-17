{
	@(#)checkint.4gl	2.4 90/04/05
	@(#)Sphinx Informix Tools: General Library
	@(#)Interrupt checker
	@(#)Author: JL
}

{ Warn about ignored interrupt if interrupt has occurred }
FUNCTION check_interrupt()

	DEFINE
		sccs	CHAR(1)

	IF int_flag != 0 THEN
		LET sccs = "@(#)checkint.4gl	2.4 90/04/05"
		ERROR "Interrupt detected -- ignored"
		LET int_flag = 0
	END IF

END FUNCTION {check_interrupt}
