/**************************************************************************** 
 *
 * NAME:        tbschema - print out database scheme
 *              $Id: tbschema.ec,v 1.8 1999/07/21 21:32:16 hugo Exp $
 *
 * PROJECT:     tbschema
 *
 * SYNOPSIS:    tbschema [-ilnt] <database> [<table 1>...]
 *
 *              Options : 
 *                e - export database
 *                i - display indexes only.
 *                l - print index at last.
 *                n - do not print dbspace information.
 *                t - print only the tables found; omitting indexes.
 *                V - print version
 *
 *              <database>  - valid database. 
 *
 *              <table 1>   - optional table names separated by spaces. Wild
 *                            cards are allowed but must be quoted to protect 
 *                            them from the shell. If no table name(s) are 
 *                            given, all the tables will be  printed.
 *
 * DESCRIPTION: The following ESQL\C program is an Informix scheme generator
 *              for OnLine. The functionality is similar to the 'dbschema' 
 *              utility with the following differences:
 *
 *              - displays the dbspace location of the table.
 *
 *              - displays the extent and next extent sizes.
 *
 *              - displays the table locking level (row or page).
 *
 *              - NOW, does display table, column, or owner permissions.
 *
 *              - indexes can be printed after all.
 *
 * NOTES:       The utility executes 'tbstat -d' to gather the dbspace 
 *              information.
 *
 *              The following datatypes are supported:
 *
 *              CHAR      SMALLINT     INTEGER    FLOAT     VARCHAR
 *              DECIMAL   SMALLFLOAT   SERIAL     DATE      MONEY
 *              TEXT      BYTE         DATETIME   INTERVAL  UNIQUE CONSTRAINT
 *
 *              This module original was from Informix User Group and written
 *              by Albert E. Whale on March 14 1991. I found it useful, but 
 *              it was not the perfect tool for my task, so I made some 
 *              changes. Martin Garlichs (mg@giant.north.de)
 *
 *
 * REVISIONS:   see ChangeLog
 *
 * LICENCE:     This program is free software; you can redistribute it and/or 
 *	        modify it under the terms of the GNU General Public License 
 *              as published by the Free Software Foundation; either 
 *              version 2, or (at your option) any later version.
 *
 *              This program is distributed in the hope that it will be useful,
 *              but WITHOUT ANY WARRANTY; without even the implied warranty of
 *              MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *              GNU General Public License for more details.
 *
 *              You should have received a copy of the GNU General Public 
 *              License along with this program; if not, write to the Free
 *              Software Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, 
 *              USA.    
 *
 ****************************************************************************/

#include "config.h"
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <signal.h>
#include <decimal.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <unistd.h>
$include sqlca;
$include sqltypes;
$include datetime;
$include varchar;
$include locator;
#include "tbschema.h"

/*
 *  function prototypes
 */
void process_usr();
void process_tbl();
void process_col();
void process_con();
void process_idx();
void process_view();
void process_syn();
void process_auth();
void process_colauth();
void process_def();
void process_fkey(void);
void process_proc(void);
void get_col_type();
void get_col_name(); 
void get_primary_key();
void get_foreign_key();
void chk_sql_err(); 
void prepare_stmts(void);
void usage_tbschema(void);
char *clip(); 
int  get_options(int, char*[]);
int  check_db(char []);
int  check_dbspace(char[]);
/*
 * externals
 */
extern char *optarg;
extern int   optind, opterr;

/**************/
/* Structures */
/**************/

$struct sys_tbls 
{                                          /* Table Information      */
    char   tablename[19];
    char   owner[9];
    long   tabid;
    char   tabtype[2];
    char   locklevel[2];
    int    fextsize;
    int    nextsize;
    long   partnum;
} tbls;

$struct sys_cols 
{                                          /* Column Information     */
    char   colname[19];
    long   tabid;
    int    colno;
    int    coltype;
    int    collength;
    int    colmin;
} cols;

$struct sys_idxs 
{                                          /* Index Information     */
    char   idxname[19];
    char   owner[9];
    long   tabid;
    char   idxtype[2];
    char   clustered[2];
    int    col[16];
} idxs;

$struct sys_cons 
{                                          /* Constraint Information */
    int    id;
    char   name[19];
    char   owner[9];
    char   type[2];
    char   idxname[19];
    int    col[16];
} cons;

enum bool {false = 0, true};

/*
 * globals
 */
static char *lcDbname = NULL;
static char *lcDbprg = "dbaccess";
static char **dbs;
static char *informixdir = NULL;
static int  idx_only, tbl_only, no_dbspace_info, idx_last, export;
static int  is_online = false; 
static int  is_ansi = false;
static FILE *fpout = stdout;
$char sql_txt[BUFSIZ];
$loc_t blob_txt;

/******************************************************************************
 *  NAME         
 *      usage_tbschema()
 * 
 *  DESCRIPTION 
 *      Displays a usage message for tbschema.  The routine is called 
 *      when an error is encountered with the command line arguments.
 *
 *  FORMAL INPUTS
 *      <none>
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void usage_tbschema(void)
{
    fprintf(stderr,"Usage: tbschema [-eilntV] <database> [<table 1>...]\n\n");
    fprintf(stderr,"       Options : \n");
    fprintf(stderr,"                 e - export database / table.\n");
    fprintf(stderr,"                 i - display indexes only.\n");
    fprintf(stderr,"                 l - print index at last.\n");
    fprintf(stderr,"                 n - do not print dbspace and extent information.\n");
    fprintf(stderr,"                 t - print only the tables found; ");
    fprintf(stderr,"omitting indexes.\n");
    fprintf(stderr,"                 V - display version\n\n");
    fprintf(stderr,"       <database>  - valid database\n\n");
    fprintf(stderr,"       <table 1>   - optional table names separated by ");
    fprintf(stderr,"spaces. Wild cards are \n");
    fprintf(stderr,"                     allowed but must be quoted to ");
    fprintf(stderr,"protect them from the shell.\n");
    fprintf(stderr,"                     If no table name(s) are given, all ");
    fprintf(stderr,"the tables will be\n" );
    fprintf(stderr,"                     printed.\n");
    exit(1);
}

/******************************************************************************
 *  NAME         
 *      signal_handler()
 * 
 *  DESCRIPTION 
 *      Gracefully terminates the 'sqlturbo' process upon receiving an 
 *      interrupt signal.
 *
 *  FORMAL INPUTS
 *      sig  - signal number
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void signal_handler(int sig)	
{
    sqlbreak();           /* Wake the back-end process.      */
    sqlexit();            /* Terminate the back-end process. */

    fprintf(stderr, "\nInterrupt signal received.\n" );
    exit(sig);        
} /* end of signal_handler */

/******************************************************************************
 *  NAME         
 *      do_your_work()
 * 
 *  DESCRIPTION 
 *      Verifies a valid database, and controls the generation of a 
 *      schema for each table selected.  
 *
 *  FORMAL INPUTS
 *      argc  -  integer representing the number of command line arguments.
 *      argv  -  command line arguments.
 *
 *  FORMAL OUTPUTS
 *      none
 *
 *****************************************************************************/

void do_your_work(int argc, char *argv[])
{
  $char where_cl[BUFSIZ];
  char  *dbs;   
  char  buf[BUFSIZ];
              
  dbs = argv[optind++];

  if (check_db(dbs)) {      /* Validate the database */
    if(export) {
      /*
       * create export directory and go there
       */
      sprintf(buf, "%s.exp", dbs);
      if(-1 == mkdir(buf, 0777)) {
	perror(buf);
	exit(1);
      }
      if(-1 == chdir(buf)) {
	perror(buf);
	exit(1);
      }
      /*
       * create schema file
       */
      sprintf(buf, "%s.sql", dbs);
      if(NULL == (fpout = fopen(buf, "w"))) {
	perror(buf);
	fpout = stdout;
      }
    }    
    check_dbspace(dbs);
    if(export) {
      fprintf(fpout, "database %s;\n", dbs);
    }
    prepare_stmts();
    if ( optind < argc ) {
      int i = 0;
      /* process the selected tables.   */      
      for ( i = optind; i < argc; i++ ) {
	sprintf( where_cl, "WHERE (tabname MATCHES \"%s\") "
		 "AND (tabid >= 100)", argv[i] );
	process_tbl( where_cl );
	process_fkey();
      }
    }
    else {
      if(idx_only == false && tbl_only == false)
	process_usr();
      process_tbl("WHERE (tabid >= 100)");
      if(idx_only == false) {
	process_syn();
	process_fkey();
      }
      if(idx_only == false && tbl_only == false) {
	process_proc();
      }
    }
  }
} /* end of do_your_work */

/******************************************************************************
 *  NAME
 *
 *  DESCRIPTION 
 *      Verifies command line parameters depending on the name of this program
 *      and initialize internal variables
 *
 *  FORMAL INPUTS
 *      argc  -  integer representing the number of command line arguments.
 *      argv  -  command line arguments.
 *
 *  FORMAL OUTPUTS
 *      none
 *
 *****************************************************************************/

int main(int argc, char *argv[])
{
  char *basename;
  int  c;

  fpout    = stdout;
  idx_only = false;
  idx_last = false;
  tbl_only = false;
  no_dbspace_info   = false;
  export   = false;
 
  basename = strrchr(argv[0], '/');
  if(basename) {
    basename++;
  } else {
    basename = argv[0];
  }
  informixdir = getenv("INFORMIXDIR");
                                         /* Set the interrupt signals.     */
  signal( SIGHUP,  signal_handler );     /*   Hangup                       */
  signal( SIGINT,  signal_handler );     /*   Interrupt                    */
  signal( SIGQUIT, signal_handler );     /*   Quit                         */
  signal( SIGFPE,  signal_handler );     /*   Floating point exception     */
  signal( SIGBUS,  signal_handler );     /*   Bus error                    */
  signal( SIGSEGV, signal_handler );     /*   Segmentation violation       */
  signal( SIGTERM, signal_handler );     /*   Software terminate           */

  while (( c = getopt(argc,argv,"eilntV")) != -1 ) {
    switch( c ) {
    case 'e':                   /* export */
      export = true;
      break;
    case 'i':                   /* Index only option. */
      idx_only = true;
      if (tbl_only)
	usage_tbschema();
      break;
    case 'l':                   /* Printing index on end */
      idx_last = true;
      break;
    case 'n':                   /* No dbspaces and extent information */
      no_dbspace_info = true;
      break;
    case 't':                   /* Table only option. */
      tbl_only = true;
      if (idx_only) 
	usage_tbschema();
      break;
    case 'V':                   /* Display version */
      printf("%s $Revision: 1.8 $\n", basename);
      exit(0);
      break;
    case '?':                   /* Display usage. */
      usage_tbschema();
    }
  }
  if (( argc == 1 ) || ( argc == 2 && argv[1][0] == '-' ))
    usage_tbschema();
  
  do_your_work(argc, argv);
  exit(0);
} /* end of main */     

/******************************************************************************
 *  NAME         
 *      prepare_stmts()
 * 
 *  DESCRIPTION 
 *      prepare statements for later use
 *
 *  FORMAL INPUTS
 *      <none>
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void prepare_stmts(void)
{
  /*
   *  Constraints
   */
  $PREPARE con_curs_id FROM 
   "SELECT cn.constrid, cn.constrname, cn.owner, cn.constrtype, cn.idxname
      FROM sysconstraints cn
     WHERE cn.tabid = ?
       AND cn.constrtype = ?;";
  chk_sql_err(__LINE__);
  $DECLARE con_curs CURSOR FOR con_curs_id;
  chk_sql_err(__LINE__);

  /*
   * Check constraints
   */
  $PREPARE chk_curs_id FROM 
   "SELECT sc.seqno, sc.checktext
      FROM syschecks sc
     WHERE sc.constrid = ?
       AND sc.type = \"T\"
     ORDER BY sc.seqno;";
  chk_sql_err(__LINE__);
  $DECLARE chk_curs CURSOR FOR chk_curs_id; 
  chk_sql_err(__LINE__);

  /*
   *  Procedure privileges
   */
  $PREPARE procauth_curs_id FROM 
   "SELECT a.grantor, a.grantee, a.procauth
      FROM sysprocauth a
     WHERE a.procid = ?;";
  chk_sql_err(__LINE__);
  $DECLARE procauth_curs CURSOR FOR procauth_curs_id;
  chk_sql_err(__LINE__);

  /*
   * Descriptor for unload
   */
  $ALLOCATE DESCRIPTOR 'unldesc';
  chk_sql_err(__LINE__);
} /* end of prepare_stmts */

/******************************************************************************
 *  NAME         
 *      get_dbspace_name()
 * 
 *  DESCRIPTION 
 *      Transform 'partnum' into dbspace name
 *      OnLine 5.x version uses bit 24 - 31 of partnum as dbspace number
 *      IDS 7.x version uses bit 20 - 31 of partunm as dbspace number 
 *
 *  FORMAL INPUTS
 *      partnum
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

char *get_dbspace_name(long partnum)
{
  int  index;
  char *name_return = NULL;
  static char oops[] = "{ can't convert partnum into dbspace name }";
  
  index = (partnum >> 24 & 0xff) - 1;      /* Online 5.x version 8-bit */
  if(index < 0) {
    index = ((partnum >> 20) & 0xfff) - 1; /* IDS 7.x version   12-bit */
  }
  name_return = (index >= 0 ? dbs[index] : oops);
  return name_return;
} /* end of get_dbspace_name */
/******************************************************************************
 *  NAME         
 *      bld_dbspace()
 * 
 *  DESCRIPTION 
 *      Allocates memory dynamically to hold the dbspace names for the current
 *      OnLine system.  The dbspace names are extracted from the 'tbstat -d' 
 *      output.  
 *
 *  FORMAL INPUTS
 *      <none>
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

int bld_dbspace(void)
{
    FILE     *tbstat = NULL;
    char      jnk[19], owner[19], dbs_nam[19], blob_nam[19], buf[BUFSIZ];
    int       elem_cnt, sts=1, i, cont_loop=1;    
    unsigned  dbs_cnt=1;
    char      utilpath[BUFSIZ];

    /*
     *  older version of Informix Online uses 'tbstat', the newer 
     *  one uses 'onstat'
     */
    sprintf(utilpath, "%s/bin/%s", informixdir, "tbstat");
    if(!access(utilpath, X_OK|F_OK)) {
      if((FILE *)NULL == (tbstat = popen( "tbstat -d", "r" ))) {
	sts--;
	fprintf(stderr, "ERROR: Cannot execute %s command.\n", "tbstat");
      }
    } else {
      sprintf(utilpath, "%s/bin/%s", informixdir, "onstat");
      if(!access(utilpath, X_OK|F_OK)) {
	if((FILE *)NULL == (tbstat = popen( "onstat -d", "r" ))) {
	  sts--;
	  fprintf(stderr, "ERROR: Cannot execute %s command.\n", "onstat");
	}
      } else {
	/* oops!!! whats the name of the utility?? */
	sts--;
      }
    } 
    if(tbstat) {
      dbs = (char **)calloc( dbs_cnt, sizeof( char * ) );
      /*
       * get dbspace info by ignoring first five
       */
      for(i = 0; i < 5; i++) {
	fgets(buf, BUFSIZ, tbstat);
      }
      /*
       * now read dbspace table
       */
      while( fgets( buf, BUFSIZ, tbstat ) != (char *)NULL && cont_loop ) {
	elem_cnt = sscanf( buf, "%s %s %s %s %s %s %s %s %s\n", 
			   jnk, jnk, jnk, jnk, jnk, jnk, 
			   owner, dbs_nam, blob_nam );
	if ( elem_cnt > 4 ) {
	  if ( strcmp( owner, "B" ) == 0 ) 
	    strcpy( dbs_nam, blob_nam );
	  dbs = (char **) realloc( (char *)dbs, 
				   (dbs_cnt+1)*sizeof( char * ) );
	  dbs[dbs_cnt-1] = (char *) calloc( strlen( dbs_nam )+1,
					    sizeof( char ) );
	  strcpy( dbs[dbs_cnt-1], dbs_nam );
	  dbs_cnt++;
	}
	else
	  cont_loop--;
      }
      pclose( tbstat );
    }
    return( sts );
} /* end of bld_dbspace */

/******************************************************************************
 *  NAME         
 *      check_db()
 * 
 *  DESCRIPTION 
 *      Checks for a valid OnLine database name and determes type
 *
 *  FORMAL INPUTS
 *      dbname - database name.
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

int check_db(dbname)
char dbname[];
{
    sprintf(sql_txt, "database %s", dbname);
    $PREPARE opn_db FROM $sql_txt;     
    chk_sql_err(__LINE__);
    $EXECUTE opn_db;
    chk_sql_err(__LINE__);

    if(sqlca.sqlcode != 0) {
        fprintf(stderr, "database <%s> not found.\n", dbname);
        return(0);
    }
    lcDbname = dbname;
    is_ansi   = (('W' == sqlca.sqlwarn.sqlwarn2) ? true : false);
    is_online = (('W' == sqlca.sqlwarn.sqlwarn3) ? true : false);
    if(false == is_online) {
      /*
       * Informix SE doesn't know something about dbspaces
       */
      no_dbspace_info = true;
    }
    return(1);
} /* end of check_db */

/******************************************************************************
 *  NAME         
 *      check_dbspace()
 * 
 *  DESCRIPTION 
 *      Checks for dbspace information
 *      information.
 *
 *  FORMAL INPUTS
 *      dbname - database name
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

int check_dbspace(char dbname[])
{
    $long  part_id;

    fprintf(fpout, "create database %s", dbname);
    if(is_online && !no_dbspace_info) {
      bld_dbspace();
      /* 
       * Select the partition number and display the dbspace name.
       */
      $SELECT partnum INTO $part_id FROM systables WHERE ( tabid = 1 );
      fprintf(fpout, " in %s", get_dbspace_name(part_id) );
    }
    fprintf(fpout, ";\n\n");
    return( 1 );
} /* end of check_dbspace */

/******************************************************************************
 *  NAME         
 *      unload()
 * 
 *  DESCRIPTION 
 *      unload the given table to file 'tablename.unl'
 *
 *  FORMAL INPUTS
 *      owner     owner of table
 *      tblnam    Name of table to unload
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void unload(char *owner, char *tblnam)
{
  char syscmd[BUFSIZ];
  int res = 0;

  /* 
   * because ESQL/C doesn't know load and unload: do it with a shell script
   */
  fprintf(stderr, "unloading %s ...\r", tblnam);
  sprintf(syscmd, "echo \"unload to %s.unl select * from %s\" | %s %s >/dev/null 2>&1",
	  tblnam, tblnam, lcDbprg, lcDbname);
  res = system(syscmd);
  switch(res) {
  case 0:  
    fprintf(stderr, "unloading %s ... done\n", tblnam);
    break;
  case EAGAIN:
  case EINTR:
  case ENOMEM:
    fprintf(stderr, "\nError (%d) executing command : %s\n", res, syscmd);
    break;
  default:   /* return code from dbprg */
    break;
  }
} /* end of unload */

/******************************************************************************
 *  NAME         
 *      process_procauth()
 * 
 *  DESCRIPTION 
 *      Displays the privileges for a given Procedure
 *
 *  FORMAL INPUTS
 *      procid	  ID of procedure
 *      owner     Owner of procedure
 *      procnam   Name of procedure
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_procauth(procid, owner, procnam)
EXEC SQL BEGIN DECLARE SECTION;
PARAMETER int procid;
EXEC SQL END DECLARE SECTION;
char *owner;
char *procnam;
{
   EXEC SQL BEGIN DECLARE SECTION;
   char grantor[9];
   char grantee[9];
   char procauth[2];
   EXEC SQL END DECLARE SECTION;
   char *auth;

   clip(owner);
   clip(procnam);
   $OPEN procauth_curs 
   USING $procid;
   chk_sql_err(__LINE__);
   $FETCH procauth_curs
     INTO $grantor, $grantee, $procauth;
   chk_sql_err(__LINE__);
   while(sqlca.sqlcode != SQLNOTFOUND) {
      clip(grantor);
      clip(grantee);
      switch(procauth[0]) {
         case 'e':
            auth = "";
            break;
         case 'E':
           auth = "with grant option";
            break;
         default:
            auth = "{ unknown privileg }";
           break;
      }
      fprintf(fpout, "grant execute on %s.%s to %s %s as %s;\n", 
                                  owner, procnam, grantee, auth, grantor);
      $FETCH NEXT procauth_curs
        INTO $grantor, $grantee, $procauth;
      chk_sql_err(__LINE__);
   }
   $CLOSE procauth_curs;
   chk_sql_err(__LINE__);  
}

/******************************************************************************
 *  NAME         
 *      process_proc()
 * 
 *  DESCRIPTION 
 *      Selects and displays the appropriate information from 'sysprocedures'
 *      and 'sysprocbody'.
 *
 *  FORMAL INPUTS
 *      <none>
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_proc(void)
{
   EXEC SQL BEGIN DECLARE SECTION;
   int  procid;
   char owner[9];
   char procnam[19];
   int  seqno;
   char data[257];
   EXEC SQL END DECLARE SECTION;

   $DECLARE proc_h_curs CURSOR FOR
     SELECT h.procname, h.owner, h.procid
       INTO $procnam,  $owner, $procid
       FROM sysprocedures h
      WHERE h.owner != "informix";
   chk_sql_err(__LINE__);
   $PREPARE proc_b_curs_id FROM 
    "SELECT b.seqno, b.data
       FROM sysprocbody b
      WHERE b.procid = ?
        AND datakey = \"T\";";
   chk_sql_err(__LINE__);

   $DECLARE proc_b_curs CURSOR FOR proc_b_curs_id;
   chk_sql_err(__LINE__);

   $OPEN proc_h_curs;
   chk_sql_err(__LINE__);

   $FETCH proc_h_curs;
   chk_sql_err(__LINE__);

   while(sqlca.sqlcode != SQLNOTFOUND) {
      fprintf(fpout, "\n\n");
      /*
       * get source of procedure 
       */
      $OPEN proc_b_curs
       USING $procid;
      chk_sql_err(__LINE__);
      $FETCH proc_b_curs
        INTO $seqno, $data;
      chk_sql_err(__LINE__);

      while(sqlca.sqlcode != SQLNOTFOUND) {
         fprintf(fpout, "%s", data);
         $FETCH NEXT proc_b_curs
           INTO $seqno, $data;
         chk_sql_err(__LINE__);
      }
      $CLOSE proc_b_curs;
      chk_sql_err(__LINE__);
      fprintf(fpout, "\n");

      process_procauth(procid, owner, procnam);

      fprintf(fpout, "\n");

      $FETCH NEXT proc_h_curs;
      chk_sql_err(__LINE__);
   }
   $CLOSE proc_h_curs;
   chk_sql_err(__LINE__);
} /* end of process_proc */

/******************************************************************************
 *  NAME         
 *      process_usr()
 * 
 *  DESCRIPTION 
 *      Selects and displays the appropriate information from 'sysusers'.
 *
 *  FORMAL INPUTS
 *      <none>
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_usr(void)
{
    $char usr_nam[9], usr_typ[2];
    $int  priority_num;

    char  *get_db_priv();

    $DECLARE usr_curs CURSOR FOR
      SELECT username, usertype, priority
        INTO $usr_nam, $usr_typ, $priority_num
        FROM sysusers;

    $OPEN usr_curs;
    $FETCH usr_curs;
    chk_sql_err( __LINE__ );

    while ( sqlca.sqlcode != SQLNOTFOUND ) {
        clip( usr_nam );
        fprintf(fpout, "grant %-12s to %s;", get_db_priv( usr_typ ), usr_nam );

        if ( priority_num == 9 ) 
            fprintf(fpout, "          { owner of database }\n" );
        else
            fprintf(fpout, "\n" );

        $FETCH NEXT usr_curs;
        chk_sql_err( __LINE__ );

        if ( sqlca.sqlcode == SQLNOTFOUND )
            fprintf(fpout, "\n" );
    }
    $CLOSE usr_curs;
} /* end of process_usr */

/******************************************************************************
 *  NAME         
 *      process_tbl()
 * 
 *  DESCRIPTION 
 *      Selects the appropriate information from 'systables' and calls the
 *      necessary routines for column and index information.
 *
 *  FORMAL INPUTS
 *      where_cl  -  WHERE clause filter for SELECTing systables data.
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_tbl(where_cl)
char *where_cl;
{
  char     db_txt[25];
  char     lck_txt[25];

  strcpy(db_txt, " ");
  lck_txt[0] = '\0';

  strcpy(sql_txt, "SELECT tabname, owner, tabid, tabtype ");
  if(is_online) {
    strcat(sql_txt,        ", locklevel, fextsize, nextsize, partnum ");
  }
  strcat(sql_txt, "FROM systables ");
  strcat(sql_txt,  where_cl );
  strcat(sql_txt," ORDER BY tabtype, tabname");
  
  $PREPARE tab_stmt FROM $sql_txt;
  chk_sql_err(__LINE__);
  $DECLARE tab_curs CURSOR FOR tab_stmt;
  chk_sql_err(__LINE__);
  
  $OPEN tab_curs;
  chk_sql_err(__LINE__);
  
  if(is_online) {
    $FETCH tab_curs 
      INTO $tbls.tablename, $tbls.owner, $tbls.tabid, $tbls.tabtype,
           $tbls.locklevel, $tbls.fextsize, $tbls.nextsize, $tbls.partnum;
  } else {
    $FETCH tab_curs 
      INTO $tbls.tablename, $tbls.owner, $tbls.tabid, $tbls.tabtype;
  }
  chk_sql_err(__LINE__);
  
  if(sqlca.sqlcode == SQLNOTFOUND) {
    fprintf(fpout, "{ Table not found : %s }\n", where_cl);
    $CLOSE tab_curs;
    return;
  }	
  while(sqlca.sqlcode != SQLNOTFOUND) {
    switch(tbls.tabtype[0]) {
      case 'V':
	 if(idx_only == false) {
	   process_view(tbls.tabid);
	 }
	 break;
      case 'T':
	if(no_dbspace_info == false && is_online) 
	  sprintf( db_txt, " in %s ", get_dbspace_name(tbls.partnum));
	clip(tbls.tablename);
	clip(tbls.owner);
	if(idx_only == false) {
	  fprintf(fpout,  "\ncreate table ""%s"".%s (\n", tbls.owner, 
		  tbls.tablename );
	  process_col( tbls.tabid );
	
	  if(is_online) {
	    if(!strcmp(tbls.locklevel, "R")) {
	      strcpy(lck_txt, "lock mode row");
	    } else {
	      strcpy(lck_txt, "lock mode page");
	    }
	  }
	  fprintf(fpout, ")");
	  if(!no_dbspace_info) {
	    fprintf(fpout, "%sextent size %d next size %d %s",
		    db_txt, tbls.fextsize, tbls.nextsize, lck_txt);
	  }
	  fprintf(fpout, ";\n\n");
	}
	if(tbl_only == false && idx_only == false)
	  fprintf(fpout, "revoke all on %s.%s from public;\n\n", 
		  tbls.owner, tbls.tablename);
	if(tbl_only == false && idx_last == false) {
	  process_idx(tbls.tabid, tbls.owner, tbls.tablename);
	  if(idx_only == false)
	    process_auth('T', tbls.tabid);
	}
	if(export == true) {
	  unload(tbls.owner, tbls.tablename);
	  fprintf(fpout, "load from %s.unl insert into %s;\n", 
		  tbls.tablename, tbls.tablename);
	}
	break;
      case 'P':
      case 'S':
	/*
	 * P = private synonym or synonym in an ANSI-compliant database
	 * S = synonym
	 *
	 * both types are handle somewhere else
	 */
	break;
      default:
	fprintf(fpout, "{ Table type %s not implemented }\n", tbls.tabtype);
	break;
      } /* switch(tbls.tabtype[0]) */
    if(is_online) {
      $FETCH NEXT tab_curs 
        INTO $tbls.tablename, $tbls.owner, $tbls.tabid, $tbls.tabtype, 
	$tbls.locklevel, $tbls.fextsize, $tbls.nextsize, $tbls.partnum;
    } else {
      $FETCH NEXT tab_curs 
        INTO $tbls.tablename, $tbls.owner, $tbls.tabid, $tbls.tabtype;
    }
    chk_sql_err(__LINE__);
  }
  $CLOSE tab_curs;
} /* end of process_tbl */

/******************************************************************************
 *  NAME         
 *      process_fkey()
 * 
 *  DESCRIPTION 
 *      Displays foreign key definitions
 *
 *  FORMAL INPUTS
 *      <none>
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_fkey(void)
{
   EXEC SQL BEGIN DECLARE SECTION;
   char ctype;
   EXEC SQL END DECLARE SECTION;
   char colbuf[BUFSIZ];

   $OPEN tab_curs;
   chk_sql_err(__LINE__);
   if(is_online) {
     $FETCH tab_curs 
       INTO $tbls.tablename, $tbls.owner, $tbls.tabid, $tbls.tabtype;
   } else {
     $FETCH tab_curs 
       INTO $tbls.tablename, $tbls.owner, $tbls.tabid, $tbls.tabtype,
            $tbls.locklevel, $tbls.fextsize, $tbls.nextsize, $tbls.partnum;
   }
   chk_sql_err(__LINE__);
   ctype = 'R';
   while(sqlca.sqlcode != SQLNOTFOUND) {
      $OPEN con_curs 
      USING $tbls.tabid, $ctype;
      chk_sql_err(__LINE__);
      $FETCH con_curs 
        INTO $cons.id, $cons.name, $cons.owner, 
             $cons.type, $cons.idxname;
      chk_sql_err(__LINE__);
      while(sqlca.sqlcode != SQLNOTFOUND) {
         get_foreign_key(tbls.tabid, cons.id, colbuf, cons.owner, cons.name);
         clip(tbls.tablename);
         clip(tbls.owner);
         fprintf(fpout, "\nalter table %s.%s\n"
                "      add constraint (%s);\n", 
                tbls.owner, tbls.tablename, colbuf);
         $FETCH con_curs 
           INTO $cons.id, $cons.name, $cons.owner, 
                $cons.type, $cons.idxname;
         chk_sql_err(__LINE__);
      }
      $CLOSE con_curs;
      chk_sql_err(__LINE__);
      if (idx_last)
         process_idx(tbls.tabid, tbls.owner, tbls.tablename);
      $FETCH NEXT tab_curs
             INTO $tbls.tablename, $tbls.owner, $tbls.tabid, $tbls.tabtype,
                  $tbls.locklevel, $tbls.fextsize, $tbls.nextsize, 
                  $tbls.partnum;
      chk_sql_err(__LINE__);
   }
   $CLOSE tab_curs;
   chk_sql_err(__LINE__);
}

/******************************************************************************
 *  NAME         
 *      process_col()
 * 
 *  DESCRIPTION 
 *      Selects and displays the appropriate information from 'syscolumns' and
 *      if necessary get column defaults..
 *
 *  FORMAL INPUTS
 *      table_id  -  integer representing the table id from 'systables'.
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_col( table_id )
$int table_id;
{
    int  exit_loop=0;
    char col_typ[41], null_ok[9];
    char deflt[259]; /* 256 + 2 quotes + ASCII0 */
    EXEC SQL BEGIN DECLARE SECTION;
    char buf[BUFSIZ];
    EXEC SQL END DECLARE SECTION;
    
    col_typ[0] = '\0';
    null_ok[0] = '\0';
    deflt[0] = '\0';

    strcpy(buf, " SELECT colname, colno, coltype, collength ");
    if(is_online) {
      strcat(buf, ", colmin ");
    }
    strcat(buf, "   FROM syscolumns ");
    strcat(buf, "  WHERE tabid = ?;");
    $PREPARE sel1 FROM $buf;
    chk_sql_err( __LINE__ );
    $DECLARE col_curs CURSOR FOR sel1;
    chk_sql_err( __LINE__ );
    /*
        SELECT colname, colno, coltype, collength, colmin
          FROM syscolumns 
         WHERE (tabid = $table_id);
    };
    */

    $OPEN col_curs USING $table_id;
    chk_sql_err( __LINE__ );
    if(is_online) {
      $FETCH col_curs
        INTO $cols.colname, $cols.colno, $cols.coltype, $cols.collength,
             $cols.colmin;
    } else {
      $FETCH col_curs
        INTO $cols.colname, $cols.colno, $cols.coltype, $cols.collength;
    }
    chk_sql_err( __LINE__ );

    while ( sqlca.sqlcode != SQLNOTFOUND && !exit_loop ) {
        get_col_type( cols.coltype, cols.collength, col_typ, cols.colmin, 
                      null_ok );

	fprintf(fpout, "%4s%-25s%s", "",cols.colname, col_typ);
	process_def(table_id, cols.colno, cols.coltype, deflt);
	if(deflt[0])
	   fprintf(fpout, " %s", deflt);
        if ( null_ok[0] )
            fprintf(fpout, " %s", null_ok);

	if(is_online) {
	  $FETCH NEXT col_curs
	    INTO $cols.colname, $cols.colno, $cols.coltype, $cols.collength,
 	         $cols.colmin;
	} else {
	  $FETCH NEXT col_curs
	    INTO $cols.colname, $cols.colno, $cols.coltype, $cols.collength;
	}
        chk_sql_err( __LINE__ );

        if ( sqlca.sqlcode == SQLNOTFOUND ) {
            process_con(table_id, 'P'); /* primary key */
#if 0
            process_con(table_id, 'R'); /* references */
#endif
            process_con(table_id, 'C'); /* check constraint */
            process_con(table_id, 'U'); /* unique constraint */
            fprintf(fpout, "\n");
            exit_loop=1;
        }
        else 
            fprintf(fpout, ",\n" );
    }
    $CLOSE col_curs;
}

/******************************************************************************
 *  NAME         
 *      get_primary_key()
 * 
 *  DESCRIPTION 
 *      Selects and displays primary key definition from 
 *      'sysconstraints' and 'sysindexes' for a given table id.
 *
 *  FORMAL INPUTS
 *      table_id    -  integer representing the table id from 'systables'.
 *      cons_owner  -  owner of primary key
 *      cons_name   -  name of primary key
 *
 *  FORMAL OUTPUTS
 *      buf_return  -  buffer for result
 *
 *****************************************************************************/
void get_primary_key(table_id, buf_return, cons_owner, cons_name)
EXEC SQL BEGIN DECLARE SECTION;
PARAMETER int table_id;
EXEC SQL END DECLARE SECTION;
char *buf_return;
char *cons_owner;
char *cons_name;
{
   EXEC SQL BEGIN DECLARE SECTION;
   char colname[19];
   char buf[BUFSIZ];
   EXEC SQL END DECLARE SECTION;
   int i;
   char tmp[BUFSIZ];

   /*
    * assemble the cursor statement
    */
   strcpy(buf, "SELECT part1, part2, part3, part4,");
   strcat(buf, "       part5, part6, part7, part8 ");
   if(is_online) {
     strcat(buf,",     part9, part10,part11,part12,");
     strcat(buf,"      part13,part14, part15,part16 ");
   }
   strcat(buf, "  FROM sysconstraints cn, sysindexes idx ");
   strcat(buf, " WHERE (cn.tabid = ?) ");
   strcat(buf, "   AND (cn.tabid = idx.tabid) ");
   strcat(buf, "   AND (cn.idxname = idx.idxname)");
   strcat(buf, "   AND (cn.constrtype = \"P\");");
   $PREPARE sel2 FROM $buf;
   chk_sql_err( __LINE__ );
   $DECLARE pk_curs CURSOR FOR sel2;
   chk_sql_err( __LINE__ );
   $OPEN pk_curs USING $table_id;
   chk_sql_err(__LINE__);
   if(is_online) {
     $FETCH pk_curs
       INTO $cons.col[0], $cons.col[1], $cons.col[2], $cons.col[3], 
	    $cons.col[4], $cons.col[5], $cons.col[6], $cons.col[7], 
	    $cons.col[8], $cons.col[9], $cons.col[10],$cons.col[11],
	    $cons.col[12],$cons.col[13],$cons.col[14],$cons.col[15];
   } else {
     $FETCH pk_curs
       INTO $cons.col[0], $cons.col[1], $cons.col[2], $cons.col[3], 
	    $cons.col[4], $cons.col[5], $cons.col[6], $cons.col[7];
   }
   chk_sql_err(__LINE__);
   if(sqlca.sqlcode != SQLNOTFOUND && buf_return) {
       buf_return[0] = '\0';
       tmp[0] = '\0';
       i = 0;
       while (cons.col[i]) {
          get_col_name(table_id, abs(cons.col[i]), colname);
          clip(colname);
          if(i == 0)
             strcat(tmp, colname);
          else {
             strcat(tmp, ", ");
             strcat(tmp, colname);
          }
          i++;
       }
       sprintf(buf_return, "primary key (%s) constraint %s.%s",
			tmp, cons_owner, cons_name);
    }
    $CLOSE pk_curs;

}

/******************************************************************************
 *  NAME         
 *      get_foreign_key()
 * 
 *  DESCRIPTION 
 *      Selects and displays the foreign key definitions from 
 *      'sysconstraints' and 'sysindexes' for a given table id and
 *      constraint id.
 *
 *  FORMAL INPUTS
 *      table_id    -  integer representing the table id from 'systables'.
 *      constid     -  integer representing the constraint id from 
 *                     'sysconstraints'
 *      consowner   -  owner of foreign key
 *      consname    -  name of foreign key
 *
 *  FORMAL OUTPUTS
 *      buf_return  -  buffer which holds column names
 *
 *****************************************************************************/

void get_foreign_key(table_id, constid, buf_return, consowner, consname)
EXEC SQL BEGIN DECLARE SECTION;
PARAMETER int table_id;
PARAMETER int constid;
EXEC SQL END DECLARE SECTION;
char *buf_return;
char *consowner;
char *consname;
{
   EXEC SQL BEGIN DECLARE SECTION;
   int  pconstid;
   int  ptabid;
   char tabname[19];
   char tabowner[9];
   char colname[19];
   char buf[BUFSIZ];
   EXEC SQL END DECLARE SECTION;
   int i;
   char tmp[BUFSIZ];

   $DECLARE rf_curs CURSOR FOR
     SELECT t.tabname, t.owner, r.primary, r.ptabid
       INTO $tabname, $tabowner, $pconstid, $ptabid
       FROM systables t, sysreferences r
      WHERE r.constrid = $constid
        AND t.tabid = r.ptabid;
   chk_sql_err(__LINE__);
   $OPEN rf_curs;
   chk_sql_err(__LINE__);
   $FETCH rf_curs;
   chk_sql_err(__LINE__);
   clip(tabname);
   clip(tabowner);
   clip(consname);
   clip(consowner);
   /*
    * assemble the cursor statement
    */
   strcpy(buf, "SELECT part1, part2, part3, part4,");
   strcat(buf, "       part5, part6, part7, part8 ");
   if(is_online) {
     strcat(buf,",     part9, part10,part11,part12,");
     strcat(buf,"      part13,part14, part15,part16 ");
   }
   strcat(buf, "  FROM sysconstraints cn, sysindexes idx ");
   strcat(buf, " WHERE (cn.tabid = ?) ");
   strcat(buf, "   AND (cn.tabid = idx.tabid) ");
   strcat(buf, "   AND (cn.idxname = idx.idxname) ");
   strcat(buf, "   AND (cn.constrid = ?)");
   strcat(buf, "   AND (cn.constrtype = \"R\");");
   $PREPARE sel3 FROM $buf;
   chk_sql_err( __LINE__ );
   $DECLARE fk_curs CURSOR FOR sel3;
   chk_sql_err(__LINE__);
   $OPEN fk_curs USING $table_id, $constid;
   chk_sql_err(__LINE__);
   if(is_online) {
     $FETCH fk_curs
       INTO $cons.col[0], $cons.col[1], $cons.col[2], $cons.col[3], 
	    $cons.col[4], $cons.col[5], $cons.col[6], $cons.col[7], 
	    $cons.col[8], $cons.col[9], $cons.col[10],$cons.col[11],
	    $cons.col[12],$cons.col[13],$cons.col[14],$cons.col[15];
   } else {
     $FETCH fk_curs
       INTO $cons.col[0], $cons.col[1], $cons.col[2], $cons.col[3], 
	    $cons.col[4], $cons.col[5], $cons.col[6], $cons.col[7];
   }
   chk_sql_err(__LINE__);
   if(sqlca.sqlcode != SQLNOTFOUND && buf_return) {
       buf_return[0] = '\0';
       tmp[0] = '\0';
       i = 0;
       while (cons.col[i]) {   /* concatenate column list */
          get_col_name(table_id, abs(cons.col[i]), colname);
          clip(colname);
          if(i == 0)
             strcat(tmp, colname);
          else {
             strcat(tmp, ", ");
             strcat(tmp, colname);
          }
          i++;
       }
       sprintf(buf_return,"foreign key (%s) references %s.%s constraint %s.%s",
			tmp, tabowner, tabname, consowner, consname);

   }
   $CLOSE rf_curs;
   chk_sql_err(__LINE__);
   $CLOSE fk_curs;
   chk_sql_err(__LINE__);
}

/******************************************************************************
 *  NAME         
 *      get_checkconstraint()
 * 
 *  DESCRIPTION 
 *      Selects the checktext from 'syschecks' for a given constraint id
 *
 *  FORMAL INPUTS
 *      constid    -  integer representing the constraint
 *      consowner  -  owner of constraint
 *      consname   -  name of constraint
 *
 *  FORMAL OUTPUTS
 *      buf_return -  return buffer for checktext
 *
 *****************************************************************************/

void get_checkconstraint(constid, buf_return, consowner, consname)
EXEC SQL BEGIN DECLARE SECTION;
PARAMETER int constid;
EXEC SQL END DECLARE SECTION;
char *buf_return;
char *consowner;
char *consname;
{
   EXEC SQL BEGIN DECLARE SECTION;
   int seqno;
   char chktxt[33];
   EXEC SQL END DECLARE SECTION;
   char tmp[BUFSIZ];

   $OPEN chk_curs
   USING $constid;
   chk_sql_err(__LINE__);
   $FETCH chk_curs
     INTO $seqno, $chktxt;
   chk_sql_err(__LINE__);
   if(sqlca.sqlcode != SQLNOTFOUND) {
      buf_return[0] = '\0';
      tmp[0] = '\0';
      while(sqlca.sqlcode != SQLNOTFOUND) {
         strcat(tmp, chktxt);
         $FETCH NEXT chk_curs
           INTO $seqno, $chktxt;
         chk_sql_err(__LINE__);
      }
      clip(tmp);
      sprintf(buf_return, "check %s constraint %s.%s",
                           tmp, consowner, consname);
   }
   clip(buf_return);
   $CLOSE chk_curs;
   chk_sql_err(__LINE__);
}

/******************************************************************************
 *  NAME         
 *      process_con()
 * 
 *  DESCRIPTION 
 *      Selects and displays the all constraint information from 
 *      'sysconstraints' for a given table id.
 *
 *  FORMAL INPUTS
 *      table_id    -  integer representing the table id from 'systables'.
 *      const_type  -  char specifying constraint type
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_con( table_id, const_type )
EXEC SQL BEGIN DECLARE SECTION;
PARAMETER int table_id;
PARAMETER char const_type;
EXEC SQL END DECLARE SECTION;
{
   char colbuf[BUFSIZ];

   $OPEN con_curs 
   USING $table_id, $const_type;
   chk_sql_err(__LINE__);
   $FETCH con_curs 
     INTO $cons.id, $cons.name, $cons.owner, $cons.type, $cons.idxname;
   chk_sql_err(__LINE__);
   while(sqlca.sqlcode != SQLNOTFOUND) {
      clip(cons.idxname);
      clip(cons.owner);
      clip(cons.name);
      switch(cons.type[0]) {
         case 'C':
            get_checkconstraint(cons.id, colbuf, cons.owner, cons.name);
	    if(colbuf[0])
	       fprintf(fpout, ",\n    %s", colbuf);
     	    break;
         case 'P':
	    get_primary_key(table_id, colbuf, cons.owner, cons.name);
	    if(colbuf[0])
	       fprintf(fpout, ",\n    %s", colbuf);
 	    break;
         case 'R':
	    get_foreign_key(table_id, cons.id, colbuf, cons.owner, cons.name);
            if(colbuf[0])
               fprintf(fpout, ",\n    %s", colbuf);
            break;
         case 'U': 
            fprintf(fpout, "\n    { UNIQUE CONSTRAINT not yet implemented }");
            break;
         default:
            fprintf(fpout,"\n    { UNKNOWN CONSTRAINT not yet implemented }"); 
            break;
      }
      $FETCH NEXT con_curs 
        INTO $cons.id, $cons.name, $cons.owner, $cons.type, $cons.idxname;
      chk_sql_err(__LINE__);
   }
   $CLOSE con_curs;
   chk_sql_err(__LINE__);
} /* end of process_con */

/******************************************************************************
 *  NAME         
 *      process_idx()
 * 
 *  DESCRIPTION 
 *      Selects and displays the all index information from 'sysindexes' for
 *      a given table id.
 *
 *  FORMAL INPUTS
 *      table_id    -  integer representing the table id from 'systables'.
 *      owner       -  owner of table
 *      tablename   -  table name for the processed table.
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_idx( table_id, owner, tablename )
EXEC SQL BEGIN DECLARE SECTION;
PARAMETER int table_id;
EXEC SQL END DECLARE SECTION;
char *owner;
char *tablename;
{
    char  uniq[8], clust[9], desc_flg[6];
    EXEC SQL BEGIN DECLARE SECTION;
    char colname[19];
    char buf[BUFSIZ];
    EXEC SQL END DECLARE SECTION;
    /*
    $DECLARE idx_curs CURSOR FOR 
      SELECT idxname, owner, idxtype, clustered, part1, part2, part3, part4, 
             part5, part6, part7, part8, part9, part10, part11, part12, 
             part13, part14, part15, part16
        INTO $idxs.idxname, $idxs.owner, $idxs.idxtype, $idxs.clustered,
             $idxs.col[0], $idxs.col[1], $idxs.col[2], $idxs.col[3], 
             $idxs.col[4], $idxs.col[5], $idxs.col[6], $idxs.col[7], 
             $idxs.col[8], $idxs.col[9], $idxs.col[10], $idxs.col[11],
             $idxs.col[12], $idxs.col[13], $idxs.col[14], $idxs.col[15]
        FROM sysindexes 
       WHERE ( tabid = $table_id );
    */
   /*
    * assemble the cursor statement
    */
   strcpy(buf, "SELECT idxname, owner, idxtype, clustered, ");
   strcat(buf, "       part1, part2, part3, part4,");
   strcat(buf, "       part5, part6, part7, part8 ");
   if(is_online) {
     strcat(buf,",     part9, part10,part11,part12,");
     strcat(buf,"      part13,part14, part15,part16 ");
   }
   strcat(buf, "  FROM sysindexes");
   strcat(buf, " WHERE tabid = ?");
   $PREPARE sel4 FROM $buf;
   chk_sql_err( __LINE__ );
   $DECLARE idx_curs CURSOR FOR sel4;
   chk_sql_err( __LINE__ );
   $OPEN idx_curs USING $table_id;
   chk_sql_err( __LINE__ );
   if(is_online) {
     $FETCH idx_curs
        INTO $idxs.idxname, $idxs.owner, $idxs.idxtype, $idxs.clustered,
             $idxs.col[0], $idxs.col[1], $idxs.col[2], $idxs.col[3], 
             $idxs.col[4], $idxs.col[5], $idxs.col[6], $idxs.col[7], 
             $idxs.col[8], $idxs.col[9], $idxs.col[10], $idxs.col[11],
             $idxs.col[12], $idxs.col[13], $idxs.col[14], $idxs.col[15];
   } else {
     $FETCH idx_curs
       INTO $idxs.idxname, $idxs.owner, $idxs.idxtype, $idxs.clustered,
            $idxs.col[0], $idxs.col[1], $idxs.col[2], $idxs.col[3], 
            $idxs.col[4], $idxs.col[5], $idxs.col[6], $idxs.col[7]; 
   }
   chk_sql_err( __LINE__ );

    while ( sqlca.sqlcode != SQLNOTFOUND ) {
        if ( idxs.idxname[0] != ' ' ) {
            int i = 0;
            clip( tablename );
            clip( idxs.idxname );
    
            if ( idxs.idxtype[0] == 'U' )
                strcpy( uniq, " unique" );
            else
                uniq[0] = '\0';

            if ( idxs.clustered[0] == 'C' )
                strcpy( clust, " cluster" );
            else
                clust[0] = '\0';
    
	    clip( owner );
	    clip( idxs.owner );

            fprintf( fpout, "create%s%s index ""%s"".%s on ""%s"".%s (",
                     uniq, clust, idxs.owner, idxs.idxname, owner, tablename );
    
            while ( idxs.col[i] ) {
                desc_flg[0] = '\0';
                get_col_name( table_id, abs(idxs.col[i]), colname );
                clip( colname );
    
                if ( idxs.col[i] < 0 )
                    strcpy( desc_flg," desc" );
   
                fprintf(fpout, "%s%s", colname, desc_flg );
                i++;
                if ( idxs.col[i] )
                    fprintf(fpout, ", " );
            }
            fprintf(fpout, ");\n" );
        }
	if(is_online) {
	  $FETCH idx_curs
	    INTO $idxs.idxname, $idxs.owner, $idxs.idxtype, $idxs.clustered,
 	         $idxs.col[0], $idxs.col[1], $idxs.col[2], $idxs.col[3], 
	         $idxs.col[4], $idxs.col[5], $idxs.col[6], $idxs.col[7], 
	         $idxs.col[8], $idxs.col[9], $idxs.col[10], $idxs.col[11],
	         $idxs.col[12], $idxs.col[13], $idxs.col[14], $idxs.col[15];
	} else {
	  $FETCH idx_curs
	    INTO $idxs.idxname, $idxs.owner, $idxs.idxtype, $idxs.clustered,
                 $idxs.col[0], $idxs.col[1], $idxs.col[2], $idxs.col[3], 
                 $idxs.col[4], $idxs.col[5], $idxs.col[6], $idxs.col[7]; 
	}
        chk_sql_err( __LINE__ );
    }
    $CLOSE idx_curs;
} /* end of process_idx */

/******************************************************************************
 *  NAME         
 *      process_view()
 * 
 *  DESCRIPTION 
 *      Selects and displays the appropriate information from 'sysviews' for
 *      a given view..
 *
 *  FORMAL INPUTS
 *      tab_id  - id representing the view
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_view(tab_id)
EXEC SQL BEGIN DECLARE SECTION;
PARAMETER int tab_id;
EXEC SQL END DECLARE SECTION;
{
    $char view_txt[65];
    $int  seqno;

    $DECLARE view_curs CURSOR FOR
      SELECT v.viewtext, v.seqno
        INTO $view_txt, $seqno
        FROM sysviews v
       WHERE (v.tabid = $tab_id)
       ORDER BY v.seqno;

    $OPEN view_curs;
    $FETCH view_curs;
    chk_sql_err( __LINE__ );
 
    fprintf(fpout,"\n");
    while ( sqlca.sqlcode != SQLNOTFOUND ) {
        fprintf(fpout,  "%s", view_txt );

        $FETCH NEXT view_curs;
        chk_sql_err( __LINE__ );
    }
    $CLOSE view_curs;
    fprintf(fpout, "\n\n");
    if(tbl_only == false) {
       process_auth('V', tab_id);
    }

} /* end of process_view */

/******************************************************************************
 *  NAME         
 *      process_syn()
 * 
 *  DESCRIPTION 
 *      Selects and displays the appropriate information from 'syssyntable'.
 *
 *  FORMAL INPUTS
 *      <none>
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_syn(void)
{
  $char serv_nam[19], db_nam[19], rmt_tab_nam[19], own_nam[10], 
        syn_nam[19], syn_own[10], tab_own[10], tab_nam [19], syn_type[2];
  char  table[BUFSIZ];
  char  *type = " ";

  $DECLARE syn_curs CURSOR FOR
    SELECT syssyntable.servername, syssyntable.dbname, syssyntable.tabname,
           syssyntable.owner, a.tabname, a.tabtype, b.tabname, a.owner, b.owner
      INTO $serv_nam, $db_nam, $rmt_tab_nam, 
           $own_nam, $syn_nam, $syn_type, $tab_nam, $syn_own, $tab_own
      FROM syssyntable, systables a, outer systables b
     WHERE (a.tabid = syssyntable.tabid) 
       AND (b.tabid = syssyntable.btabid);
  chk_sql_err(__LINE__);
  $OPEN syn_curs;
  chk_sql_err(__LINE__);
  $FETCH syn_curs;
  chk_sql_err(__LINE__);

  while(sqlca.sqlcode != SQLNOTFOUND) {
    if(rmt_tab_nam[0] == ' ') {       /* indicates local database table  */
      clip(tab_own);
      sprintf(table, "%s.%s", tab_own, tab_nam);
    } else {                            /* otherwise remote database table */
      clip(db_nam); 
      clip(own_nam); 
      clip(tab_nam);
      clip(rmt_tab_nam);
      if(serv_nam[0] != ' ') {
	clip(serv_nam);
	sprintf(table, "%s@%s:%s.%s", db_nam, serv_nam, own_nam,rmt_tab_nam);
      } else {
	sprintf(table, "%s:%s.%s", db_nam, own_nam, rmt_tab_nam);
      }
    }
    clip(syn_nam);
    clip(syn_own);
    clip(table);
    switch(syn_type[0]) {
      case 'P':
	type = ((is_ansi == true) ? "" : "private ");
	break;
      case 'S':
	type = "";
	break;
      default:
	type = "{ unknown synonym type } ";
	break;
  }
    
    fprintf(fpout, "create %ssynonym %s.%s for %s;\n", 
	    type, syn_own, syn_nam, table);
    $FETCH NEXT syn_curs;
    chk_sql_err(__LINE__);
  }
  $CLOSE syn_curs;
} /* end of process_syn */

/******************************************************************************
 *  NAME         
 *      get_col_type()
 * 
 *  DESCRIPTION 
 *      Determines the column datatype and 'not null' status.
 *
 *  FORMAL INPUTS
 *      typ  -  integer representing the column type from 'syscolumns'.
 *      len  -  integer representing the column length from 'syscolumns'.
 *
 *  FORMAL OUTPUTS
 *      str_typ -  column type string name.
 *      nulls   -  string holding 'not null' indicator.
 *
 *****************************************************************************/

void get_col_type( typ, len, str_typ, col_min, nulls )
int  typ, len, col_min;
char *str_typ, *nulls;
{
    char *get_tu_nam(), *get_blobspace();

    if (( typ-256 ) >= 0 ) {                /* Disallow NULLS    */
        strcpy( nulls, "not null" );
        typ -= 256;
    }
    else
        nulls[0] = '\0';

    switch( typ ) {
        case SQLCHAR:
            sprintf( str_typ, "char(%d)", len );
            break;
        case SQLSMINT:
            strcpy( str_typ, "smallint" );
            break;
        case SQLINT:
            strcpy( str_typ, "integer" );
            break;
        case SQLFLOAT:
            strcpy( str_typ, "float" );
            break;
        case SQLSMFLOAT:
            strcpy( str_typ, "smallfloat" );
            break;
        case SQLDECIMAL:
            if ( dcmin(len) == 255 ) 
                sprintf( str_typ, "decimal(%d)", dcmax(len) );
            else 
                sprintf( str_typ, "decimal(%d,%d)", dcmax(len), dcmin(len) );
            break;
        case SQLSERIAL:
            strcpy( str_typ, "serial" );
            break;
        case SQLDATE:
            strcpy( str_typ, "date" );
            break;
        case SQLMONEY:
            if ( dcmin(len) == 255 ) 
                sprintf( str_typ, "money(%d)", dcmax(len) );
            else 
                sprintf( str_typ, "money(%d,%d)", dcmax(len), dcmin(len) );
            break;
        case SQLDTIME:
            sprintf( str_typ, "datetime %s to %s", get_tu_nam(0,len), 
                                                   get_tu_nam(1,len) );
            break;
        case SQLBYTES:
            sprintf( str_typ, "byte %s", get_blobspace( col_min ) );
            break;
        case SQLTEXT:
            sprintf( str_typ, "text %s", get_blobspace( col_min ) );
            break;
        case SQLVCHAR:
            if ( VCMIN(len)  == 0 )
                sprintf( str_typ, "varchar(%d)", VCMAX(len) );
            else
                sprintf( str_typ, "varchar(%d,%d)", VCMAX(len), VCMIN(len) );
            break;
        case SQLINTERVAL:
            sprintf( str_typ, "interval %s to %s", get_tu_nam(0,len), 
                                                   get_tu_nam(1,len) );
            break;
#if HAVE_NCHAR
	case SQLNCHAR:
            sprintf( str_typ, "nchar(%d)", len );
	    break;
	case SQLNVCHAR:
            if(VCMIN(len) == 0)
                sprintf(str_typ, "nvarchar(%d)", VCMAX(len));
            else
                sprintf(str_typ, "nvarchar(%d,%d)", VCMAX(len), VCMIN(len));
	    break;
#endif /* HAVE_NCHAR */
        default:                                /* Datatype not Supported */
            sprintf(str_typ, "{ type %d not implemented }", typ);
    }
} /* end of get_col_type */

/******************************************************************************
 *  NAME         
 *      char *get_blobspace()
 * 
 *  DESCRIPTION 
 *     Determines the blobspace name based on the 'colmin' column within
 *     'syscolumns' for the TEXT and BYTE datatypes.
 *
 *  FORMAL INPUTS
 *     col_min   -  'colmin' value within syscolumns.
 *
 *  FORMAL OUTPUTS
 *     <none>  
 *
 *****************************************************************************/

char *get_blobspace( col_min )
int col_min;
{
    static char tmp_nam[19];
    char *blob_nam;

    if ( col_min == -1 )
        blob_nam = "in table";
    else
        if ( col_min >= 1 ) {
            sprintf( tmp_nam, "in %s", dbs[col_min-1] );
            blob_nam = tmp_nam;
        }
        else 
            blob_nam = "{ in unknown blobspace }"; 

    return( blob_nam );
} /* end of get_blobspace */

/******************************************************************************
 *  NAME         
 *      char *get_tu_nam()
 * 
 *  DESCRIPTION 
 *     Determines the time unit name based on the 'collength' column within
 *     'syscolumns' for the DATETIME and INTERVAL datatypes.
 *
 *  FORMAL INPUTS
 *     typ   -  specifies starting (0) or ending (1) type.
 *     qual  -  'collength' value from 'syscolumns'.
 *
 *  FORMAL OUTPUTS
 *     <none>  
 *
 *****************************************************************************/

char *get_tu_nam ( typ, qual )
short typ, qual;
{
    char *nam;

    if ( typ == 0 )                   /* starting time unit */
       qual = TU_START( qual );
    else                              /* ending time unit   */
       qual = TU_END( qual );

    switch( qual ) {
        case TU_YEAR:   nam = "year"        ; break;
        case TU_MONTH:  nam = "month"       ; break;
        case TU_DAY:    nam = "day"         ; break;
        case TU_HOUR:   nam = "hour"        ; break;
        case TU_MINUTE: nam = "minute"      ; break;
        case TU_SECOND: nam = "second"      ; break;
        case TU_F1:     nam = "fraction(1)" ; break;
        case TU_FRAC:   nam = "fraction(2)" ; break;
        case TU_F3:     nam = "fraction(3)" ; break;
        case TU_F4:     nam = "fraction(4)" ; break;
        case TU_F5:     nam = "fraction(5)" ; break;
        default:        nam = "{ unknown }" ;
    }
    return( nam );
} /* end of get_tu_nam */

/******************************************************************************
 *  NAME         
 *      get_col_name()
 * 
 *  DESCRIPTION 
 *      Selects the column name from 'syscolumns' based on the table id and
 *      column number.
 *
 *  FORMAL INPUTS
 *      table_id  -  integer representing the table id from 'systables'.
 *      col_no    -  integer representing the column number from 'syscolumns'.
 *
 *  FORMAL OUTPUTS
 *      colname   -  string holding the column name.
 *
 *****************************************************************************/

void get_col_name ( table_id, col_no, colname )
EXEC SQL BEGIN DECLARE SECTION;
PARAMETER int table_id;
PARAMETER int col_no;
PARAMETER char *colname;
EXEC SQL END DECLARE SECTION;
{
    $SELECT colname 
       INTO $colname 
       FROM syscolumns 
      WHERE ( tabid = $table_id and colno = $col_no );

    chk_sql_err( __LINE__ );
} /* end of get_col_name */

/******************************************************************************
 *  NAME         
 *      char *get_db_priv()
 * 
 *  DESCRIPTION 
 *     Determines the database privilege based on the 'usertype' column within
 *     'sysusers'. 
 *
 *  FORMAL INPUTS
 *     user_type   -  'usertype' value within sysusers.
 *
 *  FORMAL OUTPUTS
 *     <none>  
 *
 *****************************************************************************/

char *get_db_priv( user_type )
char *user_type;
{
    char *db_priv, ch;

    ch = *user_type;

    switch( ch ) {
        case 'D' :  db_priv = "dba";          break;
        case 'C' :  db_priv = "connect";      break;
        case 'R' :  db_priv = "resource";     break;
        default  :  db_priv = "{ unknown }";
    }
    return( db_priv );
} /* end of get_db_priv */

/******************************************************************************
 *  NAME         
 *      chk_sql_err()
 * 
 *  DESCRIPTION 
 *      Displays the SQL error number and line number.
 *
 *  FORMAL INPUTS
 *      ln_no  -  integer representing line number of the SQL statement.
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void chk_sql_err(int ln_no)
{
  if( sqlca.sqlcode < 0 ) {
    fprintf(stderr, "ERROR: %ld at line # <%d>\n", sqlca.sqlcode, ln_no);
    if(sqlca.sqlerrm[0] != '\0')
      fprintf(stderr, "%s\n", sqlca.sqlerrm);
    if(sqlca.sqlerrd[1])
      fprintf(stderr, "ISAM CODE: <%ld>\n", sqlca.sqlerrd[1]);
    if(sqlca.sqlerrd[4])
      fprintf(stderr, "Offset: <%ld>\n", sqlca.sqlerrd[4]);
    exit(1);
  }
} /* end of chk_sql_err */

/******************************************************************************
 *  NAME         
 *      clip()
 * 
 *  DESCRIPTION 
 *      Removes all trailing spaces from a string.
 *
 *  FORMAL INPUTS
 *      s  -  character string.
 *
 *  FORMAL OUTPUTS
 *      s  -  clipped character string.
 *
 *****************************************************************************/

char *clip(char *s)
{
    char *p = s;

    if(p) {
       while (*p) {
          p++;            /* where's the end? */
       }
       while(p != s && *--p == ' ') {
          (*p) = '\0';    /* cut trailing blanks */
       }
    }
    return s;
}

/******************************************************************************
 *  NAME         
 *      process_auth()
 * 
 *  DESCRIPTION 
 *      get table privileges from systabauth and if necessary get column
 *      privileges depending on table type
 *
 *  FORMAL INPUTS
 *      tabtype:  T -> table
 *		  V -> view
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_auth(tabtype, tabid)
EXEC SQL BEGIN DECLARE SECTION;
PARAMETER char tabtype;
PARAMETER int tabid;
EXEC SQL END DECLARE SECTION;
{
   $char grantor[9], grantee[9], tabauth[9], owner[9], tabname[19];
   int i, gopt;
   char *priv;

   $DECLARE priv_curs CURSOR FOR
     SELECT a.grantor, a.grantee, a.tabauth, t.owner, t.tabname
       INTO $grantor, $grantee, $tabauth, $owner, $tabname
       FROM systabauth a, systables  t
      WHERE a.tabid = $tabid
        AND a.tabid = t.tabid
	AND t.tabtype =  $tabtype;

    $OPEN priv_curs;
    $FETCH priv_curs;
    chk_sql_err(__LINE__);

    while (sqlca.sqlcode != SQLNOTFOUND) {
	clip(owner);
	clip(tabname);
	clip(grantee);
	clip(grantor);
	for(i = 0; i < 8; i++) {
	   priv = NULL;
	   gopt = 0;
	   switch(tabauth[i]) {
	      case '-': continue;
	      case 'S': gopt = 1; if(grantor[0] == '\0') continue;
	      case 's': priv = "select"; break;
	      case 'U': gopt = 1; if(grantor[0] == '\0') continue;
	      case 'u': priv = "update"; break;
	      case 'I': gopt = 1; if(grantor[0] == '\0') continue;
	      case 'i': priv = "insert"; break;
	      case 'D': gopt = 1; if(grantor[0] == '\0') continue;
	      case 'd': priv = "delete"; break;
	      case 'X': gopt = 1; if(grantor[0] == '\0') continue;
	      case 'x': priv = "index";  break;
	      case 'A': gopt = 1; if(grantor[0] == '\0') continue;
	      case 'a': priv = "alter";  break;
	      case 'R': gopt = 1; if(grantor[0] == '\0') continue;
	      case 'r': priv = "references"; break;
	      case '*': process_colauth(tabid, owner,tabname); break;
              default : fprintf(fpout, "{ grant \"unknown privileg(%c)\" on "
                               "%s.%s to %s ",
                               tabauth[i], owner, tabname, grantee);
                        if(gopt)
                           fprintf(fpout, "with grant option ");
                        fprintf(fpout, "as %s; }\n", grantor);
	               break;
	   }
	   if(priv) {
	      fprintf(fpout, "grant %s on %s.%s to %s ",
		      priv, owner, tabname, grantee);
	      if(gopt)
		 fprintf(fpout, "with grant option ");
	      fprintf(fpout, "as %s;\n", grantor);
	   }
	}
	$FETCH NEXT priv_curs;
	chk_sql_err(__LINE__);
    }
    $CLOSE priv_curs;
    chk_sql_err(__LINE__);
}

/******************************************************************************
 *  NAME         
 *      process_colauth()
 * 
 *  DESCRIPTION 
 *      get column privileges of table tabid
 *
 *  FORMAL INPUTS
 *      tabid
 *	owner
 *      tabname
 *
 *  FORMAL OUTPUTS
 *      <none>
 *
 *****************************************************************************/

void process_colauth(tabid, owner, tabname)
$int tabid;
$char owner[9];
$char tabname[19];
{
   $char grantor[9], grantee[9], colauth[4], colname[19];
   char *priv;
   int i;
   int gopt;

   $DECLARE ca_curs CURSOR FOR
     SELECT a.grantor, a.grantee, a.colauth, c.colname
       INTO $grantor, $grantee, $colauth, $colname
       FROM syscolauth a, syscolumns c
      WHERE a.tabid = $tabid
        AND a.tabid = c.tabid
        AND a.colno = c.colno;
   $OPEN ca_curs;
   $FETCH ca_curs;
   chk_sql_err(__LINE__);
   while (sqlca.sqlcode != SQLNOTFOUND) {
      clip(grantor);
      clip(grantee);
      clip(colname);
      for(i = 0; i < 3; i++) {
         priv = NULL;
         gopt = 0;
         switch(colauth[i]) {
            case '-': continue;
            case 'S': gopt = 1; if(grantor[0] == '\0') continue;
	    case 's': priv = "select"; break;
            case 'U': gopt = 1; if(grantor[0] == '\0') continue;
	    case 'u': priv = "update"; break;
            case 'R': gopt = 1; if(grantor[0] == '\0') continue;
 	    case 'r': priv = "references"; break;
	    default:  fprintf(fpout, "{ grant \"unknown privileg(%c)\"(%s)"
                             " on %s.%s to %s", 
			     colauth[i], colname, owner,tabname, grantee);
                      if(gopt)
                         fprintf(fpout, " with grant option");
                      if(grantor[0] != '\0')
                         fprintf(fpout, " as %s; }\n", grantor);
                      else
                         fprintf(fpout,"; }\n");
                      break;
         }
         if(priv) {
            fprintf(fpout, "grant %s(%s) on %s.%s to %s", 
		          priv, colname, owner,tabname, grantee);
            if(gopt)
               fprintf(fpout, " with grant option");
            if(grantor[0] != '\0')
               fprintf(fpout, " as %s;\n", grantor);
            else
               fprintf(fpout, ";\n");
         }
      }
      $FETCH NEXT ca_curs;
      chk_sql_err(__LINE__);
   }
   $CLOSE ca_curs;
   chk_sql_err(__LINE__);
}

/******************************************************************************
 *  NAME         
 *      process_def()
 * 
 *  DESCRIPTION 
 *      get defaults from sysdefaults and return in 'deflt'
 *
 *  FORMAL INPUTS
 *      tabid
 *      colno
 *      coltype
 *
 *  FORMAL OUTPUTS
 *      deflt    returns default value
 *
 *****************************************************************************/

void process_def(tabid, colno, coltype, deflt)
EXEC SQL BEGIN DECLARE SECTION;
PARAMETER int tabid;
PARAMETER int colno;
EXEC SQL END DECLARE SECTION;
int coltype;
char *deflt;
{
   $char type;
   $char dft[257];
    char *cp = NULL;
    char *komma = NULL;
    int quote = 0;

   $SELECT type, default
      INTO $type, $dft
      FROM sysdefaults d
     WHERE d.tabid = $tabid
       AND d.colno = $colno;

   if(sqlca.sqlcode != SQLNOTFOUND) {
      quote = 0;
      switch(type) {
         case 'L': 
		if(coltype > 255)  /* 'not null' column */
		   coltype -= 256; 
		switch(coltype) {
                    case SQLCHAR:
                    case SQLVCHAR: 
		         quote = 1;
		         cp = dft;
		         break;
                    case SQLFLOAT:
                    case SQLSMFLOAT:
                    case SQLDECIMAL:
                    case SQLMONEY:
                         /* Literal value starts behind space */
                         cp = strchr(dft, ' '); 
	                 cp++;
                         /* 
                          * check whether default value uses a comma 
                          * to indicate a decimal point or not.
                          * If, substitute it with a point.
                          */
                         komma = strchr(cp, ',');
                         if(komma)
			    *komma = '.';
                         break ;
                    case SQLSMINT:
                    case SQLINT:
                    case SQLSERIAL:
                    case SQLDATE:
                    case SQLDTIME:
                    case SQLBYTES:
                    case SQLTEXT:
                    case SQLINTERVAL: 
                         /* Literal value starts behind space */
                         cp = strchr(dft, ' '); 
	                 cp++;
                         break;
		    default:
		         sprintf(dft, "{ unknown column type(%d) }", coltype);
		         cp = dft;
		         break;
                }
 	 	break;
         case 'U': cp = "user"; break;
         case 'C': cp = "current"; break;
         case 'N': cp = "null"; break;
         case 'T': cp = "today"; break;
         case 'S': cp = "dbservername"; break;
         default : cp = "{ unknown column default }"; break;
      }
      clip(cp);
      if(quote)
         sprintf(deflt, "default \"%s\"", cp);
      else
         sprintf(deflt, "default %s", cp);
   }
   else
      deflt[0] = '\0';
} /* end of process_def */
