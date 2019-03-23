/*
********************************************************************************
     PROGRAM:  cr_table.ec 
 DESCRIPTION:  Creates a table creation script.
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
         $Log: cr_table.ec,v $
         Revision 1.1  1997-06-01 12:22:37-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/

$ include "inx_lib.h" ;

$ include "cnvt_type.h" ;

/*******************************************************************************/

int ref_ptr_int;
long tab_cnt ;
long col_cnt ;
long con_cnt ;
long idx_cnt ;

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    if ( argc < 5 )
	{
	disp_usage();
	exit(1);
    }

    memset(db_space,'\0',strlen(db_space));
    memset( db_name,'\0',strlen(db_name));
    memset( tblname,'\0',strlen(tblname));
    memset( t_fe,'\0',strlen(t_fe));
    memset( t_ne,'\0',strlen(t_ne));

    strcpy ( db_space, argv[1] ) ;
    strcpy (  db_name, argv[2] ) ;
    strcpy (  tblname, argv[3] ) ;
    strcpy (     t_fe, argv[4] ) ;
    strcpy (     t_ne, argv[5] ) ;

    f_ext = atoi( t_fe );

    n_ext = atoi( t_ne );

    trim_db_name();    

    trim_tabname( tblname );    

    loop_table();

    $CLOSE database;

    exit(1);
}

/*******************************************************************************/
int loop_table()
{
    $ char table_name[19];
    $ int table_id ;

    $ char prep_string[501] ;

	EXEC SQL database $db_name;
	EXEC SQL CONNECT TO $db_name ;

	memset(prep_string,'\0',strlen(prep_string));
	memset( table_name,'\0',strlen(table_name));
	table_id=0;

	strcpy ( table_name, tblname ) ;

	strcpy ( prep_string, " SELECT tabname, tabid FROM" ) ;
	strcat ( prep_string, " systables" ) ;
	strcat ( prep_string, " WHERE tabname = " ) ;
	strcat ( prep_string, "\042" ) ;
	strcat ( prep_string, tblname ) ;
	strcat ( prep_string, "\042" ) ;

	EXEC SQL PREPARE prep_stabs FROM :prep_string ;

	EXEC SQL DECLARE tabcurs CURSOR FOR prep_stabs ; 

	tab_cnt = 0;

	EXEC SQL OPEN tabcurs ;

	while(1)
	{
	  $ FETCH tabcurs INTO $table_name, $table_id ;

		if ( sqlca.sqlcode == 0 ) 
			{
			display_columns(table_id);
			}
		else
			{
			EXEC SQL CLOSE tabcurs ;
			break;
			}
	}
	return(1);

}
/*******************************************************************************/
disp_usage()
{
fprintf(stderr, "\n\tUsage: cr_table dbspace database table-name fext next\n" ) ;
fprintf(stderr, "\n\twhere:\n\n" ) ;
fprintf(stderr, "\tcr_table\t\t- This program\n" ) ;
fprintf(stderr, "\tdbspace\t\t\t- Name of a dbspace to create the table in\n" ) ;
fprintf(stderr, "\tdatabase\t\t- Name of a data base to create the table in\n" ) ;
fprintf(stderr, "\ttable-name\t\t- Name of the table to create\n" ) ;
fprintf(stderr, "\tfext\t\t\t- First Extent integer\n" ) ;
fprintf(stderr, "\tnext\t\t\t- Next Extent integer\n\n" ) ;
fflush( stdout ) ;
}
/*******************************************************************************/
int display_columns( table_id )
$ int  table_id;
{
    $ char table_name[19];
    $ char colname[19];
    $ int coltype = 0;
    $ int collength = 0;
    $ int colno = 0;

    int  t_len = 0;
    int  i     = 0;
    int  j     = 0;
    int  ttl_col_len = 0 ;
    char lock_mode[5];

    $ int row_size = 0;
    $ int columns_cnt = 0;

    $ char tab_owner[9] ;
    $ char lock_level;

    memset(colname,'\0',strlen(colname));
    memset(ct_str,'\0',strlen(ct_str));
    memset(t_colname,'\0',strlen(t_colname));
    memset(tab_owner,'\0',strlen(tab_owner));
    memset(lock_mode,'\0',strlen(lock_mode));

    $SELECT count(*) INTO $columns_cnt FROM syscolumns 
      WHERE tabid = $table_id ;

    /* $SELECT rowsize, fextsize, nextsize , owner, locklevel */

    $SELECT rowsize, owner, locklevel
       INTO $row_size, $tab_owner, $lock_level
       FROM systables
      WHERE tabid = $table_id ;

    $DECLARE syscols CURSOR FOR 
      SELECT colname, coltype, collength, colno
        FROM syscolumns 
       WHERE tabid = $table_id
       ORDER BY colno ;

       $OPEN syscols ;

        fprintf( stdout, "{ \"%s:%s\" }\n", t_db_name, t_tabname );
	fflush( stdout ) ;

        fprintf( stdout, "create table \"%s\".%s \n\(\n", tab_owner,t_tabname );
	fflush( stdout ) ;

        col_cnt=0;

        while(1)
             {

	     $FETCH syscols INTO $colname, $coltype, $collength, $colno  ;

	     if ( sqlca.sqlcode != 0 ) 
                {
                 $CLOSE syscols; 
                 if ( col_cnt > 0 )
                    {
			 switch ( lock_level ) {
				case 102: strcpy( lock_mode , "PAGE"); /* B */
				break;
				case 120: strcpy( lock_mode , "PAGE"); /* P */
				break;
				case 122: strcpy( lock_mode , "ROW");  /* R */
				break;
				default:  strcpy( lock_mode , "ROW");
				break;
				}

                fprintf( stdout, "%c IN %s EXTENT SIZE %d  NEXT SIZE %d LOCK MODE %s ; \n", 41, db_space, f_ext, n_ext, lock_mode );
/*
                fprintf( stdout, "\n{ Table %s Total Row Size: %d Bytes }\n", t_tabname, ttl_col_len );
*/
		     	  return(1);
                     }
                }
             else
                {
                   ++col_cnt ;
		   ttl_col_len+=collength;
                   convert_type (coltype, collength);

                   trim_colname( colname );

			if ( col_cnt != columns_cnt )
			   {
/*
                	   fprintf( stdout, " { %3d } %-20s %s , \n", colno, t_colname,  ct_str );
*/
                	   fprintf( stdout, " %-20s %s , \n", t_colname,  ct_str );
			   }
			else
			   {
/*
                   	   fprintf( stdout, " { %3d } %-20s %s \n", colno, t_colname,  ct_str );
*/
                   	   fprintf( stdout, " %-20s %s \n", t_colname,  ct_str );
			   }

                   memset(colname,'\0',strlen(colname));
                   memset(ct_str,'\0',strlen(ct_str));
                }

              }  /* end while */
	return(1);
}
