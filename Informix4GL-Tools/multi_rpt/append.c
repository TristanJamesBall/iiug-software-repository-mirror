/* append.c - buffer one page at a time (up to 100 lines) and flush locking 
   the output file to permit multiple writers to the file without interference.
   This could be implemented as a Perl script if "C" is not available. 

   Author: Art S. Kagel
 */

#include <stdlib.h>
#include <stdio.h>
#include <unistd.h>

#define ARRSIZE 100

int main( int argc, char **argv )
{
    FILE *out;
    char line[ARRSIZE][1024];
    long ln=0, i, fd, pgln;

    /* Arg 1 is output file name */
    out = fopen( argv[1], "a" );
    fd = fileno( out );

    /* Arg 2 is output page length */
    pgln = atol( argv[2] );
    if (!pgln)
	pgln = ARRSIZE;

    /* Buffer one page of data and then output. */
    for (;;) {
        if (fgets( line[ln], 1024, stdin ) == (char *)NULL)
	    break;
        if (strstr( line[ln], "\f" ) || (ln + 1) >= pgln) {
	    lockf( fd, F_LOCK, 0 );
	    for (i=0; i<=ln; i++)
		fputs( line[i], out );
	    fflush( out );
	    lockf( fd, F_ULOCK, 0 );
	    ln = 0;
	} else
	    ln++;
    }
    if (ln) {
	lockf( fd, F_LOCK, 0 );
	for (i=0; i<ln; i++)
	    fputs( line[i], out );
	fflush( out );
	lockf( fd, F_ULOCK, 0 );
    }
}
