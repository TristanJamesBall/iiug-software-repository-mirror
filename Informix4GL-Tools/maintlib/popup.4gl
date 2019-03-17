{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:30:10 $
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
*	$Log:	popup.4gp,v $
*	Revision 1.1  95/09/01  13:30:10  13:30:10  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

{******************************************************************************
*																			  *
*	FUNCTION NAME: open_popup
*																			  *
*	AUTHOR:			Mark Denham								DATE: 10/09/91	  *
*																			  *
*	PURPOSE:
*																			  *
*	PARAMETERS:
*																			  *
*	RETURNS:
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
*	Mark Denham		7-2-92		Set win[].* structure up for use by 		  *
*								action line and form title functions etc.     *
*	Mark Denham		17-2-92		Remove calls to fatal_err. This is now handled*
*								by whenever error fatal_err.				  *
*	Mark Denham		12-2-92		Initialize pop_rec_idx FOR new window.		  *
******************************************************************************}

DEFINE pop_data ARRAY[1000] OF RECORD
				inp_fld		CHAR(1),
				disp_dat	CHAR(76)
			END RECORD,
			pop_rec_idx		INTEGER

DEFINE _pop_win	SMALLINT


FUNCTION dummy_popup()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: popup.4gp,v 1.1 95/09/01 13:30:10 oasis Exp $";

END FUNCTION

FUNCTION open_popup(rowno, colno, ncols)

	DEFINE	rowno,							{ Caller is expected to determine }
			colno,							{ the window position and width.  }
			ncols,							{ The size is calculated so that  }
			nrows INTEGER					{ the bottom of the window border }
											{ covers the border of the parent }
											{ window.						  }

	IF( _pop_win > 0 ) THEN
		CALL display_err("Popup is already open!")
		RETURN
	END IF

	LET nrows = 24 - (rowno + 1)			{ Allow for error line (add 1)	  }
	
	LET _pop_win = open_window(colno, rowno, ncols, nrows)

	IF( _pop_win > 0 ) THEN
		LET pop_rec_idx = 0					{ Init pop_data array index to 0 }

		CALL pop_data_init(1)
	END IF

END FUNCTION

{******************************************************************************
*																			  *
*	FUNCTION NAME: close_popup
*																			  *
*	AUTHOR:			Mark Denham								DATE: 10/09/91	  *
*																			  *
*	PURPOSE:
*																			  *
*	PARAMETERS:
*																			  *
*	RETURNS:
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
*	Mark Denham		7-2-92		Remove latest entry from win[].* stack.		  *
*	Mark Denham		17-2-92		Remove calls to fatal_err. This is now handled*
*								by whenever error fatal_err.				  *
******************************************************************************}

FUNCTION close_popup()

	IF( _pop_win > 0 ) THEN
		CALL close_window(_pop_win)
	END IF

END FUNCTION

{******************************************************************************
*																			  *
*	FUNCTION NAME: pop_data_init											  *
*																			  *
*	AUTHOR:			Mark Denham								DATE: 6/4/92	  *
*																			  *
*	PURPOSE:		This function initializes the pop_data structure with NULL*
*					VALUES. It only initializes the NEXT 40 elements of the	  *
*					structure in ORDER BY to avoid unncessary work being done.*
*					This FUNCTION is particularly important FOR the correct	  *
*					functioning of page up and page down.					  *
*					It is called by open_popup.								  *
*																			  *
*	PARAMETERS:		NONE													  *
*																			  *
*	RETURNS:		NONE													  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
******************************************************************************}

FUNCTION pop_data_init(strt_idx)

	DEFINE strt_idx,
			idx		 INTEGER,
			null_row RECORD
				inp_fld		CHAR(1),
				disp_dat	CHAR(76)
			END RECORD

	INITIALIZE null_row.* to NULL
	FOR idx = strt_idx TO strt_idx + 30					{ More than page size }
		LET pop_data[idx].* = null_row.*				{Initialize CURRENT}
		IF( idx = 1000 ) THEN							{ We have reached }
			EXIT FOR									{ ARRAY boundary	}
		END IF
	END FOR

END FUNCTION

{******************************************************************************
*																			  *
*	FUNCTION NAME: pop_put_line												  *
*																			  *
*	AUTHOR:			Mark Denham								DATE: 12/2/92	  *
*																			  *
*	PURPOSE:		This function adds a row to the pop_data structure. It	  *
*					must be used in conjuction with open_popup, close_popup	  *
*					and get_pop_line.										  *
*																			  *
*	PARAMETERS:		str			string		Data to add to pop_data. This	  *
*											represents 1 row of data to be	  *
*											displayed in the popup.			  *
*																			  *
*	RETURNS:		TRUE		Row was added to pop_data successfully.		  *
*					FALSE		Row not added (ie pop_data array boundary	  *
*								reached)									  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
*	Mark Denham		30/3/92		Initialize ARRAY when pop_rec_idx is 1 to	  *
*								ensure that no garbage is left behind FROM an *
*								earlier CALL of this FUNCTION.				  *
*	Mark Denham		6/4/92		Undo above change, CREATE pop_data_init fn.	  *
******************************************************************************}

FUNCTION pop_put_line(text_rec)

	DEFINE text_rec CHAR(76),								{ This is the max }
															{ width allowed for}
			idx INTEGER

	LET pop_rec_idx = pop_rec_idx + 1						{ Increment index }

	IF( pop_rec_idx = 1000 ) THEN							{ text line in	  }
		RETURN FALSE										{ bordered window }
	END IF

	LET pop_data[pop_rec_idx].disp_dat = text_rec CLIPPED	{ and save data	  }
	LET pop_data[pop_rec_idx].inp_fld = NULL				{ Clear input fld }

	RETURN TRUE
	
END FUNCTION

{******************************************************************************
*																			  *
*	FUNCTION NAME: pop_get_line												  *
*																			  *
*	AUTHOR:			Mark Denham								DATE: 12/2/92	  *
*																			  *
*	PURPOSE:		This function displays the records in pop_data and reads  *
*					user input to determine what to do. The user may move up  *
*					and down through the list of rows using the cursor keys,  *
*					PGUP/PGDN or by entering the first letter of the group of *
*					rows that they are interested in. (ie pressing the letter *
*					E will result in the array being scrolled until the first *
*					row that begins will an E has been found). The current row*
*					is highlighted by a reverse cursor bar. This row is		  *
*					returned to the calling function if the user presses	  *
*					<Accept>. If <Quit> is selected -1 and the null string are*
*					returned.												  *
*																			  *
*	PARAMETERS:		helpno		integer		Help message number. The relevant *
*											help message will be displayed if *
*											the <Help> key is pressed.		  *
*																			  *
*	RETURNS:		pop_data[idx].disp_dat	The row selected on <Accept> or	  *
*											a Null string on <Quit>.		  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
*	Mark Denham		24/02/92	Return index of selected row along with the	  *
*								text string for the row, this allows the	  *
*								programmer to determine which row was chosen  *
*								from a cursor, saving the need to split the	  *
*								text string up to retrieve the required info. *
*	Mark Denham		12/03/92	Update function to take advantage of 4GL V4.1.*
*								THIS FUNCTION IS NOT COMPATIBLE WITH V4.0 due *
*								to extended features, notably it is possible  *
*								to prevent pagedown, down arrow etc from	  *
*								advancing the user to a blank row in a much	  *
*								better manner (4.0 requires you to exit input)*
*	Mark Denham		20-3-92		Poke about with function to overcome 4.1 bug. *
*								AUTONEXT doesn't work at all with INPUT ARRAY.*
*								The problem occurs IF the user uses the right *
*								arrow key or the "character search" function. * 
*								To compound the problem fgl_lastkey returns	  *
*								2018 when the user exits a FIELD with AUTONEXT*
*								ATTRIBUTE using the right arrow key instead of*
*								returning the keys' value - 2003 so you cannot*
*								detect the offending key press yourself.	  *
*	Mark Denham		27-3-92		Leave the 'CURRENT line' highlighted when the *
*								user is running the search facility.		  *
*	Mark Denham		1-4-92		Added pop_data_loaded flag to cater for being *
*								called without any data.					  *
*	Mark Denham		15-4-92		Add check in OTHERWISE part of CASE in AFTER  *
*								FIELD inp_fld. This code prevents the user	  *
*								FROM performing an INSERT. Add new case to	  *
*								trap when the up/PGUP keys have been pressed. *
*								This ensures that up arrow works as it should *
******************************************************************************}

FUNCTION pop_get_line(helpno)

	DEFINE	helpno,							{ Help file message no. for popup }
			lno,							{ Screen line no. for current line}
			idx,							{ Index of current row in pop_data}
			sidx,							{ Index of row found by search fn }
			key_val,						{ Value of last key pressed }
			key_code,
			pop_data_loaded,				{ Flag to indicate rows loaded }
			not_exit,						{ Flag used to control input	  }
											{ termination }
			cursor_bar_on,					{ Control display of highlight bar}
			srch_forwd,						{ Search direction flag, see F2 }
			action_no,						{ Action line number }
			pagelen,						{ Number of records on screen }
			tpagelen,						{ Used when DOWN key pressed  }
			nextpage_pressed	INTEGER		{ Flag to indicate pagedn pressed }

	OPTIONS INSERT KEY F32,					{ Disable insert key }
			COMMENT LINE LAST - 2,
			{input no wrap,}
			INPUT ATTRIBUTE(normal),		{ Popup all in white to handle all }
			DISPLAY ATTRIBUTE(normal)		{ terminal types.				  }

	LET pop_data_loaded = TRUE
	IF( pop_rec_idx = 0 ) THEN				{ Ensure that IF no data has been }
		LET pop_rec_idx = 1					{ loaded, at least a blank row is }
		LET pop_data_loaded = FALSE			{ useful is returned to application}
	END IF
	LET pagelen = 0
	LET nextpage_pressed = FALSE
	LET cursor_bar_on = FALSE
	LET sidx = -1
	LET not_exit = TRUE
	LET srch_forwd = TRUE

	LET action_no = 6
	CALL new_action(0,action_no,0)			{ Display action line }

	WHILE( not_exit )
		CALL set_count(pop_rec_idx)			{ Set no of rows in array to no. of}
											{ filled rows.					  }

		INPUT ARRAY pop_data
			WITHOUT DEFAULTS
		FROM s_rec.*

			{ ***** BEFORE ROW PROCESSING ***** }
			{ Save current array line and screen line indexes. Ensure that  }
			{ user cannot go beyond last filled in row. Check if the		}
			{ user had selected to search for a record by pressing any non  }
			{ cursor key (sidx is not -1). If search chosen then force the  }
			{ input array scroll to the desired line by performing a next	}
			{ field on pop_data.disp_dat, the display only field. Finally	}
			{ display the current line in reverse to create the highlight	}
			{ bar and set cursor_bar_on (this is to try to make things a	}
			{ bit more efficient).											}

			BEFORE ROW

				LET idx = arr_curr()
				IF( nextpage_pressed = TRUE ) THEN
					LET pagelen = idx - pagelen			{ Work out page size }
					LET nextpage_pressed = -1

					{ Only necessary to exit input if NEXTPAGE is pressed for }
					{ the first time and we have advanced beyond the end of   }
					{ the pick list.										  }

					IF( pop_data[idx].disp_dat IS NULL ) THEN
						LET sidx = pop_rec_idx
						EXIT INPUT
					END IF
				END IF

				LET lno = scr_line()
				IF( sidx > 0 ) THEN
					IF( idx != sidx ) THEN
						NEXT FIELD s_rec.disp_dat
					END IF
					LET sidx = -1
				END IF

				IF( NOT cursor_bar_on ) THEN
					DISPLAY pop_data[idx].disp_dat
						TO	s_rec[lno].disp_dat
						ATTRIBUTE(reverse)
					LET cursor_bar_on = TRUE
				END IF

			{ *****	AFTER ROW PROCESSING ***** }
			{ This bit checks to see if the user pressed a non cursor key. }
			{ If they have, findidx is used to get the offset of the row	}
			{ in the array. If no row exists with the key then -1 is returned}
			{ and the error message is displayed. The input field is nulled }
			{ and if the highlight bar is on it is turned off and the 		}
			{ cursor_bar_on flag is set to FALSE. Finally if the index of the }
			{ row returned by search is before the current row the input is }
			{ terminated and restarted from the top of the array.			}

			AFTER ROW
				IF( cursor_bar_on ) THEN
					DISPLAY pop_data[idx].disp_dat
						TO	s_rec[lno].disp_dat
						ATTRIBUTE(normal)
					LET cursor_bar_on = FALSE
				END IF
				IF( sidx > 0 AND sidx < idx ) THEN 
					EXIT INPUT
				END IF

			BEFORE FIELD inp_fld

				MESSAGE "Displaying record ", idx CLIPPED,
						" of ", pop_rec_idx

			{ ***** AFTER FIELD PROCESSING ***** }

			AFTER FIELD inp_fld
				CLEAR inp_fld							{ Don't display input }
														{ For 4.1 with search }
														{ pop-up, disallow all}
				IF( pop_data[idx].inp_fld is not NULL ) THEN	{non-cursor }
					ERROR "Invalid FUNCTION key pressed"		{ keys		}
					LET pop_data[idx].inp_fld = NULL		{ Clear out field}
					NEXT FIELD s_rec.inp_fld
				END IF

{ ***** COMMENTED OUT. REPLACED WITH PATTERN SEARCH FUNCTION ****** }
{				IF( pop_data[idx].inp_fld IS NOT NULL ) THEN
					LET sidx = findidx(pop_data[idx].inp_fld, idx, srch_forwd)
				END IF
				IF( sidx = -1 ) THEN
					ERROR "No records begin with ", pop_data[idx].inp_fld,
							" in the direction you are searching"
					LET sidx = 0
					LET pop_data[idx].inp_fld = NULL	{ Clear out input field}
{					NEXT FIELD s_rec.inp_fld
				END IF

***** END OF COMMENTED OUT CODE *******}

				LET key_val  = fgl_lastkey()
				CASE
					{ No bugs here so allow informix to handle it }

					WHEN key_val = 2000 OR key_val = fgl_keyval("up") OR
						 key_val = 2006 OR key_val = fgl_keyval("prevpage") OR 
						 key_val = 2016 OR key_val = fgl_keyval("esc")

					EXIT CASE

					WHEN key_val = 2001 OR key_val = fgl_keyval("down")

						IF( pagelen < lno ) THEN	{ Work out pagelen when }
							LET pagelen = lno		{ down arrow used too.  }
						END IF
						IF( pop_data[idx+1].disp_dat IS NULL ) THEN
							ERROR "There are no more rows in the direction you are going"
							NEXT FIELD s_rec.inp_fld
						END If
					EXIT CASE

					WHEN key_val = 2005 OR key_val = fgl_keyval("nextpage")

						IF( (idx + pagelen) > pop_rec_idx ) THEN
							ERROR "There are no more rows in the direction you are going"
							NEXT FIELD s_rec.inp_fld

							{ Try to get Informix to throw away this key press }
							{ and THEN force a NEXT FIELD to move to the END of}
							{ the INPUT list. This won't work until 4.11 rel   }
							{call dummy_input()
							NEXT FIELD s_rec.inp_fld}
						END IF
						IF( nextpage_pressed = FALSE ) THEN
							LET pagelen = idx			{ Save current row for }
							LET nextpage_pressed = TRUE	{working out screen len}
						END IF
					EXIT CASE

					WHEN key_val = 2002 OR key_val = fgl_keyval("left")

						ERROR "Invalid function key"
						NEXT FIELD s_rec.inp_fld
					EXIT CASE

					WHEN key_val = 2018 OR key_val = fgl_keyval("right")

						{ key_val = 2003 when right arrow pressed except for }
						{ autonext fields!!!!							 }
						{ This code is to get round informix bug in 4.1 }
						{ 2018 code is returned when right arrow is pressed }
						{ and when any other key A-Z etc is pressed. Since }
						{ non-CURSOR keys will result in data being saved }
						{ in your INPUT FIELD a check FOR NULL is a useful }
						{ way of determining what the user did ie entered  }
						{ data or pressed the right arrow key.			   }

						IF( sidx = -1 ) THEN
							ERROR "Invalid function key"
							NEXT FIELD s_rec.inp_fld
						END IF
					EXIT CASE

					OTHERWISE
						{ For any other key assume cursor will attempt to }
						{ move down a row in the list						  }

						IF( sidx = -1 AND idx + 1 > pop_rec_idx ) THEN
							ERROR "There are no more rows in the direction you are going"
							NEXT FIELD s_rec.inp_fld
						END IF

				END CASE

			{ ***** AFTER INPUT PROCESSING ***** }

			AFTER INPUT
				LET not_exit = FALSE				{ Ensure exit from while }

			{ ***** INTERRUPT HANDLING ***** }

			ON KEY(interrupt)
				LET not_exit = FALSE				{ Ensure exit from while }
				EXIT INPUT

			{ ***** HELP KEY PROCESSING ***** }

			ON KEY(F1)
				CALL showhelp(helpno)

			{ON KEY(F2)
				CALL clear_action()
{****	CURRENT LINE IS HIGHLIGHTED IN SEARCH.	****
 ****	SO THIS BIT IS COMMENTED OUT ALONG WITH THE OTHER BIT BELOW ****

				DISPLAY pop_data[idx].disp_dat
					TO	s_rec[lno].disp_dat
					ATTRIBUTE(normal)

				**** normally CALL findidx here ****

				DISPLAY pop_data[idx].disp_dat
					TO	s_rec[lno].disp_dat
					ATTRIBUTE(reverse)
}
				{LET sidx = find_pattern(idx)
				CALL new_action(0, action_no, 0)
				IF( sidx > -1 ) THEN
					NEXT FIELD s_rec.disp_dat
				ELSE
					CONTINUE INPUT
				END IF
}
{********  COMMENTED OUT. THIS CODE WAS USED TO CHANGE SEARCH DIRN. *********}

{			ON KEY(F2)							{ Change search direction }
{				IF( srch_forwd ) THEN			{ Search backwards }
{					LET srch_forwd = FALSE
					LET action_no = 5
					CALL new_action(0, action_no, 0)
				ELSE
					LET srch_forwd = TRUE		{ Search forwards }
{					LET action_no = 6
					CALL new_action(0, action_no, 0)
				END IF
				NEXT FIELD s_rec.inp_fld
}
			{ON KEY(LEFT)
			ON KEY(RIGHT)
				ERROR "Use UP/DOWN arrows or PAGE UP/DOWN to move cursor"}


			ON KEY(F10)
				CALL next_action()

			ON KEY(F20,F22)
				call prev_action()
		END INPUT
	END WHILE

	CALL set_std_options()
	CALL clear_action()

	IF( int_flag = 0 AND pop_data_loaded ) THEN
		LET idx = arr_curr()
		RETURN idx, pop_data[idx].disp_dat
	END IF

	RETURN -1, ""							{ <Quit> pressed }

END FUNCTION

{ This function is used to try to CLEAR the INPUT buffer of the FUNCTION key }
{ that has just been pressed.												 }

{******************************************************************************
*																			  *
*	FUNCTION NAME:  dummy_input
*																			  *
*	AUTHOR:			 Mark Denham 							 DATE: 07/04/92 	  *
*																			  *
*	PURPOSE:
*																			  *
*	PARAMETERS:
*																			  *
*	RETURNS:
*																			  *
*	TABLES USED:
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
******************************************************************************}

FUNCTION dummy_input()

	DEFINE dummy_char CHAR(1)

	INPUT dummy_char
		FROM s_rec.inp_fld

		BEFORE field inp_fld
			EXIT INPUT
	END INPUT

END FUNCTION

{******************************************************************************
*																			  *
*	FUNCTION NAME:  find_pattern
*																			  *
*	AUTHOR:			 Mark Denham 							 DATE: 07/04/92	  *
*																			  *
*	PURPOSE:		Allows user to enter a search pattern and to choose the   *
*					direction of the search (up/down) the list. The index of  *
*					the first entry found that matches the pattern.			  *
*																			  *
*	PARAMETERS:		list_strt	INTEGER		Index of current line in program  *
*											array.							  *
*																			  *
*	RETURNS:		line_idx	INTEGER		Index of first line found to match*
*											pattern OR						  *
*											-1 IF no match found/DEL pressed. *
*																			  *
*	TABLES USED:	NONE													  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
******************************************************************************}

FUNCTION find_pattern(list_strt)

	DEFINE	searchwin		SMALLINT,
			list_strt,
			top_left_x,
			top_left_y,
			nrows,
			find_exact,
			srch_fwd,
			i,
			line_idx	INTEGER,
			backward	CHAR(1),
			pattern,
			tpattern	CHAR(30),
			win_dim	RECORD
				tlc_x		INTEGER,
				tlc_y		INTEGER,
				w_width		INTEGER,
				w_len		INTEGER
			END RECORD

	INITIALIZE tpattern, backward TO NULL
	LET line_idx = -1
	LET top_left_x = win_dim.tlc_x + 2
	LET top_left_y = win_dim.w_len - 9 + 5

	{ Get current windows size and location FROM win structure and use it to }
	{ determine WHERE to DISPLAY this window.								 }

	LET nrows = 24 - (top_left_y + 1)				{ Allow for error line }

	LET searchwin = open_window(top_left_x, top_left_y, 33, nrows)

	IF( searchwin < 1 ) THEN
		CALL display_err("Could not open search window!")
		RETURN
	END IF

	OPEN FORM searchfrm FROM "search"

	DISPLAY FORM searchfrm

	CALL new_action(0, 1, 0)

	WHILE( line_idx = -1 )
		MENU " Find"
			COMMAND "Exact"
					" Find line starting with pattern"

				LET find_exact = TRUE
				EXIT MENU

			COMMAND "Matches"
					" Find line containing pattern"

				LET find_exact = FALSE
				EXIT MENU

			COMMAND KEY(interrupt)

				EXIT MENU
		END MENU

		IF( int_flag ) THEN
			EXIT WHILE
		END IF

		LET pattern = tpattern

		INPUT 
			  backward,
			  pattern
		WITHOUT DEFAULTS
		FROM
			s_rec.backward,
			pattern

			AFTER FIELD pattern
				IF( find_exact ) THEN
					FOR i = 1 to (length(pattern))
						IF( pattern[i] = '\*' ) THEN
							CALL display_err("You cannot use '*' in exact pattern search.")
							CONTINUE INPUT
						END IF
					END FOR
				END IF

			AFTER INPUT
				IF( pattern is NULL ) THEN			{ Treat LIKE abort }
					LET int_flag = 1
					EXIT INPUT
				END IF
				LET tpattern = pattern CLIPPED
				IF( not find_exact ) THEN
					IF( pattern[1] != '\*' ) THEN
						LET pattern = '\*', pattern CLIPPED
					END IF
				END IF
				LET i = length(pattern)
				IF( pattern[i] != '\*' ) THEN
					LET pattern[i+1] = '\*'
				END IF

			ON KEY(interrupt)
				EXIT INPUT
					
		END INPUT

		IF( int_flag ) THEN
			EXIT WHILE
		END IF

		IF( backward = "X" ) THEN
			LET srch_fwd = FALSE
		ELSE
			LET srch_fwd = TRUE
		END IF

		LET line_idx = findidx(pattern, list_strt, srch_fwd)
		IF( line_idx = -1 ) THEN
			ERROR "Pattern not found. Re-enter pattern or press <Quit> to abort."
		END IF
	END WHILE

	CALL clear_action()
	CLOSE FORM searchfrm
	CALL close_window(searchwin)

	LET int_flag = 0
	RETURN line_idx

END FUNCTION

{******************************************************************************
*																			  *
*	FUNCTION NAME: findidx													  *
*																			  *
*	AUTHOR:			Mark Denham								DATE: 12/2/92	  *
*																			  *
*	PURPOSE:		This function searches the pop_data array for the first	  *
*					record that begins with the search character entered by	  *
*					the user. The direction used for searching is determined  *
*					by the srch_forwd parameter. If this is TRUE searching is *
*					performed in a forward direction (default), otherwise the *
*					search is performed in the reverse direction. In either	  *
*					the first record that matches the key is chosen.		  *
*																			  *
*	PARAMETERS:		letter		char		Key letter to search for.		  *
*					list_start	integer		Start index in array. We are	  *
*											searching forwards/backwards from *
*											this array entry.				  *
*					srch_forwd	integer		TRUE if search is from list_start *
*											to the end of array.			  *
*											FALSE if search is from start of  *
*											array to list_start (backwards).  *
*																			  *
*	RETURNS:		idx			integer		Index of first matching line or	  *
*											-1 if there was no match.		  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
******************************************************************************}

FUNCTION findidx(pattern, list_start, srch_forwd)

	DEFINE pattern CHAR(25),
			tstr	CHAR(76),
			list_start,
			srch_forwd,
			patlen,										{ length of pattern }
			idx,
			tidx INTEGER

	LET patlen = length(pattern) - 1					{Length of search str}

	IF( srch_forwd ) THEN
		{ First search from current position to end of list to find }
		{ new list pos. In searching we ignore leading spaces...but we }
		{ also do not need to look further into the pattern string than}
		{ the length of the search pattern itself, this is due to the }
		{ fact that if the pattern to find is longer than the string  }
		{ to be searched then we can never find the pattern...get it? }

		FOR idx = (list_start + 1) TO 1000
			FOR tidx = 1 TO (76 - patlen)			{Ignore leading spaces}
				IF( pop_data[idx].disp_dat[tidx] != ' ' ) THEN
					EXIT FOR
				END IF
			END FOR
			LET tstr = pop_data[idx].disp_dat[tidx,76]
			IF( tstr MATCHES pattern ) then
				RETURN idx
			END IF
		END FOR
	ELSE
		{ Find first line backwards beginning with key }

		FOR tidx = 1 TO 76							{ Ignore leadig spaces }
			IF( pop_data[idx].disp_dat[tidx] != ' ' ) THEN
				EXIT FOR
			END IF
		END FOR
		LET tstr = pop_data[idx].disp_dat[tidx,76]
		FOR idx = (list_start - 1) TO 1 STEP -1
			IF( pop_data[idx].disp_dat MATCHES pattern ) THEN
				RETURN idx
			END IF
		END FOR
	END IF

	RETURN -1							{ Unnecessary, here for completeness }

END FUNCTION

