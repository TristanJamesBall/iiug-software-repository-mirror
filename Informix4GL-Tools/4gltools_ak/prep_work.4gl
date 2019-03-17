#
# Functions to simplify transaction handling independent of database type.
#

DEFINE datab CHAR(38),
        trans, ans SMALLINT

FUNCTION prep_work( dbase )
    DEFINE dbase CHAR(38)

--    CLOSE DATABASE
--    DATABASE dbase

    LET datab = dbase
    LET trans = (sqlca.sqlawarn[2] = "W")
    LET ans  = (sqlca.sqlawarn[3] = "W")

    RETURN (trans + ans)
END FUNCTION

FUNCTION begin_work()
    DEFINE OK int

    IF trans AND NOT ans THEN
        BEGIN WORK
	LET OK = sqlca.sqlcode
	if OK != 0 then
	    CALL errlog( "Err = ", OK )
	end if
        RETURN NOT OK
    END IF
    RETURN TRUE
END FUNCTION

FUNCTION commit_work()

    IF trans THEN
        COMMIT WORK
        RETURN NOT sqlca.sqlcode
    END IF
    RETURN TRUE
END FUNCTION

FUNCTION rollback_work()

    IF trans THEN
        ROLLBACK WORK
        RETURN NOT sqlca.sqlcode
    END IF
    RETURN TRUE
END FUNCTION

FUNCTION defer_constraints()
    IF trans THEN
	PREPARE setit FROM "SET CONSTRAINTS ALL DEFERRED"
	EXECUTE setit
    ELSE
	RETURN FALSE
    END IF
    RETURN NOT sqlca.sqlcode
END FUNCTION
