/* dbsavail.ec -
 */
/*
  RCS Header:
  -----------
  $Header: /home/art/SharedDocuments/Latest\040Art's\040Stuff/RCS/dbsavail.ec,v 1.15 2014/09/19 14:50:58 art Exp $

  RCS Log:
  --------
  $Log: dbsavail.ec,v $
  Revision 1.15  2014/09/19 14:50:58  art
  Added new option -u to report used KB instead of total KB.  Will work reasonably with -p
  as well reporting %used and %free.

  Revision 1.14  2014/09/14 16:58:49  art
  Expanded dbspace name from 32 to 128 characters.

  Revision 1.13  2014/09/02 00:46:51  art
  Fixed free and KB calculations once and for all!

  Revision 1.12  2013/12/24 17:12:57  art
  Fixed compile time warnings on HPUX.  Updated copyright notice.
  Added new option -p to print percent free instead of KB Free.

  Revision 1.11  2013/10/07 20:19:25  art
  Added include of string.h to eliminate compile time warning.

  Revision 1.10  2013/03/10 23:31:14  art
  Fixed RCS Tags.

  Revision 1.9  2013/03/10 23:29:43  art
  Fixed KB calculations.

  Revision 1.8  2013/02/18 20:25:49  art
  Added copyright statement.

  Revision 1.7  2012/12/19 17:38:27  art
  Fixed intermittent segv problem.  Uninitialized DECIMAL host vars used in calculations.

  Revision 1.6  2012/12/19 17:06:42  art
  Added support for temp sbspaces (ie correctly reporting space type).

  Revision 1.5  2012/12/18 16:59:37  art
  *** empty log message ***

  Revision 1.3  2000/12/04 22:39:19  kagel
  Fixed no stored procedure detection.

  Revision 1.2  1998/11/18 15:07:50  kagel
  Added rcs headers.


*/

static char RCSHeader[] = "$Header: /home/art/SharedDocuments/Latest\040Art's\040Stuff/RCS/dbsavail.ec,v 1.15 2014/09/19 14:50:58 art Exp $";
static char RCSCompile[] = "$cc: " __FILE__ " " __DATE__ " " __TIME__ " $";

#include <stdlib.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>

#include "getopt.h"  /* Not <getopt.h> need the delivered header. */

EXEC SQL INCLUDE sqlca;


int main( int argc, char **argv )
{
    EXEC SQL BEGIN DECLARE SECTION;
    string dbsname[129];
    dec_t total_size, free_size, used_size;
    dec_t used_pct, free_pct;
    dec_t total_k_size, free_k_size, used_k_size;
    char flag;
    int pagesize, bpagesz, basepage;
    int vers;
    float dbsavers;
    string procstr[65536];
    EXEC SQL END DECLARE SECTION;
    char tot_str[25], free_str[25], tmp[25];
    char tot_k_str[25], free_k_str[25];
    char return_str[2000];
    dec_t sum_size, sum_free, dec_const;
    dec_t sum_k_size, sum_k_free, sum_k_used;
    char ch;
    int ret = 1;
    float version = 3.2;
    char Copyright[1024];
    int do_percents = 0, do_used = 0;
    int first = 1;

    strcpy( Copyright, "Copyright 1998-2014 Art S. Kagel.\n" );

    while ((ch = getopt( argc, argv, "hpuV?" )) != EOF) {
	switch (ch) {
	case 'p':
	    do_percents = 1;
	    break;
	case 'u':
	    do_used = 1;
	    break;
	case 'V':
	    fprintf( stderr, "\n%s: %s\n", argv[0], Copyright );
	    exit( 0 );
	case 'h':
	    ret = 0;
	default:
	    fprintf( stderr,
		     "Usage: %s [-p] [-u] [-V] [-h]\n\t-p - print %%free (Default: KB Free).\n"
		     "\t-u - print KB Used or Percent Used instead of Total KB.\n"
		     "\t-V - print copyright notice.\n"
		     "\t-h - print usage.\n",
		     argv[0] );
	    exit( ret );
	}
    }

    EXEC SQL DATABASE sysmaster;
    if (sqlca.sqlcode) {
        fprintf( stderr,
		 "Error opening database: sqlcode: %d, ISAM: %d.\n",
		 sqlca.sqlcode,
		 sqlca.sqlerrd[1] );

        return sqlca.sqlcode;
    }

    EXEC SQL SELECT dbinfo( "version", "major" ) INTO :vers FROM systables WHERE tabid = 1;
    if (sqlca.sqlcode) {
        fprintf( stderr,
		 "Error fetching server version: sqlcode: %d, ISAM: %d.\n",
		 sqlca.sqlcode,
		 sqlca.sqlerrd[1] );

        return sqlca.sqlcode;
    }

    EXEC SQL EXECUTE FUNCTION dbsavail_vers() INTO :dbsavers;
    if ((sqlca.sqlcode == -674) || dbsavers != version)
	{
	    /* Stored procedure not there or older version, create latest and try again. */
	    EXEC SQL DROP FUNCTION dbsavail_vers();
	    EXEC SQL DROP PROCEDURE dbsavail();

	    if (vers >= 11) {
		snprintf( return_str,
			  sizeof return_str,
			  "    returning char(128) as dbname, char(1) as aflag, int as pagesize_kb, decimal(16,0) as total_size_pgs, \n"
			  "    decimal(16,0) as free_size_pgs, decimal(16, 0) as total_size_kb, decimal(16, 0)as free_size_kb, \n"
			  "    decimal(16, 0) as blob_page_sz, decimal(6,3) as free_pct, int as basepage, \n"
			  "    decimal(16, 0) as used_pgs, decimal(16, 0) as used_kb, decimal(6,3) as used_pct; \n" );
	    } else {
		snprintf( return_str,
			  sizeof return_str,
			  "    returning char(128), char(1), int, decimal(16,0), \n"
			  "    decimal(16,0), decimal(16, 0), decimal(16, 0), decimal(16, 0), \n"
			  "    decimal(6,3), int, decimal(16, 0), decimal(16, 0), decimal(6, 3); \n" );
	    }

	    snprintf( procstr,
		      sizeof procstr,
		      "create procedure dbsavail() \n"
		      "    %s\n"
		      "    \n"
		      "    define dbname char(128); \n"
		      "    define aflag char(1); \n"
		      "    define total_size, free_size decimal(16,0); \n"
		      "    define total_k_size, free_k_size decimal(16,0); \n"
		      "    define free_pct decimal(6,3); \n"
		      "    define temp, blob, sbspc smallint; \n"
		      "    define basepage, pagsizeK, blbpagesz, vers int; \n"
		      "    \n"
		      "    select pagesize into basepage from syschunks where chknum = 1; \n"
		      "    \n"
		      "    foreach \n"
		      "        select d.name, d.is_temp, d.is_blobspace, d.is_sbspace, %s blobpageK, \n"
		      "                sum(chksize) total_size, sum(nfree) free_size, %s pagsizeK, \n"
		      "              ((sum(nfree)::decimal(32,10) / sum(chksize)::decimal(32,10)) * 100.00)::decimal(6,3) free_pct \n"
		      "        into dbname, temp, blob, sbspc, pagsizeK, total_size, free_size, blbpagesz, free_pct \n"
		      "        from sysmaster:sysdbspaces d, sysmaster:syschunks c, \n"
		      "                sysmaster:sysdbstab t \n"
		      "        where d.dbsnum = c.dbsnum \n"
		      "          and c.dbsnum = t.dbsnum \n"
		      "        group by 1,2,3,4,5,8 \n"
		      "        order by free_size \n"
		      "        \n"
		      "        if (sbspc == 1 and temp == 1) then \n"
		      "            let aflag = 'U'; \n"
		      "        elif (sbspc == 1) then \n"
		      "            let aflag = 'S'; \n"
		      "        elif (temp == 1) then \n"
		      "            let aflag = 'T'; \n"
		      "        elif (blob == 1) then \n"
		      "            let aflag = 'B'; \n"
		      "        else \n"
		      "            let aflag = 'N'; \n"
		      "        end if \n"
		      "        \n"
		      "        let total_k_size = total_size * (basepage/1024); \n"
		      "        let free_k_size = free_size * (basepage/1024); \n"
		      "        \n"
		      "        return dbname, aflag, pagsizeK, total_size, free_size, total_k_size, free_k_size, blbpagesz, free_pct, basepage, (total_size - free_size), (total_k_size - free_k_size), (100.00 - free_pct) with resume; \n"
		      "    end foreach; \n"
		      "end procedure; \n",
		      return_str,
		      ((vers >= 10) ? "d.pagesize/1024" : "t.prtpage/1024"),
		      ((vers >= 10) ? "d.pagesize/1024" : "(select sh_pagesize/1024 from sysshmvals)") );
	    EXEC SQL EXECUTE IMMEDIATE :procstr;
	    if (sqlca.sqlcode) {
		fprintf( stderr,
			 "Error creating stored procedure: sqlcode: %d, ISAM: %d @%d.\n",
			 sqlca.sqlcode,
			 sqlca.sqlerrd[1],
			 sqlca.sqlerrd[4] );
		fprintf( stderr, "%s\n", procstr);

		return sqlca.sqlcode;
	    }

	    snprintf( procstr,
		      sizeof procstr,
		      "create function dbsavail_vers() returning smallfloat; "
		      "    return %f; end function;",
		      version );

	    EXEC SQL EXECUTE IMMEDIATE :procstr;
	    if (sqlca.sqlcode) {
		fprintf( stderr,
			 "Error creating version function: sqlcode: %d, ISAM: %d @%d.\n",
			 sqlca.sqlcode,
			 sqlca.sqlerrd[1],
			 sqlca.sqlerrd[4] );

		return sqlca.sqlcode;
	    }
	}

    EXEC SQL DECLARE fred CURSOR FOR execute procedure dbsavail();
    if (sqlca.sqlcode) {
        fprintf( stderr,
		 "Error declaring cursor(fred): sqlcode: %d, ISAM: %d.\n",
		 sqlca.sqlcode,
		 sqlca.sqlerrd[1] );

        return sqlca.sqlcode;
    }

    EXEC SQL OPEN fred;
    if (sqlca.sqlcode) {
        fprintf( stderr,
		 "Error opening cursor: sqlcode: %d, ISAM: %d.\n",
		 sqlca.sqlcode,
		 sqlca.sqlerrd[1] );

        return sqlca.sqlcode;
    }
    deccvint( 0, &sum_size );
    deccvint( 0, &sum_free );
    deccvint( 0, &total_size );
    deccvint( 0, &free_size );
    deccvint( 0, &sum_k_size );
    deccvint( 0, &sum_k_free );
    deccvint( 0, &total_k_size );
    deccvint( 0, &free_k_size );
    do {
        EXEC SQL FETCH fred
            INTO :dbsname, :flag, :bpagesz, :total_size, :free_size, :total_k_size,
	    :free_k_size, :pagesize, :free_pct, :basepage, :used_size, :used_k_size, :used_pct;
        if (sqlca.sqlcode == 0) {
	    if (first) {
		if (do_percents && !do_used)
		    printf( "\n%-18.18s   %s %dK %s   %dK %s    %-12s    %-12s\n",
			    "Dbspace", "Number", basepage/1024, "Pages", basepage/1024, "Pages Free", "Total KB", "Pct Free" );
		else if (do_percents && do_used)
		    printf( "\n%-18.18s   %s %dK %s   %dK %s    %-12s    %-12s\n",
			    "Dbspace", "Number", basepage/1024, "Pages", basepage/1024, "Pages Free", "Used %", "Pct Free" );
		else if (!do_percents && do_used)
		    printf( "\n%-18.18s   %s %dK %s   %dK %s    %-12s    %-12s\n",
			    "Dbspace", "Number", basepage/1024, "Pages", basepage/1024, "Pages Free", "Used KB", "Free KB" );
		else
		    printf( "\n%-18.18s   %s %dK %s   %dK %s    %-12s    %-12s\n",
			    "Dbspace", "Number", basepage/1024, "Pages", basepage/1024, "Pages Free", "Total KB", "Free KB" );
		printf( "%-18.18s   %-14s   %-13s    %-12s    %-12s\n",
			"------------------",
			"---------------",
			"-------------",
			"------------",
			"------------" );
		first = 0;
	    }
            dectoasc( &total_size, tmp, 12, 0 );
            ldchar( tmp, 12, tot_str );
            if ((ret = decadd( &total_size, &sum_size, &sum_size ))) {
                fprintf( stderr, "Error adding size: %d.\n", ret );
            }
            dectoasc( &free_size, tmp, 12, 0 );
            ldchar( tmp, 12, free_str );
            if ((ret = decadd( &free_size, &sum_free, &sum_free ))) {
                fprintf( stderr, "Error adding free: %d.\n", ret );
            }
	    if ((ret = decadd( &used_k_size, &sum_k_used, &sum_k_used ))) {
		fprintf( stderr, "Error adding size KB: %d.\n", ret );
	    }
	    if ((ret = decadd( &total_k_size, &sum_k_size, &sum_k_size ))) {
		fprintf( stderr, "Error adding size KB: %d.\n", ret );
	    }
	    if (do_used && !do_percents) {
		dectoasc( &used_k_size, tmp, 12, 0 );
	    } else if (do_used & do_percents) {
		dectoasc( &used_pct, tmp, 12, 2 );
	    } else {
		dectoasc( &total_k_size, tmp, 12, 0 );
	    }
            ldchar( tmp, 12, tot_k_str );
	    if (do_percents) {
		dectoasc( &free_pct, tmp, 12, 2 );
	    } else {
		dectoasc( &free_k_size, tmp, 12, 0 );
	    }
            ldchar( tmp, 12, free_k_str );
            if ((ret = decadd( &free_k_size, &sum_k_free, &sum_k_free ))) {
                fprintf( stderr, "Error adding free KB: %d.\n", ret );
            }
            if (flag == 'T') {
                printf( "%-20s  %14s  %14s  %14s  %14s Temp(PgSz: %dK)\n",
                        dbsname,
                        tot_str,
                        free_str,
                        tot_k_str,
                        free_k_str,
                        pagesize );
            } else if (flag == 'B') {
                printf( "%-20s  %14s  %14s  %14s  %14s Blob(BlbPg: %dK)\n",
                        dbsname,
                        tot_str,
                        free_str,
                        tot_k_str,
                        free_k_str,
                        pagesize );
            } else if (flag == 'S') {
		printf( "%-20s  %14s  %14s  %14s  %14s SBsp(PgSz: %dK)\n",
                        dbsname,
                        tot_str,
                        free_str,
                        tot_k_str,
                        free_k_str ,
                        bpagesz );
            } else if (flag == 'U') {
		printf( "%-20s  %14s  %14s  %14s  %14s TSBs(PgSz: %dK)\n",
                        dbsname,
                        tot_str,
                        free_str,
                        tot_k_str,
                        free_k_str ,
                        bpagesz );
            } else {
		printf( "%-20s  %14s  %14s  %14s  %14s     (PgSz: %dK)\n",
                        dbsname,
                        tot_str,
                        free_str,
                        tot_k_str,
                        free_k_str ,
                        pagesize);
	    }
            dectoasc( &sum_size, tmp, 12, 0 );
            ldchar( tmp, 12, tot_str );
            dectoasc( &sum_free, tmp, 12, 0 );
            ldchar( tmp, 12, free_str );
            dectoasc( &sum_k_size, tmp, 12, 0 );
            ldchar( tmp, 12, tot_k_str );
            dectoasc( &sum_k_free, tmp, 12, 0 );
            ldchar( tmp, 12, free_k_str );
            /*   printf( "\t\t%-12s\t%-12s\n", tot_str, free_str ); */
        }
    } while (sqlca.sqlcode == 0);
    if (sqlca.sqlcode != 100) {
        fprintf( stderr,
		 "Error fetching cursor: sqlcode: %d, ISAM: %d Ptr: %s.\n",
		 sqlca.sqlcode,
		 sqlca.sqlerrd[1],
		 sqlca.sqlerrm);

        return sqlca.sqlcode;
    }
    printf( "%-18.18s   %-14s   %-13s    %-12s    %-12s\n",
	    "------------------",
	    "---------------",
	    "-------------",
	    "------------",
	    "------------" );
    
    dectoasc( &sum_size, tmp, 12, 0 );
    ldchar( tmp, 12, tot_str );
    dectoasc( &sum_free, tmp, 12, 0 );
    ldchar( tmp, 12, free_str );
    // -- calculate total %free and format into tmp instead of sum_k_size if do_used
    if (do_used && do_percents) {
	deccvint( 100, &dec_const );
	decsub( &sum_k_size, &sum_k_free, &sum_k_used );
	decmul( &sum_k_used, &dec_const, &sum_k_used );
	decdiv( &sum_k_used, &sum_k_size, &used_pct );
	dectoasc( &used_pct, tmp, 12, 2 );
    } else if (do_used) {
	dectoasc( &sum_k_used, tmp, 12, 0 );
    } else {
	dectoasc( &sum_k_size, tmp, 12, 0 );
    }
    ldchar( tmp, 12, tot_k_str );
    dectoasc( &sum_k_free, tmp, 12, 0 );
    ldchar( tmp, 12, free_k_str );
    if (do_percents)
	printf( "%-20s  %14s  %14s  %14s\n\n",
		"Totals:",
		tot_str,
		free_str,
		tot_k_str );
    else
	printf( "%-20s  %14s  %14s  %14s  %14s\n\n",
		"Totals:",
		tot_str,
		free_str,
		tot_k_str,
		free_k_str );

    return 0;
}
