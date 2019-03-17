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
        $Date: 1999/09/10 00:36:33 $
      $Locker:  $
         $Log: html_ccx.ec,v $
         Revision 1.2  1999/09/10 00:36:33  informix
         Corrections and improvements.

         Revision 1.1  1999/07/09 16:40:21  informix
         Initial revision

  ---------------------------------------------------------------------------
                         Copyright (C) 1996, Tim Schaefer 
  ----------------------------- All Rights Reserved -------------------------  
*/

$ include "html_lib.h" ;

int ref_ptr_int;
int incl_sys_int;
char incl_sys[2];
char ref_ptr_chr[2];

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    if ( argc < 3 )
	{
	disp_usage();
	exit(-1);
        }

    memset(db_name,'\0',strlen(db_name));
    memset(ccx_file_name,'\0',strlen(ccx_file_name));
    memset(ref_ptr_chr,'\0',strlen(ref_ptr_chr));
    memset(incl_sys,'\0',strlen(incl_sys));

    strcpy ( db_name,  argv[1] ) ;
    strcpy ( ccx_file_name,  argv[2] ) ;

    if (  argc >= 4 )
		{
    		strcpy ( ref_ptr_chr,  argv[3] ) ;
		}

    if (  argc >= 5 )
		{
    		strcpy ( incl_sys,  argv[4] ) ;
		}

	printf("1 - %s\n2 - %s\n3 - %s\n4 - %s\n", db_name, ccx_file_name, ref_ptr_chr, incl_sys ) ;

    if ( strlen( ref_ptr_chr ) > 0 )
       {
       ref_ptr_int = atoi(ref_ptr_chr);
       }
    else
       {
       ref_ptr_int = 0 ;
       }

    if ( ( strlen( incl_sys ) > 0 ) && ( strlen( incl_sys ) < 2 ) )
       {
       incl_sys_int = atoi(incl_sys);
       }
    else
       {
       incl_sys_int = 0 ;
       }

    if (( ccx_file_ptr=fopen(ccx_file_name,"w")) == NULL )
	{
	fprintf( stderr, "Cannot open file [%s]\n", ccx_file_name );
        disp_usage();
        exit(-1);
        }

    $database $db_name;

    trim_db_name();

    strcpy( title_string,  t_db_name  ) ;
    strcat( title_string, " Column Cross Reference Listing"   ) ;
    prt_header( ccx_file_ptr );
    prt_body_top( ccx_file_ptr );

    fprintf( ccx_file_ptr, "<H2> %s Column Cross-References </H2>\n", t_db_name );
    fprintf( ccx_file_ptr, "<TABLE CELLSPACING=0 CELLPADDING=0 WIDTH=\"100%%\" >\n" );
    fprintf( ccx_file_ptr, "<TR>\n<TH ALIGN=LEFT VALIGN=BASELINE WIDTH=50>%s</TH> \
<TH ALIGN=LEFT VALIGN=BASELINE WIDTH=50>%s</TH> \
<TH ALIGN=LEFT WIDTH=130>%-s</TH> \
\n</TR>\n", "Column","Table", "Represented As"  );

    embed_spaces();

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
    $char curs_string[1001] ;

    $char last_col[25];

    int j = 0;
    int i = 0;
    int t_len = 0;
    int col_cnt = 0;
    int line_cnt = 0;

    memset(curs_string,'\0',strlen(curs_string));

    strcpy( curs_string, "SELECT syscolumns.tabid, colno, colname, coltype, collength, tabname FROM syscolumns, systables WHERE systables.tabid = syscolumns.tabid " ) ;

    if ( incl_sys_int == 0 )
       {
           strcat ( curs_string, " AND systables.tabid > 99 ORDER BY colname, tabname " ) ;
       }
    else
       {
           strcat ( curs_string, " ORDER BY colname, tabname " ) ;
       }

    $PREPARE curs_prep FROM $curs_string ;

    $DECLARE curs_1 CURSOR FOR curs_prep ;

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

        ++line_cnt;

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
			
           fprintf( ccx_file_ptr, "<TR> \
<TD ALIGN=LEFT VALIGN=BASELINE WIDTH=50></TD>  \
<TD ALIGN=LEFT VALIGN=BASELINE WIDTH=50><FONT -2> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</A> </FONT></TD>  \
<TD ALIGN=LEFT WIDTH=130><FONT -2>%-s</FONT></TD>  \
</TR>\n", t_db_name, tbl_file_name, t_tabname, t_tabname, ct_str );
           }
        else
           {
              trim_colname (colname) ;
              fprintf( ccx_file_ptr, "<TR> <TH COLSPAN=5 ALIGN=LEFT WIDTH=100> <A NAME=\"%s\"</A> %s </TH> </TR>\n", t_colname, colname );
              fprintf( ccx_file_ptr, "<TR> \
<TD ALIGN=LEFT VALIGN=BASELINE WIDTH=50><FONT -2></FONT></TD> \
<TD ALIGN=LEFT VALIGN=BASELINE WIDTH=50><FONT -2> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\" >%s</A> </FONT></TD>  \
<TD ALIGN=LEFT WIDTH=130><FONT -2>%-s</FONT></TD> \
 </TR>\n", t_db_name, tbl_file_name, t_tabname, t_tabname, ct_str );
           }

/* Use this modulus if your data base is a biggy to improve load-time */
/*

	if ( ( line_cnt % 100 ) == 0 )
		{ 
        	fprintf( ccx_file_ptr, "</TABLE>\n<TABLE>\n" );
		embed_spaces();
		}
*/
/*                                                                    */

        strcpy( last_col, colname ) ;
        memset(colname,'\0',strlen(colname));
        memset(ct_str,'\0',strlen(ct_str));
        }
}

/******************************************************************************/

disp_usage()
{
	fprintf(stderr, "\n\tUsage: html_ccx database output-file [1 or 2] [1]\n\n" ) ;
	fprintf(stderr, "\t\t1 = reference all tables to \"database.table.html\"\n\t\t  - all tables are referenced in one big HTML file\n\n" ) ;
	fprintf(stderr, "\t\t2 = reference tables to individual table files \n\t\t  - each table is documented in a separate HTML file\n\n" ) ;
	fprintf(stderr, "\t\t[NULL-or-non-zero number] This second number if other than NULL include systables\n\n" ) ;
}

embed_spaces()
{
	int i = 0;

        fprintf( ccx_file_ptr, "<TR>\n<TD ALIGN=LEFT VALIGN=BASELINE WIDTH=100>" ) ;

	for ( i = 0 ; i < 55; ++i ) { fprintf( ccx_file_ptr, "&nbsp;" ); }

	fprintf( ccx_file_ptr, "</TD> \n" ) ;

	fprintf( ccx_file_ptr, " <TD ALIGN=LEFT VALIGN=BASELINE WIDTH=100>" ) ;
	for ( i = 0 ; i < 55; ++i ) { fprintf( ccx_file_ptr, "&nbsp;" ); }
	fprintf( ccx_file_ptr, "</TD>  \n" ) ;

	fprintf( ccx_file_ptr, " <TD ALIGN=RIGHT WIDTH=40> " ) ;
	for ( i = 0 ; i < 21; ++i ) { fprintf( ccx_file_ptr, "&nbsp;" ); }
	fprintf( ccx_file_ptr, "</TD> \n" ) ;

	fprintf( ccx_file_ptr, " <TD ALIGN=RIGHT WIDTH=40> " ) ;
	for ( i = 0 ; i < 21; ++i ) { fprintf( ccx_file_ptr, "&nbsp;" ); }
	fprintf( ccx_file_ptr, "</TD> \n" ) ;

	fprintf( ccx_file_ptr, "<TD ALIGN=LEFT WIDTH=100>" ) ;
	for ( i = 0 ; i < 55; ++i ) { fprintf( ccx_file_ptr, "&nbsp;" ); }
	fprintf( ccx_file_ptr, "</TD>\n</TR>\n" );
}
