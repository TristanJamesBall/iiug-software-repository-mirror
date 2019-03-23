/*
        db_tab3.ec: This program returns the char-string value of the integer 
                    data-type for a column

   Original Author: INFORMIX Software Corporation 

          Modified: Tim Schaefer

        To compile:     UNIX: make -f db_tab3.mk
                    WIN95/NT: esql cnvt_type.ec db_tab3.ec -o db_tab3.exe
                              or
                              nmake -f db_tab3.mak

          Usage: db_tab3 data-base table column

 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:41-04 $
      $Locker:  $
         $Log: db_tab3.ec,v $
         Revision 1.1  1997-06-01 12:22:41-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/

$ include "cnvt_type.h" ;

$char tab_name[19];
$char col_name[19];

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    char *p;
    long dspcols();

    if ( argc < 3 )
        {
        disp_usage();
        exit(1);
        }

    strcpy ( dbenv,  argv[1] ) ;
    strcpy ( tab_name,  argv[2] ) ;
    strcpy ( col_name,  argv[3] ) ;

    $database $dbenv;

    dsptbls();

    $ close $dbenv ;

    printf("\n");
    exit(1);
}

dsptbls()
{
    $char tabnm[19];
    $long tab_id;

    $ declare systabs cursor for 
             select tabname, tabid from systables
             where tabname = $tab_name
             order by tabname;

    $ open systabs;

    $ fetch systabs into $tabnm, $tab_id;

    dspcols(tab_id) ;
}

dspcols(tab_id)
$ int tab_id;
{
    $ char colname[19];
    $ short coltype, collength, colno;
    long ret;
    int  numchars;
    char null_ind[9];

    char *rtypname();

    int ttl_bytes = 0; 
    int rtypwd = 0;

    strcpy( null_ind, "" );

    $ declare syscols cursor for 
              select colname, coltype, collength, colno
                from syscolumns  
               where tabid = $tab_id
                 and colname = $col_name
               order by colno
    ;

    $ open syscols;

    $ fetch syscols into $colname, $coltype, $collength, $colno;

        rtypwd = rtypwidth( coltype, collength );


    numchars = rtypwidth( coltype, collength  );

    convert_type (coltype, collength);
	
/*
    printf("%-20s %s", colname, ct_str );
*/
    printf("%5s%-4d %-20s %5d %6d %s\n", " ", colno, colname, coltype, rtypwd, ct_str );

    $CLOSE syscols ;
    $FREE syscols ;
}

disp_usage()
{
	printf("Usage:	db_tab3 data-base-name table-name column-name\n");
	printf("	where\n");
	printf("	data-base-name -	is the name of a valid data base\n");
	printf("	table-name     -	is the name of a valid table\n");
	printf("	column-name    -	is the name of a valid column\n");
	printf("\nThis program returns the char-string value of the integer data-type \nfor a column passed to it\n");
}
