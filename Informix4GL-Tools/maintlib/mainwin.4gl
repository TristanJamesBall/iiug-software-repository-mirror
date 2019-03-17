{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:30:05 $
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
*	$Log:	mainwin.4gp,v $
*	Revision 1.1  95/09/01  13:30:05  13:30:05  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

{******************************************************************************
*																			  *
*	FUNCTION NAME: open_mainwindow
*																			  *
*	AUTHOR:			Mark Denham								DATE: 16/01/92	  *
*																			  *
*	PURPOSE:		This function creates the main window, with a border for  *
*					the application. All entry level forms are displayed	  *
*					within this window with any sub-windows being created by  *
*					calling open_inputwin/open_popup.						  *
*					Ideally every program that forms part of your application *
*					should cal this function if forms are going to be used.   *
*					This will ensure a consistent initial interface for the   *
*					users.													  *
*					It should be modified as required to provide the type of  *
*					initial display you require.							  *
*																			  *
*	PARAMETERS:		NONE													  *
*																			  *
*	RETURNS:		NONE													  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
*	Mark Denham		7-2-92		Set act_ncols and act_lineno to last line of  *
*								window, this saves the need specify them in	  *
*								calls to new_action, next_action etc...		  *
*	Mark Denham		17-2-92		Remove call to fatal_err. This is now handled *
*								by whenever error fatal error.				  *
*	Mark Denham		20-5-92		Allow enabling of SET EXPLAIN by reading the  *
*								environment variable SQL_EXPLAIN. This will	  *
*								cause whole application to be profiled!!	  *
******************************************************************************}

DEFINE _main_win SMALLINT


FUNCTION dummy_mainwin()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: mainwin.4gp,v 1.1 95/09/01 13:30:05 oasis Exp $";

END FUNCTION

FUNCTION open_mainwindow(version_no)

	DEFINE	version_no	CHAR(10),
			datenow		DATE,
			ttynam		CHAR(5)

	-- Ensure that main window is the first window opened

	IF( curr_window() > 1 ) then
		CALL display_err("Main window MUST be first window opened!")
		RETURN FALSE
	END IF

	-- **** modify next 3 lines as you see fit ****

	LET datenow = today
--	LET ttynam = ttyid()

	DISPLAY "TERM ID: ", ttynam CLIPPED AT 1,67

	-- **** Do not remove the following 4 lines ****

	LET _main_win = open_window(3, 3, 76, 21, TRUE)

	IF( _main_win = FALSE ) THEN
		RETURN FALSE
	END IF

	-- **** modify as you see fit ****

	DISPLAY "VERSION: ", version_no CLIPPED AT 1,2
	DISPLAY "YOUR TITLE HERE" AT 1,29
	DISPLAY datenow AT 1,65

	-- **** end of modifiable area ****

	OPTIONS FORM LINE 3

	RETURN TRUE

END FUNCTION

{******************************************************************************
*																			  *
*	FUNCTION NAME: close_mainwindow
*																			  *
*	AUTHOR:			Mark Denham								DATE: 16/01/92	  *
*																			  *
*	PURPOSE:		This function matches up with the open_mainwindow function*
*																			  *
*	PARAMETERS:		NONE													  *
*																			  *
*	RETURNS:		NONE													  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
*	Mark Denham		17-2-92		Remove call to fatal_err. This is now handled *
*								by whenever error fatal_err.				  *
******************************************************************************}

FUNCTION close_mainwindow()

	IF( _main_win = FALSE ) THEN
		CALL display_err("Main window has not been opened. Cannot close!")
		RETURN
	END IF

	IF( curr_window() = 1 ) THEN
		IF( close_window(_main_win) = FALSE ) THEN
			CALL display_err("Failed to close Main window")
		END IF
	ELSE
		CALL display_err("Cannot close main window with other windows open!")
	END IF

END FUNCTION

{******************************************************************************
*																			  *
*	FUNCTION NAME: clear_mainwindow
*																			  *
*	AUTHOR:			Mark Denham								DATE: 10/04/92	  *
*																			  *
*	PURPOSE:		Allow main window to be cleared.						  *
*																			  *
*	PARAMETERS:
*																			  *
*	RETURNS:
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
******************************************************************************}

FUNCTION clear_mainwindow()

	IF( _main_win = 1 ) THEN

		IF( curr_window() = _main_win ) THEN
			CLEAR window _main_win
		END IF

	ELSE
		CALL display_err("Cannot clear Main window. It has not been opened!")
	END IF

END FUNCTION

