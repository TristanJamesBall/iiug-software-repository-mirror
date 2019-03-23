create procedure SP_JOBNAME() returning integer, char(50);
--
-- substitute prams
--
-- SP_PROJECT_ID
-- SP_JOBNAME
-- SP_DELIMCHAR
-- SP_TABLE
-- SP_DATABASE
-------------------------------
define cmd char(100);
define err char(100);
define i_isam integer;
define i_sql integer;
define i_count integer;
define i_formatid integer;
define i_mapid integer;
ON EXCEPTION
  set i_sql, i_isam, err
END EXCEPTION WITH RESUME
LET i_sql = 0;
LET i_isam = 0;
LET err = "";
-----------------------------------------------------------------------
-- add format record and get serial value - store in i_formatid
-----------------------------------------------------------------------
INSERT INTO FORMATS VALUES 
   (0, SP_PROJECT_ID, "SP_JOBNAME", "Delimited", "Delimited", 
    "Sparcstation", "ASCII",
    0, NULL, NULL, "newline", "ASCII", "SP_DELIMCHAR", "ASCII", NULL, NULL, 
    NULL, NULL, "N");
let i_formatid = dbinfo("sqlca.sqlerrd1");       
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
IF i_formatid IS NULL THEN
   LET i_formatid = 0;
END IF
IF i_formatid = 0 OR i_sql <> 0 THEN
   RETURN i_sql, "INS FORMATS FAILED";
END IF
-----------------------------------------------------------------------
-- add formatitem records 
-----------------------------------------------------------------------
select '11111111' formid, colno, colname, '1' ftype, '0' f1, 
'0' f2, '0' f3, '0' f4, '' f5 
from SP_DATABASE:syscolumns c, SP_DATABASE:systables t where 
t.tabname = 'SP_TABLE' and t.tabid = c.tabid INTO TEMP asdf;
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
IF i_sql <> 0 THEN
   RETURN i_sql, "SEL INTO TEMP FAILED";
END IF
UPDATE asdf SET formid = i_formatid;
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
IF i_sql <> 0 THEN
   RETURN i_sql, "UPDATE TEMP FAILED";
END IF
INSERT INTO formatitem SELECT * FROM asdf;
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
IF i_sql <> 0 THEN
   RETURN i_sql, "INS FORMATITEM FAILED";
END IF
-----------------------------------------------------------------------
-- add maps record
-----------------------------------------------------------------------
INSERT INTO maps VALUES ( SP_PROJECT_ID, 0, 'SP_JOBNAME', 'Record',
                          'SP_DATABASE', 'SP_TABLE', NULL, i_formatid, 'N');
LET i_mapid = dbinfo("sqlca.sqlerrd1");       
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
IF i_mapid IS NULL THEN
   LET i_mapid = 0;
END IF
IF i_sql <> 0 OR i_mapid = 0 THEN
   RETURN i_sql, "INS MAPS FAILED";
END IF
-----------------------------------------------------------------------
-- add mapitem record
-----------------------------------------------------------------------
SELECT '11111111' formid, colno, colname, colname fname
FROM asdf INTO TEMP asdf1;
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
IF i_sql <> 0 THEN
   RETURN i_sql, "INS INTO TEMP ASDF1 FAILED";
END IF
UPDATE asdf1 SET formid = i_mapid;
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
IF i_sql <> 0 THEN
   RETURN i_sql, "UPDATE TEMP ASDF1 FAILED";
END IF
INSERT INTO mapitem SELECT * FROM asdf1;
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
IF i_sql <> 0 THEN
   RETURN i_sql, "INS MAPITEM FAILED";
END IF
-----------------------------------------------------------------------
-- add session record
-----------------------------------------------------------------------
INSERT INTO session VALUES ( 'U', NULL, 'N', 0, 'SP_JOBNAME', ' ', NULL,
'SP_JOBNAME', 'SP_JOBNAME', NULL, NULL, NULL, NULL, NULL, '/tmp/SP_JOBNAME.rej',
'/tmp/SP_JOBNAME.log', SP_PROJECT_ID, 0, 0, 0, 0, 0, 0, 4, 
0, 0, 0, 0, 130, 1, 0, 0, 0, 0);
IF i_sql IS NULL THEN
   LET i_sql = 0;
END IF
IF i_sql <> 0 THEN
   RETURN i_sql, "INS SESSION FAILED";
END IF
------------------------------------
return 0, "OK";
end procedure;
