{
	@(#)shell.4gl	1.6 90/08/19
	@(#)Sphinx Informix Tools: General Library
	@(#)Provide shell escape -- allow user to run commands
	@(#)Author: JL
}

FUNCTION shell_escape()

	DEFINE
		sccs	CHAR(1),
		cmd		CHAR(80),
		ans		CHAR(1)

	LET INT_FLAG = FALSE
	LET ans = '!'
	WHILE ans = '!'
		PROMPT "! " FOR cmd
		IF INT_FLAG THEN
			LET INT_FLAG = FALSE
			EXIT WHILE
		END IF
		RUN cmd
		PROMPT "Hit any key to continue" FOR CHAR ans
		IF INT_FLAG THEN
			LET sccs = "@(#)shell.4gl	1.6 90/08/19"
			LET INT_FLAG = FALSE
			EXIT WHILE
		END IF
	END WHILE

END FUNCTION {shell_escape}
