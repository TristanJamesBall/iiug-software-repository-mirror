###############################################################################
#
# Dialogue box library courtesy of Alan Popiel - Denver Co.
#
###############################################################################

GLOBALS

DEFINE	atcol	SMALLINT,	{ column position of left edge of box }
		ident 		char(80),
	atrow	SMALLINT,	{ row position of top edge of box }
	ncols	SMALLINT,	{ computed number of columns in box }
	nrows	SMALLINT,	{ computed number of rows in box }
	nlines	SMALLINT,	{ number of lines of msg_text }
	textline ARRAY[10] OF CHAR(74)	{ separated lines of msg_text }

END GLOBALS


{ module util_box.4gl - Dialog box utility functions
  author:	R. Alan Popiel,  President, Popiel Computing
  version:	2.10
  date:		04 Sep 1992


  NOTE:		This software is hereby placed in the public domain.  Popiel 
		Computing retains no rights or responsibility to this software.

		*** USE OF THIS SOFTWARE IS ENTIRELY AT YOUR OWN RISK. ***

		While Popiel Computing has made reasonable efforts to ensure 
		that these functions operate correctly, we make no claims as 
		their merchantability or fitness for any particular purpose.


  purpose:	This module contains utility functions for displaying dialog
		boxes, etc., on the screen.  All functions in this module 
		display a dialog box similar to this on the computer screen:

    +--------------------------+    upper left corner at 10,nn* or 'rw','cl'
    |     Centered 'title'     |    title and blank line omitted, if title = ""
    |                          |
    | 'msg_text', line 1       |   *nn will be computed to approximately
    | 'msg_text', line 2, etc. |    center the box horizontally in 80 cols.
    |                          |
    | 'ask_for' prompt string  |    'alert' does not use 'ask_for'
    +--------------------------+

  functions included:

    FUNCTION alert	   - no 'ask_for' or value, 3 second delay, auto close
    FUNCTION alert_at	   - same as above, with positioning

    FUNCTION button	   - generalized button box handler
    FUNCTION button_at	   - same as above, with positioning

    FUNCTION dialog	   - generalized dialog box handler, no validation on
				return value
    FUNCTION dialog_at	   - same as above, with positioning

    FUNCTION notify	   - 'ask_for' = "Press any key.", no return value
    FUNCTION notify_at     - same as above, with positioning

    FUNCTION accept_cancel - 'ask_for' = accept/cancel buttons, value in [AC]
    FUNCTION accept_cancel_at - same as above, with positioning

    FUNCTION screen_print  - 'ask_for' = screen/print/exit buttons, value in [SPX]
    FUNCTION screen_print_at - same as above, with positioning

    FUNCTION yes_no	   - 'ask_for' = yes/no buttons, value in [YN]
    FUNCTION yes_no_at     - same as above, with positioning
}


###############################################################################

FUNCTION alert ( title, msg_text )

{ purpose:	Display an alert box with message, then close it.
  inputs:	1. title:    (optional) text of title for alert box.
		2. msg_text: text of message, with | between lines.
  output:	displayed alert box.
}
DEFINE	title	CHAR(64),
	msg_text CHAR(512)

CALL alert_at ( 10, -1, title, msg_text )

END FUNCTION { alert }


FUNCTION alert_at ( rw, cl, title, msg_text )

{ purpose:	Display an alert box with message, then close it.
  inputs:	1. rw:       row location of top edge of dialog box. 
		2. cl:       column location of left edge of dialog box
		3. title:    (optional) text of title for dialog box.
		4. msg_text: text of message, with | between lines.
  output:	displayed dialog box.
}
DEFINE	rw	SMALLINT,
	cl	SMALLINT,
	title	CHAR(64),
	msg_text CHAR(512)

let ident = "@(#)$Header: dialg_lib.4gl,v 1.2 94/01/26 16:06:25 hmgr Exp $"
LET atrow = rw
LET atcol = cl
LET ncols = LENGTH ( title ) + 2

IF ncols = 2 THEN		{ Special case for alerts without titles: }
    LET msg_text = "|", msg_text CLIPPED, "||"
END IF				{ Prevent one-line box which fouls up menus. }

CALL parse_text ( msg_text )
				{ Compute box dimensions. }
LET ncols = ncols  + 2
LET nrows = nlines
IF LENGTH ( title ) > 0 THEN
    LET nrows = nrows + 2
END IF

CALL open_dialog_box ( title )

SLEEP 3

CALL close_dialog_box ()

END FUNCTION { alert_at }

###############################################################################

FUNCTION button ( title, msg_text, ask_for, okay ) { RETURNING CHAR(1) }

{ purpose:      Display dialog box with buttons.
  inputs:	1. title:    (optional) text of title for dialog box.
                2. msg_text: text of message, with | between lines.
		3. ask_for:  text of prompt message.
		4. okay:     list of acceptable input chars.  format: "[ABC]".
  outputs:      1. displayed dialog box.
                2. function value: character entered by user, validated against
		   "okay" characters.
}
DEFINE  title   CHAR(64),
        msg_text CHAR(512),
        ask_for CHAR(64),
	okay	CHAR(8)

RETURN button_at ( 10, -1, title, msg_text, ask_for, okay )

END FUNCTION { button }


FUNCTION button_at ( rw, cl, title, msg_text, ask_for, okay )
		{ RETURNING CHAR(1) }

{ purpose:      Display dialog box with buttons.
  inputs:	1. rw:       row location of top edge of dialog box. 
		2. cl:       column location of left edge of dialog box
		3. title:    (optional) text of title for dialog box.
                4. msg_text: text of message, with | between lines.
		5. ask_for:  text of prompt message.
		6. okay:     list of acceptable input chars.  format: "[ABC]".
  outputs:      1. displayed dialog box.
                2. function value: character entered by user, validated against
		   "okay" characters.
}
DEFINE  rw	SMALLINT,
	cl	SMALLINT,
	title   CHAR(64),
        msg_text CHAR(512),
        ask_for CHAR(64),
	okay	CHAR(8),

        answer  CHAR(1),	{ single character, input by user }
	last_ok	SMALLINT	{ position of last okay character }

LET atrow = rw
LET atcol = cl
LET ncols = LENGTH ( title ) + 2

CALL parse_text ( msg_text )
LET ask_for = buttons ( ask_for )

				{ Compute box dimensions. }
LET ncols = ncols  + 2
LET nrows = nlines + 2
IF LENGTH ( title ) > 0 THEN
    LET nrows = nrows + 2
END IF
 
CALL open_dialog_box ( title )
				{ Prompt for and get user response. }
LET INT_FLAG = FALSE
LET answer   = " "
LET okay     = UPSHIFT ( okay )
LET last_ok  = LENGTH  ( okay ) - 1
WHILE TRUE
    PROMPT ask_for CLIPPED, " " FOR CHAR answer

    CASE
    WHEN INT_FLAG
        LET INT_FLAG = FALSE
        LET answer   = okay[last_ok]
    WHEN LENGTH ( answer ) < 1 
        LET answer   = okay[2]
    OTHERWISE
        LET answer   = UPSHIFT ( answer )
    END CASE

    IF answer MATCHES okay THEN
        EXIT while
    ELSE
        ERROR ""
    END IF
END WHILE

CALL close_dialog_box ()

RETURN answer

END FUNCTION { button_at }

###############################################################################

FUNCTION dialog ( title, msg_text, ask_for ) { RETURNING CHAR(1) }

{ purpose:	Display generalized dialog box.
  inputs:	1. title:    (optional) text of title for dialog box
		2. msg_text: text of message, with | between lines
		3. ask_for:  (optional) text of prompt message
  outputs:	1. displayed dialog box
		2. function value: character entered by user, unvalidated
}
DEFINE	title	 CHAR(64),
	msg_text CHAR(512),
	ask_for	 CHAR(64)

RETURN dialog_at ( 10, -1, title, msg_text, ask_for )

END FUNCTION { dialog }


FUNCTION dialog_at ( rw, cl, title, msg_text, ask_for ) { RETURNING CHAR(1) }

{ purpose:	Display generalized dialog box.
  inputs:	1. rw:       row location of top edge of dialog box. 
		2. cl:       column location of left edge of dialog box
		3. title:    (optional) text of title for dialog box
		4. msg_text: text of message, with | between lines
		5. ask_for:  (optional) text of prompt message
  outputs:	1. displayed dialog box
		2. function value: character entered by user, unvalidated
}
DEFINE	rw	SMALLINT,
	cl	SMALLINT,
	title	CHAR(64),
	msg_text CHAR(512),
	ask_for	CHAR(64),

	answer	CHAR(1)		{ single character, input by user }

LET atrow = rw
LET atcol = cl
LET ncols = LENGTH ( title ) + 2

CALL parse_text ( msg_text )
				{ Set default prompt string, if necessary. }
IF LENGTH ( ask_for ) = 0 THEN
    LET ask_for = " Press any key to continue."
ELSE
    IF ask_for[1] != " " THEN
        LET ask_for = " ", ask_for CLIPPED
    END IF
END IF
				{ Compute box dimensions. }
IF LENGTH ( ask_for ) > ncols THEN
    LET ncols = LENGTH ( ask_for )
END IF
LET ncols = ncols  + 2
LET nrows = nlines + 2
IF LENGTH ( title ) > 0 THEN
    LET nrows = nrows + 2
END IF

CALL open_dialog_box ( title )
				{ Prompt for and get user response. }
PROMPT ask_for CLIPPED, " " FOR CHAR answer

CALL close_dialog_box ()

RETURN answer

END FUNCTION { dialog_at }

###############################################################################

FUNCTION notify ( title, msg_text )

{ purpose:	Display generalized dialog box.
  inputs:	1. title:    (optional) text of title for dialog box.
		2. msg_text: text of message, with | between lines.
  output:	displayed dialog box.
}
DEFINE  title   CHAR(64),
        msg_text CHAR(512)

CALL notify_at ( 10, -1, title, msg_text )

END FUNCTION { notify }
 

FUNCTION notify_at ( rw, cl, title, msg_text )

{ purpose:	Display generalized dialog box.
  inputs:	1. title:    (optional) text of title for dialog box.
		2. msg_text: text of message, with | between lines.
  output:	displayed dialog box.
}
DEFINE	rw	SMALLINT,
	cl	SMALLINT,
	title	CHAR(64),
	msg_text CHAR(512),

	answer	CHAR(1)		{ single character, input by user }

LET answer = dialog_at ( rw,cl, title, msg_text, " Press space bar to continue." )

END FUNCTION { notify }
 
###############################################################################

{ Generally useful button box routines. }
 
###############################################################################
 
FUNCTION accept_cancel ( title, msg_text ) { RETURNING CHAR(1) }

{ purpose:      Display dialog box with accept/cancel buttons.
  inputs:	1. title:    (optional) text of title for dialog box
                2. msg_text: text of message, with | between lines
  outputs:      1. displayed dialog box
                2. function value: character entered by user, either "A" or "C"
}
DEFINE  title   CHAR(64),
        msg_text CHAR(512)

RETURN button_at ( 10, -1, title, msg_text, " ((Accept))  (Cancel)", "[AC]" )

END FUNCTION { accept_cancel }


FUNCTION accept_cancel_at ( rw, cl, title, msg_text ) { RETURNING CHAR(1) }

{ purpose:      Display dialog box with accept/cancel buttons.
  inputs:	1. rw:       row location of top edge of dialog box. 
		2. cl:       column location of left edge of dialog box
		3. title:    (optional) text of title for dialog box
                4. msg_text: text of message, with | between lines
  outputs:      1. displayed dialog box
                2. function value: character entered by user, either "A" or "C"
}
DEFINE	rw	SMALLINT,
	cl	SMALLINT,
	title   CHAR(64),
        msg_text CHAR(512)

RETURN button_at ( rw, cl, title, msg_text, " ((Accept))  (Cancel)", "[AC]" )

END FUNCTION { accept_cancel_at }

###############################################################################
 
FUNCTION screen_print ( title, msg_text ) { RETURNING CHAR(1) }

{ purpose:      Display dialog box with screen/print/exit buttons.
  inputs:	1. title:    (optional) text of title for dialog box
                2. msg_text: text of message, with | between lines
  outputs:      1. displayed dialog box
                2. function value: character entered by user, one of "S","P","X"
}
DEFINE  title   CHAR(64),
        msg_text CHAR(512)

RETURN button_at ( 10, -1, title, msg_text, 
		 " ((Screen))  (Print)  (eXit)", "[SPX]" )

END FUNCTION { screen_print_at }


FUNCTION screen_print_at ( rw, cl, title, msg_text ) { RETURNING CHAR(1) }

{ purpose:      Display dialog box with screen/print/exit buttons.
  inputs:	1. rw:       row location of top edge of dialog box. 
		2. cl:       column location of left edge of dialog box
		3. title:    (optional) text of title for dialog box
                4. msg_text: text of message, with | between lines
  outputs:      1. displayed dialog box
                2. function value: character entered by user, one of "S","P","X"
}
DEFINE  rw	SMALLINT,
	cl	SMALLINT,
	title   CHAR(64),
        msg_text CHAR(512)

RETURN button_at ( rw, cl, title, msg_text,
		 " ((Screen))  (Print)  (eXit)", "[SPX]" )

END FUNCTION { screen_print_at }

###############################################################################
 
FUNCTION yes_no ( title, msg_text ) { RETURNING CHAR(1) }

{ purpose:      Display dialog box with yes/no buttons.
  inputs:	1. title:    (optional) text of title for dialog box
                2. msg_text: text of message, with | between lines
  outputs:      1. displayed dialog box
                2. function value: character entered by user, either "Y" or "N"
}
DEFINE  title    CHAR(64),
        msg_text CHAR(512)

RETURN button_at ( 10, -1, title, msg_text, "  ((Yes))  (No)", "[YN]" )
 
END FUNCTION { yes_no }

 
FUNCTION yes_no_at ( rw, cl, title, msg_text ) { RETURNING CHAR(1) }

{ purpose:      Display dialog box with yes/no buttons.
  inputs:	1. rw:       row location of top edge of dialog box. 
		2. cl:       column location of left edge of dialog box
		3. title:    (optional) text of title for dialog box
                4. msg_text: text of message, with | between lines
  outputs:      1. displayed dialog box
                2. function value: character entered by user, either "Y" or "N"
}
DEFINE  rw	SMALLINT,
	cl	SMALLINT,
	title   CHAR(64),
        msg_text CHAR(512)

RETURN button_at ( rw, cl, title, msg_text, "  ((Yes))  (No)", "[YN]" )
 
END FUNCTION { yes_no_at }

###############################################################################

{ Internal routines.  Not intended for external use. }

###############################################################################

FUNCTION buttons ( ask_for ) { RETURNING CHAR(64) }

{ purpose:	Construct a prompt string containing centered "buttons".
  inputs:	1. ask_for: simulated buttons, as prompt string.
		2. ncols: number of columns in box.
  outputs:	1. functions value: centered prompt string.
		2. ncols: possibly incremented number of columns in box.
  NOTE: This function is intended for use ONLY by routines in this module. 
}
DEFINE	ask_for CHAR(64),
	blanks	CHAR(64),
	n	SMALLINT

IF LENGTH ( ask_for ) > ncols THEN
    LET ncols = LENGTH ( ask_for )
END IF
LET blanks = "                                                                "
LET n = ( ncols - LENGTH ( ask_for ) ) / 2
IF n > 0 THEN
    LET ask_for = blanks[1,n], ask_for CLIPPED
END IF
RETURN ask_for

END FUNCTION { buttons }

###############################################################################

FUNCTION close_dialog_box ()
 
{ purpose:      Close window and reset position of PROMPT LINE.
  input:        none.
  outputs:      1. closed dialog box.
                2. OPTIONS reset.
  NOTE: This function is intended for use ONLY by routines in this module. 
}
CLOSE WINDOW dialog_box
OPTIONS PROMPT LINE FIRST

END FUNCTION { close_dialog_box }

###############################################################################

FUNCTION open_dialog_box ( title )

{ purpose:      Open window and display title, if any, and message text.
  input:        title:    (optional) text of title for dialog box
  outputs:      1. displayed dialog box.
                2. function value: 0 or 2, used as affset for positioning the
		   rest of the line in the dialog box.
  NOTE: This function is intended for use ONLY by routines in this module. 
}
DEFINE  title   CHAR(64),
 
	j, k, n	SMALLINT,	{ scratch indices used for positioning, etc. }
        topline CHAR(64)	{ variable used to construct title line }

IF atrow <= 0 OR atrow >= 50 THEN { Test for uninitialized row. }
    LET atrow = 10
END IF
IF atcol <= 0 OR atcol >= 70 THEN { Test for "center box" flag: atcol <= 0 }
    LET atcol = (80 - ncols) / 2 + 1
END IF
OPEN WINDOW dialog_box AT atrow,atcol WITH nrows ROWS, ncols COLUMNS
    ATTRIBUTE (BORDER, PROMPT LINE LAST)
IF LENGTH ( title ) > 0 THEN
    LET topline =
        "                                                                "
    LET n = ( ncols - LENGTH ( title ) ) / 2
    LET topline = topline[1,n], title CLIPPED
    DISPLAY topline AT 1,1
    LET n = 2
ELSE
    LET n = 0
END IF
				{ Display message text. }
FOR j = 1 TO nlines
    LET k = j + n
    DISPLAY textline[j] AT k,2
END FOR

END FUNCTION { open_dialog_box }

###############################################################################

FUNCTION parse_text ( msg_text )

{ purpose:	Parse msg_text into lines.
  inputs:	1. msg_text: text of message, with | between lines
		2. ncols: (minimum) number of columns in box
  outputs:	1. ncols: (possibly) updated number of columns in box, based
			  on widest line in textline array
		2. nlines: number of lines in textline array 
		3. textline: array containing separated lines of msg_text
  NOTE: This function is intended for use ONLY by routines in this module. 
}
DEFINE	msg_text CHAR(512),	{ text of message, with | between lines }

	j, k, n	SMALLINT,	{ indexes used to parse msg_text into line }
	len	SMALLINT	{ length of msg_text string }

LET len    = LENGTH ( msg_text )
LET n      = 0
LET nlines = 0

WHILE n < len AND nlines < 10
				{ Search for line separator. }
    LET j = n + 1
    LET k = j
    WHILE msg_text[k] != "|" AND k < len
        LET k = k + 1
    END WHILE
    IF k - j > 72 THEN
        LET k = j + 72
    END IF
				{ Separator found.  Check for special cases. }
    LET n = k
    IF msg_text[k] = "|" THEN
        LET k = k - 1
    END IF
				{ Move line into array of lines. }
    LET nlines = nlines + 1
    IF k <= j THEN
        LET textline[nlines] = ""
    ELSE
        LET textline[nlines] = msg_text[j,k]
    END IF
    IF LENGTH ( textline[nlines] ) > ncols THEN
        LET ncols = LENGTH ( textline[nlines] )
    END IF
END WHILE	

END FUNCTION { parse_text }

###############################################################################
