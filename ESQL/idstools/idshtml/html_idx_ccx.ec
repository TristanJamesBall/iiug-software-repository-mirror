/*
********************************************************************************
     PROGRAM:  html_idx_ccx.ec 
 DESCRIPTION:  Creates an HTML cross-reference document of a data base indexes.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
  ----------------------------------------------------------------------------
                               RCS Information
  ----------------------------------------------------------------------------
    $Revision: 1.2 $
      $Author: informix $
       $State: Exp $
        $Date: 1999/09/10 00:36:52 $
      $Locker:  $
         $Log: html_idx_ccx.ec,v $
         Revision 1.2  1999/09/10 00:36:52  informix
         Corrections and improvements.

         Revision 1.1  1999/07/09 16:40:40  informix
         Initial revision

  ---------------------------------------------------------------------------
                         Copyright (C) 1996, Tim Schaefer 
  ----------------------------- All Rights Reserved -------------------------  
*/

$ include "html_lib.h" ;

int ref_ptr_int;
char ref_ptr_chr[2];

int incl_sys_int;
char incl_sys[2];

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

    strcpy ( db_name,  argv[1] ) ;
    strcpy ( idx_file_name,  argv[2] ) ;

    if (  argc >= 4 )
		{
    		strcpy ( ref_ptr_chr,  argv[3] ) ;
		}

    if (  argc >= 5 )
		{
    		strcpy ( incl_sys,  argv[4] ) ;
		}

    printf("1 - %s\n2 - %s\n3 - %s\n4 - %s\n", db_name, idx_file_name, ref_ptr_chr, incl_sys ) ;

    ref_ptr_int = atoi(ref_ptr_chr);

    if ( ( strlen( incl_sys ) > 0 ) && ( strlen( incl_sys ) < 2 ) )
       {
       incl_sys_int = atoi(incl_sys);
       }
    else
       {
       incl_sys_int = 0 ;
       }

    if (( idx_file_ptr=fopen(idx_file_name,"w")) == NULL )
	{
	fprintf( stderr, "Cannot open file [%s]\n", idx_file_name );
        disp_usage();
        exit(-1);
        }

    $database $db_name;

    trim_db_name();

    strcpy( title_string,  t_db_name  ) ;
    strcat( title_string, " Indexes Listing"   ) ;
    prt_header( idx_file_ptr );
    prt_body_top( idx_file_ptr );

    fprintf(idx_file_ptr, "<H2> %s Indexes </H2>\n", t_db_name );

    strcpy( t_target , "tableFrame" ) ;

    display_indexes();
    prt_trailer( idx_file_ptr );

    $CLOSE database;
    exit(1);
}
/*******************************************************************************/
int display_indexes()
{
    long last_tabid = 0 ;
    long idx_cnt = 0 ;
    
    char last_colname[19] ;
    $char curs_string[2001] ;
    int t_len = 0; 
    int i     = 0; 
    int j     = 0; 

    $struct {
        char colname[19] ;
        char idxname[19] ;
        char owner[9] ;
        long tabid;
        char tabname[19];
        char idxtype[2] ;
        char clustered[2] ;
        int part1  ;
        int part2  ;
        int part3  ;
        int part4  ;
        int part5  ;
        int part6  ;
        int part7  ;
        int part8  ;
        int part9  ;
        int part10  ;
        int part11  ;
        int part12  ;
        int part13  ;
        int part14  ;
        int part15  ;
        int part16  ;
        int levels  ;
        int leaves  ;
        int nunique  ;
        int clust  ;
        } idx_rec  ;

        memset( last_colname,'\0',strlen(last_colname));
        memset( idx_rec.idxname , '\0', strlen( idx_rec.idxname )) ;
        memset( idx_rec.tabname , '\0', strlen( idx_rec.tabname )) ;
        memset( idx_rec.owner , '\0', strlen( idx_rec.owner )) ;
        memset( idx_rec.idxtype , '\0', strlen( idx_rec.idxtype )) ;
        memset( idx_rec.clustered , '\0', strlen( idx_rec.clustered )) ;
        idx_rec.part1  = 0 ; idx_rec.part2  = 0 ; idx_rec.part3  = 0 ; 
        idx_rec.part4  = 0 ; idx_rec.part5  = 0 ; idx_rec.part6  = 0 ;
        idx_rec.part7  = 0 ; idx_rec.part8  = 0 ; idx_rec.part9  = 0 ;
        idx_rec.part10  = 0 ; idx_rec.part11  = 0 ; idx_rec.part12  = 0 ;
        idx_rec.part13  = 0 ; idx_rec.part14  = 0 ; idx_rec.part15  = 0 ;
        idx_rec.part16  = 0 ; idx_rec.levels  = 0 ; idx_rec.leaves  = 0 ;
        idx_rec.nunique  = 0 ; idx_rec.clust  = 0 ;

    idx_cnt = 0 ;

    memset(curs_string,'\0',strlen(curs_string));

     strcpy ( curs_string, " SELECT " ) ;
     strcat( curs_string, " syscolumns.colname, " ) ;
     strcat( curs_string, " sysindexes.tabid, "     ) ;
     strcat( curs_string, " systables.tabname, "    ) ;
     strcat( curs_string, " sysindexes.owner, "     ) ;
     strcat( curs_string, " sysindexes.idxtype, "     ) ;
     strcat( curs_string, " sysindexes.idxname, "     ) ;
     strcat( curs_string, " sysindexes.part1, "     ) ;
     strcat( curs_string, " sysindexes.part2, "     ) ;
     strcat( curs_string, " sysindexes.part3, "     ) ;
     strcat( curs_string, " sysindexes.part4, "     ) ;
     strcat( curs_string, " sysindexes.part5, "     ) ;
     strcat( curs_string, " sysindexes.part6, "    ) ;
     strcat( curs_string, " sysindexes.part7, "     ) ;
     strcat( curs_string, " sysindexes.part8, "     ) ;
     strcat( curs_string, " sysindexes.part9, "     ) ;
     strcat( curs_string, " sysindexes.part10, "     ) ;
     strcat( curs_string, " sysindexes.part11, "     ) ;
     strcat( curs_string, " sysindexes.part12, "    ) ;
     strcat( curs_string, " sysindexes.part13, "     ) ;
     strcat( curs_string, " sysindexes.part14, "     ) ;
     strcat( curs_string, " sysindexes.part15, "     ) ;
     strcat( curs_string, " sysindexes.part16, "     ) ;
     strcat( curs_string, " sysindexes.clustered, "    ) ;
     strcat( curs_string, " sysindexes.levels, "     ) ;
     strcat( curs_string, " sysindexes.leaves, "    ) ;
     strcat( curs_string, " sysindexes.nunique, "     ) ;
     strcat( curs_string, " sysindexes.clust "    ) ;
     strcat( curs_string, " FROM sysindexes, syscolumns, systables "    ) ;
     strcat( curs_string, " WHERE syscolumns.tabid = sysindexes.tabid " ) ;
     strcat( curs_string, " AND systables.tabid = sysindexes.tabid " ) ;
     strcat( curs_string, " AND syscolumns.colno in ( sysindexes.part1 , sysindexes.part2 , " ) ; 
     strcat( curs_string, " sysindexes.part3 , sysindexes.part4 , sysindexes.part5 ," ) ; 
     strcat( curs_string, " sysindexes.part6 , sysindexes.part7 , sysindexes.part8 ," ) ;
     strcat( curs_string, " sysindexes.part9 , sysindexes.part10 , sysindexes.part11 , " ) ;
     strcat( curs_string, " sysindexes.part12 , sysindexes.part13 , sysindexes.part14 , " ) ;
     strcat( curs_string, " sysindexes.part15 , sysindexes.part16 ) " ) ;

    if ( incl_sys_int == 0 )
       {
           strcat ( curs_string, " AND systables.tabid > 99 " ) ;
       }
     strcat( curs_string, " ORDER BY " ) ;
     strcat( curs_string, " syscolumns.colname, systables.tabname , " ) ;
     strcat( curs_string, " sysindexes.part1  , sysindexes.part2  , sysindexes.part3  ,  " ) ;
     strcat( curs_string, " sysindexes.part4  , sysindexes.part5  , sysindexes.part6  ,  " ) ;
     strcat( curs_string, " sysindexes.part7  , sysindexes.part8  , sysindexes.part9  ,  " ) ;
     strcat( curs_string, " sysindexes.part10 , sysindexes.part11 , sysindexes.part12 ,  " ) ;
     strcat( curs_string, " sysindexes.part13 , sysindexes.part14 , sysindexes.part15 ,  " ) ;
     strcat( curs_string, " sysindexes.part16 " ) ;

   $PREPARE idx_prep FROM $curs_string ; 

   $DECLARE idx_cur CURSOR FOR idx_prep ;

      $OPEN idx_cur;
/*

         if(err_chk("OPEN", "idx_cur") < 0)
	     {
             fprintf( stderr, "Error: error opening idx_cur\n");
             $CLOSE idx_cur;
             return;
	     }
*/

    strcpy( last_colname, "O" );

    fprintf( idx_file_ptr, "<TABLE >\n");
    fprintf( idx_file_ptr, "<TR> \
<TH ALIGN=LEFT VALIGN=BASELINE WIDTH=110>%s</TH> \
<TH ALIGN=LEFT WIDTH=40>%s</TH> \
<TH ALIGN=LEFT WIDTH=110>%s</TH> \
<TH ALIGN=LEFT WIDTH=60>%s</TH> \
<TH ALIGN=LEFT WIDTH=40>%s</TH> \
<TH ALIGN=LEFT WIDTH=110>%s</TH> </TR>\n","Column", "Tabid", "Table", "Owner","Type", "Index" );

    fflush ( idx_file_ptr ); 

    while(1)
        {
	$FETCH idx_cur INTO 
            $idx_rec.colname,
            $idx_rec.tabid, 
            $idx_rec.tabname,
            $idx_rec.owner, 
            $idx_rec.idxtype, 
            $idx_rec.idxname, 
            $idx_rec.part1, 
            $idx_rec.part2, 
            $idx_rec.part3, 
            $idx_rec.part4, 
            $idx_rec.part5, 
            $idx_rec.part6,
            $idx_rec.part7, 
            $idx_rec.part8, 
            $idx_rec.part9, 
            $idx_rec.part10, 
            $idx_rec.part11, 
            $idx_rec.part12,
            $idx_rec.part13, 
            $idx_rec.part14, 
            $idx_rec.part15, 
            $idx_rec.part16, 
            $idx_rec.clustered,
            $idx_rec.levels, 
            $idx_rec.leaves,
            $idx_rec.nunique, 
            $idx_rec.clust
            ;

	    if ( sqlca.sqlcode != 0 ) 
               {
                  $CLOSE curs_1;
                  if ( idx_cnt > 0 )
                     {
                       fprintf( idx_file_ptr, "</TABLE>\n");
                     }
	    	  return;
               }

            if ( ref_ptr_int == 2 )
               {
                 trim_tabname ( idx_rec.tabname );
                 strcpy( tbl_file_name, t_tabname );
               }
            else
               {
                 strcpy( tbl_file_name, "table" );
               }

            trim_tabname ( idx_rec.tabname );

            trim_colname ( idx_rec.colname );

            trim_idxname ( idx_rec.idxname );

            if ( ref_ptr_int == 2 )
               {
                 strcpy ( tbl_file_name, t_tabname ) ;
               }
            else
               {
                 strcpy ( tbl_file_name, "table" ) ;
               }

            ++idx_cnt ;

            if ( strncmp( t_colname, last_colname, strlen( t_colname )  ) == 0 )
               { 
               fprintf( idx_file_ptr, "<TR> \
<TD ALIGN=LEFT VALIGN=BASELINE WIDTH=110>    </TD> \
<TD ALIGN=RIGHT WIDTH=40> %d </TD> \
<TD ALIGN=LEFT  WIDTH=110> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</A> </TD> \
<TD ALIGN=LEFT  WIDTH=60>%s</TD> \
<TD ALIGN=LEFT  WIDTH=40>%s</TD> \
<TD ALIGN=LEFT  WIDTH=110><A NAME=\"%s\"</A> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</TD>\
 </TR>\n", 
idx_rec.tabid, 
t_db_name, t_tabname, t_tabname, t_tabname, 
idx_rec.owner, 
idx_rec.idxtype, 
t_idxname, t_db_name, t_tabname, t_idxname, t_idxname ) ; 
               }
            else
               { 
               fprintf( idx_file_ptr, "<TR> \
<TD ALIGN=LEFT VALIGN=BASELINE WIDTH=110> <A NAME=\"%s\"</A> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> \
<TD ALIGN=RIGHT WIDTH=40>%d</TD> \
<TD ALIGN=LEFT  WIDTH=110> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</A> </TD> \
<TD ALIGN=LEFT  WIDTH=60>%s</TD> \
<TD ALIGN=LEFT  WIDTH=40>%s</TD> \
<TD ALIGN=LEFT  WIDTH=110><A NAME=\"%s\"</A> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</TD> \
 </TR>\n", 
t_colname, t_db_name, t_colname, t_colname, 
idx_rec.tabid, 
t_db_name, t_tabname, t_tabname, t_tabname, 
idx_rec.owner, 
idx_rec.idxtype, 
t_idxname, t_db_name, t_tabname, t_idxname, t_idxname ) ; 
               }
	     strcpy( last_colname, t_colname );

              memset( idx_rec.colname , '\0', strlen( idx_rec.colname )) ;
              memset( idx_rec.idxname , '\0', strlen( idx_rec.idxname )) ;
              memset( idx_rec.tabname , '\0', strlen( idx_rec.tabname )) ;
              memset( idx_rec.owner , '\0', strlen( idx_rec.owner )) ;
              memset( idx_rec.idxtype , '\0', strlen( idx_rec.idxtype )) ;
              memset( idx_rec.clustered , '\0', strlen( idx_rec.clustered )) ;
              idx_rec.part1  = 0 ; idx_rec.part2  = 0 ; idx_rec.part3  = 0 ; 
              idx_rec.part4  = 0 ; idx_rec.part5  = 0 ; idx_rec.part6  = 0 ;
              idx_rec.part7  = 0 ; idx_rec.part8  = 0 ; idx_rec.part9  = 0 ;
              idx_rec.part10  = 0 ; idx_rec.part11  = 0 ; idx_rec.part12  = 0 ;
              idx_rec.part13  = 0 ; idx_rec.part14  = 0 ; idx_rec.part15  = 0 ;
              idx_rec.part16  = 0 ; idx_rec.levels  = 0 ; idx_rec.leaves  = 0 ;
              idx_rec.nunique  = 0 ; idx_rec.clust  = 0 ;
              last_tabid = idx_rec.tabid;

        }  /* end while */
}

disp_usage()
{
	fprintf(stderr, "\n\tUsage: html_idx_ccx database output-file [1 or 2]\n\n" ) ;
	fprintf(stderr, "\t\t1 = reference all tables to \"database.table.html\"\n\t\t  - all tables are referenced in one big HTML file\n\n" ) ;
	fprintf(stderr, "\t\t2 = reference tables to individual table files \n\t\t  - each table is documented in a separate HTML file\n\n" ) ;
	fprintf(stderr, "\t\t[NULL-or-non-zero number] This second number if other than NULL include systables\n\n" ) ;
}

/*******************************************************************************/
