{
	@(#)translog.4gl	1.6 90/11/16
	@(#)Sphinx Informix Tools: General Library
	@(#)Handle transactions whether database has log or not
	@(#)Author: JL
}

{ Global to this file -- not accessible outside }
DEFINE
	logstatus	INTEGER
	{ 0 => State of log unknown, 1 => Log absent, 2 => Log present }

{ Determine whether there is a transaction log }
FUNCTION	translog()

	DEFINE
		sccs	CHAR(1),
		logs	INTEGER

	IF logstatus = 0 THEN
		LET logs = get_databaselogs()
		IF logs = FALSE THEN
			LET logstatus = 1 { Log absent }
		ELSE
			LET logstatus = 2 { Log present }
			LET sccs = "@(#)translog.4gl	1.6 90/11/16"
		END IF
	END IF

	RETURN (logstatus = 2)

END FUNCTION {translog}

{ Begin a transaction if there is a log }
FUNCTION begin_work()

	IF translog() THEN
		BEGIN WORK
	END IF

END FUNCTION {begin_work}

{ Commit a transaction if there is a log }
FUNCTION commit_work()

	IF translog() THEN
		COMMIT WORK
	END IF

END FUNCTION {commit_work}

{ Rollback transaction if there is a log }
FUNCTION rollback_work()

	IF translog() THEN
		ROLLBACK WORK
	END IF

END FUNCTION {rollback_work}

{ Terminate a transaction }
FUNCTION end_work(state)

	DEFINE
		state	INTEGER

	IF state != 0 THEN
		CALL rollback_work()
	ELSE
		CALL commit_work()
	END IF

END FUNCTION {end_work}
