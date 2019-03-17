/*
        db_tab1.ec: Prints table information for a data base, except system
                    tables.

            Author: Tim Schaefer

        To compile:     UNIX: make -f db_tab1.mk
                    WIN95/NT: esql cnvt_type.ec db_tab1.ec -o db_tab1.exe

          Usage: db_tab1 data-base [any-int]
		 where
			any-int - is a number other than zero to include
				  system tables. Optional.

 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:40-04 $
      $Locker:  $
         $Log: db_tab1.ec,v $
         Revision 1.1  1997-06-01 12:22:40-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/
#include <stdio.h>

$include "cnvt_type.h" ;

$ char tabnm[19];
int sys_flag;
char sys_flag_char[2];

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    if ( argc <= 1 )
        {
        disp_usage();
        exit(1);
        }

    strcpy ( db_name,  argv[1] ) ;

    sys_flag = 0 ;

    if ( argc > 2 )
	{
	strcpy ( sys_flag_char,  argv[2] ) ;
	sys_flag = atoi(sys_flag_char);
	}

    $ database $db_name;

    dsptbls();

    $ close database;
    printf("\n\n");
    exit(1);
}

dsptbls()
{

$ long tab_id;

$ char sel_str[501];


    memset(sel_str,'\0',strlen(sel_str));
    memset(tabnm,'\0',strlen(tabnm));

    strcpy( sel_str, "select tabname, tabid from systables " ) ;

	if ( sys_flag == 0 )
		{
		strcat( sel_str, " where systables.tabid > 99 " ) ;
		}

    strcat( sel_str, " order by tabname " ) ;

    $ prepare prep_sel from $sel_str ;

    $ declare systabs_cur cursor for prep_sel ;

    $ open systabs_cur;

    tab_id = 0 ;

    while(1)
        {
	$ fetch systabs_cur into $tabnm, $tab_id;
	if ( sqlca.sqlcode != 0 )
	   {
	   $CLOSE systabs_cur ;
	   $FREE systabs_cur ;
	   break;
	   }
	printf("\n%4d %s\n", tab_id, tabnm);
	dspcols(tab_id);
	}
}


dspcols(tab_id)
$ int tab_id;
{
/*
 numchars = rtypwidth(col->sqltype, col->sqllen);
        printf("\t%-15s\t%d\n", col->sqlname, numchars);

*/
    $ char colname[18];
    $ int coltype, collength, colno, row_size ;

    int ttl_bytes = 0; 
    int rtypwd = 0;
    int rtypsz = 0;

    int ttl_rwd = 0 ;
    int ttl_msz = 0 ;

    memset(colname,'\0',strlen(colname));
    memset(ct_str,'\0',strlen(ct_str));

    $ declare syscols_cur cursor for select colname, coltype, collength, colno
        from syscolumns where tabid = $tab_id;
    $ OPEN syscols_cur;

    $ declare rowsize_cur cursor for select rowsize from systables where tabid = $tab_id;

    printf("%5s%-4s %-20s %5s %8s %s\n"," ","No", "Column","Type", "Char Len", "Represented As" );

    while(1)
        {
	$ fetch syscols_cur into $colname, $coltype, $collength, $colno;
	if ( sqlca.sqlcode != 0 ) 
		{
		$CLOSE syscols_cur ;

		$FREE syscols_cur ;

    		$ OPEN rowsize_cur;

		$ fetch rowsize_cur INTO $row_size ;

    		$ CLOSE rowsize_cur;

    		$ FREE rowsize_cur;

		printf("\t%s additional info:\n\tsystables Row Size: %4d   \n\tChar Bytes: %d  \n\tMin Sizes: %d\n\n", tabnm, row_size, ttl_rwd, ttl_msz  ); 

		return(1) ;

		}

        convert_type (coltype, collength);

        
        rtypsz = rtypmsize( coltype, collength );
	
        rtypwd = rtypwidth( coltype, collength );

	printf("%5s%-4d %-20s %5d %8d %s\n", " ", colno, colname, coltype, rtypwd, ct_str );
/*
	ttl_bytes+=collength;
	ttl_bytes+=rtypwd;
*/
	ttl_rwd+=rtypwd;
	ttl_msz+=rtypsz;

        memset(colname,'\0',strlen(colname));
        memset(ct_str,'\0',strlen(ct_str));

        }
}

disp_usage()
{
	printf("Usage:	db_tab1 data-base [any-int]       \n");
	printf("where\n");
	printf("  data-base  - is the name of a valid data base\n");
	printf("  any-int    - is any int other than 0 to include system tables\n");
	printf("\nThis program produces a table listing of each table in your data base\n");
}
