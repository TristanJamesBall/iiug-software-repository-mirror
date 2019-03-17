/*
 ----------------------------------------------------------------------------
     PROGRAM:  mk_cstruct.ec 
 DESCRIPTION:  Creates a EC-language structure from a table description.  
               Requires ESQL/C and an Informix data base engine.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
     CREATED:  Mon Oct 21 14:33:17 EDT 1996
 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-06 21:08:50-04 $
      $Locker:  $
         $Log: mk_cstruct.ec,v $
         Revision 1.1  1997-06-06 21:08:50-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/

$ include "cnvt_type.h" ;

$  int t_tabid;
$ char t_tabname[19];

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    if ( argc <= 1 )
       {
	printf("\n\tUsage: mk_cstruct database table [ > output-file ]\n\n" ) ;
	exit(-1) ;
       }

    strcpy ( db_name,  argv[1] ) ;
    strcpy ( tblname,  argv[2] ) ;

    $database $db_name;

    dsptbls();

    $close database;

    printf("\n");

    exit(1);
}

int dsptbls()
{
    $char tabnm[19];

    $declare systabs cursor for 
      select tabname, tabid from systables 
       where tabname = $tblname order by tabname ;

    $open systabs;

    if( sqlca.sqlcode != 0 )
	{
	return(1);
	}
    while(1)
        {

	$fetch systabs into $tabnm, $t_tabid;

         if( sqlca.sqlcode != 0 )
	     {
		return(1);
	     }

    	if( sqlca.sqlcode == 0 )
		{
        	printf ("\n\n/* %-s tabid: %-8d */\n\n", tabnm, t_tabid );
        	printf ("%c struct %c\n", 36, 123 );
		gen_cols();
    		memset(t_tabname,'\0',strlen(t_tabname));
		trim_tabname( tabnm ) ;
        	printf ("%c %-s_rec %c\n\n", 125, t_tabname, 59  );
		}
	}
}

int gen_cols()
{
    $ char tabnm[19];
    $ char t_colname[19];
    $int t_coltype = 0 ;
    $int t_collength = 0 ;
    $int t_colno = 0 ;

    int cnv_coltype = 0 ;
    int t_len = 0 ;
    int i  = 0 ;
    int j  = 0 ;

    memset(t_colname,'\0',strlen(t_colname));
    memset(ct_str,'\0',strlen(ct_str));

    $declare syscols cursor for 
        select colname, coltype, collength, colno
        from syscolumns where tabid = $t_tabid ;

    $open syscols;
    if( sqlca.sqlcode != 0 )
	{
	return(0);
	}

    while(1)
        {
	$fetch syscols into $t_colname, $t_coltype, $t_collength, $t_colno;

    	if( sqlca.sqlcode != 0 )
		{
    		$close syscols;
		$free syscols;
        	printf ("\n");
		break ;
		}
	else {

        convert_type (t_coltype, t_collength);

        if ( t_coltype >= 256 )  
           {
            cnv_coltype = t_coltype - 256 ;
           }
        else
           {
            cnv_coltype = t_coltype ;
           }

        switch ( cnv_coltype ) {
        case  0 : 
                  printf(" %20s %s[%d] %c\n", "char", t_colname, t_collength+1, 59 ) ;
                  break;
        case  1 :
                  printf(" %20s %s %c\n", "short int", t_colname, 59 ) ;
                  break;
        case  2 :
                  printf(" %20s %s %c\n", "long int", t_colname, 59 ) ;
                  break;
        case  3 :
                  printf(" %20s %s %c\n", "float", t_colname, 59 ) ;
                  break;
        case  4 :
                  printf(" %20s %s %c\n", "float", t_colname, 59 ) ;
                  break;
        case  5 :
                msize = t_collength / 256;
                nsize = t_collength % 256;
                 if ( nsize == 255 || nsize <= 0 )
                   {
                    sprintf(ct_str , "decimal %c%d%c", 40,msize,41 );
                    }
                 else
                    {
                    sprintf(ct_str , "decimal %c%d,%d%c ", 40, msize, nsize, 41 );
                    }
                  printf(" %20s %s %c\n", ct_str, t_colname, 59 ) ;
                  break;
        case  6 :
                  printf(" %20s %s %c\n", "long int", t_colname, 59 ) ;
                  break;
        case  7 :
                  printf(" %20s %s %c\n", "date", t_colname, 59 ) ;
                  break;
        case  8 :
                msize = t_collength / 256 ;
                nsize = t_collength % 256 ;
                if ( nsize != 2 ) 
                   {
                   sprintf( ct_str , "decimal %c %d, ", 40, msize );
		   }
		else
		   {
                   sprintf( ct_str , "decimal %c %d, %d %c ", 40, msize, nsize, 41 );
                   }
                  printf(" %20s %s %c\n", ct_str, t_colname, 59 ) ;
                  break;
        case  9 :
                  printf(" undefined\n" ) ;
                  break;
        case 10 :
                  printf(" %20s %s %c\n", ct_str, t_colname, 59 ) ;
                  break;
        case 11 :
                  printf(" %20s %s %c\n", "loc_t", t_colname, 59 ) ;
                  break;
        case 12 :
                  printf(" %20s %s %c\n", "loc_t", t_colname, 59 ) ;
                  break;
        case 13 :
                  printf(" %20s %s[%d] %c\n", "char", t_colname, t_collength+1, 59 ) ;
                  break;
        case 14 :
                  printf(" %20s %s %c\n", ct_str, t_colname , 59 ) ;
                  break;
        case 15 :
                  printf(" %20s %s[%d] %c\n", "char", t_colname, t_collength+1, 59 ) ;
                  break;
        case 16 :
                  printf(" %20s %s[%d] %c\n", "char", t_colname, t_collength+1, 59 ) ;
                  break;
        default :
                  exit(1);
                               }

        memset(t_colname, '\0',strlen(t_colname));
        memset(ct_str,  '\0',strlen(ct_str));

        	}
        }
        fprintf( stdout, "\n" ) ;
        fflush( stdout ) ;
	return(1); 
}
int trim_tabname( f_tabname )
$char f_tabname[19];
{
      int i = 0;
      int j = 0;
      int t_len = 0;

      memset(t_tabname,'\0',strlen(t_tabname));

      t_len = strlen( f_tabname );
      for ( i = 0 ; i <= t_len ; i++ )
          {
           if ( f_tabname[i] != ' ' )
              {
              t_tabname[j] = f_tabname[i];
              ++j ;
              }
          }
      t_tabname[j] = '\0';

}
/*******************************************************************************/
