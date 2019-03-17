{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:30:20 $
*
*	$Revision: 1.1 $
*
*	Doc Refs:	OASIS Common Library Functions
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
*	$Log:	totrows.4gp,v $
*	Revision 1.1  95/09/01  13:30:20  13:30:20  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

{******************************************************************************
*																			  *
*	FUNCTION NAME: total_rows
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
*	Mark Denham		17-2-92		Remove calls to fatal_err. This is now handled*
*								by whenever error fatal_err.				  *
*	Mark Denham		3-4-92		Call data_locked function after open to check *
*								for locks. Return -1 if true.				  *
******************************************************************************}


FUNCTION dummy_totrows()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: totrows.4gp,v 1.1 95/09/01 13:30:20 oasis Exp $";

END FUNCTION

function total_rows(t_list, where_clause)

	define t_list char(100),
			where_clause char(2000),
			sel_stmt char(2300),
			n_rows integer

	let sel_stmt = "select count(*) from ", t_list clipped, " where"
	let sel_stmt = sel_stmt clipped, " ", where_clause clipped

	prepare tot_sel from sel_stmt

	declare tot_cur cursor for tot_sel
	
	open tot_cur

	IF( NOT data_locked() ) THEN
		fetch tot_cur into n_rows

		close tot_cur
	ELSE
		RETURN -1
	END IF

	free tot_sel

	return n_rows

end function

