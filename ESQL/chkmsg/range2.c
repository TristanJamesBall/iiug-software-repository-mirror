/*
@(#)File:            $RCSfile: range2.c,v $
@(#)Version:         $Revision: 1.2 $
@(#)Last changed:    $Date: 1997/06/02 16:41:57 $
@(#)Purpose:         Decode string into range of integers.
@(#)Author:          J Leffler
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

/*
**  Input:      Low     High
**  23          23      23
**  -23        -23     -23
**  23:25       23      25
**  23..25      23      25
**  -23..-25   -25     -23
**  -23..25    -23      25
**  23..-25    -25      23
**  Any other delimiter after number (or before number) terminates input
*/

#include <stdlib.h>
#include "range.h"

#define NIL(x)	((x)0)

#ifndef lint
static const char rcs[] = "@(#)$Id: range2.c,v 1.2 1997/06/02 16:41:57 johnl Exp $";
#endif

/*
** Parse numeric range.
** Return pointer to trailing '\0' if OK, else pointer to input string
*/
char *numeric_range(char *str, long *lo, long *hi)
{
	register char	*s = str;
	char	*t;
	long	l;
	long	h;

	l = strtol(s, &t, 10);
	if (*t == '\0')
	{
		/* Just one number */
		*lo = *hi = l;
		return(t);
	}

	if (*t == ':')
		t += 1;
	else if (t[0] == '.' && t[1] == '.')
		t += 2;
	else
	{
		/* Format error */
		return(str);
	}

	h = strtol(t, &t, 10);
	if (*t != '\0')
	{
		/* Format error */
		return(str);
	}

	if (h < l)
	{
		long x = h;
		h = l;
		l = x;
	}

	*lo = l;
	*hi = h;

	return(t);
}

#ifdef TEST
#include <stdio.h>
#include "stderr.h"

int main(int argc, char **argv)
{
	int	i;
	long	lo;
	long	hi;
	char	*t;

	setarg0(argv[0]);
	if (argc <= 1)
		usage("range [...]");
	for (i = 1; i < argc; i++)
	{
		t = argv[i];
		while (t != NIL(char *) && *t != '\0')
		{
			printf("Parse: %15s (addr = 0x%08lX) ", t, t);
			fflush(stdout);
			t = numeric_range(t, &lo, &hi);
			printf("Range: %2d -> %2d (addr = 0x%08lX)\n", lo, hi, t);
			fflush(stdout);
		}
	}
	return(0);
}
#endif /* TEST */
