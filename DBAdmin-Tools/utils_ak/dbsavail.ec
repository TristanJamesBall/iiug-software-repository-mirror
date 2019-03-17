#include <stdlib.h>
#include <unistd.h>
#include <stdio.h>

EXEC SQL INCLUDE sqlca;


int main( int argc, char **argv )
{
    EXEC SQL BEGIN DECLARE SECTION;
    string dbsname[32];
    dec_t total_size, free_size;
    char flag;
    long pagesize;
    EXEC SQL END DECLARE SECTION;
    char tot_str[25], free_str[25], tmp[25];
    dec_t sum_size, sum_free;
    int ret;

    EXEC SQL DATABASE sysmaster;
    if (sqlca.sqlcode) {
	fprintf( stderr,
		"Error opening database: sqlcode: %d, ISAM: %d.\n",
		sqlca.sqlcode,
		sqlca.sqlerrd[1] );

	return sqlca.sqlcode;
    }

    EXEC SQL DECLARE fred CURSOR FOR execute procedure dbsavail();
    if (sqlca.sqlcode) {
	fprintf( stderr,
		"Error declaring cursor: sqlcode: %d, ISAM: %d.\n",
		sqlca.sqlcode,
		sqlca.sqlerrd[1] );

	return sqlca.sqlcode;
    }

again:
    EXEC SQL OPEN fred;
    if (sqlca.sqlcode == -674 && sqlca.sqlerrd[1] == -111) {
	/* Stored procedure not there, create it and try again. */
	EXEC SQL EXECUTE IMMEDIATE " \
create procedure dbsavail() \n\
    returning char(18), char(1), int, decimal(16,0), \n\
	decimal(16,0) ; \n\
    \n\
    define dbname char(18); \n\
    define aflag char(1); \n\
    define total_size, free_size decimal(16,0); \n\
    define temp, blob smallint; \n\
    define size int; \n\
    \n\
    foreach \n\
	select d.name, d.is_temp, d.is_blobspace, t.prtpage/1024, \n\
		sum(chksize) size, sum(nfree) free \n\
	into dbname, temp, blob, size, total_size, free_size \n\
	from sysmaster:sysdbspaces d, sysmaster:syschunks c, \n\
		sysmaster:sysdbstab t \n\
	where d.dbsnum = c.dbsnum \n\
	  and c.dbsnum = t.dbsnum \n\
	group by 1,2,3,4 \n\
	order by free \n\
	\n\
	if (temp == 1) then \n\
	    let aflag = 'T'; \n\
	elif (blob == 1) then \n\
	    let aflag = 'B'; \n\
	else \n\
	    let aflag = 'N'; \n\
	end if \n\
\n\
	return dbname, aflag, size, total_size, free_size with resume; \n\
    end foreach; \n\
end procedure; \n\
	";
	if (sqlca.sqlcode) {
	    fprintf( stderr,
		     "Error creating stored procedure: sqlcode: %d, ISAM: %d @%d.\n",
		     sqlca.sqlcode,
		     sqlca.sqlerrd[1],
		     sqlca.sqlerrd[4] );

	    return sqlca.sqlcode;
	}
	goto again;
    } else if (sqlca.sqlcode) {
	fprintf( stderr,
		"Error opening cursor: sqlcode: %d, ISAM: %d.\n",
		sqlca.sqlcode,
		sqlca.sqlerrd[1] );

	return sqlca.sqlcode;
    }

    printf( "\n%-18.18s\t%-12s\t%-12s\n", "Dbspace", "Total Pages", "Free Pages" );
    printf( "%-18.18s\t%-12s\t%-12s\n",
	   "------------------",
	   "------------",
	   "------------" );
    deccvint( 0, &sum_size );
    deccvint( 0, &sum_free );
    do {
	EXEC SQL FETCH fred
	    INTO :dbsname, :flag, :pagesize, :total_size, :free_size;
	if (sqlca.sqlcode == 0) {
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
	    if (flag == 'T') {
		printf( "%-18s\t%12s\t%12s TempSpace\n",
			dbsname,
			tot_str,
			free_str );
	    } else if (flag == 'B') {
		printf( "%-18s\t%12s\t%12s BlobSpace(%dK Pages)\n",
			dbsname,
			tot_str,
			free_str,
			pagesize );
	    } else {
		printf( "%-18s\t%12s\t%12s\n",
			dbsname,
			tot_str,
			free_str );
	    }
	    dectoasc( &sum_size, tmp, 12, 0 );
	    ldchar( tmp, 12, tot_str );
	    dectoasc( &sum_free, tmp, 12, 0 );
	    ldchar( tmp, 12, free_str );
	    /*   printf( "\t\t%-12s\t%-12s\n", tot_str, free_str ); */
	}
    } while (sqlca.sqlcode == 0);
    if (sqlca.sqlcode != 100) {
	fprintf( stderr,
		"Error fetching cursor: sqlcode: %d, ISAM: %d.\n",
		sqlca.sqlcode,
		sqlca.sqlerrd[1] );

	return sqlca.sqlcode;
    }
    printf( "%-18.18s\t%-12s\t%-12s\n",
	   "------------------",
	   "------------",
	   "------------" );
	    dectoasc( &sum_size, tmp, 12, 0 );
	    ldchar( tmp, 12, tot_str );
	    dectoasc( &sum_free, tmp, 12, 0 );
	    ldchar( tmp, 12, free_str );
	    printf( "%-18s\t%12s\t%12s\n\n",
		    "Totals:",
		    tot_str,
		    free_str );

    return 0;
}
