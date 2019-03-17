{
	@(#)interr.4gl	7.1 90/08/23
	@(#)Sphinx informix Tools: Error handling
	@(#)Record internal and fatal errors
	@(#)Assumes use of std_options
	@(#)Author: JL
}

{ Record irrecoverable error }
FUNCTION fatal_error(s)

	DEFINE
		s		CHAR(512),
		sccs	CHAR(1)

	LET sccs = "@(#)interr.4gl	7.1 90/08/23"
	CALL logerror(s)
	ERROR "A serious internal error has occurred -- please report to DBA"
	SLEEP 5
	EXIT PROGRAM 1

END FUNCTION {fatal_error}

{ Record error which can be survived }
FUNCTION internal_error(s)

	DEFINE
		s	CHAR(512)

	CALL logerror(s)
	ERROR "An internal error has been detected -- please report to DBA"
	SLEEP 3

END FUNCTION {internal_error}
