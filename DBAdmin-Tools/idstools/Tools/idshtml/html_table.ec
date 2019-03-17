/*
********************************************************************************
     PROGRAM:  htmltab.ec 
 DESCRIPTION:  Creates an HTML Document showing table information for a table in 
               a data base.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
********************************************************************************
  ----------------------------------------------------------------------------
                               RCS Information
  ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: informix $
       $State: Exp $
        $Date: 1999/07/09 16:41:07 $
      $Locker:  $
         $Log: html_table.ec,v $
         Revision 1.1  1999/07/09 16:41:07  informix
         Initial revision

  ---------------------------------------------------------------------------
                         Copyright (C) 1996, Tim Schaefer 
  ----------------------------- All Rights Reserved -------------------------  
*/

$ include "html_lib.h" ;

/*******************************************************************************/

int ref_ptr_int;
char ref_ptr_chr[2];
long tab_cnt ;
long col_cnt ;
long con_cnt ;
long idx_cnt ;

$char owner[9];
$char created[21] ;
$char tabtype[2];
$char tabname[20];
$char locklevel[2];
$int fextsize ;
$int nextsize ;

main( argc, argv, env )
int argc;
char **argv;
char **env;
{

    if ( argc < 4 )
	{
	disp_usage();
	exit(-1);
        }

    strcpy ( db_name,  argv[1] ) ;
    strcpy ( tblname,  argv[2] ) ;
    strcpy ( tbl_file_name,  argv[3] ) ;
    strcpy ( ref_ptr_chr,  argv[4] ) ;

    ref_ptr_int = atoi(ref_ptr_chr);

    /* fprintf( stderr, "Using  [%s] [%s] [%s]\n", db_name, tblname, tbl_file_name ); */

    if (( tbl_file_ptr=fopen(tbl_file_name,"w")) == NULL )
	{
	fprintf( stderr, "Cannot open file [%s]\n", tbl_file_name );
        disp_usage();
        exit(-1);
        }

    $database $db_name;

    trim_db_name();    

    trim_tabname( tblname );    

    if ( ref_ptr_int == 2 )
       {
         strcpy( title_string,  t_db_name  ) ;
         strcat( title_string,  "."  ) ;
         strcat( title_string,  t_tabname  ) ;
         strcat( title_string, " Table Listing"   ) ;
         prt_header( tbl_file_ptr );
         prt_body_top( tbl_file_ptr );
       }

    loop_table();

    if ( ref_ptr_int == 2 )
       {
         prt_trailer( tbl_file_ptr );
       }

    $CLOSE database;

    exit(1);
}

/*******************************************************************************/
int loop_table()
{
    $char table_name[19];
    $long tabid;

    memset(tabname,'\0',strlen(tabname));
    memset(owner,'\0',strlen(owner));
    memset(tabtype,'\0',strlen(tabtype));
    memset(locklevel,'\0',strlen(locklevel));

    $DECLARE systabs_cur CURSOR FOR 
      SELECT tabname, tabid, owner, created, tabtype, locklevel, fextsize, nextsize 
        FROM systables 
       WHERE tabname = $tblname 
    ORDER BY tabname;

       $OPEN systabs_cur;

    tab_cnt=0;
    while(1)
        {
	  $FETCH systabs_cur INTO $table_name, $tabid, $owner, $created, $tabtype, $locklevel, $fextsize, $nextsize ;

	      if ( sqlca.sqlcode != 0 ) 
                 {
                   $CLOSE systabs_cur ;
		   break;
                 }
           trim_tabname( table_name );

	   display_columns(table_name, tabid);
           display_indexes(table_name, tabid ) ;
           display_constraints(table_name, tabid) ;
	}
}
/*******************************************************************************/
disp_usage()
{
	fprintf(stderr, "\n\tUsage: html_table database table-name output-file [1 or 2]\n\n" ) ;
	fprintf(stderr, "\t\t1 = reference all tables to \"database.table.html\"\n\t\t  - all tables are referenced in one big HTML file\n\n" ) ;
	fprintf(stderr, "\t\t2 = reference tables to individual table files \n\t\t  - each table is documented in a separate HTML file\n\n" ) ;
}
/*******************************************************************************/
int display_columns(table_name, table_id)
char table_name[19];
$int  table_id;
{
    $ char colname[19];
    $ int coltype = 0;
    $ int collength = 0;
    $ int colno = 0;
    $ int tbl_row_size = 0 ;

    int  t_len = 0;
    int  i     = 0;
    int  j     = 0;
    int  ttl_col_len = 0 ;

    memset(colname,'\0',strlen(colname));
    memset(ct_str,'\0',strlen(ct_str));
    memset(t_colname,'\0',strlen(t_colname));

    $DECLARE syscols CURSOR FOR 
      SELECT colname, coltype, collength, colno
        FROM syscolumns 
       WHERE tabid = $table_id
       ORDER BY colno ;

       $OPEN syscols ;

        trim_tabname ( table_name );

        EXEC SQL SELECT rowsize
                   INTO $tbl_row_size
                   FROM systables
                  WHERE tabid = $table_id ;

        fprintf( tbl_file_ptr, "\n\n<A NAME=\"%s\"</A>\n", t_tabname );

        fprintf( tbl_file_ptr, "<TABLE ALIGN=CENTER WIDTH=\"100%%\" >\n");   
        fprintf( tbl_file_ptr, "<TR><TH ALIGN=CENTER COLSPAN=5> <H2>%s.%s</H2> </TH></TR>\n", t_db_name, t_tabname );
        fprintf( tbl_file_ptr, "<TR><TH ALIGN=CENTER COLSPAN=5 TD VALIGN=BASELINE ><TABLE> <TR> <TD><B> tabid</B> %d </TD> \
<TD><B> owner</B> %s </TD> <TD><B> created</B> %s </TD> </TR> <TR> <TD><B> tabtype</B> %s </TD> <TD><B> locklevel</B> %s </TD> \
<TD><B> fextsize</B> %d <B>nextsize</B> %d </TD> </TR> </TABLE> </TR>\n", table_id, owner, created, tabtype, locklevel, fextsize, nextsize );
        fprintf( tbl_file_ptr, "<TR> \
<TH ALIGN=LEFT WIDTH=30>%3s</TH> \
<TH ALIGN=LEFT WIDTH=120>%-20s</TH> \
<TH ALIGN=LEFT WIDTH=50>%-10s</TH> \
<TH ALIGN=LEFT WIDTH=\"100%%\">%-s</TH> </TR>\n","No", "Column","Type", "Represented As" );
        col_cnt=0;
        while(1)
             {

	     $FETCH syscols INTO $colname, $coltype, $collength, $colno  ;

	     if ( sqlca.sqlcode != 0 ) 
                {
                     $CLOSE syscols; 
                     if ( col_cnt > 0 )
                        {
                          fprintf( tbl_file_ptr, "<TR> \
<TD ALIGN=LEFT ></TD> \
<TD ALIGN=RIGHT><FONT SIZE=-1> Row Size </FONT> </TD> \
<TD ALIGN=RIGHT> %d </TD> \
<TD ALIGN=LEFT WIDTH=\"100%%\"> <FONT SIZE=-1> ( from systables ) </FONT> </TD> </TR>\n", tbl_row_size );
                          fprintf( tbl_file_ptr, "</TABLE>\n");   
                        }
		     return;
                }
             else
                {
                   ++col_cnt ;
		   ttl_col_len+=collength;
                   convert_type (coltype, collength);

                   trim_colname( colname );

                   fprintf( tbl_file_ptr, "<TR> \
<TD ALIGN=RIGHT WIDTH=30>%3d</TD> \
<TD ALIGN=LEFT  WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> \
<TD ALIGN=RIGHT WIDTH=50>%-10d</TD> \
<TD ALIGN=LEFT  WIDTH=\"100%%\">%s</TD> \
</TR>\n", colno, t_db_name, t_colname, colname, coltype, ct_str );

                   memset(colname,'\0',strlen(colname));
                   memset(ct_str,'\0',strlen(ct_str));
                }
              }  /* end while */
}
/******************************************************************************/
int display_indexes(table_name, table_id )
$char table_name[19];
$int  table_id;
{
    long last_tabid = 0 ;
    
    int t_len = 0; 
    int i     = 0; 
    int j     = 0; 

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

     strcpy ( idx_file_name, "index" ) ;

   $DECLARE idx_cur CURSOR FOR
     SELECT sysindexes.idxname, 
            sysindexes.owner, 
            sysindexes.tabid, 
            sysindexes.idxtype, 
            sysindexes.clustered,
            sysindexes.part1, 
            sysindexes.part2, 
            sysindexes.part3, 
            sysindexes.part4, 
            sysindexes.part5, 
            sysindexes.part6,
            sysindexes.part7, 
            sysindexes.part8, 
            sysindexes.part9, 
            sysindexes.part10, 
            sysindexes.part11, 
            sysindexes.part12,
            sysindexes.part13, 
            sysindexes.part14, 
            sysindexes.part15, 
            sysindexes.part16, 
            sysindexes.levels, 
            sysindexes.leaves,
            sysindexes.nunique, 
            sysindexes.clust
       FROM sysindexes
      WHERE sysindexes.tabid =  $table_id

      ORDER BY sysindexes.idxname ;

      $OPEN idx_cur;

    trim_tabname ( table_name ); 

    idx_cnt=0;

    while(1)
        {
	$FETCH idx_cur INTO 
               $idx_rec.idxname, $idx_rec.owner, 
               $idx_rec.tabid,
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
                       fprintf( tbl_file_ptr, "</TABLE>\n");   
                     }
	    	  return;
               }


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

                trim_idxname ( idx_rec.idxname );

		if ( idx_cnt == 0 )
		   {
    		     fprintf( tbl_file_ptr, "<BR>\n<TABLE ALIGN=CENTER>\n");
    		     fprintf( tbl_file_ptr, "<TR>\
<TH ALIGN=LEFT WIDTH=120>%s</TH> \
<TH ALIGN=LEFT WIDTH=50>%s</TH> \
<TH ALIGN=LEFT WIDTH=120>%s</TH> \
<TH ALIGN=LEFT WIDTH=50>%s</TH> \
<TH ALIGN=LEFT WIDTH=50>%s</TH> \
<TH ALIGN=LEFT WIDTH=50>%s</TH> \
<TH ALIGN=LEFT WIDTH=120>%s</TH> </TR>\n", "Index", "Owner", "Table", "Tabid ","Type", "Clustered", "Columns" );
		   }

              ++idx_cnt ;
              fprintf( tbl_file_ptr, "<TR> \
<TD ALIGN=LEFT WIDTH=120> <A NAME=\"%s\"</A> <A HREF=\"%s.index.html#%s\" TARGET=\"indexFrame\">%s</A> </TD> \
<TD ALIGN=LEFT WITH=50>%s</TD> \
<TD ALIGH=LEFT WIDTH=120> <A HREF=\"%s.index.html#%s\" TARGET=\"indexFrame\">%s</A> </TD> \
<TD ALIGN=LEFT WITH=50>%d</TD> \
<TD ALIGN=LEFT WITH=50>%s</TD> \
<TD ALIGN=LEFT WITH=50>%s</TD> \
<TD ALIGN=LEFT WITH=120> </TD> \
</TR>\n", 
t_idxname, t_db_name, t_idxname, t_idxname, 
idx_rec.owner, 
t_db_name, t_idxname, t_tabname, idx_rec.tabid, idx_rec.idxtype, idx_rec.clustered, " " ) ; 

    	      if (  strlen ( idx_rec.cpart1  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart1 );
                  memset( idx_rec.cpart1 , '\0', strlen( idx_rec.cpart1 )) ;
                  strcpy( idx_rec.cpart1, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> \
<TD>  </TD> \
<TD>  </TD> \
<TD>  </TD> \
<TD>  </TD> \
<TD>  </TD> \
<TD>  </TD> \
<TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart1) ; 
                 }

    	      if (  strlen ( idx_rec.cpart2  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart2 );
                  memset( idx_rec.cpart2 , '\0', strlen( idx_rec.cpart2 )) ;
                  strcpy( idx_rec.cpart2, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> \
<TD> </TD> \
<TD> </TD>  \
<TD> </TD> \
<TD> </TD> \
<TD> </TD> \
<TD> </TD> \
<TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart2) ; 
                 }

    	      if (  strlen ( idx_rec.cpart3  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart3 );
                  memset( idx_rec.cpart3 , '\0', strlen( idx_rec.cpart3 )) ;
                  strcpy( idx_rec.cpart3, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart3) ; 
                 }

    	      if (  strlen ( idx_rec.cpart4  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart4 );
                  memset( idx_rec.cpart4 , '\0', strlen( idx_rec.cpart4 )) ;
                  strcpy( idx_rec.cpart4, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart4) ; 
                 }

    	      if (  strlen ( idx_rec.cpart5  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart5 );
                  memset( idx_rec.cpart5 , '\0', strlen( idx_rec.cpart5 )) ;
                  strcpy( idx_rec.cpart5, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart5) ; 
                 }

    	      if (  strlen ( idx_rec.cpart6  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart6 );
                  memset( idx_rec.cpart6 , '\0', strlen( idx_rec.cpart6 )) ;
                  strcpy( idx_rec.cpart6, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart6) ; 
                 }

    	      if (  strlen ( idx_rec.cpart7  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart7 );
                  memset( idx_rec.cpart7 , '\0', strlen( idx_rec.cpart7 )) ;
                  strcpy( idx_rec.cpart7, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart7) ; 
                 }

    	      if (  strlen ( idx_rec.cpart8  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart8 );
                  memset( idx_rec.cpart8 , '\0', strlen( idx_rec.cpart8 )) ;
                  strcpy( idx_rec.cpart8, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart8) ; 
                 }

    	      if (  strlen ( idx_rec.cpart9  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart9 );
                  memset( idx_rec.cpart9 , '\0', strlen( idx_rec.cpart9 )) ;
                  strcpy( idx_rec.cpart9, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart9) ; 
                 }

    	      if (  strlen ( idx_rec.cpart10  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart10 );
                  memset( idx_rec.cpart10 , '\0', strlen( idx_rec.cpart10 )) ;
                  strcpy( idx_rec.cpart10, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart10) ; 
                 }

    	      if (  strlen ( idx_rec.cpart11  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart11 );
                  memset( idx_rec.cpart11 , '\0', strlen( idx_rec.cpart11 )) ;
                  strcpy( idx_rec.cpart11, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart11) ; 
                 }

    	      if (  strlen ( idx_rec.cpart12  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart12 );
                  memset( idx_rec.cpart12 , '\0', strlen( idx_rec.cpart12 )) ;
                  strcpy( idx_rec.cpart12, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart12) ; 
                 }

    	      if (  strlen ( idx_rec.cpart13  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart13 );
                  memset( idx_rec.cpart13 , '\0', strlen( idx_rec.cpart13 )) ;
                  strcpy( idx_rec.cpart13, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart13) ; 
                 }

    	      if (  strlen ( idx_rec.cpart14  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart14 );
                  memset( idx_rec.cpart14 , '\0', strlen( idx_rec.cpart14 )) ;
                  strcpy( idx_rec.cpart14, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart14) ; 
                 }

    	      if (  strlen ( idx_rec.cpart15  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart15 );
                  memset( idx_rec.cpart15 , '\0', strlen( idx_rec.cpart15 )) ;
                  strcpy( idx_rec.cpart15, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart15) ; 
                 }

    	      if (  strlen ( idx_rec.cpart16  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart16 );
                  memset( idx_rec.cpart16 , '\0', strlen( idx_rec.cpart16 )) ;
                  strcpy( idx_rec.cpart16, t_cpart );
                  fprintf( tbl_file_ptr, "<TR> <TD> </TD> <TD> </TD>  <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD>  </TD> <TD ALIGN=LEFT WIDTH=120> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TD> </TR>\n", t_db_name, t_cpart, idx_rec.cpart16) ; 
                 }
              }
              memset( idx_rec.idxname , '\0', strlen( idx_rec.idxname )) ;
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
/******************************************************************************/

int display_constraints(table_name, table_id)
$char table_name[19];
$int  table_id;
{
    $ struct { 
               long constrid ;
               char constrname[19] ;
               char owner[9] ;
               long tabid ;
               char constrtype[2] ;
               char idxname[19] ;
               char colname[19] ;
               char tabname[19] ;
             } sysc_rec ;

    int t_len    = 0;
    int i        = 0;
    int j        = 0;

  con_cnt = 0 ;
  sysc_rec.constrid = 0;
  memset( sysc_rec.constrname , '\0', strlen( sysc_rec.constrname )) ;
  memset( sysc_rec.owner , '\0', strlen( sysc_rec.owner )) ;
  sysc_rec.tabid = 0;
  memset( sysc_rec.constrtype , '\0', strlen( sysc_rec.constrtype )) ;
  memset( sysc_rec.idxname    , '\0', strlen( sysc_rec.idxname    )) ;
  memset( sysc_rec.colname    , '\0', strlen( sysc_rec.colname    )) ;
  memset( sysc_rec.tabname    , '\0', strlen( sysc_rec.tabname    )) ;
  memset( t_idxname,'\0',strlen(t_idxname));
  memset( t_constrname , '\0', strlen( t_constrname )) ;


 $DECLARE syscons_cur CURSOR FOR
   SELECT sysconstraints.constrid , 
          sysconstraints.constrname , 
          sysconstraints.owner , 
          sysconstraints.tabid , 
          sysconstraints.constrtype , 
          sysconstraints.idxname ,
          syscolumns.colname ,
          systables.tabname 
     FROM sysconstraints, systables, syscolumns, sysindexes
    WHERE sysconstraints.tabid = $table_id
      AND sysindexes.idxname = sysconstraints.idxname
      AND constrtype != 'N' 
      AND syscolumns.tabid = $table_id
      AND sysindexes.tabid = $table_id
      AND systables.tabid = $table_id
      AND syscolumns.colno in ( sysindexes.part1 , sysindexes.part2 ,
            sysindexes.part3 , sysindexes.part4 , sysindexes.part5 ,
            sysindexes.part6 , sysindexes.part7 , sysindexes.part8 ,
            sysindexes.part9 , sysindexes.part10 , sysindexes.part11 ,
            sysindexes.part12 , sysindexes.part13 , sysindexes.part14 ,
            sysindexes.part15 , sysindexes.part16 )
    ORDER BY 
	   sysconstraints.constrtype,
	   sysconstraints.constrname,
	   sysconstraints.idxname ;

  $OPEN syscons_cur; 

  while(1)
       {
        $FETCH syscons_cur INTO 
	          $sysc_rec.constrid
	        , $sysc_rec.constrname
	        , $sysc_rec.owner
	        , $sysc_rec.tabid
	        , $sysc_rec.constrtype
	        , $sysc_rec.idxname
	        , $sysc_rec.colname
	        , $sysc_rec.tabname
                ; 

	    if( sqlca.sqlcode != 0 )
		{
    		$CLOSE syscons_cur;
              
                if ( con_cnt > 0 )
                   {
                     fprintf( tbl_file_ptr, "</TABLE>\n");   
                   }
	    	return;
		}

              ++con_cnt;
            if ( sysc_rec.constrid > 0 )
              {
              if ( con_cnt == 1 )
                 {
              fprintf( tbl_file_ptr, "<BR>\n<TABLE ALIGN=CENTER>\n");
              fprintf( tbl_file_ptr, "<TR> \
<TH></TH> \
<TH></TH> \
<TH></TH> \
<TH></TH> \
<TH></TH> \
<TH></TH> </TR>\n" );
              fprintf( tbl_file_ptr, "<TR> \
<TH>Constraint Id </TH> \
<TH>Name</TH> \
<TH>Owner</TH> \
<TH>Tabid</TH> \
<TH>Type</TH> \
<TH>Index </TH> <TH> Column </TH> </TR>\n" );
                 }

              trim_tabname( sysc_rec.tabname );
              trim_idxname( sysc_rec.idxname );
              trim_constra( sysc_rec.constrname );
              trim_colname( sysc_rec.colname );

              fprintf( tbl_file_ptr, "<TR>\
 <TD>%d</TH>\
 <TH> <A NAME=\"%s\"> <A HREF=\"%s.constr.html#%s\" TARGET=\"indexFrame\">%s</TH>\
 <TH>%s</TH>\
 <TH> <A HREF=\"%s.list.html#%s\" TARGET=\"listFrame\" >%d</A> </TH>\
 <TH>%s</TH>\
 <TH> <A NAME=\"%s\"> <A HREF=\"%s.index.html#%s\" TARGET=\"indexFrame\">%s</A> </TH>\
 <TH> <A NAME=\"%s\"> <A HREF=\"%s.ccx.html#%s\" TARGET=\"ccxFrame\">%s</A> </TH>\
 </TR>\n", 
sysc_rec.constrid , 
t_constrname, t_db_name, t_constrname, sysc_rec.constrname, 
sysc_rec.owner , 
t_db_name, t_tabname, sysc_rec.tabid, 
sysc_rec.constrtype , 
t_idxname, t_db_name, t_idxname, sysc_rec.idxname , 
t_colname, t_db_name, t_colname, sysc_rec.colname ) ;
              }
              sysc_rec.constrid = 0;
              memset( sysc_rec.constrname , '\0', strlen( sysc_rec.constrname )) ;
              memset( sysc_rec.owner , '\0', strlen( sysc_rec.owner )) ;
              sysc_rec.tabid = 0;
              memset( sysc_rec.constrtype , '\0', strlen( sysc_rec.constrtype )) ;
              memset( sysc_rec.idxname    , '\0', strlen( sysc_rec.idxname    )) ;
        }
}
