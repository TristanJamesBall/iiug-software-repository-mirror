drop procedure myproc ;
create procedure myproc (inparam CHAR(10)) returning integer ;
IF ( UPPER(inparam) = "TEST" ) THEN
	RETURN 1;
ELSE
	RETURN 0;
END IF
END PROCEDURE;
execute procedure myproc ("TesT") ;
execute procedure myproc ("ResT") ;
