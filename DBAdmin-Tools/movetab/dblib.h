/*
==============================================================================
$Header$

$Revision$

$Author$

$Date$

$Log$

purpose    : 

remarks    : --

==============================================================================
*/

#include <stdio.h>
#include <errno.h>
#include <fcntl.h>
#include <stdlib.h>
#include <unistd.h>
#include <time.h>
#include <signal.h>
#include <string.h>
#include <ctype.h>
#include <pwd.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/utsname.h>

EXEC SQL include sqlca ;
EXEC SQL include sqlda ;
EXEC SQL include sqlhdr ;
EXEC SQL include sqlstype ;
EXEC SQL include sqltypes ;
EXEC SQL include datetime ;
EXEC SQL include decimal ;
EXEC SQL include varchar ;
EXEC SQL include locator ;


/* -------------------------------------------------------------------------- */

EXEC SQL define CNULL ((char) NULL);
EXEC SQL define MAX_COLS 500;
EXEC SQL define TABLE_NOT_EXISTS -206;
EXEC SQL define NOT_IN_TRANS -255;
EXEC SQL define DUP_REC -239;
EXEC SQL define UNIQ_CONSTR_VIO -268;
EXEC SQL define SERVER_BUSY -439;
EXEC SQL define MAX_CHAR_WIDTH 256;

EXEC SQL define MAX_STRING 10000;
EXEC SQL define MAX_COMMIT 1000;
EXEC SQL define MAX_LEN 18;
EXEC SQL define MAX_IDX 30;
EXEC SQL define IDX_IN_DB  -316;
EXEC SQL define IDX_ON_COL -350;
EXEC SQL define TABLE_EXISTS -310;
EXEC SQL define SYN_EXISTS -390;
EXEC SQL define REF_NOT_FOUND -296;
EXEC SQL define PRIM_KEY_EXISTS -704;
EXEC SQL define EQUAL_CONSTR_EXISTS -577;
EXEC SQL define DB_NOT_EXISTS -329;
EXEC SQL define PROC_EXISTS -673;

#define STRICH "--------------------------------------------------"\
               "----------------------------"
#define SPACE ' '

#define TRUE 1
#define FALSE 0

#define UNLOAD_OK 0
#define STRCMP_OK 0        /* for strcmp function */

#define COUNT_DIFFER  2000
#define FILE_NOT_OPEN 2001

#define dberror(s)   show_dberror(__FILE__, __LINE__, s)
#define ISAMCODE (sqlca.sqlerrd[1])

/* -------------------------------------------------------------------------- */

EXEC SQL begin declare section;

	char sqlstmt[MAX_STRING];    /* sql statement text */
	char hsqlstmt[MAX_STRING];   /* sql statement text */

	struct systables_s 
	{
  		string   tabname[19] ;
  		string   owner[9] ;
  		long     partnum ;
  		long     tabid ;
  		int      rowsize ;
  		int      ncols ;
  		int      nindexes ;
  		long     nrows ;
  		long     created ;
  		long     version ;
  		char     tabtype[2] ;
  		char     locklevel[2] ;
  		long     npused ;
  		long     fextsize ;
  		long     nextsize ;
  		int      flags ;
  		string   site[19] ;
  		string   dbname[19] ;
	} s_st;  /* for storing "systables" information */

	struct sysindexes_s 
	{
  		string   idxname[19] ;
  		string   owner[9] ;
  		long     tabid ;
  		char     idxtype[2] ;
  		char     clustered[2] ;
  		int      part[16];
  		int      levels ;
  		long     leaves ;
  		long     nunique ;
  		long     clust ;
	} s_si;  /* for storing "sysindexes" information */

	struct sysconstraints_s
	{
		int		constrid;
		string 	constrname[19];
		string  	owner[9];
		int   	tabid;
		string  	constrtype[2];
		string  	idxname[19];
	}  s_constr;  /* for storing "sysconstraints" information */

	struct sysdefaults_s
	{
		int		tabid;
		short		colno;	
		string	type[2];
		string	xdefault[257];
	} s_sd;  /* for storing "sysdefaults" information */

	struct sysfragments_s
	{
		string   fragtype[2];
		int		tabid;
		string   indexname[19];
		short		colno;	
		int		partn;
		string   strategy[2];
		string   location[2];
		string   servername[19];
		int		evalpos;
		loc_t		exprtext;
		loc_t		exprbin;
		loc_t		exprarr;
		int		flags;
		string   dbspace[19];
	} s_sf;  /* for storing "sysfragments" information */

	struct sysdatabases_s
	{
		string	name[19];
		int		partnum;	
		string	owner[9];
		date		created;
		int		is_logging;
		int		is_buff_log;
		int		is_ansi;
		int		is_nls;
		short		flags;
	} s_sdb;  /* for storing "sysmaster:sysdatabases" information */

	struct sysusers_s
	{
		string	username[9];
		string	usertype[2];
		short		priority;
		string	passsword[17];
	} s_su;  /* for storing "sysusers" information */


	struct sysroleauth_s
	{
		string	rolename[9];
		string	grantee[9];
		string	is_grantable[2];
	} s_sra;  /* for storing "sysroleauth" information */

EXEC SQL end declare section;

char msg[200];               /* message text variable for print_info()        */
char dbg[MAX_STRING];        /* debug message */
time_t tloc;                 /* for processing date and time                  */
struct tm *s_tm;             /* for processing date and time                  */

char modul[100];             /* modul filename */
char function[MAX_STRING];   /* sql statement that failed */
int lineno;                  /* line number */
int sql_err;                 /* sql error */
int isam_err;                /* isam error */
int debug_on;          		  /* debugging on/off */

/* -------------------------------------------------------------------------- */

void my_sighandler(int);
void start_info(void);
void finish_info(void);
void get_time(void);
void print_info(char *);
void print_debug(int, char *);
int unload_dbaccess(char *, char *, char *, int, int *);
int unload(char *, char *, char *, int, int *);
int do_dbschema(char *, char *, char *);
int show_dberror(char *, int, char *);
int do_gzip(char *);
void (* pf)(void);

/* -------------------------------------------------------------------------- */
