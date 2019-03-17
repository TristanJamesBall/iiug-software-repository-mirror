/*
********************************************************************************
     PROGRAM:  html_ccx.ec 
 DESCRIPTION:  Creates an HTML Document showing cross-reference of columns to
               tables.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
********************************************************************************
  ----------------------------------------------------------------------------
                               RCS Information
  ----------------------------------------------------------------------------
    $Revision: 1.2 $
      $Author: informix $
       $State: Exp $
        $Date: 1999/09/10 00:37:28 $
      $Locker:  $
         $Log: html_sub_ccx.ec,v $
         Revision 1.2  1999/09/10 00:37:28  informix
         Corrections and improvements.

         Revision 1.1  1999/07/09 16:41:02  informix
         Initial revision

  ---------------------------------------------------------------------------
                         Copyright (C) 1996, Tim Schaefer 
  ----------------------------- All Rights Reserved -------------------------  
*/

$ include "html_lib.h" ;

int ref_ptr_int;
char ref_ptr_chr[2];

$ int t_tabid;
$ char t_tabname[19];

$ char tab_list[3000];

main( argc, argv, env )
int argc;
char **argv;
char **env;
{

    int i = 0 ;
    int onintr();


    if ( argc < 4 )
	{
	disp_usage();
	exit(-1);
        }

    memset(tab_list,'\0',strlen(tab_list));
    memset(t_tabname,'\0',strlen(t_tabname));
    strcpy ( db_name,  argv[1] ) ;
    strcpy ( ccx_file_name,  argv[2] ) ;

    ref_ptr_int = atoi(ref_ptr_chr);

    if (( ccx_file_ptr=fopen(ccx_file_name,"w")) == NULL )
	{
	fprintf( stderr, "Cannot open file [%s]\n", ccx_file_name );
        disp_usage();
        exit(-1);
        }

    $database $db_name;

    trim_db_name();

    strcpy( title_string,  t_db_name  ) ;
    strcat( title_string, " Sub-List Cross Reference Listing"   ) ;
    prt_header( ccx_file_ptr );
    prt_body_top( ccx_file_ptr );


    for ( i=4; i < argc ; ++i )
        {
            if ( i == 4 )
		{
		strcpy( tab_list, "\"" );
                }
	    else
		{
		strcat( tab_list, ", \"" );
		}
	strcat( tab_list, argv[i] );
	strcat( tab_list, "\"" );
        }

    fprintf( stderr, "%s\n", tab_list );

    fprintf( ccx_file_ptr, "<H2> %s Sub-list Column Cross-References </H2>\n", t_db_name );
    fprintf( ccx_file_ptr, "<TABLE >\n");
    fprintf( ccx_file_ptr, "<TR>\n");
    fprintf( ccx_file_ptr, "<TH ALIGN=CENTER><FONT SIZE=-1> %s </TH>\n", tab_list );
    fprintf( ccx_file_ptr, "<TR>\n");
    fprintf( ccx_file_ptr, "</TABLE >\n");
    fprintf( ccx_file_ptr, "<TABLE >\n");
    fprintf( ccx_file_ptr, "<TR> <TH ALIGN=LEFT VALIGN=BASELINE WIDTH=110>%s</TH> <TH>%s</TH> <TH>%-10s</TH> <TH> %-10s</TH> <TH> %s</TH> </TR>\n", "Column","Table", "Type", "Length", "Represented As" );

    display_crossref();

    prt_trailer( ccx_file_ptr );

    $CLOSE database;
    exit(1);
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

    $ char sel_str[1001];

    int j = 0;
    int i = 0;
    int t_len = 0;
    int col_cnt = 0;

    memset(sel_str,'\0',strlen(sel_str));

    strcpy ( sel_str, " SELECT syscolumns.tabid, colno, colname, coltype, collength, tabname " );
    strcat ( sel_str, " FROM syscolumns, systables " ) ;
    strcat ( sel_str, " WHERE systables.tabname in \( " ) ; 
    strcat ( sel_str,  tab_list )   ;
    strcat ( sel_str, " \) AND syscolumns.tabid = systables.tabid " ) ;
    strcat ( sel_str, " ORDER BY colname, tabname \; " ) ;

    fprintf( stderr, "%s\n", sel_str );

    $PREPARE sel_stmt FROM $sel_str ;

    $DECLARE curs_1 CURSOR FOR sel_stmt ;

    $OPEN curs_1;

    memset(last_col,'\0',strlen(last_col));
    memset(t_tabname,'\0',strlen(t_tabname));
    memset(t_colname,'\0',strlen(t_colname));
    memset(tbl_file_name,'\0',strlen(tbl_file_name));

    col_cnt=0;

    while(1)
        {
	$FETCH curs_1 INTO $tabid, $colno, $colname, $coltype, $collength, $tabname;
	if ( sqlca.sqlcode != 0 ) 
           {
                $CLOSE curs_1;
                if ( col_cnt > 0 )
                   {
                    fprintf( ccx_file_ptr, "</TABLE>\n");   
                   }
		return;
           }

        convert_type (coltype, collength);

        trim_tabname ( tabname );

        if ( ref_ptr_int == 2 )
           {
             strcpy( tbl_file_name, t_tabname );
           }
        else
           {
             strcpy( tbl_file_name, "table" );
           }

	if ( strncmp( colname, last_col, strlen(colname) ) == 0  )
	   {
           ++col_cnt;
           fprintf( ccx_file_ptr, "<TR> <TD ALIGN=LEFT VALIGN=BASELINE WIDTH=110></TD>  <TD> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</A> </TD>  <TD>%d</TD>  <TD>%d</TD>  <TD>%s</TD>  </TR>\n", t_db_name, tbl_file_name, t_tabname, t_tabname, coltype, collength, ct_str );
           }
        else
           {
              trim_colname (colname) ;
              fprintf( ccx_file_ptr, "<TR> <TH COLSPAN=5 ALIGN=LEFT> <A NAME=\"%s\"</A> %s </TH> </TR>\n", t_colname, colname );
              fprintf( ccx_file_ptr, "<TR> <TD ALIGN=LEFT VALIGN=BASELINE WIDTH=110></TD> <TD> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\" >%s</A> </TD>  <TD>%d</TD>  <TD> %d</TD>  <TD> %s</TD>  </TR>\n", t_db_name, tbl_file_name, t_tabname, t_tabname, coltype, collength, ct_str );
           }
        strcpy( last_col, colname ) ;
        memset(colname,'\0',strlen(colname));
        memset(ct_str,'\0',strlen(ct_str));
        }
}

/******************************************************************************/

disp_usage()
{
	fprintf(stderr, "\n\tUsage:\thtml_sub_ccx   database   output-file   [1 or 2]   [`cat tablist.txt`  or  table1 table2 table3]\n\n" ) ;
	fprintf(stderr, "\tdatabase    - a valid data base name\n\n" ) ;
	fprintf(stderr, "\toutput-file - a valid output-file name\n\n" ) ;
	fprintf(stderr, "\t1 = reference all tables to \"database.table.html\"\n\t\t  - all tables are referenced in one big HTML file\n\n" ) ;
	fprintf(stderr, "\t2 = reference tables to individual table files \n\t\t  - each table is documented in a separate HTML file\n\n" ) ;
	fprintf(stderr, "\ttablist.txt` - list of tables to sub-cross-reference, example: \n" ) ;
	fprintf(stderr, "\t`cat tablist.txt` - list of tables to sub-cross-reference passed as output of cat command\n\t\tOR\n" ) ;
	fprintf(stderr, "\ttable1 table2 table3 ... - list of tables to sub-cross-reference passed as separate arguments\n" ) ;
}
