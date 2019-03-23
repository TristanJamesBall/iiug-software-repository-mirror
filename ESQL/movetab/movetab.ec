static char rcs_header[] = "$Header: /home/eherber/Source/Esql.Local/Move_Tab/RCS/movetab.ec,v 1.44 2002/01/24 23:00:45 eherber Exp $";

/*
==============================================================================

********************************************************************************
COPYRIGHT NOTICE                                            
********************************************************************************
movetab - http://www.herber-consulting.de
Copyright 2002 IT-Consulting Herber  All Rights Reserved.  

movetab may be used and modified free of charge by anyone so long as
this copyright notice remain intact.  By using this
code you agree to indemnify IT-Consulting Herber from any liability that
might arise from it's use. 

Selling the code for this program without prior written consent is 
expressly forbidden.  In other words, please ask first before you try and
make money off of my program.

Obtain permission before redistributing this software over the Internet or 
in any other medium.  In all cases copyright and header must remain intact.

********************************************************************************

$Header: /home/eherber/Source/Esql.Local/Move_Tab/RCS/movetab.ec,v 1.44 2002/01/24 23:00:45 eherber Exp $

$Revision: 1.44 $

$Author: eherber $

$Date: 2002/01/24 23:00:45 $

$Log: movetab.ec,v $
Revision 1.44  2002/01/24 23:00:45  eherber
1) Copyright added

Revision 1.43  2001/01/22 13:41:18  eherber
1) Support for IDS.2000 (traditional datatypes) added
2) Enhancements for 'mode ansi' databases added

Revision 1.42  1999/11/09 17:45:39  eherber
1) Version 1.41 overwritten. Use this Version (1.42) !!!

Revision 1.40  98/12/07  13:12:57  13:12:57  eherber (Eric Herber)
1) Bugfix: double execution of function grant_priv() removed when 
           option "-C" is given
           call function "create_taget_db()" if option "-C" is given
           and target-DB does not exist

Revision 1.39  98/12/07  11:42:53  11:42:53  eherber (Eric Herber)
1) Changes from version 1.32.1.4 to 1.32.1.6 merged into this version
   - recognize EXPLAIN_ON environment variable
   - new program option "-C" store create taget-tabe directyl when storing
     a delayed job

Revision 1.38  98/11/26  09:42:26  09:42:26  eherber (Eric Herber)
1) rcsmerge done, changes between 1.32.1.3/1.32.1.4 included in this version
   -> change was bugfix for sysmaster:systabinfo-select for fragmented tables

Revision 1.37  98/10/13  18:53:47  18:53:47  eherber (Eric Herber)
1) Bugfix: Function get_sm_info()
           - Change from previous version enhanced to support fragmented
             tables.
2) system-pagesize will not be a fixed value of 2K, it will be read
   from table sysmaster:sysshmvals.sh_pagesize

Revision 1.36  98/10/13  17:54:37  17:54:37  eherber (Eric Herber)
1) Function get_sm_info():
   -> select on tables systabinfo/systabnames will be done with the 
      partition number from systables which is already stored in
      structure "s_st". 
      This more performant on large systems with many databases/tables.

Revision 1.35  98/10/13  17:03:56  17:03:56  eherber (Eric Herber)
1) program option "-n" (no drop table/create synonym) removed
   - by default the table will not be dropped anymore
   - only if the new option "-S" is given, the table will be dropped and
     the synonym will be created
   This change was necessary because the old behaviour was to dangerous.
   In most situations "movetab" will be used to duplicate a table on a
   second system without loosing the original table.

Revision 1.34  98/09/30  14:57:03  14:57:03  eherber (Eric Herber)
1) Bugfix: Call to function dberror() removed if NOT_IN_TRANS (-255) is received
           after "commit work"

Revision 1.33  98/09/29  10:26:00  10:26:00  eherber (Eric Herber)
1) Sourcecode split between "normal" movetab and special EPLUS version for
   enterprise-replication

Revision 1.32  98/09/28  15:18:54  15:18:54  eherber (Eric Herber)
1) Bugfix: connection changed from "dbsrv_source" to "dbsrv_target" before
           creating default-constraints
2) Movetab-Description enhanced
3) -164 error recovery for blobs removed

Revision 1.31  98/08/20  12:41:23  12:41:23  eherber (Eric Herber)
1) Complete table fragmentation scheme is taken to target table
   if option "-F" is given, not only detached indexes


Revision 1.30  98/08/17  10:23:35  10:23:35  eherber (Eric Herber)
1) Bugfix: Column "frag_flag" must be listed in insert-statement
           otherwise the default ('N') will be used
   Some debugging messages enhanced

Revision 1.29  98/08/06  15:42:42  15:42:42  eherber (Eric Herber)
1) Bugfix: make_col_list() must be called for reference- and 
           referenced table
           check for "dbsrv_equal" in completely moved to function
           set_connect()
2) Re-Read Blob-Data  if error number -604/-164 (incorrect blobtimestamp)
   is received 
3) Grant DB-Privileges only if "-g" option is given, allocate sql
   statements in dynamic array
4) Detach Indexes if Option "-F" (Fragmentation) is given to movetab

Revision 1.28  98/07/23  10:30:32  10:30:32  eherber (Eric Herber)
1) Environment variable DBSRV_MOVETAB added which point to the
   location "db@db_srv" where table "movetab_status" is located
2) Function "connect_dbsrv()" changed completely
3) Function "set_connect()" changed, no connection-switch occurs
   if current-connection equals requested-connection
4) Target-DB will be created if it does not exists, DB-privileges
   will be granted according to dictionary-table "sysusers"
5) Role-Permissions will be transfered to the target-table

Revision 1.27  98/07/10  13:33:50  13:33:50  eherber (Eric Herber)
1) Several enhancements for Enterprise-Replication
   (command option "-E") added:
   -> generate all indexes/constraints before data transfer
   -> generate referential constraints in disabled mode
   -> no exclusive lock on target table during data transfer
   -> ignore "duplicate row"-errors during insert in target table
   These enhancements have been necessary because ER and movetab
   should write concurrently to the table.
   This is a performance requirement, otherwise we have to suspend
   the slave server during the movetab-synchronization which 
   results in the risk that ER has a (too) big backlog to process
   after resuming the slave server.
2) Bugfix: lock mode set to 5 before trying to fetch outstanding 
           jobs from table "movetab_status"

Revision 1.26  98/02/05  15:48:36  15:48:36  eherber (Eric Herber)
1) sysmaster-select for getting ti_npused/ti_nrows corrected
   -> database-name added

Revision 1.25  97/12/04  12:17:05  12:17:05  eherber (Eric Herber)
1) Table "movetab_status" expanded with columns:
   -> "grant_priv"  grant privileges Y/N (-g flag)
   -> "er_flag"     replication flag Y/N (-E flag)
   This information will be used when the job is executed in
   batch mode.

Revision 1.24  97/12/03  17:27:24  17:27:24  eherber (Eric Herber)
1) Bugfix: change in parsing command options
           -> if "-E" is given, no "-d", "-g", "-n" is allowed
                 "-E" includes the above options

Revision 1.23  97/12/03  17:09:17  17:09:17  eherber (Eric Herber)
1) Option "-E" added for Enterprise-Replication
   (job is stored, remote-table is created, no rows are transferred,
    job can later be execute withe "movetab -b")
2) Bugfix: array "arr_idx_col" will be saved and later restored in
           function "gen_ref"

Revision 1.22  97/11/25  18:25:44  18:25:44  eherber (Eric Herber)
1) getenv for environment variable ISOLATION_LEVEL added

Revision 1.21  97/10/23  15:59:10  15:59:10  eherber (Eric Herber)
1) support for in-table-blobs added, with the following exceptions:
   - only blobs inside the table are supported
   - only small blobs are supported (because locating in memory)

Revision 1.20  1997/09/18 15:36:27  xherb01
1) new flag "-g" (grant permissions) added
   the two new functions "grant_priv()" and "get_col_priv" will preserve
   the table/column permissions on the moved table if flag "-g" is given

Revision 1.19  1997/09/09 12:03:45  xherb01
1) support for databases "mode ansi" added

Revision 1.17  97/04/02  17:02:42  17:02:42  eherber (Eric Herber)
1) transaction tracker calls added, only enable if 
   env.variable TT_MODE is set (export TT_MODE=1)

Revision 1.16  97/04/01  16:05:35  16:05:35  eherber (Eric Herber)
1) cosmetic changes in usage-output

Revision 1.15  97/03/11  23:13:40  23:13:40  eherber (Eric Herber)
1) owner added to "create synonym"-statement
a) column retries rearranged in "create table movetab_status"

Revision 1.14  97/03/10  12:50:26  12:50:26  eherber (Eric Herber)
1) BUGFIX: elements of struct "s_mt" defined in table-column order

Revision 1.13  97/03/07  13:27:28  13:27:28  eherber (Eric Herber)
1) no connect to "dbsrv_target" in connect_dbsrv(), if in delay mode
2) job info will be showed twice in batch_mode (stdout and redirect stdout)

Revision 1.12  97/03/05  15:40:36  15:40:36  eherber (Eric Herber)
1) command line options and parsing added
2) new feature "-d" option for storing delayed job(s)
3) new feature "-n" option for restricting 
   drop table/craeate synonym added

Revision 1.11  97/03/03  12:12:57  12:12:57  eherber (Eric Herber)
1) BUGFIX for dberror() function
   define of global var changed from
   "char function[50]" to "char function[MAX_STRING]"

Revision 1.10  97/02/28  11:21:10  11:21:10  eherber (Eric Herber)
1) ansi-style function declaration added
2) some functions moved to dblib.ec

Revision 1.9  97/02/27  11:14:04  11:14:04  eherber (Eric Herber)
1) check for existing constraints added 
   - default constraints (check_default)
   - check   constraints (gen_check)
   - unique  constraints (gen_prim_uniq)
   - primary constraints (gen_prim_uniq)
   - foreign constraints (gen_ref)
   the existing constraints will be created on the target table

Revision 1.8  97/02/20  16:10:29  16:10:29  eherber (Eric Herber)
1) bugfix in function "do_perf_enh()"
   the statements have to be applied to both dbsrv_connections
   - dbsrv_source and dbsrv_target
   otherwise "lock mode, buffered log, dirty read..." is not set 
   for the second connection

Revision 1.7  97/01/24  09:25:28  09:25:28  eherber (Eric Herber)
1) DEFAULT_DB set to host

Revision 1.6  97/01/21  12:00:44  12:00:44  eherber (Eric Herber)
1) stdin/stdout output redirected to LOG_DIR/tabname.out
   or CURRENT_DIR/tabname.out
   this happens only when movetab is started in batch_mode (i.e. batch)
   the advantage is that more than one movetab in batch_mode can run
   in parallel, not writing into the same logfile

Revision 1.5  96/12/17  11:53:45  11:53:45  eherber (Eric Herber)
"updstat()" function added
-> this functions performs an updstate statistics on the target table
   after the move

Revision 1.4  96/12/12  19:46:55  19:46:55  eherber (Eric Herber)
new #define's IDX_IN_DB (-316) and IDX_ON_COL (-350) added
old #define   INDEX_EXISTS no longer exists
boolean OR (IDX_IN_DB || IDX_ON_COL) added in function create_idx

Revision 1.3  96/12/11  13:23:47  13:23:47  eherber (Eric Herber)
1) select on movetab_status for batch_mode changed
   -> where (job_running is null or job_running = " ")
2) #define INDEX_EXISTS changed from 
   -316 index exists already in database   TO
   -350 index exists already on column

Revision 1.2  96/12/05  11:26:59  11:26:59  eherber (Eric Herber)
change in function "get_idx_info()"
always generate a new index name (not using the old index name),
because movetab is often used to move tables inside the same DB

Revision 1.1  96/12/04  00:48:11  00:48:11  eherber (Eric Herber)
Initial revision


==============================================================================
*/

/*
================================================================================
PROGRAM DESCRIPTION
================================================================================

Usage..: movetab -s db@db_srv:tab -t db@db_srv:tab -f dbspace
                 [-c commit_rate] [-F ] [ [-E] | [-S] [-g] [-d [-C]] ]
         -s source table
         -t target table
         -f target dbspace
         -c number of rows before commit
         -F take fragmentation scheme from source to target table
         -E Enterprise Replication
			-C create table directly when storing delayed job
         -S create synonym/drop table
         -g grant privileges
         -d delay flag (job is only stored, not executed)

or.....: movetab -b
         -b batch mode

Example: movetab -s host@NO_PROD:inf20 -t host@no_arc_pip:inf20 -f inf1dbs
                 -c 20000

-----------------------------
When should movetab be used ?
-----------------------------
- normally you will use movetab to move tables between two informix-
  online-instances, when it is not possible to turn logging off.
  movetab splits the whole operation in a smaller set of transaction
  groups (size can be configured).
  so you don't have to worry about a long transaction, you don't need
  any filesystem-space for an unload and if the job fails in the middle
  of execution, movetab will start from this error point instead of
  repeating the whole operation.
  movetab can be used to transfer data between different machines if
  there is a sqlhosts-connection between them.

- movetab can also be useful when using informix enterprise-replication.
  it is suitable to be used as initial synchronization method, trans-
  fering the data the first time to the target tables.
  The special flag "-E" stands for enterprise replication.

---------------------------------
When should movetab not be used ?
---------------------------------
- movetab can only be used with static tables. that means that no 
  application should update data (only select) from the source
  table if movetab runs.
  the exception to this is when using movetab as initial synchronization
  method in an ER-environment
- movetab can and should only be used in databases with transactions,
  otherwise it makes no sense to use movetab.
- movetab cannot be used to transfer tables with big blobs, because
  the blobs will be stored in memory.
  blobs are stored with the table, not in seperated blobspaces
- you cannot use movetab between two Shared-Memory-Connections.


----------------
What is copied ?
----------------
- table structure
- data
- indices
- constraints
- permissions
- fragmentation scheme (if option "-F" is given)

-----------------------------------
What happens if you start movetab ?
-----------------------------------
1)  the table "movetab_status" will be created in the "db@dbsrv" where
    the environment varialbe "DBSRV_MOVETAB" points to.
	 if this variable is not set, table "movetab_status" will be created
	 in the source-database.
2)  a new job will be inserted into table "movetab_status" (job_status="N" ->New)
3)  if delay_flag "-d" is given, then movetab stops execution here
4)  movetab created the target database if it not exists and grants 
    the permissions according to dictionary-table "sysusers" (if option "-g" given)
4)  movetab creates target table
5)  movetab grants permissons on target-table (if option "-g" given)
6)  movetab creates unique indices (if there are any)
7)  movetab reads rows from source table and insert rows into target table
8)  every 5000 rows (default, if  -c commit parameter is not given) a 
    transaction is committed and a new one is started.
    the column "nrows_target" in table "movetab_status" is updated with the
    number of rows already transferred
9)  after copy of rows the following is done
    - additional indexes will be created
    - column defaults will be created
    - constraints will be created (if possible, otherwhise error message)
    - update statistics (low) is executed
10) if "-S" (drop table/create synonym) is used than:
    - drop source table
    - create synonym from source table to target table
11) mark job as completed in table "movetab_status" (job_status "C")

--------------------------------------
What does the delay option (-d) mean ?
--------------------------------------
- if option "-d" is given a new job will be stored in table 
  "movetab_status", but is not executed.
  later you can execute the stored job with "movetab -b".

------------------------------------------
What does the batch job option (-b) mean ?
------------------------------------------
- if movetab is started with "movetab -b", then the first uncompleted
  job (job_status "N"->New or "P"->Partial) will be executed
- only one job will be executed, if there are remaining uncompleted jobs,
  you have to start additional "movetab -b" jobs
- the output will be automatically redirected to "tabname.out", so you
  can start several "movetab -b" jobs in parallel and you don't need
  to redirect the output by yourself

--------------------------------------
What happens if a job is interrupted ?
---------------------------------------
- normally the job will be marked as "P" (partially completed), so if
  you execute "movetab -b" the next time, the job will be executed.
  the movetab-program skips the number of rows ("nrows_target") already
  transfered.
- if you kill the job or the connection is lost (maybe because the database
  server goes down), then the job_status is not changed, so the job_status
  remains "R"->Running.
  in this case you must update table "movetab_status" by hand (thru isql-form
  "movetab(.per)") and change job_status from "R"->Running to "P"->Partial.
  then restart job with "movetab -b".

-----------------------------------
What means job_status="F"->Failed ?
-----------------------------------
- if a job is marked as failed (job_status="F") then take a look at the
  column "job_comment" in table "movetab_status".
  normally you should see an sql-/isam error code.
  there is a also a "retries" column in table "movetab_status".
  if the number of restarts exceeds 3, than the job is automatically
  marked as "F"->Failed and will not be restarted anymore.
  maybe there is not enough free disk space or some other sort of error.
  you shoud decide for yourself how to go further.

================================================================================
TABLE DESCRIPTION 
================================================================================
(1)  job_id         serial not null primary key,
(2)  job_created    datetime year to second default current year to second 
                    not null,
(3)  job_status     char(1) not null 
                    check (job_status in ("N","R","P","F","C")),
(4)  job_comment    varchar(255, 20),
(5)  start_time     datetime year to second, 
(6)  finish_time    datetime year to second,
(7)  max_commit     int not null,
(8)  retries        int default 0 not null,
(9)  drop_table     char(1) default "N" not null
                    check (drop_table in ("Y","N")),
(10) grant_priv     char(1) default "N" not null
                    check (drop_table in ("Y","N")),
(11) er_flag        char(1) default "N" not null
                    check (drop_table in ("Y","N")),
(12) frag_flag      char(1) default "N" not null
                    check (frag_flag in ("Y","N")),
(13) dbsrv_source   varchar(18,5) not null,
(14) db_source      varchar(18,5) not null,
(15) tabn_source    varchar(18,5) not null,
(16) nrows_source   int not null,
(17) dbsrv_target   varchar(18,5) not null,
(18) db_target      varchar(18,5) not null,
(19) tabn_target    varchar(18,5) not null,
(20) dbspace_target varchar(18,5) not null,
(21) nrows_target   int default 0 not null

Colno Purpose
--------------------------------------------------------------------------------
(1)   unique identification number of this job
(2)   time when job was created
(3)   current status of the job
      "N" -> New
      "C" -> Complete
      "R" -> Running
      "P" -> Partial
      "F" -> Failed
(4)   job comment ("job FAILED", "job completed SUCCESSFULLY", error code)
(5)   time when job started
(6)   time when job finished
(7)   max number of inserts in one transaction group
(8)   number of restarts
(9)   table should be dropped or not
      "Y" -> source table will be dropped, synonym will be created
      "N" -> source table will not be dropped, no synonym will be created
(10)  table-privileges should be granted or not
(11)  enterprise-replication flag
(12)  fragmentation flag
      "Y" -> fragmentation schema from source table will be used for the
				 creation of the target table
      "N" -> unfragmented target-table will be created
(13)  name of source database server
(14)  name of source database
(15)  name of source table
(16)  number of rows in source table
(17)  name of target database server
(18)  name of target database
(19)  name of target table
(20)  dbspace where target table will be created
(21)  number of rows in target table
 

================================================================================
OUTPUT EXAMPLE of movetab.per (isql-form)
================================================================================

--------------------------------------------------------------------------------
                          M O V E T A B _ S T A T U S
--------------------------------------------------------------------------------
Job_id.........: (181   )                Job_created....: (1997-03-04 12:13:18)

Job_status.....: (C)    Job_comment: (job finished SUCCESSFULLY !             )
                                     (                                        )
                                     (                                        )
-------------------------------------------------------------------------------
Start_time.....: (1997-03-04 12:15:09)   Finish_time....: (1997-03-04 12:23:25)
Max_commit.....: (5000       )           Retries........: (0          )
Drop_table.....: (N) Grant_priv: (Y)  Er_flag: (Y)  Frag_flag: (N)
-------------------------------------------------------------------------------
Dbsrv_source...: (NO_PROD           )    Db_source......: (host               )
Tabn_source....: (unrated035842     )    Nrows_source...: (30000      )
-------------------------------------------------------------------------------
Dbsrv_target...: (no_rate2          )    Db_target......: (hostr1             )
Tabn_target....: (unrated035842     )    Nrows_target...: (30000      )
Dbspace_target.: (inf1dbs           )
-------------------------------------------------------------------------------
*/

/* -------------------------------------------------------------------------- */

EXEC SQL include dblib.h;

/* -------------------------------------------------------------------------- */

#define LOG_DIR "/home/informix71/dba/log/movetab"
#define MAX_RETRIES 3
#define MAX_BLOB 10
#define GRANT_STR_LEN 100

/* -------------------------------------------------------------------------- */

EXEC SQL begin declare section;

	static struct movetab_status_s
	{
  		long     job_id ;
	 	dtime_t  job_created ;
		string   job_status[2];
		string   job_comment[256];
	 	dtime_t  start_time ;
		dtime_t  finish_time ;
	  	long     max_commit ;
		long     retries;
	  	string   drop_table[2] ;
	  	string   grant_priv[2] ;
	  	string   er_flag[2] ;
	  	string   frag_flag[2] ;
		string   dbsrv_source[19] ;
	  	string   db_source[19] ;
	 	string   tabn_source[19] ;
		long     nrows_source;
	  	string   dbsrv_target[19] ;
	 	string   db_target[19] ;
		string   tabn_target[19] ;
	  	string   dbspace_target[19] ;
	 	long     nrows_target;
	 } s_mt;

	static struct index_stmts
	{
		string   idxtype[2];
		string	idxname[19];
		string	idxstmt[MAX_STRING];
	} s_arridx[MAX_IDX];

	static char crtab[MAX_STRING];        /* holds the generated create table stmt  */
	static char h_crtab[MAX_STRING];      /* help variable */
	static char instab[MAX_STRING];       /* holds the generated insert table stmt  */
	static char last_job_status[] = "X";  /* last value of the job_status flag */
	static string mt_owner[19];           /* owner of table movetab_status */

	loc_t blob_data[MAX_BLOB];            /* for storing blob/text fields */

EXEC SQL end declare section;

/* -------------------------------------------------------------------------- */

static struct s_colinfo
{
	char  colname[19];
	char  sqltext[50];
	int   sqltype;
	short nullable;
} arr_col[MAX_COLS];

static struct s_idx_columns
{
	char  idxname[19];
	char  colname[19];
} arr_idx_col[MAX_COLS];

char progname[100];           /* holds progname (argv[0]) */

static char revision[] = "$Revision: 1.44 $";

static short col_count;       /* number of columns in table */
static int  ext_size;         /* extent size for target table */
static int  next_size;        /* next size for target table */
static int cridx_count=0;     /* number of indices on table                    */
static int max_idx_col=0;     /* number of entries in array arr_idx_col        */
static char v_hostname[100];  /* hostname of this machine                      */
static char dbsrv_movetab[50] = "XXX"; /* default database name */
static char *isol_level;      /* isolation level */
static char *infsrv;          /* informix server */

static int explain_on=FALSE;  /* set explain on */
static int dbsrv_equal=FALSE; /* dbsrv-parameter equal or not                  */
static int batch_mode=FALSE;  /* indicates if program has been started by batch */
static int delay_mode=FALSE;  /* delay flag */
static int fd;                /* file handle for redirection stdin/stdout      */
static int db_source_has_trans=FALSE;  /* source db has transactions ? */
static int db_target_has_trans=FALSE;  /* target db has transactions ? */
static int db_source_is_ansi=FALSE;    /* source db is mode ansi ? */ 
static int db_target_is_ansi=FALSE;    /* target db is mode ansi ? */
static int blob_flag=FALSE;            /* source table contains blobs ? */
static short C_flag=FALSE;             /* create table when storing delayed job */

/* -------------------------------------------------------------------------- */

static void read_env(void);
static void do_perf_enh(void);
static int get_mt_owner(void);
static void expand_tabname(struct movetab_status_s *);
static void check_constr();
static int gen_prim_uniq(int, struct sysconstraints_s *);
static int gen_ref(struct sysconstraints_s *);
static void make_col_list(char *, int);
static int search_entry(char *, int *);
static void gen_check(void);
static void check_default(void);
static void updstat(void);
static int create_syn(void);
static int store_job(struct movetab_status_s *);
static void get_job(int);
static void set_jobstatus(char *, int, char *, int, int);
static void set_connect(char *, int);
static void create_idx(int, int);
static void grant_priv(int);
static void get_col_priv(int, char *);
static void get_sm_info(void);
static void create_tab(void);
static void get_col_info(void);
static int check_fragm(char *, char *, char *);
static void copy_rows(void);
static int get_idx_info(int);
static void get_tab_info(void);
static void decode_dt(int, char *);
static void connect_dbsrv(short);
static void create_target_db(void);
static char **get_db_priv(int *);
static void store_info(struct movetab_status_s *, char *, int);
static void show_movetab(void);
static void show_job_info(void);
void clean_up(void);
static void print_usage(char *);

/* -------------------------------------------------------------------------- */

main( argc, argv )
  int   argc ;
  char  **argv ;
{
	EXEC SQL begin declare section;
		int v_count=0;
	EXEC SQL end declare section;
	int i=0;
	int job_id=0;
	int v_ret=FALSE;
	int c;                        /* for processing getopt */
	short b_flag=FALSE;           /* batch flag */
	short s_flag=FALSE;           /* source table */
	short t_flag=FALSE;           /* target table */
	short f_flag=FALSE;           /* dbspace */
	short S_flag=FALSE;           /* no drop table/create synonym */
	short g_flag=FALSE;           /* grant table privileges */
	short c_flag=FALSE;           /* commit rate */
	short d_flag=FALSE;           /* delay mode */
	short err_flag=FALSE;         /* error flag */
	extern short C_flag;                /* create table when storing delayed job */
	short E_flag=FALSE;           /* Enterprise Replication */
	short F_flag=FALSE;           /* fragmentation scheme */
	short opt_flag=FALSE;         /* no options flag */
	extern char *optarg;
	extern int optind, optopt, opterr;
	char filename[100];
	char help_var[100];

	/*
		read environment variables
	*/
	read_env();

	/* set size of fetch buffer to 30K */
	FetBufSize = 30720;

	/* setting signal handlers */
	signal(SIGINT, my_sighandler);
	signal(SIGTERM, my_sighandler);

	strcpy(progname, argv[0]);

	/* set function pointer to cleanup function */
	pf = clean_up;

	/* 
		parse the command options 
		Usage: see function "print_usage()"
	*/

	while ((c = getopt(argc, argv, "bCEFSgs:t:f:c:d")) != -1)
	{
		switch (c)
		{
			case 'C':  /* -C create table directly */
				C_flag=TRUE;
				break;
			case 'E':  /* -E Enterprise replication */
				E_flag=TRUE;
				break;
			case 'b':  /* -b batch mode */
				b_flag=TRUE;
				batch_mode=TRUE;
				/* 
					only one option "-b" is allowed
				*/
				if (
						E_flag || F_flag || S_flag || 
						g_flag || s_flag || t_flag || 
						f_flag || c_flag || d_flag
				  	)	
					err_flag=TRUE;
				break;
			case 'F':  /* fragmentation scheme */
				F_flag=TRUE;
				break;
			case 'S':  /* drop table/create synonym */
				S_flag=TRUE;
				break;
			case 'g':  /* grant table privileges */
				g_flag=TRUE;
				break;
			case 's':  /* -s source_table */
				if (optarg[0] != '-')  
				{
					strcpy(help_var, optarg);
					if ((strchr(help_var, '@') == NULL) || (strchr(help_var, ':') == NULL))
						print_usage(progname);
					else
					{
						/* 
							store info in s_mt.tabn_source 
						*/
						store_info(&s_mt, help_var, 1);  
					}
					s_flag=TRUE;
				}
				else
					err_flag=TRUE;
				break;
			case 't':  /* -t target_table */
				if (optarg[0] != '-')  
				{
					strcpy(help_var, optarg);
					if ((strchr(help_var, '@') == NULL) || (strchr(help_var, ':') == NULL))
						print_usage(progname);
					else
					{
						/* 
							store info in s_mt.tabn_target 
						*/
						store_info(&s_mt, help_var, 2);  
					}
					t_flag=TRUE;
				}
				else
					err_flag=TRUE;
				break;
			case 'f':  /* -f dbspace */
				if (optarg[0] != '-')
				{
					/* 
						store info in s_mt.dbspace_target 
					*/
					strcpy(s_mt.dbspace_target, optarg);  
					f_flag=TRUE;
				}
				else
					err_flag=TRUE;
				break;
			case 'c':  /* -c commit rate */
				if (optarg[0] != '-')
				{
					/* 
						store info in s_mt.dbspace_target 
					*/
					s_mt.max_commit = atoi(optarg);
					c_flag=TRUE;
				}
				else
					err_flag=TRUE;
				break;
			case 'd':  /* -d delay flag */
				d_flag=TRUE;
				delay_mode=TRUE;
				if (b_flag)
					err_flag=TRUE;
				break;
			default:
				err_flag=TRUE;
				break;
		}
		opt_flag=TRUE;
	}

	/* 
		bad arguments OR
		no arguments  OR
		no options given 
	*/
	if ((err_flag) || (argc == 1) || (!opt_flag))
		print_usage(progname);

	/* 
		not in batch mode AND
		no s_flag OR
		no t_flag OR
		no f_flag 
	*/
	if ((!b_flag) && ((!s_flag)  || (!t_flag) || (!f_flag)))
		print_usage(progname);

	/*
		if ER-flag is given
		set some default values for other flags
	*/
	if (E_flag)
	{
		if (C_flag || S_flag || g_flag || d_flag)
			print_usage(progname);
		C_flag = TRUE;  /* create table first flag */
		d_flag = TRUE;  /* delay flag */
		g_flag = TRUE;  /* grant privileges flag */
		S_flag = FALSE; /* drop table/create synonym flag */
	}

	/*
		C_flag is only allowed in combination with d_flag
	*/
	if ((C_flag) && (!d_flag))
		print_usage(progname);

	/*
		no commit rate OR
		commit rate to low
	*/
	if ((!c_flag) || (s_mt.max_commit <= 0))
		s_mt.max_commit = MAX_COMMIT;

	/*
		print start info
	*/
	start_info();  

	/*
		if we are NOT in batch mode
	*/
	if (!batch_mode)
	{
		/*
			check if DBSRV_MOVETAB is set which should point to the "database@dbserver"
			where the table "movetab_status" is located
			if not set, use db_source/dbsrv_source as "movetab_status"-location
		*/
		if (strcmp(dbsrv_movetab, "XXX") == STRCMP_OK)
		{
			sprintf(dbsrv_movetab, "%s@%s", s_mt.db_source, s_mt.dbsrv_source);
			sprintf(msg, "Environment Variable \"DBSRV_MOVETAB\" not set, using \"%s\"...",
							 dbsrv_movetab);
			print_info(msg);
		}

		/*
			drop table/create synonym wanted or not ?
		*/
		if (S_flag)
			strcpy(s_mt.drop_table, "Y");
		else
			strcpy(s_mt.drop_table, "N");

		/*
			grant table privileges wanted or not ?
		*/
		if (!g_flag)
			strcpy(s_mt.grant_priv, "N");
		else
			strcpy(s_mt.grant_priv, "Y");

		/*
			replication flag given or not ?
		*/
		if (!E_flag)
			strcpy(s_mt.er_flag, "N");
		else
			strcpy(s_mt.er_flag, "Y");

		/*
			fragmentation flag given or not ?
		*/
		if (!F_flag)
			strcpy(s_mt.frag_flag, "N");
		else
			strcpy(s_mt.frag_flag, "Y");

		/* 
			establish dbserver connections 
		*/
		connect_dbsrv(9);  /* 9 -> movetab_status/source/target */

		/* store table information in struct s_st */
		get_tab_info();

		/* get npused info */
		get_sm_info();
		print_info("sysmaster information selected");

		/*
			assign default values
		*/
		strcpy(s_mt.job_status, "N");
		s_mt.retries=0;

		/* 
			insert new job in table "movetab_status" 
		*/
		job_id = store_job(&s_mt);
		get_job(job_id);
		show_job_info();

	}
	else  /* batch mode */
	{

		/*
			check if DBSRV_MOVETAB is set which should point to the "database@dbserver"
			where the table "movetab_status" is located
		*/
		if (strcmp(dbsrv_movetab, "XXX") == STRCMP_OK)
		{
			sprintf(msg, "ERROR: Environment Variable \"DBSRV_MOVETAB\" must be set !");
			print_info(msg);
			finish_info();
			exit(1);
		}

		/* 
			establish dbserver connections 
		*/
		connect_dbsrv(1);  /* 1 -> movetab_status */

		/*
			check if table \"movetab_status" exists
		*/
		if (!get_mt_owner())
		{
			sprintf(msg, "ERROR: Table \"movetab_status\" does not exists in \"%s\" !",
							 dbsrv_movetab);
			print_info(msg);
			EXEC SQL disconnect all;
			finish_info();
			exit(1);
		}

		/* 
			select next outstanding job from table "movetab_status" 
			this function also connects us to the default database
			server (only when started by batch)
			if no more outstanding job(s) are detected, this function
			terminates the program an so the endless for-loop
   	*/
		get_job(0);  
		show_job_info();

		/* 
			establish dbserver connections 
		*/
		connect_dbsrv(8);  /* 8 -> source/target */

		/* 
			redirect output 
			first try full pathname of log directory
			if no write permissions, try current directory

		*/
		sprintf(filename, "%s/%s.out", LOG_DIR, s_mt.tabn_target);
		if ((fd = open(filename, O_CREAT|O_WRONLY|O_APPEND, 0644)) == -1)
		{
			sprintf(filename, "%s.out", s_mt.tabn_target);
			if ((fd = open(filename, O_CREAT|O_WRONLY|O_APPEND, 0644)) == -1)
			{
				fprintf(stderr, "Error [%d] during open of file \"%s\" !\n", 
								 	 errno, filename);
				perror("");
				exit(1);
			}
		}

		sprintf(msg, "output will be redirected to file \"%s\"", filename);
		print_info(msg);

		close(1);  /* close stdout */
		close(2);  /* close stderr */

		/* duplicate file descriptor (stdout) */
		if ((fd = dup(fd)) != 1)
		{
			fprintf(stderr, "Error [%d] during dup of stdout !\n", errno);
			perror("");
			exit(1);
		}

		/* duplicate file descriptor (stderr) */
		if ((fd = dup(fd)) != 2)
		{
			fprintf(stderr, "Error [%d] during dup of stderr !\n", errno);
			perror("");
			exit(1);
		}

		fprintf(stdout, "\n\n-------------------- REDIRECTED OUTPUT FROM \"%s -b\" "
							 "--------------------\n\n", progname);
		fflush(stdout);
		show_job_info();

		/* store table information in struct s_st */
		get_tab_info();
		print_info("table information selected");

		/* get npused info */
		get_sm_info();
		print_info("sysmaster information selected");

	}

	/*
		if we are NOT in delay mode OR "-C" option was given
	*/
	if ((!delay_mode) || (C_flag))
	{

		/* doing some performance enhancements */
		do_perf_enh();

		/* get information about each column in the table */
		get_col_info();
		print_info("column description(s) selected");
		
		/* 
			E. Herber, 30-06-1998
		*/
		if	((batch_mode) && (s_mt.er_flag[0] == 'Y'))
		{
			sprintf(msg, "batch_mode/ER-flag, indexes already created, skipping...");
			print_info(msg);
		}
		else
		{

			/* store create index statements in array arr_cridx */
			cridx_count = get_idx_info(s_st.tabid);
			print_info("create index statement(s) generated");

			/* create target table */
			create_tab();

			/* grant table privileges */
			if ((s_mt.grant_priv[0] == 'Y') && (!C_flag))
				grant_priv(s_st.tabid);

			/* create all unique indexes */
			if (cridx_count > 0)
				create_idx('U', cridx_count);
		}

		/* E. Herber, 16-06-1998
			if ER-flag detected, than:
			- create the outstanding duplicate-indexes 
			- check for missing constraints (ignore referential constraints)
			- break after create table 
		*/
		if (!(batch_mode) && (s_mt.er_flag[0] == 'Y'))
		{
			/*
				create the outstanding duplicate-indexes
			*/
			if (cridx_count > 0)
				create_idx('D', cridx_count);

			/*
				check for missing constraints 
			*/
			check_default();  
			check_constr();

			/* 
				mark job as "partial completed" in table "movetab_status" 
			*/
			set_jobstatus("P", 0,"",0,0);

			/*
				disconnect from databaseserver
			*/
			EXEC SQL disconnect all;
			dberror("disconnect all");

			/*
				print info message and exit program
			*/
			sprintf(msg, "complete job(s) later with \"%s -b\" (batch_mode) !", 
							  progname);
			print_info(msg);
			finish_info();  /* print program finish info */
			exit(0);
		}

		/*
			if option "-C" was given than:
			- mark the job es partially completed
			- disonnect from DBserver
         - print info message and exit program
		*/
		if (C_flag)
		{
			set_jobstatus("P", 0,"",0,0);
			
			EXEC SQL disconnect all;
			dberror("disconnect all");

			sprintf(msg, "complete job(s) later with \"%s -b\" (batch_mode) !", 
							  progname);
			print_info(msg);

			finish_info();  /* print program finish info */
			exit(0);
		}

		/* if copy operation didn't finish or new job */
		if (s_mt.nrows_source != s_mt.nrows_target)
		{
			copy_rows();
			print_info("finished copy rows");
		}
		else
			print_info("rows already copied to target table");


		/* E. Herber, 30-06-1998
			check for missing indexes/defaults/constraints only
			if not in ER-mode, otherwise these database objects
			have already been created
		*/
		if (s_mt.er_flag[0] == 'N')
		{
			if (cridx_count > 0)  /* check for missing DUP-indexes */
				create_idx('D', cridx_count);

			check_default();   /* check for missing defaults */
			check_constr();    /* check for missing constraints */
		}

		/* update statistics */
		updstat();

		/*
			drop_table wanted or not ? 
		*/	
		if (s_mt.drop_table[0] == 'Y')
		{
			/* 
				drop table, create synonym 
				if drop_table is "Y"
			*/	
			v_ret = create_syn();
		}
		else
		{
 			/* 
				set v_ret to TRUE, because drop table is not wanted
				so we don't call function create_syn()
			*/
			v_ret=TRUE; 
		}

		/*
			check return code from function create_syn()
			and set job_status according
		*/
		if (v_ret == TRUE)
		{
			/* mark job as completed in table "movetab_status" */
			set_jobstatus("C", 0,"",0,0);
		}
		else
		{
			/* mark job as failed in table "movetab_status" */
			set_jobstatus("F", 0,"",0,0);
		}

		/*
			if we are in batch mode, count any remaining
			open job(s) and print info 
		*/
		if (batch_mode)
		{
			/*
			set_connect("dbsrv_mt", __LINE__);
			*/

			sprintf(sqlstmt, "select count(*) from %s.movetab_status "
								  "where job_status in (\"N\", \"P\")",
								  mt_owner);

			EXEC SQL prepare p_count from :sqlstmt;
			dberror(sqlstmt);
			EXEC SQL execute p_count into :v_count;
			dberror("execute p_count");
			EXEC SQL free p_count;
			dberror("free p_count");

			if (v_count > 0)
			{
				sprintf(msg, "[%d] open job(s) left, execute with "
							    "\"movetab -b\" !", v_count);
				print_info(msg);
			}
		}
	}
	else /* we are IN delay mode */
	{
		print_info("delay mode flag \"-d\" detected, job execution stopped !");
		sprintf(msg, "execute job(s) later with \"%s -b\" (batch_mode) !", 
						  progname);
		print_info(msg);
	}

	EXEC SQL commit work; /* without error handling */

	EXEC SQL disconnect all;
	/* dberror("disconnect all"); */

	finish_info();  /* print program finish info */

	if (batch_mode)
		close(fd);

  	exit(0) ;

}

/* -------------------------------------------------------------------------- */

/*
	read environment variables
*/
static void read_env(void)
{
	char *env_ptr;

	/*
		debugging variable set ?
	*/
	if (getenv("DEBUG_MOVETAB") != NULL)	
		debug_on=TRUE;
	else
		debug_on=FALSE;

	/*
		isolation level set ?
	*/
	if ((isol_level = getenv("ISOLATION_LEVEL")) == NULL)
		isol_level = "dirty read";

	/* 
		determine value of informixserver for default connection 
	*/
	if ((infsrv = getenv("INFORMIXSERVER")) == NULL)
	{
		fprintf(stderr, "INFORMIXSERVER not set !\n");
		finish_info();
		exit(1);
	}

	/* 
		determine value of dbsrv_movetab for the location of
		the "movetab_status" table
	*/
	if ((env_ptr = getenv("DBSRV_MOVETAB")) != NULL)
		strcpy(dbsrv_movetab, env_ptr);

	if (getenv("EXPLAIN_ON") != (char *) NULL)
		explain_on=TRUE;

}

/* -------------------------------------------------------------------------- */

/*
   doing some performance enhancements
   lock mode to wait - waiting for locks
   buffered log      - use buffered logging if possible 
*/
static void do_perf_enh(void )
{
	int i=0;

	set_connect("dbsrv_source", __LINE__);

	/* 
		statements have to be executed against 
		both connections
		-> dbsrv_source
		-> dbsrv_target
	*/
	for (i=0; i < 2; i++)
	{

		if (i==1)
			set_connect("dbsrv_target", __LINE__);  

		/*
			statements are only valid in databases
			with transaction logging
		*/
		if ((i==0 && db_source_has_trans) || (i==1 && db_target_has_trans))
		{
			/* set lock mode to wait */
			EXEC SQL set lock mode to wait 60;
			dberror("set lock mode to wait 60");
		}

		if ((i==0 && db_source_has_trans) || (i==1 && db_target_has_trans))
		{
			/* set buffered logging */
			if ((i==0 && !db_source_is_ansi) || (i==2 && !db_source_is_ansi))
			{
				strcpy(sqlstmt, "set buffered log");
				EXEC SQL execute immediate :sqlstmt;
				dberror(sqlstmt);
			}

			/* set isolation level to dirty read */
			sprintf(sqlstmt, "set isolation to %s", isol_level);
			EXEC SQL execute immediate :sqlstmt;
			dberror(sqlstmt);
			print_info(sqlstmt);
		}

	}

	set_connect("dbsrv_source", __LINE__);

}

/* -------------------------------------------------------------------------- */

static int get_mt_owner(void)
{
	int v_ret=FALSE;

	strcpy(sqlstmt, "select owner from 'informix'.systables where "
						 "tabname = \"movetab_status\"");
	EXEC SQL prepare p_mt from :sqlstmt;
	dberror(sqlstmt);

	EXEC SQL execute p_mt into :mt_owner;
	dberror("execute p_mt");

	if (SQLCODE != SQLNOTFOUND)
		v_ret=TRUE;

	EXEC SQL free p_mt;
	dberror("free p_mt");


	return(v_ret);

}

/* -------------------------------------------------------------------------- */

static void expand_tabname(p_mt)
	EXEC SQL begin declare section;
		parameter struct movetab_status_s *p_mt;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		char v_julian[4];
		char v_year[5];
	EXEC SQL end declare section;
	char h_tabname[19];
	char h_year[3];

	/* select julian_date and year from table bill_cycle */
	sprintf(sqlstmt, "select julian(last_transit_date), year(last_transit_date) "
						  "from bill_cycle where cycle_id = %s", p_mt->tabn_source);
	EXEC SQL prepare p_ext from :sqlstmt;
	dberror(sqlstmt);

	EXEC SQL execute p_ext into :v_julian, :v_year;
	dberror("execute p_ext");

	/* copy tabname in help variable because of sprintf */
	strcpy(h_tabname, p_mt->tabn_source);

	/* store the last two characters */
	h_year[0] = v_year[2];
	h_year[1] = v_year[3];
	h_year[2] = '\0';

	/* generate the real tablename e.g. "inf<cycle_id><jul_date><year>_r" */
	sprintf(p_mt->tabn_source, "inf%s%s%s_r", h_tabname, v_julian, h_year);

	/* set source and target tabname equal */
	strcpy(p_mt->tabn_target, p_mt->tabn_source);

}

/* -------------------------------------------------------------------------- */

/* check for missing constraints */
static void check_constr(void)
{
	int v_num=0;
	struct 
	{
		int check;
		int primary;
		int reference;
		int unique;
	} s_cnt;

	set_connect("dbsrv_source", __LINE__);

	s_cnt.check=0;
	s_cnt.primary=0;
	s_cnt.reference=0;
	s_cnt.unique=0;

	/* 
		declare cursor that read all entries from sysconstraints 
		except the not-null constraints
	*/
	EXEC SQL declare c_constr cursor for
		select * 
		into :s_constr
		from 'informix'.sysconstraints
		where tabid = :s_st.tabid
		and   constrtype != "N";
	dberror("declare c_constr");

	/* open the cursor */
	EXEC SQL open c_constr;
	dberror("open c_constr");

	/* fetch thru result set */
	for (;;)
	{
		EXEC SQL fetch c_constr;
		dberror("fetch c_constr");
		if (SQLCODE == SQLNOTFOUND)  /* no further rows */
			break;

		/* determine constraint type */
		switch (s_constr.constrtype[0])
		{
			case 'C':
				gen_check();
				s_cnt.check++;
				break;
			case 'P':
				v_num = gen_prim_uniq('P', &s_constr);
				s_cnt.primary+=v_num;
				break;
			case 'U':
				v_num = gen_prim_uniq('U', &s_constr);
				s_cnt.unique+=v_num;
				break;
			case 'R':
				v_num = gen_ref(&s_constr);
				s_cnt.reference+=v_num;
				break;
			default:
				sprintf(msg, "WARNING: unknown constraint type [%s]", 
								 s_constr.constrtype);
				print_info(msg);
				break;
		}

	}

	EXEC SQL close c_constr;
	dberror("close c_constr");

	/* print summary information */
	sprintf(msg, "[%d] primary constraint(s) added...", s_cnt.primary);
	print_info(msg);

	/*
		E. Herber, 06-07-1998
	*/
	if	(s_mt.er_flag[0] == 'Y')
		sprintf(msg, "[%d] disabled referential constraint(s) added...", s_cnt.reference);
	else
		sprintf(msg, "[%d] referential constraint(s) added...", s_cnt.reference);
					 
	print_info(msg);
		
	sprintf(msg, "[%d] check constraint(s) added...", s_cnt.check);
	print_info(msg);
		
	sprintf(msg, "[%d] unique constraint(s) added...", s_cnt.unique);
	print_info(msg);
		
		
}

/* -------------------------------------------------------------------------- */

/* generate primary constraints */
static int gen_prim_uniq(prim_or_uniq, p_constr)
	char prim_or_uniq;
	EXEC SQL begin declare section;
		parameter struct sysconstraints_s *p_constr;
	EXEC SQL end declare section;
{
	int idx=0;
	int len=0;
	int found=FALSE;

	/*
		search for this indexname
	*/
	if (!search_entry(p_constr->idxname, &idx))
		return;

	/* 
		generate first part of sql statement
	*/
	if (prim_or_uniq == 'P')
		sprintf(sqlstmt, "alter table \"%s\".%s add constraint primary key(",
						     s_st.owner, s_mt.tabn_target);
	else
		sprintf(sqlstmt, "alter table \"%s\".%s add constraint unique (",
						     s_st.owner, s_mt.tabn_target);
	/* 
		generate column list 
		-> format: "(f1, f2,...)"
	*/
	make_col_list(p_constr->idxname, idx);

	/*
		replace final ',' with ')'
	*/
	len = strlen(sqlstmt)-1;
	sqlstmt[len] = ')';

	set_connect("dbsrv_target", __LINE__);

	/* prepare and execute sql statement */
	EXEC SQL execute immediate :sqlstmt;

	/* check for errors */
	if (SQLCODE == PRIM_KEY_EXISTS)
	{
		print_info("primary constraint already exists on table...");
		set_connect("dbsrv_source", __LINE__);
		return(0);
	}
	else if (SQLCODE == EQUAL_CONSTR_EXISTS)
	{
		print_info("unique constraint already exists on table...");
		set_connect("dbsrv_source", __LINE__);
		return(0);
	}
	else
		dberror(sqlstmt);

	set_connect("dbsrv_source", __LINE__);

	return(1);

}

/* -------------------------------------------------------------------------- */

/* generate referential (foreign) key constraints */
static int gen_ref(p_constr)
	EXEC SQL begin declare section;
		parameter struct sysconstraints_s *p_constr;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		string v_tabname[19];
		string v_owner[9];
		int v_tabid=0;
		struct s_idx_columns h_arr_idx_col[MAX_COLS];
		struct sysconstraints_s h_constr;
	EXEC SQL end declare section;
	int h_max_idx_col=0;
	int idx=0;
	int len=0;
	int dummy=0;
	int found=FALSE;
	int i=0;

	set_connect("dbsrv_source", __LINE__);

	/*
		search for this indexname
	*/
	if (!search_entry(p_constr->idxname, &idx))
		return 0;

	/* 
		generate first part of sql statement
	*/
	sprintf(sqlstmt, "alter table \"%s\".%s add constraint foreign key(",
						   s_st.owner, s_mt.tabn_target);

	/* 
		generate column list for the REFERENCING table
		-> format: "(f1, f2,...)"
	*/
	make_col_list(p_constr->idxname, idx);

	/*
		replace final ',' with ')'
	*/
	len = strlen(sqlstmt)-1;
	sqlstmt[len] = ')';

	EXEC SQL 
		select st.tabid, st.tabname, st.owner, sc.*
			into  :v_tabid, :v_tabname, :v_owner, :h_constr
			from  'informix'.systables st, 'informix'.sysreferences sr, 'informix'.sysconstraints sc
			where st.tabid    = sr.ptabid
			and   sc.constrid = sr.primary
			and   sr.constrid = :p_constr->constrid;

	dberror("select from systables, sysreferencs...");

	/*   
		expand sql statement with reference clause
	*/
	sprintf(sqlstmt, "%s references \"%s\".%s (", sqlstmt, v_owner, v_tabname);

	/*
		save max_idx_col 
		save array arr_col[] 
	*/
	h_max_idx_col = max_idx_col;
	for (i=0; i < max_idx_col; i++)
	{
		memcpy(&h_arr_idx_col[i], &arr_idx_col[i], sizeof(arr_idx_col[i]));
	}

	/*
		generate create index information for the primary key table
		the only reason for calling function "get_idx_info() is that
		the array "arr_col_idx[]" will be filled
		so we can use this array for determining the columns of the
		primary key
		maybe a little overhead, but the function is there and works ok
	*/
	dummy = get_idx_info(v_tabid);

	/*
		search for this indexname
	*/
	if (!search_entry(h_constr.idxname, &idx))
	{
		set_connect("dbsrv_source", __LINE__);
		return;
	}

	/* 
		generate column list for the REFERENCED table
		-> format: "(f1, f2,...)"
	*/
	make_col_list(h_constr.idxname, idx);

	/*
		replace final ',' with ')'
	*/
	len = strlen(sqlstmt)-1;
	sqlstmt[len] = ')';

	/*
		E. Herber, 06-07-1998
		generate referential constraint in disabled mode,
		if ER-flag is set
	*/
	if	(s_mt.er_flag[0] == 'Y')
		strcat(sqlstmt, " disabled");

	/*
		restore array arr_col[] 
		restore max_idx_col 
	*/
	max_idx_col = h_max_idx_col;
	for (i=0; i < max_idx_col; i++)
	{
		memcpy(&arr_idx_col[i], &h_arr_idx_col[i], sizeof(arr_idx_col[i]));
	}

	set_connect("dbsrv_target", __LINE__);

	/* prepare and execute sql statement */
	EXEC SQL execute immediate :sqlstmt;

	/* check for errors */
	if (SQLCODE == REF_NOT_FOUND)
	{
		sprintf(msg, "WARNING: foreign key constraint referencing table \"%s\" "
						 "not created", v_tabname);
						 
		print_info(msg);
		set_connect("dbsrv_source", __LINE__);
		return (0);
	}
	else if (SQLCODE == EQUAL_CONSTR_EXISTS)
	{
		print_info("referential constraint already exists on table...");
		set_connect("dbsrv_source", __LINE__);
		return(0);
	}
	else
		dberror(sqlstmt);

	set_connect("dbsrv_source", __LINE__);

	return (1);

}

/* -------------------------------------------------------------------------- */

/* generate list of columns */
static void make_col_list(p_idxname, j)
	char *p_idxname;
	int j;
{

	while (strcmp(p_idxname, arr_idx_col[j].idxname) == STRCMP_OK)
	{
		strcat(sqlstmt, arr_idx_col[j].colname);
		strcat(sqlstmt, ",");
		j++;
		if (j > max_idx_col)
			break;
	}

}
	
/* -------------------------------------------------------------------------- */

/*	search for corresponding indexname in array "arr_idx_col" */
static int search_entry(p_idxname, idx)
	char *p_idxname;
	int  *idx;
{
	int j=0;

	for (j=0; j < max_idx_col; j++)
	{
		if (strcmp(p_idxname, arr_idx_col[j].idxname) == STRCMP_OK)
		{
			*idx = j;
			return (TRUE);
		}
	}

	sprintf(msg, "ERROR: indexname \"%s\" not found in arr_idx_col[] !",
					 p_idxname);
	print_info(msg);

	return (FALSE);

}

/* -------------------------------------------------------------------------- */

/* generate check constraints */
static void gen_check(void)
{
	EXEC SQL begin declare section;
		int  seqno;
		string checktext[33];
		string my_constrname[31];
	EXEC SQL end declare section;
	static int is_prep=FALSE;
	int found=FALSE;

	print_debug(3, "FUNCTION gen_check()...");

	set_connect("dbsrv_source", __LINE__);

	/* sql statement already prepared ? */
	if (!is_prep)
	{
		strcpy(sqlstmt, "select checktext, seqno from syschecks "
							 "where type = \"T\" "
							 "and   constrid = ? "
							 "order by seqno");
		EXEC SQL prepare p_check from :sqlstmt;
		dberror(sqlstmt);

		/* declare a cursor */
		EXEC SQL declare c_check cursor for p_check;
		dberror("declare c_check");

		is_prep=TRUE;  /* setting is_prep flag */

	}

	/* open the cursor */
	EXEC SQL	open c_check using :s_constr.constrid;
	dberror("open c_check");

	/* generate alter table statement */
	sprintf(sqlstmt, "alter table \"%s\".%s add constraint check (", 
						  s_st.owner, s_mt.tabn_target);

	/* fetch all "syschecks.checktext" rows */
	for (;;)
	{

		EXEC SQL	fetch c_check 
			into  :checktext, :seqno;
			using :s_constr.constrid;
		dberror("fetch c_check");
		if (SQLCODE == SQLNOTFOUND)
			break;

		strcat(sqlstmt, checktext);  /* expand alter table statement */

		if (!found)
			found=TRUE;
		
	}

	EXEC SQL close c_check;
	dberror("close c_check");

	sprintf(dbg, "s_st.owner    : %s", s_st.owner);
	print_debug(1, dbg);
	sprintf(dbg, "s_constr.owner: %s", s_constr.owner);
	print_debug(2, dbg);

	if (!found)
		return;

	/* terminate alter table statement */
	strcat(sqlstmt, ")");  

	/*
		generate constraint-name, otherwhise it will not be visible 
	   thru dbaccess on the target-side
	*/
	sprintf(my_constrname, " constraint %s.c_%d", s_constr.owner, s_constr.constrid);
	strcat(sqlstmt, my_constrname);

	print_debug(2, sqlstmt);


	print_debug(2, "before set_connect('dbsrv_target')...");
	set_connect("dbsrv_target", __LINE__);
	print_debug(2, "after set_connect('dbsrv_target')...");

	/* prepare and execute sql statement */
	EXEC SQL execute immediate :sqlstmt;
	dberror(sqlstmt);

	sprintf(dbg, "execute immediate, SQLCODE: %d", SQLCODE);
	print_debug(2, dbg);

	set_connect("dbsrv_source", __LINE__);

}

/* -------------------------------------------------------------------------- */

/* generate column defaults */
static void check_default(void)
{
	EXEC SQL begin declare section;
		string colname[19];
		string curr_conn_name[31];
	EXEC SQL end declare section;

	char s_dummy[257];
	char s_default[257];
	char *pc;
	int found=FALSE;
	int i=0; 
	int j=0;
	int idx=0; 
	int len=0;
	int cnt_default=0;

	set_connect("dbsrv_source", __LINE__);

	print_debug(1, "FUNCTION: check_default()");
	sprintf(dbg, "s_st.tabid    : %d", s_st.tabid);
	print_debug(0, dbg);
	sprintf(dbg, "curr_conn_name: %s", curr_conn_name);
	print_debug(2, dbg);

	/* declare a cursor */
	EXEC SQL declare c_def cursor for 
		select sc.colname, sd.* 
		into  :colname, :s_sd
		from  'informix'.syscolumns sc, 'informix'.sysdefaults sd 
		where sc.tabid = sd.tabid 
		and   sc.colno = sd.colno
		and   sd.tabid = :s_st.tabid;
	dberror("declare c_def");

	/* open the cursor */
	EXEC SQL	open c_def;
	dberror("open c_def");

	/* generate alter table statement */
	sprintf(sqlstmt, "alter table \"%s\".%s modify (",
						  s_st.owner, s_mt.tabn_target);

	/* 
		fetch thru all entries in "sysdefaults" 
		for this table
	*/
	for (;;)
	{

		EXEC SQL	fetch c_def;
		dberror("fetch c_def");
		if (SQLCODE == SQLNOTFOUND)
			break;

		/*
			search the entry for this column name in 
			the column definition array "arr_col[]"
		*/
		for (idx=0; idx < col_count; idx++)
		{
			if (strcmp(colname, arr_col[idx].colname) == STRCMP_OK)
				break;
		}

		strcpy(hsqlstmt, sqlstmt);  /* save sql statement */

		/*
			determine the type of default and expand 
			the sql statement with this information
			-> L=Literal 
			-> U=User
			-> C=Current
			-> N=Null
			-> T=Today 
			-> S=Sitename 
		*/
		switch (s_sd.type[0])
		{

			case 'L':  /* literal */

				switch (arr_col[idx].sqltype)
				{
					case SQLCHAR:
					case SQLNCHAR:
					case SQLVCHAR:
					case SQLNVCHAR:
						sprintf(sqlstmt, "%s %s %s default \"%s\"",  hsqlstmt, 
								           colname, arr_col[idx].sqltext, s_sd.xdefault);
						break;

					case SQLDATE:
						sscanf(s_sd.xdefault, "%s %s", s_dummy, s_default);
						sprintf(sqlstmt, "%s %s %s default \"%s\"",  hsqlstmt, 
								           colname, arr_col[idx].sqltext, s_default);
						break;

					case SQLDTIME:
						/*
							if it is a datetime, than the string
							will look like this
							-> "XXXXX 1997-02-16 20:00:00"
							so we have to skip the first part "XXXXX"
							and put the remaining part in "s_default"
						*/
						pc = s_sd.xdefault;
						while (*pc != SPACE)
							pc++;
						j=0;
						while (*pc)
							s_default[j++] = *(++pc);
					/*    
						remove "datetime" keyword from sqltext
						-> "datetime year to second"
						   "year to second"
					*/
					pc = arr_col[idx].sqltext;
					while (*pc != SPACE)
						pc++;

					j=0;
					while (*pc)
						s_dummy[j++] = *(++pc);
							
						sprintf(sqlstmt, "%s %s %s default datetime (%s) %s",  
											  hsqlstmt,  colname, arr_col[idx].sqltext, 
											  s_default, s_dummy);
						break;

					case SQLINTERVAL:
						/*
							if it is a interval, than the string
							will look like this
							-> "XXXXX 3-6"
							so we have to skip the first part "XXXXX"
							and put the remaining part in "s_default"
						*/
						pc = s_sd.xdefault;
						while (*pc != SPACE)
							pc++;
						j=0;
						while (*pc)
							s_default[j++] = *(++pc);
					/*    
						remove "interval" keyword from sqltext
						-> "interval year to second"
						   "year to second"
					*/
					pc = arr_col[idx].sqltext;
					while (*pc != SPACE)
						pc++;

					j=0;
					while (*pc)
						s_dummy[j++] = *(++pc);
							
						sprintf(sqlstmt, "%s %s %s default interval (%s) %s",  
											  hsqlstmt,  colname, arr_col[idx].sqltext, 
											  s_default, s_dummy);
						break;

					default:
						sscanf(s_sd.xdefault, "%s %s", s_dummy, s_default);
						sprintf(sqlstmt, "%s %s %s default %s",  hsqlstmt, 
										     colname, arr_col[idx].sqltext, s_default);
					break;
				}	

				break;

			case 'U':  /* user */
				sprintf(sqlstmt, "%s %s %s %s",  hsqlstmt, colname, 
							  	  	  arr_col[idx].sqltext, "default user");
				break;

			case 'C':  /* current */
				/*    
					remove "datetime" keyword from sqltext
					-> "datetime year to second"
					   "year to second"
				*/
				pc = arr_col[idx].sqltext;
				while (*pc != SPACE)
					pc++;

				j=0;
				while (*pc)
					s_dummy[j++] = *(++pc);

				sprintf(sqlstmt, "%s %s %s default current %s",  hsqlstmt, colname, 
							  	  	  arr_col[idx].sqltext, s_dummy);
				break;

			case 'N':  /* null */
				sprintf(sqlstmt, "%s %s %s %s",  hsqlstmt, colname, 
							  	  	  arr_col[idx].sqltext, "default null");
				break;

			case 'T':  /* today */
				sprintf(sqlstmt, "%s %s %s %s",  hsqlstmt, colname, 
							  	  	  arr_col[idx].sqltext, "default today");
				break;

			case 'S':  /* sitename */
				sprintf(sqlstmt, "%s %s %s %s",  hsqlstmt, colname, 
							  	  	  arr_col[idx].sqltext, "default sitename");
				break;

			default:   /* unknown */
				sprintf(sqlstmt, "%s %s %s %s",  hsqlstmt, colname, 
							  	  	  arr_col[idx].sqltext, "unknown default ???");
				break;

		}

		if (!arr_col[idx].nullable)
			strcat(sqlstmt, " not null");

		strcat(sqlstmt, ",");

		if (!found)
			found=TRUE;

		cnt_default++;

	}

	EXEC SQL close c_def;
	dberror("close c_def");

	/*
		found is FALSE if the cursor did not
		find any rows in table "sysdefaults"
		so we return to the calling fuction
		skipping the alter table.
		otherwise found has been set to TRUE
		inside the cursor loop 
	*/
	if (!found)
		return;

	/* terminate alter table statement */
	len = strlen(sqlstmt) - 1;
	sqlstmt[len] = ')';

	set_connect("dbsrv_target", __LINE__);

	/* prepare and execute sql statement */
	EXEC SQL execute immediate :sqlstmt;
	dberror(sqlstmt);

	/* print info */
	sprintf(msg, "[%d] default constraint(s) added...", cnt_default);
	print_info(msg);

	set_connect("dbsrv_source", __LINE__);

}

/* -------------------------------------------------------------------------- */

/* updstat statistics for the generated table */
static void updstat(void)
{

	set_connect("dbsrv_target", __LINE__);

	sprintf(sqlstmt, "update statistics for table \"%s\".%s", s_st.owner, s_mt.tabn_target);

	EXEC SQL execute immediate :sqlstmt;
	dberror(sqlstmt);

	print_info(sqlstmt);


}

/* -------------------------------------------------------------------------- */

static int create_syn(void)
{
	EXEC SQL begin declare section;
		int count_source;	
		int count_target;	
	EXEC SQL end declare section;

	set_connect("dbsrv_target", __LINE__);

	sprintf(sqlstmt, "select count(*) from %s\n", s_mt.tabn_target);
	EXEC SQL prepare p_cnt1 from :sqlstmt;
	dberror("prepare p_cnt1");

	EXEC SQL execute p_cnt1 into :count_target;
	dberror("execute p_cnt1");

	set_connect("dbsrv_source", __LINE__);

	sprintf(sqlstmt, "select count(*) from %s\n", s_mt.tabn_source);
	EXEC SQL prepare p_cnt2 from :sqlstmt;
	dberror("prepare p_cnt2");

	EXEC SQL execute p_cnt2 into :count_source;
	dberror("execute p_cnt2");

	if (count_source != count_target)
	{
		sprintf(msg, "count(*) tabn_source: %d | count(*) tabn_target: %d - "
				       "ABORT ", count_source, count_target);
		print_info(msg);
		return (FALSE);
	}

	print_info("count(*) of source and target table is equal...");

	if (!db_source_is_ansi)
	{
		EXEC SQL begin work;
		dberror("begin work");
	}

	/* drop the source table */
	sprintf(sqlstmt, "drop table %s", s_mt.tabn_source);
	EXEC SQL execute immediate :sqlstmt;
	dberror(sqlstmt);
	print_info(sqlstmt);

	/* create the synonym */
	sprintf(sqlstmt, "create synonym \"%s\".%s for %s@%s:%s", 
						  s_st.owner, s_mt.tabn_source,
						  s_mt.db_target, s_mt.dbsrv_target, s_mt.tabn_target);
	EXEC SQL execute immediate :sqlstmt;
	dberror(sqlstmt);

	EXEC SQL commit work;
	dberror("commit work");

	print_info(sqlstmt);

	return (TRUE);

}

/* -------------------------------------------------------------------------- */

/* insert new job in table "movetab_status" */
static int store_job(p_mt)
	EXEC SQL begin declare section;
		parameter struct movetab_status_s *p_mt;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		int dummy;
	EXEC SQL end declare section;
	int job_id=0;

	set_connect("dbsrv_mt", __LINE__);  

	/*
		create table "movetab_status" if it does not exists
	*/
	if (!get_mt_owner())
	{


		EXEC SQL
			create table movetab_status
			(
			job_id         serial not null primary key,
			job_created    datetime year to second default current year to second 
								not null,
			job_status     char(1) not null 
								check (job_status in ("N","R","P","F","C")),
			job_comment    varchar(255, 20),
			start_time     datetime year to second, 
			finish_time    datetime year to second,
			max_commit     int not null,
			retries        int default 0 not null,
			drop_table		char(1) default "N" not null
								check (drop_table in ("Y","N")),
			grant_priv		char(1) default "N" not null
								check (grant_priv in ("Y","N")),
			er_flag   		char(1) default "N" not null
								check (er_flag in ("Y","N")),
			frag_flag  		char(1) default "N" not null
								check (frag_flag in ("Y","N")),
			dbsrv_source   varchar(18,5) not null,
			db_source      varchar(18,5) not null,
			tabn_source    varchar(18,5) not null,
			nrows_source   int not null,
			dbsrv_target   varchar(18,5) not null,
			db_target      varchar(18,5) not null,
			tabn_target    varchar(18,5) not null,
			dbspace_target varchar(18,5) not null,
			nrows_target   int default 0 not null
			) extent size 2000 next size 500 lock mode row;

			dberror("create table movetab_status");
			print_info("table \"movetab_status\" created");

			dummy = get_mt_owner();
			
	}

	/*
		prepare SQL-insert	
	*/
	sprintf(sqlstmt, "insert into %s.movetab_status "
						  "( "
						  "job_status, "
						  "max_commit, "
						  "drop_table, "
						  "grant_priv, "
						  "er_flag, "
						  "frag_flag, "
						  "dbsrv_source, "
						  "db_source, "
						  "tabn_source, "
						  "nrows_source, "
						  "dbsrv_target, "
						  "db_target, "
						  "tabn_target, "
						  "dbspace_target "
						  ") "
						  "values (?,?,?,?,?,?,?,?,?,?,?,?,?,?)", mt_owner);

	EXEC SQL prepare p_ins_mt from :sqlstmt;
	dberror(sqlstmt);

	/*
		insert job in table "movetab_status"
	*/
	EXEC SQL execute p_ins_mt
		using :p_mt->job_status,
			   :p_mt->max_commit,
   			:p_mt->drop_table,
   			:p_mt->grant_priv,
   			:p_mt->er_flag,
   			:p_mt->frag_flag,
   			:p_mt->dbsrv_source,
   			:p_mt->db_source,
   			:p_mt->tabn_source,
   			:p_mt->nrows_source,
   			:p_mt->dbsrv_target,
   			:p_mt->db_target,
   			:p_mt->tabn_target,
   			:p_mt->dbspace_target;
	dberror("execute p_ins_mt");

	/* get serial value for the inserted row */
	job_id = sqlca.sqlerrd[1];

	EXEC SQL free p_ins_mt;
	dberror("free p_ins_mt");

	return(job_id);

}

/* -------------------------------------------------------------------------- */

/* check table "movetab_status" */
static void get_job(job_id)
	EXEC SQL begin declare section;
		parameter int job_id;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		char default_conn[31];
	EXEC SQL end declare section;


	/*
		set lock mode and isolation level for fetching
		jobs from table "movetab_status"
	*/
	EXEC SQL set lock mode to wait 5;
	dberror("set lock mode to wait 5");

	EXEC SQL set isolation to dirty read;
	dberror("set isolation to dirty read");


	if (job_id == 0)
	{
		/*
			get all job(s) with job_status
				N -> New Job
				P -> Partial Complete
			ignore job(s) with job_status
				F -> Failed Job
				R -> Running Job
		*/
		sprintf(sqlstmt, "select * from %s.movetab_status "
							 "where job_status in (\"N\",\"P\")", mt_owner);
	}
	else  /* job_id != 0 */
	{
		/*
			get specific job identified by job_id
		*/
		sprintf(sqlstmt, "select * from %s.movetab_status "
						  	  "where job_id = %d", mt_owner, job_id);
	}

	EXEC SQL prepare p_job from :sqlstmt;
	dberror(sqlstmt);

	/* get outstanding jobs from table "movetab_status" */
	EXEC SQL declare c_job cursor with hold for p_job;
	dberror("declare c_job");

	EXEC SQL open c_job;
	dberror("open c_job");

	EXEC SQL fetch c_job into :s_mt;
	dberror("fetch c_job");

	if (SQLCODE == SQLNOTFOUND)
	{
		sprintf(msg, "no outstanding job(s) in table \"movetab_status\"");
		print_info(msg);
		finish_info();
		EXEC SQL close c_job;
		dberror("close c_job");
		EXEC SQL commit work; /* without error handling */
		EXEC SQL disconnect all;
		dberror("disconnect all");
		exit(0);	
	}

	EXEC SQL close c_job;
	dberror("close c_job");

	/*
		save last job_status
	*/
	strcpy(last_job_status, s_mt.job_status);

	/*
		if we are NOT in delay mode
		-> set job_status to "R" -> Running Job
		-> print info message
	*/
	if (!delay_mode)
	{
		sprintf(sqlstmt, "update %s.movetab_status "
							  "set job_status = \"R\", start_time = current "
							  "where job_id = %d", 
							  mt_owner, s_mt.job_id);

		EXEC SQL execute immediate :sqlstmt;
		dberror(sqlstmt);

	}

}

/* -------------------------------------------------------------------------- */

/* show job information */
static void show_job_info()
{


	sprintf(msg, "JOB-ID: [%d] | FROM: [%s@%s:%s] | TO: [%s@%s:%s]", 
					 s_mt.job_id, 
					 s_mt.db_source, s_mt.dbsrv_source,s_mt.tabn_source, 
					 s_mt.db_target, s_mt.dbsrv_target, s_mt.tabn_target);
	print_info(msg);

	sprintf(msg, "[%d] rows must be transfered...", 
				     s_mt.nrows_source - s_mt.nrows_target);
	print_info(msg);

}

/* -------------------------------------------------------------------------- */

static void set_jobstatus(v_job_status, line, fktname, sql_err, isam_err)
	EXEC SQL begin declare section;
		parameter char  *v_job_status;  /* job_status to set */
	EXEC SQL end declare section;
	int   line;           /* error line in source code module */
	char  *fktname;       /* error statement */
	int   sql_err;        /* sqlca.sqlcode */
	int   isam_err;       /* sqlca.sqlerrd[1] */
{
	int count=0;
	char h_string[100];

	/*
		put some information in job_comment
		in relation to the job_status
	*/
	switch (v_job_status[0])
	{
		case 'C':
			strcpy(s_mt.job_comment, "job finished SUCCESSFULLY !");
			dtcurrent(&s_mt.finish_time);
			break;
		case 'P':
			/*
				if max number of retries reached, disable job
				(set job_status to F->Failed)
			*/
			s_mt.retries++;
			if (s_mt.retries >= MAX_RETRIES)
			{
				strcpy(v_job_status, "F");
				sprintf(s_mt.job_comment, "MAX_RETRIES [%d] reached - job marked "
									           "as \"F\"->Failed !", MAX_RETRIES);
			}
			else
				strcpy(s_mt.job_comment, "");

			if (strlen(fktname) > 45)
				fktname[45] = '\0';
			sprintf(h_string, " Line %d | SQL %d | ISAM %d | Stmt [%s]\0", 
								     line, sql_err, isam_err, fktname);
			strcat(s_mt.job_comment, h_string);	
			break;
		case 'F':
			if (strlen(fktname) > 45)
				fktname[45] = '\0';
			sprintf(s_mt.job_comment, "Line %d | SQL %d | ISAM %d | Stmt [%s]\0", 
										     line, sql_err, isam_err, fktname);
			break;
		default:
			sprintf(s_mt.job_comment, "ERROR: unknown job_status [%s]!", v_job_status);
			break;
	}


	/*
		update the control table 
	*/

	if (debug_on)
		show_movetab();

	set_connect("dbsrv_mt", __LINE__);

	sprintf(sqlstmt, "update %s.movetab_status set "
						  "job_status = ?, "
						  "job_comment = ?, " 
						  "retries = ?, " 
						  "finish_time = ? " 
						  "where job_id = %d", 
						  mt_owner, s_mt.job_id);

	EXEC SQL prepare p_upd_mt from :sqlstmt;
	dberror(sqlstmt);

	EXEC SQL execute p_upd_mt 
		using :v_job_status,
			   :s_mt.job_comment,
			   :s_mt.retries,
			   :s_mt.finish_time;
	dberror("execute p_upd_mt");

	EXEC SQL free p_upd_mt;
	dberror("free p_upd_mt");

	sprintf(msg, "JOB-ID: [%d] -> new job_status: [%s]...", 
					 s_mt.job_id, v_job_status);
	print_info(msg);

}

/* -------------------------------------------------------------------------- */

/* setting new database connection */
static void set_connect(req_conn_name, line)
	EXEC SQL begin declare section;
		parameter char *req_conn_name;
	EXEC SQL end declare section;
	int line;
{
	EXEC SQL begin declare section;
		string curr_conn_name[30];
	EXEC SQL end declare section;

	/*
		no connection switch necessary, if DB@DBSRV_NAME is equal
		for source- and target-server
	*/
	if (dbsrv_equal)
		return;


	/*
		get current connection name
	*/
	EXEC SQL get diagnostics exception 1
		:curr_conn_name = CONNECTION_NAME;

	/*
		if current connection name and requested connection name
		are the same, no connection-switch is necessary
	*/
	if (strcmp(req_conn_name, curr_conn_name) == STRCMP_OK)
	{
		/*
		sprintf(msg, "req_conn_name: [%s] | curr_conn_name: [%s] "
						 "-> no connection-switch necessary...", 
						 req_conn_name, curr_conn_name);
		print_info(msg);
		*/
		return;
	}

	sprintf(msg, "line [%d]: set connection \"%s\"", line, req_conn_name);
	EXEC SQL set connection :req_conn_name;
	dberror(msg);

	/*
	print_info(msg);
	sprintf(msg, "curr_conn_name (before set connect): [%s]", curr_conn_name);
	print_info(msg);
	*/

}

/* -------------------------------------------------------------------------- */

static void create_idx(idx_type, idx_count)
	char idx_type;   /* index type 'U' Unique or 'D' Duplicate */
	int  idx_count;  /* number of indexes */
{
	int i=0;

	set_connect("dbsrv_target", __LINE__);

	/* for every create index statement in arr_cridx */
	for (i=0; i < idx_count; i++)
	{

		/* skip this statement if index type is different */
		if (idx_type != s_arridx[i].idxtype[0]) 
				continue;

		$execute immediate :s_arridx[i].idxstmt;
		if ((batch_mode) && ((SQLCODE == IDX_IN_DB) || (SQLCODE == IDX_ON_COL)))
		{
			sprintf(msg, "index \"%s\" type \"%s\" already exists", 
							 s_arridx[i].idxname, s_arridx[i].idxtype);
		}
		else
		{
			dberror(s_arridx[i].idxstmt);
			sprintf(msg, "index \"%s\" type \"%s\" created", 
							 s_arridx[i].idxname, s_arridx[i].idxtype);
		}
		print_info(msg);
	}

	if (db_target_is_ansi)
	{
		EXEC SQL commit work;
		dberror("commit work");
	}
	
}

/* -------------------------------------------------------------------------- */

/* get some information from the sysmaster database */
static void get_sm_info(void)
{
	EXEC SQL begin declare section;
		int nrows;
		int npused;
		int page_size;
		short ind_nrows;
		short ind_npused;
	EXEC SQL end declare section;

	print_info("selecting information from sysmaster");

	/* 
		generate sql-statement
		if "partnum" is 0, than this is a fragmented table, so we have to get 
		the summary of all fragments for "sti.ti_npused" and "sti.ti_nrows".
		in this case search criteria is "stn.dbsname" and "stn.tabname".
	   if "partnum" is not 0, we don't need the summary values and we can
		search with the "partnum"-value which will be faster.
	*/
	if (s_st.partnum == 0)
	{
		sprintf(sqlstmt, "select sum(ti_npused), sum(ti_nrows) "
							  "from  sysmaster:'informix'.systabinfo sti, sysmaster:'informix'.systabnames stn "
							  "where stn.partnum = sti.ti_partnum "
							  "and   stn.dbsname = \"%s\" "
							  "and   stn.tabname = \"%s\"",
							  s_mt.db_source, s_st.tabname);
	}
	else
	{
		sprintf(sqlstmt, "select ti_npused, ti_nrows "
							  "from  sysmaster:'informix'.systabinfo sti, sysmaster:'informix'.systabnames stn "
							  "where stn.partnum = sti.ti_partnum "
							  "and   stn.partnum = %d ",
							  s_st.partnum);
	}

	/*
		prepare and execute statement
	*/
	EXEC SQL prepare p_sm from :sqlstmt;
	dberror(sqlstmt);
	EXEC SQL execute p_sm 
		into :npused indicator :ind_npused , 
			  :nrows  indicator :ind_nrows;
	dberror("execute p_sm");

	/*
		test indicator variables
	*/
	if (ind_npused == -1)
		npused=0;
	if (ind_nrows == -1)
		nrows=0;

	/* store number of rows in struct s_mt */
	s_mt.nrows_source = nrows;

	/*
		determine pagesize of this system
	*/
	strcpy(sqlstmt, "select (sh_pagesize/1024) from sysmaster:'informix'.sysshmvals");
	EXEC SQL prepare p_shmvals from :sqlstmt;
	dberror(sqlstmt);

	EXEC SQL execute p_shmvals into :page_size;
	dberror("execute p_shmvals");

	/* 
		calculate extent sizes 
		later we will expand the create table statement
		(crtab) with this information
	*/
	ext_size  = (npused * page_size * 1.2);
	next_size = (ext_size / 10);

	/* if to low, set extent sizes to minimum */
	if (ext_size < 16)
		ext_size = 16;

	if (next_size < 16)
		next_size = 16;
					
}

/* -------------------------------------------------------------------------- */

static void grant_priv(v_tabid)
	EXEC SQL begin declare section;
		parameter int v_tabid;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		struct
		{
			int    rowid;
			string grantor[9];
			string grantee[9];
			string tabauth[9];
		} s_grant;
	EXEC SQL end declare section;
	int i=0;

	/*
		connect to source-database
	*/
	set_connect("dbsrv_source", __LINE__);

	/*
		the result must be sorted by rowid because 
		the execution order of the grant statements
		must be sequential (same order as original grant-statements)
	*/
	EXEC SQL declare c_grant cursor for
		select rowid, grantor, grantee, tabauth
		from  'informix'.systabauth
		where tabid = :v_tabid
		order by rowid;
	dberror("declare c_grant");

	EXEC SQL open c_grant;
	dberror("open c_grant");

	for (;;)
	{
		EXEC SQL fetch c_grant into :s_grant;
		dberror("fetch c_grant");
		if (SQLCODE == SQLNOTFOUND)
			break;

		for (i=0; i < 9; i++)
		{
			strcpy(sqlstmt, "grant");
			switch (tolower(s_grant.tabauth[i]))
			{
				case 's':
					strcat(sqlstmt, " select");
					break;
				case 'u':
					strcat(sqlstmt, " update");
					break;
				case 'i':
					strcat(sqlstmt, " insert");
					break;
				case 'd':
					strcat(sqlstmt, " delete");
					break;
				case 'x':
					strcat(sqlstmt, " index");
					break;
				case 'a':
					strcat(sqlstmt, " alter");
					break;
				case 'r':
					strcat(sqlstmt, " references");
					break;
				case '*':
					get_col_priv(v_tabid, s_grant.grantor);
					continue;
				default:
					continue;  /* for loop */
			}
			strcpy(hsqlstmt, sqlstmt);

			if (isupper(s_grant.tabauth[i]))
			{
				sprintf(sqlstmt, "%s on \"%s\".%s to \"%s\" with grant option as \"%s\"", 
										hsqlstmt, s_st.owner, s_mt.tabn_target, 
										s_grant.grantee, s_grant.grantor);
			}
			else
			{
				sprintf(sqlstmt, "%s on \"%s\".%s to \"%s\" as \"%s\"", 
										hsqlstmt, s_st.owner, s_mt.tabn_target, 
										s_grant.grantee, s_grant.grantor);
			}

			/*
			print_info("table-access permissions selected...");
			*/

			set_connect("dbsrv_target", __LINE__);

			EXEC SQL execute immediate :sqlstmt;
			dberror(sqlstmt);
			print_info(sqlstmt);

			set_connect("dbsrv_source", __LINE__);

		}

	}

	EXEC SQL close c_grant;
	dberror("close c_grant");

	EXEC SQL free c_grant;
	dberror("free c_grant");

	print_info("privileges on table granted");

}

/* -------------------------------------------------------------------------- */

static void get_col_priv(v_tabid, v_grantor)
	EXEC SQL begin declare section;
		parameter int v_tabid;
		parameter char *v_grantor;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		struct
		{
			string grantor[9];
			string grantee[9];
			string colname[19];
			string colauth[4];
		} s_grant_col;
	EXEC SQL end declare section;
	int i=0;
	static int is_prep=FALSE;

	/*
		prepare statement, declare cursor
		if called first time
	*/
	if (!is_prep)
	{
		strcpy(sqlstmt, "select sca.grantor, sca.grantee, "
						 	 "sc.colname, sca.colauth "
			          	 "from  'informix'.syscolauth sca, 'informix'.syscolumns sc "
			          	 "where sca.tabid   = sc.tabid "
							 "and   sca.colno   = sc.colno "
							 "and   sca.grantor = ? "
			           	 "and   sca.tabid = ?");

		EXEC SQL prepare p_col_priv from :sqlstmt;
		dberror(sqlstmt);

		EXEC SQL declare c_col_priv cursor for p_col_priv;
		dberror("declare c_col_priv");

		is_prep=TRUE;
	}

	/*      
		open cursor with given tabid
	*/
	EXEC SQL open c_col_priv using :v_grantor, :v_tabid;
	dberror("open c_col_priv");

	/*
		loop thru result set
	*/
	for (;;)
	{

		EXEC SQL fetch c_col_priv into :s_grant_col;
		dberror("fetch c_col_priv");
		if (SQLCODE == SQLNOTFOUND)
			break;

		for (i=0; i < 4; i++)
		{
			strcpy(sqlstmt, "grant");
			switch (tolower(s_grant_col.colauth[i]))
			{
				case 's':
					strcat(sqlstmt, " select");
					break;
				case 'u':
					strcat(sqlstmt, " update");
					break;
				case 'r':
					strcat(sqlstmt, " references");
					break;
				default:
					continue;  /* for loop */
			}
			strcpy(hsqlstmt, sqlstmt);

			if (isupper(s_grant_col.colauth[i]))
			{
				sprintf(sqlstmt, "%s (%s) on \"%s\".%s to \"%s\" with grant option as \"%s\"", 
										hsqlstmt, s_grant_col.colname,
										s_st.owner, s_mt.tabn_target,
										s_grant_col.grantee, s_grant_col.grantor);
			}
			else
			{
				sprintf(sqlstmt, "%s (%s) on \"%s\".%s to \"%s\" as \"%s\"", 
										hsqlstmt, s_grant_col.colname,
										s_st.owner, s_mt.tabn_target, 
										s_grant_col.grantee, s_grant_col.grantor);
			}

			set_connect("dbsrv_target", __LINE__); 

			EXEC SQL execute immediate :sqlstmt;
			dberror(sqlstmt);

			print_info(sqlstmt);

			set_connect("dbsrv_source", __LINE__);  
		}

	}

	EXEC SQL close c_col_priv;
	dberror("close c_col_priv");

}

/* -------------------------------------------------------------------------- */

static void create_tab(void)
{

	set_connect("dbsrv_target", __LINE__);

	EXEC SQL execute immediate :crtab;
	if ((batch_mode) && (SQLCODE == TABLE_EXISTS))
		sprintf(msg, "table %s already exists", s_mt.tabn_target);
	else
	{
		dberror(crtab);
		sprintf(msg, "table \"%s\" created", s_mt.tabn_target);
	}

	print_info(msg);

	if (db_target_is_ansi)
	{
		EXEC SQL commit work;
		dberror("commit work");
	}

}

/* -------------------------------------------------------------------------- */

static void get_col_info(void)
{
	EXEC SQL begin declare section;
		short count;
		short type;
		short length;
		char  name[MAX_LEN+1];
		short scale;
		short precision;
		short nullable;
		short idx=0;
		int   collength;
	EXEC SQL end declare section;

	char time_start[20];
	char time_end[20];
	char dtbuf[80];
	char lock_mode[5];
	char *pc;
	int  blob_cnt=0;
	int  frag_table_found=FALSE;

	/* prepare select for syscolumns:collength info */
	EXEC SQL prepare p_col from 
		"select collength from \
		 'informix'.syscolumns sc \
		 where sc.tabid = ? \
		 and   sc.colname = ?";
	dberror("prepare p_col");

	/* built select statement */
	sprintf(sqlstmt, "select * from \"%s\".%s", s_st.owner, s_mt.tabn_source);
	EXEC SQL prepare p_sel from :sqlstmt;
	dberror(sqlstmt);

	/* allocate descriptor for select */
	EXEC SQL allocate descriptor "desc_sel" with max MAX_COLS;
	dberror("allocate descriptor \"desc_sel\"");

	/* describe this statement to get column information */
	EXEC SQL describe p_sel using sql descriptor "desc_sel";
	dberror("describe p_sel");

	/* get descriptor count field */
	EXEC SQL get descriptor "desc_sel" :count=count;
	dberror("get descritpor \"desc_sel\"");

	/* max. number of allowed columns reached ? */
	if (count > MAX_COLS)
	{
		sprintf(msg, "ERROR: get descriptor \"desc_sel\" returned [%d] columns, MAX_COLS is [%d]",
						 count, MAX_COLS);
		print_info(msg);
		finish_info();
		exit(1);
	}

	/* 
		setting global variable 
		-> holds number of columns in table
	*/
	col_count = count;

	sprintf(crtab,  "create table \"%s\".%s\n(\n", s_st.owner, 
						 s_mt.tabn_target);
	strcpy(h_crtab, crtab);

	if (!dbsrv_equal)
		sprintf(instab, "insert into %s@%s:\"%s\".%s values (", 
						 	 s_mt.db_target, s_mt.dbsrv_target, 
							 s_st.owner, s_mt.tabn_target);
	else
		sprintf(instab, "insert into %s:\"%s\".%s values (", 
						 	 s_mt.db_target, s_st.owner, s_mt.tabn_target);

	/* 
		read the described column information 
		- generate the create table statement
		- generate the insert statement
	*/
	for (idx=1; idx <= count; idx++)
	{
		/* generate insert statement */
		strcat(instab, "?,");

		/* get descriptor count field */
		EXEC SQL get descriptor "desc_sel" value :idx
			:type      = type,
			:length    = length,
			:name      = name,
			:scale     = scale,
			:precision = precision,
			:nullable  = nullable;
		dberror("get descriptor \"desc_sel\"");

		arr_col[idx-1].sqltype =  type;
		arr_col[idx-1].nullable = nullable;

		switch(type)
		{
			case SQLCHAR:
				sprintf(crtab, "%s %s char(%d)", h_crtab, name, length);
				strcpy(arr_col[idx-1].colname, name);
				sprintf(arr_col[idx-1].sqltext, "char(%d)", length);
				break;

			case SQLNCHAR:
				sprintf(crtab, "%s %s nchar(%d)", h_crtab, name, length);
				strcpy(arr_col[idx-1].colname, name);
				sprintf(arr_col[idx-1].sqltext, "nchar(%d)", length);
				break;

			case SQLSMINT:
				sprintf(crtab, "%s %s smallint", h_crtab, name);
				strcpy(arr_col[idx-1].colname, name);
				strcpy(arr_col[idx-1].sqltext, "smallint");
				break;

			case SQLINT:
				sprintf(crtab, "%s %s integer", h_crtab, name);
				strcpy(arr_col[idx-1].colname, name);
				strcpy(arr_col[idx-1].sqltext, "integer");
				break;

			case SQLFLOAT:
				sprintf(crtab, "%s %s float", h_crtab, name);
				strcpy(arr_col[idx-1].colname, name);
				strcpy(arr_col[idx-1].sqltext, "float");
				break;

			case SQLSMFLOAT:
				sprintf(crtab, "%s %s smallfloat", h_crtab, name);
				strcpy(arr_col[idx-1].colname, name);
				strcpy(arr_col[idx-1].sqltext, "smallfloat");
				break;

			case SQLSERIAL:
				sprintf(crtab, "%s %s serial", h_crtab, name);
				strcpy(arr_col[idx-1].colname, name);
				strcpy(arr_col[idx-1].sqltext, "serial");
				break;

			case SQLDATE:
				sprintf(crtab, "%s %s date", h_crtab, name);
				strcpy(arr_col[idx-1].colname, name);
				strcpy(arr_col[idx-1].sqltext, "date");
				break;

			case SQLDECIMAL:
				sprintf(crtab, "%s %s decimal(%d,%d)", h_crtab, name,
									  PRECTOT(length), PRECDEC(length));
				strcpy(arr_col[idx-1].colname, name);
				sprintf(arr_col[idx-1].sqltext, "decimal(%d,%d)", 
						  PRECTOT(length), PRECDEC(length));
				break;

			case SQLMONEY:
				sprintf(crtab, "%s %s money(%d,%d)", h_crtab, name,
									  PRECTOT(length), PRECDEC(length));
				strcpy(arr_col[idx-1].colname, name);
				sprintf(arr_col[idx-1].sqltext, "money(%d,%d)", 
						  PRECTOT(length), PRECDEC(length));
				break;

			case SQLDTIME:
				/*
				decode_dt(TU_START(length), time_start);
				decode_dt(TU_END(length), time_end);
				*/

				/* undocumented function for decoding datetime datatypes */
				dtbuf [rtudesc((type & SQLTYPE), length, dtbuf)] = '\0';
				sprintf(crtab, "%s %s datetime %s ", h_crtab, name, dtbuf);
				strcpy(arr_col[idx-1].colname, name);
				sprintf(arr_col[idx-1].sqltext, "datetime %s", dtbuf);
				break;

			case SQLINTERVAL:
				/*
				decode_dt(TU_START(length), time_start);
				decode_dt(TU_END(length), time_end);
				*/

				/* undocumented function for decoding interval datatypes */
				dtbuf [rtudesc((type & SQLTYPE), length, dtbuf)] = '\0';
				sprintf(crtab, "%s %s interval %s ", h_crtab, name, dtbuf);
				strcpy(arr_col[idx-1].colname, name);
				sprintf(arr_col[idx-1].sqltext, "interval %s", dtbuf);
				break;

			case SQLVCHAR:
				/* we must select the collength field from syscolumns
					otherwise the macros VCMIN/VCMAX will not work 
					because the length field from the sql descriptor
					has a different value stored (e.g. max vchar size) */
				EXEC SQL execute p_col into :collength 
					using:s_st.tabid, :name;
				dberror("execute p_col");
				sprintf(crtab, "%s %s varchar(%d,%d)", h_crtab, name,
									  VCMAX(collength), VCMIN(collength));
				strcpy(arr_col[idx-1].colname, name);
				sprintf(arr_col[idx-1].sqltext, "varchar(%d,%d)",
						  VCMAX(collength), VCMIN(collength));
				break;

			case SQLNVCHAR:
				/* we must select the collength field from syscolumns
					otherwise the macros VCMIN/VCMAX will not work 
					because the length field from the sql descriptor
					has a different value stored (e.g. max vchar size) */
				EXEC SQL execute p_col into :collength 
					using:s_st.tabid, :name;
				dberror("execute p_col");
				sprintf(crtab, "%s %s nvarchar(%d,%d)", h_crtab, name,
									  VCMAX(collength), VCMIN(collength));
				strcpy(arr_col[idx-1].colname, name);
				sprintf(arr_col[idx-1].sqltext, "nvarchar(%d,%d)",
						  VCMAX(collength), VCMIN(collength));
				break;

			case SQLBYTES:
				sprintf(crtab, "%s %s byte", h_crtab, name);
				strcpy(arr_col[idx-1].colname, name);
				strcpy(arr_col[idx-1].sqltext, "byte");
   			blob_data[blob_cnt].loc_loctype = LOCMEMORY;
			   blob_data[blob_cnt].loc_bufsize = -1;
				blob_data[blob_cnt].loc_mflags  =  0;
				blob_data[blob_cnt].loc_oflags  =  0;
				EXEC SQL set descriptor "desc_sel" value :idx data = :blob_data[blob_cnt];
				blob_cnt++;
				break;

			case SQLTEXT:
				sprintf(crtab, "%s %s text", h_crtab, name);
				strcpy(arr_col[idx-1].colname, name);
				strcpy(arr_col[idx-1].sqltext, "text");
   			blob_data[blob_cnt].loc_loctype = LOCMEMORY;
			   blob_data[blob_cnt].loc_bufsize = -1;
				blob_data[blob_cnt].loc_mflags  =  0;
				blob_data[blob_cnt].loc_oflags  =  0;
				EXEC SQL set descriptor "desc_sel" value :idx data = :blob_data[blob_cnt];
				blob_cnt++;
				break;

			default:
				sprintf(crtab, "%s %s ???,", h_crtab, name);
				strcpy(arr_col[idx-1].colname, name);
				strcpy(arr_col[idx-1].sqltext, "???");
				break;

		}

		/*
			temporary solution
			should be advanced in next version
		*/
		if (blob_cnt >= MAX_BLOB)
		{
			fprintf(stderr, "MAX_BLOB [%d] reached !\n", MAX_BLOB);
			exit(1);
		}

		if (!nullable)
		{
			strcpy(h_crtab, crtab);
			sprintf(crtab, "%s not null", h_crtab);
		}

		strcat(crtab, ",\n");
		strcpy(h_crtab, crtab);

		/* truncate colname */
		pc = arr_col[idx-1].colname;
		while ((*pc) && (*pc != SPACE))
			pc++;	
		*pc = 0;

	}

	/* locklevel page or row ? */
	if (s_st.locklevel[0] == 'P')
		strcpy(lock_mode, "page");
	else
		strcpy(lock_mode, "row");

	print_debug(1, "FUNCTION: get_col_info()");
	sprintf(dbg, "crtab: %s", crtab);
	print_debug(0, dbg);

	/* change "," to "" at the end of the sql statement */
	crtab[strlen(crtab)-2] = '\0';
	
	print_debug(2, dbg);

	/*
		get fragmentation information from "sysfragments"
		if frag_flag is given
	*/		
	if (s_mt.frag_flag[0] == 'Y')
		frag_table_found = check_fragm("T", crtab, "");

	/*
		expand Create-Table statement with extent and
		lock mode information
	*/
	strcpy(h_crtab, crtab);

	/*
		if "-F" flag is given and table fragmentation
		has been found in function "check_fragm()"
	*/
	if ((s_mt.frag_flag[0] == 'Y') && (frag_table_found))
	{
		sprintf(crtab, "%s\nextent size %d next size %d lock mode %s;", 
						   h_crtab, ext_size, next_size,
						   lock_mode);
	}
	else
	{
		sprintf(crtab, "%s\n) in %s extent size %d next size %d lock mode %s;", 
						   h_crtab, s_mt.dbspace_target, ext_size, next_size,
						   lock_mode);
	}

	print_debug(1, "FUNCTION: get_col_info()");
	sprintf(dbg, "crtab: %s", crtab);
	print_debug(2, dbg);

	instab[strlen(instab)-1] = '\0';
	strcat(instab, ");");

	/*
		if table has blobs and ER-flag is turned on,
		set global blob-flag for ignoring blob errors: 
		-604 cannot read blob
		-164 Blob stamp is incorrect
	*/
	if ((blob_cnt) && (s_mt.er_flag[0] == 'Y'))
		blob_flag = TRUE;

}

/* -------------------------------------------------------------------------- */

/*
	check for fragmentation information
	in "sysfragments"
*/
static int check_fragm(frag_type, p_sql, p_idxname)
	EXEC SQL begin declare section;
		parameter char *frag_type;
		parameter char *p_sql;
		parameter char *p_idxname;
	EXEC SQL end declare section;
{
	EXEC SQL begin declare section;
		string my_sqlstmt[MAX_STRING];
	EXEC SQL end declare section;
	char *p_exprtext;
	int init_frag=FALSE;
	int frag_found=FALSE;
	int buf_size=0;

	print_debug(1, "FUNCTION_BEGIN: check_fragm()");
	sprintf(dbg, "p_sql         : %s", p_sql);
	print_debug(0, dbg);
	sprintf(dbg, "frag_type     : %s", frag_type);
	print_debug(0, dbg);
	sprintf(dbg, "init_frag     : %d", init_frag  );
	print_debug(2, dbg);

	/*
		construct SQL-query
	*/
	strcpy(my_sqlstmt, "select fragtype, indexname, strategy, "
							 "evalpos, exprtext, dbspace "
						    "from 'informix'.sysfragments "
						    "where fragtype  = ? "
						    "and   tabid     = ? ");

	/* 
		prepare SQL-statement
	*/
	EXEC SQL prepare p_sf from :my_sqlstmt;
	dberror(my_sqlstmt);

	/*
		declare/open DB-cursor
	*/
	EXEC SQL declare c_sf cursor for p_sf;
	dberror("declare c_sf");

	EXEC SQL open c_sf using :frag_type, :s_st.tabid;
	dberror("open c_sf");


	for (;;)
	{

		/*
			locate Blob in memory
		*/
		s_sf.exprtext.loc_loctype = LOCMEMORY;
   	s_sf.exprtext.loc_bufsize = -1;
		s_sf.exprtext.loc_mflags  =  0;
		s_sf.exprtext.loc_oflags  =  0;

		EXEC SQL fetch c_sf 
			into :s_sf.fragtype,
				  :s_sf.indexname,
				  :s_sf.strategy,
				  :s_sf.evalpos,
				  :s_sf.exprtext,
				  :s_sf.dbspace;
		dberror("fetch_c_sf");

		if (SQLCODE == SQLNOTFOUND)
			break;

		/*
			get size of blob retrieved and
			terminate string
		*/
		buf_size = s_sf.exprtext.loc_size;
		if (buf_size > 0)
			s_sf.exprtext.loc_buffer[buf_size] = '\0';

		print_debug(1, "FUNCTION: check_fragm()");

		sprintf(dbg, "s_sf.fragtype    : %s", s_sf.fragtype );
		print_debug(0, dbg);
		sprintf(dbg, "s_sf.indexname   : %s", s_sf.indexname);
		print_debug(0, dbg);
		sprintf(dbg, "s_sf.strategy    : %s", s_sf.strategy );
		print_debug(0, dbg);
		sprintf(dbg, "s_sf.evalpos     : %d", s_sf.evalpos  );
		print_debug(0, dbg);
		sprintf(dbg, "s_sf.exprtext    : %s", s_sf.exprtext.loc_buffer  );
		print_debug(0, dbg);
		sprintf(dbg, "s_sf.loc_bufsize : %d", s_sf.exprtext.loc_bufsize  );
		print_debug(0, dbg);
		sprintf(dbg, "s_sf.loc_size    : %d", s_sf.exprtext.loc_size  );
		print_debug(0, dbg);
		sprintf(dbg, "s_sf.dbspace     : %s", s_sf.dbspace  );
		print_debug(0, dbg);

		print_debug(2, "");

		/*
			copy SQL-statement to help variable
		*/
		strcpy(hsqlstmt, p_sql);

		/*
			INDEX Fragmentation equal to Table Fragmentation
		*/
		if ((s_sf.fragtype[0] == 'I') && (s_sf.strategy[0] == 'T'))
		{
			if (strcmp(s_sf.indexname, p_idxname) == STRCMP_OK)
			{
				if (!init_frag)
				{
					strcat(hsqlstmt, " \nfragment by expression ");
					init_frag=TRUE;
					frag_found=TRUE;
				}
				sprintf(p_sql, "%s %s in %s,", hsqlstmt, 
								   s_sf.exprtext.loc_buffer, s_sf.dbspace);
			}

		}

		/*
			INDEX detached, No Fragmentation
		*/
		if ((s_sf.fragtype[0] == 'I') && (s_sf.strategy[0] == 'I'))
		{
			if (strcmp(s_sf.indexname, p_idxname) == STRCMP_OK)
			{
				sprintf(p_sql, "%s in %s,", hsqlstmt, s_sf.dbspace);
				frag_found=TRUE;
				break;
			}
		}

		/*
			INDEX Fragmentation Expression based
		*/
		if ((s_sf.fragtype[0] == 'I') && (s_sf.strategy[0] == 'E'))
		{
			if (strcmp(s_sf.indexname, p_idxname) == STRCMP_OK)
			{
				if (!init_frag)
				{
					strcat(hsqlstmt, " \nfragment by expression ");
					init_frag=TRUE;
					frag_found=TRUE;
				}
				sprintf(p_sql, "%s %s in %s,", hsqlstmt, 
								   s_sf.exprtext.loc_buffer, s_sf.dbspace);
			}
		}

		/*
			TABLE Fragmentation Round Robin
		*/
		if ((s_sf.fragtype[0] == 'T') && (s_sf.strategy[0] == 'R'))
		{
			if (!init_frag)
			{
				strcat(hsqlstmt, " \n)\nfragment by round robin in ");
				init_frag=TRUE;
				frag_found=TRUE;
			}
			sprintf(p_sql, "%s %s,", hsqlstmt, s_sf.dbspace);
		}

		/*
			TABLE Fragmentation Expression Based
		*/
		if ((s_sf.fragtype[0] == 'T') && (s_sf.strategy[0] == 'E'))
		{
			if (!init_frag)
			{
				strcat(hsqlstmt, " \n)\nfragment by expression ");
				init_frag=TRUE;
				frag_found=TRUE;
			}
			sprintf(p_sql, "%s %s in %s,", hsqlstmt, 
								s_sf.exprtext.loc_buffer, s_sf.dbspace);
		}

	}

	/*
		close DB-cursor
	*/
	EXEC SQL close c_sf;
	dberror("close c_sf");

	/*
		trim last comma from sql-statement
	*/
	if (frag_found)
		p_sql[strlen(p_sql)-1] = '\0';

	print_debug(1, "FUNCTION_END: check_fragm()");
	sprintf(dbg, "init_frag     : %d", init_frag  );
	print_debug(0, dbg);
	sprintf(dbg, "p_sql         : %s", p_sql);
	print_debug(2, dbg);

	return(frag_found);  /* return boolean value */

}

/* -------------------------------------------------------------------------- */

static void copy_rows(void)
{
	EXEC SQL begin declare section;
		int   count;
		int ins_count=0;
		char colname[MAX_LEN+1];
	EXEC SQL end declare section;
	int commit_count=0;
	int k=0;
	char *pc;

	set_connect("dbsrv_source", __LINE__);

	if (s_mt.er_flag[0] == 'N')
	{
		/* prepare lock table statement */
		if (!dbsrv_equal)
		{
			sprintf(sqlstmt, "lock table %s@%s:\"%s\".%s in exclusive mode", 
							     s_mt.db_target, s_mt.dbsrv_target, 
								  s_st.owner, s_mt.tabn_target);
		}
		else
		{
			sprintf(sqlstmt, "lock table %s:\"%s\".%s in exclusive mode", 
							     s_mt.db_target, 
								  s_st.owner,s_mt.tabn_target);
		}
		EXEC SQL prepare p_lock from :sqlstmt;
		dberror("prepare p_lock");
	}
	/*
	print_info("SQL-Lock (remote) for target-table \"%s\" prepared...");
	*/

	set_connect("dbsrv_mt", __LINE__);

	/* prepare update statement for status table */
	sprintf(sqlstmt, "update %s.movetab_status set nrows_target = ? "
						  "where job_id = %d", mt_owner, s_mt.job_id);
	EXEC SQL prepare p_upd_mt from :sqlstmt;
	dberror("prepare p_upd_mt");

	/*
	print_info("SQL-Update for table \"movetab_status\" prepared...");
	*/

	set_connect("dbsrv_source", __LINE__);

	/* prepare insert statement */
	EXEC SQL prepare p_ins from :instab;
	dberror("prepare p_ins");

	/* declare insert cursor for inserting in target table */
	EXEC SQL declare c_ins cursor with hold for p_ins;
	dberror("declare c_ins");

	/* declare select cursor for fetching rows from source table */
	EXEC SQL declare c_sel cursor with hold for p_sel;
	dberror("declare c_sel");

	EXEC SQL open c_sel;
	dberror("open c_sel");

	if (!db_source_is_ansi)
	{
		EXEC SQL begin work;
		dberror("begin work");
		print_info("begin work");
	}

	/*
		lock target table in exclusive mode
	*/
	if (s_mt.er_flag[0] == 'N') 
	{
		EXEC SQL execute p_lock;
		dberror("execute p_lock");
	}

	EXEC SQL open c_ins;
	dberror("open c_ins");

	/* get descriptor count field */
	EXEC SQL get descriptor "desc_sel" :count=count;
	dberror("get descritpor \"desc_sel\"");

	/* fetch thru all rows from the source table */
	for (;;)
	{

		EXEC SQL fetch c_sel using sql descriptor "desc_sel";
		dberror("fetch c_sel");
		if (SQLCODE == SQLNOTFOUND)
			break;

		/* go further until start point (nrows_target) is reached */
		if (ins_count < s_mt.nrows_target)
		{
			ins_count++;
			continue;
		}

		/*
			transfer row to the insert buffer 
			no error-handling if:
			- ER_flag is set and row already exists in target table
		*/
		EXEC SQL put c_ins using sql descriptor "desc_sel";
		if (s_mt.er_flag[0] == 'Y') 
		{
			if ((SQLCODE != DUP_REC) && (SQLCODE != UNIQ_CONSTR_VIO))
				dberror("put c_ins");
		}	
		else
			dberror("put c_ins");

		ins_count++;     /* total number of inserts */
		commit_count++;  /* number of inserts in the current transaction */

		/* commit rate reached ? */
		if (commit_count >= s_mt.max_commit)
		{
			EXEC SQL flush c_ins;    /* clear insert buffer */
			if (s_mt.er_flag[0] == 'Y') 
			{
				if ((SQLCODE != DUP_REC) && (SQLCODE != UNIQ_CONSTR_VIO))
					dberror("flush c_ins");
			}	
			else
				dberror("flush c_ins");

			EXEC SQL commit work;    /* finish current transaction */
			dberror("commit work");

			/* 
				update row counter (successfull inserts) 
			*/
			set_connect("dbsrv_mt", __LINE__);

			EXEC SQL execute p_upd_mt using :ins_count;
			dberror("execute p_upd_mt");

			commit_count=0;
			sprintf(msg, "[%d] rows committed so far...", ins_count);
			print_info(msg);

			set_connect("dbsrv_source", __LINE__);

			if (!db_source_is_ansi)
			{
				EXEC SQL begin work;     /* start new transaction */
				dberror("begin work");
			}

			if (s_mt.er_flag[0] == 'N')
			{
				EXEC SQL execute p_lock; /* lock target table exclusive */
				dberror("execute p_lock");
			}

		}

	}


	/* 
		flush any remaining rows in the insert buffer 
		no error-handling if:
		- ER_flag is set and row already exists in target table
	*/
	EXEC SQL flush c_ins;
	if (s_mt.er_flag[0] == 'Y') 
	{
		if ((SQLCODE != DUP_REC) && (SQLCODE != UNIQ_CONSTR_VIO))
			dberror("flush c_ins");
	}	
	else
		dberror("flush c_ins");

	EXEC SQL commit work;
	if (SQLCODE != NOT_IN_TRANS)
		dberror("commit work");

	/* 
		update row counter (successfull inserts) 
	*/
	set_connect("dbsrv_mt", __LINE__);

	EXEC SQL execute p_upd_mt using :ins_count;
	dberror("execute p_upd_mt");

	sprintf(msg, "[%d] rows moved from %s@%s:%s to %s@%s:%s", ins_count,
					  s_mt.db_source, s_mt.dbsrv_source, 
					  s_mt.tabn_source,
					  s_mt.db_target, s_mt.dbsrv_target, 
					  s_mt.tabn_target);
	print_info(msg);

	set_connect("dbsrv_source", __LINE__);

	EXEC SQL close c_sel;
	dberror("close c_sel");

	EXEC SQL close c_ins;
	dberror("close c_ins");

	EXEC SQL free p_sel;
	dberror("free p_sel");

	EXEC SQL free p_ins;
	dberror("free p_ins");

	EXEC SQL free c_sel;
	dberror("free c_sel");

	EXEC SQL free c_ins;
	dberror("free c_ins");

	if (s_mt.er_flag[0] == 'N')
	{
		EXEC SQL free p_lock;
		dberror("free p_lock");
	}


	EXEC SQL deallocate descriptor "desc_sel";
	dberror("deallocate descriptor \"desc_sel\"");

}

/* -------------------------------------------------------------------------- */

static int get_idx_info(v_tabid)
	EXEC SQL begin declare section;
		parameter int v_tabid;
	EXEC SQL end declare section;
{
	int idx=0;
	int i=0;
	int j=0;
	int idx_frag=0;

	EXEC SQL begin declare section;
		string v_colname[MAX_LEN+1];
	EXEC SQL end declare section;

	/*
		prepare sql-statement for fetching columnname
	*/
	EXEC SQL prepare p_colname from
		"select colname from 'informix'.syscolumns sc where tabid = ? and colno = ?";
	dberror("prepare p_colname");

	/* declare cursor that selects index information */
	EXEC SQL declare c_idx cursor for
		select si.* 
			into :s_si.idxname, :s_si.owner, :s_si.tabid, :s_si.idxtype, 
				  :s_si.clustered,
				  :s_si.part[0],  :s_si.part[1],  :s_si.part[2],  :s_si.part[3],
				  :s_si.part[4],  :s_si.part[5],  :s_si.part[6],  :s_si.part[7],
				  :s_si.part[8],  :s_si.part[9],  :s_si.part[10], :s_si.part[11],
				  :s_si.part[12], :s_si.part[13], :s_si.part[14], :s_si.part[15],
			     :s_si.levels, :s_si.leaves, :s_si.nunique, :s_si.clust
			from 'informix'.sysindexes si
			where si.tabid = :v_tabid
			order by si.idxtype desc;  /* U(nique) indices first, second (D) */
	dberror("declare c_idx");

	EXEC SQL open c_idx;
	dberror("open c_idx");

	max_idx_col=0;
	for (;;)
	{
		EXEC SQL fetch c_idx;
		dberror("fetch c_idx");
		if ((SQLCODE == SQLNOTFOUND) || (idx >= MAX_IDX))
			break;

		/*
			generate a unique indexname 
		*/
		sprintf(s_arridx[idx].idxname, "i__%d__%d", s_si.tabid, (idx+1));

		/* store index type info */
		strcpy(s_arridx[idx].idxtype, s_si.idxtype);

		/* unique index or not ? */
		if (s_arridx[idx].idxtype[0] == 'U')
			sprintf(s_arridx[idx].idxstmt, "create unique index \"%s\".%s on \"%s\".%s (",
					  s_si.owner, s_arridx[idx].idxname, s_st.owner, s_mt.tabn_target);
		else
			sprintf(s_arridx[idx].idxstmt, "create index \"%s\".%s on \"%s\".%s (",
					  s_si.owner, s_arridx[idx].idxname, s_st.owner, s_mt.tabn_target);

		/* get column information for every index part */
		for (i=0; i < 16; i++)
		{
			if (s_si.part[i] == 0)
				break;

			EXEC SQL execute p_colname into  :v_colname 
				using :v_tabid, :s_si.part[i];
			dberror("execute p_colname");

			/* 
				store indexname in array "arr_idx_col" for generating
				primary/foreign-key-constraints later
				store colname in array "arr_idx_col" for generating
				primary/foreign-key-constraints later
			*/
			strcpy(arr_idx_col[max_idx_col].idxname, s_si.idxname);
			strcpy(arr_idx_col[max_idx_col].colname, v_colname);
			max_idx_col++;

			/*
				expand create index statement
			*/
			strcpy(hsqlstmt, s_arridx[idx].idxstmt);
			sprintf(s_arridx[idx].idxstmt, "%s %s,", hsqlstmt, v_colname);

		}

		/*
			terminate create-index-statement
		*/
		s_arridx[idx].idxstmt[strlen(s_arridx[idx].idxstmt)-1] = '\0';
		strcat(s_arridx[idx].idxstmt, " )");

		/*
			if "-F" flag is given, check for index-fragmentation or
			detached indexes
		*/
		if (s_mt.frag_flag[0] == 'Y')
		{
			print_debug(1, "FUNCTION: get_idx_info() | BEFORE calling check_fragm()");
			sprintf(dbg, "s_arr[%d].idxstmt: %s", idx, s_arridx[idx].idxstmt);
			print_debug(0, dbg);

			check_fragm("I", s_arridx[idx].idxstmt, s_si.idxname);

			print_debug(0, "FUNCTION: get_idx_info() | AFTER calling check_fragm()");
			sprintf(dbg, "s_arr[%d].idxstmt: %s", idx, s_arridx[idx].idxstmt);
			print_debug(2, dbg);
		}

		idx++;

	}

	EXEC SQL close c_idx;
	dberror("close c_idx");

	return (idx);

}

/* -------------------------------------------------------------------------- */

static void get_tab_info(void)
{

	/* 
		get information about the table that should be moved
		from the data-dictionary 
	*/
	strcpy(sqlstmt, "select "
	                "st.tabname, st.owner, st.partnum, st.tabid, st.rowsize, "
	                "st.ncols, st.nindexes, st.nrows, st.created, st.version, "
	                "st.tabtype, st.locklevel, st.npused, st.fextsize, "
						 "st.nextsize, st.flags, st.site, st.dbname "
	                "from 'informix'.systables st where tabname = ?"); 
	EXEC SQL prepare p_tab from :sqlstmt;
	dberror(sqlstmt);

	EXEC SQL EXECUTE p_tab into :s_st using :s_mt.tabn_source;
	dberror("execute p_tab");

	/* generate dummy error message */
	if (SQLCODE == SQLNOTFOUND)
	{
		sprintf(sqlstmt, "select rowid from \"%s\".%s where rowid=0", 
							  s_st.owner, s_mt.tabn_source);
		EXEC SQL prepare p_dummy from :sqlstmt;
		dberror(sqlstmt);
	}

	/* if it is not a real table, movetab-operation is disallowed */
	if (s_st.tabtype[0] != 'T')
	{
		sprintf(msg, "tabn_source \"%s\" -> tabtype = \"%s\" not allowed !",
						 s_mt.tabn_source, s_st.tabtype);
		print_info(msg);

		/* 
			delete job from "movetab_status" 
		*/	
		set_connect("dbsrv_mt", __LINE__);
		sprintf(sqlstmt, "delete from %s.movetab_status where job_id = %d",
								mt_owner, s_mt.job_id);
		EXEC SQL execute immediate :sqlstmt;
		dberror(sqlstmt);

		/*
			check number of rows processed
		*/
		if (sqlca.sqlerrd[2] != 0)
		{
			sprintf(msg, "Job [%d] deleted from table \"movetab_status\"", 
						    s_mt.job_id);
			print_info(msg);
		}

		EXEC SQL commit work; /* without error handling */

		EXEC SQL disconnect all;
		dberror("disconnect all");

		finish_info();  /* print program finish info */
  		exit(0) ;
	}

}

/* -------------------------------------------------------------------------- */

/* decode a datetime identifier */
static void decode_dt(dt_const, dt_name)
	int  dt_const;
	char *dt_name;
{

	switch (dt_const)
	{
		case TU_YEAR:
			strcpy(dt_name, "year");
			break;
		case TU_MONTH:
			strcpy(dt_name, "month");
			break;
		case TU_DAY:
			strcpy(dt_name, "day");
			break;
		case TU_HOUR:
			strcpy(dt_name, "hour");
			break;
		case TU_MINUTE:
			strcpy(dt_name, "minute");
			break;
		case TU_SECOND:
			strcpy(dt_name, "second");
			break;
		case TU_F1:
			strcpy(dt_name, "fraction(1)");
			break;
		case TU_F2:
			strcpy(dt_name, "fraction(2)");
			break;
		case TU_F3:
			strcpy(dt_name, "fraction(3)");
			break;
		case TU_F4:
			strcpy(dt_name, "fraction(4)");
			break;
		case TU_F5:
			strcpy(dt_name, "fraction(5)");
			break;
		default:
			strcpy(dt_name, "???");
			break;

	}

}

/* -------------------------------------------------------------------------- */

/*
	establish databaseserver connections
	possible values for "conn_mode" are:
	- 1 establish connection to "movetab_status"-databaseserver
	- 3 establish connection to source-databasesserver
	- 5 establish connection to target-databasesserver
	- 4 (1 and 3)           movetab_status/source
	- 6 (1 and 5)           movetab_status/target
	- 8 (3 and 5)           source/target
	- 9 (1 and 3 and 5)     movetab_status/source/target
*/
static void connect_dbsrv(short conn_mode)
{
	EXEC SQL begin declare section;
		char conn_string[81];
	EXEC SQL end declare section;
	int db_not_exists=FALSE;

	/*
		open dedicated connection to handle table
		"movetab_status" 
	*/
	if ((conn_mode == 1) || (conn_mode == 4) || (conn_mode == 6) || (conn_mode == 9))
	{
		strcpy(conn_string, dbsrv_movetab);
		sprintf(msg, "connect to %s as \"dbsrv_mt\"", conn_string);

		EXEC SQL connect to :conn_string as "dbsrv_mt"
			with concurrent transaction;
		dberror(msg);
		print_info(msg);

		strcpy(sqlstmt, "set isolation to dirty read");
		EXEC SQL execute immediate :sqlstmt;
		dberror(sqlstmt);

		strcpy(sqlstmt, "set lock mode to wait 5");
		EXEC SQL execute immediate :sqlstmt;
		dberror(sqlstmt);

		if (explain_on)
		{
			strcpy(sqlstmt, "set explain on");
			EXEC SQL execute immediate :sqlstmt;
			dberror(sqlstmt);
		}

	}

	/*
		open dedicated connection to the target-databaeserver 
	*/
	if ((conn_mode == 5) || (conn_mode == 6) || (conn_mode == 8) || (conn_mode == 9))
	{
		/*
			connect to "dbsrv_target" only if
			the two dbservername-parameters are not the same, 
		   otherwise we use one connection e.g. "dbsrv_source"
		*/	
		if (
	   	(strcmp(s_mt.dbsrv_source, s_mt.dbsrv_target) != 0) ||
	   	(strcmp(s_mt.db_source   , s_mt.db_target   ) != 0) 
			)
		{
			sprintf(conn_string, "%s@%s", s_mt.db_target, 
									s_mt.dbsrv_target);
			sprintf(msg, "connect to %s as \"dbsrv_target\"", conn_string);
		
			EXEC SQL connect to :conn_string as "dbsrv_target"
				with concurrent transaction;

			if (SQLCODE == DB_NOT_EXISTS)
				db_not_exists=TRUE;
			else
			{
				dberror(msg);
				print_info(msg);

				if (sqlca.sqlwarn.sqlwarn1 == 'W')
					db_target_has_trans=TRUE;
				if (sqlca.sqlwarn.sqlwarn2 == 'W')
					db_target_is_ansi=TRUE;

				if (explain_on)
				{
					strcpy(sqlstmt, "set explain on");
					EXEC SQL execute immediate :sqlstmt;
					dberror(sqlstmt);
				}
			}

		}
		else
			dbsrv_equal=TRUE; 
	}

	/*
		open dedicated connection to the source-databaeserver 
	*/
	if ((conn_mode == 3) || (conn_mode == 4) || (conn_mode == 8) || (conn_mode == 9))
	{

		sprintf(conn_string, "%s@%s", s_mt.db_source, s_mt.dbsrv_source);
		sprintf(msg, "connect to %s as \"dbsrv_source\"\0", conn_string);

		EXEC SQL connect to :conn_string as "dbsrv_source"
			with concurrent transaction;
		dberror(msg);
		print_info(msg);

		if (sqlca.sqlwarn.sqlwarn1 == 'W')
			db_source_has_trans=TRUE;
		if (sqlca.sqlwarn.sqlwarn2 == 'W')
			db_source_is_ansi=TRUE;

		if (explain_on)
		{
			strcpy(sqlstmt, "set explain on");
			EXEC SQL execute immediate :sqlstmt;
			dberror(sqlstmt);
		}

		set_connect("dbsrv_mt", __LINE__);
		get_mt_owner();
		set_connect("dbsrv_source", __LINE__);

	}

	/*
		if target DB does not exists:
		- establish connection to target-databaseserver
		- create target database
		- grant permissions to database users
	*/
	if ((db_not_exists) && ((!delay_mode) || (C_flag)))
	{
		create_target_db();
		set_connect("dbsrv_source", __LINE__);
	}

}

/* -------------------------------------------------------------------------- */

/*
	create target database
*/
static void create_target_db(void)
{
	EXEC SQL begin declare section;
		char conn_string[81];
		char h_create_db[81];
		char create_db[81];
		char **grant_db;
		char **pos_grant_db;
	EXEC SQL end declare section;
	int num_db_priv=0;
	int i=0;

	/*
		select DB access privileges if "-g"
		flag was given
	*/
	if (s_mt.grant_priv[0] == 'Y')
		grant_db = get_db_priv(&num_db_priv);

	/* 
		get DB information (i.e. logging mode)
		from "sysmaster:sysdatabases"
	*/
	EXEC SQL 
		select *
			into :s_sdb
			from sysmaster:'informix'.sysdatabases
			where name = :s_mt.db_source;
	dberror("select * from sysdatabases...");

	/*
		generate create database-statement
	*/
	sprintf(create_db, "create database %s in %s", 
						  s_mt.db_target, s_mt.dbspace_target);

	/*
		set DB logging-mode
	*/
	strcpy(h_create_db, create_db);

	if (s_sdb.is_logging == 1)
		sprintf(create_db, "%s with log", h_create_db);

	if(s_sdb.is_buff_log == 1)
		sprintf(create_db, "%s with buffered log", h_create_db);

	if(s_sdb.is_ansi == 1)
		sprintf(create_db, "%s with log mode ansi", h_create_db);

	/*
		connect to target DB server
	*/
	sprintf(conn_string, "@%s", s_mt.dbsrv_target);
	sprintf(msg, "connect to @%s as \"dbsrv_target\"", s_mt.dbsrv_target);
		
	EXEC SQL connect to :conn_string as "dbsrv_target"
		with concurrent transaction;
	dberror(msg);
	print_info(msg);

	/*
		create the Target-DB
	*/
	EXEC SQL execute immediate :create_db;
	dberror(create_db);
	print_info(create_db);

	if (explain_on)
	{
		strcpy(sqlstmt, "set explain on");
		EXEC SQL execute immediate :sqlstmt;
		dberror(sqlstmt);
	}

	/*
		grant DB access privileges if "-g"
		flag was given
	*/
	if (s_mt.grant_priv[0] == 'Y')
	{
		/* 
			set pointer to beginning of th char-pointer-array 
			and grant privileges until "num_db_priv" is reached
		*/
		pos_grant_db = grant_db;  
		for (i=0; i < num_db_priv; i++)
		{

			EXEC SQL execute immediate :*pos_grant_db;
			dberror(*pos_grant_db);
			print_info(*pos_grant_db);

			free(*pos_grant_db);  /* free pointer to string */
			pos_grant_db++;
		}
		free(grant_db);  /* free pointer char-pointer-array */
	}

}


/* -------------------------------------------------------------------------- */

/*
	store database-access privileges and roles
	in an array 
*/
static char **get_db_priv(num_db_priv)
	int *num_db_priv;
{
	char **grant_db;
	char **pos_grant_db;
	int realloc_size=0;

	/*
		declare cursor for selecting
		DB access privileges from "db:sysusers"
	*/
	EXEC SQL declare c_grant_db cursor for
		select *
			from sysusers;
	dberror("declare c_grant_db");

	/*
		open cursor
	*/
	EXEC SQL open c_grant_db;
	dberror("open c_grant_db");

	/*
		allocate memory for first char-pointer
	*/
	grant_db = (char **) malloc(sizeof(char *));
	pos_grant_db = grant_db;

	for (*num_db_priv=0; ;(*num_db_priv)++)
	{

		/*
			fetch next row
		*/
		EXEC SQL fetch c_grant_db into :s_su;
		dberror("fetch c_grant_db");
		if (SQLCODE == SQLNOTFOUND)
			break;

		/*
			allocate memory for char-string
		*/
		*pos_grant_db = (char *) malloc(GRANT_STR_LEN);


		/*
			determine DB-access privileg
		*/
		switch (s_su.usertype[0])
		{
			case 'C':
				sprintf(*pos_grant_db, "grant connect to \"%s\"", s_su.username);
				break;
			case 'D':
				sprintf(*pos_grant_db, "grant dba to \"%s\"", s_su.username);
				break;
			case 'R':
				sprintf(*pos_grant_db, "grant resource to \"%s\"", s_su.username);
				break;
			case 'G':
				sprintf(*pos_grant_db, "create role \"%s\"", s_su.username);
				break;
			default:
				sprintf(*pos_grant_db, "unknown usertype \"%s\"", s_su.usertype);
				break;
		}

		/*
			re-allocate memory for char-pointers
		*/
		realloc_size = sizeof(char *) * (*num_db_priv+2);
		grant_db = (char **) realloc(grant_db, realloc_size);

		/*
			reset pos-variable to the new memory location 
			advance the pos-variable to the last known position
		*/
		pos_grant_db = grant_db;
		pos_grant_db += (*num_db_priv+1);

	}

	/*
		close cursor 
	*/
	EXEC SQL close c_grant_db;
	dberror("close c_grant_db");


	/*
		declare cursor for selecting
		role access privileges from "db:sysroleauth"
	*/
	EXEC SQL declare c_grant_role cursor for
		select *
			from sysroleauth;
	dberror("declare c_grant_role");

	/*
		open cursor
	*/
	EXEC SQL open c_grant_role;
	dberror("open c_grant_role");

	for (*num_db_priv=*num_db_priv; ;(*num_db_priv)++)
	{

		/*
			fetch next row
		*/
		EXEC SQL fetch c_grant_role into :s_sra;
		dberror("fetch c_grant_role");
		if (SQLCODE == SQLNOTFOUND)
			break;

		/*
			allocate memory for char-string
		*/
		*pos_grant_db = (char *) malloc(GRANT_STR_LEN);

		/*
			store "grant role" statement
		*/
		sprintf(*pos_grant_db, "grant \"%s\" to \"%s\"", 
				  s_sra.rolename, s_sra.grantee);

		/*
			append "with grant option" if allowed
		*/
		if (s_sra.is_grantable[0] == 'y')
			strcat(*pos_grant_db, " with grant option");

		/*
			re-allocate memory for char-pointers
		*/
		realloc_size = sizeof(char *) * (*num_db_priv+2);
		grant_db = (char **) realloc(grant_db, realloc_size);

		/*
			reset pos-variable to the new memory location 
			advance the pos-variable to the last known position
		*/
		pos_grant_db = grant_db;
		pos_grant_db += (*num_db_priv+1);

	}

	/*
		close cursor 
	*/
	EXEC SQL close c_grant_role;
	dberror("close c_grant_role");

	return(grant_db);


}

/* -------------------------------------------------------------------------- */

/* store information in struct s_mt */
static void store_info(p_mt, argstr, store_flag)
	struct movetab_status_s *p_mt;
	char   *argstr;
	int    store_flag;  /* 1 -> source_var / 2 -> target_var */
{
	char db[MAX_LEN+1];
	char dbsrv[MAX_LEN+1];
	char tabn[MAX_LEN+1];
	char *pc;
	int j=0;

	/* set char pointer to beginning of string */
	pc = argstr;

	/* get part "db" from string "db@db_srv:tabname" */
	j=0;
	while (*pc != '@')
	{
		db[j] = *pc;
		pc++;
		j++;
	}
	db[j] = '\0';  
	pc++; /* skip '@' character */

	/* get part "db_srv" from string "db@db_srv:tabname" */
	j=0;
	while (*pc != ':')
	{
		dbsrv[j] = *pc;
		pc++;
		j++;
	}
	dbsrv[j] = '\0';  
	pc++; /* skip ':' character */

	/* get part "tabname" from string "db@db_srv:tabname" */
	j=0;
	while (*pc)
	{
		tabn[j] = *pc;
		pc++;
		j++;
	}
	tabn[j] = '\0';

	/* store information in struct s_mt */
	if (store_flag == 1)
	{
		strcpy(p_mt->db_source, db);
		strcpy(p_mt->dbsrv_source, dbsrv);
		strcpy(p_mt->tabn_source, tabn);
	}
	else
	{
		strcpy(p_mt->db_target, db);
		strcpy(p_mt->dbsrv_target, dbsrv);
		strcpy(p_mt->tabn_target, tabn);
	}

}

/* -------------------------------------------------------------------------- */

static void show_movetab(void)
{
	char dt_string[21];

		fprintf(stdout, "s_mt.job_id      : %d\n", s_mt.job_id      );
		dttoasc(&s_mt.job_created, dt_string);
		fprintf(stdout, "s_mt.job_created : %s\n", dt_string        );
		fprintf(stdout, "s_mt.job_status  : %s\n", s_mt.job_status  );
		fprintf(stdout, "s_mt.job_comment : %s\n", s_mt.job_comment );
		fprintf(stdout, "\n");
		fprintf(stdout, "s_mt.retries     : %d\n", s_mt.retries     );
		dttoasc(&s_mt.start_time, dt_string);
		fprintf(stdout, "s_mt.start_time  : %s\n", dt_string        );
		dttoasc(&s_mt.finish_time, dt_string);
		fprintf(stdout, "s_mt.finish_time : %s\n", dt_string        );
		fprintf(stdout, "s_mt.max_commit  : %d\n", s_mt.max_commit  );
		fprintf(stdout, "s_mt.drop_table  : %s\n", s_mt.drop_table  );
		fprintf(stdout, "s_mt.grant_priv  : %s\n", s_mt.grant_priv  );
		fprintf(stdout, "s_mt.er_flag     : %s\n", s_mt.er_flag     );
		fprintf(stdout, "s_mt.frag_flag   : %s\n", s_mt.frag_flag   );
		fprintf(stdout, "\n");
		fprintf(stdout, "s_mt.db_source   : %s\n", s_mt.db_source   );
		fprintf(stdout, "s_mt.dbsrv_source: %s\n", s_mt.dbsrv_source);
		fprintf(stdout, "s_mt.tabn_source : %s\n", s_mt.tabn_source );
		fprintf(stdout, "\n");
		fprintf(stdout, "s_mt.db_target   : %s\n", s_mt.db_target   );
		fprintf(stdout, "s_mt.dbsrv_target: %s\n", s_mt.dbsrv_target);
		fprintf(stdout, "s_mt.tabn_target : %s\n", s_mt.tabn_target );
		fprintf(stdout, "\n");
		fflush(stdout);

}

/* -------------------------------------------------------------------------- */

/* clean up function */
void clean_up(void)
{

	set_jobstatus("P", lineno, function, sql_err, isam_err);
	print_info("clean_up() function performed successfully !");

}

/* -------------------------------------------------------------------------- */

/* print correct program usage */
static void print_usage(progname)
	char *progname;
{

	fprintf(stderr, "\n(%s)\n\n", revision);
	fprintf(stderr, "Usage..: %s "
						 "-s db@db_srv:tab "
					    "-t db@db_srv:tab "
						 "-f dbspace\n"
						 "                 "
						 "[-c commit_rate] "
						 "[-F ] "
						 "[ [-E] | "
						 "[-S] "
						 "[-g] "
						 "[-d [-C]] ]\n", progname);
	fprintf(stderr, "         -s source table\n");
	fprintf(stderr, "         -t target table\n");
	fprintf(stderr, "         -f target dbspace\n");
	fprintf(stderr, "         -c number of rows before commit\n");
	fprintf(stderr, "         -F take fragmentation scheme from source to target table\n");
	fprintf(stderr, "         -E Enterprise Replication\n");
	fprintf(stderr, "         -S drop table/create synonym\n");
	fprintf(stderr, "         -g grant privileges\n");
	fprintf(stderr, "         -d delay flag (job is only stored, not executed)\n");
	fprintf(stderr, "         -C create table directly when storing delayed job\n\n");
	fprintf(stderr, "or.....: %s -b\n", progname);
	fprintf(stderr, "         -b batch mode\n");

	fprintf(stderr, "\nExample: %s "
						 "-s host@NO_PROD:inf20 "
						 "-t host@no_arc_pip:inf20 "
						 "-f inf1dbs\n"
						 "                 -c 20000\n\n", progname);
	exit(1);

}

/* -------------------------------------------------------------------------- */
