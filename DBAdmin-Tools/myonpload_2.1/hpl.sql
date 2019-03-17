drop procedure hpl_build;                                  
create procedure hpl_build(sp_projectid integer,
                           sp_databasename char(18),
			   sp_tablename char(27),
			   sp_unl_file_name char(128),
			   sp_log_dir char(255),
			   sp_runmode int,
			   sp_projectname char(18),
			   sp_jobname char(18),
			   sp_pipe_command char(255)
			   )
 define kount integer ;
 define c char(18);
 define sp_rejname char(255);
 define sp_logname char(255);
 define sp_mapname char(18);
 define sp_queryname char(18);
 define sp_maptype char(6);
 define sp_loadmode integer ;
 
 -- set all project/query and other names.
 if ( sp_runmode < 0 ) then
    let sp_loadmode = 2;
 else
    let sp_loadmode = 1;
 end if ;
 let c = sp_projectid ; -- to be compatible with 7.x SPL.
 let sp_rejname = trim(sp_log_dir) || '/' || trim(sp_tablename) || '.rej' ;
 let sp_logname = trim(sp_log_dir) || '/' || trim(sp_tablename) || '.log' ;
 let sp_mapname = "map" || trim(c);
 let sp_queryname = "qry" || trim(c);
 if (sp_runmode < 0 ) then
   let sp_maptype = 'Query' ;
 else
   let sp_maptype = 'Record' ;
 end if ;
 
 -- insert into project table
 insert into project values(sp_projectname,sp_projectid,CURRENT);
 
 -- insert into device table
 SELECT COUNT(*) INTO kount FROM device
 WHERE name = sp_jobname AND seq = 1;
 IF kount = 0 THEN
    SELECT COUNT(*) INTO kount FROM device
    WHERE name = sp_jobname AND file = sp_unl_file_name;
 END IF
 if kount = 0 THEN
   if ( sp_pipe_command = "(nu.ll)" ) THEN
      -- if -f option used, use file
      INSERT INTO DEVICE VALUES (sp_jobname,1,"FILE",sp_unl_file_name,
      0, 0, NULL, "N", NULL);
   ELSE
      -- if -p used, use pipe
      INSERT INTO DEVICE VALUES (sp_jobname,1,"PIPE",NULL,
      0, 0, sp_pipe_command, "N", NULL);
   END IF ;
 END IF
 
 -- insert into filters table
 insert into filters values(0,sp_projectid,NULL,sp_jobname,'N');

 -- insert into formats table
 INSERT INTO FORMATS VALUES
    (sp_projectid, sp_projectid, sp_jobname, "Delimited", "Delimited",
     "Sparcstation", "ASCII",
     0, NULL, NULL, "newline", "ASCII", '|', "ASCII", NULL, NULL,
     NULL, NULL, "N");
 
 -- insert into formatitem table
 select '11111111' formid, colno, colname, '1' ftype, '0' f1,
 '0' f2, '0' f3, '0' f4, '' f5
 from tmp_datadict
 INTO TEMP asdf with no log ;
 UPDATE asdf SET formid = sp_projectid;
 INSERT INTO formatitem SELECT * FROM asdf;
 
 -- insert into map table
 INSERT INTO maps VALUES ( sp_projectid, sp_projectid,sp_mapname,sp_maptype,
                           sp_databasename,sp_tablename,sp_queryname,
 			  sp_projectid,'N');
 
 -- insert into mapitem table
 SELECT '11111111' formid, colno, colname, colname fname
 FROM asdf INTO TEMP asdf1 with no log ;
 UPDATE asdf1 SET formid = sp_projectid ;
 INSERT INTO mapitem SELECT * FROM asdf1;
 -- insert into session table
 if ( sp_runmode < 0 ) then
    let sp_runmode = -1 * sp_runmode ;
 end if ;
 INSERT INTO session VALUES ('S',NULL,'N',0,sp_jobname,' ',NULL,
 sp_mapname,sp_jobname, NULL, NULL, NULL, NULL, NULL, sp_rejname,
 sp_logname, sp_projectid, 0, 0, 0, 0, 0, 0, 4,
 0, 0, 0, 0, sp_runmode, sp_loadmode, 0, 0, 0, 0);
END PROCEDURE ;
