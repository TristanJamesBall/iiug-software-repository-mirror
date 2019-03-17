/*

	incerto.c  -  A random number generator for 4gl

	Marco Greco (marcog@ctonline.it), Catania, Italy

	Initial release: Nov 92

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

#include <stdio.h>

unsigned int seed=1;

/*
**  gets next random number
*/
get_rand(nargs)
int nargs;
{
    long i,j;
    popint(&i);
    seed=(0x8088405*seed+1) & 0xFFFF;
    j=seed % i;
    retint(j);
    return(1);
}

/*
**  sets the random generator seed
*/
start_rand(nargs)
int nargs;
{
    int i;
    popint(&i);
    seed=i;
    return(0);
}

/*
**  returns the current seed
*/
say_seed(nargs)
int nargs;
{
    retint(seed);
    return(1);
}

/*
**  asks the system clock for a seed
*/
get_seed(nargs)
int nargs;
{
    int i;
    i=(time(NULL)) & 0xFFFF;
    retint(i);
    return(1);
}
