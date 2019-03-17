/*
********************************************************************************
     PROGRAM:  asc_col_ccx.ec 
 DESCRIPTION:  Creates an ASCII Document showing cross-reference of columns to
               tables.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
********************************************************************************
 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:45-04 $
      $Locker:  $
         $Log: asc_col_ccx.ec,v $
         Revision 1.1  1997-06-01 12:22:45-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/

$ include "ascii_lib.h" ;

$ include "cnvt_type.h" ;

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    if ( argc < 2 )
       {
       disp_usage();
       exit(-1);
       }

    memset( db_name,'\0',strlen( db_name));
    memset(col_name,'\0',strlen(col_name));

    strcpy (  db_name,  argv[1] ) ;
    strcpy ( col_name,  argv[2] ) ;

    $database $db_name;

    trim_db_name();
/*
    sprintf( title_string, "%s Column Cross Reference Listing For %s\n", t_db_name, col_name   ) ;
    prt_header( stdout );
    prt_body_top( stdout );
*/
    display_crossref();

    prt_trailer( stdout );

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

    sprintf( curs_string, "SELECT syscolumns.tabid, colno, colname, coltype, collength, tabname \
FROM systables, syscolumns WHERE systables.tabid = syscolumns.tabid AND syscolumns.colname = \"%s\" \
ORDER by colname, tabname ", col_name ) ;

    $PREPARE curs_prep FROM $curs_string ;

    $DECLARE curs_1 CURSOR FOR curs_prep ;

    $OPEN curs_1;

    memset(last_col,'\0',strlen(last_col));
    memset(t_tabname,'\0',strlen(t_tabname));
    memset(t_colname,'\0',strlen(t_colname));
    memset(tbl_file_name,'\0',strlen(tbl_file_name));

    col_cnt=0;

    fprintf( stdout, "Data Base [ %s ]\n", t_db_name ) ; 
    fprintf( stdout, "--------------------------------------------------------------------------------\n" ) ;
    fprintf( stdout, " %-20s ", "Column" ) ;
    fprintf( stdout, " %-30s ", "Table" ) ;
    fprintf( stdout, "%-s\n", "Represented As"   ) ;
    fprintf( stdout, "--------------------------------------------------------------------------------\n" ) ;

    while(1)
        {
	$FETCH curs_1 INTO $tabid, $colno, $colname, $coltype, $collength, $tabname;
	if ( sqlca.sqlcode != 0 ) 
           {
           $CLOSE curs_1;
           fflush( stdout ) ;
           return ;
           }

        ++line_cnt;
        convert_type (coltype, collength);
        trim_tabname ( tabname );
        strcpy( tbl_file_name, t_tabname );

	if ( strncmp( colname, last_col, strlen(colname) ) == 0  )
	   {
           ++col_cnt;
           fprintf( stdout, " %-20s ", " " );
           fprintf( stdout, " %-30s %-s\n", t_tabname,  ct_str );
            fflush( stdout ) ;
           }
        else
           {
           trim_colname (colname) ;
           fprintf( stdout, " %-20s ", t_colname );
           fprintf( stdout, " %-30s %-s\n", t_tabname , ct_str   ) ;
           fflush( stdout ) ;
           }

        strcpy( last_col, colname ) ;
        memset(colname,'\0',strlen(colname));
        memset(ct_str,'\0',strlen(ct_str));
        }

        fprintf( stdout, "\n" ) ;
         fflush( stdout ) ;
}

/******************************************************************************/

disp_usage()
{
	fprintf(stderr, "\nUsage: asc_col_ccx database column\n\n" ) ;
	fprintf(stderr, "\n\twhere\n" ) ;
	fprintf(stderr, "\n\t\tdatabase\tvalid data base\n" ) ;
	fprintf(stderr, "\n\t\tcolumn\t\tvalid column to xref against tables\n\n" ) ;
}
