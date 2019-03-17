/*
	Module: @(#)Include dbweb.h 1.21@(#)

	DBWEB main include file
	
*/
#ifndef FALSE
	#define FALSE 0
#endif
#ifndef TRUE
	#define TRUE 1
#endif

#include "config.h"

/* remove debug to turn debug output off */
#define DEBUG 
#undef DEBUG

/*How do we monitor*/
#define DBW_DBWEBD

#ifndef DBWEB_H  /* To handle multiple includes */
	#define DBWEB_H

	#include <netdb.h>
	/* HP seems not to set this */
	#ifndef MAXHOSTNAMELEN 
		#define MAXHOSTNAMELEN  256
	#endif

	#define DBW_MAXLEN        160
	#define DBW_DBSQLHOST     "sqlhosts"
	#define DBW_FSTUB         "dbweb"
	#define DBW_NOWARNNOTIFY  0
	#define DBW_MAXPARAMS     8      /* Max number of command line parameters */
	#define DBW_PARAMLEN      256
	#define DBW_LINELGTH      100
	#define DBW_INDENT        8
	#define DBW_BUFFSIZE      65536
	#define DBW_BIGWIDTH      80
	#define DBW_WEEWIDTH	  100 - DBW_BIGWIDTH

	/* Exit codes */
	#define DBW_ERR_PARAMETER     1
	#define DBW_ERR_MEMALLOC      2
	#define DBW_ERR_FILENF        3
	#define DBW_ERR_ENVNF         4
	#define DBW_ERR_EAUTH         5
	#define DBW_ERR_HOSTINFO      6
	#define DBW_ERR_NODBWEBD      7

	/* Entity Types */
	#define DBW_ONSTAT    "U"
	#define DBW_SQLCMD    "Z"
	#define DBW_SQLRUN    "z"
	#define DBW_DB        "D"
	#define DBW_DBS       "C"
	#define DBW_TAB       "T"
	#define DBW_PROC      "P"
	#define DBW_TRIG      "G"
	#define DBW_VIEW      "V"
	#define DBW_IDX       "I"
	#define DBW_col       "c"
	#define DBW_trig      "g"
	#define DBW_idx       "i"
	#define DBW_proc      "p"
	#define DBW_const     "r"
	#define DBW_constidx  "s"
	#define DBW_tab       "t"
	#define DBW_view      "v"
	#define DBW_role      "o"

	#define DBW_TABLE      1
	#define DBW_COLUMN     2
	#define DBW_PROCEDURE  3


	/*
		Could set Informix ones but better not, but inherit them
		if possible
	*/
	#define DBW_NAMESIZE  128
	#define DBW_USERSIZE   34

	#define DBW_SERV_SIZE  DBW_NAMESIZE   /* Server    */
	#define DBW_TABLE_SIZE DBW_NAMESIZE   /* Table     */
	#define DBW_OWNER_SIZE DBW_USERSIZE   /* Owner     */
	#define DBW_DBS_SIZE   DBW_NAMESIZE   /* Dbspace   */
	#define DBW_CON_SIZE   DBW_NAMESIZE   /* Conntype  */
	#define DBW_SQL_SIZE   8192           /* Dbspace   */
	#define DBW_HOST_SIZE  MAXHOSTNAMELEN /* Service   Max length from stds */
	#define DBW_SRVC_SIZE  256            /* Service   Max length from stds */
	#define DBW_SQLSTR     1024

	/*
		defines for tracking items in the passed parameters
		listing
	*/

	#define DBW_USERNAME        0
	#define DBW_PASSWORD        1

	#define DBW_PID             0
	#define DBW_PINST           1
	#define DBW_PDBNAME         2
	#define DBW_PENTTYPE        3
	#define DBW_PENTNAME        4
	#define DBW_PMONITOR        5

	typedef struct
	{
		char ifxsrv[DBW_SERV_SIZE+1];
		char ifxctype[DBW_CON_SIZE+1];
		char host[MAXHOSTNAMELEN];
		char ifxserv[DBW_SRVC_SIZE+1];
	} server;

	/*
		The only global variables 
	*/
	short   numparams;    /* The No of parameters from the command line */
	short   currentcols;  /* The current table column setting           */
	short	nested; 	  /* Nesting depth of tables */

	/*
		Effectively the Perl named pair
	*/
	typedef struct
	{
		char  name[DBW_SERV_SIZE+1];
		char  value[DBW_PARAMLEN];
	} cmdline;

 	cmdline *params[DBW_MAXPARAMS];

	/*
		OK all the noddy stuff to keep the compiler happy
	*/
	void chkaccess(void);
	void chkflags(short flags, char *logstr);
	void closeconnect(void);
	void colperms(char *p_tabname);
	void dbperms(void);
	void dbsflags(short flags, char *logstr);
	void dbssum(char *p_dbname);
	void disp_err(char *sqlstmt,short errflag);
	void entfrag(char *entname, short enttype);
	void enttrigsum(int p_tabid);
	void format_view(char *fulltext);
	void format_trigger(char *fulltext);
	void format_procedures(char *fulltext);
	void getcon(char *lsqlhosts);
	void getconstrcol(char *p_constrname);
	void getconstrchk(char *p_constrname);
	void getconstrref(char *p_constrname);
	void getconst(void);
	void getdb(void);
	void getdbent(void);
	void getentchunks(char *p_dbspace, short outopt);
	void getdbsum(void);
	void getidxline(int p_tabid, char *p_idxname, short outopt);
	void getuser(void);
	void html_close(void);
	void html_conline(short conntype);
	void html_cntent(short linesize, char *enttype, int entid, short disptype);
	void html_cwrite(void);
	void html_disp_nav(short linesize, char *line, short disptype);
	void html_disp_nav_ent(short linesize, char *line, short disptype, char *enttype, char *entname);
	void html_dispauth(short width,short enttype, char *auth);
	void html_dispnum(short linesize,int line, short disptype);
	void html_dispstr(short linesize,char *line, short disptype);
	void html_line(short status);
	void html_line_centre(short status);
	void html_ent_nav(void);
	void html_ent_sum(char *enttype, int cnt);
	void html_ent_title(void);
	void html_entdisp(char *enttype, int entid, char *entname);
	void html_error(char *errstr);
	void html_header(char *title);
	void html_layout(short layout);
	void html_navimg(char *urlstr, char *navstr);
	void html_navline(char *urlstr, char *navstr);
	void html_separator(void);
	void html_start_page(char *title);
	void html_start_tab(short colnum);
	void html_start_tab_width(short colnum, short width);
	void html_stop_page(void);
	void html_stop_tab(void);
	void html_tabline(void);
	void html_title(char *title);
	void logmode(short flags, char *logstr);
	void nametrim(char *totrim, int entlen);
	void newuser(void);
	void paramadd(short id);
	void procperms(int p_procid);
	void tabbusy(char *p_dbname, char *p_tabname);
	void tabdbs(char *p_dbname, char *p_tabname);
	void strtidy(char *totrim, int entlen);
	void tabperms(char *p_tabname);

	int	checkit(char *sqlstmt, short errcon);
	int entcnt(char *p_enttype, int p_entid);
	int entcntidx(char *p_idxname);
	int	realerror(void);
	int realidx(char *p_entname, char *p_tabname);
	int realtab(char *p_entname, char *p_enttype);
	int userset(char *p_line);

	short dbserver(void);
	short dbconnect(void);
	short dblevel(void);
	short dbmonitor(char *sqlhosts);
	short entlevel(void);
	short getdbssum(void);
	short getprocedure(void);
	short gettabcols(void);
	short gettrigger(void);
	short gettabidx(short option);
	short gettabconst(void);
	short gettabidx(short option);
	short gettabsum(void);
	short getview(void);
	short havesqlcmd(void);
	short makeconnect(void);
	short roleperms(char *p_rolename);

	char *cnvrt_sql(char *sqlstr,int coltypeno, int col_length, short nullit);
	char *stripowner(char *dest, char *src);

#endif



