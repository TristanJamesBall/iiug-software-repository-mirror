-- This procedure replicates the behaviour of this function encountered in other DBMS
-- It accepts lvarchar(200) (normally enough....)
-- and returns true or false
-- ex: select cmpy_code,is_numeric(cmpy_code) from company
create procedure is_numeric (inbound_value lvarchar(200)) RETURNING BOOLEAN;
DEFINE test_var integer;
BEGIN
ON EXCEPTION
        RETURN 'f';
END EXCEPTION
-- we try to cast the inbound value to int, if failure, we return 'f', else 't'
LET test_var = inbound_value::int;
RETURN 't';
END
END PROCEDURE;

