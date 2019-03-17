/* fgl_prtscr.c -                                                            */
/*
   RCS Header:
   -----------
   $Header: /home/kagel/.mine/RCS/fgl_prtscr.c,v 1.3 1994/02/23 21:12:56 kagel Exp $

   RCS Log:
   --------
   $Log: fgl_prtscr.c,v $
 * Revision 1.3  1994/02/23  21:12:56  kagel
 * Added fourth calling sequence permitting screen dumps to any pipeline.
 *
 * Revision 1.4  1994/02/18  16:25:13  kagel
 * *** empty log message ***
 *
 * Revision 1.3  1994/02/18  15:30:09  kagel
 * Fixed printer assignment.
 *
 * Revision 1.2  1993/07/29  19:49:51  kagel
 * Added RCS Headers
 *

*/

static char RCSHeader[] = "$Header: /home/kagel/.mine/RCS/fgl_prtscr.c,v 1.3 1994/02/23 21:12:56 kagel Exp $";

/* fgl_prtscr.c - 4GL interface to prntscrn.c.  Take one of three argument 
   lists:   CALL fgl_prtscr( )    --  Dumps screen to DBPRINT or lpr/lp default
            CALL fgl_prtscr( "filename" )  --  Dumps screen to file "filename"
	    CALL fgl_prtscr( "printer", "arguments" ) RETURNING message
	           --  Dumps screen to the printer "printer" w/args "arguments"
	    CALL fgl_prtscr( "P", "pipe" )  
	           -- Dumps screen to pipe opened by popen( "pipe" );

   examples: 
            CALL fgl_prtscr( "prog1", "-n2" )
*/
#include <stdio.h>
#include <sqlfm.h>
#include <bool.h>
#include "prntscrn.h"

extern  _EFwindow  *topwin, *botwin, *_Wscreen;
extern  WINDOW *_efbigwin;

extern char *getenv( char * );

void clip( char *str )
{
    char *end;

    end = str;
    while (*end)
	end++;
    end--;
    while (*end == ' ') {
	*end = (char)0;
	end--;
    }
}

#if defined( bsd4_2 )
char prnter[] = "lpr", prnter2[] = "lpr -P ";
#else
char prnter[] = "lp", prnter2[] = "lp -d";
#endif

int fgl_prtscr( int pcnt )
{
    char outname[100], args[512], printer[30], *str;
    FILE *outstream;
    WINDOW *win;
    _EFwindow *scr;
    int topipe = FALSE, ret = 0;

    if (pcnt == 0) {
	if (str = getenv( "DBPRINT" ))
	    strcpy( outname, str );
	else if (str = getenv( "LPDEST" )) {
	    strcpy( outname, "lp -d" );
	    strcat( outname, str );
	} else if (str = getenv( "PRINTER" )) {
	    strcpy( outname, "lpr -P" );
	    strcat( outname, str );
	} else
	    strcpy( outname, prnter );
	topipe = TRUE;
    } else if (pcnt == 1)
	popquote( outname, 100 );
    else if (pcnt == 2) {
	topipe = TRUE;
	popquote( args, 512 );
	popquote( printer, 29 );
	clip(printer);
	if (strncmp( "P", printer ) == 0) { /* PIPE request! */
	    strncpy( outname, args );
	} else {			    /* SPOOL request! */
	    strcpy( outname, prnter2 );
	    strcat( outname, printer );
	    strcat( outname, " " );
	    strcat( outname, args );
	    strcat( outname, " 2>&1" );
	}
    }
    if (topipe)
	outstream = popen( outname, "w" );
    else
	outstream = fopen( outname, "w" );

    /* Determine window to dump. */
    if (topwin == _Wscreen) /* User is looking at "screen". */
	win = (WINDOW *) _Wscreen->win;
    else {   /* User is looking at some sub-windows. */
	win = _efbigwin;
	for (scr = botwin; scr != (_EFwindow *)0;scr = (_EFwindow *)scr->upper)
	    overwrite( (WINDOW *)scr->win, win );
    }

    prntscrn( outstream, win );

    fputc( "\04", outstream );  /* Send EOF */

    if( topipe )
	pclose( outstream );
    else
	fclose( outstream );
    return ret;
}
