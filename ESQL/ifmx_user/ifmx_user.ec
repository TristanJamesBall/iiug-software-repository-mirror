static char rcs_header[] = "$Header: /home/eherber/Source/Esql.Local/Ifmx_User/RCS/ifmx_user.ec,v 1.2 2002/01/24 22:57:27 eherber Exp $";
/*
==============================================================================

********************************************************************************
COPYRIGHT NOTICE                                            
********************************************************************************
ifmx_user - http://www.herber-consulting.de
Copyright 2002 IT-Consulting Herber  All Rights Reserved.  

ifmx_user may be used and modified free of charge by anyone so long as
this copyright notice remain intact.  By using this
code you agree to indemnify IT-Consulting Herber from any liability that
might arise from it's use. 

Selling the code for this program without prior written consent is 
expressly forbidden.  In other words, please ask first before you try and
make money off of my program.

Obtain permission before redistributing this software over the Internet or 
in any other medium.  In all cases copyright and header must remain intact.

********************************************************************************

$Header: /home/eherber/Source/Esql.Local/Ifmx_User/RCS/ifmx_user.ec,v 1.2 2002/01/24 22:57:27 eherber Exp $

$Revision: 1.2 $

$Author: eherber $

$Date: 2002/01/24 22:57:27 $

$Log: ifmx_user.ec,v $
Revision 1.2  2002/01/24 22:57:27  eherber
1) Copyright added

Revision 1.1  2000/09/06 15:12:02  eherber
Initial revision


Purpose    : Count and store the number of concurrent database-sessions
             in database called "ifmx_user"

==============================================================================
*/

/* ----------------------------------------------------------------------------  */

#include <stdio.h>
#include <stdlib.h>
#include <errno.h>
#include <time.h>

EXEC SQL include sqlca.h;
EXEC SQL include datetime.h;

/* ----------------------------------------------------------------------------  */

#define LINE "--------------------------------------------------------------------------------"
#define ISAMCODE (sqlca.sqlerrd[1])
#define dberror(s)   show_dberror(__FILE__, __LINE__, s)
#define CNULL "\0"

#define TRUE 1
#define FALSE 0

#define RET_OK 0
#define RET_ERR 1
#define RET_INVAL_USAGE 2

#define MIN_INTERVAL 5
#define SQL_DB_NOT_EXISTS -329

EXEC SQL define MAX_LOCKWAIT 30;
EXEC SQL define MAX_DBSERVERNAME 32;
EXEC SQL define MAX_HOSTNAME 32;
EXEC SQL define MAX_USERNAME 32;
EXEC SQL define MAX_DBSPACENAME 32;
EXEC SQL define SQL_DB_NOT_EXISTS -329;

/* ----------------------------------------------------------------------------  */

static char Revision[] = "$Revision: 1.2 $";  /* program-revision */

struct
{
	int  i_flag;                         /* interval in seconds */
	char h_flag[MAX_DBSERVERNAME+1];     /* dbservername of homeserver */
	char d_flag[MAX_DBSERVERNAME+1];     /* dbservername of destinationserver */
	char H_flag[MAX_HOSTNAME+1];         /* dbservername of destinationserver */
	int  r_flag;                         /* number of retries */
	char dbspace[MAX_DBSPACENAME+1];     /* dbspace for DB 'ifmx_user' */
	int  debug_on;                       /* debug on/off */
} S_ifmx_user = { 0, CNULL, CNULL, CNULL, -1, "rootdbs", FALSE };

char Msg[200];                          /* message to display */ 
struct tm *S_tm;                        /* time-structure */
time_t Tloc;                            /* current unix-time */

EXEC SQL begin declare section;

	char Sqlstmt[500];                   /* SQL-statement */

	struct _S_user_master
	{
		char		um_id[76];                   /* primary key */
		datetime year to minute	um_date_time; /* measure-point */
		int		um_total_ses;                /* total number of sessions */
		short    um_cpu_vps;                  /* number of cpu-vps */
		datetime year to minute	um_boot_time; /* dbserver-boottime */
	};

	struct _S_user_detail
	{
		char	ud_um_id[76];                 /* foreign key */
		char	ud_user_name[MAX_USERNAME+1]; /* measure-point */
		int	ud_user_ses;                  /* number of sessions for this user */
	};

EXEC SQL end declare section;

/* ----------------------------------------------------------------------------  */

static void prepare_sql(void);
static void connect_dbserver(void);
static void configure_conn(void);
static void count_users(void);
static void fill_user_master(struct _S_user_master *);
static void fill_user_detail(struct _S_user_detail *, struct _S_user_master *);
static void dump_user_master(struct _S_user_master *);
static void dump_user_detail(struct _S_user_detail *);
static void get_next_id(char *);
static void create_db(void);
static void connect_switch(char *);
static void parse_cmdline(int, char **);
static void print_usage(char *);
static void print_info(char *);
static void print_debug(int, char *);
static void get_time(void);
static void show_dberror(char *, int, char *);

/* ----------------------------------------------------------------------------  */

/*
# ----------------------------------------------------------------------------- 
# Functionname:  main
# Parameters  :  - program-arguments
# Returnvalues:  -
# Purpose     :  main-routine
# ----------------------------------------------------------------------------- 
*/
int main(int argc, char **argv)
{

	/* 
		debug env variable set ? 
	*/
	if (getenv("DEBUG_IFMX_USER") != (char *) NULL)
		S_ifmx_user.debug_on=TRUE;

	/*
		parse command line arguments
	*/
	parse_cmdline(argc, argv);

	sprintf(Msg, "Program [%s], [%s] started", argv[0], Revision);
	print_info(Msg);

	/*
		check for minimum-time-interval
	*/
	if (S_ifmx_user.i_flag < MIN_INTERVAL)
	{
		S_ifmx_user.i_flag = MIN_INTERVAL;
		sprintf(Msg, "Interval reset to [%d] sec (minimum allowed)", MIN_INTERVAL);
		print_info(Msg);
	}

	/*
		connect to databaseservers
	*/
	connect_dbserver();

	/*
		count the informix database-users
	*/
	prepare_sql();
	count_users();

	sprintf(Msg, "Program [%s], [%s] finshed", argv[0], Revision);
	print_info(Msg);

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  prepare_sql
# Parameters  :  --
# Returnvalues:  -- 
# Purpose     :  counter informix-database-users
# ----------------------------------------------------------------------------- 
*/
static void prepare_sql(void)
{
	print_debug(1, "prepare_sql()");

	/*
		prepare SQL-statements for homeserver
	*/ 
	connect_switch("c_home");

	strcpy(Sqlstmt, "lock table user_id in exclusive mode");
	EXEC SQL prepare p_lock_ui from :Sqlstmt;
	dberror(Sqlstmt);

	strcpy(Sqlstmt, "select ui_id from user_id");
	EXEC SQL prepare p_sel_ui from :Sqlstmt;
	dberror(Sqlstmt);

	strcpy(Sqlstmt, "update user_id set ui_id = ui_id + 1");
	EXEC SQL prepare p_upd_ui from :Sqlstmt;
	dberror(Sqlstmt);

	strcpy(Sqlstmt, "insert into user_master values (?,?,?,?,?)");
	EXEC SQL prepare p_ins_um from :Sqlstmt;
	dberror(Sqlstmt);

	strcpy(Sqlstmt, "update user_master set um_total_ses = ? where um_id = ?");
	EXEC SQL prepare p_upd_um from :Sqlstmt;
	dberror(Sqlstmt);

	strcpy(Sqlstmt, "insert into user_detail values (?,?,?)");
	EXEC SQL prepare p_ins_ud from :Sqlstmt;
	dberror(Sqlstmt);

	strcpy(Sqlstmt, "begin work");
	EXEC SQL prepare p_begin from :Sqlstmt;
	dberror(Sqlstmt);

	strcpy(Sqlstmt, "commit work");
	EXEC SQL prepare p_commit from :Sqlstmt;
	dberror(Sqlstmt);

	/*
		prepare SQL-statements for destinationserver
	*/	
	connect_switch("c_dest");

	strcpy(Sqlstmt, "select cf_effective from sysconfig where cf_name = 'NUMCPUVPS'");
	EXEC SQL prepare p_sel_sc from :Sqlstmt;
	dberror(Sqlstmt);

	strcpy(Sqlstmt, "select sh_boottime from sysshmvals");
	EXEC SQL prepare p_sel_ss from :Sqlstmt;
	dberror(Sqlstmt);

	EXEC SQL declare c_user cursor for
		select  username, count(*)
			from syssessions
			group by 1;
	dberror("declare c_user");

	print_debug(2, "prepare_sql()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  count_users
# Parameters  :  --
# Returnvalues:  -- 
# Purpose     :  counter informix-database-users
# ----------------------------------------------------------------------------- 
*/
static void count_users(void)
{
	EXEC SQL begin declare section;
		int v_sh_boottime;
		struct _S_user_master s_user_master;
		struct _S_user_detail s_user_detail;
	EXEC SQL end declare section;
	char dt_string[20]; 
	int  rc=0;

	print_debug(1, "count_users()");

	/*
		build endless loop
	*/
	while (TRUE)
	{

		/*
			get next ID
		*/
		get_next_id(s_user_master.um_id);
		strcpy(s_user_detail.ud_um_id, s_user_master.um_id);

		/*
			open transaction
		*/
		EXEC SQL execute p_begin;
		dberror("execute p_begin");

		fill_user_master(&s_user_master);
		fill_user_detail(&s_user_detail, &s_user_master);

		connect_switch("c_home");

		/*
			update row in table "ifmx_user:user_master"
		*/
		EXEC SQL execute p_upd_um
			using :s_user_master.um_total_ses,
					:s_user_master.um_id;
		dberror("execute p_upd_um");

		/*
			commit transaction
		*/
		EXEC SQL execute p_commit;
		dberror("execute p_commit");

		sprintf(Msg, "Sessions counted, Sleeping [%d] seconds...", 
						  S_ifmx_user.i_flag);
		print_info(Msg);

		sleep (S_ifmx_user.i_flag);  /* sleep the specified interval */

	}

	print_debug(2, "count_users()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  fill_user_master()
# Parameters  :  - pointer to structure of type '_S_user_master'
# Returnvalues:  --
# Purpose     :  insert row into table "ifmx_user:user_master"
# ----------------------------------------------------------------------------- 
*/
static void fill_user_master(p_user_master)
	EXEC SQL begin declare section;
		parameter struct _S_user_master *p_user_master;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		int v_sh_boottime;
	EXEC SQL end declare section;
	char dt_string[20]; 
	int  rc=0;

	print_debug(1, "fill_user_master()");

	connect_switch("c_dest");

	/*
		get number of CPU-VP's
	*/
	EXEC SQL execute p_sel_sc 
		into :p_user_master->um_cpu_vps;
	dberror("execute p_sel_sc");

	/*
		get dbserver-boottime
	*/
	EXEC SQL execute p_sel_ss 
		into :v_sh_boottime;
	dberror("execute p_sel_ss");

	/*
		convert to datetime-value
	*/
  	S_tm = localtime((time_t *) &v_sh_boottime);
	sprintf(dt_string, "%04d-%02d-%02d %02d:%02d",
							 (S_tm->tm_year+1900), (S_tm->tm_mon+1), S_tm->tm_mday,
							 S_tm->tm_hour, S_tm->tm_min);
	SQLCODE = dtcvasc(dt_string, &p_user_master->um_boot_time);
	dberror("dtcvasc(dt_string, &p_user_master->um_boot_time)");

	/*
		initialize second datetime-value with current time
	*/
	dtcurrent(&p_user_master->um_date_time);	


	connect_switch("c_home");

	/*
		insert row into table 'user_master'
	*/
	dump_user_master(p_user_master);
	EXEC SQL execute p_ins_um 
		using :p_user_master;
	dberror("execute p_ins_um");

	print_debug(2, "fill_user_master()");


}

/*
# ----------------------------------------------------------------------------- 
# Functionname:  fill_user_detail()
# Parameters  :  - pointer to structure of type '_S_user_detail'
# Returnvalues:  --
# Purpose     :  insert row into table "ifmx_user:user_master"
# ----------------------------------------------------------------------------- 
*/
static void fill_user_detail(p_user_detail, p_user_master)
	EXEC SQL begin declare section;
		parameter struct _S_user_detail *p_user_detail;
		parameter struct _S_user_master *p_user_master;
	EXEC SQL end declare section;
{

	print_debug(1, "fill_user_detail()");

	connect_switch("c_dest");

	/*
		open cursor on table "sysmaster:syssessions"
	*/
	EXEC SQL open c_user;
	dberror("open c_user");

	/*
		fetch thru result-set
	*/
	p_user_master->um_total_ses = 0;
	while (TRUE)
	{

		/*
			fetch next row
		*/
		EXEC SQL fetch c_user
			into :p_user_detail->ud_user_name,
				  :p_user_detail->ud_user_ses;
		dberror("fetch c_user");
		if (SQLCODE == SQLNOTFOUND)
			break;

		connect_switch("c_home");

		/*
			insert row into table "ifmx_user.user_detail"
		*/
		dump_user_detail(p_user_detail);
		EXEC SQL execute p_ins_ud 
			using :p_user_detail;
		dberror("execute p_ins_ud");

		connect_switch("c_dest");

		p_user_master->um_total_ses += p_user_detail->ud_user_ses;

	}

	EXEC SQL close c_user;
	dberror("close c_user");


	print_debug(2, "fill_user_detail()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  dump_user_master
# Parameters  :  - pointer to structure of type '_S_user_master'
# Returnvalues:  --
# Purpose     :  dump structure '_S_user_master'
# ----------------------------------------------------------------------------- 
*/
static void dump_user_master(struct _S_user_master *p_user_master)
{
	char c_date_time[20];
	char c_boot_time[20];

	if (!S_ifmx_user.debug_on)
		return;

	print_debug(1, "dump_user_master()");

	dttoasc(&p_user_master->um_date_time, c_date_time);
	dttoasc(&p_user_master->um_boot_time, c_boot_time);

	fprintf(stderr, "STRUCTURE _S_user_master\n");
	fprintf(stderr, "um_id.......: [%s]\n", p_user_master->um_id);
	fprintf(stderr, "um_date_time: [%s]\n", c_date_time);
	fprintf(stderr, "um_total_ses: [%d]\n", p_user_master->um_total_ses);
	fprintf(stderr, "um_cpu_vps..: [%d]\n", p_user_master->um_cpu_vps);
	fprintf(stderr, "um_boot_time: [%s]\n", c_boot_time);

	print_debug(2, "dump_user_master()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  dump_user_detail
# Parameters  :  - pointer to structure of type '_S_user_detail'
# Returnvalues:  --
# Purpose     :  dump structure '_S_user_detail'
# ----------------------------------------------------------------------------- 
*/
static void dump_user_detail(struct _S_user_detail *p_user_detail)
{

	if (!S_ifmx_user.debug_on)
		return;

	print_debug(1, "dump_user_detail()");

	fprintf(stderr, "STRUCTURE _S_user_detail\n");
	fprintf(stderr, "ud_um_id....: [%s]\n", p_user_detail->ud_um_id);
	fprintf(stderr, "ud_user_name: [%s]\n", p_user_detail->ud_user_name);
	fprintf(stderr, "ud_user_ses.: [%d]\n", p_user_detail->ud_user_ses);

	print_debug(2, "dump_user_detail()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  get_next_id
# Parameters  :  - char-pointer to ID
# Returnvalues:  --
# Purpose     :  read ID from table 'user_id' and increase it
# ----------------------------------------------------------------------------- 
*/
static void get_next_id(char *c_um_id)
{
	EXEC SQL begin declare section;
		int v_ui_id=0;
	EXEC SQL end declare section;

	print_debug(1, "get_next_id()");

	connect_switch("c_home");

	/*
		open transaction
	*/
	EXEC SQL execute p_begin;
	dberror("execute p_begin");

	/*
		lock table 'user_id' in exclusive mode
	*/
	EXEC SQL execute p_lock_ui;
	dberror("execute p_lock_ui");

	/*
		get current ID
	*/
	EXEC SQL execute p_sel_ui 
		into :v_ui_id;
	dberror("execute p_sel_ui");

	/*
		increase current ID 
	*/
	EXEC SQL execute p_upd_ui;
	dberror("execute p_upd_uid");

	/*
		commit transaction
	*/
	EXEC SQL execute p_commit;
	dberror("execute p_commit");

	sprintf(c_um_id, "%s#%s#%d", 
			  S_ifmx_user.H_flag, S_ifmx_user.d_flag, v_ui_id);

	/*
		return selected ID
	*/
	print_debug(2, "get_next_id()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  connect_dbserver
# Parameters  :  --
# Returnvalues:  -- 
# Purpose     :  establish connections to homeserver and destinationserver
# ----------------------------------------------------------------------------- 
*/
static void connect_dbserver(void)
{
	EXEC SQL begin declare section;
		char conn_string[MAX_DBSERVERNAME+2];
		char db_string[100];
	EXEC SQL end declare section;
	char conn_info[200];

	print_debug(1, "connect_dbserver()");

	/*
		connect to 'homeserver'
	*/
	sprintf(conn_string, "@%s", S_ifmx_user.h_flag);
	sprintf(conn_info, "connect to '%s' as 'c_home' "
	                   "with concurrent transaction", conn_string); 
	EXEC SQL connect to :conn_string as 'c_home' with concurrent transaction;
	dberror(conn_info);
	print_info(conn_info);

	/*
		connect to 'destinationserver'
	*/
	sprintf(conn_string, "@%s", S_ifmx_user.d_flag);
	sprintf(conn_info, "connect to '%s' as 'c_dest' "
	                   "with concurrent transaction", conn_string); 
	EXEC SQL connect to :conn_string as 'c_dest' with concurrent transaction;
	dberror(conn_info);
	print_info(conn_info);

	/*
		open DB 'sysmaster'
	*/
	strcpy(db_string, "database sysmaster");
	EXEC SQL execute immediate :db_string;
	dberror(db_string);
	print_info(db_string);

	configure_conn();  /* configure connection (isol.level/lock mode) */

	/*
		open DB 'ifmx_user'
	*/
	connect_switch("c_home");
	strcpy(db_string, "database ifmx_user");
	EXEC SQL execute immediate :db_string;
	if (SQLCODE == SQL_DB_NOT_EXISTS)
	{
		create_db();
		EXEC SQL execute immediate :db_string;
	}
	dberror(db_string);
	print_info(db_string);

	configure_conn();  /* configure connection (isol.level/lock mode) */

	print_debug(2, "connect_dbserver()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  configure_conn
# Parameters  :  --
# Returnvalues:  --
# Purpose     :  set isolation level and lock mode for current DB-connection
# ----------------------------------------------------------------------------- 
*/
static void configure_conn(void)
{

	print_debug(1, "configure_conn()");

	strcpy(Sqlstmt, "set isolation to dirty read");
	EXEC SQL execute immediate :Sqlstmt;
	dberror(Sqlstmt);
	print_info(Sqlstmt);

	sprintf(Sqlstmt, "set lock mode to wait %d", MAX_LOCKWAIT);
	EXEC SQL execute immediate :Sqlstmt;
	dberror(Sqlstmt);
	print_info(Sqlstmt);

	print_debug(2, "configure_conn()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  create_db
# Parameters  :  --
# Returnvalues:  --
# Purpose     :  create DB 'ifmx_user'
# ----------------------------------------------------------------------------- 
*/
static void create_db(void)
{

	print_debug(1, "create_db()");

	/*
		construct create-DB-statement and execute
	*/
	sprintf(Sqlstmt, "create database ifmx_user in %s with log",
	                 S_ifmx_user.dbspace);
	EXEC SQL execute immediate :Sqlstmt;
	dberror(Sqlstmt);
	print_info(Sqlstmt);

	/*
		construct create-table-statements and execute
	*/
	sprintf(Sqlstmt, "create table user_id "
	                 "( "
	                 "ui_id int not null "
						  ") lock mode row");
	EXEC SQL execute immediate :Sqlstmt;
	dberror(Sqlstmt);
	print_info(Sqlstmt);

	strcpy(Sqlstmt, "insert into user_id values (1)");
	EXEC SQL execute immediate :Sqlstmt;
	dberror(Sqlstmt);
	print_info(Sqlstmt);

	strcpy(Sqlstmt, "create table user_master "
	                 "( "
	                 "um_id        varchar(75,25) not null primary key, "
	                 "um_date_time datetime year to minute "
						  "             default current year to minute not null, "
	                 "um_total_ses int not null, "
						  "um_cpu_vps   smallint not null, "
						  "um_boot_time datetime year to minute not null "
						  ") extent size 5000 next size 2000 lock mode row");
	EXEC SQL execute immediate :Sqlstmt;
	dberror(Sqlstmt);
	print_info(Sqlstmt);

	sprintf(Sqlstmt, "create table user_detail "
	                 "( "
	                 "ud_um_id     varchar(75,25) not null "
						  "             references user_master(um_id), "
	                 "ud_user_name varchar(%d,8), "
	                 "ud_user_ses  int not null "
						  ") extent size 10000 next size 4000 lock mode row", MAX_USERNAME);
	EXEC SQL execute immediate :Sqlstmt;
	dberror(Sqlstmt);
	print_info(Sqlstmt);

	print_debug(2, "create_db()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  connect_switch
# Parameters  :  - connection-name to switch to
# Returnvalues:  -
# Purpose     :  switch current database connection
# ----------------------------------------------------------------------------- 
*/
static void connect_switch(conn_name)
	EXEC SQL begin declare section;
		char *conn_name;   /* connection-name to switch to */
	EXEC SQL end declare section;
{
	char conn_info[200];

	print_debug(2, "connect_switch()");

	/*
		switch database-connection
	*/
	sprintf(conn_info, "set connection to '%s'", conn_name);
	EXEC SQL set connection :conn_name;
	dberror(conn_info);

	/* print_info(conn_info); */

	print_debug(2, "connect_switch()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  parse_cmdline
# Parameters  :  - argc|argv from main-routine
# Returnvalues:  -- 
# Purpose     :  parse command line arguments
# ----------------------------------------------------------------------------- 
*/
static void parse_cmdline(int argc, char **argv)
{
	short err_flag=FALSE;                 /* error-flag */
	short i_flag=FALSE;                   /* interval-flag */
	short h_flag=FALSE;                   /* homeserver-flag */
	short d_flag=FALSE;                   /* destinationserver-flag */
	short H_flag=FALSE;                   /* hostname-flag */
	short r_flag=FALSE;                   /* retry-flag */
	short opt_flag=FALSE;                 /* option-flag */
	int c;                                /* for getopt() */
	extern int optind, optopt, opterr;    /* for getopt() */
	extern char *optarg;                  /* for getopt() */
	char *dbspace;                        /* dbspacename for DB 'ifmx_user' */

	print_debug(1, "parse_cmdline()");

	/*
	-> ifmx_user -i IntvlSec -h HomeServer -d DestinationServer

		-i MeasurementInterval in seconds
		-h HomeServer (dbservername where the "ifmx_user"-DB will be located)
		-d DestinationServer (dbservername where the users should be counted)
		-H Hostname (hostname where the users should be counted)
	   -r Retries (number of re-connect-attempts after a connection-error)
	*/
	opterr=0;  /* disable automatic usage errors */
	while ((c = getopt(argc, argv, "i:h:d:H:r:")) != -1)
	{
		switch (c)
		{
			case 'i':  /* -i interval */
				if (optarg[0] != '-')
				{
					if (!(S_ifmx_user.i_flag = atoi(optarg)))
						err_flag++;
					i_flag=TRUE;
				}
				else
					err_flag++;
				break;
			case 'h':  /* -h homeserver */
				if (optarg[0] != '-')  
				{
					strcpy(S_ifmx_user.h_flag, optarg);
					h_flag++;
				}
				else
					err_flag++;
				break;
			case 'd':  /* -h destinationserver */
				if (optarg[0] != '-')  
				{
					strcpy(S_ifmx_user.d_flag, optarg);
					d_flag++;
				}
				else
					err_flag++;
				break;
			case 'H':  /* -H Hostname */
				if (optarg[0] != '-')  
				{
					strcpy(S_ifmx_user.H_flag, optarg);
					H_flag++;
				}
				else
					err_flag++;
				break;
			case 'r':  /* -r retries */
				if (optarg[0] != '-')
				{
					if (!(S_ifmx_user.r_flag = atoi(optarg)))
						err_flag++;
					r_flag=TRUE;
				}
				else
					err_flag++;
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
	if ((err_flag) || (!opt_flag) || (!i_flag) || (!h_flag) || (!d_flag) || (!H_flag))
		print_usage(argv[0]);

	/*
		environment variable for the location of DB 'ifmx_user' set ?
	*/
	if ((dbspace = getenv("DBSPACE_IFMX_USER")) != (char *) NULL)
		strcpy(S_ifmx_user.dbspace, dbspace);

	sprintf(Msg, "S_ifmx_user.i_flag: [%d] | S_ifmx_user.h_flag: [%s] "
	             "S_ifmx_user.d_flag: [%s] | S_ifmx_user.H_flag: [%s] "
	             "S_ifmx_user.r_flag: [%d] ",
					 S_ifmx_user.i_flag, S_ifmx_user.h_flag, 
					 S_ifmx_user.d_flag, S_ifmx_user.H_flag,
					 S_ifmx_user.r_flag);
	print_debug(0, Msg);

	print_debug(2, "parse_cmdline()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  print_usage
# Parameters  :  - program-name
# Returnvalues:  --
# Purpose     :  print usage-info and exit program
# ----------------------------------------------------------------------------- 
*/
static void print_usage(char *progname)
{

	print_debug(1, "print_usage()");

	/*
	-> ifmx_user -i IntvlSec -h HomeServer -d DestinationServer

		-i MeasurementInterval in seconds
		-h HomeServer (dbservername where the "ifmx_user"-DB will be located)
		-d DestinationServer (dbservername where the users should be counted)
		-H Hostname (hostname where the users should be counted)
	   -r Retries (number of re-connect-attempts after a connection-error)
	*/

	fprintf(stderr, "\n(%s)\n\n", Revision);
	fprintf(stderr, "Usage: %s -i IntvlSec -h HomeServer -d DestinationServer -H Hostname [-r Retries]\n\n", 
						  progname); 
	fprintf(stderr, "       -i MeasurementInterval in seconds\n");
	fprintf(stderr, "       -h HomeServer (dbservername where the DB 'ifmx_user' will be located)\n");
	fprintf(stderr, "       -d DestinationServer (dbservername where the users should be counted)\n");
	fprintf(stderr, "       -H Hostname (hostname of server where the users should be counted)\n");
	fprintf(stderr, "       -r Retries (number of re-connect-attempts after a connection-error)\n\n");

	print_debug(2, "print_usage()");

	exit(RET_INVAL_USAGE);

}

/*
# ----------------------------------------------------------------------------- 
# Functionname:  print_info
# Parameters  :  - message to display
# Returnvalues:  --
# Purpose     :  print info-message with timestamp on STDOUT
# ----------------------------------------------------------------------------- 
*/
static void print_info(char *msg_txt)
{
	
	get_time();
   fprintf(stdout, "[%04d-%02d-%02d %02d:%02d:%02d]  < %s >\n",
			          S_tm->tm_year, S_tm->tm_mon, S_tm->tm_mday,
                   S_tm->tm_hour, S_tm->tm_min, S_tm->tm_sec, 
						 msg_txt);
	fflush(stdout);

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  print_debug
# Parameters  :  - section_flag (1|2|3)
#                - debug-message
# Returnvalues:  -
# Purpose     :  print debug-message on STDERR if debugging is turned on
# ----------------------------------------------------------------------------- 
*/
static void print_debug(int section_flag, char *debug_msg)
{

	if (!S_ifmx_user.debug_on)
		return;

	if ((section_flag == 1) || (section_flag == 3))
		fprintf(stderr, "\n<Begin DEBUG Information>\n");

	fprintf(stderr, "%s\n", debug_msg);

	if ((section_flag == 2) || (section_flag == 3))
		fprintf(stderr, "<End DEBUG Information>\n\n");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  get_time
# Parameters  :  - pointer to time-structure
# Returnvalues:  -
# Purpose     :  store current time in the time-structure-pointer
# ----------------------------------------------------------------------------- 
*/
static void get_time(void)
{
	print_debug(1, "get_time()");

   time(&Tloc);
   S_tm = localtime(&Tloc);

	S_tm->tm_year+=1900;
	S_tm->tm_mon+=1;

	print_debug(2, "get_time()");

}


/*
# ----------------------------------------------------------------------------- 
# Functionname:  show_dberror
# Parameters  :  - filename
#                - linenumber
#                - functionname
# Returnvalues:  --
# Purpose     :  display SQL-/ISAM-errormessage
# ----------------------------------------------------------------------------- 
*/
static void show_dberror(char *file, int line, char *fktname)
{
	char errmsg[400];

	print_debug(1, "show_dberror()");

	/* error occured ?  */
	if ((SQLCODE != 0) && (SQLCODE != 100))
	{

		get_time();   /* get current time */

		fprintf(stderr, "\n%s\n", LINE);

		/* print error status message */
		fprintf(stderr, "\n<<<<<<<<<<<<<<<<<<<<<<  D A T A B A S E - E R R O R  >>>>>>>>>>>>>>>>>>>>>>\n\n");
  	 	fprintf(stderr, "Time..........: [%02d.%02d.%04d - %02d:%02d]\n",
						    S_tm->tm_mday, S_tm->tm_mon, S_tm->tm_year, 
							 S_tm->tm_hour, S_tm->tm_min);
		fprintf(stderr, "File..........: [%s]\n", file);
		fprintf(stderr, "Line..........: [%d]\n", line);
		fprintf(stderr, "Function......: [%s]\n", fktname);
		fprintf(stderr, "SQL-Error.....: [%d] ",  SQLCODE);
		rgetmsg((short) SQLCODE, errmsg, sizeof(errmsg));
		fprintf(stderr, errmsg, sqlca.sqlerrm);

		/* print additional isam error message */
		if (ISAMCODE != 0)
		{
			rgetmsg((short) ISAMCODE, errmsg, sizeof(errmsg));
			fprintf(stderr, "\nISAM-Error....: [%d] %s\n", 
								 ISAMCODE, errmsg);
		}
		fprintf(stderr, "\n%s\n", LINE);

		EXEC SQL disconnect all;
		print_debug(2, "show_dberror()");
		exit(RET_ERR);

	}

	print_debug(2, "show_dberror()");

}

/* -------------------------------------------------------------------------- */
