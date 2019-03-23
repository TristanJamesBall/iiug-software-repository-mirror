/*
********************************************************************************
     PROGRAM:  db_ccx.ec 
 DESCRIPTION:  Creates an HTML Document showing cross-reference of columns to
               tables.
      AUTHOR:  Tim Schaefer, tschaefe@mindspring.com http://www.inxutil.com
               Copyright 1997 All Rights Reserved
     CREATED:  Thu May 29 1997
********************************************************************************
 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:38-04 $
      $Locker:  $
         $Log: db_ccx.ec,v $
         Revision 1.1  1997-06-01 12:22:38-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/

$ include "inx_lib.h" ;

$ include "cnvt_type.h" ;

char prg_name[61];
long line_cnt;
long sys_incl;
 int   sys_int; 
 int  page_int; 

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
  long chk_len = 0;

  char tmp_int[21];

  char sys_flag[1];

  char page_brk[1];


    sys_int = 0; 
   page_int = 0; 
   sys_incl = 0 ;

  memset(tmp_int, '\0',strlen(tmp_int));
  memset(prg_name,'\0',strlen(prg_name));

  strcpy ( prg_name,  argv[0] ) ;


/*
   printf("%s\n", argv[1] ); 
   printf("%s\n", argv[2] );
   printf("%s\n", argv[3] ); 
*/

  if ( argc == 1 )
     {
	disp_usage();
	exit(1);
     }
  else
     {
        strcpy ( db_name, argv[1] ) ;
     }

 if ( argc == 2 )
    {
    strcpy( sys_flag, argv[2] );
    chk_len = strlen( sys_flag ) ;
    if ( chk_len > 0 )
	{
        sys_int = atoi(sys_flag);
        }
    else
        {
        sys_int = 0 ;
        }
    }

 if ( argc == 3 )
    {
    strcpy( page_brk, argv[3] );
    chk_len = strlen( page_brk ) ;
    if ( chk_len > 0  )
       {
        page_int = atoi(page_brk);
       }
    else
       {
        page_int = 0 ;
       }
    }

    line_cnt=0;

    rtoday(&i_date);
    rdatestr(i_date, today_date );

    $database $db_name;

    trim_db_name();

    prt_header();

    line_cnt=4;

    display_crossref();

    prt_trailer();

    $CLOSE database;

    fprintf( stdout, "\n");   

    return(1);
}

int display_crossref()
{
    $long tabid;
    $int  colno      ;
    $char colname[25];
    $int  coltype    ;
    $int  collength  ;
    $char tabname[25];

    $char last_col[25];

    int j = 0;
    int i = 0;
    int t_len = 0;
    int col_cnt = 0;

    $database $db_name;

      $DECLARE curs_1 CURSOR FOR
	SELECT syscolumns.tabid, colno, colname, coltype, collength, tabname 
 	  FROM syscolumns, systables 
	 WHERE systables.tabid = syscolumns.tabid 
	 ORDER BY colname, tabname ;

      $DECLARE curs_2 CURSOR FOR
	SELECT syscolumns.tabid, colno, colname, coltype, collength, tabname 
 	  FROM syscolumns, systables 
	 WHERE systables.tabid = syscolumns.tabid 
           AND systables.tabid > 99
	 ORDER BY colname, tabname ;

     if ( sys_int != 0 )
        { 
         $OPEN curs_1;
        }
     else
        {
         $OPEN curs_2;
        }

    memset(last_col,'\0',strlen(last_col));
    memset(t_tabname,'\0',strlen(t_tabname));
    memset(t_colname,'\0',strlen(t_colname));
    memset(tbl_file_name,'\0',strlen(tbl_file_name));

    col_cnt=0;

    while(1)
        {
       if ( sys_int != 0 )
          { 
	  $FETCH curs_1 INTO $tabid, $colno, $colname, $coltype, $collength, $tabname;

	  if ( sqlca.sqlcode != 0 ) 
             {
                $CLOSE curs_1;
		$FREE curs_1;
                if ( col_cnt > 0 )
                   {
                    fprintf( stdout, "\n");   
                    ++line_cnt;
                   }
		return(1);
             }
          }
       else
          {
	  $FETCH curs_2 INTO $tabid, $colno, $colname, $coltype, $collength, $tabname;
	  if ( sqlca.sqlcode != 0 ) 
             {
                $CLOSE curs_2;
		$FREE curs_2;
                if ( col_cnt > 0 )
                   {
                    fprintf( stdout, "\n");   
                    ++line_cnt;
                   }
		return(1);
             }
          }

        convert_type (coltype, collength);

        trim_tabname ( tabname );

        strcpy( tbl_file_name, t_tabname );

	if ( strncmp( colname, last_col, strlen(colname) ) == 0  )
	   {
              ++col_cnt;
              ++line_cnt;
              fprintf( stdout, "          %-20s %5d %6d  %-s\n", t_tabname, coltype, collength, ct_str );
           }
        else
           {
              trim_colname (colname) ;
              fprintf( stdout, "\n%-20s\n", t_colname ); 
              line_cnt+=2;
              fprintf( stdout, "          %-20s %5d %6d  %-s\n", t_tabname, coltype, collength, ct_str );
              ++line_cnt;
           }

        if ( page_int > 0 )
	    {
	    if ( line_cnt >= page_int ) 
		    { 
                    prt_header( stdout );
                    line_cnt = 3 ;
		    }
            }
        strcpy( last_col, colname ) ;
        memset(colname,'\0',strlen(colname));
        memset(ct_str,'\0',strlen(ct_str));
        }
}

/******************************************************************************/

disp_usage()
{
fprintf(stderr, "\nUsage: %s database [1|0] [page-break-line-no] \n\n", prg_name ) ;
fprintf(stderr, "where: \n" ) ;
fprintf(stderr, "       [1 | 0 ]  1 - add system tables   0 - no system tables \n" ) ;
fprintf(stderr, "       [page-break-line-no]  is a line-no to page-break on\n" ) ;
}
int prt_header()
{
     memset( title_string,'\0',strlen( title_string));
    sprintf( title_string, "Column Cross-References for %s", t_db_name );
    fprintf( stdout, "%s \t", title_string );

    memset( title_string,'\0',strlen( title_string));
    sprintf( title_string, "%s", today_date );
    fprintf( stdout, "%s\n", title_string );

    memset( title_string,'\0',strlen( title_string));
    sprintf( title_string, "%-9s %-20s %-5s %-6s %s", "Column","Table", "Type", "Length", "Represented As" );
    fprintf( stdout, "%s\n", title_string );
}
/*******************************************************************************/
int prt_body_top()
{
    fprintf( stdout, "\n");
    fprintf( stdout, "\n" );
}
/*******************************************************************************/
int prt_trailer()
{
    fprintf( stdout, "\n");
    fprintf( stdout, "\n" );
}
/*******************************************************************************/
