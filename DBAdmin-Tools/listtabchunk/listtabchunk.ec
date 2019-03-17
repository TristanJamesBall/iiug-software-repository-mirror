#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
$include sqltypes.h ;
#define ERROR -1  
#define SUCCESS 0 
#define SQLCODE sqlca.sqlcode
#define ISAMCODE sqlca.sqlerrd[1]
#define SERIALVALUE sqlca.sqlerrd[1]
#define SQLERRORSTRING sqlca.sqlerrm
#define NO_MORE_ROWS 100
#define NULLCHAR '\0' 
#define NEWLINE '\n'
#define SPACE ' ' 
#define PIPE '|'

void usage();
void chk_sql(const char *);
void trim(char *);
void runsql(char *);
void process_info_first_phase();
void process_info_second_phase();
void print_report();
void read_arguments(int,char**);
void putline(int ,const char *);
void clearline() ;
void printline() ;
void show_dash();
void show_underline(char *, char);
void show_line();
void print_summary(int,int);
void split_line(char *,char *,int *,char *,char *,char *,char *,char *,int *);


$ struct GLOBALVAR
{
  char prog_name[260] ;
  char unl_file_name[260] ;
  char unl_file_name2[260] ;
  char line[201] ;
  char sysmaster[600] ;
  char headerline[300];
} glbvar ;

$ struct PARAMETER
{
   char server_name[129] ;
   char chunk_path[257] ;
   long  chunk_offset ;
   int all_chunks ;
   int show_summary_only ;
   int show_systables ;
   int table_only;
   int index_only ;
   char dbspace[130] ;
} parameter ;

$ struct DSPINFO_S {
     char fname[260];
     int offset ;
     char dbspacename[130] ;
     char dbsname[130] ;
     char tabname[150] ;
     char tabtype[3] ;
     char owner[33] ;
     int  extsize ;
} w_dspinfo ;

main(int argc,char *argv[]) {
  strcpy(glbvar.prog_name,argv[0]);
  read_arguments(argc,argv);
  printf("%s\n",glbvar.headerline);
  show_underline(glbvar.headerline,'_');
  process_info_first_phase();
  process_info_second_phase();
  print_report();
  unlink(glbvar.unl_file_name);
  unlink(glbvar.unl_file_name2);
  exit(SUCCESS);
}

/* parse command line arguments and populate PARAMETER structure accordingly */
void read_arguments(int argc, char *argv[])
{
	int c,t;
	int errflg=0;
	char *ifmxsrv ;
	int w = getpid();
	$ datetime year to second ot ;
	char curtime[30] ;

	sprintf(glbvar.unl_file_name,"/tmp/%d.unl",w);
	sprintf(glbvar.unl_file_name2,"/tmp/%d.unl2",w);
	parameter.server_name[0] = NULLCHAR;
	parameter.chunk_path[0] = NULLCHAR ;
	parameter.chunk_offset = -1  ;
	parameter.all_chunks = 0 ;
	parameter.show_systables = 0 ;
	parameter.show_summary_only = 0 ;
	parameter.table_only = 0 ;
	parameter.index_only = 0 ;
	parameter.dbspace[0] = NULLCHAR ;
	dtcurrent(&ot);
	dttoasc(&ot,curtime);
	ifmxsrv = (char *) getenv("INFORMIXSERVER");
	strcpy(parameter.server_name,ifmxsrv);

	while ((c = getopt(argc,argv,"hStimao:s:d:c:?")) != -1 ) {
	  switch(c) {
		case 'h': usage() ;   
		          exit(SUCCESS);
		case 'S': parameter.show_systables = 1 ;
			  break ;
		case 'i': parameter.index_only = 1 ;
			  break ;
		case 't': parameter.table_only = 1 ;
			  break ;
		case 'd': strcpy(parameter.dbspace,optarg);
			  break ;
		case 'm': parameter.show_summary_only = 1 ;
			  break ;
		case 's': strcpy(parameter.server_name,optarg);
		          break;
		case 'c': strcpy(parameter.chunk_path,optarg);
		          break;
		case 'o': parameter.chunk_offset = atoi(optarg);
			  break ;
		case 'a': parameter.all_chunks = 1;
			  break ;
		case '?': usage();
			  exit(ERROR);
		
	  }
	}
	if ( ( parameter.all_chunks ) && ( strlen(parameter.chunk_path) > 0 ) )
	{
	   printf("Error: Can not specify -a and -c together\n");
	   usage();
	   exit(ERROR);
	}
	if ( strlen(parameter.server_name) == 0 ) {
	  usage();
	  exit(ERROR);
	}
	if  (( ! parameter.all_chunks ) && ( strlen(parameter.chunk_path) == 0 )) {
	  if ( strlen(parameter.dbspace) == 0 ) {
	     usage();
	     exit(ERROR);
	  }
	}
	if (( parameter.all_chunks == 1 ) && (strlen(parameter.dbspace) > 0 ))
	{
	   printf("Error: Can not specify -a and -d together\n");
	   usage();
	   exit(ERROR);
	}
	if ( ( strlen(parameter.dbspace) > 0 ) && ( strlen(parameter.chunk_path) > 0 ) )
	{
	   printf("Error: Can not specify -d and -c together\n");
	   usage();
	   exit(ERROR);
	}
	sprintf(glbvar.headerline,"Date: %s               listtabchunk for server %s",
		curtime,parameter.server_name);

	if ( strlen(parameter.dbspace) > 0 )
	{
            parameter.all_chunks = 1;
	}
}

/* check for SQL error. Called after every SQL statment */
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

/* trim trailining blanks */
void trim(char *string)
{
  int i;
  int j = strlen(string) ;

  for (i=j-1;i>=0;i--) {
   if (string[i] != ' ' ) break ;
  }
  string[i+1] = NULLCHAR ;
}

/* run a SQL statement */
void runsql(char *paramstring)
{
  EXEC SQL BEGIN DECLARE SECTION ;
    char runsql[5000];
  EXEC SQL END DECLARE SECTION ;
  strcpy(runsql,paramstring);
  EXEC SQL execute immediate $runsql ;
  chk_sql(runsql);
}

/* print the usage of the tool */
void usage() {
 printf("usage: %s [-s server] -c chunk_path|[-a]|[-d dbspace][-o offset][-S][-m][-t][-i]\n",
	glbvar.prog_name);
 printf("       -s server_name. If not specified, then INFORMIXSERVER will be used\n");
 printf("        Remote server can be specified, provided trust relationship exists\n");
 printf("        between the client and the server.\n");
 printf("       -c chunk_path\n");
 printf("       -o chunk offset. If not specified, then all offsets for that chunk\n");
 printf("          will be printed\n");
 printf("       -a for all chunks\n");
 printf("       -d for all chunks of a dbspace\n");
 printf("       -m print summary report only\n");
 printf("       -S print database system tables also in the report\n");
 printf("          **warning**: this option will increase the report size considerably\n");
 printf("       -t restrict the report to only tables\n");
 printf("       -i restrict the report to only indexes\n");
 printf(" ---------------------------------------------------------------------\n");
 printf(" Output of the tool is restricted to\n");
 printf("   * database name first 18 characters. Name longer than 18 characters\n");
 printf("   will be truncated with $ sign at the end of database name\n");
 printf("   * owner name plus table/index name restricted to 45 characters. Name longer\n");
 printf("   than 45 characters will be truncated with $ sign at the end of the table\n");
 printf("   or index name\n");
 printf(" ---------------------------------------------------------------------\n");
 printf("version 2.1 date 08-Oct-2003 Ravi Krishna srkrishna@yahoo.com\n");
 exit(ERROR);
}

/* the processing first phase. during this phase the tool collects
   information about the chunk and the various tables/index which
   resides there. The information collected is written to a temp
   file */
void process_info_first_phase() 
{
   FILE *UNL_FILE ;
   int i ;
   $ char w_sql[2000] ;
   $ int w_count ;


   sprintf(glbvar.sysmaster,"sysmaster@%s",parameter.server_name);
   $ database :glbvar.sysmaster ;
   chk_sql("open database sysmaster");

   $ select name from 'informix'.sysdatabases 
     where name not in ('sysmaster','sysutils')
     into temp tmp_z2 with no log ;
   chk_sql("create temp table tmp_z2");

   strcpy(w_sql,"select c.offset, c.chknum,c.chksize,(c.chknum*1048576) chkstart,\
		  ((c.chknum*1048576)+chksize-1) chkend, d.name dbspacename, c.fname \
                  from 'informix'.syschunks c, 'informix'.sysdbspaces d \
		  where c.dbsnum = d.dbsnum \
		  into temp tmp_x with no log ");
   runsql(w_sql);

   /* if the report is run for only one dbspace, delete all other dbspace
      info
   */
   if ( strlen(parameter.dbspace) > 0 )
   {
      sprintf(w_sql,"delete from tmp_x where dbspacename <> '%s'",
	     parameter.dbspace);
      runsql(w_sql);
   }

   if (strlen(parameter.chunk_path) > 0 )
   {
     $ delete from tmp_x where fname <> :parameter.chunk_path ;
     chk_sql("delete from tmp_x fname");
   }

   if ( parameter.chunk_offset >= 0 )
   {
     $ delete from tmp_x where offset <> :parameter.chunk_offset ;
     chk_sql("delete from tmp_x offset");
   }

   $declare chkchunk cursor for select count(*) from tmp_x ;
   chk_sql("declare chkchunk");
   $ open chkchunk;
   chk_sql("open chkchunk");
   $ fetch chkchunk into :w_count ;
   chk_sql("fetch chkchunk");
   $ close chkchunk;
   chk_sql("close chkchunk");
   $ free chkchunk;
   chk_sql("free chkchunk");
   if ( w_count == 0 ) 
   {
        printf("Error: No such chunk %s",parameter.chunk_path);
	if ( parameter.chunk_offset >= 0 ) 
	{
 	  printf(" for the given offset %d",parameter.chunk_offset);
	}
	printf("\n");
        exit(ERROR);
   }

   $ select x.chknum,x.chksize,b.dbsname,b.tabname,pe_phys, 
     pe_extnum extnum, pe_size ext_size ,x.dbspacename, x.fname, x.offset,b.owner
     from 'informix'.sysptnext a, 'informix'.systabnames b, tmp_x x 
     where a.pe_partnum = b.partnum 
     and pe_phys >= x.chkstart 
     and pe_phys <= x.chkend
     into temp tmp_y with no log;
   chk_sql("create temp table tmp_y");

   $ select tabname from 'informix'.systables where tabid <=99 into temp tmp_z with no log ;
   chk_sql("create temp table tmp_z");
   if ( parameter.show_systables)
   {
      $ delete from tmp_z ;
      chk_sql("delete from tmp_z");
   }
   $  insert into tmp_z values('_temptable');
   chk_sql("insert into temp table tmp_z");

   $ delete from tmp_y where dbsname not in (select name from tmp_z2);
   chk_sql("delete from tmp_y where not in tmp_z2");

   $ select fname,offset,dbspacename,dbsname,tabname,owner,sum(ext_size) extsize
     from tmp_y
     where tabname not in
     (select tabname from tmp_z) 
     and tabname <> 'TBLSpace' 
     group by 1,2,3,4,5,6
     into temp tmp_yyy with no log ;
   chk_sql("select into tmp_yyy");

   $ declare dspinfo cursor for
     select *
     from tmp_yyy order by dbsname ;
   chk_sql("declare dspinfo cursor");
   $ open dspinfo ;
   chk_sql("open dspinfo cursor");

   UNL_FILE = fopen(glbvar.unl_file_name,"w");
   if (UNL_FILE == NULL )
   {
      printf("Error: Can not open tmp file %s\n",glbvar.unl_file_name);
      exit(ERROR);
   }
   while(1)
   {
     $ fetch dspinfo into :w_dspinfo.fname,:w_dspinfo.offset,:w_dspinfo.dbspacename,
			  :w_dspinfo.dbsname,:w_dspinfo.tabname,
			  :w_dspinfo.owner,:w_dspinfo.extsize;
     if (SQLCODE == NO_MORE_ROWS) break ;
     chk_sql("fetch dspinfo cursor");
     trim(w_dspinfo.fname);
     trim(w_dspinfo.dbspacename);
     trim(w_dspinfo.dbsname);
     trim(w_dspinfo.tabname);
     trim(w_dspinfo.owner);
     fprintf(UNL_FILE,"%s|%d|%s|%s|%s|X|%s|%d|\n",
					  w_dspinfo.fname,w_dspinfo.offset,
					  w_dspinfo.dbspacename,
				          w_dspinfo.dbsname,
					  w_dspinfo.tabname,
					  w_dspinfo.owner,
					  w_dspinfo.extsize);
   }
   $ close dspinfo ;
   chk_sql("close dspinfo cursor");
   $ free dspinfo ;
   chk_sql("free dspinfo cursor");
   fclose(UNL_FILE);
   $ drop table tmp_x;
   $ drop table tmp_y;
   $ drop table tmp_yyy;
   $ drop table tmp_z;
   $ drop table tmp_z2;
   $ close database ;
   chk_sql("close database 1");
}

/* this is the second phase. during this phase the tool reads the chunk information
   from the temp file and does a lookup on the user database to determine whether
   it is a table or index. Created a new temp file with updated information. Also
   if the tool is invoked to display only table or index information, then
   unwanted table/index is eliminated in the second temp file.
   Finally it loads the contents of the second temp file into a temp table
   in sysmaster.
   */
void process_info_second_phase()
{
   int    print_count = 0 ;
   $ char w_sql[1000] ;
   $ char w_type[10] ;
   $ char w_database[600] ;
   $ char y_database[600] ;
   $ char w_tab[150] ;
   char w_line[1000] ;
   FILE *READ_UNL_FILE,*WRITE_UNL_FILE,*RPT_FILE;

   /* when the temp file is created during the first phase, it is sorted in
      the order of database. Now when it reads the temp file here, it reads
      in sorted order and hence does a lookup on the database only once
      per database, thus reducing database close and open considerably */
   strcpy(y_database,"...");
   READ_UNL_FILE = fopen(glbvar.unl_file_name,"r");
   if ( READ_UNL_FILE == NULL )
   {
      printf("Error: Can not read unload file %s\n",glbvar.unl_file_name);
      exit(ERROR);
   }
   WRITE_UNL_FILE = fopen(glbvar.unl_file_name2,"w");
   if ( WRITE_UNL_FILE == NULL )
   {
      printf("Error: Can not create unload file %s\n",glbvar.unl_file_name2);
      exit(ERROR);
   }

   while ( fgets(w_line,sizeof(w_line),READ_UNL_FILE) != NULL )
   {
      print_count++;
      split_line(w_line,w_dspinfo.fname,&w_dspinfo.offset,
			w_dspinfo.dbspacename,w_dspinfo.dbsname,
			w_dspinfo.tabname,w_dspinfo.tabtype,
			w_dspinfo.owner,&w_dspinfo.extsize);
      sprintf(w_database,"%s@%s",w_dspinfo.dbsname,parameter.server_name);
      /* compared whether the current database is same as last database
	 if not, then it is a new database */
      if (strcmp(y_database,w_database) != 0 ) 
      {
	 if ( strcmp(y_database,"...") != 0 )
	 {
           $ close database ;
           chk_sql("close database 2");
	 }
         $ database :w_database ;
         chk_sql("open database");
	 strcpy(y_database,w_database);
      }
      strcpy(w_tab,w_dspinfo.tabname);
      $declare findtab cursor for
	select 'T' from 'informix'.systables where tabname  = :w_tab 
			   UNION
	select 'I' from 'informix'.sysindexes where idxname = :w_tab ;
      chk_sql("declare findtab cursor");
      $ open findtab ;
      chk_sql("open findtab cursor");
      $ fetch findtab into :w_type ;
      if (SQLCODE == NO_MORE_ROWS) strcpy(w_type,"***");
      $ close findtab ;
      chk_sql("close findtab cursor");
      $ free findtab ;
      chk_sql("free findtab cursor");
      trim(w_type);
      if ( strcmp(w_type,"***") != 0 )
      {
	 if (( parameter.table_only ) && ( w_type[0] == 'I'))
	 {
	   continue ;
	 }
	 if (( parameter.index_only ) && ( w_type[0] == 'T'))
	 {
	   continue ;
	 }
         fprintf(WRITE_UNL_FILE,"%s|%d|%s|%s|%s|%c|%s|%d|\n",w_dspinfo.fname,w_dspinfo.offset,
				       w_dspinfo.dbspacename,w_dspinfo.dbsname,
				       w_dspinfo.tabname,w_type[0],
				       w_dspinfo.owner,w_dspinfo.extsize);
      }
   }
   if ( print_count == 0 )
   {
      printf("   No tables/index to report \n");
   }
   $ close database ; /* don't perform error check here */
   fclose(READ_UNL_FILE);
   fclose(WRITE_UNL_FILE);

   $ database :glbvar.sysmaster ;
   chk_sql("reopen database sysmaster");
   $ create temp table tmp_rpt_table
   ( fname varchar(255),
     offset int ,
     dbspacename varchar(128),
     dbsname varchar(128),
     tabname varchar(145),
     tabtype char(1),
     owner varchar(32),
     extsize int
   ) with no log ;
   chk_sql("create temp table tmp_rpt_table");

   RPT_FILE = fopen(glbvar.unl_file_name2,"r");
   if ( RPT_FILE == NULL) 
   {
     printf("Error: Can not read report file %s\n",glbvar.unl_file_name2);
     exit(ERROR);
   }
   while(fgets(w_line,sizeof(w_line),RPT_FILE) != NULL )
   {
      split_line(w_line,w_dspinfo.fname,&w_dspinfo.offset,w_dspinfo.dbspacename,
                 w_dspinfo.dbsname,w_dspinfo.tabname,w_dspinfo.tabtype,
		 w_dspinfo.owner,&w_dspinfo.extsize);
      sprintf(w_sql,"insert into tmp_rpt_table values('%s','%d','%s','%s','%s','%s','%s','%d')",
      w_dspinfo.fname,w_dspinfo.offset,w_dspinfo.dbspacename,
      w_dspinfo.dbsname,w_dspinfo.tabname,w_dspinfo.tabtype,
      w_dspinfo.owner,w_dspinfo.extsize);
      runsql(w_sql);
   }
   fclose(RPT_FILE);
}

/* selects from the temp table and prints the report accordingdly.*/
void print_report()
{
  int i = 0 ;
  int w_tottab,w_totidx;
  char dsp_table[200] ;
  char w_header[50] ;
  $ char y_chunkname[260];
  $ long y_offset ;

  strcpy(w_header,"TABLE / INDEX");
  if ( parameter.table_only)
  {
    strcpy(w_header,"TABLE");
  }
  if ( parameter.index_only)
  {
    strcpy(w_header,"INDEX");
  }
  strcpy(y_chunkname,"...");
  y_offset = -99 ;

  $ declare print_report cursor for
    select * from tmp_rpt_table order by fname,offset,dbsname,tabtype,tabname;
  chk_sql("declare print_report");
  $ open print_report;
  chk_sql("open print_report");
  w_tottab = w_totidx = 0 ;
  while (1) 
  {
     i++;
     $ fetch print_report into :w_dspinfo.fname,:w_dspinfo.offset,
			       :w_dspinfo.dbspacename,:w_dspinfo.dbsname,
			       :w_dspinfo.tabname,:w_dspinfo.tabtype,
			       :w_dspinfo.owner,:w_dspinfo.extsize ;
     if (SQLCODE == NO_MORE_ROWS) break ;
     chk_sql("fetch print_report cursor");
     trim(w_dspinfo.fname);
     trim(w_dspinfo.dbspacename);
     trim(w_dspinfo.dbsname);
     trim(w_dspinfo.tabname);
     trim(w_dspinfo.tabtype);
     trim(w_dspinfo.owner);
     if (
	   ( strcmp(y_chunkname,w_dspinfo.fname) != 0 )
			    ||
	   ( (strcmp(y_chunkname,w_dspinfo.fname) == 0 )
	      && ( y_offset != w_dspinfo.offset))
	)
     {
	if ( i > 1 ) {
	  print_summary(w_tottab,w_totidx);
	  show_dash();
	  w_tottab = w_totidx = 0 ;
	}
        printf("Chunk               : %s\n",w_dspinfo.fname);
	printf("Offset              : %d\n",w_dspinfo.offset);
	printf("Assigned to dbspace : %s\n",w_dspinfo.dbspacename);
	if ( ! parameter.show_summary_only )
	{
	  show_line();
	  putline(0,"|");
          putline(1,"DATABASE");
	  putline(20,"|");
          putline(21,w_header);
	  putline(67,"|");
	  putline(68,"Size(Pg)");
	  putline(79,"|");
          printline();
	  show_line();
	}
     }
     if ( strlen(w_dspinfo.dbsname) > 18 ) 
     {
       w_dspinfo.dbsname[18] = '$' ;
       w_dspinfo.dbsname[19] = NULLCHAR ;
     }
     dsp_table[0] = NULLCHAR ;
     if (( parameter.table_only == 0) && ( parameter.index_only == 0 ) )
     {
       strcat(dsp_table,w_dspinfo.tabtype);
       strcat(dsp_table,":");
     }
     strcat(dsp_table,w_dspinfo.owner);
     strcat(dsp_table,".");
     strcat(dsp_table,w_dspinfo.tabname);
     if ( strlen(dsp_table) > 45 ) 
     {
       w_dspinfo.tabname[45] = '$' ;
       w_dspinfo.tabname[46] = NULLCHAR ;
     }
     if ( ! parameter.show_summary_only )
     {
       char w_extsize[20] ;
       putline(0,"|");
       putline(1,w_dspinfo.dbsname);
       putline(20,"|");
       putline(21,dsp_table);
       putline(67,"|");
       sprintf(w_extsize,"%11d",w_dspinfo.extsize);
       putline(68,w_extsize);
       putline(79,"|");
       printline();
     }
     strcpy(y_chunkname,w_dspinfo.fname);
     y_offset = w_dspinfo.offset ;
     if ( w_dspinfo.tabtype[0] == 'T' )
     {
       w_tottab++;
     }
     if ( w_dspinfo.tabtype[0] == 'I' )
     {
       w_totidx++;
     }
   }
   $ close print_report ;
   chk_sql("close print_report");
   $ free print_report ;
   chk_sql("free print_report");
   /* for the summary of the last chunk of the report */
   if ( i > 1 ) {
     print_summary(w_tottab,w_totidx);
     show_dash();
   }
   printf("\n\n");
}

/* this function clears out the line which is displayed on the screen */
void clearline()
{
  int i;
  for (i=0;i<79;i++)
  {
    glbvar.line[i] = SPACE ;
  }
  glbvar.line[79] = NULLCHAR ;
}


/* this function stuff printed values at appropriate place on the screen line*/
void putline(int pos,const char *str)
{
  int i = 0 ;
  int j = strlen(str);

  for ( i = 0 ; i < j ; i++ )
  {
     glbvar.line[pos+i] = str[i] ;
  }
}

/* this function prints the line on the screen */
void printline()
{
  int i;
  for (i=0;i<80;i++)
  {
    if (glbvar.line[i] == NULLCHAR ) glbvar.line[i] = SPACE ;
  }
  printf("%s\n",glbvar.line);
  fflush(stdout);
  clearline();
}

/* this function splits the pipe delimited data and populates fields */
void split_line(char *line,char *fname,int *off,char *dbspace,
		char *dbs,char *tab,char *type,char *owner,int *extsize)
{
   char *p,*q;
   p = line ;
   q = strchr(p,PIPE);
   if ( q == NULL ) return ;            
   *q = NULLCHAR ;
   strcpy(fname,p);
   p = q+1;
   q = strchr(p,PIPE);
   if ( q == NULL ) return ;            
   *q = NULLCHAR ;
   *off = atoi(p);
   p = q+1;
   q = strchr(p,PIPE);
   if ( q == NULL ) return ;            
   *q = NULLCHAR ;
   strcpy(dbspace,p);
   p = q+1;
   q = strchr(p,PIPE);
   if ( q == NULL ) return ;            
   *q = NULLCHAR ;
   strcpy(dbs,p);
   p = q+1;
   if ( q == NULL ) return ;            
   q = strchr(p,PIPE);
   *q = NULLCHAR ;
   strcpy(tab,p);
   p = q+1;
   if ( q == NULL ) return ;            
   q = strchr(p,PIPE);
   *q = NULLCHAR ;
   strcpy(type,p);
   p = q+1;
   if ( q == NULL ) return ;            
   q = strchr(p,PIPE);
   *q = NULLCHAR ;
   strcpy(owner,p);
   p = q+1;
   q = strchr(p,PIPE);
   if ( q == NULL ) return ;            
   *q = NULLCHAR ;
   *extsize = atoi(p);
}

/* shows a line with dashes */
void show_dash()
{
   char line[81] ;
   int i ;
   for ( i = 0 ; i < 79;i++)
     line[i] = '=' ;
   line[79] = NULLCHAR ;
   printf("%s\n",line);
   fflush(stdout);
}

/* shows a line with - */
void show_line()
{
   char line[81] ;
   int i ;
   for ( i = 0 ; i < 79;i++)
     line[i] = '-' ;
   line[0] = '+' ;
   line[79] = '+' ;
   line[80] = NULLCHAR ;
   printf("%s\n",line);
   fflush(stdout);
}

/* print summary at the end */
void print_summary(int tot_t,int tot_i)
{
  if ( ! parameter.show_summary_only )
  {
    show_line();
  }
  if (( (parameter.table_only+parameter.index_only) == 0 ) || 
	 ( parameter.table_only ) )
  {
    printf("Summary: Number of tables: %d\n",tot_t);
  }
  if (( (parameter.table_only+parameter.index_only) == 0 ) ||
	( parameter.index_only ) )
  {
     printf("         Number of Index : %d\n",tot_i);
  }
}


void show_underline( char *line, char c)
{
  int i ;
  char w_line[200] ;
  for (i = 0 ; i < strlen(line) ; i++)
  {
    w_line[i] = c ;
  }
  w_line[i] = NULLCHAR ;
  printf("%s\n",w_line);
}
