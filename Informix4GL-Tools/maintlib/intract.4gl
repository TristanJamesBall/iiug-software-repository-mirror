{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:30:03 $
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
*	$Log:	intract.4gp,v $
*	Revision 1.1  95/09/01  13:30:03  13:30:03  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

-- This set of functions utilises the fact that informix intialises all global
-- ints to 0, which is treated as FALSE. If this is not true for the current
-- environment, then these functions need to be changed/ammended.

DEFINE _interactive INTEGER


FUNCTION dummy_intract()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: intract.4gp,v 1.1 95/09/01 13:30:03 oasis Exp $";

END FUNCTION

FUNCTION set_interactive()

	LET _interactive = TRUE

END FUNCTION

FUNCTION inter_active()

	CALL set_interactive()					-- non-interactive programs not
											-- supported yet, apps are not
											-- using open_window functions
											-- When they do, this can be
											-- removed

	RETURN _interactive

END FUNCTION
