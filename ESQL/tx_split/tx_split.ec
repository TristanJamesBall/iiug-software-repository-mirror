static char rcs_header[] = "$Header: /home/eherber/Source/Esql.Local/Tx_Split/RCS/tx_split.ec,v 1.7 2002/01/24 22:52:21 eherber Exp $";

/*
==============================================================================

********************************************************************************
COPYRIGHT NOTICE                                            
********************************************************************************
tx_split - http://www.herber-consulting.de
Copyright 2002 IT-Consulting Herber  All Rights Reserved.  

tx_split may be used and modified free of charge by anyone so long as
this copyright notice remain intact.  By using this
code you agree to indemnify IT-Consulting Herber from any liability that
might arise from it's use. 

Selling the code for this program without prior written consent is 
expressly forbidden.  In other words, please ask first before you try and
make money off of my program.

Obtain permission before redistributing this software over the Internet or 
in any other medium.  In all cases copyright and header must remain intact.

********************************************************************************

$Header: /home/eherber/Source/Esql.Local/Tx_Split/RCS/tx_split.ec,v 1.7 2002/01/24 22:52:21 eherber Exp $

$Revision: 1.7 $

$Author: eherber $

$Date: 2002/01/24 22:52:21 $

$Log: tx_split.ec,v $
Revision 1.7  2002/01/24 22:52:21  eherber
1) Copyright added

Revision 1.6  2000/10/19 09:10:22  eherber
1) Several additinal SQL-Statements are now allowed
   (SET ISOLATION, SET EXPLAIN ON, CREATE TEMP TABLE....)
ToDo: Print all allowed SQL-Statements in Help-Message

Revision 1.5  2000/09/06 12:08:13  eherber
1) tx_split is now able run against databases which
   have no transaction-logging
2) sql-statements "set constraints/objects enabled/disabled"
   are now allowed
3) Environment variable for debugging modified from TX_SPLIT_DEBUG
   to DEBUG_TX_SPLIT

Revision 1.4  99/05/04  18:31:58  18:31:58  eherber (Eric Herber)
1) Option "-w" added for "begin work without replication"

Revision 1.3  98/11/26  11:59:11  11:59:11  eherber (Eric Herber)
1) "delete/update where rowid=?" change to "...where current of cursor_name"

Revision 1.2  98/09/30  15:58:58  15:58:58  eherber (Eric Herber)
1) Bugfix: Search for "(" in string removed in function "conv_upd_to_sel()"

Revision 1.1  98/08/11  11:05:02  11:05:02  eherber (Eric Herber)
Initial revision

Revision 1.1  98/08/11  10:13:47  10:13:47  eherber (Eric Herber)
Initial revision


purpose    : read SQL-statements from a file execute them in smaller
             transaction groups to avoid lock-table overflows and
				 long transactions
				 the following SQL-statements are possible:
				 - DELETE
				 - UPDATE

==============================================================================
*/

/* -------------------------------------------------------------------------- */

EXEC SQL include dblib.h;

/* -------------------------------------------------------------------------- */

#define CHAR_DELIM ';'
#define CHAR_COMMENT '#'
#define CHAR_NL '\n'
#define CHAR_SPACE ' '
#define CHAR_STRING1 '"'
#define CHAR_STRING2 '\''
#define DB_NO_LOG 0
#define DB_WITH_LOG 1
#define DB_ANSI_LOG 2

#define LOG_FILE "/tmp/.tx_split.log"

/* -------------------------------------------------------------------------- */

struct 
{
	char file[200];
	int  max_commit;
	int  lock_wait;
	int  lock_table;
	int  without_ER;
	int  read_only;
} s_tx = {"", 1000, 1, FALSE, FALSE, TRUE};

static char revision[] = "$Revision: 1.7 $";
static char *ifx_server;  /* INFORMIXSERVER environment variable */

char progname[100];            /* holds progname (argv[0]) */
int  debug=FALSE;              /* debug flag */
int  db_change=FALSE;          /* database change flag */
int  db_log_mode = DB_NO_LOG;  /* logging-mode of DB */

/* -------------------------------------------------------------------------- */

EXEC SQL begin declare section;

	int  num_sql=0;          /* number of SQL-statements found in file */
	char **pp_sql;           /* point to dynamic char-pointer-array (SQL-statements) */
	char **pos_pp_sql;       /* help pointer for pp_sql */
	char **pp_prep;          /* point to dynamic char-pointer-array (PREPARE-Id's) */
	char **pos_pp_prep;      /* help pointer for pp_prep */

EXEC SQL end declare section;

/* -------------------------------------------------------------------------- */

static void log_prog_start(void);
static int parse_cmdline(int, char **);
static void prep_exe_sql(void);
static void conv_del_to_sel(int);
static void conv_upd_to_sel(int);
static void exec_sql(char *, char *, char *, int);
static void read_file(char *);
static int print_usage(void);
static void exit_program(char *);
void clean_up(void);

/* -------------------------------------------------------------------------- */

/*
	main function

*/
int main(int argc, char **argv)
{

	/* copy program name 
		set function pointer to cleanup function 
	*/
	strcpy(progname, argv[0]);
	pf = clean_up;

	/* 
		setting signal handlers 
	*/
	signal(SIGINT, my_sighandler);
	signal(SIGTERM, my_sighandler);

	/* 
		debug env variable set ? 
	*/
	if (getenv("DEBUG_TX_SPLIT") != NULL)
	{
		fprintf(stderr, "DEBUG on...\n");
		debug=TRUE;
	}

	if (!parse_cmdline(argc, argv))
	{
		print_usage();
		exit(1);
	}

	/*
		log program start
	*/
	log_prog_start();

	/* 
		print program start message 
	*/
	start_info();

	/*
		read SQL-file
	*/
	read_file(s_tx.file);

	/*
		read_only- or update-mode ?
	*/
	if (s_tx.read_only)
		strcpy(msg, "READ_ONLY mode, no data modification...");
	else
		strcpy(msg, "UPDATE mode , data will be modified...");
	print_info(msg);

	/*
		read_only- or update-mode ?
	*/
	if (s_tx.without_ER)
	{
		strcpy(msg, "WITHOUT REPLICATION, data will not be replicated...");
		print_info(msg);
	}

	/*
		prepare SQL-statements
	*/
	prep_exe_sql();

	/* 
		print program finish message 
	*/
	finish_info();

	exit(0);

}

/* -------------------------------------------------------------------------- */

/*
	log program start
*/
static void log_prog_start(void)
{
	FILE *fp_log, *fp_sql;
	time_t my_time;
	int c=0;
	struct utsname s_uts;
	struct passwd *p_pw;
	struct tm *p_tm;


	/*
		resset umask
	*/
	(void) umask(S_IXUSR|S_IXGRP|S_IXOTH);

	/*
		log program-usage-information
	*/
	if ((fp_log = fopen(LOG_FILE, "a")) != (FILE *) NULL)
	{
		/*
			get hostname
			get username from /etc/passed
			get current time
		*/
		(void) uname(&s_uts);
		p_pw = getpwuid(getuid());
		my_time = time((time_t *) NULL);
		p_tm = localtime(&my_time);

		/*
			log program environment
		*/
		fprintf(fp_log, "\n\n-------------------------------------------------------\n");
		fprintf(fp_log, "<<<  [%02d.%02d.%04d - %02d:%02d:%02d] | [%s] | [%s]  >>>\n\n",
							 p_tm->tm_mday, ((p_tm->tm_mon)+1), ((p_tm->tm_year)+1900),
							 p_tm->tm_hour, p_tm->tm_min, p_tm->tm_sec,
							 s_uts.nodename, p_pw->pw_name);
		fprintf(fp_log, "s_tx.file......: %s\n", s_tx.file);
		fprintf(fp_log, "s_tx.max_commit: %d\n", s_tx.max_commit);
		fprintf(fp_log, "s_tx.lock_wait.: %d\n", s_tx.lock_wait);
		fprintf(fp_log, "s_tx.lock_table: %d\n", s_tx.lock_table);
		fprintf(fp_log, "s_tx.without_ER: %d\n", s_tx.without_ER);
		fprintf(fp_log, "s_tx.read_only.: %d\n", s_tx.read_only);
		fprintf(fp_log, "\nSQL-Commandfile:\n");
		fprintf(fp_log, "================\n");

		/*
			log SQL-commandfile contents
		*/
		if ((fp_sql = fopen(s_tx.file, "r")) != (FILE *) NULL)
		{
			while ((c = fgetc(fp_sql)) != EOF)
				fprintf(fp_log, "%c", c);
			fclose (fp_sql);
		}

		fprintf(fp_log, "\n-------------------------------------------------------\n");

		fclose(fp_log);

	}	


}

/* -------------------------------------------------------------------------- */

/*
	prepare/execute all SQL-statements that have been 
	read from the command-file
*/
static void prep_exe_sql(void)
{
	int i=0;

	if (debug)
		fprintf(stderr, "prep_exe_sql(), ENTERING...\n");

	/*
		allocate first char-array pointer
	*/
	pp_prep = (char **) malloc(sizeof(char *));

	/*
		prepare all SQL-statements
	*/
	pos_pp_sql = pp_sql;
	for (i=0; i < num_sql; i++)
	{
		/*
			allocate memory for prepare-ID's
		*/
		pp_prep = (char **) realloc(pp_prep, (sizeof(char *)) * (i+1));
		pos_pp_prep = pp_prep;
		pos_pp_prep += i;
		*pos_pp_prep = (char *) malloc(5);

		/*
			generate prepare-ID name
			prepare SQL-statement
		*/
		sprintf(*pos_pp_prep, "p%d", i);
		EXEC SQL prepare :*pos_pp_prep from :*pos_pp_sql;
		sprintf(msg, "prepare <%s> from <%s>", *pos_pp_prep, *pos_pp_sql);
		dberror(msg);

		/*
			determine SQL statement with describe
		*/
		EXEC SQL allocate descriptor 'desc_type';
		EXEC SQL describe :*pos_pp_prep using sql descriptor 'desc_type';

		switch (SQLCODE)
		{
			case SQ_DATABASE:
				EXEC SQL execute :*pos_pp_prep;
				dberror(*pos_pp_sql);
				print_info(*pos_pp_sql);
				db_change=TRUE;
				if (sqlca.sqlwarn.sqlwarn2 == 'W')
					db_log_mode = DB_ANSI_LOG;
				else if (sqlca.sqlwarn.sqlwarn1 == 'W')
					db_log_mode = DB_WITH_LOG;
				else
					db_log_mode = DB_NO_LOG;
				if (debug)
					fprintf(stderr, "db_log_mode: [%d]\n", db_log_mode);
				break;
			case SQ_CONSTRMODE:  /* fall thru */
			case SQ_CTEMP:       /* fall thru */
			case SQ_EXPLAIN:     /* fall thru */
			case SQ_INSERT:      /* fall thru */
			case SQ_ISOLATE:     /* fall thru */
			case SQ_OPTIM:       /* fall thru */
			case SQ_PDQPRIORITY: /* fall thru */
			case SQ_PROCSTATS:   /* fall thru */
			case SQ_SETOBJMODE:  /* fall thru */
			case SQ_STATS:       /* fall thru */
			case SQ_START:       /* fall thru */
			case SQ_STOP:  
				EXEC SQL execute :*pos_pp_prep;
				dberror(*pos_pp_sql);
				print_info(*pos_pp_sql);
				break;
			case SQ_UPDATE:
				/* fall thru */
			case SQ_UPDALL:
				conv_upd_to_sel(i);
				break;
			case SQ_DELETE:
				/* fall thru */
			case SQ_DELALL:
				conv_del_to_sel(i);
				break;
			default:
				fprintf(stderr, "SQLCODE: [%d]\n", SQLCODE);
				print_info(*pos_pp_sql);
				print_info("Only DATABASE/DELETE/UPDATE-Statements are allowed, skipping...");
				break;
		}

		pos_pp_sql++;
		pos_pp_prep++;

	}

	if (debug)
		fprintf(stderr, "prep_exe_sql(), LEAVING...\n");
}

/* -------------------------------------------------------------------------- */

/*
	convert DELETE-statements to SELECT
*/
static void conv_del_to_sel(int curr_sql)
{
	/*	Changed according to Eric Herber because of fragmented tables (ER 02/23/00)
	static char c_rowid[] = "ROWID ";
	*/
	static char c_rowid[] = "1          ";
	char c_table[MAX_LEN+1];
	char *pc;
	int i=0;
	int j=0;

	/*
		save SQL-statement
	*/
	strcpy(sqlstmt, "SELECT ");
	strcat(sqlstmt, *pos_pp_sql);

	/*
		skip to DELETE-keyword
	*/
	for (i=0; sqlstmt[i] != 'D'; i++)
	{}

	/*
		substitute DELETE-keyword with ROWID-keyword
	*/
	for (j=0; j < 6; j++, i++)
		sqlstmt[i] = c_rowid[j];

	/*
		skip to FROM-statement
		save TABLENAME
	*/
	for (pc = strstr(sqlstmt, "FROM"); *pc != CHAR_SPACE; pc++)
	{}
	pc++;
	for (j=0; (*pc != CHAR_SPACE) && (*pc); j++, pc++)
		c_table[j] = *pc;
	c_table[j] = '\0';

	/*
		generate DELETE-statement
	*/
	sprintf(hsqlstmt, "DELETE FROM %s WHERE CURRENT OF c_sel", c_table);

	if (debug)
	{
		fprintf(stderr, "conv_del_to_sel() sqlstmt : <%s>\n", sqlstmt);
		fprintf(stderr, "conv_del_to_sel() hsqlstmt: <%s>\n", hsqlstmt);
	}

	/*
		perform DELETE-operation
	*/
	exec_sql(sqlstmt, hsqlstmt, c_table, curr_sql);


}

/* -------------------------------------------------------------------------- */

/*
	convert UPDATE-statements to SELECT
*/
static void conv_upd_to_sel(int curr_sql)
{

	/*	Changed according to Eric Herber because of fragmented tables (ER 02/23/00)
	static char c_rowid[] = "ROWID ";
	*/
	static char c_rowid[] = "1          ";
	char c_table[MAX_LEN+1];
	char *pc, *hpc, *hpc1;
	int inval_flag=FALSE;
	int i=0;
	int j=0;
	int k=0;

	/*
		scan for the following type of SQL-update-statement
		which will not be supported:
		-> "UPDATE tx1 SET f1 = (SELECT f1 FROM tx2 WHERE f1 = tx2.f1)"
		a) search for SELECT-clause
		b) if found, check if WHERE-clause is before this SELECT
	*/
	if ((pc = strstr(*pos_pp_sql, "SELECT")) != (char *) NULL)
	{
		if ((hpc = strstr(*pos_pp_sql, "WHERE")) != (char *) NULL)
		{
			if (debug)
				fprintf(stderr, "conv_upd_to_sel()  pc: [%d] hpc: [%d]\n", pc, hpc);
			if (hpc > pc)
				inval_flag=TRUE;
		}
		else
			inval_flag=TRUE;
	}

	/*
		skip unsupported SQL-update-syntax
	*/
	if (inval_flag)
	{
		sprintf(msg, "SQL(%d): [%s]", curr_sql, *pos_pp_sql);
		print_info(msg);
		sprintf(msg, "WARNING: SQL-syntax not supported by \"%s\", "
						 "skipping SQL-statement...", progname);
		print_info(msg);
		return;
	}

	/*
		add SELECT in front of SQL-statement
	*/
	strcpy(sqlstmt, "SELECT ");
	strcat(sqlstmt, *pos_pp_sql);

	/*
		skip to UPDATE-keyword
	*/
	for (i=0; sqlstmt[i] != 'U'; i++)
	{}

	/*
		substitute UPDATE-keyword with ROWID-keyword
	*/
	for (j=0; j < 6; j++, i++)
		sqlstmt[i] = c_rowid[j];

	/*
		add FROM-keyword to SQL-statement
	*/
	strcpy(hsqlstmt, sqlstmt);
	hsqlstmt[i] = '\0';
	strcat(hsqlstmt, "FROM ");

	/*
		add TABLENAME to SQL-statement
		save TABLENAME
	*/
	while (sqlstmt[i] == CHAR_SPACE)
		i++;
	for (j=strlen(hsqlstmt), k=0; sqlstmt[i] != CHAR_SPACE; j++, i++, k++)
	{
		c_table[k] = sqlstmt[i];
		hsqlstmt[j] = sqlstmt[i];
	}

	/*
		terminate SQL-statement
		terminate TABLENAME
	*/
	hsqlstmt[j] = CHAR_SPACE;
	hsqlstmt[++j] = '\0';
	c_table[k] = '\0';

	/*
		add WHERE-clause to SQL-statement
	*/
	if ((pc = strstr(sqlstmt, "WHERE")) != (char *) NULL)
		strcat(hsqlstmt, pc);

	/*
		save SQL-statement
	*/
	strcpy(sqlstmt, hsqlstmt);

	/*
		restore original SQL-statement
	*/
	strcpy(hsqlstmt, *pos_pp_sql);

	if (debug)
	{
		fprintf(stderr, "XXX conv_upd_to_sel() hsqlstmt: <%s>\n", hsqlstmt);
	}


	/*
		get position of SET-clause
	*/
	pc = strstr(hsqlstmt, "SET");

	/*
		E. Herber, 30-09-1998
		Why searching for "(" in string ?, skip it
	*/
	/*
	if ((hpc = strstr(hsqlstmt, "(")) != (char *) NULL)
		*hpc = '\0';
	*/

	if ((hpc = strstr(hsqlstmt, "WHERE")) != (char *) NULL)
		*hpc = '\0';


	sprintf(hsqlstmt, "UPDATE %s %s WHERE CURRENT OF c_sel", c_table, pc);

	if (debug)
	{
		fprintf(stderr, "conv_upd_to_sel() sqlstmt : <%s>\n", sqlstmt);
		fprintf(stderr, "conv_upd_to_sel() hsqlstmt: <%s>\n", hsqlstmt);
	}

	/*
		perform UPDATE-operation
	*/
	exec_sql(sqlstmt, hsqlstmt, c_table, curr_sql);

}

/* -------------------------------------------------------------------------- */

static void exec_sql(ptr_sel, ptr_del, c_table, curr_sql)
	EXEC SQL begin declare section;
		parameter char *ptr_sel;
		parameter char *ptr_del;
	EXEC SQL end declare section;
	char *c_table;
	int curr_sql;
{
	EXEC SQL begin declare section;
		int v_rowid=0;
		string my_sql[100];
	EXEC SQL end declare section;
	static int is_prep=FALSE;
	int v_commit=0;
	int v_tx=0;

	/*
		prepare SQL-statements if not already done
		or if database has changed
	*/
	if ((!is_prep) || (db_change))
	{
		if (s_tx.without_ER)
		{
			EXEC SQL prepare p_begin from "begin work without replication";
		}
		else
		{
			EXEC SQL prepare p_begin from "begin work";
		}
		dberror("prepare b_begin");
		EXEC SQL prepare p_commit from "commit work";
		dberror("prepare b_commit");
		EXEC SQL prepare p_rollback from "rollback work";
		dberror("prepare b_rollback");

		sprintf(my_sql, "set lock mode to wait %d", s_tx.lock_wait);
		EXEC SQL execute immediate :my_sql;
		dberror(my_sql);
		db_change=FALSE;
	}

	/*
		prepare lock-table-statement if "-k" flag is given
	*/
	if (s_tx.lock_table)
	{
		sprintf(my_sql, "lock table %s in exclusive mode", c_table);
		EXEC SQL prepare p_locktab from :my_sql;
		dberror(my_sql);
	}

	/*
		prepare SELECT-statement
	*/
	strcat(ptr_sel, " for update");
	EXEC SQL prepare p_sel from :ptr_sel;
	dberror(ptr_sel);

	/*
		declare SELECT-cursor
	*/
	EXEC SQL declare c_sel cursor with hold for p_sel;
	dberror("declare c_sel");

	/*
		prepare DELETE-statement
	*/
	EXEC SQL prepare p_del from :ptr_del;
	dberror(ptr_del);

	/*
		open transaction
	*/
	if (db_log_mode == DB_WITH_LOG)
	{
		EXEC SQL execute p_begin;
		dberror("execute p_begin");
	}

	/*
		lock table if "-k" flag is given
	*/
	if (s_tx.lock_table)
	{
		EXEC SQL execute p_locktab;
		dberror("execute p_locktab");
	}

	/*
		open SELECT-cursor
	*/
	EXEC SQL open c_sel;
	dberror("open c_sel");

	sprintf(msg, "Current SQL(%d): [%s]", curr_sql, *pos_pp_sql);
	print_info(msg);

	/*
		fetch thru result-set
	*/
	for (;;)
	{
		EXEC SQL fetch c_sel into :v_rowid;
		dberror("fetch c_sel");

		if (SQLCODE == SQLNOTFOUND)
			break;

		/*
			process SQL-statement if "-Y" is given
		*/
		if (!s_tx.read_only)
		{
			EXEC SQL execute p_del;
			dberror("execute p_del");
		}

		v_commit++;  /* increase COMMIT counter */
		v_tx++;      /* increase TX counter */

		/*
			check if max number of TX is reached 
			print status message
		*/
		if (v_commit >= s_tx.max_commit)
		{
			if (db_log_mode != DB_NO_LOG)
			{
				EXEC SQL execute p_commit;
				dberror("execute p_commit");
			}

			if (!s_tx.read_only)
				sprintf(msg, "%d rows processed so far...", v_tx);
			else
				sprintf(msg, "READONLY %d rows processed so far...", v_tx);
			print_info(msg);
			v_commit=0;

			if (db_log_mode == DB_WITH_LOG)
			{
				EXEC SQL execute p_begin;
				dberror("execute p_begin");
			}

			if (s_tx.lock_table)
			{
				EXEC SQL execute p_locktab;
				dberror("execute p_locktab");
			}

		}

	}

	if (db_log_mode != DB_NO_LOG)
		EXEC SQL execute p_commit;

	/*
		print status message
	*/
	if (!s_tx.read_only)
		sprintf(msg, "%d rows processed, READY ", v_tx);
	else
		sprintf(msg, "READONLY %d rows processed, READY ", v_tx);
	print_info(msg);

	/*
		close SELECT-cursor
	*/
	EXEC SQL close c_sel;
	dberror("close c_sel");

}

/* -------------------------------------------------------------------------- */

/*
	process file with SQL statements
	- remove the comments
	- store SQL-statements in a dynamic character array
*/
static void read_file(char *filename)
{
	FILE *fp;
	char *pc;
	int c=0, i=0, j=0;
	int char_delim=FALSE;
	int char_comment=FALSE;
	int char_nl=FALSE;
	int char_string=FALSE;


	if (debug)
		fprintf(stderr, "read_file(), ENTERING...\n");

	/*
		open file with SQL statements
	*/
	if ((fp = fopen(filename, "r")) == (FILE *) NULL)
	{
		sprintf(msg, "error number [%d] during open of file [%s] !", 
						  errno, filename);
		perror("");
		exit_program(msg);
	}

	/*
		allocate first char-array pointer
	*/
	pp_sql = (char **) malloc(sizeof(char *));

	/*
		scan thru file
	*/
	i=0;
	num_sql=0;
	while ((c = fgetc(fp)) != EOF)
	{
		/*
			convert character to uppercase if it is 
			not a character string
		*/
		if (!char_string)
			c = toupper(c);

		switch(c)
		{
			case CHAR_DELIM:
				if ((char_comment) || (strlen(sqlstmt) == 0))
					break;
				if (char_string)
				{
					sqlstmt[i++] = c;
					break;
				}

				char_delim=TRUE;
				/*
					terminate string
					reallocate memory for char-pointer array
					allocate memory for storing the string 
					copy the string
					increase the counter
				*/
				sqlstmt[i] = '\0';
				pp_sql = (char **) realloc(pp_sql, (sizeof(char *)) * (num_sql+1));
				pos_pp_sql = pp_sql;
				pos_pp_sql += (num_sql);
				*pos_pp_sql = (char *) malloc(strlen(sqlstmt)+1);
				strcpy(*pos_pp_sql, sqlstmt);
				num_sql++;
				i=0;
				sqlstmt[0] = '\0';
				break;
			case CHAR_COMMENT:
				if ((char_string) && (!char_comment))
				{
					sqlstmt[i++] = c;
					break;
				}
				char_comment=TRUE;
				break;
			case CHAR_SPACE:
				if ((char_delim) || (char_comment))
					break;
				sqlstmt[i++] = c;
				break;
			case CHAR_NL:
				if (char_delim || char_comment)
					char_delim=FALSE;
				else
					if (i > 0)
						sqlstmt[i++] = CHAR_SPACE;
				char_nl=TRUE;
				char_comment=FALSE;
				break;
			case CHAR_STRING1:
				/* fall thru */
			case CHAR_STRING2:
				if (!char_string)
					char_string=TRUE;
				else
					char_string=FALSE;
				/* fall thru */
			default:
				if (char_comment)
					break;
				if (char_delim)
					char_delim = FALSE;
				if ((i == 0) && (c == CHAR_SPACE))
					break;
				sqlstmt[i++] = c;
				break;
		}

	}


	/*
		close file
	*/
	fclose(fp);

	/*
		DEBUGGING INFO
	*/
	if (debug)
	{
		pos_pp_sql = pp_sql;
		for (i=0; i < num_sql; i++)
		{
			fprintf(stderr, "read_file() SQL [%d] : <%s>\n", i, *pos_pp_sql);
			pos_pp_sql++;
		}
	}

	if (debug)
		fprintf(stderr, "read_file(), LEAVING...\n");

}

/* -------------------------------------------------------------------------- */

/*
	parse command line options
*/
static int parse_cmdline(int argc, char **argv)
{
	short err_flag=FALSE;
	short f_flag=FALSE;
	short opt_flag=FALSE;
	int c;
	extern int optind, optopt, opterr;

	/* 
		parse the command line for program parameters
		Usage:

		-> tx_split -f file [-c commit_rate] [-s wait_sec] [-k] [-Y]

		-f name of the file which contain the SQL statements
		-c number of rows to process before committing TX
		-s maximum number of seconds waiting for lock
		-k lock table in exclusive mode
		-Y Yes, perform these DB operations, default "read_only"
	*/

	opterr=0;  /* disable automatic usage errors */
	while ((c = getopt(argc, argv, "f:c:s:kwY")) != -1)
	{
		switch (c)
		{
			case 'f':  /* -f filename */
				if (optarg[0] != '-')  
				{
					strcpy(s_tx.file, optarg);
					f_flag++;
				}
				else
					err_flag++;
				break;
			case 'c':  /* -c max_rows_commit */
				if (optarg[0] != '-')
				{
					if (!(s_tx.max_commit = atoi(optarg)))
						err_flag++;
				}
				else
					err_flag++;
				break;
			case 's':  /* -s max_lock_wait */
				if (optarg[0] != '-')
				{
					if (!(s_tx.lock_wait = atoi(optarg)))
						err_flag++;
				}
				else
					err_flag++;
				break;
			case 'k':  /* -k lock table in exlusive mode */
				s_tx.lock_table = TRUE;
				break;
			case 'w':  /* -w without replication flag */
				s_tx.without_ER = TRUE;
				break;
			case 'Y':  /* -Y Yes perform the DB operations */
				s_tx.read_only = FALSE;
				break;
			default:
				err_flag++;
				break;
		}
		opt_flag=TRUE;
	}

	/* 
		bad arguments or no arguments or no options given 
	*/
	if ((err_flag) || (argc == 1) || (!opt_flag) || (!f_flag))
		return(FALSE);


	return(TRUE);


}


/* -------------------------------------------------------------------------- */

/*
	print error message and exit program
*/
static void exit_program(char *msg_txt)
{

	EXEC SQL disconnect all;

	fprintf(stderr, "\nERROR: %s\n", msg_txt);
	finish_info();

	exit(1);

}

/* -------------------------------------------------------------------------- */

/* 
	clean-up function 
*/
void clean_up(void)
{
	/* EMPTY */
}

/* -------------------------------------------------------------------------- */

/* print program usage options */
static int print_usage(void)
{

	/*
	-> tx_split -f file [-c commit_rate] [-s wait_sec] [-k] [-Y]

		-f name of the file which contain the SQL statements
		-c number of rows to process before committing TX
		-s maximum number of seconds waiting for lock
		-k lock table in exclusive mode
		-Y Yes, perform these DB operations, default "read_only"
	*/

	fprintf(stderr, "\n(%s)\n\n", revision);
	fprintf(stderr, "Usage: %s  -f filename [-c commit_rate] [-s wait_sec] [-k] [-w] [-Y]\n\n", 
						  progname); 
	fprintf(stderr, "                 -f filename with SQL statements\n");
	fprintf(stderr, "                 -c max # of rows before commit\n");
	fprintf(stderr, "                 -s max # of seconds for lockwait\n");
	fprintf(stderr, "                 -k lock table in exclusive mode\n");
	fprintf(stderr, "                 -w without replication\n");
	fprintf(stderr, "                 -Y Yes, perform the DB operations (default: \"readonly\")\n\n");
	exit(1);

}

/* -------------------------------------------------------------------------- */
