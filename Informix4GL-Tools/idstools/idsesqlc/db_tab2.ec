/*
        db_tab2.ec: Prints table information for a data base.

   Original Author: INFORMIX Software Corporation 

          Modified: Tim Schaefer

        To compile:     UNIX: make -f db_tab2.mk
                    WIN95/NT: esql cnvt_type.ec db_tab2.ec -o db_tab2.exe

          Usage: db_tab2 data-base table 

 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:41-04 $
      $Locker:  $
         $Log: db_tab2.ec,v $
         Revision 1.1  1997-06-01 12:22:41-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/
#include <stdio.h>

$ include "cnvt_type.h" ;

main( argc, argv, env )
int argc;
char **argv;
char **env;
{

    if ( argc <= 1 )
        {
        disp_usage();
        exit(0);
        }

    strcpy ( db_name,  argv[1] ) ;
    strcpy ( tblname,  argv[2] ) ;

    $ database $db_name;

    dsptbls();

    $ close database;

    printf("\n");

    exit(1);
}

dsptbls()
{
    $char tabnm[19];
    $long tabid;

    $declare systabs_cur cursor for 
      select tabname, tabid 
        from systables 
       where tabname = $tblname 
       order by tabname;

    $open systabs_cur;

    if(sqlca.sqlcode != 0 )
      {
       exit(1);
      }

    while(1)
        {
	$fetch systabs_cur into $tabnm, $tabid;
        if(sqlca.sqlcode != 0 )
          {
	    $CLOSE systabs_cur ;
	    $FREE systabs_cur ;
	    return(1);
	  }
	printf("Table: %s  tabid[%d]", tabnm, tabid);
	dspcols(tabid);
	}
}

/*******************************************************************************/
dspcols(tbl_id)
$ int tbl_id;
{
    $ char colname[18];
    $ int coltype;
    $ int collength ;
    $ int colno;
    $ int row_size ;

    int ttl_bytes = 0; 

    int rtypwd = 0;
    int rtypsz = 0;

    int ttl_rwd = 0 ;
    int ttl_msz = 0 ;

    memset(colname,'\0',strlen(colname));
    memset(ct_str,'\0',strlen(ct_str));

    $ declare syscols_cur cursor for 
       select colname, coltype, collength, colno
         from syscolumns 
	 where tabid = $tbl_id
	order by colno
	;

    $ declare rowsize_cur cursor for select rowsize from systables where tabid = $tbl_id;

    $ open syscols_cur ;
        if( sqlca.sqlcode != 0 )
          {
	    $CLOSE syscols_cur ;
	    $FREE syscols_cur ;
	    return(1);
	  }

    printf("\n%3s %-20s %-4s %-6s %s\n","No", "Column","Type", "Length", "Represented As" );

    while(1)
        {
	$ fetch syscols_cur into $colname, $coltype, $collength, $colno ;

        if( sqlca.sqlcode != 0 )
          {
	    $close syscols_cur ;
	    $FREE syscols_cur ;

    		$ OPEN rowsize_cur;

		$ fetch rowsize_cur INTO $row_size ;

    		$ CLOSE rowsize_cur;

    		$ FREE rowsize_cur;

/*
		ttl_rwd+=rtypwd;
		ttl_msz+=rtypsz;
*/

		printf("%-18s Row Size: %4d   Char Bytes: %d  Min Sizes: %d\n\n", " ", row_size, ttl_rwd, ttl_msz  ); 


	    return(1);
	  }
        convert_type (coltype, collength);
	
        rtypwd = 0 ;

        rtypwd = rtypwidth( coltype, collength );
        rtypsz = rtypmsize( coltype, collength );
	
	printf("%3d %-20s %4d %6d %s\n", colno, colname, coltype, rtypwd, ct_str );

	ttl_bytes+=rtypwd;

	ttl_rwd+=rtypwd;
	ttl_msz+=rtypsz;

        memset(colname,'\0',strlen(colname));
        memset(ct_str,'\0',strlen(ct_str));
	}
}
disp_usage()
{
	printf("Usage:	db_tab2 data-base-name table-name\n");
	printf("	where\n");
	printf("	data-base-name -	is the name of a valid data base\n");
	printf("	table-name     -	is the name of a valid table\n");
	printf("\nThis program produces a table listing for one table\n");
}
