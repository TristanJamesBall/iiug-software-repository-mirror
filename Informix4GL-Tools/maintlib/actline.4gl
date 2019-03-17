{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:29:58 $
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
*	$Log:	actline.4gp,v $
*	Revision 1.1  95/09/01  13:29:58  13:29:58  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

{******************************************************************************
*
*																			
*	FUNCTION NAME: new_action
*																			
*	AUTHOR:			Mark Denham								DATE: 10/09/91
*																			
*	PURPOSE:
*																			
*	PARAMETERS:
*																			
*	RETURNS:
*																			
*	MODIFICATION LOG														
*	NAME			DATE		DESCRIPTION OF CHANGE
*	Mark Denham		7-2-92		Change function to use win_width and
*								win_last_line for the display of action line.
*								This makes the ncols and act_line parameters
*								redundant.win.last_line and win.w_width
*								replace act_lineno and act_ncols respectively.
******************************************************************************}

DEFINE	act_msg CHAR(100),
		action_ok,
		saved_act_no	INTEGER


FUNCTION dummy_actline()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: actline.4gp,v 1.1 95/09/01 13:29:58 oasis Exp $";

END FUNCTION

FUNCTION new_action(ncols, act_no, act_line)

	DEFINE	curr_win	SMALLINT,
			ncols,
		 	act_no,
			act_line,
			stat,
			disp_line,
			line_len,
			bug_offset INTEGER,
			win_dim RECORD
				tlc_x	INTEGER,
				tlc_y	INTEGER,
				w_width	INTEGER,
				w_len	INTEGER
			END RECORD

	LET curr_win = curr_window()

	CALL window_dimensions() RETURNING win_dim.*

	IF( win_dim.tlc_x < 1 ) THEN
		RETURN
	END IF

	LET bug_offset = 2
{	LET bug_offset = 3									{ Bug in displaying }
														{ 2.10.03k			}

	LET disp_line = win_dim.w_len
	LET line_len = win_dim.w_width - bug_offset
	INITIALIZE act_msg TO NULL

	IF( win_dim.w_width < 10 ) THEN
		ERROR "new_action(): Too few columns for action_line. curr_win = ",
curr_win, " win.w_width = ", win_dim.w_width
		RETURN
	END IF

	IF( saved_act_no != act_no ) THEN
		CALL action_line(line_len, 0, act_no) RETURNING stat, act_msg
		LET saved_act_no = act_no

{		LET act_msg = " ", act_msg clipped, " \b"		{ Handle  2.10.03k bug }

		DISPLAY " ", act_msg AT disp_line,1 ATTRIBUTE(reverse)
		LET action_ok = stat

		IF( stat = FALSE ) THEN
			ERROR "Invalid action number: ", act_no
		END IF
	END IF

END FUNCTION

{******************************************************************************
*
*																			
*	FUNCTION NAME: next_action
*																			
*	AUTHOR:			Mark Denham								DATE: 10/09/91
*																			
*	PURPOSE:
*																			
*	PARAMETERS:
*																			
*	RETURNS:
*																			
*	MODIFICATION LOG														
*	NAME			DATE		DESCRIPTION OF CHANGE
*	Mark Denham		2-7-92		See mod of same date to new_action function.
*	Mark Denham		31-3-93		Missing " " in display statement.
******************************************************************************}

FUNCTION next_action()

	DEFINE	stat,
			disp_line,
			line_len INTEGER,
			bug_offset	SMALLINT,
			win_dim RECORD
				tlc_x	INTEGER,
				tlc_y	INTEGER,
				w_width	INTEGER,
				w_len	INTEGER
			END RECORD

	CALL window_dimensions() RETURNING win_dim.*


{	OPTIONS ERROR LINE LAST								{ Bug 2.10.03k do not }
														{ uncomment			  }

	LET bug_offset = 1
	LET disp_line = win_dim.w_len
	LET line_len = win_dim.w_width - bug_offset

	IF( action_ok = TRUE ) THEN
		CALL action_line(line_len, 1, 0) RETURNING stat, act_msg

{		LET act_msg = " ", act_msg clipped, " \b"		{ Handle 2.10.03k bug }

		DISPLAY " ", act_msg AT disp_line,1 ATTRIBUTE(reverse)

		IF( stat = FALSE ) THEN
			ERROR "Invalid function key pressed"
		END IF
	ELSE
		ERROR "Action line has not been read"
	END IF

END FUNCTION

{******************************************************************************
*
*																			
*	FUNCTION NAME: prev_action
*																			
*	AUTHOR:			Mark Denham								DATE: 10/09/91
*																			
*	PURPOSE:
*																			
*	PARAMETERS:
*																			
*	RETURNS:
*																			
*	MODIFICATION LOG														
*	NAME			DATE		DESCRIPTION OF CHANGE
*	Mark Denham		31-3-93		Missing " " in display statement.
******************************************************************************}

FUNCTION prev_action()

	DEFINE	stat,
			disp_line,
			line_len INTEGER,
			bug_offset	SMALLINT,
			win_dim RECORD
				tlc_x	INTEGER,
				tlc_y	INTEGER,
				w_width	INTEGER,
				w_len	INTEGER
			END RECORD

	CALL window_dimensions() RETURNING win_dim.*


{	OPTIONS ERROR LINE LAST								{ Bug 2.10.03k do not }
														{ uncomment			  }

	LET bug_offset = 1
	LET disp_line = win_dim.w_len
	LET line_len = win_dim.w_width - bug_offset

	IF( action_ok = TRUE ) THEN
		CALL action_line(line_len, -1, 0) RETURNING stat, act_msg

{		LET act_msg = " ", act_msg CLIPPED, " \b"		{ Handle 2.10.03k bug }

		DISPLAY " ", act_msg at disp_line,1 ATTRIBUTE(reverse)

		IF( stat = FALSE ) THEN
			ERROR "Invalid function key pressed"
		END IF
	ELSE
		ERROR "Action line has not been read"
	END IF

END FUNCTION

{******************************************************************************
*
*																			
*	FUNCTION NAME: clear_action
*																			
*	AUTHOR:			Mark Denham								DATE: 10/09/91
*																			
*	PURPOSE:
*																			
*	PARAMETERS:
*																			
*	RETURNS:
*																			
*	MODIFICATION LOG														
*	NAME			DATE		DESCRIPTION OF CHANGE
******************************************************************************}

FUNCTION clear_action()

	DEFINE stat,
			disp_line INTEGER,
			win_dim RECORD
				tlc_x	INTEGER,
				tlc_y	INTEGER,
				w_width	INTEGER,
				w_len	INTEGER
			END RECORD

	CALL window_dimensions() RETURNING win_dim.*

	LET disp_line = win_dim.w_len

	CALL action_line(win_dim.w_width, 2, 0) RETURNING stat, act_msg
	LET saved_act_no = -1

	DISPLAY "" AT disp_line, 1

END FUNCTION
