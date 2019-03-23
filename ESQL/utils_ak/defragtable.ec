/* defragtable.ec - recreate table with one extent large enough to hold all
   data 
*/
/*
   RCS Header:
   -----------
   $Header$

   RCS Log:
   --------
   $Log$

*/

#include <stdlib.h>
#include <unistd.h>
#include <stdio.h>
#include <fcntl.h>
#include <strings.h>

#include "blob.h"
#include "sqlca.h"
#include "locator.h"

static char RCSHeader[] = "$Header$";
static char RCSWhat[] = "$What$ $Date$";

extern struct sqlca_s sqlca;

int main( int argc, char **argv )
{
    char command[2049], ans[1025], c, dbspace[1025];
    pid_t pid;
    long extent, nexts, ii = 0;
    int compress = 0, dropit = 0, PCT = 10;

    EXEC SQL BEGIN DECLARE SECTION;
    long totpages, nextents, usedpages;
    char sqlcmd[4096];
    char idatabase[19], itable[19], ntable[19], ttable[19], dbs[19], tbn[19];
    EXEC SQL END DECLARE SECTION;

    dbspace[0] = (char)0;

    while( (c = getopt( argc, argv, "cdh?m:n:" )) != EOF) {
	switch (c) {
	  case 'h':
	  case '?':
	    usage( argv[0] );
	    exit(0);
	    break;
	  case 'c':
	    compress = 1;
	    break;
	  case 'd':
	    dropit = 1;
	    break;
	  case 'm':
	    strcpy( dbspace, optarg );
	    break;
	  case 'n':
	    PCT = atoi( optarg );
	    if (PCT <= 0) {
		fprintf( stderr,
			"Extent growth % (%s) invalid (1->100).\n",
			optarg );
		usage( argv[0] );
		exit(12);
	    }
	    break;
	  default:
	    usage( argv[0] );
	    exit(13);
	}
    }

    if (optind >= argc) {
	usage( argv[0] );
	exit(1);
    }

    strcpy( idatabase, argv[optind++] );
    strcpy( itable, argv[optind++] );
    sprintf( ntable, "%1.16s_u", itable );

    sprintf( command,
	    "dbschema -d %s -t %s -ss /tmp/uschema.%d 2>/dev/null 1>&2\n",
	    idatabase,
	    itable,
	    pid = getpid() );
    printf( "Building schema for new table.\n" );
    if (system( command )) {
	fprintf( stderr, "Cannot continue: dbschema failed!\n" );
	exit(9);
    }
    sprintf( command,
	    "sed \"s/%s/%s/g\ns/revoke/--revoke/\" /tmp/uschema.%d "
	    ">/tmp/uschemam.%d 2>/dev/null\n",
	    itable,
	    ntable,
	    pid,
	    pid,
	    pid );
    if (system( command )) {
	fprintf( stderr, "Cannot continue: sed failed!\n" );
	exit(9);
    }

    EXEC SQL DATABASE sysmaster;
    EXEC SQL
	SELECT dbsname, tabname, count(*), sum(size)
	    INTO :dbs, :tbn, :nextents, :totpages
	    FROM sysextents
	    WHERE tabname = :itable
	      AND dbsname = :idatabase
	    GROUP BY dbsname, tabname;

    fprintf( stderr,
	    "Number of extents: %d (total size = %d pages).\n",
	    nextents,
	    totpages );

    extent = totpages * 2;
    if (extent < 16)
	extent = 16;
    nexts  = (extent * PCT) / 100;
    if (nexts < 8)
	nexts = 8;

    EXEC SQL DATABASE :idatabase;
    if (SQLCODE) {
	fprintf( stderr,
		"Cannot open database <%s>, sqlcode=%d, isam=%d.\n",
		idatabase,
		sqlca.sqlcode,
		sqlca.sqlerrd[1] );
	exit( 2 );
    }

    if (compress) {
	printf( "Update statistics (Y/N)? " );
	fgets( ans, 1025, stdin );
	if (ans[0] == 'Y' || ans[0] == 'y') {
	    sprintf( sqlcmd, "UPDATE STATISTICS low for table %s", itable );
	    EXEC SQL EXECUTE IMMEDIATE :sqlcmd;
	    if (sqlca.sqlcode != 0) {
		fprintf( stderr, "Cannot update statistics.\n" );
		exit(10);
	    }
	}
	sprintf( sqlcmd,
		"SELECT npused FROM systables WHERE tabname = \"%s\"",
		itable );
	EXEC SQL PREPARE stmt FROM :sqlcmd;
	if (sqlca.sqlcode != 0) {
	    fprintf( stderr, "Cannot PREPARE statement for #pages.\n" );
	    exit(10);
	}
	EXEC SQL EXECUTE stmt INTO :usedpages;
	if (sqlca.sqlcode != 0) {
	    fprintf( stderr, "Cannot fetch # pages used.\n" );
	    exit(10);
	}
	printf( "Compressing table from %d pages to %d pages.\n",
	       totpages,
	       usedpages );
	extent = usedpages * 2;
	if (extent < 16)
	    extent = 16;
	nexts  = (extent * PCT) / 100;
	if (nexts < 8)
	    nexts = 8;
    }

    if (dbspace[0] != (char)0) {
	sprintf( command,
		"awk 'BEGIN{ constr=0; }"
		"/extent size/{"
		"    sub( \"extent size [0-9]*\", \"extent size %d\" );"
		"    sub( \"next size [0-9]*\", \"next size %d\" );"
		"    if (index( $0, \" in \") == 0) {"
		"	sub( \" [)] \", \" ) in %s \" );"
		"    } else {"
		"	sub( \" in [a-zA-Z0-9_]* \", \" in %s \" );"
		"    }"
		"}"
		"/create index /{"
		"    sub( \" on \", \"u on \" );"
		"}"
		"/primary key /{"
		"    sub( \"$\", \"u\" );"
		"}"
		"/add constraint/{ constr = 1; }"
		"/[)];/{"
		"    if (constr == 1) {"
		"        sub( \"[)];\", \"u);\" );"
		"        constr == 0;"
		"    }"
		"}"
		"{print $0}' /tmp/uschemam.%d "
		">/tmp/uschema.%d 2>/dev/null\n",
		extent,
		nexts,
		dbspace,
		dbspace,
		pid,
		pid );
    } else {
	sprintf( command,
		"awk 'BEGIN{ constr=0; }"
		"/extent size/{"
		"    sub( \"extent size [0-9]*\", \"extent size %d\" );"
		"    sub( \"next size [0-9]*\", \"next size %d\" );"
		"}"
		"/create index /{"
		"    sub( \" on \", \"u on \" );"
		"}"
		"/primary key /{"
		"    sub( \"$\", \"u\" );"
		"}"
		"/add constraint/{ constr = 1; }"
		"/[)];/{"
		"    if (constr == 1) {"
		"        sub( \"[)];\", \"u);\" );"
		"        constr == 0;"
		"    }"
		"}"
		"{print $0}' /tmp/uschemam.%d "
		">/tmp/uschema.%d 2>/dev/null\n",
		extent,
		nexts,
		pid,
		pid );
    }
    if (system( command )) {
	fprintf( stderr, "Cannot continue: awk failed!\n" );
	exit(9);
    }
    
    sprintf( command,
	    "awk '/create index/{print $0 >\"/tmp/uschemai.%d\"; "
	    "print \"--\", $0; next; }{print $0;}' "
	    "/tmp/uschema.%d >/tmp/uschemat.%d",
	    pid,
	    pid,
	    pid );
    if (system( command )) {
	fprintf( stderr, "Cannot continue: awk2 failed!\n" );
	exit(9);
    }
    sprintf( command,
	    "dbaccess %s - </tmp/uschemat.%d >/dev/null 2>&1\n",
	    idatabase,
	    pid );
    printf( "Creating new table <%s>\n", ntable );
    if (system( command )) {
	fprintf( stderr, "Cannot continue: dbaccess failed!\n" );
	exit(14);
    }

    printf( "Attempting to acquire a shared lock on original table.\n" );
    sprintf( sqlcmd, "LOCK TABLE %s IN SHARE MODE;", itable );
    EXEC SQL EXECUTE IMMEDIATE :sqlcmd;
    if (SQLCODE) {
	fprintf( stderr,
		"Cannot acquire a table lock, sqlcode=%d, isam=%d.\n",
		sqlca.sqlcode,
		sqlca.sqlerrd[1] );
	exit( 13 );
    }

    printf( "Copying data to new table.\n" );
    sprintf( sqlcmd, "INSERT INTO %s SELECT * FROM %s", ntable, itable );

    EXEC SQL EXECUTE IMMEDIATE :sqlcmd;
    if (SQLCODE) {
	fprintf( stderr,
		"Cannot copy data from table <%s>, sqlcode=%d, isam=%d.\n",
		itable,
		sqlca.sqlcode,
		sqlca.sqlerrd[1] );
	exit( 3 );
    }

    printf( "Data copied.  Creating indexes.\n" );
    sprintf( command,
	    "dbaccess %s - </tmp/uschemai.%d >/dev/null 2>&1\n",
	    idatabase,
	    pid );
    if (system( command )) {
	fprintf( stderr, "Cannot continue: dbaccess failed!\n" );
	exit(14);
    }

    sprintf( ttable, "%1.16s_t", itable );
    printf( "Renaming table %s to ==>> %s\n", itable, ttable );

    sprintf( sqlcmd, "RENAME TABLE %s TO %s", itable, ttable );
    EXEC SQL EXECUTE IMMEDIATE :sqlcmd;
    if (SQLCODE) {
	fprintf( stderr,
		"Cannot rename table <%s>, sqlcode=%d, isam=%d.\n",
		itable,
		sqlca.sqlcode,
		sqlca.sqlerrd[1] );
	exit( 3 );
    }

    printf( "Renaming table %s to ==>> %s\n", ntable, itable );
    sprintf( sqlcmd, "RENAME TABLE %s TO %s", ntable, itable );
    EXEC SQL EXECUTE IMMEDIATE :sqlcmd;
    if (SQLCODE) {
	fprintf( stderr,
		"Cannot rename table <%s>, sqlcode=%d, isam=%d, putting old "
		"table back.\n",
		ntable,
		sqlca.sqlcode,
		sqlca.sqlerrd[1] );
	sprintf( sqlcmd, "RENAME TABLE %s TO %s", ttable, itable );
	EXEC SQL EXECUTE IMMEDIATE :sqlcmd;
	if (SQLCODE) {
	    fprintf( stderr, "Could not restore original table <%s> from temp "
		    "name <%s>.\n",
		    itable,
		    ttable );
	} else
	    fprintf( stderr, "Original table <%s> restored.\n", itable );
	exit( 3 );
    }

    if (!dropit) {
	fprintf( stdout, "Drop original table? " );
	fgets( ans, 1025, stdin );
	if (ans[0] == 'Y' || ans[0] == 'y')
	    dropit = 1;
	else
	    dropit = 0;
    }
    if (dropit) {
	sprintf( sqlcmd, "DROP TABLE %s", ttable );
	EXEC SQL EXECUTE IMMEDIATE :sqlcmd;
	if (SQLCODE) {
	    fprintf( stderr, "%s\n%*s\n", sqlcmd, sqlca.sqlerrd[4], "^" );
	    fprintf( stderr,
		    "Cannot drop original table, sqlcode=%d, isam=%d, pos=%d.\n",
		    sqlca.sqlcode,
		    sqlca.sqlerrd[2],
		    sqlca.sqlerrd[4] );
	    exit(11);
	}
    }
    EXEC SQL DISCONNECT ALL;

    sprintf( command, "/tmp/uschema.%d", pid );
    unlink( command );
    sprintf( command, "/tmp/uschemam.%d", pid );
    unlink( command );

    return 0;
}

void usage( char *prog )
{
    fprintf( stderr,
	    "usage: %s [-c] [-d] [-m dbspace] [-n grow%%] <database> <table>\n",
	    prog );
    fprintf( stderr,
	    "\t-c - compress table to eliminate unused data and index "
	    "pages.\n" );
    fprintf( stderr,
	    "\t-d - drop original table without prompting (default: "
	    "prompt).\n" );
    fprintf( stderr,
	    "\t-m - place new copy of table in specified dbspace\n"
	    "\t    (default: place new copy of table in same dbspace).\n" );
    fprintf( stderr,
	    "\t-n - set size of next extent (table growth percent) to grow%%.\n"
	    "\t    (default: grow table by 10%% of current size when needed)\n" );
}
