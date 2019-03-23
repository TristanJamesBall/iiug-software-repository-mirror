-- master.sql
create procedure hpl_device( ch_dev_name char(18), 
                            si_seq smallint, ch_path char(128))
returning integer;
define cmd char(100);
define err char(100);
define i_isam integer;
define i_sql integer;
define i_count integer;
ON EXCEPTION
  set i_sql, i_isam, err
END EXCEPTION WITH RESUME
BEGIN
LET i_count = 0;
SELECT COUNT(*) INTO i_count FROM device
   WHERE name = ch_dev_name AND seq = si_seq;
END
IF i_count = 0 THEN
   SELECT COUNT(*) INTO i_count FROM device
      WHERE name = ch_dev_name AND file = ch_path;
END IF
return i_count;
end procedure;


create table jobnum (num serial);


create procedure hpl_adddevice( ch_dev_name char(18), 
                            si_seq smallint, ch_path char(128))
returning integer;
define cmd char(100);
define err char(100);
define i_isam integer;
define i_sql integer;
define i_count integer;
ON EXCEPTION
  set i_sql, i_isam, err
END EXCEPTION WITH RESUME
LET i_sql = 0;
LET i_isam = 0;
LET err = "";
BEGIN
LET i_count = 0;
LET i_count = hpl_device(ch_dev_name, si_seq, ch_path);
END
IF i_count > 0 THEN
   RETURN -239;
END IF
INSERT INTO DEVICE VALUES 
   (ch_dev_name, si_seq, "FILE", ch_path, 0, 0, NULL, "N", NULL);
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
return i_sql;
end procedure;

create procedure jobnum() returning integer, char(50);
-------------------------------
define cmd char(100);
define err char(100);
define i_isam integer;
define i_sql integer;
define i_jobnum integer;
ON EXCEPTION
  set i_sql, i_isam, err
END EXCEPTION WITH RESUME
LET i_sql = 0;
LET i_isam = 0;
LET err = "";
-----------------------------------------------------------------------
-- add a record to get the next job number
-----------------------------------------------------------------------
INSERT INTO jobnum VALUES  (0);
let i_jobnum = dbinfo("sqlca.sqlerrd1");       
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
IF i_jobnum IS NULL THEN
   LET i_jobnum = 0;
END IF
IF i_jobnum = 0 OR i_sql <> 0 THEN
   RETURN i_sql, "INS jobnum FAILED";
END IF
return 0, "JOBN"||i_jobnum;
end procedure;
