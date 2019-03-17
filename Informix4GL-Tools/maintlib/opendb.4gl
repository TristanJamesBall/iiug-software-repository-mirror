{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:30:08 $
*
*	$Revision: 1.1 $
*
*	Doc Refs:	OASIS Common Library functons	Common library functions
*
*	Purpose:	Sets up the program runtime database environment as follows:
*				1)	Opens db indicated by lc_dbname. If this is NULL the
*					default database specified by the environment variable
*					 is used.
*				2)	Sets the length of time that programs will wait for a lock
*					before exiting. Default is 5 mins. An ONLINE environment
*					is assumed.
*				3)	Sets the ISOLATION level, default of DIRTY READ
*				4)	Sets SQL EXPLAIN, default off.
*
*				If an error occurs, the error is logged in a log file.
*				This function is part of the libcomm set of 4GL routines.
*
*	Usage:		open_database(lc_dbname)
*
*				where:
*				lc_dbname	char	Name of database to open, can be NULL
*
*	Library		None
*	Functions:
*
*	Modification Log
*===============================================================================
*
*	$Log:	opendb.4gp,v $
*	Revision 1.1  95/09/01  13:30:08  13:30:08  oasis (OASIS Source Administrator)
*	Initial revision
*	
Revision 1.1  95/08/01  16:11:49  16:11:49  oasis (OASIS Source Administrator)
Initial revision

*
*******************************************************************************}
{*

*}



FUNCTION dummy_opendb()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: opendb.4gp,v 1.1 95/09/01 13:30:08 oasis Exp $";

END FUNCTION

FUNCTION open_database(lc_dbname)

	DEFINE	lc_dbname		CHAR(18),
			ls_timeoutval	SMALLINT,
			lc_dbwait		CHAR(1),
			lc_sqlexplain	CHAR(1),
			lc_isolation	CHAR(6),
			lc_sql_str		char(100)

	WHENEVER ANY ERROR CALL fatal_err

	LET lc_dbwait =	fgl_getenv("DBWAIT")

	IF( lc_dbwait IS NULL ) THEN
		LET lc_dbwait = 'y'						-- Default to WAIT
	END IF

	LET ls_timeoutval = fgl_getenv("DBTIMEOUT")

	IF( ls_timeoutval IS NULL ) THEN
		LET ls_timeoutval = 5 * 60				 -- Default to 5 min wait
	END IF

	LET lc_isolation = fgl_getenv("DBISOLATION") -- If not set, use inf default

	LET lc_sqlexplain = fgl_getenv("DBEXPLAIN")

	IF( lc_sqlexplain IS NULL ) THEN
		LET lc_sqlexplain = 'n'					 -- Default to no explain output
	END IF

	IF( lc_dbname IS NULL ) THEN
		LET lc_dbname = fgl_getenv("DBNAME")
	END IF

	IF( lc_dbname IS NULL ) THEN
		CALL errorlog("DBNAME environment variable not set!")
		EXIT PROGRAM 1
	END IF

	DATABASE lc_dbname

	IF( lc_dbwait MATCHES "[Yy]" ) THEN

		LET lc_sql_str = "SET LOCK MODE TO WAIT ", ls_timeoutval

		PREPARE  l_lockstmt FROM lc_sql_str
		EXECUTE l_lockstmt
		FREE l_lockstmt
	ELSE
		SET LOCK MODE TO NOT WAIT
	END IF

	CASE
		WHEN lc_isolation = "DIRTY"

			SET ISOLATION TO DIRTY READ

		WHEN lc_isolation = "COMMIT"

			SET ISOLATION TO COMMITTED READ

		WHEN lc_isolation = "REPEAT"

			SET ISOLATION TO REPEATABLE READ

		WHEN lc_isolation = "CURSOR"

			SET ISOLATION TO CURSOR STABILITY

	END CASE

	IF( lc_sqlexplain MATCHES "[Yy]" ) THEN
		SET EXPLAIN ON
	END IF

END FUNCTION
