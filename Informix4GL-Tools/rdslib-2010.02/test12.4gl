{ "@(#)$Id: test12.4gl,v 1.1 1992/06/28 12:36:24 jl Exp $" }

REPORT rep_test(i, j)

	DEFINE
		i	INTEGER,
		j	INTEGER

	OUTPUT REPORT TO "/dev/null"

	FORMAT EVERY ROW

END REPORT
