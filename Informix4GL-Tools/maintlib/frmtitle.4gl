{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:30:17 $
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
*	$Log:	frmtitle.4gp,v $
*	Revision 1.1  95/09/01  13:30:17  13:30:17  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

{******************************************************************************
*																			  *
*	FUNCTION NAME: form_title
*																			  *
*	AUTHOR:			Mark Denham								DATE: 10/09/91	  *
*																			  *
*	PURPOSE:		Displays form title, centred in the current window.
*																			  *
*	PARAMETERS:		title	char	Text to display as form title
*																			  *
*	RETURNS:
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
*	Mark Denham		7-2-92		Ignore parameter window_width and use global  *
*								win_width variable instead. This value is set *
*								by all open_window functions in library.	  *
*	Mark Denham		2-3-92		Force title to uppercase.					  *
*	Mark Denham		23-3-92		Correct centring algorithm, replace - with +. *
******************************************************************************}


FUNCTION dummy_frmtitle()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: frmtitle.4gp,v 1.1 95/09/01 13:30:17 oasis Exp $";

END FUNCTION

FUNCTION form_title(title)

	DEFINE	title CHAR(60),
			startx INTEGER,
			win_dim RECORD
				tlc_x		INTEGER,
				tlc_y		INTEGER,
				w_width		INTEGER,
				w_len		INTEGER
			END RECORD

	CALL window_dimensions() RETURNING win_dim.*

	IF( win_dim.tlc_x > 0 ) THEN
		LET startx = (win_dim.w_width - length(title CLIPPED))/2 + 1
		LET title = UPSHIFT(title)						{ Ensure uppercase	  }

		DISPLAY "" at 1,1								{ Clear first 2 lines }
		DISPLAY "" at 2,1								{ of WINDOW ready to  }
		DISPLAY title CLIPPED at 1,startx ATTRIBUTE(white)	{ DISPLAY FORM title  }
	END IF

END FUNCTION

