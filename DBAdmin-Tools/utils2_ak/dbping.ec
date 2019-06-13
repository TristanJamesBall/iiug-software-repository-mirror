/* dbping2.ec - Improved version!
*/
/*
   RCS Header:
   -----------
   $Header: /home/art/GoogleDrive/Latest\040Art's\040Stuff/RCS/dbping.ec,v 1.10 2019/03/15 15:17:23 art Exp $

   RCS Log:
   --------
   $Log: dbping.ec,v $
   Revision 1.10  2019/03/15 15:17:23  art
   Added missing header file to resolve new GCC warning.

   Revision 1.9  2017/12/26 16:54:33  art
   Fixed a couple of printf's

   Revision 1.8  2016/02/05 15:42:26  art
   Fixed typo.

   Revision 1.7  2016/02/05 15:26:58  art
   Added -V and copyright notice. Added a call to ifx_getcur_conn_name() to get the alias
   that was actually connected.

   Revision 1.6  2014/09/14 16:44:15  art
   Fixed problems with calling localtime inside asctime on some systems.

   Revision 1.5  2001/12/10 21:11:14  kagel
   Removed outdated comments.

   Revision 1.4  2001/12/10 20:16:16  kagel
   Added auto connect to database sysmaster if none provided.

   Revision 1.2  2001/12/10 20:11:58  kagel
   Improved.

   Revision 1.2  2000/11/16 17:30:02  kagel
   Updated to handle refused connections.

   Revision 1.1  2000/11/16 17:15:42  kagel
   Initial revision


*/

static const char RCSHeader[] = "@(#)$Header: /home/art/GoogleDrive/Latest\040Art's\040Stuff/RCS/dbping.ec,v 1.10 2019/03/15 15:17:23 art Exp $";
static const char RCSWhat[] = "$What: <@(#) dbping2.ec,v	 1.5 > $ $Date: 2019/03/15 15:17:23 $";
static const char RCSCompile[] = "@(#)$cc: " __FILE__ " " __DATE__ " " __TIME__ " $";

/* dbping.ec - try to connect to the default or specified server and report
   timing.
*/

#include <stdio.h>
#include <fcntl.h>
#include <stdlib.h>
#include <unistd.h>
#include <string.h>
#include <sys/signal.h>
#include <time.h>
#include <sys/time.h>
#define SQLOK 0  

void handler( int signal_num ) ; 

EXEC SQL include sqlca ;
EXEC SQL include datetime ;
EXEC SQL include locator ; 
EXEC SQL include sqltypes ; 

struct timeval tp, tp1, tp2, tp3 ; 

int timeout = 5;

void usage( char *prog )
{
    fprintf( stderr, "Usage: %s <ServerName <timeout>>\n", prog );
}

int main(int argc, char *argv[]) {

    EXEC SQL BEGIN DECLARE SECTION ; 
    string server[1025], connected_name[1025], hostname[1025];
    EXEC SQL END DECLARE SECTION ; 
    struct tm *temptm;
    int v;

    for (v=1; v < argc; v++)
	if (strcmp( argv[v], "-V" ) == 0 ) {
	    fprintf( stderr,
		     "Version: %s.  Copyright 1990-2016 Art S. Kagel.\n",
		     "$Revision: 1.10 $" );
	    exit(1);
	}

    if (argc >= 2) {
	if (strcmp( argv[1], "-?" ) == 0 ||
	    strcmp( argv[1], "-h" ) == 0 )
	{
	    fprintf( stderr,
		     "Usage: %s [[database/server spec] [timeout]]\n",
		     argv[0] );
	    return 0;
	}
	if ( strlen( argv[1] ) > 1024) {
	    fprintf( stderr, "Invalid server: %s.\n", argv[1] );
	    usage( argv[0] );
	    exit(1);
	}
	strcpy( server, argv[1] );
    } else
	sprintf( server, "sysmaster@%s", getenv( "INFORMIXSERVER" ) );

    if (argc >= 3)
	timeout = atol( argv[2] );
    else
	timeout = 5;
    if (!timeout)
	timeout = 5;

    /* set a signal handler for the timeout timer */ 
    signal( SIGALRM, handler ) ; 
    alarm(0) ; 

    gettimeofday( &tp, (struct timezone *)NULL );
    temptm = localtime( (time_t *)&(tp.tv_sec) );
    fprintf( stderr,
	     "%s started with %d second timeout at %s\n",
	     argv[0],
	     timeout,
	     asctime( temptm ) );

    alarm( timeout );
    EXEC SQL CONNECT TO :server;
    alarm( 0 );
    gettimeofday( &tp2, (struct timezone *)NULL );

    tp3.tv_sec = tp2.tv_sec - tp.tv_sec;
    tp3.tv_usec = tp2.tv_usec - tp.tv_usec;
    if (tp3.tv_usec < 0) {
	tp3.tv_sec--;
	tp3.tv_usec += 1000000;
    }

    if (sqlca.sqlcode < 0) {
        temptm = localtime( (time_t *)&(tp.tv_sec) );
        fprintf( stderr,
	         "Connection failed in %d.%6.6d seconds, at: %s",
	         (int)tp3.tv_sec,
	         (int)tp3.tv_usec,
	         asctime( temptm ) );
	fprintf( stderr,
		 "Engine is available but connection failed: %d, %d.\n",
		 sqlca.sqlcode,
		 sqlca.sqlerrd[1] );
	return 2;
    }
    temptm = localtime( (time_t *)&(tp.tv_sec) );
    fprintf( stderr,
	     "Connection successful in %d.%6.6d seconds, at: %s",
	     (int)tp3.tv_sec,
	     (int)tp3.tv_usec,
	     asctime( temptm ) );

again:
    EXEC SQL SELECT cf_effective, dbinfo( 'dbhostname' )
	INTO :connected_name, :hostname
	FROM sysmaster:sysconfig WHERE cf_name = 'DBSERVERNAME';
    if (sqlca.sqlcode == -349) {
	EXEC SQL DATABASE sysmaster;
	goto again;
    } else if (sqlca.sqlcode != 0) {
	fprintf( stderr,
		 "Error getting servername: %d, ISAM=%d.\n",
		 sqlca.sqlcode,
		 sqlca.sqlerrd[1] );
	return 1;
    } else {
	fprintf( stderr,
		 "Actually connected to: %s on %s.\n",
		 connected_name,
		 hostname );
	fprintf( stderr,
		 "\tConnection named: %s.\n",
		 ifx_getcur_conn_name() );
    }

    return 0;
}

void handler( int signal_num ) { 
    struct tm *temptm;

    gettimeofday( &tp2, (struct timezone *)NULL );
    tp3.tv_sec = tp2.tv_sec - tp.tv_sec;
    tp3.tv_usec = tp2.tv_usec - tp.tv_usec;
    if (tp3.tv_usec < 0) {
	tp3.tv_sec--;
	tp3.tv_usec += 1000000;
    }
    temptm = localtime( (time_t *)&(tp.tv_sec) );
    fprintf( stderr,
	     "Connection timed out after %d.%6.6d seconds, at: %s",
	     (int)tp3.tv_sec,
	     (int)tp3.tv_usec,
	     asctime( temptm ) );

    exit(1);
}
