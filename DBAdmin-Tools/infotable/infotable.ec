#include <stdlib.h>
#include <string.h>
#include <pwd.h>
#include <unistd.h>
#include <stdio.h>

void print_usage(int);
void check_len(char *,int);
void print_view();
void populate_tableid() ;
void print_index_info();
void get_key_desc(int ,char *) ;
void print_checks_info() ;
void update_asc_desc_info() ;
void construct_pky_sql_string(); 
void construct_idx_sql_string();
void construct_fky_sql_string();
void print_other_tables_which_refer_this_table();
int is_part_of_pky(char *);
int is_part_of_fky(char *);
void populate_column_definitions() ;
void run_sql(int) ;
void get_primary_key_info();
void get_full_index_desc();
void print_infotable();
void get_foreign_key_info();
void get_index_info();
void get_column_info();
void clearline();
void trim(char *) ;
void open_database(char *) ;
void read_password_file();
void close_database();
void clean_tmp_tables();
void chk_sqlerror(const char *);
void print_table_info(char *);
void print_synonym_info();
void putline(int, const char *);
void printline();
void get_interval(char *,int);
void get_date_time(char *,int);
void get_udt_idx_desc();
void process_udt_index(char *,int,int,char *);

EXEC SQL include sqlca.h ;
EXEC SQL include sqltypes.h ;
/* to make this compile with pre ver 6.0 */
#ifndef SQLNCHAR
#define SQLNCHAR SQLCHAR
#endif
#ifndef SQLNVCHAR
#define SQLNVCHAR SQLVCHAR
#endif
#define MAXTABLES 4096
#define EXIT_FAIL -1  
#define EXIT_SUCCESS 0 
#define SQLCODE sqlca.sqlcode
#define ISAMERROR sqlca.sqlerrd[1]
#define NO_MORE_ROWS 100
#define NO_ROWS_FOUND 100
#define NULLCHAR '\0' 
#define SPACE ' ' 
EXEC SQL define STRINGLEN 2000 ;
#define FORNULL 256
#define PRIMARY_KEY 1
#define DUPLICATE_ROW -239
#define FOREIGN_KEY 2
#define UNIQUE_INDEX 3
#define INDEX 4
#define CLUSTER_INDEX 5
#define COLPOS1 1
#define COLPOS2 44
#define COLPOS3 64
#define COLPOS4 75
#define COLPOS5 79
#define ON 1
#define OFF 0
#define ERROR_CHECK 0
#define IGNORE_ERROR 1
int mode_ansi = 0 ;
int debug ;
int log_mode = 0 ;
int online_database = 0 ;
EXEC SQL BEGIN DECLARE SECTION ;
   int tableid = -2 ;
   char sqlstring[STRINGLEN];
   char table_name[129] ;
   char table_type[2];
   char table_owner[33];
   char database_name[2*129] ;
   char exe_name[129] ;
   char user_name[25] ;
   char password[25] ;
EXEC SQL END DECLARE SECTION ;

int alltable ;
int idxonly  ;
char passwdfile[300];
char line[100];
struct TABLEINFO {
  char tabname[129];
  char tabowner[33];
  char tabtype[2] ;
  int tabid ;
} ti[MAXTABLES+1] ;
FILE *fhandle ;
char *ifmx_server ;
char dbs_for_rpt_hdr[300] ;

main(int argc,char *argv[]) 
{
  extern char *optarg ;
  extern int optind,opterr,optopt ;
  int c,i;
  char *is;

  ifmx_server = (char *) getenv("INFORMIXSERVER");
  alltable = 0 ;
  idxonly  = 0 ;
  strcpy(exe_name,argv[0]) ;
  database_name[0] = NULLCHAR ;
  table_name[0] = NULLCHAR ;
  table_owner[0] = NULLCHAR ;
  user_name[0] = NULLCHAR ;
  password[0] = NULLCHAR ;
  passwdfile[0] = NULLCHAR ;
  debug = OFF ;

  fhandle = stdout ;
    
  while (1) {
    c = getopt(argc,argv,"hDTSivd:t:?");
    if ( c == -1 ) break ;
    switch (c) {
     case 'D' : debug = ON ;
	        break ;
     case 'v' :
       fprintf(fhandle,"%s:version 4.1[23-Apr-2014]\n",exe_name);
       fprintf(fhandle,"Developed by Ravi Krishna(srkrishna@yahoo.com)\n");
       fprintf(fhandle,"   Updated for GNU C by Art S. Kagel(art,kagel@gmail.com) 2014-04-23\n" );
       exit(EXIT_SUCCESS);
     case 'd' :
       strcpy(database_name,optarg);break ;
     case 'i' :
       idxonly = 1 ; break ;
     case 't' :
       strcpy(table_name,optarg);
       if ( strchr(table_name,'.') != NULL ) {
	 char *p;
	 char *q;
	 char tmp[500];
	 strcpy(tmp,table_name);
	 q = strchr(tmp,'.');
	 *q = NULLCHAR ;
	 strcpy(table_owner,tmp);
	 p = q+1;
	 strcpy(table_name,p);
       }
       break ;
     case 'T' :
       alltable = 1 ; break ;
     case 'S' :
       alltable = 2 ; break ;
     case 'h' :
      print_usage(EXIT_SUCCESS) ;
      break ;
     case '?' :
      print_usage(EXIT_FAIL);
    }
  }
  if (( alltable > 0) && (strlen(table_name) > 0 ) )
	print_usage(EXIT_FAIL);
  if (( strlen(database_name) == 0 ) || 
     ((alltable == 0) && strlen(table_name) == 0 ))
	print_usage(EXIT_FAIL);

  read_password_file();
  open_database(database_name);

  fprintf(fhandle,"             INFOTABLE FOR %s\n",dbs_for_rpt_hdr);
  fprintf(fhandle,"             --------------------------------------");
  fprintf(fhandle,"\n\n");
  populate_tableid();
  populate_column_definitions();
  for ( i = 0 ; ti[i].tabid > 0 ; i++ ) {
    tableid = ti[i].tabid ;
    strcpy(table_name,ti[i].tabname);
    strcpy(table_owner,ti[i].tabowner);
    strcpy(table_type,ti[i].tabtype);
    print_infotable();
    clean_tmp_tables();
  }
  close_database() ;
  if (ti[0].tabid == -1 )
    exit(EXIT_FAIL);
  else
    exit(EXIT_SUCCESS);
}

void print_infotable() {
      get_column_info() ;
      get_primary_key_info();
      get_foreign_key_info();
      get_index_info();
      get_udt_idx_desc();
      update_asc_desc_info() ;
      get_full_index_desc();
      if ( idxonly) {
         fprintf(fhandle,"Index Information for table %s\n",table_name);
         fprintf(fhandle,"--------------------------------------------\n");
	 print_index_info();
      }
      else {
        switch (table_type[0]) {
             case 'S': print_synonym_info();
                       break ;
             case 'V': print_view();
                       break ;
             case 'T': print_table_info(table_name);
	               print_index_info();
                       if ( !idxonly)
                         print_checks_info();
                       break ;
        }
      }
}

void open_database(char *dbs)
{
  if (strchr(dbs,'@') == NULL ) {
    EXEC SQL database $database_name ;
    sprintf(dbs_for_rpt_hdr,"%s@%s",database_name,ifmx_server);
  }
  else {
     strcpy(dbs_for_rpt_hdr,database_name);
     if ( (strlen(user_name) > 0 ) && (strlen(password) > 0 ) ) {
         /* DELETE NEXT 2 LINES IF USING PRE 6.0 VERSION */
         /* BEGIN DELETE */
         EXEC SQL connect to $database_name USER $user_name 
         using $password ;
         /* END   DELETE */
     }
     else {
         EXEC SQL database $database_name ;
     }
  }
  chk_sqlerror("open database");
  if (sqlca.sqlwarn.sqlwarn1 == 'W') 
    log_mode = 1 ;
  if (sqlca.sqlwarn.sqlwarn2 == 'W') 
    mode_ansi = 1 ;
  if (sqlca.sqlwarn.sqlwarn3 == 'W') 
    online_database = 1 ;
  EXEC SQL create temp table tmp_tableinfo 
  ( 
    colno integer , 
    colname char(128), 
    coltype int, 
    collen integer , 
    coltypedesc char(20), 
    nulltype char(8),
    extended_id int
  ) with no log ; 
  chk_sqlerror("create temp table tmp_tableinfo");
  EXEC SQL create temp table tmp_idxinfo
  (
     idxname char(128),
     tabid int ,
     keytype integer,
     colno integer ,
     colorder serial not null unique,
     asc_desc char(1),
     udt char(1)
  ) with no log ;
  chk_sqlerror("create temp table tmp_idxinfo");

  EXEC SQL create temp table tmp_idxdesc
  (
     idxtype int not null ,
     idxname char(128) not null,
     idxdesc char(1024)
  ) with no log ;
  chk_sqlerror("create temp table tmp_idxdesc");
  $ create unique index tmp_idxdescu on tmp_idxdesc(idxtype,idxname);
  chk_sqlerror("create unique index tmp_idxdescu");

  EXEC SQL create temp table tmp_columndef
  (
     coltype integer ,
     colname char(128) 
  ) with no log ;
  chk_sqlerror("create temp table tmp_columnsdef");
}

/* this is to clean the temp tables */
void clean_tmp_tables()
{
  EXEC SQL delete from tmp_tableinfo where 1=1 ;
  EXEC SQL delete from tmp_idxinfo where 1=1;
  EXEC SQL delete from tmp_idxdesc where 1=1;
}

/* this is to close the database */
void close_database()
{
  EXEC SQL drop table tmp_tableinfo ;
  EXEC SQL drop table tmp_columndef ;
  EXEC SQL drop table tmp_idxinfo ;
  EXEC SQL drop table tmp_idxdesc ;
  EXEC SQL close database ;
  sqlexit();
  fclose(fhandle);
}

/* this function will trim the trailing blanks from a string */
void trim(char *string)
{
  char *p ;
  char *q ;
  q = string ;
  for (p = q + strlen(string) -1 ; p != q ; p-- ) {
   if (*p != SPACE )  break ;
  }
  if (( p == q ) && ( *q == SPACE))
    *q     = NULLCHAR  ;
  else 
    *(p+1) = NULLCHAR ;
}

/* this function will chk SQL error code for each SQL call */
void chk_sqlerror(const char *errline)
{
  if (SQLCODE != 0 ) {
    char errmsg[STRINGLEN] ;
    rgetmsg(SQLCODE,errmsg,sizeof(errmsg));
    fprintf(fhandle,"Error[SQL %d ISAM %d] at position %s\n",SQLCODE,ISAMERROR,errline);
    fprintf(fhandle,errmsg,sqlca.sqlerrm);
    close_database();
    exit(EXIT_FAIL);
  }
}

void print_table_info(char *tabname)
{
  EXEC SQL BEGIN DECLARE SECTION ;
    int  c_colno ;
    int  p_colno ;
    char c_colname[129];
    char c_coltypedesc[21];
    int  c_collen ;
    char c_nulltype[10];
    char c_keydesc[4];
    char c_owner[129];
    int  c_keytype ;
    char c_tabname[129] ;
  EXEC SQL END DECLARE SECTION ;
  clearline();
  EXEC SQL declare getinfo cursor for
  select t.colno,t.colname,t.coltypedesc,t.nulltype,t.collen,
	 i.keytype,s.tabname,s.owner
  from tmp_tableinfo t, tmp_idxinfo i, 'informix'.systables s
  where t.colno = i.colno 
  and   i.tabid = s.tabid
	                    UNION
  select t.colno,t.colname,t.coltypedesc,t.nulltype,t.collen,
	 -1,' ',' '
  from tmp_tableinfo t where colno not in
  (select colno from tmp_idxinfo)
  order by 1,6 ;
  chk_sqlerror("declare cursor for getinfo");
  EXEC SQL open getinfo ;
  chk_sqlerror("open cursor getinfo");
  fprintf(fhandle,"Info for the table: %s",tabname);
  fprintf(fhandle,"                 Owner = %s\n",table_owner);
  putline(COLPOS1,"------------------------------------------");
  putline(COLPOS2,"--------------------");
  putline(COLPOS3,"-----------");
  putline(COLPOS4,"---");
  printline();
  putline(COLPOS1,"Column Name");
  putline(COLPOS2,"Column Type");
  putline(COLPOS3,"Null ");
  putline(COLPOS4,"Key");
  printline();
  putline(COLPOS1,"------------------------------------------");
  putline(COLPOS2,"--------------------");
  putline(COLPOS3,"-----------");
  putline(COLPOS4,"---");
  printline();
  p_colno = -1;
  while (1) {
    EXEC SQL fetch getinfo into $c_colno,$c_colname,
    $c_coltypedesc,$c_nulltype,$c_collen,
    $c_keytype,$c_tabname,$c_owner;
    if (SQLCODE == NO_MORE_ROWS) break ;
    chk_sqlerror("fetch cursor getinfo");
    if (c_colno == p_colno ) continue ;
    trim(c_colname);
    trim(c_coltypedesc);
    trim(c_nulltype);
    trim(c_owner);
    trim(c_tabname);
    get_key_desc(c_keytype,c_keydesc);
    check_len(c_colname,41);
    putline(COLPOS1,c_colname);
    putline(COLPOS2,c_coltypedesc);
    putline(COLPOS3,c_nulltype);
    putline(COLPOS4,c_keydesc);
    printline();
    p_colno = c_colno ;
  }
  putline(COLPOS1,"------------------------------------------");
  putline(COLPOS2,"--------------------");
  putline(COLPOS3,"-----------");
  putline(COLPOS4,"---");
  printline();
  EXEC SQL close getinfo ;
  chk_sqlerror("close cursor getinfo");
  EXEC SQL free getinfo ;
  chk_sqlerror("free cursor getinfo");
}

void print_index_info()
{
  char *p ;
  EXEC SQL BEGIN DECLARE SECTION ;
    char c_idxname[129] ;
    int c_keytype ;
    char c_idxdesc[1025] ;
  EXEC SQL END DECLARE SECTION ;

  EXEC SQL declare idxinfo cursor for
  select idxtype,idxdesc,idxname
  from   tmp_idxdesc ti
  order by 1,2 ;
  chk_sqlerror("declare cursor for index info");
  EXEC SQL open idxinfo ;
  chk_sqlerror("open cursor for index info");
  while (1) {
    EXEC SQL fetch idxinfo into $c_keytype,$c_idxdesc,$c_idxname ;
    if (SQLCODE == NO_MORE_ROWS) break ;
    chk_sqlerror("fetch cursor index info");
    trim(c_idxdesc);
    trim(c_idxname);
    p = strstr(c_idxdesc,",|");
    if (p == NULL )
      p = strstr(c_idxdesc,"|");
    if (p != NULL )
      *p = NULLCHAR ;
    fprintf(fhandle,"%s\n",c_idxdesc);
  }
  EXEC SQL close idxinfo ;
  chk_sqlerror("close cursor for index info");
  EXEC SQL free idxinfo ;
  print_other_tables_which_refer_this_table();
}

void clearline()
{
  int i;
  for (i=0;i<79;i++)
    line[i] = SPACE ;
  line[79] = NULLCHAR ;
}

void putline(int pos,const char *str)
{
  sprintf(&line[pos],"%s",str);
}

void printline()
{
  int i;
  for (i=0;i<COLPOS5;i++)
    if (line[i] == NULLCHAR ) line[i] = SPACE ;

  line[79] = NULLCHAR ;
  line[COLPOS1-1]  = '|' ;
  line[COLPOS2-1] = '|' ;
  line[COLPOS3-1] = '|' ;
  line[COLPOS4-1] = '|' ;
  line[COLPOS5-1] = '|' ;
  fprintf(fhandle,"%s\n",line);
  clearline();
}

void get_date_time(char *coldesc,int collen)
{
    char dtparts[7][10] ;
    char part1[50];
    char part2[50];
    int pt1,pt2,fr2;

    strcpy(dtparts[0],"YR");
    strcpy(dtparts[1],"MON");
    strcpy(dtparts[2],"DAY");
    strcpy(dtparts[3],"hr");
    strcpy(dtparts[4],"min");
    strcpy(dtparts[5],"sec");
    strcpy(dtparts[6],"frac");

    pt1 = (((collen / 16) % 16) <= 10) ? (((collen / 16) % 16) / 2) : 6;
    strcpy( part1, dtparts[pt1] );
    pt2 = ((collen % 16) <= 10) ? ((collen % 16) / 2) : 6;
    if (pt2 == 6) {
	fr2 = (collen % 16) - 10;
	sprintf( part2, "%s(%d)", dtparts[pt2], fr2 );
    } else
	strcpy( part2, dtparts[pt2] );
    sprintf( coldesc,"DATETIME %s TO %s", part1, part2 );
}

void get_interval(char *coldesc,int collen)
{
    char dtparts[7][10] ;
    char part1[50];
    char part2[50];
    int p1,p2,pt1,pt2,fr1,fr2;

    strcpy(dtparts[0],"YR");
    strcpy(dtparts[1],"MON");
    strcpy(dtparts[2],"DAY");
    strcpy(dtparts[3],"hr");
    strcpy(dtparts[4],"min");
    strcpy(dtparts[5],"sec");
    strcpy(dtparts[6],"frac");

    p1 = (collen / 16) % 16;
    pt1 = (p1 <= 10) ? (p1 / 2) : 6;
    fr2 = (collen % 16) - 10;
    p2 = collen % 16;
    pt2 = (p2 <= 10) ? (p2 / 2) : 6;
    if (pt1 != 6) {
	fr1 = (collen / 256) + p1 - p2;
        sprintf( part1, "%s(%d)", dtparts[pt1], fr1 );
    } else
	strcpy( part1, dtparts[pt1] );
    if (pt2 == 6) {
	sprintf( part2, "%s(%d)", dtparts[pt2], fr2 );
    } else
	strcpy( part2, dtparts[pt2] );
    sprintf(coldesc,"INTERVAL %s TO %s", part1, part2 );
}

void get_column_info()
{
   EXEC SQL BEGIN DECLARE SECTION ;
     int c_colno ;
     char c_colname[129] ;
     char c_coldesc[129+10] ;
     int c_collen ;
     char c_nulltype[10] ;
     int c_coltype ;
     int c_extended_id ;
   EXEC SQL END DECLARE SECTION ;
   sprintf(sqlstring,
	   "insert into tmp_tableinfo "
	   "select colno,colname,coltype,collength,'','',extended_id "
	   "from 'informix'.syscolumns where tabid =  %d",
	   tableid) ;
   run_sql(ERROR_CHECK);              
   EXEC SQL declare getcolinfo cursor for
       select t.colno,c.colname,t.collen,t.coltype,t.extended_id
       from tmp_tableinfo t, outer tmp_columndef c
       where t.coltype = c.coltype 
       order by 1 ;
       chk_sqlerror("declare cursor getcolinfo");
   EXEC SQL open getcolinfo ;
   chk_sqlerror("open cursor getcolinfo");
   while (1) {
     EXEC SQL fetch getcolinfo into $c_colno,$c_colname,
     $c_collen,$c_coltype,$c_extended_id ;
     if (SQLCODE == NO_MORE_ROWS ) break ;
     chk_sqlerror("fetch cursor getcolinfo");
     trim(c_colname);
     /* get UDT and other stuff if not regular column */
     if ( strlen(c_colname) == 0 )
     {
	$ select colname
	  into   :c_colname
	  from tmp_columndef
	  where coltype = :c_extended_id * -1 ;
	  if (SQLCODE != NO_ROWS_FOUND)
	    chk_sqlerror("select colname from extended types");
          trim(c_colname);
     }
     strcpy(c_coldesc,c_colname);
     strcpy(c_nulltype,"null");
     if (c_coltype & SQLNONULL)
       strcpy(c_nulltype,"not null");

     if (strcmp(c_colname,"CHAR") == 0 ) {
       sprintf(c_coldesc,"CHAR(%d)",c_collen);
     }
     if (strcmp(c_colname,"NCHAR") == 0 ) {
       sprintf(c_coldesc,"NCHAR(%d)",c_collen);
     }
     if (strcmp(c_colname,"DECIMAL") == 0 ) {
      if ((c_collen % 256) == 255)
	sprintf(c_coldesc, "DECIMAL(%d)", c_collen / 256 );
      else
	sprintf(c_coldesc,"DECIMAL(%d,%.1d)",c_collen/256,c_collen%256 );
     }
     if (strcmp(c_colname,"VARCHAR") == 0 ) 
       sprintf(c_coldesc,"VARCHAR(%d,%.1d)",c_collen % 256,c_collen / 256 );
     if (strcmp(c_colname,"NVARCHAR") == 0 )
       sprintf(c_coldesc,"NVARCHAR(%d,%.1d)",c_collen % 256,c_collen / 256 );
     if (strcmp(c_coldesc,"DATETIME") == 0 )
        get_date_time(c_coldesc,c_collen) ;
     if (strcmp(c_coldesc,"INTERVAL") == 0 )
       get_interval(c_coldesc,c_collen) ;
     if (strcmp(c_coldesc,"MONEY") == 0 ) 
       sprintf(c_coldesc, "MONEY(%d,%.1d)",c_collen / 256,c_collen % 256 );

     sprintf(sqlstring,
	     "update tmp_tableinfo "
             "set coltypedesc = '%s', "
   	     "    nulltype = '%s' "
             "where colno = %d",
	     c_coldesc,
	     c_nulltype,
	     c_colno);
     run_sql(ERROR_CHECK);              
   }
   EXEC SQL close getcolinfo ;
   chk_sqlerror("close cursor getcolinfo");
   EXEC SQL free getcolinfo ;
   chk_sqlerror("free cursor getcolinfo");
}
void get_primary_key_info()
{
   int udt_index ;
   EXEC SQL BEGIN DECLARE SECTION ;
     int c_part[17] ;
     int i ;
     char c_idxname[129] ;
     int c_tabid ;
   EXEC SQL END DECLARE SECTION ;

   construct_pky_sql_string();
   EXEC SQL PREPARE pgetpkey from $sqlstring ;
   chk_sqlerror("prepare pgetpkey");
   EXEC SQL DECLARE getpkey cursor for pgetpkey ;
   chk_sqlerror("declare cursor getpkey");
   EXEC SQL open getpkey ;
   chk_sqlerror("open cursor getpkey");
   while(1) {
     EXEC SQL fetch getpkey into $c_idxname,$c_tabid,
     $c_part[1],$c_part[2],$c_part[3],$c_part[4],
     $c_part[5],$c_part[6],$c_part[7],$c_part[8],
     $c_part[9],$c_part[10],$c_part[11],$c_part[12],
     $c_part[13],$c_part[14],$c_part[15],$c_part[16];
     if (SQLCODE == NO_MORE_ROWS) break ;
     chk_sqlerror("fetch cursor getpkey");
     trim(c_idxname);
     udt_index = 1 ;
     for (i=1;i<17;i++) {
       if (c_part[i] > 0 ) {
	 udt_index = 0 ;
	 sprintf(sqlstring,
		 "insert into tmp_idxinfo values( "
		 "'%s',%d,%d,%d,0,'A','N')",
		 c_idxname,
		 c_tabid,
		 PRIMARY_KEY,
		 c_part[i]);
	 run_sql(ERROR_CHECK);
       }
     }
     if ( udt_index )
     {
	 sprintf(sqlstring,
		 "insert into tmp_idxinfo values( "
		 "'%s',%d,%d,-99,0,'A','N')",
		 c_idxname,
		 c_tabid,
		 PRIMARY_KEY);
	 run_sql(ERROR_CHECK);
     }
   }
   EXEC SQL close getpkey ;
   chk_sqlerror("close cursor getpkey");
   EXEC SQL free getpkey ;
   chk_sqlerror("free cursor getpkey");
   EXEC SQL free pgetpkey ;
   chk_sqlerror("free pgetpkey");
}

void get_foreign_key_info()
{
   int udt_index ;
   EXEC SQL BEGIN DECLARE SECTION ;
     int c_part[17] ;
     int i ;
     int c_orderno ;
     int c_colno ;
     char c_idxname[129] ;
     int c_tabid ;
   EXEC SQL END DECLARE SECTION ;

   construct_fky_sql_string();
   EXEC SQL PREPARE pgetfkey from $sqlstring ;
   chk_sqlerror("prepare pgetfkey");
   EXEC SQL DECLARE getfkey cursor for pgetfkey ;
   chk_sqlerror("declare cursor getfkey");
   EXEC SQL open getfkey ;
   chk_sqlerror("open cursor getfkey");
   while(1) {
     EXEC SQL fetch getfkey into $c_idxname,
     $c_tabid,
     $c_part[1],$c_part[2],$c_part[3],$c_part[4],
     $c_part[5],$c_part[6],$c_part[7],$c_part[8],
     $c_part[9],$c_part[10],$c_part[11],$c_part[12],
     $c_part[13],$c_part[14],$c_part[15],$c_part[16];
     if (SQLCODE == NO_MORE_ROWS) break ;
     chk_sqlerror("fetch cursor getfkey");
     trim(c_idxname);
     udt_index = 1 ;
     for (i=1;i<17;i++) {
       if (c_part[i] > 0 ) {
	 udt_index = 0 ;
	 sprintf(sqlstring,
		 "insert into tmp_idxinfo values("
		 "'%s',%d,%d,%d,0,'A','N')",
		 c_idxname,
		 c_tabid,
		 FOREIGN_KEY,
		 c_part[i]);
	 run_sql(ERROR_CHECK);
       }
     }
     if ( udt_index )
     {
	 sprintf(sqlstring,
		 "insert into tmp_idxinfo values( "
		 "'%s',%d,%d,-99,0,'A','N')",
		 c_idxname,
		 c_tabid,
		 FOREIGN_KEY);
	 run_sql(ERROR_CHECK);
     }
   }
   EXEC SQL close getfkey ;
   chk_sqlerror("close cursor getfkey");
   EXEC SQL free getfkey ;
   chk_sqlerror("free cursor getfkey");
   EXEC SQL free pgetfkey ;
   chk_sqlerror("free pgetfkey");
}

void get_index_info()
{
  int udt_index ;
  EXEC SQL BEGIN DECLARE SECTION ;
     int c_part[17] ;
     char c_idxname[129] ;
     char c_idxtype[2] ;
     char c_clustered[2] ;
     char c_colname[129];
     int  c_colno ;
     int  c_orderno ;
     int i ;
     int tmp ;
  EXEC SQL END DECLARE SECTION ;

  construct_idx_sql_string();
  EXEC SQL PREPARE pgetidxinfo from $sqlstring ;
  chk_sqlerror("prepare pgetidxinfo");
  EXEC SQL declare cgetidxinfo cursor for pgetidxinfo ;
  chk_sqlerror("declare cursor cgetidxinfo");
  EXEC SQL open cgetidxinfo ;
  chk_sqlerror("open cursor cgetidxinfo");
  while(1) {
     EXEC SQL fetch cgetidxinfo into $c_idxname,
     $c_idxtype,$c_clustered,
     $c_part[1],$c_part[2],$c_part[3],$c_part[4],
     $c_part[5],$c_part[6],$c_part[7],$c_part[8],
     $c_part[9],$c_part[10],$c_part[11],$c_part[12],
     $c_part[13],$c_part[14],$c_part[15],$c_part[16];
     if (SQLCODE == NO_MORE_ROWS) break ;
     chk_sqlerror("fetch cursor cgetidxinfo");
     trim(c_idxname); c_idxname[128] = NULLCHAR ;
     trim(c_idxtype); trim(c_clustered);
     tmp = INDEX ;
     switch (c_idxtype[0]) {
	case 'U' : if (is_part_of_pky(c_idxname))
		       continue ;
                   tmp = UNIQUE_INDEX ;
		   break ;
	case 'D' : if (is_part_of_fky(c_idxname))
			continue ;
		   break ;
	case 'C' : tmp = CLUSTER_INDEX ;
		   break ;
     }
     udt_index = 1 ;
     for (i=1;i<17;i++) {
       if (c_part[i] != 0 ) {
	 udt_index = 0 ;
	 sprintf(sqlstring,
	 "insert into tmp_idxinfo values('%s',%d,%d,%d,0,'A','N')",
	 c_idxname,tableid,tmp,c_part[i]);
	 run_sql(ERROR_CHECK);
       }
     }
     if ( udt_index )
     {
	 sprintf(sqlstring,
		 "insert into tmp_idxinfo values( "
		 "'%s',%d,%d,-99,0,'A','N')",
		 c_idxname,
		 tableid,
		 tmp);
	 run_sql(ERROR_CHECK);
     }
   }
   EXEC SQL close cgetidxinfo ;
   chk_sqlerror("close cursor cgetidxinfo");
   EXEC SQL free cgetidxinfo ;
   chk_sqlerror("free cursor cgetidxinfo");
   EXEC SQL free pgetidxinfo ;
   chk_sqlerror("free pgetidxinfo");
}

void run_sql(int check_error)
{
  if (debug == ON) {
    printf("SQL = %s\n",sqlstring);
    fflush(stdout);
  }
  EXEC SQL execute immediate $sqlstring ;
  if ( check_error == IGNORE_ERROR )
  {
    sqlstring[0] = NULLCHAR ;
    return ;
  }
  if ( (SQLCODE != 0 ) && (SQLCODE != NO_ROWS_FOUND ) ) {
    fprintf(fhandle,"Error[%d] while running %s\n",SQLCODE,sqlstring);
    close_database();
    exit(EXIT_FAIL);
  }
  sqlstring[0] = NULLCHAR ;
}

void populate_column_definitions()
{
  $int kount ;
  int colval[50] ;
  char coldef[50][15] ;
  int i;

  colval[0] = SQLCHAR    ; strcpy(coldef[0],"CHAR");
  colval[1] = SQLINT     ; strcpy(coldef[1],"INTEGER");
  colval[2] = SQLSMINT   ; strcpy(coldef[2],"SMALLINT");
  colval[3] = SQLFLOAT   ; strcpy(coldef[3],"FLOAT");
  colval[4] = SQLSMFLOAT ; strcpy(coldef[4],"SMFLOAT");
  colval[5] = SQLDECIMAL ; strcpy(coldef[5],"DECIMAL");
  colval[6] = SQLSERIAL  ; strcpy(coldef[6],"SERIAL");
  colval[7] = SQLDATE    ; strcpy(coldef[7],"DATE");
  colval[8] = SQLMONEY   ; strcpy(coldef[8],"MONEY");
  colval[9] = SQLNULL    ; strcpy(coldef[9],"NULL");
  colval[10] = SQLDTIME  ; strcpy(coldef[10],"DATETIME");
  colval[11] = SQLBYTES  ; strcpy(coldef[11],"BYTES");
  colval[12] = SQLTEXT   ; strcpy(coldef[12],"TEXT");
  colval[13] = SQLVCHAR  ; strcpy(coldef[13],"VARCHAR");
  colval[14] = SQLINTERVAL  ; strcpy(coldef[14],"INTERVAL");
  colval[15] = SQLNCHAR  ; strcpy(coldef[15],"NCHAR");
  colval[16] = SQLNVCHAR ; strcpy(coldef[16],"NVARCHAR");
  colval[17] = SQLSERIAL8  ; strcpy(coldef[17],"BIG SERIAL");
  colval[18] = SQLINT8  ; strcpy(coldef[18],"BIG INT");
  colval[19] = -99       ; strcpy(coldef[19],"");
  for (i=0;colval[i] != -99;i++) {
    sprintf(sqlstring,"insert into tmp_columndef values(%d,'%s')",
    colval[i],coldef[i]);run_sql(ERROR_CHECK);              
    sprintf(sqlstring,"insert into tmp_columndef values(%d,'%s')",
    colval[i]+FORNULL,coldef[i]);run_sql(ERROR_CHECK);              
  }
  /* now insert extended data types */
  $ select count(*)
    into :kount
    from 'informix'.systables
    where tabname = 'sysxtdtypes' ;
    chk_sqlerror("checking for version 9.x");
    if ( kount == 1 ) 
    {
      $ insert into tmp_columndef 
        select extended_id*-1,upper(name)
        from   'informix'.sysxtdtypes
        where  extended_id > 0 ;
      chk_sqlerror("insert into tmp_columndef");
    }
}

void update_asc_desc_info()
{
  sprintf(sqlstring,
	  "update tmp_idxinfo set asc_desc = 'D' where "
	  "colno < 0 ");
  run_sql(ERROR_CHECK);
  sprintf(sqlstring,
	  "update tmp_idxinfo set colno = (-1*colno) "
	  "where colno < 0 ");
  run_sql(ERROR_CHECK);
}

void print_other_tables_which_refer_this_table()
{
   EXEC SQL BEGIN DECLARE SECTION ;
     char t[129] ;
     char w[129] ;
     int i ;
   EXEC SQL END   DECLARE SECTION ;

   EXEC SQL declare otherref cursor for
   SELECT st.tabname,st.owner
   FROM 'informix'.systables st, 'informix'.sysconstraints sc,
   'informix'.sysindexes si, 'informix'.sysreferences sr,
   'informix'.systables rt
   WHERE st.tabid = sc.tabid
   AND rt.tabid = sr.ptabid
   AND sc.constrid = sr.constrid
   AND sc.tabid = si.tabid
   AND sc.idxname = si.idxname
   AND sc.idxname is not null
   AND sc.constrtype = 'R'
   AND rt.tabname = :table_name 
   order by 1 ;
   chk_sqlerror("declare cursor otherref");
   EXEC SQL open otherref ;
   chk_sqlerror("open cursor otherref");
   i = 0 ;
   while(1) {
     EXEC SQL fetch otherref into $t,$w ;
     if (SQLCODE == NO_MORE_ROWS ) break ;
     chk_sqlerror("fetch cursor otherref");
     trim(t);trim(w);
     if ( i > 0 ) fprintf(fhandle,",");
     if ( ! i ) fprintf(fhandle,"Other tables referring this table: ");

     if (mode_ansi) fprintf(fhandle,"%s.%s",w,t);
     else fprintf(fhandle,"%s",t);
     i++ ;
   }
   fprintf(fhandle,"\n");
   EXEC SQL close otherref ;
   chk_sqlerror("close cursor otherref");
   EXEC SQL free otherref ;
   chk_sqlerror("free cursor otherref");
}

void print_checks_info()
{
   EXEC SQL BEGIN DECLARE SECTION ;
     int c_constrid ;
     int c_seqno ;
     char c_checktext[33] ;
     int i ;
     int p_constrid ;
   EXEC SQL END   DECLARE SECTION ;

   EXEC SQL declare checkinfo cursor for
   SELECT ch.constrid,ch.seqno,ch.checktext
   FROM 'informix'.sysconstraints co,'informix'.syschecks ch
   WHERE co.constrtype = 'C' 
   AND co.tabid = :tableid
   AND co.constrid = ch.constrid 
   AND ch.type = 'T' 
   ORDER BY ch.constrid, ch.seqno ;
   chk_sqlerror("declare cursor checkinfo");
   EXEC SQL open checkinfo ;
   chk_sqlerror("open cursor checkinfo");
   i = 0 ;
   p_constrid = -1 ;
   while(1) {
     EXEC SQL fetch checkinfo into $c_constrid,$c_seqno,$c_checktext ;
     if (SQLCODE == NO_MORE_ROWS ) break ;
     chk_sqlerror("fetch cursor checkinfo");
     trim(c_checktext);
     if ( ! i ) 
       fprintf(fhandle,"Check constraints for this table:\n");
     if ( i > 0 ) {
       if ( p_constrid != c_constrid )
	 fprintf(fhandle,"\n");
     }
     fprintf(fhandle,"%s ",c_checktext);
     i++ ;
     p_constrid = c_constrid ;
   }
   fprintf(fhandle,"\n\n\n");
   EXEC SQL close checkinfo ;
   chk_sqlerror("close cursor checkinfo");
   EXEC SQL free checkinfo ;
   chk_sqlerror("free cursor checkinfo");
}

void get_key_desc(int c_keytype,char *c_keydesc)
{
   switch (c_keytype) {
     case PRIMARY_KEY:
       strcpy(c_keydesc,"PKY");
       break ;
     case FOREIGN_KEY:
       strcpy(c_keydesc,"FKY") ;
       break ;
     case UNIQUE_INDEX :
       strcpy(c_keydesc,"UNQ");
       break ;
     case INDEX :
       strcpy(c_keydesc,"IDX");
       break ;
     case CLUSTER_INDEX :
       strcpy(c_keydesc,"CLS");
       break ;
     case -1:
       strcpy(c_keydesc," ");
       break ;
     default :
       strcpy(c_keydesc,"***");
       break ;
   }
}

void check_len(char *s, int i)
{
  if (strlen(s) > i ) {
    s[i-1] = '$' ;
    s[i] = NULLCHAR ;
  }
}

void construct_pky_sql_string() {
 if (online_database) {
   sprintf(sqlstring,
	   "SELECT si.idxname,si.tabid, "
	   "       si.part1, si.part2, si.part3, "
	   "       si.part4, si.part5, si.part6, si.part7, si.part8, "
	   "       si.part9, si.part10, si.part11, si.part12, si.part13, "
	   "       si.part14, si.part15, si.part16 "
	   "FROM  'informix'.systables st, "
	   "      'informix'.sysconstraints sc, "
	   "      'informix'.sysindexes si "
	   "WHERE st.tabid = sc.tabid "
	   "  AND sc.tabid = si.tabid "
	   "  AND sc.idxname = si.idxname "
	   "  AND sc.constrtype = 'P' "
	   "  AND st.tabid = %d",
	   tableid);
  }
  else {
   sprintf(sqlstring,
	   "SELECT si.idxname,si.tabid, "
	   "       si.part1, si.part2, si.part3, "
	   "       si.part4, si.part5, si.part6, si.part7, si.part8, "
	   "       0,0,0,0,0,0,0,0 "
	   "FROM  'informix'.systables st, "
	   "      'informix'.sysconstraints sc, "
	   "      'informix'.sysindexes si "
	   "WHERE st.tabid = sc.tabid "
	   "  AND sc.tabid = si.tabid "
	   "  AND sc.idxname = si.idxname "
	   "  AND sc.constrtype = 'P' "
	   "  AND st.tabid = %d",
	   tableid);
  }
}

void construct_fky_sql_string() {
 if (online_database) {
   sprintf(sqlstring,
	   "SELECT si.idxname,rt.tabid, "
	   "si.part1, si.part2, si.part3,	      "
	   "si.part4, si.part5, si.part6, si.part7, si.part8,	 "
	   "si.part9, si.part10, si.part11, si.part12, si.part13,	 "
	   "si.part14, si.part15, si.part16			 "
	   "FROM 'informix'.systables st, 'informix'.sysconstraints sc,	 "
	   "'informix'.sysindexes si, 'informix'.sysreferences sr,	 "
	   "'informix'.systables rt		 "
	   "WHERE st.tabid = sc.tabid		 "
	   "AND rt.tabid = sr.ptabid		 "
	   "AND sc.constrid = sr.constrid	 "
	   "AND sc.tabid = si.tabid		 "
	   "AND sc.idxname = si.idxname		 "
	   "AND sc.constrtype = 'R'		 "
	   "AND st.tabid = %d",
	   tableid);
  }
  else {
   sprintf(sqlstring,
	   "SELECT si.idxname,rt.tabid, "
	   "si.part1, si.part2, si.part3,	      "
	   "si.part4, si.part5, si.part6, si.part7, si.part8,	 "
	   "0,0,0,0,0,0,0,0					 "
	   "FROM 'informix'.systables st, 'informix'.sysconstraints sc,	 "
	   "'informix'.sysindexes si, 'informix'.sysreferences sr,	 "
	   "'informix'.systables rt		 "
	   "WHERE st.tabid = sc.tabid		 "
	   "AND rt.tabid = sr.ptabid		 "
	   "AND sc.constrid = sr.constrid	 "
	   "AND sc.tabid = si.tabid		 "
	   "AND sc.idxname = si.idxname		 "
	   "AND sc.constrtype = 'R'		 "
	   "AND st.tabid = %d",
	   tableid);
  }
}

void construct_idx_sql_string() {
  if (online_database) {
     sprintf(sqlstring,
	     "SELECT idxname, idxtype, clustered,  "
	     "part1, part2, part3, part4, part5, part6,	 "
	     "part7, part8, part9, part10, part11, part12,	 "
	     "part13, part14, part15, part16	 "
	     "FROM   'informix'.sysindexes	 "
	     "WHERE  tabid = %d ",
	     tableid);
  }
  else {
     sprintf(sqlstring,
	     "SELECT idxname, idxtype, clustered,  "
	     "part1, part2, part3, part4, part5, part6,	 "
	     "part7, part8, 0,0,0,0,0,0,0,0	 "
	     "FROM   'informix'.sysindexes	 "
	     "WHERE  tabid = %d ",
	     tableid);
  }
}


void print_view() {
  EXEC SQL BEGIN DECLARE SECTION ;
     int c_seqno;
     char c_text[65] ;
  EXEC SQL END   DECLARE SECTION ;

  EXEC SQL declare pview cursor for
  select seqno,viewtext from
  'informix'.sysviews where tabid = :tableid
  order by 1 ;
  chk_sqlerror("declare cursor pview");
  EXEC SQL open pview ;
  chk_sqlerror("open cursor pview");
  fprintf(fhandle,"Info for view %s\n",table_name);
  fprintf(fhandle,"---------------------------------------------------------------\n");
  while (1) {
    EXEC SQL fetch pview into $c_seqno,$c_text;
    if (SQLCODE == NO_MORE_ROWS ) break ;
    chk_sqlerror("fetch cursor pview");
    trim(c_text);
    fprintf(fhandle,"%s\n",c_text);
  }
  fprintf(fhandle,"---------------------------------------------------------------\n");
  EXEC SQL close pview ;
  chk_sqlerror("close cursor pview");
  EXEC SQL free  pview ;
  chk_sqlerror("free  cursor pview");
}

void print_synonym_info() {
  EXEC SQL BEGIN DECLARE SECTION ;
    char w_servername[129] ;
    char w_dbname[129] ;
    char w_owner[129] ;
    char w_tabname[129] ;
    char b_tabname[129] ;
  EXEC SQL END   DECLARE SECTION ;

  EXEC SQL declare getsyninfo cursor for
  select n.servername,n.dbname,n.owner,n.tabname,
  s.tabname from 'informix'.syssyntable n , outer 'informix'.systables s
  where n.btabid = s.tabid 
  and n.tabid = :tableid ;
  chk_sqlerror("declare getsyninfo");
  EXEC SQL open getsyninfo ;
  chk_sqlerror("open getsyninfo");
  EXEC SQL fetch getsyninfo into $w_servername,$w_dbname,
		 $w_owner,$w_tabname,$b_tabname ;
  chk_sqlerror("fetch getsyninfo");
  trim(w_servername);trim(w_dbname);trim(w_owner);
  trim(w_tabname);trim(b_tabname);
  EXEC SQL close getsyninfo ;
  chk_sqlerror("close getsyninfo");
  EXEC SQL free getsyninfo ;
  chk_sqlerror("free getsyninfo");
  if (strlen(b_tabname) > 0 ) {
    if (mode_ansi)
     fprintf(fhandle,"%s.%s is a synonym for the table %s\n",w_owner,table_name,b_tabname);
    else
     fprintf(fhandle,"%s is a synonym for the table %s\n",table_name,b_tabname);
  }
  else {
    if (mode_ansi) {
     fprintf(fhandle,"%s.%s is a synonym for the table %s",w_owner,table_name,w_tabname);
     fprintf(fhandle," in the database %s@%s\n",w_dbname,w_servername);
    } else {
     fprintf(fhandle,"%s is a synonym for the table %s",table_name,w_tabname);
     fprintf(fhandle," in the database %s@%s\n",w_dbname,w_servername);
    }
  }
}

void print_usage(int exitval) {
fprintf(fhandle,"usage: %s -d -t|T [-S] [-h][-v][-m][-i][-D]\n",exe_name);
fprintf(fhandle,"   -d  name of the database\n");
fprintf(fhandle,"       use database_name@server_name to connect to remote server\n");
fprintf(fhandle,"       create a password file and set env variable INFOTPASS\n");
fprintf(fhandle,"       to point to this file.\n");
fprintf(fhandle,"   -t  name of the table\n");
fprintf(fhandle,"       use owner.table for owner specific table\n");
fprintf(fhandle,"   -T  for all tables\n");
fprintf(fhandle,"   -S  for all tables including system tables\n");
fprintf(fhandle,"   -i  index information only\n");
fprintf(fhandle,"   -D  to run in debug mode option\n");
fprintf(fhandle,"   -v  version of this tool\n");
fprintf(fhandle,"   -h  help screen \n");
exit(exitval);
}

void populate_tableid() {
  int i = 0 ;
  $ char tabn[129] ;
  $ int  tabi;
  $ char tabo[129];
  $ char tabtype[2];
  $ char   tmpsqlstring[250];
  int wtabid ;
  int worder ;
  char t1[500], t2[500];

  if (alltable == 1 ) 
  {
    wtabid = 99 ;
    worder = 1 ;
  }
  else
  {
    wtabid = -1 ;
    worder = 2 ;
  }

  if ( strlen(table_name) == 0 ) {
    sprintf(tmpsqlstring,
	    "select tabname,tabid,owner,tabtype from 'informix'.systables  "
	    "where tabid > %d order by %d",
	    wtabid,
	    worder );
  }
  else {
    sprintf(tmpsqlstring,
	    "select tabname,tabid,owner,tabtype from 'informix'.systables  "
	    "where tabname = '%s' ",
	    table_name); ;
  }
  $ prepare p_getalltabnames from $tmpsqlstring ;
  chk_sqlerror("prepare p_getalltabnames");
  $ declare c_getalltabnames cursor for p_getalltabnames ;
  chk_sqlerror("declare c_getalltabnames");
  $ open c_getalltabnames ;
  chk_sqlerror("open c_getalltabnames");
  while (1) {
    $ fetch c_getalltabnames into $tabn,$tabi,$tabo,$tabtype;
    if (SQLCODE == NO_MORE_ROWS) break ;
    chk_sqlerror("fetch c_getalltabnames");
    trim(tabn);
    trim(tabo);
    trim(tabtype);
    if ( alltable > 0 ) {
      ti[i].tabid = tabi ;
      strcpy(ti[i].tabowner,tabo);
      strcpy(ti[i].tabname,tabn);
      strcpy(ti[i].tabtype,tabtype);
      i++;
    }
    else {
      if ( strcmp(tabn,table_name) == 0 ) {
        if (strlen(table_owner) > 0 ) {
	  sprintf(t1,"%s.%s",table_owner,table_name);
	  sprintf(t2,"%s.%s",tabo,tabn);
	  if ( strcmp(t1,t2) != 0 ) continue ;
	}
        ti[i].tabid = tabi ;
        strcpy(ti[i].tabowner,tabo);
        strcpy(ti[i].tabname,tabn);
        strcpy(ti[i].tabtype,tabtype);
        i++;
       }
    }
    if (i == MAXTABLES) break ;
  }
  $ close c_getalltabnames ;
  chk_sqlerror("close c_getalltabnames");
  $ free c_getalltabnames ;
  chk_sqlerror("free c_getalltabnames");
  $ free p_getalltabnames ;
  chk_sqlerror("free p_getalltabnames");
  ti[i].tabid = -1;
}


void read_password_file() {
  char *inftp,*q,*p ;
  FILE *PASSWDFILE ;
  char line[1024];
  char dbsn[300] ;
  char command[300];

  inftp = getenv("INFOTPASS");
  if (inftp == NULL )
    return ;
  PASSWDFILE = fopen(inftp,"r");
  if (PASSWDFILE == NULL ) return ;
  while (fgets(line,sizeof(line),PASSWDFILE) != NULL ) {
    q = line ;
    p = strchr(q,'|');
    if ( p == NULL ) continue ;
    *p = NULLCHAR ;
    strcpy(dbsn,q);
    if ( strcmp(dbsn,database_name) == 0 ) {
      q = p + 1;
      p = strchr(q,'|');
      if ( p == NULL ) continue ;
      *p = NULLCHAR ;
      strcpy(user_name,q);
      q = p + 1;
      strcpy(password,q);
      break ;
    }
  }
  fclose(PASSWDFILE);
}

int is_part_of_pky(char *ids) {
  $ int kount ;
  sprintf(sqlstring,
	  "select count(*) from 'informix'.sysconstraints  "
	  "where tabid = %d and idxname = '%s' and constrtype = 'P'",
	  tableid,
	  ids);
  $prepare isPky from $sqlstring ;
  chk_sqlerror("prepare isPky");
  $ declare CisPky cursor for isPky ;
  chk_sqlerror("declare cursor isPky");
  $ open CisPky ;
  chk_sqlerror("open CisPky");
  $ fetch CisPky into $kount ;
  chk_sqlerror("fetch CisPky");
  $ close CisPky ;
  chk_sqlerror("close CisPky");
  $ free CisPky ;
  chk_sqlerror("free CisPky");
  $ free isPky ;
  chk_sqlerror("free isPky");
  return (kount);
}

int is_part_of_fky(char *ids) {
  $ int kount ;
  sprintf(sqlstring,
	  "select count(*) from 'informix'.sysconstraints  "
	  "where tabid = %d and idxname = '%s' and constrtype = 'R'",
	  tableid,
	  ids);
  $prepare isFky from $sqlstring ;
  chk_sqlerror("prepare isFky");
  $ declare CisFky cursor for isFky ;
  chk_sqlerror("declare cursor isFky");
  $ open CisFky ;
  chk_sqlerror("open CisFky");
  $ fetch CisFky into $kount ;
  chk_sqlerror("fetch CisFky");
  $ close CisFky ;
  chk_sqlerror("close CisFky");
  $ free CisFky ;
  chk_sqlerror("free CisFky");
  $ free isFky ;
  chk_sqlerror("free isFky");
  return (kount);
}


/* this function will print udt index description */
void  get_udt_idx_desc()
{
  $ char c_indexkeys[1025] ;
  $ int c_keytype ;
  $ int c_tabid ;
  $ char c_idxname[129] ;

  $ declare cgetudtidx cursor for
    select s.indexkeys,t.keytype,t.tabid,t.idxname
    from   'informix'.sysindices s, tmp_idxinfo t
    where s.idxname = t.idxname
    and   t.colno = -99 ;
  chk_sqlerror("declare cgetudtidx");

  $ open cgetudtidx ;
  chk_sqlerror("open cgetudtidx");
  while (1)
  {
    $ fetch cgetudtidx into :c_indexkeys,:c_keytype,:c_tabid,:c_idxname;
    if (SQLCODE == NO_MORE_ROWS) break ;
    chk_sqlerror("fetch cgetudtidx");
    trim(c_indexkeys);
    trim(c_idxname);
    process_udt_index(c_indexkeys,c_keytype,c_tabid,c_idxname);
  }
  $ close cgetudtidx ;
  chk_sqlerror("close cgetudtidx");
  $ free cgetudtidx ;
  chk_sqlerror("free cgetudtidx");

  $ delete from tmp_idxinfo where colno = -99 ;
  if (SQLCODE != NO_ROWS_FOUND) chk_sqlerror("delete from tmp_idxinfo");
}

void process_udt_index(char *p_indexkeys,int p_keytype,int p_tabid,char *p_idxname)
{
  char c_indexkeys[1025] ;
  $ char c_idxdesc[1025] ;
  $ int c_colno ;
  $ int c_keytype ;
  $ int c_tabid ;
  $ char c_idxname[129];
  $ char c_procname[129];
  $ char c_colname[129];
  $ int c_procid ;
  int asc_desc,i,w_procstart,w_procend,w_colstart,w_colend ;
  char tmp_c[200] ;
  char *p;

  c_tabid = p_tabid ;
  c_keytype = p_keytype ;
  strcpy(c_idxname,p_idxname);

  strcpy(c_indexkeys,p_indexkeys);
  c_idxdesc[0] = NULLCHAR ;
  /* look at this to understand the logic
          [<174>(1) [1]]
          [<174>(1) [1], <174>(2) [1]]
          [<175>(-1, 3) [1]]
  */
  for ( i = 0 ; c_indexkeys[i] != NULLCHAR ; i++)
  {
    if ( c_indexkeys[i] == '<' ) {
      w_procstart = i+1 ;
      continue ;
    }
    if ( c_indexkeys[i] == '>' ) {
      w_procend = i ;
      c_indexkeys[i] = NULLCHAR ;
      c_procid = atoi(&c_indexkeys[w_procstart]);
      c_indexkeys[i] = '>' ;
      $ select procname
        into :c_procname
        from 'informix'.sysprocedures
        where procid = :c_procid ;
        chk_sqlerror("get c_procname");
      trim(c_procname);
      continue ;
    }
    if ( c_indexkeys[i] == '(' ) {
      w_colstart = i+1 ;
      continue ;
    }
    if (
	( c_indexkeys[i] == ')' )
		 || 
	(
	  (c_indexkeys[i] == ',') && (c_indexkeys[i-1] != ']')
	)
       )
    {
      w_colend = i ;
      c_indexkeys[i] = NULLCHAR ;
      c_colno = atoi(&c_indexkeys[w_colstart]);
      sprintf(sqlstring,
	      "insert into tmp_idxinfo values  "
	      "('%s',%d,%d,%d,0,'A','Y')",
	      c_idxname,
	      c_tabid,
	      c_keytype,
	      c_colno);
      run_sql(ERROR_CHECK);
      chk_sqlerror("insert into tmp_idxinfo");
      asc_desc = 0 ;
      if (c_colno < 0 )
      {
	c_colno = -1 * c_colno ;
	asc_desc = 1 ;
      }

      $ select colname
	into :c_colname
	from 'informix'.syscolumns
	where tabid = :c_tabid 
	and colno = :c_colno ;
        chk_sqlerror("get c_colno");
      trim(c_colname);
      sprintf(tmp_c,"<%s> (%s)",c_procname,c_colname);
      if ( asc_desc)
	strcat(tmp_c," DESC");
      strcat(tmp_c,",");
      strcat(c_idxdesc,tmp_c);
      w_colstart = i+1 ;
      continue ;
    }
  }
  strcat(c_idxdesc,"|") ;
  sprintf(sqlstring,"insert into tmp_idxdesc values(%d,'%s','%s')",
  c_keytype,c_idxname,c_idxdesc);
  run_sql(ERROR_CHECK);
  chk_sqlerror("insert into tmp_idxdesc");
}

void  get_full_index_desc()
{
   $ char c_msg[1024] ;
   $ char c_idxfulldesc[1000] ;
   $ char c_idxname[129] ;
   $ int  c_colorder ;
   $ int  c_colno ;
   $ int  c_keytype ;
   $ char c_asc_desc[2] ;
   $ char c_colname[129] ;
   $ char c_tabname[129] ;
   $ char c_owner[129] ;

   $ declare cgetunqidxname cursor for
	 select unique idxname,keytype
	 from tmp_idxinfo 
	 where udt = 'N' ;
     chk_sqlerror("declare cgetunqidxname");
   $ open cgetunqidxname ;
   chk_sqlerror("open cgetunqidxname");
   while (1)
   {
     $ fetch cgetunqidxname into :c_idxname,:c_keytype ;
     if (SQLCODE == NO_MORE_ROWS) break ;
     chk_sqlerror("fetch cgetunqidxname");
     trim(c_idxname);
     c_idxfulldesc[0] = NULLCHAR ;

     $ declare cgetfullidxdesc cursor for
       select ti.colorder,ti.colno,ti.asc_desc,tt.colname,
	      s.tabname,s.owner
       from   tmp_idxinfo ti, tmp_tableinfo tt, 'informix'.systables s
       where  tt.colno = ti.colno
       and    ti.tabid = s.tabid
       and    ti.idxname = :c_idxname
       and    ti.keytype = :c_keytype
       order by 1,2 ;
     chk_sqlerror("declare cgetfullidxdesc cursor");
     $ open cgetfullidxdesc ;
     chk_sqlerror("open cgetfullidxdesc cursor");
     while(1)
     {
       $ fetch cgetfullidxdesc into
	     :c_colorder,:c_colno,:c_asc_desc,:c_colname,
	     :c_tabname,:c_owner ;
       if (SQLCODE == NO_MORE_ROWS) break ;
       chk_sqlerror("fetch cgetfullidxdesc cursor");
       trim(c_colname);
       trim(c_tabname);
       trim(c_owner);
       strcat(c_idxfulldesc,c_colname);
       if ( c_asc_desc[0] == 'D') strcat(c_idxfulldesc," DESC") ;
       strcat(c_idxfulldesc,",");
     }
     $ close cgetfullidxdesc ;
     chk_sqlerror("close cgetfullidxdesc cursor");
     $ free cgetfullidxdesc ;
     chk_sqlerror("free cgetfullidxdesc cursor");
     if ( c_keytype == FOREIGN_KEY )
     {
       strcat(c_idxfulldesc," refers ");
       if ( mode_ansi)
       {
	 strcat(c_idxfulldesc,c_owner);
	 strcat(c_idxfulldesc,".");
       }
       strcat(c_idxfulldesc,c_tabname);
     }
     strcat(c_idxfulldesc,"|");
     sprintf(sqlstring,"insert into tmp_idxdesc values(%d,'%s','%s')",
     c_keytype,c_idxname,c_idxfulldesc);
     run_sql(ERROR_CHECK);
     chk_sqlerror("insert into tmp_idxdesc");
   }
   $ close cgetunqidxname ;
   chk_sqlerror("close cgetunqidxname");
   $ free cgetunqidxname ;
   chk_sqlerror("free cgetunqidxname");

   $declare cfinalidxupdate cursor for
     select idxtype,idxdesc,idxname
     from   tmp_idxdesc ;
   chk_sqlerror("declare cfinalidxupdate");
   $ open cfinalidxupdate ;
   chk_sqlerror("open cfinalidxupdate");
   while (1)
   {
     $ fetch cfinalidxupdate into :c_keytype,:c_idxfulldesc,:c_idxname;
     if (SQLCODE == NO_MORE_ROWS) break ;
     chk_sqlerror("fetch cfinalidxupdate");
     trim(c_idxfulldesc);
     trim(c_idxname);
     if (c_keytype == PRIMARY_KEY )   sprintf(c_msg,"Primary key  : %s",c_idxfulldesc);
     if (c_keytype == FOREIGN_KEY )   sprintf(c_msg,"Foreign key  : %s",c_idxfulldesc);
     if (c_keytype == UNIQUE_INDEX )  sprintf(c_msg,"Unique index : %s",c_idxfulldesc);
     if (c_keytype == INDEX )         sprintf(c_msg,"Index        : %s",c_idxfulldesc);
     if (c_keytype == CLUSTER_INDEX ) sprintf(c_msg,"Cluster index: %s",c_idxfulldesc);
     sprintf(sqlstring,
	     "update tmp_idxdesc  "
	     "set idxdesc = '%s'		      "
	     "where idxname = '%s'					 "
	     "and idxtype = %d",
	     c_msg,
	     c_idxname,
	     c_keytype); ;
     run_sql(ERROR_CHECK);
   }
   $ close cfinalidxupdate ;
   chk_sqlerror("close cfinalidxupdate");
   $ free cfinalidxupdate ;
   chk_sqlerror("free cfinalidxupdate");
} 
