#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
$include sqltypes.h ;
#define ERROR -1  
#define SUCCESS 0 
#define SQLCODE sqlca.sqlcode
#define ISAMCODE sqlca.sqlerrd[1]
#define SERIALVALUE sqlca.sqlerrd[1]
#define SQLERRORSTRING sqlca.sqlerrm
#define NO_MORE_ROWS 100
#define NULLCHAR '\0' 
#define EXPRESS_MODE_LOAD 130
#define DELUX_MODE_LOAD 129
#define DIRTY_READ_UNLOAD -129
#define COMMITED_READ_UNLOAD -130
#define CURSOR_READ_UNLOAD -131
int	optind		= 1;
char	*optarg		= NULL;
int	opterr		= 1;
EXEC SQL BEGIN DECLARE SECTION ;
 int project_id ;
 char table_name[129] ;
 char database_name[300] ;
 char unl_file_name[255] ;
 char pipe_command[255] ;
 char log_dir[260] ;
 char project_name[35];
 char job_name[35];
 char where_clause[8093] ;
 struct TABLE
 {
     int colno ;
     char colname[129] ;
 } table[8097] ;
EXEC SQL END DECLARE SECTION ;
int load_mode     = 0 ;
int unload_mode   = 0 ;
int runmode       = 0 ;

void get_table_dict();
int mygetopt (int ,char *[],char *);
void load_table_dict();
void usage();
void call_onpload();
void chk_sql(const char *);
void trim(char *);
void runsql(char *);
void insert_query_table();
void add_onpload_project();
void read_arguments(int,char *[]);
void clean_project_info();

main(int argc,char *argv[]) {
  read_arguments(argc,argv);
  add_onpload_project();
  insert_query_table();
  call_onpload() ;
  clean_project_info();
  exit(SUCCESS);
}

void read_arguments(int argc, char *argv[])
{
	int c,t;
	int errflg=0;
	char tmp[20];

        table_name[0] = NULLCHAR ;
        database_name[0] = NULLCHAR ;
        unl_file_name[0] = NULLCHAR ;
	where_clause[0] = NULLCHAR ;
        log_dir[0] = NULLCHAR ;
	pipe_command[0] = NULLCHAR ;
	while ((c = mygetopt(argc,argv,"hl:d:t:p:f:U:L:w:?")) != -1 ) {
	  switch(c) {
		case 'w':
		      strcpy(where_clause," where ");
		      strcat(where_clause,optarg);
		      break ;
		case 'U': 
		  switch (optarg[0]) {
		    case 'D' : unload_mode = DIRTY_READ_UNLOAD ;
			       break ;
		    case 'C' : unload_mode = COMMITED_READ_UNLOAD ;
			       break ;
		    case 'S' : unload_mode = CURSOR_READ_UNLOAD ;
			       break ;
		    default : printf("Error: Invalid load mode\n");
			      exit(-1);
		  }
		  runmode = unload_mode ;
		  break ;
		case 'L': 
		  switch (optarg[0]) {
		    case 'X': load_mode = EXPRESS_MODE_LOAD ;
			      break ;
		    case 'D': load_mode = DELUX_MODE_LOAD ;
			      break ;
		    default : 
			printf("Error: Invalid unload mode\n");
			exit(-1);
		  }
		  runmode = load_mode ;
		  break ;
		case 'h': usage() ;   
		  exit(SUCCESS);
		case 'd': strcpy(database_name,optarg);
		  break;
		case 't': strcpy(table_name,optarg);
		  break;
		case 'p': strcpy(pipe_command,optarg);
		  break;
		case 'f': strcpy(unl_file_name,optarg);
		  break;
		case 'l': strcpy(log_dir,optarg);
		  break;
	  }
	}
	if ( runmode == 0 ) usage();
	if (strlen(database_name) == 0 ) {
	  usage();
	}
	if (strlen(table_name) == 0 ) {
	  usage();
	}
	if (strlen(log_dir) == 0 ) {
	  getcwd(log_dir,255);
	}
	if (( strlen(pipe_command) > 0 ) && ( strlen(unl_file_name) > 0 ) )
	{
	   printf("Error: Can not use both pipe and text file option\n");
	   usage();
	}
	if (( strlen(pipe_command) == 0 ) && ( strlen(unl_file_name) == 0 ) )
	{
	   usage();
	}
	if ( strlen(pipe_command) == 0 )
	{
	  strcpy(pipe_command,"(nu.ll)");
	}
	else
	{
	  strcpy(unl_file_name,"(nu..ll)");
	}
}

void add_onpload_project() {
  char sqlstring[2000] ;
  get_table_dict();
  load_table_dict();
  /* project id takes process id to make it unique */
  project_id = getpid();
  sprintf(project_name,"PR%d",project_id);
  sprintf(job_name,"JB%d",project_id);
  if (load_mode != 0 )   runmode = load_mode ;
  if (unload_mode != 0 ) runmode = unload_mode  ;
  sprintf(sqlstring,"execute procedure hpl_build \
		     (%d,'%s','%s','%s','%s',%d,'%s','%s','%s')",
		     project_id,database_name,table_name,unl_file_name,
		     log_dir,runmode,project_name,job_name,pipe_command);
  runsql(sqlstring);
}

void get_table_dict()
{
 $ char sqlstring[200] ;
 $ int pgsize,rowsize ;
 $ int colt ;
 int i;
 $ database sysmaster ;
 chk_sql("open database sysmaster");
 $ declare pgcur cursor for
   select sh_pagesize from sysshmvals;
 chk_sql("declare pgcur");
 $ open pgcur ;
 chk_sql("open pgcur");
 $ fetch pgcur into $pgsize ;
 $ close pgcur ;
 chk_sql("close pgcur");
 $ free pgcur ;
 chk_sql("free pgcur");
 $ close database ;
 chk_sql("close database sysmaster");
 $ database $database_name ;
 chk_sql("open database");
 $ declare rowcur cursor for
   select rowsize from systables where tabname = :table_name ;
 chk_sql("declare rowcur");
 $ open rowcur ;
 chk_sql("open rowcur");
 $ fetch rowcur into $rowsize ;
 $ close rowcur ;
 chk_sql("close rowcur");
 $ free rowcur ;
 chk_sql("free rowcur");
 sprintf(sqlstring,"select c.colno,c.colname,c.coltype from syscolumns c, ");
 strcat(sqlstring,"systables t where c.tabid = t.tabid ");
 strcat(sqlstring,"and tabname = '");
 strcat(sqlstring,table_name);
 strcat(sqlstring,"' order by 1 ");
 EXEC SQL prepare pgetCol from $sqlstring ;
 chk_sql("prepare pgetCol");
 EXEC SQL declare cgetCol cursor for pgetCol ;
 chk_sql("declare cgetCol");
 EXEC SQL open cgetCol ;
 chk_sql("open cgetCol");
 i = 0 ;
 while (1) {
   EXEC SQL fetch cgetCol into $table[i].colno,$table[i].colname,$colt ;
   if (SQLCODE == NO_MORE_ROWS) break ;
   chk_sql("fetch cgetCol");
   trim(table[i].colname);
   i++ ;
   if ( i > 8096) {
     printf("Error: Too many columns for the table %s\n",table_name);
     exit(ERROR);
   }
   if (load_mode == EXPRESS_MODE_LOAD) {
     if ( colt == SQLTEXT )  load_mode = DELUX_MODE_LOAD ;
     if ( colt == SQLBYTES ) load_mode = DELUX_MODE_LOAD ;
   }
 }
 table[i].colno = -1 ;
 EXEC SQL close cgetCol ;
 chk_sql("close cgetCol");
 EXEC SQL free  cgetCol ;
 chk_sql("free cgetCol");
 EXEC SQL free pgetCol ;
 $ close database ;
 chk_sql("close database");
 if ( rowsize > pgsize )
   if (load_mode == EXPRESS_MODE_LOAD) load_mode = DELUX_MODE_LOAD ;
}

void load_table_dict() {
 int i ;
 $ char sqlstring[2200] ;
 $ database onpload ;
 chk_sql("open database onpload");
 strcpy(sqlstring,"create temp table tmp_datadict(");
 strcat(sqlstring,"colno int,colname char(128)) with no log ");
 runsql(sqlstring);
 for (i=0;table[i].colno != -1;i++)
 {
   sprintf(sqlstring,"insert into tmp_datadict values(%d,'%s')",
   table[i].colno,table[i].colname);
   runsql(sqlstring);
 }
}

void call_onpload() {
   char rcommand[1000] ;
   rcommand[0] = NULLCHAR ;
   switch (runmode) {
      case EXPRESS_MODE_LOAD:
           sprintf(rcommand,"onpload -p %s -j %s -fl",project_name,job_name);
	   break ;
      case DELUX_MODE_LOAD:
           sprintf(rcommand,"onpload -p %s -j %s -fc",project_name,job_name);
	   break ;
      case DIRTY_READ_UNLOAD:
      case COMMITED_READ_UNLOAD:
      case CURSOR_READ_UNLOAD:
           sprintf(rcommand,"onpload -p %s -j %s -fu",project_name,job_name);
	   break ;
   }
   if ( strlen(rcommand) > 0 ) system(rcommand);
}

void chk_sql(const char *errline)
{
  char msg[3000] ;
  if (SQLCODE != 0 ) {
    rgetmsg(SQLCODE,msg,sizeof(msg));
    printf("At position %s\n",errline);
    printf("SQLError  = %d\n",SQLCODE);
    printf("ISAMError = %d\n",ISAMCODE);
    printf(msg,sqlca.sqlerrm);
    exit(ERROR);
  }

}

void trim(char *string)
{
  int i;
  int j = strlen(string) ;

  for (i=j-1;i>=0;i--) {
   if (string[i] != ' ' ) break ;
  }
  string[i+1] = NULLCHAR ;
}

void runsql(char *paramstring)
{
  EXEC SQL BEGIN DECLARE SECTION ;
    char runsql[5000];
  EXEC SQL END DECLARE SECTION ;
  strcpy(runsql,paramstring);
  EXEC SQL execute immediate $runsql ;
  chk_sql(runsql);
}

void clean_project_info() {
  /* this function cleans all entries related to this job
     so that the same project id can be used in future, in case
     process ids gets recycled */
  $ char sqls[200]; 
  $ database onpload ;
  chk_sql("open database onpload");
  strcpy(sqls,"drop table tmp_datadict");
  runsql(sqls);
  sprintf(sqls,"delete from filters where name = '%s'",job_name);
  runsql(sqls);
  sprintf(sqls,"delete from project where name = '%s'",project_name);
  runsql(sqls);
  sprintf(sqls,"delete from query where formid = %d",project_id);
  runsql(sqls);
  sprintf(sqls,"delete from device where name = '%s'",job_name);
  runsql(sqls);
  sprintf(sqls,"delete from formatitem where formid in (select formid \
	       from formats where name = '%s')",job_name);
  runsql(sqls);
  sprintf(sqls,"delete from formats where name = '%s'",job_name);
  runsql(sqls);
  sprintf(sqls,"delete from mapitem where formid in (select formid \
	       from maps where formid = %d)",project_id);
  runsql(sqls);
  sprintf(sqls,"delete from maps where formid = %d",project_id);
  runsql(sqls);
  sprintf(sqls,"delete from session where name = '%s'",job_name);
  runsql(sqls);
  $ close database ;
  chk_sql("close database onpload");
}

void insert_query_table() {
  FILE *file ;
  char rcommand[300] ;
  char unlfilename[100];
  char sqlfilename[100];
  sprintf(unlfilename,"/tmp/%d.unl",project_id);
  sprintf(sqlfilename,"/tmp/%d.sql",project_id);

  file = fopen(unlfilename,"w");
  if (file == NULL ) {
    printf("Error: Can not create query data file\n");
    exit(-1);
  }
  if ( runmode > 0 ) 
    fprintf(file,"%d|%d|qry%d|%s||N||\n",project_id,project_id,project_id,
	    database_name);
  else
    fprintf(file,"%d|%d|qry%d|%s||N|select * from %s %s|\n",project_id,project_id,
	    project_id,database_name,table_name,where_clause);
  fclose(file);
  file = fopen(sqlfilename,"w");
  if (file == NULL ) {
    printf("Error: Can not create query sql file\n");
    exit(-1);
  }
  fprintf(file,"database onpload;\n");
  fprintf(file,"load from %s insert into query\n",unlfilename);
  fclose(file);
  sprintf(rcommand,"dbaccess - %s > /dev/null 2>/dev/null ",sqlfilename);
  system(rcommand);
  unlink(unlfilename);
  unlink(sqlfilename);
}

void usage() {
 printf("myonpload -d database -t table -f textfile|-p pipe_command -U|-L [-w] [-l]\n");
 printf("   -w where clause for selective unload of the table\n") ;
 printf("   if -l is not specified, then log dir will be set \n");
 printf("   to the current directory.\n");
 printf("       -U to Unload\n") ;
 printf("           [-U D ] for Dirty Read Unload \n");
 printf("           [-U C ] for Committed Read Unload\n") ;
 printf("           [-U S ] for Cusor Stability Read Unload\n") ;
 printf("       -L to Load\n") ;
 printf("           [-L D ] for Delux Mode Load\n");
 printf("           [-L X ] for Express Mode Load\n");
 printf("\n\n   version 2.1 date 12-Mar-2003 Ravi Krishna srkrishna@yahoo.com\n");
 exit(ERROR);
}


int mygetopt (int argc, char *argv[], char *optstring)
{
	char *cptr;
	static char scan_char   = 0;
	static int letter_index = 0;

	optarg = NULL;

	if (letter_index == 0)
	{
		if (optind >= argc)
			return -1;
		if (optind != 1)
			optind++;
	}

	while ((optind < argc) || (letter_index != 0))
	{
		optarg = argv[optind];

		if (letter_index == 0)
		{
			if (optind >= argc)
			{
				optarg = NULL;
				return -1;
			}
			if ((argv[optind][0] == '/') || (argv[optind][0] == '-'))
			{
				if (argv[optind][1] == argv[optind][0])
				{
					return -1;
				}
				letter_index++;
			}
			else
				return -1;
		}

		scan_char = optarg[letter_index++];

		if (scan_char == 0)
		{
			letter_index = 0;
			optind++;
			optarg = NULL;
			continue;
		}

		if ((optarg[0] == '/') || (optarg[0] == '-'))
		{
			if (optarg[1] == '#')
			{
				letter_index = 0;
				optind++;
				optarg = NULL;

				continue;
			}
			else
				break;
		} 
	}

	if (scan_char == 0)
		return -1;

	if (optind >= argc)
	{
		optarg = NULL;
		return -1;
	}

	cptr = strchr(optstring, scan_char);		
	if (cptr == NULL || scan_char == ':')
		return ('?');

	cptr++;

	if (*cptr == ':')
	{
		if (optind < argc)
			optarg = argv[++optind];
		else
			optarg = NULL;

		letter_index = 0;
	}
	else
		optarg = NULL;

	return scan_char;
}
