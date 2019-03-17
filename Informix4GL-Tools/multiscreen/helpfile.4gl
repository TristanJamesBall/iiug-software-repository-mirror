-- @(#)helpfile.4gl	1.4 93/11/02
-- @(#)JLSS Informix Tools: General Library
-- @(#)Maintain stack of helpfile names
-- @(#)Author: JL


{
This code maintains a stack of help file names.  Whenever a new file
is pushed onto the stack, the stack pointer is incremented.  If there
is still space on the stack, the name is put onto the stack; in any
case, it is made into the current help file.  The pop function
recogises whether it has a record of the correct help file name, and
if it has, the current help file is changed; in any case, the stack
pointer is decremented unless it would then go negative.
}

DEFINE
	stack		ARRAY[10] OF CHAR(64),
	sp			INTEGER

{ Push helpfile on to stack and make it the current help file }
FUNCTION psh_helpfile(filename)

	DEFINE
		filename	CHAR(64)

	LET sp = sp + 1
	IF sp <= 10 THEN
		LET stack[sp] = filename
	END IF

	OPTIONS HELP FILE filename

END FUNCTION {psh_helpfile}

{ Pop helpfile off stack and make it the current help file }
FUNCTION pop_helpfile()

	DEFINE
		filename	CHAR(64)

	IF sp > 0 AND sp <= 10 THEN
		LET filename = stack[sp]
		OPTIONS HELP FILE filename
	END IF

	IF sp > 0 THEN
		LET sp = sp - 1
	END IF

END FUNCTION {pop_helpfile}

{ Return name of current help file }
FUNCTION cur_helpfile()

	DEFINE
		filename	CHAR(64),
		sccs		CHAR(1)

	IF sp > 0 AND sp <= 10 THEN
		LET filename = stack[sp]
	ELSE
		LET filename = NULL
		LET sccs = "@(#)helpfile.4gl	1.4 93/11/02"
	END IF

	RETURN filename

END FUNCTION {cur_helpfile}

{ Return text of message number from help file }
FUNCTION help_message(msgnum)

	DEFINE
		msgnum	INTEGER,
		s		CHAR(512)

	IF sp > 0 AND sp <= 10 THEN
		LET s = fgl_msgtext(stack[sp], msgnum)
	ELSE
		LET s = NULL
	END IF

	RETURN s

END FUNCTION {help_message}

FUNCTION fgl_msgtext(fname, msgnum)

	DEFINE
		fname	CHAR(30),
		msgnum	INTEGER,
		msgtxt	CHAR(512)

	IF fgl_msgopen(fname) != 0 THEN
		LET msgtxt = NULL
	ELSE
		LET msgtxt = fgl_msgread(msgnum)
		CALL fgl_msgclose()
	END IF

END FUNCTION {fgl_msgtext}
