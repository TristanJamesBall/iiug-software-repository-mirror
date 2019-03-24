CREATE PROCEDURE "informix".sp_show_locks( sp_locked_table CHAR(80) )
	RETURNING VARCHAR(80);

DEFINE sp_owner INTEGER;
DEFINE sp_table VARCHAR(18);
DEFINE sp_type VARCHAR(4);
DEFINE sp_user_msg VARCHAR(80);

FOREACH SELECT DISTINCT owner, tabname, type
	  INTO sp_owner, sp_table, sp_type
	  FROM sysmaster:syslocks
	 WHERE tabname MATCHES sp_locked_table
	   AND tabname IN ( SELECT tabname
			      FROM systables )

	FOREACH SELECT DISTINCT "User " || username || " (" || TRUNC(sid) || ") is '" || sp_type ||
				"' locking table " || sp_table
		  INTO sp_user_msg
		  FROM sysmaster:syssessions
		 WHERE sid = sp_owner
	 RETURN sp_user_msg WITH RESUME;

	END FOREACH;

END FOREACH;

END PROCEDURE

DOCUMENT "This procedure shows who owns locks on the specified table.";


 

