#!/bin/ksh

#
# KSH Script: ondd 
# Version 1.7
# Writen by paulwo@informix.com
#
# Moves data from database A to B.
# Database A and B can reside on different machines.
# 'ondd.ksh' can be run from machine C.
# The source and destinations can be:
#
#	
#	SRC		DST
#	9.XX		9.XX
#	9.XX		8.XX
#	9.XX		7.XX
#	9.XX		SQL
#	9.XX		File
#	9.XX		Pipe
#
#	8.XX		9.XX
#	8.XX		8.XX
#	8.XX		7.XX
#	8.XX		SQL
#	8.XX		File
#	8.XX		Pipe
#
#	7.XX		9.XX
#	7.XX		8.XX
#	7.XX		7.XX
#	7.XX		SQL
#	7.XX		File
#	7.XX		Pipe
#
#	SQL		9.XX
#	SQL		8.XX
#	SQL		7.XX
#	SQL		SQL
#	SQL		File
#	SQL		Pipe
#
#	File		9.XX
#	File		8.XX
#	File		7.XX
#	File		SQL
#	File		File
#	File		Pipe
#
#	Pipe		9.XX
#	Pipe		8.XX
#	Pipe		7.XX
#	Pipe		SQL
#	Pipe		File
#	Pipe		Pipe
#
# SQL is the same as the SQL 'unload to' command.
# 'ondd.ksh' copies data serially or in parallel.
# This is done via RSH and DD commands
# The data is copied ASCII in version 1.X
#
# If the version is lower than 7 then the transfer will be 
# SQL unload/load. Version: 4,5,6
#

#
# TBD
#
function tbd
{
	echo "Not implemented..."
	exit
}

#
# Remove ${SRC} pload database
#
function remove_src_pload
{
	
	TEMPFILE1=${ONDD_DIR}/file1.$$
	cat <<-EOFE > ${TEMPFILE1}
		drop database ${SRC_PLOADDBMS};
	EOFE

	#
	# RCP the ${TEMPFILE1} file to ${SRC}
	#
	PLOADSRC=${ONDD_DIR}/onpload_src$$.sql
	rcp ${TEMPFILE1} ${SRC_HOST}:${PLOADSRC}

	#
	# Execute the ${DBACCESS}
	#
	${SRC_N_RSH} "${SRC_ENV};${DBACCESS} -e - ${PLOADSRC}"

	#
	# rm ${PLOADSRC}
	#
	${SRC_RSH} "rm ${PLOADSRC}"

	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi

}

#
# Remove ${DST} pload database
#
function remove_dst_pload
{
	
	TEMPFILE1=${ONDD_DIR}/file1.$$
	cat <<-EOFE > ${TEMPFILE1}
		drop database ${DST_PLOADDBMS};
	EOFE

	#
	# RCP the ${TEMPFILE1} file to ${DST}
	#
	PLOADDST=${ONDD_DIR}/onpload_src$$.sql
	rcp ${TEMPFILE1} ${DST_HOST}:${PLOADDST}

	#
	# Execute the ${DBACCESS}
	#
	${DST_N_RSH} "${DST_ENV};${DBACCESS} -e - ${PLOADDST}"

	#
	# rm ${PLOADDST}
	#
	${DST_RSH} "rm ${PLOADDST}"

	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi
}

#
# Create ${SRC} pload database
#
function create_src_pload
{
	
	TEMPFILE1=${ONDD_DIR}/file1.$$
	cat <<-EOFD > ${TEMPFILE1}
		drop database ${SRC_PLOADDBMS};
		create database ${SRC_PLOADDBMS} with log;
	
		{ DATABASE onpload  delimiter | }
		
		grant dba to "informix";
		grant connect to "public";
		
		
		
		{ TABLE "informix".vers row size = 4 number of columns = 1 index size = 0 }
		{ unload file name = vers_00100.unl number of rows = 1 }
		
		create table "informix".vers 
		  (
		    vers integer
		  );
		revoke all on "informix".vers from "public";
		
		{ TABLE "informix".defaults row size = 86 number of columns = 4 index size = 0 }
		{ unload file name = defau00101.unl number of rows = 1 }
		
		create table "informix".defaults 
		  (
		    node char(18),
		    machine char(18),
		    datatype char(32),
		    dbgls char(18)
		  );
		revoke all on "informix".defaults from "public";
		
		{ TABLE "informix".delimiters row size = 31 number of columns = 4 index size = 0 
		              }
		{ unload file name = delim00102.unl number of rows = 33 }
		
		create table "informix".delimiters 
		  (
		    hex char(2),
		    octal char(4),
		    ascii char(15),
		    control char(10)
		  );
		revoke all on "informix".delimiters from "public";
		
		{ TABLE "informix".device row size = 348 number of columns = 9 index size = 33 }
		{ unload file name = devic00103.unl number of rows = 0 }
		
		create table "informix".device 
		  (
		    name char(18),
		    seq integer,
		    type char(5),
		    file char(128),
		    blocksize integer,
		    devicesize integer,
		    pipecommand char(128),
		    lockflag char(1),
		    header text
		  );
		revoke all on "informix".device from "public";
		
		create index "informix".ix100_1 on "informix".device (name);
		{ TABLE "informix".driver row size = 19 number of columns = 2 index size = 0 }
		{ unload file name = drive00104.unl number of rows = 3 }
		
		create table "informix".driver 
		  (
		    drivername char(18),
		    drivertype char(1)
		  );
		revoke all on "informix".driver from "public";
		
		{ TABLE "informix".filters row size = 31 number of columns = 5 index size = 12 }
		{ unload file name = filte00105.unl number of rows = 0 }
		
		create table "informix".filters 
		  (
		    formid serial not null ,
		    projectid integer,
		    formatid integer,
		    name char(18),
		    lockflag char(1)
		  );
		revoke all on "informix".filters from "public";
		
		create unique index "informix".ix101_1 on "informix".filters (formid);
		    
		{ TABLE "informix".filteritem row size = 93 number of columns = 5 index size = 12 
		              }
		{ unload file name = filte00106.unl number of rows = 0 }
		
		create table "informix".filteritem 
		  (
		    formid integer,
		    seq integer,
		    fname char(18),
		    option char(7),
		    match char(60)
		  );
		revoke all on "informix".filteritem from "public";
		
		create index "informix".ix101_2 on "informix".filteritem (formid);
		    
		{ TABLE "informix".formats row size = 220 number of columns = 19 index size = 12 
		              }
		{ unload file name = forma00107.unl number of rows = 0 }
		
		create table "informix".formats 
		  (
		    formid serial not null ,
		    projectid integer,
		    name char(18),
		    type char(10),
		    driver char(18),
		    machine char(18),
		    datatype char(18),
		    recordlength integer,
		    recordstrt char(15),
		    recordstrty char(10),
		    recordend char(15),
		    recordendt char(10),
		    fieldsep char(15),
		    fieldsept char(10),
		    fieldstrt char(15),
		    fieldstrty char(10),
		    fieldend char(15),
		    fieldendt char(10),
		    lockflag char(1)
		  );
		revoke all on "informix".formats from "public";
		
		create unique index "informix".ix103_1 on "informix".formats (formid);
		    
		{ TABLE "informix".formatitem row size = 61 number of columns = 9 index size = 12 
		              }
		{ unload file name = forma00108.unl number of rows = 0 }
		
		create table "informix".formatitem 
		  (
		    formid integer,
		    seq integer,
		    fname char(18),
		    ftype integer,
		    bytes integer,
		    decimals integer,
		    offset integer,
		    qual integer,
		    picture char(15)
		  );
		revoke all on "informix".formatitem from "public";
		
		create index "informix".ix113_2 on "informix".formatitem (formid);
		    
		{ TABLE "informix".language row size = 34 number of columns = 2 index size = 0 }
		{ unload file name = langu00109.unl number of rows = 0 }
		
		create table "informix".language 
		  (
		    langcode integer,
		    lang char(30)
		  );
		revoke all on "informix".language from "public";
		
		{ TABLE "informix".machines row size = 41 number of columns = 7 index size = 0 }
		{ unload file name = machi00110.unl number of rows = 6 }
		
		create table "informix".machines 
		  (
		    machinename char(18),
		    byteorder char(3),
		    shortsize integer,
		    intsize integer,
		    longsize integer,
		    floatsize integer,
		    doublesize integer
		  );
		revoke all on "informix".machines from "public";
		
		{ TABLE "informix".maps row size = 112 number of columns = 9 index size = 12 }
		{ unload file name = maps_00111.unl number of rows = 0 }
		
		create table "informix".maps 
		  (
		    projectid integer,
		    formid serial not null ,
		    name char(18),
		    type char(6),
		    dbname char(30),
		    qtable char(27),
		    query char(18),
		    formatid integer,
		    lockflag char(1)
		  );
		revoke all on "informix".maps from "public";
		
		create unique index "informix".ix104_1 on "informix".maps (formid);
		    
		{ TABLE "informix".mapitem row size = 44 number of columns = 4 index size = 12 }
		{ unload file name = mapit00112.unl number of rows = 0 }
		
		create table "informix".mapitem 
		  (
		    formid integer,
		    seq integer,
		    colname char(18),
		    fname char(18)
		  );
		revoke all on "informix".mapitem from "public";
		
		create index "informix".ix104_2 on "informix".mapitem (formid);
		    
		{ TABLE "informix".mapoption row size = 291 number of columns = 18 index size = 12 
		              }
		{ unload file name = mapop00113.unl number of rows = 0 }
		
		create table "informix".mapoption 
		  (
		    formid integer,
		    seq integer,
		    bytes integer,
		    minvalue float,
		    maxvalue float,
		    ccase char(18),
		    justify char(18),
		    fill char(1),
		    picture char(55),
		    coloffset integer,
		    recoffset integer,
		    function char(55),
		    looktable char(18),
		    matchcol char(18),
		    coldefault char(18),
		    inputcode char(18),
		    storecode char(18),
		    blobcolumn char(18)
		  );
		revoke all on "informix".mapoption from "public";
		
		create index "informix".ix104_3 on "informix".mapoption (formid);
		    
		{ TABLE "informix".note row size = 90 number of columns = 6 index size = 45 }
		{ unload file name = note_00114.unl number of rows = 0 }
		
		create table "informix".note 
		  (
		    type char(18),
		    formid integer,
		    projectid integer,
		    createdate date,
		    modifydate date,
		    note text
		  );
		revoke all on "informix".note from "public";
		
		create unique index "informix".ix105_1 on "informix".note (type,
		    formid,projectid);
		{ TABLE "informix".project row size = 26 number of columns = 3 index size = 12 }
		{ unload file name = proje00115.unl number of rows = 0 }
		
		create table "informix".project 
		  (
		    name char(18),
		    projectid serial not null ,
		    dcreate date
		  );
		revoke all on "informix".project from "public";
		
		create unique index "informix".ix107_1 on "informix".project (projectid);
		    
		{ TABLE "informix".query row size = 131 number of columns = 7 index size = 12 }
		{ unload file name = query00116.unl number of rows = 0 }
		
		create table "informix".query 
		  (
		    formid serial not null ,
		    projectid integer,
		    name char(18),
		    database char(30),
		    arrayname char(18),
		    lockflag char(1),
		    sqlselect text
		  );
		revoke all on "informix".query from "public";
		
		create unique index "informix".ix108_1 on "informix".query (formid);
		    
		{ TABLE "informix".session row size = 735 number of columns = 34 index size = 0 }
		{ unload file name = sessi00117.unl number of rows = 0 }
		
		create table "informix".session 
		  (
		    sessiontype char(1),
		    automate char(1),
		    lockflag char(1),
		    sessionid serial not null ,
		    name char(20),
		    status char(1),
		    server char(40),
		    map char(27),
		    infile char(160),
		    hostname char(40),
		    dbname char(30),
		    filter char(18),
		    recordfilter char(80),
		    suspensefile char(80),
		    rejectfile char(80),
		    logfile char(80),
		    projectid integer,
		    headersize integer,
		    quiet integer,
		    tracelevel integer,
		    sourcetrace integer,
		    multicthread integer,
		    blocksize integer,
		    filetype integer,
		    number_records integer,
		    start_record integer,
		    maxerrors integer,
		    swapbytes integer,
		    runmode integer,
		    loadmode integer,
		    caseconvert integer,
		    commitinterval integer,
		    socketport integer,
		    numtapes integer
		  );
		revoke all on "informix".session from "public";
		
		
		
		grant select on "informix".vers to "public" as "informix";
		grant update on "informix".vers to "public" as "informix";
		grant insert on "informix".vers to "public" as "informix";
		grant delete on "informix".vers to "public" as "informix";
		grant index on "informix".vers to "public" as "informix";
		grant select on "informix".defaults to "public" as "informix";
		grant update on "informix".defaults to "public" as "informix";
		grant insert on "informix".defaults to "public" as "informix";
		grant delete on "informix".defaults to "public" as "informix";
		grant index on "informix".defaults to "public" as "informix";
		grant select on "informix".delimiters to "public" as "informix";
		grant update on "informix".delimiters to "public" as "informix";
		grant insert on "informix".delimiters to "public" as "informix";
		grant delete on "informix".delimiters to "public" as "informix";
		grant index on "informix".delimiters to "public" as "informix";
		grant select on "informix".device to "public" as "informix";
		grant update on "informix".device to "public" as "informix";
		grant insert on "informix".device to "public" as "informix";
		grant delete on "informix".device to "public" as "informix";
		grant index on "informix".device to "public" as "informix";
		grant select on "informix".driver to "public" as "informix";
		grant update on "informix".driver to "public" as "informix";
		grant insert on "informix".driver to "public" as "informix";
		grant delete on "informix".driver to "public" as "informix";
		grant index on "informix".driver to "public" as "informix";
		grant select on "informix".filters to "public" as "informix";
		grant update on "informix".filters to "public" as "informix";
		grant insert on "informix".filters to "public" as "informix";
		grant delete on "informix".filters to "public" as "informix";
		grant index on "informix".filters to "public" as "informix";
		grant select on "informix".filteritem to "public" as "informix";
		grant update on "informix".filteritem to "public" as "informix";
		grant insert on "informix".filteritem to "public" as "informix";
		grant delete on "informix".filteritem to "public" as "informix";
		grant index on "informix".filteritem to "public" as "informix";
		grant select on "informix".formats to "public" as "informix";
		grant update on "informix".formats to "public" as "informix";
		grant insert on "informix".formats to "public" as "informix";
		grant delete on "informix".formats to "public" as "informix";
		grant index on "informix".formats to "public" as "informix";
		grant select on "informix".formatitem to "public" as "informix";
		grant update on "informix".formatitem to "public" as "informix";
		grant insert on "informix".formatitem to "public" as "informix";
		grant delete on "informix".formatitem to "public" as "informix";
		grant index on "informix".formatitem to "public" as "informix";
		grant select on "informix".language to "public" as "informix";
		grant update on "informix".language to "public" as "informix";
		grant insert on "informix".language to "public" as "informix";
		grant delete on "informix".language to "public" as "informix";
		grant index on "informix".language to "public" as "informix";
		grant select on "informix".machines to "public" as "informix";
		grant update on "informix".machines to "public" as "informix";
		grant insert on "informix".machines to "public" as "informix";
		grant delete on "informix".machines to "public" as "informix";
		grant index on "informix".machines to "public" as "informix";
		grant select on "informix".maps to "public" as "informix";
		grant update on "informix".maps to "public" as "informix";
		grant insert on "informix".maps to "public" as "informix";
		grant delete on "informix".maps to "public" as "informix";
		grant index on "informix".maps to "public" as "informix";
		grant select on "informix".mapitem to "public" as "informix";
		grant update on "informix".mapitem to "public" as "informix";
		grant insert on "informix".mapitem to "public" as "informix";
		grant delete on "informix".mapitem to "public" as "informix";
		grant index on "informix".mapitem to "public" as "informix";
		grant select on "informix".mapoption to "public" as "informix";
		grant update on "informix".mapoption to "public" as "informix";
		grant insert on "informix".mapoption to "public" as "informix";
		grant delete on "informix".mapoption to "public" as "informix";
		grant index on "informix".mapoption to "public" as "informix";
		grant select on "informix".note to "public" as "informix";
		grant update on "informix".note to "public" as "informix";
		grant insert on "informix".note to "public" as "informix";
		grant delete on "informix".note to "public" as "informix";
		grant index on "informix".note to "public" as "informix";
		grant select on "informix".project to "public" as "informix";
		grant update on "informix".project to "public" as "informix";
		grant insert on "informix".project to "public" as "informix";
		grant delete on "informix".project to "public" as "informix";
		grant index on "informix".project to "public" as "informix";
		grant select on "informix".query to "public" as "informix";
		grant update on "informix".query to "public" as "informix";
		grant insert on "informix".query to "public" as "informix";
		grant delete on "informix".query to "public" as "informix";
		grant index on "informix".query to "public" as "informix";
		grant select on "informix".session to "public" as "informix";
		grant update on "informix".session to "public" as "informix";
		grant insert on "informix".session to "public" as "informix";
		grant delete on "informix".session to "public" as "informix";
		grant index on "informix".session to "public" as "informix";
		
		
		create synonym "informix".jobs for "informix".session;
	
		-- 
		-- DEFAULTS
		-- 
		insert into defaults values
			(
				"default",
				"Sparcstation",
				"ASCII",
				"ASCII"
			)
		;

		-- 
		-- DELIMITERS
		-- 
		insert into delimiters values ("00","000","Null Character"," ");
		insert into delimiters values ("01","001","soh","Ctrl-A");
		insert into delimiters values ("02","002","stx","Ctrl-B");
		insert into delimiters values ("03","003","etx","Ctrl-C");
		insert into delimiters values ("04","004","eot","Ctrl-D");
		insert into delimiters values ("05","005","enq","Ctrl-E");
		insert into delimiters values ("06","006","ack","Ctrl-F");
		insert into delimiters values ("07","007","bell","Ctrl-G");
		insert into delimiters values ("08","010","back space","Ctrl-H");
		insert into delimiters values ("09","011","tab","Ctrl-I");
		insert into delimiters values ("0a","012","newline","Ctrl-J");
		insert into delimiters values ("0b","013","vertical tab","Ctrl-K");
		insert into delimiters values ("0c","014","form feed","Ctrl-L");
		insert into delimiters values ("0d","015","carriage return","Ctrl-M");
		insert into delimiters values ("0e","016","so","Ctrl-N");
		insert into delimiters values ("0f","017","si","Ctrl-O");
		insert into delimiters values ("10","020","dle","Ctrl-P");
		insert into delimiters values ("11","021","dc1","Ctrl-Q");
		insert into delimiters values ("12","022","dc2","Ctrl-R");
		insert into delimiters values ("13","023","dc3","Ctrl-S");
		insert into delimiters values ("14","024","dc4","Ctrl-T");
		insert into delimiters values ("15","025","nak","Ctrl-U");
		insert into delimiters values ("16","026","syn","Ctrl-V");
		insert into delimiters values ("17","027","etb","Ctrl-W");
		insert into delimiters values ("18","030","can","Ctrl-X");
		insert into delimiters values ("19","031","em","Ctrl-Y");
		insert into delimiters values ("1a","032","sub","Ctrl-Z");
		insert into delimiters values ("1b","033","Escape","Ctrl-[");
		insert into delimiters values ("1c","034","fs"," ");
		insert into delimiters values ("1d","035","gs","Ctrl-]");
		insert into delimiters values ("1e","036","rs"," ");
		insert into delimiters values ("1f","037","us","Ctrl-?");
		insert into delimiters values ("20","040","space"," ");
	
		-- 
		-- DRIVER
		-- 
		insert into driver values ("Fixed","F");
		insert into driver values ("Delimited","D");
		insert into driver values ("COBOL","C");

		-- 
		-- MACHINES
		-- 
		insert into machines values ("Intel","LSB","2","4","4","4","8");
		insert into machines values ("Sparcstation","MSB","2","4","4","4","8");
		insert into machines values ("Sequent","LSB","2","4","4","4","8");
		insert into machines values ("RS6000","MSB","2","4","4","4","8");
		insert into machines values ("HP/9000","MSB","2","4","4","4","8");
		insert into machines values ("Motorola 68000","MSB","2","4","4","4","8");

		--
		-- VERS
		--
		insert into vers values (1);

	
	EOFD

	#
	# RCP the ${TEMPFILE1} file to ${SRC}
	#
	PLOADSRC=${ONDD_DIR}/onpload_src$$.sql
	rcp ${TEMPFILE1} ${SRC_HOST}:${PLOADSRC}

	#
	# Execute the ${DBACCESS}
	#
	${SRC_N_RSH} "${SRC_ENV};${DBACCESS} -e - ${PLOADSRC}"

	#
	# rm ${PLOADSRC}
	#
	${SRC_RSH} "rm ${PLOADSRC}"

	return
}

#
# Create ${DST} pload database
#
function create_dst_pload
{
	TEMPFILE1=${ONDD_DIR}/file1.$$
	cat <<-EOFD > ${TEMPFILE1}
		drop database ${DST_PLOADDBMS};
		create database ${DST_PLOADDBMS} with log;
	
		{ DATABASE onpload  delimiter | }
		
		grant dba to "informix";
		grant connect to "public";
		
		
		
		{ TABLE "informix".vers row size = 4 number of columns = 1 index size = 0 }
		{ unload file name = vers_00100.unl number of rows = 1 }
		
		create table "informix".vers 
		  (
		    vers integer
		  );
		revoke all on "informix".vers from "public";
		
		{ TABLE "informix".defaults row size = 86 number of columns = 4 index size = 0 }
		{ unload file name = defau00101.unl number of rows = 1 }
		
		create table "informix".defaults 
		  (
		    node char(18),
		    machine char(18),
		    datatype char(32),
		    dbgls char(18)
		  );
		revoke all on "informix".defaults from "public";
		
		{ TABLE "informix".delimiters row size = 31 number of columns = 4 index size = 0 
		              }
		{ unload file name = delim00102.unl number of rows = 33 }
		
		create table "informix".delimiters 
		  (
		    hex char(2),
		    octal char(4),
		    ascii char(15),
		    control char(10)
		  );
		revoke all on "informix".delimiters from "public";
		
		{ TABLE "informix".device row size = 348 number of columns = 9 index size = 33 }
		{ unload file name = devic00103.unl number of rows = 0 }
		
		create table "informix".device 
		  (
		    name char(18),
		    seq integer,
		    type char(5),
		    file char(128),
		    blocksize integer,
		    devicesize integer,
		    pipecommand char(128),
		    lockflag char(1),
		    header text
		  );
		revoke all on "informix".device from "public";
		
		create index "informix".ix100_1 on "informix".device (name);
		{ TABLE "informix".driver row size = 19 number of columns = 2 index size = 0 }
		{ unload file name = drive00104.unl number of rows = 3 }
		
		create table "informix".driver 
		  (
		    drivername char(18),
		    drivertype char(1)
		  );
		revoke all on "informix".driver from "public";
		
		{ TABLE "informix".filters row size = 31 number of columns = 5 index size = 12 }
		{ unload file name = filte00105.unl number of rows = 0 }
		
		create table "informix".filters 
		  (
		    formid serial not null ,
		    projectid integer,
		    formatid integer,
		    name char(18),
		    lockflag char(1)
		  );
		revoke all on "informix".filters from "public";
		
		create unique index "informix".ix101_1 on "informix".filters (formid);
		    
		{ TABLE "informix".filteritem row size = 93 number of columns = 5 index size = 12 
		              }
		{ unload file name = filte00106.unl number of rows = 0 }
		
		create table "informix".filteritem 
		  (
		    formid integer,
		    seq integer,
		    fname char(18),
		    option char(7),
		    match char(60)
		  );
		revoke all on "informix".filteritem from "public";
		
		create index "informix".ix101_2 on "informix".filteritem (formid);
		    
		{ TABLE "informix".formats row size = 220 number of columns = 19 index size = 12 
		              }
		{ unload file name = forma00107.unl number of rows = 0 }
		
		create table "informix".formats 
		  (
		    formid serial not null ,
		    projectid integer,
		    name char(18),
		    type char(10),
		    driver char(18),
		    machine char(18),
		    datatype char(18),
		    recordlength integer,
		    recordstrt char(15),
		    recordstrty char(10),
		    recordend char(15),
		    recordendt char(10),
		    fieldsep char(15),
		    fieldsept char(10),
		    fieldstrt char(15),
		    fieldstrty char(10),
		    fieldend char(15),
		    fieldendt char(10),
		    lockflag char(1)
		  );
		revoke all on "informix".formats from "public";
		
		create unique index "informix".ix103_1 on "informix".formats (formid);
		    
		{ TABLE "informix".formatitem row size = 61 number of columns = 9 index size = 12 
		              }
		{ unload file name = forma00108.unl number of rows = 0 }
		
		create table "informix".formatitem 
		  (
		    formid integer,
		    seq integer,
		    fname char(18),
		    ftype integer,
		    bytes integer,
		    decimals integer,
		    offset integer,
		    qual integer,
		    picture char(15)
		  );
		revoke all on "informix".formatitem from "public";
		
		create index "informix".ix113_2 on "informix".formatitem (formid);
		    
		{ TABLE "informix".language row size = 34 number of columns = 2 index size = 0 }
		{ unload file name = langu00109.unl number of rows = 0 }
		
		create table "informix".language 
		  (
		    langcode integer,
		    lang char(30)
		  );
		revoke all on "informix".language from "public";
		
		{ TABLE "informix".machines row size = 41 number of columns = 7 index size = 0 }
		{ unload file name = machi00110.unl number of rows = 6 }
		
		create table "informix".machines 
		  (
		    machinename char(18),
		    byteorder char(3),
		    shortsize integer,
		    intsize integer,
		    longsize integer,
		    floatsize integer,
		    doublesize integer
		  );
		revoke all on "informix".machines from "public";
		
		{ TABLE "informix".maps row size = 112 number of columns = 9 index size = 12 }
		{ unload file name = maps_00111.unl number of rows = 0 }
		
		create table "informix".maps 
		  (
		    projectid integer,
		    formid serial not null ,
		    name char(18),
		    type char(6),
		    dbname char(30),
		    qtable char(27),
		    query char(18),
		    formatid integer,
		    lockflag char(1)
		  );
		revoke all on "informix".maps from "public";
		
		create unique index "informix".ix104_1 on "informix".maps (formid);
		    
		{ TABLE "informix".mapitem row size = 44 number of columns = 4 index size = 12 }
		{ unload file name = mapit00112.unl number of rows = 0 }
		
		create table "informix".mapitem 
		  (
		    formid integer,
		    seq integer,
		    colname char(18),
		    fname char(18)
		  );
		revoke all on "informix".mapitem from "public";
		
		create index "informix".ix104_2 on "informix".mapitem (formid);
		    
		{ TABLE "informix".mapoption row size = 291 number of columns = 18 index size = 12 
		              }
		{ unload file name = mapop00113.unl number of rows = 0 }
		
		create table "informix".mapoption 
		  (
		    formid integer,
		    seq integer,
		    bytes integer,
		    minvalue float,
		    maxvalue float,
		    ccase char(18),
		    justify char(18),
		    fill char(1),
		    picture char(55),
		    coloffset integer,
		    recoffset integer,
		    function char(55),
		    looktable char(18),
		    matchcol char(18),
		    coldefault char(18),
		    inputcode char(18),
		    storecode char(18),
		    blobcolumn char(18)
		  );
		revoke all on "informix".mapoption from "public";
		
		create index "informix".ix104_3 on "informix".mapoption (formid);
		    
		{ TABLE "informix".note row size = 90 number of columns = 6 index size = 45 }
		{ unload file name = note_00114.unl number of rows = 0 }
		
		create table "informix".note 
		  (
		    type char(18),
		    formid integer,
		    projectid integer,
		    createdate date,
		    modifydate date,
		    note text
		  );
		revoke all on "informix".note from "public";
		
		create unique index "informix".ix105_1 on "informix".note (type,
		    formid,projectid);
		{ TABLE "informix".project row size = 26 number of columns = 3 index size = 12 }
		{ unload file name = proje00115.unl number of rows = 0 }
		
		create table "informix".project 
		  (
		    name char(18),
		    projectid serial not null ,
		    dcreate date
		  );
		revoke all on "informix".project from "public";
		
		create unique index "informix".ix107_1 on "informix".project (projectid);
		    
		{ TABLE "informix".query row size = 131 number of columns = 7 index size = 12 }
		{ unload file name = query00116.unl number of rows = 0 }
		
		create table "informix".query 
		  (
		    formid serial not null ,
		    projectid integer,
		    name char(18),
		    database char(30),
		    arrayname char(18),
		    lockflag char(1),
		    sqlselect text
		  );
		revoke all on "informix".query from "public";
		
		create unique index "informix".ix108_1 on "informix".query (formid);
		    
		{ TABLE "informix".session row size = 735 number of columns = 34 index size = 0 }
		{ unload file name = sessi00117.unl number of rows = 0 }
		
		create table "informix".session 
		  (
		    sessiontype char(1),
		    automate char(1),
		    lockflag char(1),
		    sessionid serial not null ,
		    name char(20),
		    status char(1),
		    server char(40),
		    map char(27),
		    infile char(160),
		    hostname char(40),
		    dbname char(30),
		    filter char(18),
		    recordfilter char(80),
		    suspensefile char(80),
		    rejectfile char(80),
		    logfile char(80),
		    projectid integer,
		    headersize integer,
		    quiet integer,
		    tracelevel integer,
		    sourcetrace integer,
		    multicthread integer,
		    blocksize integer,
		    filetype integer,
		    number_records integer,
		    start_record integer,
		    maxerrors integer,
		    swapbytes integer,
		    runmode integer,
		    loadmode integer,
		    caseconvert integer,
		    commitinterval integer,
		    socketport integer,
		    numtapes integer
		  );
		revoke all on "informix".session from "public";
		
		
		
		grant select on "informix".vers to "public" as "informix";
		grant update on "informix".vers to "public" as "informix";
		grant insert on "informix".vers to "public" as "informix";
		grant delete on "informix".vers to "public" as "informix";
		grant index on "informix".vers to "public" as "informix";
		grant select on "informix".defaults to "public" as "informix";
		grant update on "informix".defaults to "public" as "informix";
		grant insert on "informix".defaults to "public" as "informix";
		grant delete on "informix".defaults to "public" as "informix";
		grant index on "informix".defaults to "public" as "informix";
		grant select on "informix".delimiters to "public" as "informix";
		grant update on "informix".delimiters to "public" as "informix";
		grant insert on "informix".delimiters to "public" as "informix";
		grant delete on "informix".delimiters to "public" as "informix";
		grant index on "informix".delimiters to "public" as "informix";
		grant select on "informix".device to "public" as "informix";
		grant update on "informix".device to "public" as "informix";
		grant insert on "informix".device to "public" as "informix";
		grant delete on "informix".device to "public" as "informix";
		grant index on "informix".device to "public" as "informix";
		grant select on "informix".driver to "public" as "informix";
		grant update on "informix".driver to "public" as "informix";
		grant insert on "informix".driver to "public" as "informix";
		grant delete on "informix".driver to "public" as "informix";
		grant index on "informix".driver to "public" as "informix";
		grant select on "informix".filters to "public" as "informix";
		grant update on "informix".filters to "public" as "informix";
		grant insert on "informix".filters to "public" as "informix";
		grant delete on "informix".filters to "public" as "informix";
		grant index on "informix".filters to "public" as "informix";
		grant select on "informix".filteritem to "public" as "informix";
		grant update on "informix".filteritem to "public" as "informix";
		grant insert on "informix".filteritem to "public" as "informix";
		grant delete on "informix".filteritem to "public" as "informix";
		grant index on "informix".filteritem to "public" as "informix";
		grant select on "informix".formats to "public" as "informix";
		grant update on "informix".formats to "public" as "informix";
		grant insert on "informix".formats to "public" as "informix";
		grant delete on "informix".formats to "public" as "informix";
		grant index on "informix".formats to "public" as "informix";
		grant select on "informix".formatitem to "public" as "informix";
		grant update on "informix".formatitem to "public" as "informix";
		grant insert on "informix".formatitem to "public" as "informix";
		grant delete on "informix".formatitem to "public" as "informix";
		grant index on "informix".formatitem to "public" as "informix";
		grant select on "informix".language to "public" as "informix";
		grant update on "informix".language to "public" as "informix";
		grant insert on "informix".language to "public" as "informix";
		grant delete on "informix".language to "public" as "informix";
		grant index on "informix".language to "public" as "informix";
		grant select on "informix".machines to "public" as "informix";
		grant update on "informix".machines to "public" as "informix";
		grant insert on "informix".machines to "public" as "informix";
		grant delete on "informix".machines to "public" as "informix";
		grant index on "informix".machines to "public" as "informix";
		grant select on "informix".maps to "public" as "informix";
		grant update on "informix".maps to "public" as "informix";
		grant insert on "informix".maps to "public" as "informix";
		grant delete on "informix".maps to "public" as "informix";
		grant index on "informix".maps to "public" as "informix";
		grant select on "informix".mapitem to "public" as "informix";
		grant update on "informix".mapitem to "public" as "informix";
		grant insert on "informix".mapitem to "public" as "informix";
		grant delete on "informix".mapitem to "public" as "informix";
		grant index on "informix".mapitem to "public" as "informix";
		grant select on "informix".mapoption to "public" as "informix";
		grant update on "informix".mapoption to "public" as "informix";
		grant insert on "informix".mapoption to "public" as "informix";
		grant delete on "informix".mapoption to "public" as "informix";
		grant index on "informix".mapoption to "public" as "informix";
		grant select on "informix".note to "public" as "informix";
		grant update on "informix".note to "public" as "informix";
		grant insert on "informix".note to "public" as "informix";
		grant delete on "informix".note to "public" as "informix";
		grant index on "informix".note to "public" as "informix";
		grant select on "informix".project to "public" as "informix";
		grant update on "informix".project to "public" as "informix";
		grant insert on "informix".project to "public" as "informix";
		grant delete on "informix".project to "public" as "informix";
		grant index on "informix".project to "public" as "informix";
		grant select on "informix".query to "public" as "informix";
		grant update on "informix".query to "public" as "informix";
		grant insert on "informix".query to "public" as "informix";
		grant delete on "informix".query to "public" as "informix";
		grant index on "informix".query to "public" as "informix";
		grant select on "informix".session to "public" as "informix";
		grant update on "informix".session to "public" as "informix";
		grant insert on "informix".session to "public" as "informix";
		grant delete on "informix".session to "public" as "informix";
		grant index on "informix".session to "public" as "informix";
		
		
		create synonym "informix".jobs for "informix".session;
	
		-- 
		-- DEFAULTS
		-- 
		insert into defaults values
			(
				"default",
				"Sparcstation",
				"ASCII",
				"ASCII"
			)
		;

		-- 
		-- DELIMITERS
		-- 
		insert into delimiters values ("00","000","Null Character"," ");
		insert into delimiters values ("01","001","soh","Ctrl-A");
		insert into delimiters values ("02","002","stx","Ctrl-B");
		insert into delimiters values ("03","003","etx","Ctrl-C");
		insert into delimiters values ("04","004","eot","Ctrl-D");
		insert into delimiters values ("05","005","enq","Ctrl-E");
		insert into delimiters values ("06","006","ack","Ctrl-F");
		insert into delimiters values ("07","007","bell","Ctrl-G");
		insert into delimiters values ("08","010","back space","Ctrl-H");
		insert into delimiters values ("09","011","tab","Ctrl-I");
		insert into delimiters values ("0a","012","newline","Ctrl-J");
		insert into delimiters values ("0b","013","vertical tab","Ctrl-K");
		insert into delimiters values ("0c","014","form feed","Ctrl-L");
		insert into delimiters values ("0d","015","carriage return","Ctrl-M");
		insert into delimiters values ("0e","016","so","Ctrl-N");
		insert into delimiters values ("0f","017","si","Ctrl-O");
		insert into delimiters values ("10","020","dle","Ctrl-P");
		insert into delimiters values ("11","021","dc1","Ctrl-Q");
		insert into delimiters values ("12","022","dc2","Ctrl-R");
		insert into delimiters values ("13","023","dc3","Ctrl-S");
		insert into delimiters values ("14","024","dc4","Ctrl-T");
		insert into delimiters values ("15","025","nak","Ctrl-U");
		insert into delimiters values ("16","026","syn","Ctrl-V");
		insert into delimiters values ("17","027","etb","Ctrl-W");
		insert into delimiters values ("18","030","can","Ctrl-X");
		insert into delimiters values ("19","031","em","Ctrl-Y");
		insert into delimiters values ("1a","032","sub","Ctrl-Z");
		insert into delimiters values ("1b","033","Escape","Ctrl-[");
		insert into delimiters values ("1c","034","fs"," ");
		insert into delimiters values ("1d","035","gs","Ctrl-]");
		insert into delimiters values ("1e","036","rs"," ");
		insert into delimiters values ("1f","037","us","Ctrl-?");
		insert into delimiters values ("20","040","space"," ");
	
		-- 
		-- DRIVER
		-- 
		insert into driver values ("Fixed","F");
		insert into driver values ("Delimited","D");
		insert into driver values ("COBOL","C");

		-- 
		-- MACHINES
		-- 
		insert into machines values ("Intel","LSB","2","4","4","4","8");
		insert into machines values ("Sparcstation","MSB","2","4","4","4","8");
		insert into machines values ("Sequent","LSB","2","4","4","4","8");
		insert into machines values ("RS6000","MSB","2","4","4","4","8");
		insert into machines values ("HP/9000","MSB","2","4","4","4","8");
		insert into machines values ("Motorola 68000","MSB","2","4","4","4","8");

		--
		-- VERS
		--
		insert into vers values (1);

	
	EOFD

	#
	# RCP the ${TEMPFILE1} file to ${DST}
	#
	PLOADDST=${ONDD_DIR}/onpload_dst$$.sql
	rcp ${TEMPFILE1} ${DST_HOST}:${PLOADDST}

	#
	# Execute the ${DBACCESS}
	#
	${DST_N_RSH} "${DST_ENV};${DBACCESS} -e - ${PLOADDST}"

	#
	# rm ${PLOADDST}
	#
	${DST_RSH} "rm ${PLOADDST}"

	return
}

#
# Envoke the SRC insert into table_ext select from table
#
function start_src_8XX
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	TEMPFILE1=${ONDD_DIR}/file1.$$
	cat <<-EOF3 > ${TEMPFILE1}
		insert into ${SRC_OBJECT}_ext
			select * from ${SRC_OBJECT}
		;
	EOF3
	
	#
	# RCP the ${TEMPFILE1} file to ${SRC}
	#
	UNLOADSRC=${ONDD_DIR}/unload_src$$.sql
	rcp ${TEMPFILE1} ${SRC_HOST}:${UNLOADSRC}

	#
	# Execute the ${DBACCESS}
	#
	${SRC_N_RSH} "${SRC_ENV};${DBACCESS} -e ${SRC_DBMS} ${UNLOADSRC}" &

	#
	# Sleep - Let the database fill the pipe
	#
	sleep ${SLEEP}

	#
	# Remove ${TEMPFILE1}
	#
	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi
	
	#
	# Remove the remote file
	#
	${SRC_RSH} "rm ${UNLOADSRC}"

}

#
# Envoke the DST insert into table select from table_ext
#
function start_dst_8XX
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	TEMPFILE1=${ONDD_DIR}/file1.$$
	cat <<-EOF4 > ${TEMPFILE1}
		insert into ${DST_OBJECT}
			select * from ${DST_OBJECT}_ext
		;
	EOF4
	
	#
	# RCP the ${TEMPFILE1} file to ${DST}
	#
	LOADDST=${ONDD_DIR}/load_dst$$.sql
	rcp ${TEMPFILE1} ${DST_HOST}:${LOADDST}

	#
	# Execute the ${DBACCESS}
	#
	${DST_N_RSH} "${DST_ENV};${DBACCESS} -e ${DST_DBMS} ${LOADDST}"

	#
	# Remove ${TEMPFILE1}
	#
	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi
	
	#
	# Remove the remote file
	#
	${DST_RSH} "rm ${LOADDST}"

}

#
# Send the SRC file to the pipe
#
function start_src_file
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	CNT=1
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		if [ ${NUM_PIPES} -eq 1 ]
		then
			FILE1=${SRC_OBJECT}
		else
			FILE1=${SRC_OBJECT}.${CNT}
		fi
		${SRC_RSH} "cat ${FILE1} > ${SRC_OBJECT}.src.${CNT}" &
		CNT=`expr ${CNT} + 1`
	done

	#
	# Sleep
	#
	sleep ${SLEEP}

	return
}

#
# Read from the pipe and send to ${DST}
#
function start_dst_file
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	CNT=1
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		if [ ${NUM_PIPES} -eq 1 ]
		then
			FILE1=${DST_OBJECT}
		else
			FILE1=${DST_OBJECT}.${CNT}
		fi
		${DST_RSH} "cat ${DST_OBJECT}.dst.${CNT} > ${FILE1}" &
		CNT=`expr ${CNT} + 1`
	done

	return
}

#
# Create pipes
#
function create_pipes
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Make all the pipes
	#
	CNT=1
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		case ${SRC_TYPE} in
		"dbms")
			${SRC_RSH} "${SRC_MKNOD} ${ONDD_DIR}/${SRC_OBJECT}.src.${CNT} p" &
			;;
		"file")
			${SRC_RSH} "${SRC_MKNOD} ${SRC_OBJECT}.src.${CNT} p" &
			;;
		*)
			echo "Error: invalid ${SRC_TYPE}"
			exit
			;;
		esac

		case ${DST_TYPE} in
		"dbms")
			${DST_RSH} "${DST_MKNOD} ${ONDD_DIR}/${DST_OBJECT}.dst.${CNT} p" &
			;;
		"file")
			${DST_RSH} "${DST_MKNOD} ${DST_OBJECT}.dst.${CNT} p" &
			;;
		*)
			echo "Error: invalid ${DST_TYPE}"
			exit
			;;
		esac

		CNT=`expr ${CNT} + 1`
	done

	#
	# Wait 
	#
	wait

	#
	# Now check that they are built
	#
	CNT=1
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		case ${SRC_TYPE} in
		"dbms")
			TEMPVAR1=${ONDD_DIR}/${SRC_OBJECT}.src.${CNT}
			;;
		"file")
			TEMPVAR1=${SRC_OBJECT}.src.${CNT}
			;;
		*)
			echo "Error: invalid ${SRC_TYPE}"
			exit
			;;
		esac

		TEMPVAR2=`${SRC_RSH} "file ${TEMPVAR1} " `
		PIPE_CHK=`echo ${TEMPVAR2} | \
				grep -c "cannot open" | \
				awk '{ print $1 }' `
		if [ ${PIPE_CHK} -eq 1 ]
		then
			echo " "
			echo "Pipe ${TEMPVAR1} not created on ${SRC_HOST}"
			echo " "
			exit
		fi

		case ${DST_TYPE} in
		"dbms")
			TEMPVAR1=${ONDD_DIR}/${DST_OBJECT}.dst.${CNT}
			;;
		"file")
			TEMPVAR1=${DST_OBJECT}.dst.${CNT}
			;;
		*)
			echo "Error: invalid ${DST_TYPE}"
			exit
			;;
		esac

		TEMPVAR2=`${DST_RSH} "file ${TEMPVAR1} " `
		PIPE_CHK=`echo ${TEMPVAR2} | \
				grep -c "cannot open" | \
				awk '{ print $1 }' `
		if [ ${PIPE_CHK} -eq 1 ]
		then
			echo " "
			echo "Pipe ${TEMPVAR1} not created on ${DST_HOST}"
			echo " "
			exit
		fi


		CNT=`expr ${CNT} + 1`
	done

}

#
# Remove pipes
#
function remove_pipes
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Remove all pipes
	#

	CNT=1
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		case ${SRC_TYPE} in
		"dbms")
			SRC_PIPE="${ONDD_DIR}/${SRC_OBJECT}.src.${CNT}"
			;;
		"file")
			SRC_PIPE="${SRC_OBJECT}.src.${CNT}"
			;;
		*)
			echo "Error: invalid ${SRC_TYPE}"
			exit
			;;
		esac
		case ${DST_TYPE} in
		"dbms")
			DST_PIPE="${ONDD_DIR}/${DST_OBJECT}.dst.${CNT}"
			;;
		"file")
			DST_PIPE="${DST_OBJECT}.dst.${CNT}"
			;;
		*)
			echo "Error: invalid ${DST_TYPE}"
			exit
			;;
		esac
		CNT=`expr ${CNT} + 1`

		#
		# ${SRC} rm
		#
		TEMPFILE1=${ONDD_DIR}/file.$$
		REMSH1=${ONDD_DIR}/remsh1.src.$$
		cat <<-EOFB > ${TEMPFILE1}
			if [ -p ${SRC_PIPE} ]
			then
				rm ${SRC_PIPE}
			fi
		EOFB
	
		rcp ${TEMPFILE1} ${SRC_HOST}:${REMSH1}
		${SRC_RSH} "chmod 755 ${REMSH1}"
		${SRC_RSH} ${REMSH1}
		${SRC_RSH} "rm ${REMSH1}"

		#
		# ${DST} rm
		#
		TEMPFILE1=${ONDD_DIR}/file.$$
		REMSH1=${ONDD_DIR}/remsh1.src.$$
		cat <<-EOFC > ${TEMPFILE1}
			if [ -p ${DST_PIPE} ]
			then
				rm ${DST_PIPE}
			fi
		EOFC
	
		rcp ${TEMPFILE1} ${DST_HOST}:${REMSH1}
		${DST_RSH} "chmod 755 ${REMSH1}"
		${DST_RSH} ${REMSH1}
		${DST_RSH} "rm ${REMSH1}"

	done

	#
	# Wait for pipe clean up to complete
	#
	wait

	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi
}

#
# Create ondd dir
#
function create_ondd_dir
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Need a local dir id SRC and DST are on other machines
	#
	if [ ! -d ${ONDD_DIR} ]
	then
		mkdir ${ONDD_DIR}
	fi

	TEMPFILE1=${ONDD_DIR}/file.$$
	REMSH1=/tmp/remsh1.src.$$
	cat <<-EOFA > ${TEMPFILE1}
		if [ ! -d ${ONDD_DIR} ]
		then
			mkdir ${ONDD_DIR}
		fi
	EOFA


	#
	# Create ondd dir
	#
	CNT=1
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		rcp ${TEMPFILE1} ${SRC_HOST}:${REMSH1}
		${SRC_RSH} "chmod 755 ${REMSH1}"
		${SRC_RSH} ${REMSH1}
		${SRC_RSH} "rm ${REMSH1}"

		rcp ${TEMPFILE1} ${DST_HOST}:${REMSH1}
		${DST_RSH} "chmod 755 ${REMSH1}"
		${DST_RSH} ${REMSH1}
		${DST_RSH} "rm ${REMSH1}"

		CNT=`expr ${CNT} + 1`
	done

	#
	# Wait for ${ONDD_DIR} to be created
	#
	wait

	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi

}

#
# Setup the DD's
#
function create_dd
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Setup the DD's
	#
	CNT=1
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		case ${SRC_TYPE} in
		"dbms")
			SRCPIPE=${ONDD_DIR}/${SRC_OBJECT}.src.${CNT}
			;;
		"file")
			SRCPIPE=${SRC_OBJECT}.src.${CNT}
			;;
		*)
			echo "Error: invalid ${SRC_TYPE}"
			exit
			;;
		esac
		case ${DST_TYPE} in
		"dbms")
			DSTPIPE=${ONDD_DIR}/${DST_OBJECT}.dst.${CNT}
			;;
		"file")
			DSTPIPE=${DST_OBJECT}.dst.${CNT}
			;;
		*)
			echo "Error: invalid ${DST_TYPE}"
			exit
			;;
		esac
	
		${SRC_RSH} "dd if=${SRCPIPE} | ${SRC_REMOTE_RSH} ${DST_HOST} 'dd of=${DSTPIPE}'" &
	
		CNT=`expr ${CNT} + 1`
	done

	#
	# Sleep
	#
	sleep ${SLEEP}

}

#
# Clean up the DD's
# TODO: Might kill off other DD's
#
function clean_dd
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Clean up the ${SRC} DD's
	#
	TEMPFILE1=${ONDD_DIR}/file.$$
	REMSH1=${ONDD_DIR}/remsh1.src.$$
	${SRC_RSH} ps -aef | \
		egrep "dd of=|dd if=" | \
		grep -v grep | \
		awk '{ print $2 }' | \
		sed -e "s/.*/kill -9 &/" | \
		sed -e "s/^/${SRC_RSH} /" > ${TEMPFILE1}
	
	rcp ${TEMPFILE1} ${SRC_HOST}:${REMSH1}
	${SRC_RSH} "chmod 755 ${REMSH1}"
	${SRC_RSH} ${REMSH1}
	${SRC_RSH} "rm ${REMSH1}"
	
	#
	# Clean up the ${DST} DD's
	#
	TEMPFILE1=${ONDD_DIR}/file.$$
	REMSH1=${ONDD_DIR}/remsh1.dst.$$
	${DST_RSH} ps -aef | \
		egrep "dd of=|dd if=" | \
		grep -v grep | \
		awk '{ print $2 }' | \
		sed -e "s/.*/kill -9 &/" | \
		sed -e "s/^/${DST_RSH} /" > ${TEMPFILE1}
	
	rcp ${TEMPFILE1} ${DST_HOST}:${REMSH1}
	${DST_RSH} "chmod 755 ${REMSH1}"
	${DST_RSH} ${REMSH1}
	${DST_RSH} "rm ${REMSH1}"
	
	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi

}

#
# Clean up the CAT's
# TODO: might kill off other 'cat' processes
#
function clean_cat
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Clean up the ${SRC} DD's
	#
	TEMPFILE1=${ONDD_DIR}/file.$$
	REMSH1=${ONDD_DIR}/remsh1.src.$$
	${SRC_RSH} ps -aef | \
		egrep "cat /tmp" | \
		grep -v grep | \
		awk '{ print $2 }' | \
		sed -e "s/.*/kill -9 &/" | \
		sed -e "s/^/${SRC_RSH} /" > ${TEMPFILE1}
	
	rcp ${TEMPFILE1} ${SRC_HOST}:${REMSH1}
	${SRC_RSH} "chmod 755 ${REMSH1}"
	${SRC_RSH} ${REMSH1}
	${SRC_RSH} "rm ${REMSH1}"
	
	#
	# Clean up the ${DST} DD's
	#
	TEMPFILE1=${ONDD_DIR}/file.$$
	REMSH1=${ONDD_DIR}/remsh1.dst.$$
	${DST_RSH} ps -aef | \
		egrep "cat /tmp" | \
		grep -v grep | \
		awk '{ print $2 }' | \
		sed -e "s/.*/kill -9 &/" | \
		sed -e "s/^/${DST_RSH} /" > ${TEMPFILE1}
	
	rcp ${TEMPFILE1} ${DST_HOST}:${REMSH1}
	${DST_RSH} "chmod 755 ${REMSH1}"
	${DST_RSH} ${REMSH1}
	${DST_RSH} "rm ${REMSH1}"
	
	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi

}

#
# 7.XX: Create SRC job
#
function create_src_7XX
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Build the DEVICE
	#
	CNT=1
	PIPE_TEXT=""
	DEVICE_TEXT=""
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		SRCPIPE=${ONDD_DIR}/${SRC_OBJECT}.src.${CNT}
	

		TEMP1=`cat <<-EOF8 
		INSERT INTO device VALUES
			(
				"${SRC_JOBNAME}_da",	-- name
				"${CNT}",		-- seq
				-- 'FILE',		-- type
				'PIPE',			-- type
				'',			-- file
				0,			-- blocksize
				0,			-- devicesize
				"cat > ${SRCPIPE}",	-- pipecommand
				'N',			-- lockflag
				NULL			-- header
			)
		;

		EOF8
		`

		DEVICE_TEXT="${DEVICE_TEXT} ${TEMP1}"
		CNT=`expr ${CNT} + 1`
	done

	#
	# Build the SPL
	#
	TEMPFILE1=${ONDD_DIR}/file.$$
	cat <<-EOF7 > ${TEMPFILE1}
	drop procedure ${SRC_JOBNAME};
	create procedure ${SRC_JOBNAME}() returning integer;
	define p_formid integer;
	define p_mapid integer;
	define p_projectid integer;
	define p_query integer;

	--
	--  DEVICE
	--
	${DEVICE_TEXT}

	--
	-- Build the PROJECT 
	--
	INSERT INTO PROJECT VALUES 
   		(
			"${SRC_PROJECT}", 
			0,
			TODAY
		)
	;

	let p_projectid = dbinfo("sqlca.sqlerrd1"); 

	--
	-- Build the FORMATS 
	--
	INSERT INTO FORMATS VALUES 
   		(
			0, 
			p_projectid,
			"${SRC_JOBNAME}", 
			"Delimited", 
			"Delimited", 
    			"Sparcstation", 
			"ASCII",
    			0, 
			"", 
			"", 
			"newline", 
			"ASCII", 
			"${SRC_DELIM}", 
			"ASCII", 
			"", 
			"", 
    			"", 
			"", 
			"N"
		)
	;

	let p_formid = dbinfo("sqlca.sqlerrd1"); 

	--
	-- Build the FORMATITEM
	--
	SELECT 
		'666' formid, colno, colname, 
		'1' ftype, '0' f1, 
		'0' f2, '0' f3, '0' f4, '' f5 
	FROM 
		${SRC_DBMS}:syscolumns c, ${SRC_DBMS}:systables t 
	WHERE 
		t.tabname = '${SRC_OBJECT}' 
	AND 
		t.tabid = c.tabid 
	INTO TEMP tmp_ondd;

	UPDATE tmp_ondd SET formid = p_formid;

	INSERT INTO formatitem SELECT * FROM tmp_ondd;

	--
	-- Build the QUERY
	--
	-- let p_text = "${SRC_QUERY}";
	-- let p_text = NULL;
	INSERT INTO query VALUES 
		( 
			0, 			-- formid
			p_projectid,		-- projectid
			'${SRC_QUERYNAME}', 	-- name
			'${SRC_DBMS}', 		-- database
			'${SRC_JOBNAME}_da',	-- array name
			'N',			-- lockflag
			NULL			-- sqlselect
		)
	;

	LET p_query = dbinfo("sqlca.sqlerrd1");  

	--
	-- Build the MAPS
	--
	-- Record: Load
	-- Query: Unload
	INSERT INTO maps VALUES 
		( 
			p_projectid,		-- projectid
			0, 			-- formid
			'${SRC_JOBNAME}_map', 	-- name
			'Query',		-- type
			'${SRC_DBMS}', 		-- dbname
			NULL, 			-- qtable load
			'${SRC_QUERYNAME}',	-- query unload
			p_formid, 		-- formatid
			'N'			-- lockflag
		)
	;

	LET p_mapid = dbinfo("sqlca.sqlerrd1");  

	--
	-- Build the MAPITEM
	--
	SELECT 
		'666' formid, 
		colno, 
		colname, 
		colname fname
	FROM 
		tmp_ondd 
	INTO TEMP tmp_ondd1
	;

	UPDATE tmp_ondd1 SET formid = p_mapid;

	INSERT INTO mapitem SELECT * FROM tmp_ondd1;

	--
	-- Build the SESSION
	--
	INSERT INTO session VALUES 
		( 
			'S', 				-- sessiontype
			"", 				-- automate
			'N', 				-- lockflag
			0, 				-- sessionid
			'${SRC_JOBNAME}', 		-- name
			'', 				-- status
			NULL,				-- server
			'${SRC_JOBNAME}_map', 		-- map
			'${SRC_JOBNAME}_da', 		-- infile
			'${SRC_HOST}',			-- hostname
			'${SRC_DBMS}',			-- dbname
			NULL, 				-- filter
			NULL, 				-- recordfilter
			NULL, 				-- suspense
			'/tmp/${SRC_JOBNAME}.rej',	-- rejectfile
			'/tmp/${SRC_JOBNAME}.log', 	-- logfile
			p_projectid, 			-- projectid
			0, 0, 0, 0, 0, 0, 4, 
			0, 0, 0, 0, 
			130, 				-- runmode
			2, 				-- loadmode
							-- 1:load
							-- 2:unload
			0, 				-- caseconvert
			0, 				-- commitint
			0, 				-- socketport
			0				-- numtapes
		)
	;


	return 0;

	end procedure;

	execute procedure ${SRC_JOBNAME}();

	drop procedure ${SRC_JOBNAME};

	EOF7

	#
	# RCP the ${TEMPFILE1} file to ${SRC}
	#
	REMSQL1=${ONDD_DIR}/cr_src_pload$$.sql
	rcp ${TEMPFILE1} ${SRC_HOST}:${REMSQL1}

	#
	# Execute the ${DBACCESS}
	#
	${SRC_N_RSH} "${SRC_ENV};${DBACCESS} -e ${SRC_PLOADDBMS} ${REMSQL1} "

	#
	# Remove the remote file
	#
	${SRC_RSH} "rm ${REMSQL1}"
	
	SRC_SQL="select * from ${SRC_OBJECT}"
	TEMPFILE1=${ONDD_DIR}/file.$$
	cat <<-EOF9 > ${TEMPFILE1}
	--
	-- The QUERY Table needs a select statement
	-- Since its a TEXT Blob - gotta use unload/load
	--
	unload to "/tmp/u_${SRC_JOBNAME}" 
		select * 
		from query
		where 
			name = "${SRC_QUERYNAME}"
		and
			database = "${SRC_DBMS}"
	;

	delete from query 
		where 
			name = "${SRC_QUERYNAME}"
		and
			database = "${SRC_DBMS}"
	;
	
	!cat /tmp/u_${SRC_JOBNAME}|sed -e "s/||$/|${SRC_SQL}|/">/tmp/l_${SRC_JOBNAME}

	load from "/tmp/l_${SRC_JOBNAME}" 
		insert into query
	;
	!rm /tmp/u_${SRC_JOBNAME} /tmp/l_${SRC_JOBNAME}

	EOF9

	#
	# RCP the ${TEMPFILE1} file to ${SRC}
	#
	REMSQL1=${ONDD_DIR}/cr_src_pload$$.sql
	rcp ${TEMPFILE1} ${SRC_HOST}:${REMSQL1}

	#
	# Execute the ${DBACCESS}
	#
	${SRC_N_RSH} "${SRC_ENV};${DBACCESS} -e ${SRC_PLOADDBMS} ${REMSQL1} "

	#
	# Remove ${TEMPFILE1}
	#
	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi
	
	#
	# Remove the remote file
	#
	${SRC_RSH} "rm ${REMSQL1}"
	
	return

}

#
# Envoke the SRC pload unload
#
function start_src_7XX
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# pload command line
	#
	TEMPFILE1="onpload -p ${SRC_PROJECT} -j ${SRC_JOBNAME} -fu"
	
	#
	# Execute the pload
	#
	${SRC_N_RSH} "${SRC_ENV};export DBONPLOAD=${SRC_PLOADDBMS}; ${TEMPFILE1}" &

	#
	# Sleep - Let the database fill the pipe
	#
	sleep ${SLEEP}

}

#
# 7.XX: Create DST job
#
function create_dst_7XX
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# DST_JOBNAME
	# DST_PLOADDBMS=onpload
	# DST_DELIM
	#

	#
	# Build the DEVICE
	#
	CNT=1
	PIPE_TEXT=""
	DEVICE_TEXT=""
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		DSTPIPE=${ONDD_DIR}/${DST_OBJECT}.dst.${CNT}
	

		TEMP1=`cat <<-EOF8 
		INSERT INTO device VALUES
			(
				"${DST_JOBNAME}_da",	-- name
				"${CNT}",		-- seq
				'PIPE',			-- type
				'',			-- file
				0,			-- blocksize
				0,			-- devicesize
				"cat < ${DSTPIPE}",	-- pipecommand
				'N',			-- lockflag
				NULL			-- header
			)
		;

		EOF8
		`

		CNT=`expr ${CNT} + 1`
		DEVICE_TEXT="${DEVICE_TEXT} ${TEMP1}"
	done

	#
	# Build the SPL
	#
	TEMPFILE1=${ONDD_DIR}/file.$$
	cat <<-EOF7 > ${TEMPFILE1}
	drop procedure ${DST_JOBNAME};
	create procedure ${DST_JOBNAME}() returning integer;
	define p_formid integer;
	define p_mapid integer;
	define p_projectid integer;
	define p_query integer;

	--
	--  DEVICE
	--
	${DEVICE_TEXT}

	--
	-- Build the PROJECT 
	--
	INSERT INTO PROJECT VALUES 
   		(
			"${DST_PROJECT}", 
			0,
			TODAY
		)
	;

	let p_projectid = dbinfo("sqlca.sqlerrd1"); 

	--
	-- Build the FORMATS 
	--
	INSERT INTO FORMATS VALUES 
   		(
			0, 
			p_projectid,
			"${DST_JOBNAME}", 
			"Delimited", 
			"Delimited", 
    			"Sparcstation", 
			"ASCII",
    			0, 
			"", 
			"", 
			"newline", 
			"ASCII", 
			"${DST_DELIM}", 
			"ASCII", 
			"", 
			"", 
    			"", 
			"", 
			"N"
		)
	;

	let p_formid = dbinfo("sqlca.sqlerrd1"); 

	--
	-- Build the FORMATITEM
	--
	SELECT 
		'666' formid, colno, colname, 
		'1' ftype, '0' f1, 
		'0' f2, '0' f3, '0' f4, '' f5 
	FROM 
		${DST_DBMS}:syscolumns c, ${DST_DBMS}:systables t 
	WHERE 
		t.tabname = '${DST_OBJECT}' 
	AND 
		t.tabid = c.tabid 
	INTO TEMP tmp_ondd;

	UPDATE tmp_ondd SET formid = p_formid;

	INSERT INTO formatitem SELECT * FROM tmp_ondd;

	--
	-- Build the MAPS
	--
	-- Record: Load
	-- Query: Unload
	INSERT INTO maps VALUES 
		( 
			p_projectid,		-- projectid
			0, 			-- formid
			'${DST_JOBNAME}_map', 	-- name
			'Record',		-- type
			'${DST_DBMS}', 		-- dbname
			"${DST_OBJECT}",	-- qtable load
			'',			-- query unload
			p_formid, 		-- formatid
			'N'			-- lockflag
		)
	;

	LET p_mapid = dbinfo("sqlca.sqlerrd1");  

	--
	-- Build the MAPITEM
	--
	SELECT 
		'666' formid, 
		colno, 
		colname, 
		colname fname
	FROM 
		tmp_ondd 
	INTO TEMP tmp_ondd1
	;

	UPDATE tmp_ondd1 SET formid = p_mapid;

	INSERT INTO mapitem SELECT * FROM tmp_ondd1;

	--
	-- Build the SESSION
	--
	INSERT INTO session VALUES 
		( 
			'S', 				-- sessiontype
			"", 				-- automate
			'N', 				-- lockflag
			0, 				-- sessionid
			'${DST_JOBNAME}', 		-- name
			'', 				-- status
			NULL,				-- server
			'${DST_JOBNAME}_map', 		-- map
			'${DST_JOBNAME}_da', 		-- infile
			'${DST_HOST}',			-- hostname
			'${DST_DBMS}',			-- dbname
			NULL, 				-- filter
			NULL, 				-- recordfilter
			NULL, 				-- suspense
			'/tmp/${DST_JOBNAME}.rej',	-- rejectfile
			'/tmp/${DST_JOBNAME}.log', 	-- logfile
			p_projectid, 			-- projectid
			0, 0, 0, 0, 0, 0, 4, 
			0, 0, 0, 0, 
			130, 				-- runmode
			1, 				-- loadmode
							-- 1:load
							-- 2:unload
			0, 				-- caseconvert
			0, 				-- commitint
			0, 				-- socketport
			0				-- numtapes
		)
	;


	return 0;

	end procedure;

	execute procedure ${DST_JOBNAME}();

	drop procedure ${DST_JOBNAME};

	EOF7

	#
	# RCP the ${TEMPFILE1} file to ${DST}
	#
	REMSQL1=${ONDD_DIR}/cr_dst_pload$$.sql
	rcp ${TEMPFILE1} ${DST_HOST}:${REMSQL1}

	#
	# Execute the ${DBACCESS}
	#
	${DST_N_RSH} "${DST_ENV};${DBACCESS} -e ${DST_PLOADDBMS} ${REMSQL1} "

	#
	# Remove ${TEMPFILE1}
	#
	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi
	
	#
	# Remove the remote file
	#
	${DST_RSH} "rm ${REMSQL1}"
	
	return

}

#
# Envoke the DST pload load
#
function start_dst_7XX
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# pload command line
	#
	TEMPFILE1="onpload -p ${DST_PROJECT} -j ${DST_JOBNAME} -fl"
	
	#
	# Execute the pload
	#
	${DST_N_RSH} "${DST_ENV};export DBONPLOAD=${DST_PLOADDBMS}; ${TEMPFILE1}"

}

#
# 8.21: Create external SRC tables
#
function create_src_8XX
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi
	#
	# Create the external tables: SRC
	#
	CNT=1
	PIPE_TEXT=""
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		SRCPIPE=${ONDD_DIR}/${SRC_OBJECT}.src.${CNT}
	
		TEMP1='"'pipe:1:${SRCPIPE}'"'
		if [ ${CNT} -eq 1 ] 
		then
			COMMA=""
		else
			COMMA=","
		fi
		PIPE_TEXT="${PIPE_TEXT} ${COMMA} ${TEMP1} "
	
		CNT=`expr ${CNT} + 1`
	done
	
	TEMPFILE1=${ONDD_DIR}/file1.$$
	cat <<-EOF1 > ${TEMPFILE1}
		drop table ${SRC_OBJECT}_ext;
		create external table ${SRC_OBJECT}_ext
		sameas ${SRC_OBJECT}
		using (
			format "delimited",
			datafiles (${PIPE_TEXT}),
			rejectfile "${ONDD_DIR}/${SRC_OBJECT}.src.rej"
		);
	EOF1
	
	#
	# RCP the ${TEMPFILE1} file to ${SRC}
	#
	REMSQL1=${ONDD_DIR}/cr_src_ext$$.sql
	rcp ${TEMPFILE1} ${SRC_HOST}:${REMSQL1}

	#
	# Execute the ${DBACCESS}
	#
	${SRC_N_RSH} "${SRC_ENV};${DBACCESS} -e ${SRC_DBMS} ${REMSQL1}"

	#
	# Remove ${TEMPFILE1}
	#
	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi
	
	#
	# Remove the remote file
	#
	${SRC_RSH} "rm ${REMSQL1}"
	
}

#
# 8.21: Create external DST tables
#
function create_dst_8XX
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Create the external tables: DST
	#
	CNT=1
	PIPE_TEXT=""
	while [ ${CNT} -le ${NUM_PIPES} ]
	do
		DSTPIPE=${ONDD_DIR}/${DST_OBJECT}.dst.${CNT}
	
		TEMP1='"'pipe:1:${DSTPIPE}'"'
		if [ ${CNT} -eq 1 ] 
		then
			COMMA=""
		else
			COMMA=","
		fi
		PIPE_TEXT="${PIPE_TEXT} ${COMMA} ${TEMP1} "
	
		CNT=`expr ${CNT} + 1`
	done
	
	TEMPFILE1=${ONDD_DIR}/file1.$$
	cat <<-EOF2 > ${TEMPFILE1}
		drop table ${DST_OBJECT}_ext;
		create external table ${DST_OBJECT}_ext
		sameas ${DST_OBJECT}
		using (
			format "delimited",
			datafiles (${PIPE_TEXT}),
			rejectfile "${ONDD_DIR}/${DST_OBJECT}.dst.rej"
		);
		EOF2
	
	#
	# RCP the ${TEMPFILE1} file to ${DST}
	#
	REMSQL1=${ONDD_DIR}/cr_dst_ext$$.sql
	rcp ${TEMPFILE1} ${DST_HOST}:${REMSQL1}

	#
	# Execute the ${DBACCESS}
	#
	${DST_N_RSH} "${DST_ENV};${DBACCESS} -e ${DST_DBMS} ${REMSQL1}"
	#
	# Remove ${TEMPFILE1}
	#
	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi
	
	#
	# Remove the remote file
	#
	${DST_RSH} "rm ${REMSQL1}"
}

#
# start ${SRC}: unload to pipe
#
function start_src_SQL
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	TEMPFILE1=${ONDD_DIR}/file1.$$
	cat <<-EOF5 > ${TEMPFILE1}
		unload to "${ONDD_DIR}/${SRC_OBJECT}.src.1"
			select * from ${SRC_OBJECT}
		;
	EOF5
	
	#
	# RCP the ${TEMPFILE1} file to ${SRC}
	#
	UNLOADSRC=${ONDD_DIR}/unload_src$$.sql
	rcp ${TEMPFILE1} ${SRC_HOST}:${UNLOADSRC}

	#
	# Execute the ${DBACCESS}
	#
	${SRC_N_RSH} "${SRC_ENV};${DBACCESS} -e ${SRC_DBMS} ${UNLOADSRC}" &

	#
	# Sleep - Let the database fill the pipe
	#
	sleep ${SLEEP}

	#
	# Remove ${TEMPFILE1}
	#
	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi
	
	#
	# Remove the remote file
	#
	${SRC_RSH} "rm ${UNLOADSRC}"

}

#
# start ${DST}: unload to pipe
#
function start_dst_SQL
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	TEMPFILE1=${ONDD_DIR}/file1.$$
	cat <<-EOF6 > ${TEMPFILE1}
		load from "${ONDD_DIR}/${DST_OBJECT}.dst.1"
			insert into ${DST_OBJECT}
		;
	EOF6
	
	#
	# RCP the ${TEMPFILE1} file to ${DST}
	#
	LOADDST=${ONDD_DIR}/unload_dst$$.sql
	rcp ${TEMPFILE1} ${DST_HOST}:${LOADDST}

	#
	# Execute the ${DBACCESS}
	#
	${DST_N_RSH} "${DST_ENV};${DBACCESS} -e ${DST_DBMS} ${LOADDST}"

	#
	# Remove ${TEMPFILE1}
	#
	if [ -f ${TEMPFILE1} ]
	then
		rm ${TEMPFILE1}
	fi
	
	#
	# Remove the remote file
	#
	${DST_RSH} "rm ${LOADDST}"

}

#
# process_SQL_to_SQL
#
function process_SQL_to_SQL
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Envoke the SRC - unload to pipe
	#
	start_src_SQL
	
	#
	# Envoke the DST - pipe to load
	#
	start_dst_SQL
	
	return

}

#
# process_SQL_to_file
#
function process_SQL_to_file
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Read from the pipe and send to ${DST}
	#
	start_dst_file

	#
	# Envoke the SRC - unload to pipe
	#
	start_src_SQL

	return

}

#
# process_file_to_SQL
#
function process_file_to_SQL
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Send the SRC file to the pipe
	#
	start_src_file
	
	#
	# Envoke the DST - pipe to load
	#
	start_dst_SQL
	
	return

}

#
# process_8XX_to_file
#
function process_8XX_to_file
{
	
	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Read from the pipe and send to ${DST}
	#
	start_dst_file

	#
	# 8.21: Create external SRC tables
	#
	create_src_8XX
	
	#
	# Envoke the SRC insert into table_ext select from table
	#
	start_src_8XX
	
	return
}

#
# process_8XX_to_8XX
#
function process_8XX_to_8XX
{
	
	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# 8.21: Create external SRC tables
	#
	create_src_8XX
	
	#
	# 8.21: Create external DST tables
	#
	create_dst_8XX
	
	#
	# Envoke the SRC insert into table_ext select from table
	#
	start_src_8XX
	
	#
	# Envoke the DST insert into table select from table_ext
	#
	start_dst_8XX
	
	return

}

#
# process_8XX_to_7XX
#
function process_8XX_to_7XX
{


	#
	# 8.21: Create external SRC tables
	#
	create_src_8XX
	
	#
	# Envoke the SRC insert into table_ext select from table
	#
	start_src_8XX
	
	#
	# create the ${DST} punload
	#
	create_dst_7XX

	#
	# Start the ${DST} punload
	#
	start_dst_7XX

	return
}

#
# process_8XX_to_9XX
#
function process_8XX_to_9XX
{


	#
	# 8.21: Create external SRC tables
	#
	create_src_8XX
	
	#
	# Envoke the SRC insert into table_ext select from table
	#
	start_src_8XX
	
	#
	# create the ${DST} punload
	#
	create_dst_7XX

	#
	# Start the ${DST} punload
	#
	start_dst_7XX

	return
}

#
# process_7XX_to_file
#
function process_7XX_to_file
{

	#
	# Read from the pipe and send to ${DST}
	#
	start_dst_file

	#
	# create the ${SRC} punload
	#
	create_src_7XX

	#
	# Start the ${SRC} punload
	#
	start_src_7XX

	return
}

#
# process_7XX_to_8XX
#
function process_7XX_to_8XX
{

	#
	# create the ${SRC} punload
	#
	create_src_7XX

	#
	# Start the ${SRC} punload
	#
	start_src_7XX

	#
	# 8.21: Create external DST tables
	#
	create_dst_8XX
	
	#
	# Envoke the DST insert into table select from table_ext
	#
	start_dst_8XX
	
	return
}

#
# process_7XX_to_7XX
#
function process_7XX_to_7XX
{

	#
	# create the ${SRC} punload
	#
	create_src_7XX

	#
	# Start the ${SRC} punload
	#
	start_src_7XX

	
	#
	# create the ${DST} punload
	#
	create_dst_7XX

	#
	# Start the ${DST} punload
	#
	start_dst_7XX

	return
}

#
#  process_7XX_to_9XX
#
function process_7XX_to_9XX
{


	#
	# create the ${SRC} punload
	#
	create_src_7XX

	#
	# Start the ${SRC} punload
	#
	start_src_7XX

	#
	# create the ${DST} punload
	#
	create_dst_7XX

	#
	# Start the ${DST} punload
	#
	start_dst_7XX

	return
}

#
#  process_9XX_to_file
#
function process_9XX_to_file
{

	#
	# Read from the pipe and send to ${DST}
	#
	start_dst_file

	#
	# create the ${SRC} punload
	#
	create_src_7XX

	#
	# Start the ${SRC} punload
	#
	start_src_7XX

	return
}

#
#  process_9XX_to_8XX
#
function process_9XX_to_8XX
{

	#
	# create the ${SRC} punload
	#
	create_src_7XX

	#
	# Start the ${SRC} punload
	#
	start_src_7XX

	#
	# 8.21: Create external DST tables
	#
	create_dst_8XX
	
	#
	# Envoke the DST insert into table select from table_ext
	#
	start_dst_8XX
	
	return
}

#
#  process_9XX_to_7XX
#
function process_9XX_to_7XX
{

	#
	# create the ${SRC} punload
	#
	create_src_7XX

	#
	# Start the ${SRC} punload
	#
	start_src_7XX

	#
	# create the ${DST} punload
	#
	create_dst_7XX

	#
	# Start the ${DST} punload
	#
	start_dst_7XX

	return
}

#
#  process_9XX_to_9XX
#
function process_9XX_to_9XX
{


	#
	# create the ${SRC} punload
	#
	create_src_7XX

	#
	# Start the ${SRC} punload
	#
	start_src_7XX

	#
	# create the ${DST} punload
	#
	create_dst_7XX

	#
	# Start the ${DST} punload
	#
	start_dst_7XX

	return
}

#
#  process_file_to_file
#
function process_file_to_file
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# Read from the pipe and send to ${DST}
	#
	start_dst_file

	#
	# Send the SRC file to the pipe
	#
	start_src_file
	
	return
}

#
#  process_file_to_8XX
#
function process_file_to_8XX
{

	if [ "${DEBUG}" = "1" ]
	then
		set -x
	fi

	#
	# 8.21: Create external DST tables
	#
	create_dst_8XX
	
	#
	# Send the SRC file to the pipe
	#
	start_src_file
	
	#
	# Envoke the DST insert into table select from table_ext
	#
	start_dst_8XX
	
	return
}

#
#  process_file_to_7XX
#
function process_file_to_7XX
{

	#
	# Send the SRC file to the pipe
	#
	start_src_file

	#
	# create the ${DST} punload
	#
	create_dst_7XX

	#
	# Start the ${DST} punload
	#
	start_dst_7XX

	return
}

#
#  process_file_to_9XX
#
function process_file_to_9XX
{

	#
	# Send the SRC file to the pipe
	#
	start_src_file

	#
	# create the ${DST} punload
	#
	create_dst_7XX

	#
	# Start the ${DST} punload
	#
	start_dst_7XX

	return
}

#
# Usage
#
function usage
{

	LINE1="Usage: ${0} -n num_pipes "
	LINE2="-s {host@dbms:table|host:file} "
	LINE3="-d {host@dbms:table|host:file} "
	LINE4="-e src_env:dst_env "
	LINE5="-u "
	echo ${LINE1} ${LINE2} ${LINE3} ${LINE4} ${LINE5}
	echo " "

	cat <<-EOFE


	#
	# Database to Database: ( HPL )
	#
	./ondd.ksh -n 1 -s atgsun@src:customer -d atgsun@dst:customer
	./ondd.ksh -n 2 -s atgsun@src:customer -d atgsun@dst:customer

	#
	# Database to Database: ( SQL unload/load )
	#
	./ondd.ksh -n 1 -s atgsun@src:customer -d atgsun@dst:customer -u

	Using the '-u' option always transers the data serially
	
	#
	# File to File: ( Serial )
	#
	./ondd.ksh -n 1 -s atgsun:/tmp/src.txt -d atgsun:/tmp/dst.txt
	
	#
	# Database to File 
	#
	./ondd.ksh -n 2 -s atgsun@src:customer -d atgsun:/tmp/dst.txt -e ". $HOME/env.ksh":". $HOME/env.ksh"
	./ondd.ksh -n 1 -s uniblab@stores7:customer -d atgsun:/tmp/dst.txt -e ". /export/home/informix/env.ksh":". $HOME/env.ksh"
	
	#
	# File to Database ( Parallel Streams )
	#
	./ondd.ksh -n 2 -s atgsun:/tmp/src.txt -d atgsun@dst:customer

	Parallel file transfer require the following:
	
	/tmp/src.txt requires two files of the name
		/tmp/src.txt.1
		/tmp/src.txt.2
	

	EOFE

	exit

}

#
# Create pipes, and DD
#
function create_pipes_dd
{

	#
	# Create ondd dir
	#
	echo " "
	echo "Creating a tmp directory"
	echo " "
	create_ondd_dir
	
	#
	# Clean up any CAT's
	# 
	echo " "
	echo "Cleaning up old 'cat' processes"
	echo " "
	clean_cat
	
	#
	# Clean up any DD's
	# 
	echo " "
	echo "Cleaning up old 'dd' processes"
	echo " "
	clean_dd
	
	echo " "
	echo "Cleaning up old pipes"
	echo " "
	#
	# Remove pipes
	#
	remove_pipes
	
	#
	# Create pipes
	#
	echo " "
	echo "Creating new pipes"
	echo " "
	create_pipes
	
	#
	# Create the DD's
	#
	echo " "
	echo "Creating new DD's"
	echo " "
	create_dd

}

#
# Main Loop
# TODO: Login id at ${SRC} and ${DST}
# TODO: RedBrick support
# TODO: Oracle support
# TODO: Sybase support
# TODO: IBM support
# TODO: Microsoft support
#

#
# DEBUG 
#
if [ "${DEBUG}" = "1" ]
then
	set -x
fi

#
# User defined
#
SRC_ENV=". $HOME/.profile"
DST_ENV=". $HOME/.profile"
DBACCESS="dbaccess "

#
# Local variables
#
NUM_PIPES=1
SRC_SQL_UNLOAD=0
DST_SQL_UNLOAD=0
ONDD=ondd
ONDD_DIR=/tmp/ondd
SRC_PROJECT="${ONDD}_src_$$"
DST_PROJECT="${ONDD}_dst_$$"
SLEEP=10

#
# DEBUG Cleanup
#
if [ "${DEBUG}" = "1" ]
then
	rm ${ONDD_DIR}/*
fi

#
# Need args
#
if [ ${#} -eq 0 ]
then
	usage
fi

#
# Process args
#
while getopts ue:n:s:d: ARG
do
	case ${ARG} in
	"e")
		#
		# ${SRC} and ${DST} environment
		#
		TEMP1=${OPTARG}
		SRC_ENV=`echo ${TEMP1} | sed -e "s/:.*//"`
		DST_ENV=`echo ${TEMP1} | sed -e "s/.*://"`
		;;
	"s")
		TEMP1=${OPTARG}
		CNT=`echo ${TEMP1} | grep -c "@" | \
			awk '{ print $1 }' `
		if [ ${CNT} -ne 0 ]
		then
			#
			# DBMS
			#
			SRC_HOST=`echo ${TEMP1} | sed -e "s/@.*//"`
			SRC_DBMS=`echo ${TEMP1} | \
				sed -e "s/.*@//" | \
				sed -e "s/:.*//" `
			SRC_OBJECT=`echo ${TEMP1} | sed -e "s/.*://"`
			SRC_TYPE=dbms
		else
			#
			# File
			#
			SRC_HOST=`echo ${TEMP1} | sed -e "s/:.*//"`
			SRC_OBJECT=`echo ${TEMP1} | sed -e "s/.*://"`
			SRC_DBMS=""
			SRC_TYPE=file
		fi
		;;
	"d")
		TEMP1=${OPTARG}
		CNT=`echo ${TEMP1} | grep -c "@" | \
			awk '{ print $1 }' `
		if [ ${CNT} -ne 0 ]
		then
			#
			# DBMS
			#
			DST_HOST=`echo ${TEMP1} | sed -e "s/@.*//"`
			DST_DBMS=`echo ${TEMP1} | \
				sed -e "s/.*@//" | \
				sed -e "s/:.*//" `
			DST_OBJECT=`echo ${TEMP1} | sed -e "s/.*://"`
			DST_TYPE=dbms
		else
			#
			# File
			#
			DST_HOST=`echo ${TEMP1} | sed -e "s/:.*//"`
			DST_OBJECT=`echo ${TEMP1} | sed -e "s/.*://"`
			DST_DBMS=""
			DST_TYPE=file
		fi
		;;
	"n")
		NUM_PIPES=${OPTARG}
		;;
	"u")
		SRC_SQL_UNLOAD=1
		DST_SQL_UNLOAD=1
		NUM_PIPES=1
		;;
	"?")
		usage
		;;
	esac
done

#
# Get the right ${RSH}
#
OS_TYPE=`uname `
case ${OS_TYPE} in
"SunOS")
	BASE_RSH=" rsh "
	;;
"AIX")
	BASE_RSH=" rsh "
	;;
"HP-UX")
	BASE_RSH=" remsh "
	;;
*)
	echo " "
	echo "${OS_TYPE} not supported, yet."
	echo " "
	exit
	;;
esac

case ${OS_TYPE} in
"SunOS")
	SRC_RSH=" ${BASE_RSH} ${SRC_HOST} "
	SRC_N_RSH=" ${BASE_RSH} -n ${SRC_HOST} "
	;;
"AIX")
	SRC_RSH=" ${BASE_RSH} ${SRC_HOST} "
	SRC_N_RSH=" ${BASE_RSH} -n ${SRC_HOST} "
	;;
"HP-UX")
	SRC_RSH=" ${BASE_RSH} ${SRC_HOST} "
	SRC_N_RSH=" ${BASE_RSH} ${SRC_HOST} -n "
	;;
*)
	echo " "
	echo "${OS_TYPE} not supported, yet."
	echo " "
	exit
	;;
esac

case ${OS_TYPE} in
"SunOS")
	DST_RSH=" ${BASE_RSH} ${DST_HOST} "
	DST_N_RSH=" ${BASE_RSH} -n ${DST_HOST} "
	;;
"AIX")
	DST_RSH=" ${BASE_RSH} ${DST_HOST} "
	DST_N_RSH=" ${BASE_RSH} -n ${DST_HOST} "
	;;
"HP-UX")
	DST_RSH=" ${BASE_RSH} ${DST_HOST} "
	DST_N_RSH=" ${BASE_RSH} ${DST_HOST} -n "
	;;
*)
	echo " "
	echo "${OS_TYPE} not supported, yet."
	echo " "
	exit
	;;
esac

#
# Check that we have permissions on ${SRC} and ${DST}
#
SRC_CHK=`${SRC_RSH} "echo 1" `
if [ "${SRC_CHK}" -ne "1" ]
then
	echo " "
	echo "Check ${SRC_RSH} permissions on ${SRC_HOST}"
	echo " "
	exit
fi

DST_CHK=`${DST_RSH} "echo 1" `
if [ "${DST_CHK}" -ne "1" ]
then
	echo " "
	echo "Check ${DST_RSH} permissions on ${DST_HOST}"
	echo " "
	exit
fi

#
# Get the ${SRC} ${RSH}
#
OS_TYPE=`${BASE_RSH} ${SRC_HOST} uname `
case ${OS_TYPE} in
"SunOS")
	SRC_REMOTE_RSH=" rsh "
	SRC_MKNOD=/usr/sbin/mknod
	;;
"AIX")
	SRC_REMOTE_RSH=" rsh "
	SRC_MKNOD=/usr/sbin/mknod
	;;
"HP-UX")
	SRC_REMOTE_RSH=" remsh "
	SRC_MKNOD=/sbin/mknod
	;;
*)
	echo " "
	echo "${OS_TYPE} not supported, yet."
	echo " "
	exit
	;;
esac

#
# Get the ${DST} ${RSH}
#
OS_TYPE=`${BASE_RSH} ${DST_HOST} uname `
case ${OS_TYPE} in
"SunOS")
	DST_REMOTE_RSH=" rsh "
	DST_MKNOD=/usr/sbin/mknod
	;;
"AIX")
	DST_REMOTE_RSH=" rsh "
	DST_MKNOD=/usr/sbin/mknod
	;;
"HP-UX")
	DST_REMOTE_RSH=" remsh "
	DST_MKNOD=/sbin/mknod
	;;
*)
	echo " "
	echo "${OS_TYPE} not supported, yet."
	echo " "
	exit
	;;
esac

#
# Check that we have permissions 
# to ${RSH} from ${SRC} to ${DST}
#
SRC_CHK=`${SRC_RSH} "${SRC_REMOTE_RSH} ${DST_HOST} 'echo 1' " `
if [ "${SRC_CHK}" -ne "1" ]
then
	echo " "
	echo "Check that the ${SRC_HOST} can rsh to ${DST_HOST}"
	echo " "
	exit
fi

#
# Check that ${SRC_ENV} and ${DST_ENV} exist
#
TEMPVAR1=`${SRC_RSH} "file ${SRC_ENV} " `
ENV_CHK=`echo ${TEMPVAR1} | \
		grep -c "cannot open" | \
		awk '{ print $1 }' `
if [ ${ENV_CHK} -eq 1 ]
then
	echo " "
	echo "Check that ${SRC_ENV} exists on ${SRC_HOST}"
	echo " "
	exit
fi

TEMPVAR1=`${DST_RSH} "file ${DST_ENV} " `
ENV_CHK=`echo ${TEMPVAR1} | \
		grep -c "cannot open" | \
		awk '{ print $1 }' `
if [ ${ENV_CHK} -eq 1 ]
then
	echo " "
	echo "Check that ${DST_ENV} exists on ${DST_HOST}"
	echo " "
	exit
fi

#
# Get the ${SRC} database versions
#
case ${SRC_TYPE} in
"dbms")
	TEMPVAR1=`${SRC_N_RSH} "${SRC_ENV} ; dbaccess -V"`
	SRC_VERS=`echo ${TEMPVAR1} | \
		grep "Version" | \
		sed -e "s/.*Version //" | \
		sed -e "s/.Software.*//" | \
		sed -e "s/\..*//" `
	if [ ${SRC_VERS} -lt 7 ]
	then
		SRC_SQL_UNLOAD=1
		NUM_PIPES=1
	fi
	;;
"file")
	SRC_SQL_UNLOAD=0
	;;
*)
	echo "Error: invalid SRC type ${SRC_TYPE}"
	exit
esac

#
# Get the ${DST} database versions
#
case ${DST_TYPE} in
"dbms")
	TEMPVAR1=`${DST_N_RSH} "${DST_ENV} ; dbaccess -V"`
	DST_VERS=`echo ${TEMPVAR1} | \
		grep "Version" | \
		sed -e "s/.*Version //" | \
		sed -e "s/.Software.*//" | \
		sed -e "s/\..*//" `
	if [ ${DST_VERS} -lt 7 ]
	then
		DST_SQL_UNLOAD=1
		NUM_PIPES=1
	fi
	;;
"file")
	DST_SQL_UNLOAD=0
	;;
*)
	echo "Error: invalid DST type ${DST_TYPE}"
	exit
esac


#
# Process: ${SRC} to ${DST}
#
PROCESSIDX=""
case ${SRC_TYPE} in
"dbms")
	if [ ${SRC_SQL_UNLOAD} -eq 1 ]
	then
		PROCESSIDX=S
		NUM_PIPES=1
	else
		PROCESSIDX=${SRC_VERS}
	fi
	;;
"file")
	PROCESSIDX="F"
	;;
*)
	usage
	exit
	;;
esac

case ${DST_TYPE} in
"dbms")
	if [ ${DST_SQL_UNLOAD} -eq 1 ]
	then
		PROCESSIDX=${PROCESSIDX}S
		NUM_PIPES=1
	else
		PROCESSIDX=${PROCESSIDX}${DST_VERS}
	fi
	;;
"file")
	PROCESSIDX=${PROCESSIDX}"F"
	;;
*)
	usage
	exit
	;;
esac

#
# ${SRC} Variables used for pload
#
SRC_PLOADDBMS=onpload_src_$$
SRC_JOBNAME=${ONDD}_src_$$
SRC_DELIM="|"
SRC_QUERY="SELECT * FROM ${SRC_OBJECT}"
SRC_QUERYNAME=${ONDD}_sq_$$

#
# ${DST} Variables used for pload
#
DST_PLOADDBMS=onpload_dst_$$
DST_JOBNAME=${ONDD}_dst_$$
DST_DELIM="|"
DST_QUERY="SELECT * FROM ${DST_OBJECT}"
DST_QUERYNAME=${ONDD}_dq_$$

#
# Create ${SRC} pload database - if needed
#
case ${SRC_VERS} in
"7"|"9")
	create_src_pload
	;;
esac

#
# Create ${DST} pload database - if needed
#
case ${DST_VERS} in
"7"|"9")
	create_dst_pload
	;;
esac

#
# Call the required function
#
case ${PROCESSIDX} in
"SS")	
	create_pipes_dd
	process_SQL_to_SQL
	;;
"SF")
	create_pipes_dd
	process_SQL_to_file
	;;
"FS")
	create_pipes_dd
	process_file_to_SQL
	;;
"8F")
	create_pipes_dd
	process_8XX_to_file
	;;
"88")
	create_pipes_dd
	process_8XX_to_8XX
	;;
"87")	
	create_pipes_dd
	process_8XX_to_7XX
	;;
"89")	
	create_pipes_dd
	process_8XX_to_9XX
	;;
"7F")
	create_pipes_dd
	process_7XX_to_file
	;;
"78")	
	create_pipes_dd
	process_7XX_to_8XX
	;;
"77")	
	create_pipes_dd
	process_7XX_to_7XX
	;;
"79")	
	create_pipes_dd
	process_7XX_to_9XX
	;;
"9F")	
	create_pipes_dd
	process_9XX_to_file
	;;
"98")	
	create_pipes_dd
	process_9XX_to_8XX
	;;
"97")	
	create_pipes_dd
	process_9XX_to_7XX
	;;
"99")	
	create_pipes_dd
	process_9XX_to_9XX
	;;
"FF")
	create_pipes_dd
	process_file_to_file
	;;
"F8")
	create_pipes_dd
	process_file_to_8XX
	;;
"F7")	
	create_pipes_dd
	process_file_to_7XX
	;;
"F9")	
	tbd
	create_pipes_dd
	process_file_to_9XX
	;;
*)
	echo " "
	echo "Error: Don't understand versions: ${SRC_VERS} ${DST_VERS}"
	echo " " 
	exit
esac

#
# Wait for the DD's to complete the data copy
#
wait

#
# Remove all pipes
#
remove_pipes

#
# Remove ${SRC} pload database - if needed
#
case ${SRC_VERS} in
"7"|"9")
	remove_src_pload
	;;
esac

#
# Remove ${DST} pload database - if needed
#
case ${DST_VERS} in
"7"|"9")
	remove_dst_pload
	;;
esac
#
# Exit
#
exit
