/*
********************************************************************************
     PROGRAM:  db_indexes.ec 
 DESCRIPTION:  Creates an HTML document of a data bases' indexes.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
********************************************************************************
 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:39-04 $
      $Locker:  $
         $Log: db_indexes.ec,v $
         Revision 1.1  1997-06-01 12:22:39-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/

$ include "inx_lib.h" ;

$ include "cnvt_type.h" ;

int srt_flag;
int sys_flag;
char srt_flag_char[2];
char sys_flag_char[2];

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    srt_flag = 0 ;
    sys_flag = 0 ;

    if ( argc <= 1 )
	{
	disp_usage();
	exit(1);
        }

    strcpy ( db_name,  argv[1] ) ;

	if ( argc > 2 )
		{
    		strcpy ( srt_flag_char,  argv[2] ) ;
    		srt_flag = atoi(srt_flag_char);
		}

	if ( argc > 3 )
		{
    		strcpy ( sys_flag_char,  argv[3] ) ;
    		sys_flag = atoi(sys_flag_char);
		}


    if ( srt_flag < 1 || srt_flag > 2 ) 
	{
    	srt_flag = 1 ;
        }

    if ( sys_flag != 0 ) 
	{
    	sys_flag = 1 ;
        }

    $database $db_name;

    rtoday(&i_date);
    rdatestr(i_date, today_date );

    trim_db_name();

    fprintf( stdout, "%25s Indexes for %s \n", " ", t_db_name);

	if ( sys_flag == 0 )
		{
		fprintf( stdout, "%-25s", "No System Tables " ) ;
		}

	if ( sys_flag != 0 )
		{
		fprintf( stdout, "%-25s", "System Tables Included" ) ;
		}

	if ( srt_flag == 1 )
		{
		fprintf( stdout, " Ordered By Index Name %20s %s\n", " ", today_date ) ;
		}

	if ( srt_flag == 2 )
		{
		fprintf( stdout, " Ordered By Table Name %20s %s\n", " ", today_date ) ;
		}


    fprintf( stdout, "===============================================================================\n" ) ; 

    fprintf( stdout, "%-20s %4s %5s \"%-s\".%-15s %-13s %-9s\n",
			"Index", "Type", "Tabid", "Owner", "Table", 
			"Columns", "Clustered" );

    fprintf( stdout, "===============================================================================\n" ) ; 

    display_indexes();

    $CLOSE database;

    exit(1);
}
/*******************************************************************************/
int display_indexes()
{
    long last_tabid = 0 ;
    long idx_cnt = 0 ;
    
    $ char sel_str[501];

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

        memset( sel_str,'\0',strlen(sel_str));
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


     strcpy( sel_str, "SELECT idxname, sysindexes.owner, sysindexes.tabid, " ) ;
     strcat( sel_str, " systables.tabname, " ) ;
     strcat( sel_str, " idxtype, clustered, " ) ;
     strcat( sel_str, " part1, part2, part3, part4, part5, part6, " ) ;
     strcat( sel_str, " part7, part8, part9, part10, part11, part12, " ) ;
     strcat( sel_str, " part13, part14, part15, part16, levels, leaves, " ) ;
     strcat( sel_str, " nunique, clust " ) ;
     strcat( sel_str, " FROM sysindexes, systables " ) ;
     strcat( sel_str, " WHERE systables.tabid = sysindexes.tabid  " ) ;

	if ( sys_flag == 0 )
		{
		strcat( sel_str, " AND systables.tabid > 99 " ) ;
		}

	if ( srt_flag == 1 )
		{
		strcat( sel_str, " ORDER BY sysindexes.idxname " ) ;
		}

	if ( srt_flag == 2 )
		{
		strcat( sel_str, " ORDER BY systables.tabname " ) ;
		}

	$ PREPARE prep_idx FROM $sel_str ;
	$ DECLARE idx_cur CURSOR FOR prep_idx ;

	$ OPEN idx_cur;

         if( sqlca.sqlcode != 0 )
	     {
             fprintf( stderr, "Error: error opening idx_cur\n");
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

	    if ( sqlca.sqlcode != 0 ) 
               {
                  $CLOSE idx_cur;
                  $FREE idx_cur;
                  if ( idx_cnt > 0 )
                     {
                       fprintf( stdout, "\n");
                     }
	    	  return(1);
               }

            trim_tabname ( idx_rec.tabname );
            trim_idxname ( idx_rec.idxname );

    		fprintf( stdout, "%-20s %4s %5d \"%-8s\".%-20s  %s\n",
			t_idxname, 
			idx_rec.idxtype, 
			idx_rec.tabid, 
			idx_rec.owner, 
			t_tabname, 
			idx_rec.clustered 
			) ; 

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
/*    
            if ( strlen ( idx_rec.idxname ) > 0 )
              {
*/

              ++idx_cnt ;
              
    	      if (  strlen ( idx_rec.cpart1  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart1 );
                  memset( idx_rec.cpart1 , '\0', strlen( idx_rec.cpart1 )) ;
                  strcpy( idx_rec.cpart1, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart2  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart2 );
                  memset( idx_rec.cpart2 , '\0', strlen( idx_rec.cpart2 )) ;
                  strcpy( idx_rec.cpart2, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart3  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart3 );
                  memset( idx_rec.cpart3 , '\0', strlen( idx_rec.cpart3 )) ;
                  strcpy( idx_rec.cpart3, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart4  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart4 );
                  memset( idx_rec.cpart4 , '\0', strlen( idx_rec.cpart4 )) ;
                  strcpy( idx_rec.cpart4, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart5  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart5 );
                  memset( idx_rec.cpart5 , '\0', strlen( idx_rec.cpart5 )) ;
                  strcpy( idx_rec.cpart5, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart6  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart6 );
                  memset( idx_rec.cpart6 , '\0', strlen( idx_rec.cpart6 )) ;
                  strcpy( idx_rec.cpart6, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart7  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart7 );
                  memset( idx_rec.cpart7 , '\0', strlen( idx_rec.cpart7 )) ;
                  strcpy( idx_rec.cpart7, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart8  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart8 );
                  memset( idx_rec.cpart8 , '\0', strlen( idx_rec.cpart8 )) ;
                  strcpy( idx_rec.cpart8, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart9  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart9 );
                  memset( idx_rec.cpart9 , '\0', strlen( idx_rec.cpart9 )) ;
                  strcpy( idx_rec.cpart9, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart10  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart10 );
                  memset( idx_rec.cpart10 , '\0', strlen( idx_rec.cpart10 )) ;
                  strcpy( idx_rec.cpart10, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart11  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart11 );
                  memset( idx_rec.cpart11 , '\0', strlen( idx_rec.cpart11 )) ;
                  strcpy( idx_rec.cpart11, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart12  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart12 );
                  memset( idx_rec.cpart12 , '\0', strlen( idx_rec.cpart12 )) ;
                  strcpy( idx_rec.cpart12, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart13  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart13 );
                  memset( idx_rec.cpart13 , '\0', strlen( idx_rec.cpart13 )) ;
                  strcpy( idx_rec.cpart13, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart14  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart14 );
                  memset( idx_rec.cpart14 , '\0', strlen( idx_rec.cpart14 )) ;
                  strcpy( idx_rec.cpart14, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart15  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart15 );
                  memset( idx_rec.cpart15 , '\0', strlen( idx_rec.cpart15 )) ;
                  strcpy( idx_rec.cpart15, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }

    	      if (  strlen ( idx_rec.cpart16  ) > 0 ) 
                 { 
                  trim_cpart ( idx_rec.cpart16 );
                  memset( idx_rec.cpart16 , '\0', strlen( idx_rec.cpart16 )) ;
                  strcpy( idx_rec.cpart16, t_cpart );
                  fprintf( stdout, "%55s %-20s \n", " ", t_cpart ) ;
                 }
/*
              }
*/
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
	return(1);

}
disp_usage()
{
fprintf(stderr, "\n\tUsage: db_indexes database 1-or-2 any-int \n\n" ) ;
fprintf(stderr, "\t       1 - order by indexes \n" ) ;
fprintf(stderr, "\t       2 - order by tables \n" ) ;
fprintf(stderr, "\t any-int - other than 1 will include system tables\n" ) ;
}

/*******************************************************************************/
