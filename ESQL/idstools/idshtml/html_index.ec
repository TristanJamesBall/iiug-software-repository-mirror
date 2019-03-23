/*
********************************************************************************
     PROGRAM:  html_indexes.ec 
 DESCRIPTION:  Creates an HTML document of a data bases' indexes.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
********************************************************************************
  ----------------------------------------------------------------------------
                               RCS Information
  ----------------------------------------------------------------------------
    $Revision: 1.2 $
      $Author: informix $
       $State: Exp $
        $Date: 1999/09/10 00:37:04 $
      $Locker:  $
         $Log: html_index.ec,v $
         Revision 1.2  1999/09/10 00:37:04  informix
         Corrections and improvements.

         Revision 1.1  1999/07/09 16:40:49  informix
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

    fprintf( idx_file_ptr, "<TABLE >\n\
<TR>\
<TH ALIGN=LEFT VALIGN=BASELINE WIDTH=110> %s</TH> \
<TH ALIGN=LEFT WIDTH=50>%s</TH> \
<TH ALIGN=LEFT WIDTH=50>%s</TH> \
<TH ALIGN=LEFT WIDTH=110>%s</TH> \
<TH ALIGN=LEFT WIDTH=50>%s</TH> \
<TH ALIGN=LEFT WIDTH=50>%s</TH> \
<TH ALIGN=LEFT WIDTH=110>%s</TH> \
</TR>\n","Index", "Owner", "Table", "Tabid ","Type", "Clustered", "Columns" );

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
    
    int t_len = 0; 
    int i     = 0; 
    int j     = 0; 

    $char curs_string[1001] ;

    $struct {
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
        char cpart1[19] ;
        char cpart2[19] ;
        char cpart3[19] ;
        char cpart4[19] ;
        char cpart5[19] ;
        char cpart6[19] ;
        char cpart7[19] ;
        char cpart8[19] ;
        char cpart9[19] ;
        char cpart10[19] ;
        char cpart11[19] ;
        char cpart12[19] ;
        char cpart13[19] ;
        char cpart14[19] ;
        char cpart15[19] ;
        char cpart16[19] ;
        } idx_rec  ;

        memset( t_target,'\0',strlen(t_target));
        memset( t_idxname,'\0',strlen(t_idxname));
        memset( t_cpart , '\0', strlen( t_cpart )) ;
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
        memset( idx_rec.cpart1 , '\0', strlen( idx_rec.cpart1 )) ;
        memset( idx_rec.cpart2 , '\0', strlen( idx_rec.cpart2 )) ;
        memset( idx_rec.cpart3 , '\0', strlen( idx_rec.cpart3 )) ;
        memset( idx_rec.cpart4 , '\0', strlen( idx_rec.cpart4 )) ;
        memset( idx_rec.cpart5 , '\0', strlen( idx_rec.cpart5 )) ;
        memset( idx_rec.cpart6 , '\0', strlen( idx_rec.cpart6 )) ;
        memset( idx_rec.cpart7 , '\0', strlen( idx_rec.cpart7 )) ;
        memset( idx_rec.cpart8 , '\0', strlen( idx_rec.cpart8 )) ;
        memset( idx_rec.cpart9 , '\0', strlen( idx_rec.cpart9 )) ;
        memset( idx_rec.cpart10 , '\0', strlen( idx_rec.cpart10 )) ;
        memset( idx_rec.cpart11 , '\0', strlen( idx_rec.cpart11 )) ;
        memset( idx_rec.cpart12 , '\0', strlen( idx_rec.cpart12 )) ;
        memset( idx_rec.cpart13 , '\0', strlen( idx_rec.cpart13 )) ;
        memset( idx_rec.cpart14 , '\0', strlen( idx_rec.cpart14 )) ;
        memset( idx_rec.cpart15 , '\0', strlen( idx_rec.cpart15 )) ;
        memset( idx_rec.cpart16 , '\0', strlen( idx_rec.cpart16 )) ;

    idx_cnt = 0 ;

    memset(curs_string,'\0',strlen(curs_string));

    strcpy ( curs_string, " SELECT idxname, sysindexes.owner, sysindexes.tabid, systables.tabname, " ) ;
    strcat ( curs_string, " idxtype, clustered, " ) ;
    strcat ( curs_string, " part1, part2, part3, part4, part5, part6, " ) ;
    strcat ( curs_string, " part7, part8, part9, part10, part11, part12, " ) ;
    strcat ( curs_string, " part13, part14, part15, part16, levels, leaves, " ) ;
    strcat ( curs_string, " nunique, clust " ) ;
    strcat ( curs_string, " FROM sysindexes, systables " ) ;
    strcat ( curs_string, " WHERE systables.tabid = sysindexes.tabid  " ) ;

    if ( incl_sys_int == 0 )
       {
           strcat ( curs_string, " AND systables.tabid > 99 ORDER BY sysindexes.idxname " ) ;
       }
    else
       {
           strcat ( curs_string, " ORDER BY sysindexes.idxname " ) ;
       }

   $PREPARE idx_prep FROM $curs_string ;

   $DECLARE idx_cur CURSOR FOR idx_prep ;

      $OPEN idx_cur;

    while(1)
        {
	$FETCH idx_cur INTO 
               $idx_rec.idxname, $idx_rec.owner, 
               $idx_rec.tabid,
               $idx_rec.tabname,
               $idx_rec.idxtype,
               $idx_rec.clustered,
               $idx_rec.part1, $idx_rec.part2, $idx_rec.part3,
               $idx_rec.part4, $idx_rec.part5, $idx_rec.part6,
               $idx_rec.part7, $idx_rec.part8, $idx_rec.part9,
               $idx_rec.part10, $idx_rec.part11, $idx_rec.part12,
               $idx_rec.part13, $idx_rec.part14, $idx_rec.part15,
               $idx_rec.part16, $idx_rec.levels, $idx_rec.leaves,
               $idx_rec.nunique, $idx_rec.clust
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

            trim_idxname ( idx_rec.idxname );

            fprintf( idx_file_ptr, "<TR> \
<TD ALIGN=LEFT VALIGN=BASELINE WIDTH=110> <A NAME=\"%s\"</A>  <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</A> </TD> \
<TD ALIGN=LEFT WIDTH=50> %s </TD> \
<TD ALIGN=LEFT WIDTH=110> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</A> </TD> \
<TD ALIGN=RIGHT WIDTH=50> %d </TD> \
<TD ALIGN=LEFT WIDTH=50> %s </TD> \
<TD ALIGN=LEFT WIDTH=50> %s </TD> \
<TD ALIGN=LEFT WIDTH=110> </TD> \
</TR>\n",t_idxname, t_db_name, tbl_file_name, t_idxname, idx_rec.idxname, 
idx_rec.owner, 
t_db_name, tbl_file_name, t_tabname, t_tabname, idx_rec.tabid, idx_rec.idxtype, idx_rec.clustered ) ; 


            if ( idx_rec.part1 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart1
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part1 ;
                 }
      
            if ( idx_rec.part2 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart2
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part2 ;
                 }
            if ( idx_rec.part3 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart3
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part3 ;
                 }
            if ( idx_rec.part4 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart4
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part4 ;
                 }
            if ( idx_rec.part5 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart5
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part5 ;
                 }
            if ( idx_rec.part6 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart6
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part6 ;
                 }
            if ( idx_rec.part7 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart7
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part7 ;
                 }
            if ( idx_rec.part8 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart8
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part8 ;
                 }
            if ( idx_rec.part9 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart9
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part9 ;
                 }
            if ( idx_rec.part10 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart10
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part10 ;
                 }
            if ( idx_rec.part11 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart11
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part11 ;
                 }
            if ( idx_rec.part12 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart12
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part12 ;
                 }
            if ( idx_rec.part13 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart13
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part13 ;
                 }
            if ( idx_rec.part14 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart14
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part14 ;
                 }
            if ( idx_rec.part15 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart15
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part15 ;
                 }
            if ( idx_rec.part16 > 0 ) 
                 {
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart16
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part16 ;
                 }
    
            if ( strlen ( idx_rec.idxname ) > 0 )
              {
               if ( last_tabid != idx_rec.tabid ) 
                  {
                    trim_tabname ( idx_rec.tabname );
/*
                    fprintf( idx_file_ptr, "</TABLE>\n");
                    fprintf( idx_file_ptr, "<TABLE >\n");
*/
                    if ( ref_ptr_int == 2 )
                       {
                         strcpy ( tbl_file_name, t_tabname ) ;
                       }
                    else
                       {
                         strcpy ( tbl_file_name, "table" ) ;
                       }
                  }


              ++idx_cnt ;

              
    	      if (  strlen ( idx_rec.cpart1  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart1 );
                  memset( idx_rec.cpart1 , '\0', strlen( idx_rec.cpart1 )) ;
                  strcpy( idx_rec.cpart1, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD ALIGN=LEFT VALIGN=BASELINE WIDTH=110>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart1) ; 
                 }

    	      if (  strlen ( idx_rec.cpart2  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart2 );
                  memset( idx_rec.cpart2 , '\0', strlen( idx_rec.cpart2 )) ;
                  strcpy( idx_rec.cpart2, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart2) ; 
                 }

    	      if (  strlen ( idx_rec.cpart3  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart3 );
                  memset( idx_rec.cpart3 , '\0', strlen( idx_rec.cpart3 )) ;
                  strcpy( idx_rec.cpart3, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart3) ; 
                 }

    	      if (  strlen ( idx_rec.cpart4  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart4 );
                  memset( idx_rec.cpart4 , '\0', strlen( idx_rec.cpart4 )) ;
                  strcpy( idx_rec.cpart4, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart4) ; 
                 }

    	      if (  strlen ( idx_rec.cpart5  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart5 );
                  memset( idx_rec.cpart5 , '\0', strlen( idx_rec.cpart5 )) ;
                  strcpy( idx_rec.cpart5, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart5) ; 
                 }

    	      if (  strlen ( idx_rec.cpart6  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart6 );
                  memset( idx_rec.cpart6 , '\0', strlen( idx_rec.cpart6 )) ;
                  strcpy( idx_rec.cpart6, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart6) ; 
                 }

    	      if (  strlen ( idx_rec.cpart7  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart7 );
                  memset( idx_rec.cpart7 , '\0', strlen( idx_rec.cpart7 )) ;
                  strcpy( idx_rec.cpart7, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart7) ; 
                 }

    	      if (  strlen ( idx_rec.cpart8  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart8 );
                  memset( idx_rec.cpart8 , '\0', strlen( idx_rec.cpart8 )) ;
                  strcpy( idx_rec.cpart8, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart8) ; 
                 }

    	      if (  strlen ( idx_rec.cpart9  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart9 );
                  memset( idx_rec.cpart9 , '\0', strlen( idx_rec.cpart9 )) ;
                  strcpy( idx_rec.cpart9, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart9) ; 
                 }

    	      if (  strlen ( idx_rec.cpart10  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart10 );
                  memset( idx_rec.cpart10 , '\0', strlen( idx_rec.cpart10 )) ;
                  strcpy( idx_rec.cpart10, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart10) ; 
                 }

    	      if (  strlen ( idx_rec.cpart11  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart11 );
                  memset( idx_rec.cpart11 , '\0', strlen( idx_rec.cpart11 )) ;
                  strcpy( idx_rec.cpart11, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart11) ; 
                 }

    	      if (  strlen ( idx_rec.cpart12  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart12 );
                  memset( idx_rec.cpart12 , '\0', strlen( idx_rec.cpart12 )) ;
                  strcpy( idx_rec.cpart12, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart12) ; 
                 }

    	      if (  strlen ( idx_rec.cpart13  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart13 );
                  memset( idx_rec.cpart13 , '\0', strlen( idx_rec.cpart13 )) ;
                  strcpy( idx_rec.cpart13, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart13) ; 
                 }

    	      if (  strlen ( idx_rec.cpart14  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart14 );
                  memset( idx_rec.cpart14 , '\0', strlen( idx_rec.cpart14 )) ;
                  strcpy( idx_rec.cpart14, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart14) ; 
                 }

    	      if (  strlen ( idx_rec.cpart15  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart15 );
                  memset( idx_rec.cpart15 , '\0', strlen( idx_rec.cpart15 )) ;
                  strcpy( idx_rec.cpart15, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart15) ; 
                 }

    	      if (  strlen ( idx_rec.cpart16  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart16 );
                  memset( idx_rec.cpart16 , '\0', strlen( idx_rec.cpart16 )) ;
                  strcpy( idx_rec.cpart16, t_cpart );
                  fprintf( idx_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart16) ; 
                 }
              }
              memset( idx_rec.idxname , '\0', strlen( idx_rec.idxname )) ;
              memset( idx_rec.tabname , '\0', strlen( idx_rec.tabname )) ;
              memset( t_tabname , '\0', strlen( t_tabname )) ;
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
              memset( idx_rec.cpart1 , '\0', strlen( idx_rec.cpart1 )) ;
              memset( idx_rec.cpart2 , '\0', strlen( idx_rec.cpart2 )) ;
              memset( idx_rec.cpart3 , '\0', strlen( idx_rec.cpart3 )) ;
              memset( idx_rec.cpart4 , '\0', strlen( idx_rec.cpart4 )) ;
              memset( idx_rec.cpart5 , '\0', strlen( idx_rec.cpart5 )) ;
              memset( idx_rec.cpart6 , '\0', strlen( idx_rec.cpart6 )) ;
              memset( idx_rec.cpart7 , '\0', strlen( idx_rec.cpart7 )) ;
              memset( idx_rec.cpart8 , '\0', strlen( idx_rec.cpart8 )) ;
              memset( idx_rec.cpart9 , '\0', strlen( idx_rec.cpart9 )) ;
              memset( idx_rec.cpart10 , '\0', strlen( idx_rec.cpart10 )) ;
              memset( idx_rec.cpart11 , '\0', strlen( idx_rec.cpart11 )) ;
              memset( idx_rec.cpart12 , '\0', strlen( idx_rec.cpart12 )) ;
              memset( idx_rec.cpart13 , '\0', strlen( idx_rec.cpart13 )) ;
              memset( idx_rec.cpart14 , '\0', strlen( idx_rec.cpart14 )) ;
              memset( idx_rec.cpart15 , '\0', strlen( idx_rec.cpart15 )) ;
              memset( idx_rec.cpart16 , '\0', strlen( idx_rec.cpart16 )) ;
              last_tabid = idx_rec.tabid;
        }  /* end while */

}
disp_usage()
{
	fprintf(stderr, "\n\tUsage: html_indexes database output-file   [1 or 2]    [1]\n\n" ) ;
	fprintf(stderr, "\t\t1 = reference all tables to \"database.table.html\"\n\t\t  - all tables are referenced in one big HTML file\n\n" ) ;
	fprintf(stderr, "\t\t2 = reference tables to individual table files \n\t\t  - each table is documented in a separate HTML file\n\n" ) ;
	fprintf(stderr, "\t\t[NULL-or-non-zero number] This second number if other than NULL include systables\n\n" ) ;
}

/*******************************************************************************/
