{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:30:13 $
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
*	$Log:	sql_lock.4gp,v $
*	Revision 1.1  95/09/01  13:30:13  13:30:13  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

{******************************************************************************
*																			  *
*	FUNCTION NAME:  data_locked											  *
*																			  *
*	AUTHOR:			Mark Denham								DATE: 17/02/92	  *
*																			  *
*	PURPOSE:		This function checks to see if the status of the last	  *
*					completed 4gl action returned a locked status. If it did  *
*					then this function returns TRUE, otherwise it returns	  *
*					false. After each call to this function the library global*
*					sql_lock is reset to FALSE. sql_lock is set explicitly by *
*					calls to fatal_err.										  *
*																			  *
*	PARAMETERS:		NONE													  *
*																			  *
*	RETURNS:		TRUE		Last SQL operation failed due to a lock.	  *
*					FALSE		Some other error occured					  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
******************************************************************************}

DEFINE _sql_lock	INTEGER

FUNCTION dummy_sql_lock()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: sql_lock.4gp,v 1.1 95/09/01 13:30:13 oasis Exp $";

END FUNCTION

FUNCTION data_locked()

	DEFINE rval INTEGER

	LET rval = _sql_lock

	LET _sql_lock = FALSE

	RETURN rval

END FUNCTION

{******************************************************************************
*																			  *
*	FUNCTION NAME:  set_sql_lock											  *
*																			  *
*	AUTHOR:			Mark Denham								DATE: 26/07/95	  *
*																			  *
*	PURPOSE:		Sets the _sql_lock variable that is used to determine if  *
*					a lock problem has occured. This function is called by	  *
*					fatal_err.												  *
*																			  *
*	PARAMETERS:		NONE													  *
*																			  *
*	RETURNS:		NONE													  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
******************************************************************************}

FUNCTION set_sql_lock()

	let _sql_lock = TRUE

END FUNCTION

{******************************************************************************
*																			  *
*	FUNCTION NAME:  unset_sql_lock											  *
*																			  *
*	AUTHOR:			Mark Denham								DATE: 26/07/95	  *
*																			  *
*	PURPOSE:		Unsets the _sql_lock variable that is used to determine if*
*					a lock problem has occured. This function is called by	  *
*					fatal_err.												  *
*																			  *
*	PARAMETERS:		NONE													  *
*																			  *
*	RETURNS:		NONE													  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
******************************************************************************}

FUNCTION unset_sql_lock()

	LET _sql_lock = FALSE

END FUNCTION
