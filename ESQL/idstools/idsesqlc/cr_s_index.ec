/*
********************************************************************************
     PROGRAM:  cr_index.ec 
 DESCRIPTION:  Creates an HTML document of a data bases' index.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
********************************************************************************
 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:37-04 $
      $Locker:  $
         $Log: cr_s_index.ec,v $
         Revision 1.1  1997-06-01 12:22:37-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/

$ include "inx_lib.h" ;

$ include "cnvt_type.h" ;

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    if ( argc < 3 )
	{
	disp_usage();
	exit(1);
        }

    strcpy ( db_space,      argv[1] ) ;
    strcpy ( db_name,       argv[2] ) ;
    strcpy ( tblname,       argv[3] ) ;
    strcpy ( idx_name,      argv[4] ) ;

    $database $db_name;

    trim_db_name();

    display_index();

    $CLOSE database;

    fflush( stdout );
    fclose( stdout );

    exit(1); 
}
/*******************************************************************************/
int display_index()
{
    long last_tabid = 0 ;
    long idx_cnt = 0 ;
    
    $ char sel_str[501];

    int t_len = 0; 
    int i     = 0; 
    int j     = 0; 
    $ int index_count = 0 ;

    char getsacomma;
    char index_type[8];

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

	getsacomma=' ';
        memset( t_target,'\0',strlen(t_target));
        memset( t_idxname,'\0',strlen(t_idxname));
        memset( t_cpart , '\0', strlen( t_cpart )) ;
        memset( t_owner , '\0', strlen( t_owner )) ;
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

    /* fprintf(stdout, "{  db_space: %s data base: %s  table: %s } \n", db_space, t_db_name, tblname  ); */

	fprintf(stdout, "{  db_space: %s data base: %s  table: %s } \n", db_space, t_db_name, tblname  );

	strcpy( sel_str, " SELECT idxname, sysindexes.owner, " ) ;
	strcat( sel_str, " sysindexes.tabid, systables.tabname, " ) ;
	strcat( sel_str, " idxtype, clustered, " ) ;
	strcat( sel_str, " part1, part2, part3, part4, part5, part6, " ) ;
	strcat( sel_str, " part7, part8, part9, part10, part11, part12, " ) ;
	strcat( sel_str, " part13, part14, part15, part16, levels, leaves, " ) ;
	strcat( sel_str, " nunique, clust " ) ;
	strcat( sel_str, " FROM sysindexes, systables " ) ;
	strcat( sel_str, " WHERE systables.tabid = sysindexes.tabid  " ) ;
	strcat( sel_str, " AND systables.tabname = " ) ;
	strcat( sel_str, "\042"  ) ;
	strcat( sel_str, tblname  ) ;
	strcat( sel_str, "\042"  ) ;
	strcat( sel_str, " AND sysindexes.idxname = " ) ;
	strcat( sel_str, "\042"  ) ;
	strcat( sel_str, idx_name  ) ;
	strcat( sel_str, "\042"  ) ;
   	strcat( sel_str, " ORDER BY sysindexes.idxname " ) ;

	/* fprintf(stderr, "%s \n", sel_str ); */

	$PREPARE prep_sel FROM $sel_str ;

	$DECLARE idx_cur CURSOR FOR prep_sel ;

        $OPEN idx_cur;

         if( sqlca.sqlcode != 0 )
	     {
             $CLOSE idx_cur;
             $FREE idx_cur;
             return(1);
	     }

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

            /* fprintf( stdout, "sqlca.sqlcode: %d\n" , sqlca.sqlcode ); */

	    if ( sqlca.sqlcode != 0 ) 
               {
                  $CLOSE idx_cur;
                  $FREE  idx_cur;
                  if ( idx_cnt > 0 )
                     {
                       fprintf( stdout, "\n");
                     }
             	return(1);
               }

		if ( idx_rec.idxtype[0] == 85 )
			{
			strcpy( index_type ,"unique" );
			}
		else
			{
			strcpy( index_type ," " );
			}

	    index_count=0;

            trim_idxname ( idx_rec.idxname );
            trim_tabname ( idx_rec.tabname );
            trim_owner ( idx_rec.owner ); 

            fprintf( stdout, "create %s index \"%s\".%s on \"%s\".%s ( ",
		index_type, t_owner, t_idxname, t_owner, t_tabname );

            if ( idx_rec.part1 > 0 ) 
                 {
	     ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart1
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part1 ;
                 }
      
            if ( idx_rec.part2 > 0 ) 
                 {
	     ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart2
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part2 ;
                 }
            if ( idx_rec.part3 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart3
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part3 ;
                 }
            if ( idx_rec.part4 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart4
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part4 ;
                 }
            if ( idx_rec.part5 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart5
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part5 ;
                 }
            if ( idx_rec.part6 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart6
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part6 ;
                 }
            if ( idx_rec.part7 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart7
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part7 ;
                 }
            if ( idx_rec.part8 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart8
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part8 ;
                 }
            if ( idx_rec.part9 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart9
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part9 ;
                 }
            if ( idx_rec.part10 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart10
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part10 ;
                 }
            if ( idx_rec.part11 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart11
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part11 ;
                 }
            if ( idx_rec.part12 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart12
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part12 ;
                 }
            if ( idx_rec.part13 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart13
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part13 ;
                 }
            if ( idx_rec.part14 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart14
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part14 ;
                 }
            if ( idx_rec.part15 > 0 ) 
                 {
		 ++index_count;
                 EXEC SQL SELECT colname 
                            INTO $idx_rec.cpart15
                            FROM syscolumns
                           WHERE syscolumns.tabid = $idx_rec.tabid
                             AND syscolumns.colno = $idx_rec.part15 ;
                 }
            if ( idx_rec.part16 > 0 ) 
                 {
		 ++index_count;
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

                  }

              ++idx_cnt ;

		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
              
    	      if (  strlen ( idx_rec.cpart1  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart1 );
                  memset( idx_rec.cpart1 , '\0', strlen( idx_rec.cpart1 )) ;
                  strcpy( idx_rec.cpart1, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }

		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}

    	      if (  strlen ( idx_rec.cpart2  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart2 );
                  memset( idx_rec.cpart2 , '\0', strlen( idx_rec.cpart2 )) ;
                  strcpy( idx_rec.cpart2, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }

		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}

    	      if (  strlen ( idx_rec.cpart3  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart3 );
                  memset( idx_rec.cpart3 , '\0', strlen( idx_rec.cpart3 )) ;
                  strcpy( idx_rec.cpart3, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart4  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart4 );
                  memset( idx_rec.cpart4 , '\0', strlen( idx_rec.cpart4 )) ;
                  strcpy( idx_rec.cpart4, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart5  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart5 );
                  memset( idx_rec.cpart5 , '\0', strlen( idx_rec.cpart5 )) ;
                  strcpy( idx_rec.cpart5, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart6  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart6 );
                  memset( idx_rec.cpart6 , '\0', strlen( idx_rec.cpart6 )) ;
                  strcpy( idx_rec.cpart6, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart7  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart7 );
                  memset( idx_rec.cpart7 , '\0', strlen( idx_rec.cpart7 )) ;
                  strcpy( idx_rec.cpart7, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart8  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart8 );
                  memset( idx_rec.cpart8 , '\0', strlen( idx_rec.cpart8 )) ;
                  strcpy( idx_rec.cpart8, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart9  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart9 );
                  memset( idx_rec.cpart9 , '\0', strlen( idx_rec.cpart9 )) ;
                  strcpy( idx_rec.cpart9, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart10  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart10 );
                  memset( idx_rec.cpart10 , '\0', strlen( idx_rec.cpart10 )) ;
                  strcpy( idx_rec.cpart10, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart11  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart11 );
                  memset( idx_rec.cpart11 , '\0', strlen( idx_rec.cpart11 )) ;
                  strcpy( idx_rec.cpart11, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart12  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart12 );
                  memset( idx_rec.cpart12 , '\0', strlen( idx_rec.cpart12 )) ;
                  strcpy( idx_rec.cpart12, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart13  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart13 );
                  memset( idx_rec.cpart13 , '\0', strlen( idx_rec.cpart13 )) ;
                  strcpy( idx_rec.cpart13, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart14  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart14 );
                  memset( idx_rec.cpart14 , '\0', strlen( idx_rec.cpart14 )) ;
                  strcpy( idx_rec.cpart14, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart15  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart15 );
                  memset( idx_rec.cpart15 , '\0', strlen( idx_rec.cpart15 )) ;
                  strcpy( idx_rec.cpart15, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
		--index_count;
                 }
		if ( index_count > 1 )
			{
			getsacomma=',';
			}
		else
			{
			getsacomma=' ';
			}
    	      if (  strlen ( idx_rec.cpart16  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart16 );
                  memset( idx_rec.cpart16 , '\0', strlen( idx_rec.cpart16 )) ;
                  strcpy( idx_rec.cpart16, t_cpart );
                  fprintf( stdout, " %s %c " , t_cpart, getsacomma ) ; 
                 }

              fprintf( stdout, " %c in %s ;\n", 41, db_space );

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
	      index_count=0;

        }  /* end while */
	return(1);

}
disp_usage()
{
fprintf(stderr, "\n\tUsage: cr_index  db_space  database  table\n" ) ;
}

/*******************************************************************************/
