/*
 ----------------------------------------------------------------------------
     PROGRAM:  mk_flat_sql.ec 
 DESCRIPTION:  Creates a EC-language structure from a table description.  
               Requires ESQL/C and an Informix data base engine.
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
     CREATED:  Mon Oct 21 14:33:17 EDT 1996
        MAKE:  esql mk_flat_sql.ec cnvt_type.ec -o mk_flat_sql
 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-06 21:08:50-04 $
      $Locker:  $
         $Log: mk_flat_sql.ec,v $
         Revision 1.1  1997-06-06 21:08:50-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/

$ include "cnvt_type.h" ;

$ char t_tabname[19];

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    if ( argc <= 1 )
       {
	printf("\n\tUsage: mk_flat_sql database table [ > output-file ]\n\n" ) ;
	exit(-1) ;
       }

    strcpy ( db_name,  argv[1] ) ;
    strcpy ( tblname,  argv[2] ) ;

    $database $db_name;

    build_program();

    $close database;

    printf("\n");

    exit(1);
}

/******************************************************************************/

build_program()
{
    $char tabnm[19];
    $long tab_id;

    $declare systabs cursor for select tabname, tabid from systables 
             where tabname = $tblname order by tabname;

    $open systabs;

    if( sqlca.sqlcode != 0 )
	{
	return(1);
	}
    while(1)
        {
	$fetch systabs into $tabnm, $tab_id;
    	if( sqlca.sqlcode != 0 )
		{
		return(1);
		}

        gen_includes();

        printf ("\nEXEC SQL BEGIN DECLARE SECTION %c\n", 59 ); 

	gen_struct(tab_id);

        printf ( "\tchar db_name[20] %c\n", 59  ) ;

        printf ("\nEXEC SQL END   DECLARE SECTION %c\n", 59 );

        gen_main_hdr();

        gen_sql_curs(tab_id, tabnm);

	}
}

/******************************************************************************/
gen_includes()
{
 printf ("$ include sqltypes %c\n", 59 ) ;
 printf ("$ include decimal  %c\n", 59 ) ;
 printf ("%s\n", "#include <stdio.h>" ) ;
}
/******************************************************************************/
gen_main_hdr()
{
 printf ("%s%c argc, argv, env %c\n", "main", 40, 41 ) ;
 printf ("int argc%c\n", 59 ) ;
 printf ("char %c%cargv%c\n", 42,42,59 );
 printf ("char %c%cenv%c\n",  42,42,59 );
 printf ("%c\n\n", 123 ) ;
}

/******************************************************************************/


gen_sql_curs(tab_id, tabnm)
$int tab_id;
$ char tabnm[19];
{

$ char curs_str[126];
$ char curs_col[19];
$ int curs_col_no = 0;
$ int curs_coltype = 0;

int j = 0 ;
int i = 0 ;
char tabtmp[19];
char new_curs[40];
char chk_sqlca_str[125];

memset(tabtmp, '\0',strlen(tabtmp));
memset(chk_sqlca_str, '\0',strlen(chk_sqlca_str));
memset(new_curs, '\0',strlen(new_curs));
memset(curs_str, '\0',strlen(curs_str));
memset(curs_col, '\0',strlen(curs_col));

sprintf ( chk_sqlca_str, "\tif %c sqlca.sqlcode %c%c 0 %c %c return%c1%c%c %c\n", 40, 33, 61, 41, 123, 40, 41, 59, 125 ) ;

strcpy(curs_str, "\n\n\t$ declare " ) ;

i = 0;

/*
for ( j = 0 ; j <= strlen( tabnm ) ; ++j ) 
     {
     if ( tabnm[j] == 32 )
        {
        break;
        }
     else
        {
        tabtmp[i] = tabnm[j]  ;
        }
     ++i;
     }
*/

strcpy(new_curs, t_tabname   ) ;
strcat(new_curs, "_curs " ) ;
strcat(curs_str, new_curs ) ;
strcat(curs_str, " cursor for\n\tselect " ) ;

    $declare curs_cur cursor for select colname, colno, coltype
        from syscolumns where tabid = $tab_id
        order by colno ;

    $open curs_cur;

    if( sqlca.sqlcode != 0 )
	{
	return(1);
	}

    printf ("strcpy %c db_name,  argv[1] %c %c\n", 40, 41, 59 ) ;

    printf("$database $db_name %c\n\n", 59 ) ;

    printf("%s\n", curs_str ) ;

    j=0;
    while(1)
        {
	$fetch curs_cur into $curs_col, $curs_col_no, $curs_coltype ;

    	if( sqlca.sqlcode != 0 )
		{
    		$close curs_cur;
                break;
		}

        if ( j == 0 ) 
           {
           printf("\t %s \n", curs_col ) ;
           }
        else
           {
           printf("\t ,%s \n", curs_col ) ;
           }
        ++j;
        }

    printf("\tfrom %s %c\n", tabnm, 59 );

    printf("%c%c \n", 47, 42 );

    printf("\twhere \n"  );

    printf("\torder by \n"  );

    $open curs_cur;
    if( sqlca.sqlcode != 0 ) { return(1); }
    j=0;
    while(1)
        {
	$fetch curs_cur into $curs_col, $curs_col_no, $curs_coltype ;
    	if( sqlca.sqlcode != 0 )
		{
    		$close curs_cur;
                break;
		}
        if ( j == 0 ) 
           {
           printf("\t  %s \n", curs_col ) ;
           }
        else
           {
           printf("\t ,%s \n", curs_col ) ;
           }
        ++j;
        }

    printf("%c%c \n", 42, 47 );

    printf ("\t$open %s %c\n", new_curs, 59 );

    printf ("%s\n", chk_sqlca_str    );

    printf("\n\treset_vars%c%c %c\n\n", 40, 41, 59 ) ;

    printf ("\n\twhile%c1%c\n\t%c\n", 40, 41, 123 ) ;

    printf ("\t$fetch %s into \n", new_curs ) ;

    $open curs_cur;
    if( sqlca.sqlcode != 0 ) { return(1); }
    j=0;
    while(1)
        {
	$fetch curs_cur into $curs_col, $curs_col_no, $curs_coltype ;
    	if( sqlca.sqlcode != 0 )
		{
    		$close curs_cur;
		/* $free curs_cur; */
                break;
		}
        if ( j == 0 ) 
           {
           printf("\t  $%s \n", curs_col ) ;
           }
        else
           {
           printf("\t ,$%s \n", curs_col ) ;
           }
        ++j;
        }

    printf("%c\n", 59 ); 

    printf("%s\n\n", chk_sqlca_str    );

    printf("%s %c %c", "printf", 40, 34 );

/*	Here is where the printf statement is created	*/

    $open curs_cur;
    if( sqlca.sqlcode != 0 ) { return(1); }
    j=0;
    while(1)
        {
	$fetch curs_cur into $curs_col, $curs_col_no, $curs_coltype ;
    	if( sqlca.sqlcode != 0 )
		{
    		$close curs_cur;
		/* $free curs_cur; */
                break;
		}
        if ( curs_coltype == 0 ) 
           {
        	printf("%%10s ") ;
           }
        else
           {
        	printf("%%5d ") ;
           }
        ++j;
        }

    printf("%cn%c,\n", 92, 34  ) ;


    $open curs_cur;
    if( sqlca.sqlcode != 0 ) { return(1); }
    j=0;
    while(1)
        {
	$fetch curs_cur into $curs_col, $curs_col_no, $curs_coltype ;
    	if( sqlca.sqlcode != 0 )
		{
    		$close curs_cur;
		/* $free curs_cur; */
                break;
		}
        if ( j == 0 ) 
           {
           printf("\t  %s \n", curs_col ) ;
           }
        else
           {
           printf("\t ,%s \n", curs_col ) ;
           }
        ++j;
        }
    printf("%c %c\n", 41, 59 ) ;

    printf("\n\treset_vars%c%c %c\n\n", 40, 41, 59 ) ;

    printf("\t%c\n", 125 );

    printf("%c\n", 125 );

    printf("\n\nreset_vars%c%c%c\n", 40, 41, 123 ) ;

    $open curs_cur;
    if( sqlca.sqlcode != 0 ) { return(1); }
    j=0;
    while(1)
        {
	$fetch curs_cur into $curs_col, $curs_col_no, $curs_coltype ;
    	if( sqlca.sqlcode != 0 )
		{
    		$close curs_cur;
		/* $free curs_cur; */
                break;
		}
		if ( curs_coltype == 0 )
			{
           		printf("\t memset %c %20s,  %c%c0%c, strlen%c %20s %c%c %c    \n", 
			40, curs_col, 39, 92, 39,   40, curs_col, 41,41,59  ) ;
			}

		if ( curs_coltype != 0 )
			{
           		printf("\t %20s=0 %c    \n", curs_col, 59  ) ;
			}

        ++j;
        }

    printf("%c\n", 125 );

}

/******************************************************************************/

int gen_struct(t_tabid)
$int t_tabid;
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
    memset(t_tabname,'\0',strlen(t_tabname));


      $ select tabname
	  into $tabnm
          from systables 
         where tabid = $t_tabid ;

	trim_tabname( tabnm ) ;

        printf ("/* %s %d */\n", t_tabname, t_tabid  ); 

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
/*******************************************************************************/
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
