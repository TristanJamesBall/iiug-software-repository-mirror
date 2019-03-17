{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:30:24 $
*
*	$Revision: 1.1 $
*
*	Doc Refs:	OASIS Common Library functions
*
*	Purpose:	General purpose of the functions defined in this file.
*
*	Usage:		Description of each function in file and return values
*
*	Library		Names of any functions used that are NOT a part of the sources
*	Functions:	for this program.
*
*
*	Modification Log
*===============================================================================
*
*	$Log:	windows.4gp,v $
*	Revision 1.1  95/09/01  13:30:24  13:30:24  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

DEFINE _win ARRAY[10] OF RECORD
			w_tlc_x			INTEGER,
			w_tlc_y			INTEGER,
			w_width			INTEGER,
			w_len			INTEGER,
			w_border		INTEGER
		end record,
		_curr_win			INTEGER,
		_max_win			INTEGER,
		_window_init		INTEGER


FUNCTION dummy_windows()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: windows.4gp,v 1.1 95/09/01 13:30:24 oasis Exp $";

END FUNCTION

FUNCTION win_setup()

	DEFINE i SMALLINT

	CALL set_interactive()					{ Let fatal_err know to write }
											{ errors to tty			   }

	-- Just in case this has not been called, do it here.

	CALL set_std_options()

	LET _max_win = 10
	LET _curr_win = 0
	FOR i = 1 TO 10
		LET _win[i].w_tlc_x = -1
	END FOR

	LET _window_init = TRUE

END FUNCTION

FUNCTION open_window(top_x, top_y, width, len, border_reqd)

	DEFINE top_x, top_y,
			width, len,
			border_reqd	INTEGER

	-- Ensure that the first time this routine is called that all structs are
	-- initialised.

	IF( _window_init = FALSE ) THEN
		CALL win_setup()
	END IF

	CASE
		WHEN _curr_win = 0
			IF( border_reqd ) THEN
				OPEN WINDOW win1 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win1 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		WHEN _curr_win = 1
			IF( border_reqd ) THEN
				OPEN WINDOW win2 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win2 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		WHEN _curr_win = 2
			IF( border_reqd ) THEN
				OPEN WINDOW win3 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win3 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		WHEN _curr_win = 3
			IF( border_reqd ) THEN
				OPEN WINDOW win4 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win4 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		WHEN _curr_win = 4
			IF( border_reqd ) THEN
				OPEN WINDOW win5 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win5 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		WHEN _curr_win = 5
			IF( border_reqd ) THEN
				OPEN WINDOW win5 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win5 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		WHEN _curr_win = 6
			IF( border_reqd ) THEN
				OPEN WINDOW win6 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win6 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		WHEN _curr_win = 7
			IF( border_reqd ) THEN
				OPEN WINDOW win7 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win7 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		WHEN _curr_win = 8
			IF( border_reqd ) THEN
				OPEN WINDOW win8 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win8 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		WHEN _curr_win = 9
			IF( border_reqd ) THEN
				OPEN WINDOW win9 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win9 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		WHEN _curr_win = 10
			IF( border_reqd ) THEN
				OPEN WINDOW win10 AT top_y,top_x 
						WITH len ROWS, width COLUMNS ATTRIBUTE(border)
			ELSE
				OPEN WINDOW win10 AT top_y,top_x 
						WITH len ROWS, width COLUMNS
			END IF
			EXIT CASE

		OTHERWISE
			CALL display_err("Too many windows opened")
			RETURN FALSE	

	END CASE

	LET _curr_win = _curr_win + 1
	LET _win[_curr_win].w_tlc_x = top_x
	LET _win[_curr_win].w_tlc_y = top_y
	LET _win[_curr_win].w_width = width
	LET _win[_curr_win].w_len = len
	LET _win[_curr_win].w_border = border_reqd

	RETURN _curr_win

END FUNCTION

FUNCTION close_window(win_no)

	DEFINE win_no	INTEGER,
			rval	INTEGER,
			i		SMALLINT,
			errstr	CHAR(80)

	CASE
		WHEN win_no = 1
			CLOSE WINDOW win1
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 2
			CLOSE WINDOW win2
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 3
			CLOSE WINDOW win3
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 4
			CLOSE WINDOW win4
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 5
			CLOSE WINDOW win5
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 6
			CLOSE WINDOW win6
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 7
			CLOSE WINDOW win7
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 8
			CLOSE WINDOW win8
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 9
			CLOSE WINDOW win9
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 10
			CLOSE WINDOW win10
			LET rval = TRUE
			EXIT CASE

		OTHERWISE
			CALL display_err("Invalid window number")
			LET rval = FALSE
			EXIT CASE
	END CASE

	IF( rval = TRUE ) THEN
		LET _win[win_no].w_tlc_x = -1
		LET _win[win_no].w_tlc_y = -1
		LET _win[win_no].w_width = -1
		LET _win[win_no].w_len = -1
		LET _win[win_no].w_border = FALSE

		FOR i = 5 TO 0 STEP -1
			IF( i = 0 ) THEN
				EXIT FOR
			END IF

			IF( _win[i].w_tlc_x != -1 ) THEN
				LET rval = change_window(i)
				EXIT FOR
			END IF
		END FOR
	END IF

	RETURN rval

END FUNCTION

FUNCTION change_window(win_no)

	DEFINE	win_no	INTEGER,
			rval	INTEGER,
			errstr	CHAR(80)

	CASE
		WHEN win_no = 1
			CURRENT WINDOW IS win1
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 2
			CURRENT WINDOW IS win2
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 3
			CURRENT WINDOW IS win3
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 4
			CURRENT WINDOW IS win4
			LET rval = TRUE
			EXIT CASE

		WHEN win_no = 5
			CURRENT WINDOW IS win5
			LET rval = TRUE
			EXIT CASE

		OTHERWISE
			LET errstr = "Invalid window number(", win_no USING "##", 
							") specified"
			CALL display_err(errstr CLIPPED)
			LET rval = FALSE
			EXIT CASE
	END CASE

	IF( rval = TRUE ) THEN
		LET _curr_win = win_no
	END IF

	RETURN rval

END FUNCTION

FUNCTION curr_window()

	RETURN _curr_win

END FUNCTION

FUNCTION windows_initialised()

	RETURN _window_init

END FUNCTION

FUNCTION window_dimensions()

	IF( _curr_win > 0 ) THEN

		RETURN	_win[_curr_win].w_tlc_x,
				_win[_curr_win].w_tlc_y,
				_win[_curr_win].w_width,
				_win[_curr_win].w_len

	ELSE
		CALL display_err("No windows setup!")
	END IF

	-- Return default set of values

	RETURN	_win[1].w_tlc_x,
			_win[1].w_tlc_y,
			_win[1].w_width,
			_win[1].w_len

END FUNCTION
