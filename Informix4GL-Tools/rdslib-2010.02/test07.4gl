{ "@(#)$Id: test07.4gl,v 1.1 1990/05/18 10:36:57 john Exp $" }

GLOBALS "test08.4gl"

MAIN

	LET external_object = "hi there"
	CALL amplitude()
	CALL youngs_modulus()
	EXIT PROGRAM 0

END MAIN
