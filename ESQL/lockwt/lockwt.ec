static char rcs_header[] = "$Header: /home/eherber/Source/Esql.Local/Lock_Wait/RCS/lockwt.ec,v 1.3 2002/01/24 22:58:50 eherber Exp $";

/*
==============================================================================

********************************************************************************
COPYRIGHT NOTICE                                            
********************************************************************************
lockwt - http://www.herber-consulting.de
Copyright 2002 IT-Consulting Herber  All Rights Reserved.  

lockwt may be used and modified free of charge by anyone so long as
this copyright notice remain intact.  By using this
code you agree to indemnify IT-Consulting Herber from any liability that
might arise from it's use. 

Selling the code for this program without prior written consent is 
expressly forbidden.  In other words, please ask first before you try and
make money off of my program.

Obtain permission before redistributing this software over the Internet or 
in any other medium.  In all cases copyright and header must remain intact.

********************************************************************************

$Header: /home/eherber/Source/Esql.Local/Lock_Wait/RCS/lockwt.ec,v 1.3 2002/01/24 22:58:50 eherber Exp $

$Revision: 1.3 $

$Author: eherber $

$Date: 2002/01/24 22:58:50 $

$Log: lockwt.ec,v $
Revision 1.3  2002/01/24 22:58:50  eherber
1) Copyright added

Revision 1.2  2001/01/22 12:19:28  eherber
1) #ifdef HP added for pstat-structure
2) Environment variable DEBUG renamed to DEBUG_LOCKWT

Revision 1.1  1997/05/26 11:00:50  eherber
Initial revision


purpose    : analyzing lock situations

remarks    : the program can be used with informix version 7.x/9.x

==============================================================================
*/

/*
================================================================================
PROGRAM DESCRIPTION
================================================================================

Usage: lockwt [-r sec]

the program searches thru a pair of sysmaster tables to determine lock 
situations.
lock situations normally result from application design problems (restricted
isolation levels, transaction logic, ...).

normally lock situations are difficult to trace when doing performance 
analysis on production systems, because they are not permanent and change
frequently.

the output of the program reports each user session holding a lock and the
session(s) waiting for this lock to be released.

use the "-r" option to repeat the lock-search in a certain time-interval
(like "onstat -r").
this time interval should be above 5 seconds.


================================================================================
OUTPUT DESCRIPTION
================================================================================

-------------------------------------------------------------------------------
(0) (1)  (2)   (3)   (4)          (5)      (6)    (7)      (8)            (9)
    WAIT SID  :PID   PROCNAME     USERNAME LKTYPE DATABASE:TABLENAME      LKOBJ
-------------------------------------------------------------------------------
 0 -    13900:12303 p_sim_replac abcadm   X      host    :acthdr          row
 1 W    53600:23613 requestd     abcadm          host    :acthdr

Colno Purpose
--------------------------------------------------------------------------------
(0)   reserved for future of versions

(1)   waiting or not waiting, possible values are:
      "-" this session is the holder of the lock and is always listed first
      "W" this session(s) are waiting for the above session 

(2)   session id of this session in the database server

(3)   process id  of the unix-process, remote connections have pid -1

(4)   process name of the unix process. if it is a remote connection 
      (pid = -1) than no process name will be available

(5)   unix user name of this session

(6)   type of lock, possible values are:
      "X" Exclusive Lock
      "S" Shared Lock
      "U" Update Lock
      for additional lock types execute the following sql-statement:
      -> select txt from sysmaster:flags_text where tabname = "syslcktab"

(7)   database name

(8)   table name the lock is on. if it is an index lock and the index is detached
      from the table (has it's own partition number) than the name of that index
      is shown here.

(9)   type of object locked, possible values are:
      "table"  this is a table lock
      "idx"    this is an index key lock
      "page"   this is a page lock
      "row"    this is a row lock
      "???"    this means unknown lockobject

Example (1)
-------------------------------------------------------------------------------
   WAIT SID  :PID   PROCNAME     USERNAME LKTYPE DATABASE:TABLENAME       LKOBJ
-------------------------------------------------------------------------------
 0 -    13900:12303 p_sim_replac abcadm   X      host    :acthdr          row
 1 W    53600:23613 requestd     abcadm          host    :acthdr

in this example session 13900 (process "p_sim_replac") is holding a lock on
a specific row in table "acthdr".
session 53600 is waiting for this lock to be released.

analyze what session 13900 is doing with "onstat -g ses 13900 [-r]".


Example (2)
-------------------------------------------------------------------------------
   WAIT SID  :PID   PROCNAME     USERNAME LKTYPE DATABASE:TABLENAME       LKOBJ
-------------------------------------------------------------------------------
 0 W     3894:   -1 (remote)     eplussv1 X      host    :salhdr          idx
 1 W    17048: 3140 tomnoif      abcadm          host    :salhdr

 0 -    63296:   -1 (remote)     eplussv1 X      host    :sallin_primary_i idx
 1 W     3894:   -1 (remote)     eplussv1        host    :sallin_primary_i  

this example is a little bit more complex.
session 17048 is waiting for session 3894 to release the lock on table salhdr.
but take a look at the second pair of locks. session 3894 is waiting for
session 63296. 
this is a typical escalating lock situation, because session 3894 is holding
a lock another session is waiting for, but session 3894 is also waiting 
for a lock to be released.

analyze what session 63296 is doing with "onstat -g ses 63296 [-r]".

*/

/* -------------------------------------------------------------------------- */

EXEC SQL include dblib.h;
#include <sys/param.h>
#ifdef HP
#include <sys/pstat.h>
#endif
#include <sys/unistd.h>

/* -------------------------------------------------------------------------- */

#define MAX_ARR 500

/* -------------------------------------------------------------------------- */

EXEC SQL begin declare section;

	struct  s_locktab
	{
		int					       step;	
		string                   status[2];
		int		                sid;
		int		                pid;
		string                   user[9];
		string                   lktype[7];
		string                   dbname[9];
		string                   tabname[19];
		string                   lockobj[6];
		int                      partnum;
		int                      rowid;
		int                      keynum;
		int                      lkwait1;
		int                      lkwait2;
		int                      address;
		char                     procname[13];
	} s_lock, arr_lock[MAX_ARR];

EXEC SQL end declare section;

static char revision[] = "$Revision: 1.3 $";
static int title_print=FALSE;
static int arr_pos=0;
char progname[100];             /* holds progname (argv[0]) */
char sesflags[3];
int  debug=FALSE;               /* debug flag */

/* -------------------------------------------------------------------------- */

int main(int, char **);
static void search_locks(void);
static void find_locks(int);
static void show_lock(struct s_locktab *);
static void clean_up(void);
static int print_usage(void);

/* -------------------------------------------------------------------------- */

int main(argc, argv)
	int argc;
	char **argv;
{
	EXEC SQL begin declare section;
	char v_connect_str[81];
	EXEC SQL end declare section;
	char *ifx_server;
	short r_flag=FALSE;
	short opt_flag=FALSE;
	short err_flag=FALSE;
	int   num_of_sec=0;
	int   c;
	extern char *optarg;
	extern int optind, optopt, opterr;

	/* save program name */
	strcpy(progname, argv[0]);

	/* set function pointer to cleanup function */
	pf = clean_up;

	/* 
		parse the command options for correct syntax
		Usage:

		-> lockwt [-r sec]
					  -r repeat every num_of_sec
	*/
	opterr=0;  /* disable automatic usage errors */
	while ((c = getopt(argc, argv, "r:")) != -1)
	{
		switch (c)
		{
			case 'r':  /* -r repeat every num_of_sec */
				if (optarg[0] != '-')  
				{
					num_of_sec=atoi(optarg);
					r_flag++;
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

	if (err_flag)
		print_usage();

	/* debug env variable set ? */
	if (getenv("DEBUG_LOCKWT") != NULL)
	{
		fprintf(stdout, "running in debugging mode...\n");
		fflush(stdout);
		debug=TRUE;
	}

	/* informixserver env variable set ? */
	if ((ifx_server = getenv("INFORMIXSERVER")) == NULL)
	{
		fprintf(stderr, "\nEnvironment variable INFORMIXSERVER not set !\n");
		exit(1);
	}

	/* connect to database server */
	sprintf(v_connect_str, "sysmaster@%s", ifx_server);
	EXEC SQL connect to :v_connect_str as "prod_server";
	dberror("connect to \"prod_server\"");

	/*
		trace optimizer decisions if variable is set 
	*/
	if (getenv("EXPLAIN_ON") != NULL)
	{
		EXEC SQL set explain on;
		dberror("set explain on");
		print_info("set explain on...");
	}

	/* set isolation level */
	EXEC SQL set isolation to dirty read;
	dberror("set isolation");

	if (r_flag)
	{
		fprintf(stdout, "Starting [%s] repeating every [%d] seconds...\n\n", 
					progname, num_of_sec);
		fflush(stdout);
	}

	/*
		build endless loop and search for locks in
		specified time interval
	*/
	for (;;)
	{
		/*
			search for sessions waiting for
			locks to be released
		*/
		title_print=FALSE;
		search_locks();

		/*
			exit loop, if no -r (repeat) option given
		*/
		if (!r_flag)
			break;

		sleep(num_of_sec);  /* sleep specified number of seconds */
	}



	/* disconnect all sessions */
	EXEC SQL disconnect all;
	dberror("disconnect all");

	exit(0);

}

/* -------------------------------------------------------------------------- */

static void search_locks(void)
{
	static int is_prep1=FALSE;
	static int is_prep2=FALSE;
	char status;
	int count=0;
	int i=0;

	/* 
		try to drop temporary table if exists
		otherwhise ignore statement error
		no error checking is performed
	*/
	EXEC SQL drop table eh_temp1;

	/*
		searching for sessions which hold locks that forces
		other sessions to wait for 
	*/
	if (!is_prep1)
	{
		strcpy(sqlstmt, "select txp.owner, ft.txt, lck.partnum, lck.rowidr, "
							 "lck.keynum, rst.lkwait "
			             "from sysrstcb rst, syslcktab lck, systxptab txp, flags_text ft "
			             "where rst.lkwait = lck.address "
			             "and   lck.owner  = txp.address "
			             "and   lck.type   = ft.flags "
			             "and   ft.tabname = \"syslcktab \""
			             "into temp eh_temp1 with no log");

		EXEC SQL prepare p_eh_temp1 from :sqlstmt;
		dberror(sqlstmt);

		is_prep1=TRUE;
	}

	EXEC SQL execute p_eh_temp1;
	dberror("execute p_eh_temp1");

	/*
		select additional information to these locks
	*/
	if (!is_prep2)
	{
		strcpy(sqlstmt, "select unique rst.sid, scb.pid,  rst.username, "
							  "t1.txt, t1.partnum, t1.rowidr, t1.keynum, "
					        "t1.lkwait, rst.lkwait, rst.address "
		                 "from sysrstcb rst, sysscblst scb, eh_temp1 t1 "
		                 "where rst.scb = scb.address "
			              "and   rst.address = t1.owner");

		EXEC SQL prepare p_lock_0 from :sqlstmt;
		dberror(sqlstmt);

		EXEC SQL	declare c_lock_0 cursor for p_lock_0;
		dberror("declare c_lock_0");

		/*
			if we don't re-prepare this statement error number
			-710 (table has been dropped, altered or renamed)
			will be returned by second open of cursor "c_lock_0"
		*/
		/*
		is_prep2=TRUE;
		*/
	}

	EXEC SQL open c_lock_0;
	dberror("open c_lock_0");

	/* 
		for every session that holds a lock
		another session waits for
	*/
	for (;;)
	{

		EXEC SQL fetch c_lock_0 
			into :arr_lock[arr_pos].sid,
				  :arr_lock[arr_pos].pid,
				  :arr_lock[arr_pos].user,
				  :arr_lock[arr_pos].lktype,
				  :arr_lock[arr_pos].partnum,
				  :arr_lock[arr_pos].rowid,
				  :arr_lock[arr_pos].keynum,
				  :arr_lock[arr_pos].lkwait1,
				  :arr_lock[arr_pos].lkwait2,
				  :arr_lock[arr_pos].address;

		dberror("fetch c_lock_0");
		if (SQLCODE == SQLNOTFOUND)  /* exit loop if no further rows */
			break;

 		/* 
			show lock information on screen 
		*/
		arr_lock[arr_pos].step = 0;
		show_lock(&arr_lock[arr_pos]); 

		/*
			search for sessions waiting for this lock
		*/
		find_locks(arr_lock[arr_pos].address);
			
		fprintf(stdout, "\n");

		count++;  
		arr_pos++;

	} 
	
	/* close cursor */
	EXEC SQL close c_lock_0;
	dberror("close c_lock_0");

	/*
		print info message if no locking situations
		have been found
	*/
	if (count == 0)
	{
		fprintf(stdout, "no lock situations found...\n");
		fflush(stdout);
	}

	if (debug)
	{
		fprintf(stdout, "\n\nLock Summary.....\n\n");
		for (i=0; i < arr_pos; i++)
			show_lock(&arr_lock[i]);
	}

}

/* -------------------------------------------------------------------------- */

/*
	searching for sessions that are waiting 
	on a specific lock to be released
*/
static void find_locks(v_address)
	EXEC SQL begin declare section;
		parameter int v_address;
	EXEC SQL end declare section;
{
	static int is_prep=FALSE;

	/* 
		searching for sessions that are waiting on a specific transaction
		(-> :v_address) to release locks they wait for
		e.g. locks on the same step
	*/
	if (!is_prep)
	{
		strcpy(sqlstmt, "select rst.sid, scb.pid, rst.username, "
							 "       ft.txt, lck.partnum, lck.rowidr, lck.keynum, "
						    "       rst.lkwait, rst.address "
			             "from  sysrstcb rst, sysscblst scb, syslcktab lck, "
							 "      systxptab txp, flags_text ft "
			             "where rst.scb     = scb.address "
							 "and   txp.owner   = ? "
							 "and   rst.lkwait  = ? "
			             "and   txp.address = lck.owner "
			             "and   rst.lkwait  = lck.address "
			             "and   lck.type    = ft.flags "
			             "and   ft.tabname  = \"syslcktab\"");

		EXEC SQL prepare p_lock_1 from :sqlstmt;
		dberror(sqlstmt);

		EXEC SQL declare c_lock_1 cursor for p_lock_1;
		dberror("declare c_lock_1");
	}

	/*
		open cursor
	*/
	EXEC SQL open c_lock_1 using :v_address, :arr_lock[arr_pos].lkwait1;
	dberror("open c_lock_1");

	/* fetch thru result set */
	for (;;)
	{
		EXEC SQL fetch c_lock_1 
			into :s_lock.sid,
				  :s_lock.pid,
				  :s_lock.user,
				  :s_lock.lktype,
				  :s_lock.partnum,
				  :s_lock.rowid,
				  :s_lock.keynum,
				  :s_lock.lkwait2,
				  :s_lock.address;

		dberror("fetch_c_lock_1");
		if (SQLCODE == SQLNOTFOUND)  /* exit loop if no further rows */
			break;

		/*
			copy structure s_lock into
			array arr_lock[]
		*/
		arr_pos++;
		memcpy(&arr_lock[arr_pos], &s_lock, sizeof(s_lock));

		/*
			show lock information on screen 
		*/
		arr_lock[arr_pos].step = 1;
		show_lock(&arr_lock[arr_pos]);

	}

	/* close cursor */
	EXEC SQL close c_lock_1;
	dberror("close c_lock_1");


}

/* -------------------------------------------------------------------------- */

/* 
	show lock information on screen
*/
static void show_lock(p_lock)
	EXEC SQL begin declare section;
		struct s_locktab *p_lock;
	EXEC SQL end declare section;
{
	static int is_prep=FALSE;
#ifdef HP
	struct pst_status pst;
	struct pst_status pst;
#endif 
	char s_rowid[20];
	int len=0;

	/*
		get process name if this is not
		a remote process (pid != -1)
	*/
	if (p_lock->pid != -1)
	{
#ifdef HP
		if (pstat_getproc(&pst, sizeof(pst), (size_t)0, p_lock->pid) != -1)
			strncpy(p_lock->procname, pst.pst_ucomm, 12);
		else
		{
			fprintf(stdout, "*** Process waiting for this already gone ***\n");
			return;
		}
#endif
		strcpy(p_lock->procname, "Unknown");
	}
	else
		strcpy(p_lock->procname, "(remote)");

	/*
		prepare statements if not already done
	*/
	if (!is_prep)
	{
		EXEC SQL
			prepare p_tab from "select dbsname, tabname from systabnames where partnum = ?";
		dberror("prepare p_tab");

		is_prep=TRUE;
	}

	/*
		get information from systabnames
	*/
	EXEC SQL 
		execute p_tab 
			into :p_lock->dbname, 
				  :p_lock->tabname 
			using :p_lock->partnum;
	dberror("execute p_tab");
	if (SQLCODE == SQLNOTFOUND)
		strcpy(p_lock->tabname, "UNKNOWN");

	/*
		determine if session is waiting for a lock
		to be released (lkwait != 0) or not
	*/
	if (p_lock->lkwait2 == 0)
		strcpy(p_lock->status, "-");
	else
		strcpy(p_lock->status, "W");

	/*
		print additional information only for 
		the session holding the lock
	*/ 
	if (p_lock->step > 0)
	{
		strcpy(p_lock->lktype, "");
		strcpy(p_lock->lockobj, "");
	}
	else
	{
		/* 
			determine kind of lock
			1) zero  
			   -> table lock
         2) two zeros at end 
			   -> page  lock
			3) no zero at end
			   -> row lock
			4) more than six digits
			   -> index lock
		*/
		sprintf(s_rowid, "%x", p_lock->rowid);
		len = strlen(s_rowid)-1;

		if (p_lock->rowid == 0)
			strcpy(p_lock->lockobj, "table");

		else if (p_lock->keynum > 0)
			strcpy(p_lock->lockobj, "idx");

		else if ((s_rowid[len] == '0') && (s_rowid[len-1] == '0'))
			strcpy(p_lock->lockobj, "page");

		else if (s_rowid[len] != '0') 
			strcpy(p_lock->lockobj, "row");

		else
			strcpy(p_lock->lockobj, "???");

	}

	/*
		print header if not already done
	*/
	if (!title_print)
	{
		fprintf(stdout, "\n----------------------------------------------------"
							 "----------------------------------");
		fprintf(stdout, "\n   WAIT SID  :PID   PROCNAME     USERNAME LKTYPE "
							 "DATABASE:TABLENAME          LKOBJ\n");
		fprintf(stdout, "------------------------------------------------------"
							 "--------------------------------\n");
		title_print=TRUE;
	}

	/*
	   print detail information about a session/lock
	*/
	fprintf(stdout, "%2d %-4s %5d:%5d %-12s %-8s %-6s %-8s:%-18s %-5s\n",
						 p_lock->step, 
						 p_lock->status,
						 p_lock->sid,
						 p_lock->pid,
						 p_lock->procname,
						 p_lock->user,
						 p_lock->lktype,
						 p_lock->dbname,
						 p_lock->tabname,
						 p_lock->lockobj);

	fflush(stdout);

}

/* -------------------------------------------------------------------------- */

/* clean up function */
static void clean_up(void)
{
}

/* -------------------------------------------------------------------------- */

/* print program usage options */
static int print_usage(void)
{

	fprintf(stderr, "\n(%s)\n\n", revision);
	fprintf(stderr, "Usage: %s [-r sec]\n", progname);
	fprintf(stderr, "\n");

	exit(1);

}

/* -------------------------------------------------------------------------- */
