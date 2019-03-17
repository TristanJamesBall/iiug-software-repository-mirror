{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/01 13:30:00 $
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
*	$Log:	errlog.4gp,v $
*	Revision 1.1  95/09/01  13:30:00  13:30:00  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

DEFINE	_log_started	INTEGER


FUNCTION dummy_errlog()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: errlog.4gp,v 1.1 95/09/01 13:30:00 oasis Exp $";

END FUNCTION

FUNCTION log_started()

	RETURN _log_started

END FUNCTION

FUNCTION setup_errorlog()

	DEFINE	logfiledir	CHAR(300),
			login_name	CHAR(20),
			logpathname	CHAR(330)

	IF( _log_started = FALSE ) THEN
		LET logfiledir = fgl_getenv("LOG_PATH")

		IF( logfiledir IS NULL ) THEN
			ERROR "LOG_PATH environment variable not set!"
			SLEEP 1
			EXIT PROGRAM 1
		END IF

		LET login_name = fgl_getenv("LOGNAME")	{ If su'ed then won't work as }
												{ expected. Wrong username.	}
												{ most users don't su! }

		IF( login_name IS NULL ) THEN
			ERROR "LOGNAME environment variable not set!"
			SLEEP 1
			EXIT PROGRAM 2
		END IF

		{ If we get this far, attempt to open the logfile }

		LET logpathname = logfiledir clipped, "/", login_name

		CALL startlog(logpathname clipped)

	END IF

	LET _log_started = TRUE

END FUNCTION

FUNCTION write_log_msg(sql_err, sql_isam, err_msg)

	DEFINE	sql_err		INTEGER,
			sql_isam	INTEGER,
			progname	CHAR(100),
			err_msg		CHAR(300)

	LET progname = arg_val(0)
	LET err_msg = progname CLIPPED, ":", err_msg CLIPPED

	IF( _log_started ) THEN
		LET sqlca.sqlcode = sql_err
		LET sqlca.sqlerrd[2] = sql_isam
		CALL errorlog(err_msg clipped)
	ELSE
		ERROR progname CLIPPED, ": Error log not started!"
		SLEEP 1
		EXIT PROGRAM 3
	END IF

END FUNCTION
