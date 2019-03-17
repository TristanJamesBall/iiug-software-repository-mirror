static char rcs_header[] = "$Header: dblib.ec,v 1.16.1.1 2000/07/13 17:00:01 eherber Exp $";

/*
==============================================================================
$Header: dblib.ec,v 1.16.1.1 2000/07/13 17:00:01 eherber Exp $

$Revision: 1.16.1.1 $

$Author: eherber $

$Date: 2000/07/13 17:00:01 $

$Log:	dblib.ec,v $
Revision 1.16.1.1  2000/07/13  17:00:01  17:00:01  eherber (Eric Herber)
1) Function "unload_dbaccess()" added for table "ss_part"

Revision 1.16  2000/07/13  14:04:49  14:04:49  eherber (Eric Herber)
1) Print year as 4 digits in function "print_info()"

Revision 1.15  98/08/20  17:12:19  17:12:19  eherber (Eric Herber)
1) Function "print_debug() added
2) blob.loc_mflags=0 set

Revision 1.14  98/08/06  16:30:52  16:30:52  eherber (Eric Herber)
1) display year as four digits
several minor enhancements/bugfixes

Revision 1.13  97/05/26  14:04:23  14:04:23  eherber (Eric Herber)
1) minor changes in function dberror()

Revision 1.12  97/03/04  08:17:15  08:17:15  eherber (Eric Herber)
1) global variables (modul, function, sql_err, isam_err) added
   will be filled in function show_db_error(), before call to
   clean_up() function (function pointer)

Revision 1.11  97/02/19  15:48:28  15:48:28  eherber (Eric Herber)
1) support for blob data types added in function "unload"

Revision 1.10  97/01/31  10:54:46  10:54:46  eherber (Eric Herber)
1) bugfix for do_dbschema(), remove trailing slash ("/")

Revision 1.9  97/01/31  09:51:20  09:51:20  eherber (Eric Herber)
1) functions do_dbschema() and do_gzip() added

Revision 1.8  97/01/31  09:02:10  09:02:10  eherber (Eric Herber)
1) bugfix for union-clause, else-part was wrong

Revision 1.7  97/01/30  20:37:08  20:37:08  eherber (Eric Herber)
1) do final count(*) check only if statement does not contain union-clause

Revision 1.6  97/01/29  09:19:48  09:19:48  eherber (Eric Herber)
1) if strlen(data) == 0, we must copy a blank to the string, otherwise
   we will not be able to load the data back into a not null char column

Revision 1.5  97/01/28  15:19:30  15:19:30  eherber (Eric Herber)
1) in function dberror() call to clean_up (function pointer "pf) added

Revision 1.4  97/01/23  10:17:46  10:17:46  eherber (Eric Herber)
1) local variable hsqlstmt added in function unload()

Revision 1.3  97/01/21  09:25:22  09:25:22  eherber (Eric Herber)
1) bufixes in function unload()
   -> select count(*) according from-clause of select
   -> define UNLOAD_OK added
2) ansi function declaration added

Revision 1.2  96/12/23  14:58:54  14:58:54  eherber (Eric Herber)
parameter *ptr_count added in function unload()
-> returns number of rows unloaded back to calling function

Revision 1.1  96/12/18  09:49:49  09:49:49  eherber (Eric Herber)
Initial revision

Revision 1.1  96/12/13  11:23:03  11:23:03  eherber (Eric Herber)
Initial revision


==============================================================================
*/

EXEC SQL include dblib.h;

extern char progname[100];

/* -------------------------------------------------------------------------- */

/* 
	unload table to ascii file 
	with dbaccess (only for "asn:ss_part")
*/
int unload_dbaccess(p_sqlstmt, p_tabname, filename, ds_info, ptr_count) 
	EXEC SQL begin declare section;
		parameter char *p_sqlstmt;  /* sql statement that serves as unload criteria */
		parameter char *p_tabname;  /* tabname to unload */
	EXEC SQL end declare section;
	char *filename;                /* unload file name */
	int  ds_info;                  /* number of rows before info message */
	int  *ptr_count;               /* number of rows unloaded */
{
	EXEC SQL begin declare section;
		int   v_count=0;
		char  hsqlstmt[MAX_STRING];    /* sql statement text */
	EXEC SQL end declare section;

	char cmd[MAX_STRING];  /* command string */
	int rc=0;             /* returncode */
	char *pc;


	/*
		construct dbaccess-command
	*/
	sprintf(cmd, "echo \"set isolation to dirty read;unload to '%s' %s\" | dbaccess -e asn",
					 filename, p_sqlstmt);

	/*
		execute dbaccess-command and check returncode
	*/
	if((rc = system(cmd)) != 0)
	{
		return (COUNT_DIFFER);
	}

	/*
		count number of rows
	*/
	print_info("doing final count(*) check...");
	strcpy(hsqlstmt, "select count(*) ");
	if ((pc = strstr(p_sqlstmt, "from")) != NULL)
		strcat(hsqlstmt, pc);
		
	EXEC SQL prepare p_count from :hsqlstmt;
	dberror(hsqlstmt);

	EXEC SQL execute p_count into :v_count;
	dberror("execute p_count");

	*ptr_count = v_count;  /* assign pointer */

	return (UNLOAD_OK);

}

/* -------------------------------------------------------------------------- */

/* unload table to ascii file */
int unload(p_sqlstmt, p_tabname, filename, ds_info, ptr_count) 
	EXEC SQL begin declare section;
		parameter char *p_sqlstmt;  /* sql statement that serves as unload criteria */
		parameter char *p_tabname;  /* tabname to unload */
	EXEC SQL end declare section;
	char *filename;              /* unload file name */
	int  ds_info;                /* number of rows before info message */
	int  *ptr_count;             /* number of rows unloaded */
{
	EXEC SQL begin declare section;
		int   count=0;	
		int   idx;
		int   type;
		int   length;
		int   indicator;
		int   v_max_collen=MAX_CHAR_WIDTH;
		int   v_max_blob;
		int   v_count=0;
		char  name[19];
		char  *data;
		char  *hdata;
		char  *blob_buf;
		char  hsqlstmt[MAX_STRING];    /* sql statement text */
		loc_t blob_data;
	EXEC SQL end declare section;

	int h_count=0;
	int last_pos=0;
	int anz_ds=0;
	int i=0;
	int size=0;
	int ret=0;
	FILE *fp;
	char *pc;

	/* setting the fetch buffer size */
	FetBufSize=30000;

	/* prepare sql statement */
	EXEC SQL prepare p_unl from :p_sqlstmt;
	if (SQLCODE == TABLE_NOT_EXISTS)
	{
		sprintf(msg, "WARNING: table \"%s\" does not exist...", p_tabname);
		print_info(msg);
		return (TABLE_NOT_EXISTS);	
	}
	dberror(p_sqlstmt);

	if ((fp = fopen(filename, "w")) == NULL)
	{
		sprintf(msg, "Error [%d] while opening file [%s] ", errno, filename);
		print_info(msg);
		return (FILE_NOT_OPEN);
	}

	/* determine max collength for char columns */
	EXEC SQL select max(collength)
		into :v_max_collen
		from  syscolumns sc, systables st
		where sc.tabid   = st.tabid
		and   st.tabname = :p_tabname
		and   sc.coltype = 0;
	dberror("select max(collength)");

	if ((SQLCODE == SQLNOTFOUND) || (v_max_collen < MAX_CHAR_WIDTH)) 
		v_max_collen=MAX_CHAR_WIDTH;

	if ((data = (char *) malloc(v_max_collen+1)) == NULL)
	{
		sprintf(msg, "malloc error [%d]...", errno);
		return(errno);  /* ENOMEM */
	}

	if ((hdata = (char *) malloc(v_max_collen+1)) == NULL)
	{
		sprintf(msg, "malloc error [%d]...", errno);
		return(errno);  /* ENOMEM */
	}

	v_max_blob = v_max_collen;
	if ((blob_buf = (char *) malloc(v_max_blob+1)) == NULL)
	{
		sprintf(msg, "malloc error [%d]...", errno);
		return(errno);  /* ENOMEM */
	}
	
	
	/* declare the cursor */
	EXEC SQL declare c_unl cursor for p_unl;
	dberror("declare c_unl");

	/* allocate descriptor for select */
	EXEC SQL allocate descriptor "desc_unl" with max MAX_COLS;
	dberror("allocate descriptor \"desc_unl\"");

	/* describe this statement to get column information */
	EXEC SQL describe p_unl using sql descriptor "desc_unl";
	dberror("describe p_unl");

	/* get descriptor count field */
	EXEC SQL get descriptor "desc_unl" :count=count;
	dberror("get descriptor \"desc_unl\"");

	EXEC SQL open c_unl;
	dberror("open c_unl");

	for (idx=1; idx <= count; idx++)
	{
		/* search for blob data types */
		EXEC SQL get descriptor "desc_unl" value :idx
			:type      = type;
		dberror("get descriptor \"desc_unl\"");

		/*
			if blob data type is detected
			-> set locator struct elements for locating blob in memory
				by the esql/c library
			-> set descriptor data pointer to this locator struct 
		*/	
		if ((type == SQLTEXT) || (type == SQLBYTES))
		{
			blob_data.loc_loctype = LOCMEMORY;
			blob_data.loc_bufsize = -1;
			blob_data.loc_oflags  = 0;
			blob_data.loc_mflags  = 0;
			EXEC SQL set descriptor "desc_unl" value :idx
				data = :blob_data;
		}
	}

	for (;;)
	{
		EXEC SQL fetch c_unl using sql descriptor "desc_unl";
		dberror("fetch c_unl");
		if (SQLCODE == SQLNOTFOUND)
			break;

		for (idx=1; idx <= count; idx++)
		{
			EXEC SQL get descriptor "desc_unl" value :idx
				:type      = type;
			dberror("get descriptor \"desc_unl\"");

			/* get individual column information */
			if ((type == SQLBYTES) || (type == SQLTEXT))
			{
				EXEC SQL get descriptor "desc_unl" value :idx
					:indicator = indicator,
					:length    = length,
					:blob_data = data;
			}
			else
			{
				EXEC SQL get descriptor "desc_unl" value :idx
					:indicator = indicator,
					:hdata      = data;
			}
			dberror("get descriptor \"desc_unl\"");

			/* is this a null value ? */
			if (indicator == -1)
			{
				strcpy(data, "");
				ret = fprintf(fp, "%s|", data);
			}
			else
			{
				/* if this is a blob */
				if ((type == SQLBYTES) || (type == SQLTEXT))
				{
					size = blob_data.loc_size+1;
					if (size > v_max_blob)
					{
						if ((blob_buf = realloc(blob_buf, size)) == NULL)
						{
							sprintf(msg, "ERROR: errno [%d] during realloc(%d) in "
											 "dblib.unload() !", errno, size);
							print_info(msg);
							return (errno);
						}
						v_max_blob = size;
					}
					pc = blob_data.loc_buffer;
					pc[size-1] = 0;
					ret = fprintf(fp, "%s|", pc);
				}
				else  /* no blob */
				{
					ldchar(hdata, stleng(hdata), data);
					if (strlen(data) == 0)
						strcpy(data, " ");
					ret = fprintf(fp, "%s|", data);
				}
			}

			if (ret < 0)
			{
				sprintf(msg, "ERROR: errno [%d] during write of \"%s\"", 
								 errno, filename);
				print_info(msg);
				return(errno);
			}

		}
		fprintf(fp, "\n");

		anz_ds++;
		h_count++;

		if (h_count >= ds_info)
		{
			sprintf(msg, "[%d] rows unloaded so far...", anz_ds);
			print_info(msg);
			h_count=0;
		}

	}

	EXEC SQL close c_unl;
	dberror("close c_unl");

	/* close the unload file */
	fclose(fp);

	EXEC SQL free p_unl;
	dberror("free p_unl");
	EXEC SQL free c_unl;
	dberror("free c_unl");

	free(data);
	free(hdata);
	free(blob_buf);

	EXEC SQL deallocate descriptor "desc_unl";
	dberror("deallocate descriptor p_unl");

	sprintf(msg, "[%d] rows unloaded into file \"%s\"", anz_ds, filename);
	print_info(msg);

	/* 
		do the final count(*) check only if statement
		does not contain a union clause
	*/
	if (
			(strstr(p_sqlstmt, "union") == NULL) && 
			(strstr(p_sqlstmt, "UNION") == NULL)
		)
	{
	
		print_info("doing final count(*) check...");
		strcpy(hsqlstmt, "select count(*) ");
		if ((pc = strstr(p_sqlstmt, "from")) != NULL)
			strcat(hsqlstmt, pc);
		
		EXEC SQL prepare p_count from :hsqlstmt;
		dberror(hsqlstmt);

		EXEC SQL execute p_count into :v_count;
		dberror("execute p_count");

		/* is there a difference ? */
		if (anz_ds != v_count)
		{
			sprintf(msg, "ERROR: [%d] rows unloaded / [%d] count(*) differs...",
						 	 anz_ds, v_count);
			print_info(msg);
			return (COUNT_DIFFER);
		}
	}
	else
		print_info("union clause detected, no final count(*) check...");

	/* 
		set pointer to # of rows unloaded 
		value will be used in calling function
	*/
	*ptr_count = anz_ds;  

	return (UNLOAD_OK);

}

/* -------------------------------------------------------------------------- */

/* generate sql-schema file for given table */
int do_dbschema(pathname, dbname, tabname)
	char *pathname;
	char *dbname;
	char *tabname;
{
	char syscmd[200];
	char h_pathname[200];
	int  sys_ret=0;
	int  len=0;

	/* copy string into help variable */
	strcpy(h_pathname, pathname);

	/* remove trailing slash ("/") */
	len = strlen(h_pathname)-1;
	if (h_pathname[len] == '/')
		h_pathname[len] = 0;

	/*
	sprintf(syscmd, "dbschema -d %s -t %s -ss %s/%s.sql > /dev/null 2>&1", 
						 dbname, tabname, h_pathname, tabname);
	*/

	sprintf(syscmd, "dbschema -d %s -t %s -ss > %s/%s.sql 2>&1", 
						 dbname, tabname, h_pathname, tabname);
			
	sys_ret = system(syscmd);

	if (sys_ret != 0)
		return (FALSE);

	return (TRUE);

}

/* -------------------------------------------------------------------------- */


/* zip specified file */
int do_gzip(p_filename)
	char *p_filename;  /* full pathname of file */
{
	char syscmd[200];
	int  sys_ret=0;

	sprintf(syscmd, "gzip -f %s 2> /dev/null", p_filename);
	if ((sys_ret = system(syscmd)) != 0)
	{
		sprintf(syscmd, "/usr/contrib/bin/gzip -f %s", p_filename);
		if ((sys_ret = system(syscmd)) != 0)
			return (FALSE);
	}

	return (TRUE);

}

/* -------------------------------------------------------------------------- */

void start_info(void)
{
	char v_hostname[100];

	/* get the hostname of this machine */
	if (gethostname(v_hostname, 100) != 0)
		strcpy(v_hostname, "unknown host");

	/* print status message */
	get_time();  /* get time and date */
	fprintf(stdout, "\n%s\n", STRICH);
	fprintf(stdout, "Time.....: %02d.%02d.%04d - %02d:%02d\n"
	                "Action...: [\"%s\" started on host \"%s\"]\n",
	                s_tm->tm_mday, (s_tm->tm_mon+1), 
	                s_tm->tm_year, s_tm->tm_hour, s_tm->tm_min, 
						 progname, v_hostname);
	fprintf(stdout, "%s\n\n", STRICH);
	fflush(stdout);
}

/* -------------------------------------------------------------------------- */

void finish_info(void)
{

	/* print status message */
	get_time();  /* get time and date */
	fprintf(stdout, "\n%s\n", STRICH);
	fprintf(stdout, "Time.....: %02d.%02d.%04d - %02d:%02d\n"
	                "Action...: [\"%s\" finished]\n",
	                s_tm->tm_mday, (s_tm->tm_mon+1), 
	                s_tm->tm_year, s_tm->tm_hour, s_tm->tm_min, progname);
	fprintf(stdout, "%s\n\n", STRICH);
	fflush(stdout);

}

/* -------------------------------------------------------------------------- */

/* get time and date */
void get_time(void)
{

   time(&tloc);
   s_tm = localtime(&tloc);
	s_tm->tm_year+=1900;

}
/* -------------------------------------------------------------------------- */

/* 
	print formatted status message 
*/
void print_info(v_txt)
   char *v_txt;
{

   get_time();
   fprintf(stdout, "[%04d-%02d-%02d %02d:%02d:%02d]  < %s >\n",
			  (s_tm->tm_year), (s_tm->tm_mon+1), s_tm->tm_mday,
           s_tm->tm_hour, s_tm->tm_min, s_tm->tm_sec, v_txt);
	fflush(stdout);

}

/* -------------------------------------------------------------------------- */

void my_sighandler(v_signal)
	int v_signal;
{
	print_info("SIGNAL received");
	EXEC SQL disconnect all;
	finish_info();
	exit(1);

}

/* -------------------------------------------------------------------------- */

/*
	show debug information on stderr
*/
void print_debug(int section_flag, char *debug_msg)
{

	if (!debug_on)
		return;

	if ((section_flag == 1) || (section_flag == 3))
		fprintf(stderr, "\n<Begin DEBUG Information>\n");

	fprintf(stderr, "%s\n", debug_msg);

	if ((section_flag == 2) || (section_flag == 3))
		fprintf(stderr, "<End DEBUG Information>\n\n");

}

/* -------------------------------------------------------------------------- */

/* error handler function for database errors */
int show_dberror(file, line, fktname)
	char *file;
	int  line;
	char *fktname;
{
	char errmsg[400];
	static int v_calls=0;

	/* has an error occured ? */
	if (SQLCODE != 0 && SQLCODE != 100)
	{

		if (v_calls == 0)
		{
			get_time(); 

			fprintf(stderr, "\n%s", STRICH);

			/* print error status message */
			fprintf(stderr, "\nDATABASE ERROR occured !\n\n");
  	 	fprintf(stderr, "Time..........: %02d.%02d.%04d - %02d:%02d\n",
							    s_tm->tm_mday, (s_tm->tm_mon+1),
				             s_tm->tm_year, s_tm->tm_hour, s_tm->tm_min);
			fprintf(stderr, "File..........: %s\n", file);
			fprintf(stderr, "Line..........: %d\n", line);
			fprintf(stderr, "Function......: %s\n", fktname);
			rgetmsg((short) sqlca.sqlcode, errmsg, sizeof(errmsg));
			fprintf(stderr, "SQL-Error......:[%d] ",  sqlca.sqlcode);
			fprintf(stderr, errmsg, sqlca.sqlerrm);

			/* print additional isam error message */
			if (sqlca.sqlerrd[1] != 0)
			{
				rgetmsg((short) sqlca.sqlerrd[1], errmsg, sizeof(errmsg));
				fprintf(stderr, "\nISAM-Error....: [%d] %s\n", 
									 sqlca.sqlerrd[1], errmsg);
			}

			fprintf(stderr, "%s\n", STRICH);

		}

		/*
			save certain values
			modul    -> modul filename
			function -> function where a db error occured
			line     -> source code line inside the function
			sql_err  -> sql error number
			isam_err -> isam error number
		*/
		strcpy(modul, file);
		strcpy(function, fktname);
		lineno    = line;
		sql_err   = sqlca.sqlcode;
		isam_err  = sqlca.sqlerrd[1];


		/* 
			rollback current transaction 
		*/
		EXEC SQL rollback work;

		/*
			call clean up function
		*/
		if (++v_calls == 1)
			pf();

		/* 
			disconnect and print finish message 
		*/
		EXEC SQL disconnect all;
		finish_info();

		exit(1);

	}
}

/* -------------------------------------------------------------------------- */
