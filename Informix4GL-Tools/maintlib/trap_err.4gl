{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:30:22 $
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
*	$Log:	trap_err.4gp,v $
*	Revision 1.1  95/09/01  13:30:22  13:30:22  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

{******************************************************************************
*																			  *
*	FUNCTION NAME: fatal_err												  *
*																			  *
*	AUTHOR:			Mark Denham								DATE: 17/02/92	  *
*																			  *
*	PURPOSE:		THIS FUNCTION MUST BE THE FIRST ONE IN THE SOURCE FILE.	  *
*					This function is called whenever a 4gl error occurs. It	  *
*					checks to see if the failure has been caused by a lock	  *
*					event, if it has then the variable sql_lock is set to TRUE*
*					and this function returns control to the application. If  *
*					the error has been caused by some other event then an	  *
*					error message is printed into the error log file opened	  *
*					by set_std_options and an application error message is	  *
*					displayed to the user. In this case the program terminates*
*																			  *
*	PARAMETERS:		NONE													  *
*																			  *
*	RETURNS:		NONE													  *
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
*	Mark Denham		26-2-92		Add whenever error call fatal_err to the end  *
*								of this function so that the rest of the	  *
*								source file will call this routine by default.*
******************************************************************************}


FUNCTION dummy_trap_err()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: trap_err.4gp,v 1.1 95/09/01 13:30:22 oasis Exp $";

END FUNCTION

function fatal_err()

	define	sql_status	integer,
			sql_isam	integer,
			errmsg		char(100)

	let sql_status = sqlca.sqlcode
	let sql_isam = sqlca.sqlerrd[2]

	call unset_sql_lock()

	case( sql_status )

		{ *** ROW LEVEL LOCKS *** }

		when -107						{ C-ISAM error: locked by other user }
			call set_sql_lock()
			return
		when -233						{ Cannot read record locked by other }
			call set_sql_lock()
			return
		when -250						{ Cannot read record for update }
			call set_sql_lock()
			return
		when -263						{ Row could not be locked for update }
			call set_sql_lock()
			return
		when -378						{ Record locked by another user }
			call set_sql_lock()
			return

		{ *** TABLE LEVEL LOCKS *** }

		when -400						{ Fetch failed on unopened cursor }
			call set_sql_lock()
			return
		when -215						{ Cannot open file for table }
			call set_sql_lock()
			return
		when -242						{ Could not open database table }
			call set_sql_lock()
			return
		when -288						{ Table not locked by current user }
			call set_sql_lock()
			return
		when -289						{ Cannot lock table in shared mode }
			call set_sql_lock()
			return
		when -291						{ Table is already locked }
			call set_sql_lock()
			return
		when -503						{ Too many tables locked }
			call set_sql_lock()
			return

		{ *** NO CURRENT ROW *** }

		when -245						{ Could not get next row }
			call set_sql_lock()
			return
		when -266						{ No current row }
			call set_sql_lock()
			return
		when -262						{ No current cursor }
			call set_sql_lock()
			return
	end case

	whenever any error continue

	call write_log_msg(sql_status, sql_isam, "Program terminating due to fatal error")

	if( inter_active() = TRUE ) then
		call display_err("A fatal error has occurred")
	end if

	rollback work
	close database

	exit program 10

end function

