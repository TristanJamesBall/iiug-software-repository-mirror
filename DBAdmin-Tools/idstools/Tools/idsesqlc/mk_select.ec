/*
 ----------------------------------------------------------------------------
     PROGRAM:  mk_select.ec 
 DESCRIPTION:  Creates a EC-language SELECT statement from a table description.  
               Requires ESQL/C and an Informix data base engine.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
     CREATED:  Mon Oct 21 14:33:17 EDT 1996
 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-06 21:09:57-04 $
      $Locker:  $
         $Log: mk_select.ec,v $
         Revision 1.1  1997-06-06 21:09:57-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/
$ include "cnvt_type.h" ;

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    if ( argc <= 2 )
       {
	printf("\n\tUsage: mk_select database table [ > output-file ]\n\n" ) ;
	exit(-1) ;
       }

    strcpy ( dbname,  argv[1] ) ;
    strcpy ( tblname,  argv[2] ) ;

    $database $dbname;

    dsptbls();
    $close database;
    printf("\n");
    exit(1);
}

dsptbls()
{
    $char tabnm[19];
    $long tabid;

    $declare systabs cursor for select tabname, tabid from systables 
             where tabname = $tblname order by tabname;
    $open systabs;

    if( sqlca.sqlcode != 0 )
	{
	return(1);
	}

    while(1)
        {
	$fetch systabs into $tabnm, $tabid;
    	if( sqlca.sqlcode != 0 )
		{
		return(1);
		}
	dspcols(tabid);
        printf("FROM %s \;\n", tblname );
	}
}

dspcols(tabid)
$int tabid;
{
    $char colname[19];
    char t_colname[19];
    $int coltype, collength, colno;
    char *rtypname();
    int cnv_coltype = 0 ;
    int t_len = 0 ;
    int i  = 0 ;
    int col_cnt = 0; 

    memset(t_colname,'\0',strlen(t_colname));
    memset(colname,'\0',strlen(colname));
    memset(ct_str,'\0',strlen(ct_str));

    $declare syscols cursor for select colname, coltype, collength, colno
        from syscolumns where tabid = $tabid;
    $open syscols;
    if( sqlca.sqlcode != 0 )
	{
	return(1);
	}

    printf("SELECT \n");

    while(1)
        {
	$fetch syscols into $colname, $coltype, $collength, $colno;

        ++col_cnt;
    	if( sqlca.sqlcode != 0 )
		{
    		$close syscols;
		$free syscols ;
	    	return(1);
		}

        convert_type (coltype, collength);

        if ( coltype >= 256 )  
           {
            cnv_coltype = coltype - 256 ;
           }
        else
           {
            cnv_coltype = coltype ;
           }


    t_len = strlen( colname );
 
    for ( i = 0 ; i <= t_len ; i++ )
        {
         if ( colname[i] == ' ' )
            {
            t_colname[i] = '\0';
            break;
            }
         else
            {
            t_colname[i] = colname[i];
            }
        }

        if ( col_cnt == 1 )
           {
           printf("\t%s\n", t_colname ); 
           }
        else
           {
           printf("\t, %s\n", t_colname ); 
           }

        memset(t_colname,'\0',strlen(t_colname));
        memset(colname,'\0',strlen(colname));
        memset(ct_str,'\0',strlen(ct_str));
        }
}
