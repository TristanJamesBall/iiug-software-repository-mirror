/*
********************************************************************************
     PROGRAM:  html_constr.ec 
 DESCRIPTION:  Creates an HTML document showing constraints located in the 
               sysconstraints table.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
********************************************************************************
  ----------------------------------------------------------------------------
                               RCS Information
  ----------------------------------------------------------------------------
    $Revision: 1.2 $
      $Author: informix $
       $State: Exp $
        $Date: 1999/09/10 00:36:43 $
      $Locker:  $
         $Log: html_constr.ec,v $
         Revision 1.2  1999/09/10 00:36:43  informix
         Corrections and improvements.

         Revision 1.1  1999/07/09 16:40:32  informix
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
    strcpy ( constr_file_name,  argv[2] ) ;

    if (  argc >= 4 )
		{
    		strcpy ( ref_ptr_chr,  argv[3] ) ;
		}

    if (  argc >= 5 )
		{
    		strcpy ( incl_sys,  argv[4] ) ;
		}
	printf("1 - %s\n2 - %s\n3 - %s\n4 - %s\n", db_name, constr_file_name, ref_ptr_chr, incl_sys ) ;

    ref_ptr_int = atoi(ref_ptr_chr);

    if ( ( strlen( incl_sys ) > 0 ) && ( strlen( incl_sys ) < 2 ) )
       {
       incl_sys_int = atoi(incl_sys);
       }
    else
       {
       incl_sys_int = 0 ;
       }

    if (( constr_file_ptr=fopen(constr_file_name,"w")) == NULL )
	{
	fprintf( stderr, "Cannot open file [%s]\n", constr_file_name );
        disp_usage();
        exit(-1);
        }

    $database $db_name;

    trim_db_name();

    strcpy( title_string,  t_db_name  ) ;
    strcat( title_string, " Constraints Listing"   ) ;
    prt_header( constr_file_ptr );
    prt_body_top( constr_file_ptr );

    fprintf(constr_file_ptr, "<H2> %s Constraints </H2>\n", t_db_name );

    fprintf( constr_file_ptr, "<TABLE >\n");
    fprintf( constr_file_ptr, "<TR> \
<TH ALIGN=LEFT VALIGN=BASELINE WIDTH=110></TH> \
<TH></TH> \
<TH></TH> \
<TH></TH> \
<TH></TH> \
<TH></TH> </TR>\n" );
    fprintf( constr_file_ptr, "<TR> \
<TH ALIGN=LEFT WIDTH=40> Id </TH> \
<TH ALIGN=LEFT WIDTH=60>Name</TH> \
<TH ALIGN=LEFT WIDTH=40>Owner</TH> \
<TH ALIGN=LEFT WIDTH=40>Tabid</TH> \
<TH ALIGN=LEFT WIDTH=40>Type</TH> \
<TH ALIGN=LEFT WIDTH=110>Index </TH> </TR>\n" );

    display_constraints();
    fprintf( constr_file_ptr, "</TABLE>\n");   

    prt_trailer( constr_file_ptr );

    $CLOSE database;
    exit(1);
}
/******************************************************************************/

int display_constraints()
{
$char table_name[19];
$int  table_id;
    $ struct { 
        long constrid ;
        char constrname[19] ;
        char owner[9] ;
        long tabid ;
        char constrtype[2] ;
        char idxname[19] ;
        char tabname[19] ;
             } sysc_rec ;

    int cons_cnt = 0 ;
    int t_len    = 0;
    int i        = 0;
    int j        = 0;

    $char curs_string[1001] ;

  sysc_rec.constrid = 0;
  memset( sysc_rec.constrname , '\0', strlen( sysc_rec.constrname )) ;
  memset( sysc_rec.owner , '\0', strlen( sysc_rec.owner )) ;
  sysc_rec.tabid = 0;
  memset( sysc_rec.constrtype , '\0', strlen( sysc_rec.constrtype )) ;
  memset( sysc_rec.idxname    , '\0', strlen( sysc_rec.idxname    )) ;
  memset( t_idxname,'\0',strlen(t_idxname));
  memset( t_tabname , '\0', strlen( t_tabname )) ;

  memset(curs_string,'\0',strlen(curs_string));


   strcpy ( curs_string, " SELECT sysconstraints.constrid , " ) ;
   strcat ( curs_string, " sysconstraints.constrname , " ) ;
   strcat ( curs_string, " sysconstraints.owner , " ) ;
   strcat ( curs_string, " sysconstraints.tabid , " ) ;
   strcat ( curs_string, " sysconstraints.constrtype , " ) ;
   strcat ( curs_string, " sysconstraints.idxname ," ) ;
   strcat ( curs_string, " systables.tabname" ) ;
   strcat ( curs_string, " FROM sysconstraints, systables " ) ;
   strcat ( curs_string, " WHERE systables.tabid = sysconstraints.tabid " ) ;
   strcat ( curs_string, " AND constrtype != 'N' " ) ;

    if ( incl_sys_int == 0 )
       {
           strcat ( curs_string, " AND systables.tabid > 99 " ) ;
       }

   strcat ( curs_string, " ORDER BY " ) ;
   strcat ( curs_string, " sysconstraints.constrid " ) ;

 $PREPARE syscons_prep FROM $curs_string ;

 $DECLARE syscons_cur CURSOR FOR syscons_prep ;

 $OPEN syscons_cur ; 

  while(1)
       {
        $FETCH syscons_cur INTO 
	          $sysc_rec.constrid
	        , $sysc_rec.constrname
	        , $sysc_rec.owner
	        , $sysc_rec.tabid
	        , $sysc_rec.constrtype
	        , $sysc_rec.idxname
	        , $sysc_rec.tabname
                ; 

	    if( sqlca.sqlcode != 0 )
		{
    		$CLOSE syscons_cur;
              
	    	return;
		}

              ++cons_cnt;
            if ( sysc_rec.constrid > 0 )
              {
              trim_tabname( sysc_rec.tabname );
              trim_idxname( sysc_rec.idxname );
              trim_constra( sysc_rec.constrname );

                    if ( ref_ptr_int == 2 )
                       {
                         strcpy ( c_file_name, t_tabname ) ;
                       }
                    else
                       {
                         strcpy ( c_file_name, "table" ) ;
                       }
              fprintf( constr_file_ptr, "<TR> \
<TD ALIGN=RIGHT WIDTH=40>%d</TD> \
<TD ALIGN=LEFT WIDTH=60><A NAME=\"%s\"> </A> %s</TD> \
<TD ALIGN=LEFT WIDTH=40>%s</TD> \
<TD ALIGN=LEFT WIDTH=40> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\" >%d</A> %s </TD> \
<TD ALIGN=LEFT WIDTH=40>%s</TD> \
<TH ALIGN=LEFT WIDTH=110> <A HREF=\"%s.%s.html#%s\" TARGET=\"tableFrame\">%s</A> </TH> </TR>\n", sysc_rec.constrid , t_constrname, sysc_rec.constrname , sysc_rec.owner , t_db_name, c_file_name, t_tabname, sysc_rec.tabid, t_tabname, sysc_rec.constrtype, t_db_name, c_file_name, t_idxname, sysc_rec.idxname ) ;

              }
              sysc_rec.constrid = 0;
              memset( sysc_rec.constrname , '\0', strlen( sysc_rec.constrname )) ;
              memset( sysc_rec.owner , '\0', strlen( sysc_rec.owner )) ;
              sysc_rec.tabid = 0;
              memset( sysc_rec.constrtype , '\0', strlen( sysc_rec.constrtype )) ;
              memset( sysc_rec.idxname    , '\0', strlen( sysc_rec.idxname    )) ;
        }
}
/******************************************************************************/
disp_usage()
{
	fprintf(stderr, "\n\tUsage: html_constr database output-file [1 or 2]  [1]\n\n" ) ;
	fprintf(stderr, "\t\t1 = reference all tables to \"database.table.html\"\n\t\t  - all tables are referenced in one big HTML file\n\n" ) ;
	fprintf(stderr, "\t\t2 = reference tables to individual table files \n\t\t  - each table is documented in a separate HTML file\n\n" ) ;
	fprintf(stderr, "\t\t[NULL-or-non-zero number] This second number if other than NULL include systables\n\n" ) ;
}
