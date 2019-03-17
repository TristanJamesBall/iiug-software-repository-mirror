#include <stdio.h>

/*
	vertlib.c  -  c functions used by Vertmenu.4gl

	Marco Greco (marcog@ctonline.it), Catania, Italy

	Initial release: Nov 92
	Current release: Dec 96

				NOTICE
 	Permission to use, copy, modify, and distribute this software
	and its documentation for any purpose is hereby granted without
	fee, provided that

	- all copies of the software and related documentation contain this
	  notice and authorship information, UNMODIFIED

	- no fee is charged for the physical act of redistributing this
	  software or modified copies thereof

	THE SOFTWARE IS PROVIDED "AS-IS" AND WITHOUT WARRANTY OF ANY KIND,
	EXPRESS, IMPLIED OR OTHERWISE, INCLUDING WITHOUT LIMITATION, ANY
	WARRANTY OF MERCHANTABILITY OR FITNESS FOR A PARTICULAR PURPOSE.

	IN NO EVENT SHALL THE AUTHOR(S) BE LIABLE FOR ANY SPECIAL, INCIDENTAL,
	INDIRECT OR CONSEQUENTIAL DAMAGES OF ANY KIND, OR ANY DAMAGES WHATSOEVER
	RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER OR NOT ADVISED
	OF THE POSSIBILITY OF DAMAGE, AND ON ANY THEORY OF LIABILITY, ARISING
	OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.

	ALL RISKS CONNECTED TO THE USE OF THIS SOFTWARE OR IMPOSSIBILITY
	THEREOF LIE SOLELY ON YOU.
	USE OF THIS SOFTWARE CONSTITUES AGREEMENT WITH THE ABOVE TERMS
	AND CONDITIONS.
 */

extern int efcode;
extern short eflastkey;
extern short _acckey;
extern short _inskey;
extern short _delkey;
extern short _nxtkey;
extern short _prvkey;
extern short _hlpkey;

/*
 *  tests for "missing help message" error
 */
help_ok(nargs)
int nargs;
{
    char rcsid[80] = "$Id: vertlib.c,v 1.1 2002-09-30 12:25:13-05 tonyk Exp tonyk $";
    int r;
    r=(efcode==0);
    efcode=0;
    retint(r);
    return(1);
}

/*
 *  gets next key hit from keyboard
 */
readkey(nargs)
int nargs;
{
    char c[1];

    eflastkey=rgetkey();
    c[0]=0;
/*
 * in different releases rgetkey may or may not return some of the values
 * below, so the comapatison may or may not be needed. YMMV
 */

/*
  fprintf(stderr, "_acckey = %d\n", _acckey);
  fprintf(stderr, "eflastkey= %d\n", eflastkey);
  sleep(3);
    if (eflastkey==_acckey)
	eflastkey=2016;
    else if (eflastkey==_inskey)
	eflastkey=2014;
    else if (eflastkey==_delkey)
	eflastkey=2015;
    else if (eflastkey==_nxtkey)
	eflastkey=2005;
    else if (eflastkey==_prvkey)
	eflastkey=2006;
    else if (eflastkey==_hlpkey)
	eflastkey=2008;
    else if (eflastkey<128)
 */

	c[0]=eflastkey;
    clrmsg();
    retquote(c);
    return(1);
}
