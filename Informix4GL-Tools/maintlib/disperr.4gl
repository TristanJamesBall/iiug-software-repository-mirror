{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:29:55 $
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
*	$Log:	disperr.4gp,v $
*	Revision 1.1  95/09/01  13:29:55  13:29:55  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

{******************************************************************************
*
*																			
*	FUNCTION NAME:  display_err
*																			
*	AUTHOR:			 Mark Denham 							 DATE: 07/04/92
*																			
*	PURPOSE:
*																			
*	PARAMETERS:
*																			
*	RETURNS:
*																			
*	TABLES USED:
*																			
*	MODIFICATION LOG														
*	NAME			DATE		DESCRIPTION OF CHANGE
******************************************************************************}


FUNCTION dummy_disperr()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: disperr.4gp,v 1.1 95/09/01 13:29:55 oasis Exp $";

END FUNCTION

function display_err(err_str)

	define err_str char(65),
			ans char(1),
			bell char(1)

	let bell = ASCII 7

	open window disperr_win at 24,3 with 1 rows, 76 columns 
				attribute( reverse, prompt line 1)

	options accept key F34

	while( TRUE )
		display bell at 1,1
		display bell, "  " at 1,1
		prompt err_str clipped, " Press Return " for char ans
			on key(ESC)
				CONTINUE WHILE
			on key(INTERRUPT)
				CONTINUE WHILE
		end prompt
		if( ans is NULL ) then
			exit while
		end if
	end while

	close window disperr_win

	call set_std_options()

	-- let int_flag = 0

end function
