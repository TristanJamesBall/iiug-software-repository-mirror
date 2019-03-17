/*
@(#)File:            $RCSfile: range.c,v $
@(#)Version:         $Revision: 1.5 $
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
**  23-25       23      25
**  23-         23      0
**  -23         0       23
**  Any other delimiter after number (or before number) terminates input
*/

#include <stdlib.h>
#include "range.h"

#define NIL(x)	((x)0)

#ifndef lint
static const char rcs[] = "@(#)$Id: range.c,v 1.5 1997/06/02 16:41:57 johnl Exp $";
#endif

char *parse_range(char *str, long *lo, long *hi)
{
	register char	*s = str;
	char	*t;
	long	l;

	l = strtol(s, &t, 10);
	if (l < 0)
	{	/* -n => lo = 0, hi = n */
		*lo = 0;
		*hi = -l;
	}
	else if (t == s)
	{	/* No number found */
		*lo = *hi = 0;
		t = NIL(char *);
	}
	else if (*t == ',')
	{	/* n, => lo = hi = n */
		t++;
		*lo = *hi = l;
	}
	else if (*t == '-')
	{	/* n-m => lo = n, hi = m */
		/* n-  => lo = n, hi = 0 */
		s = ++t;
		*lo = l;
		*hi = strtol(s, &t, 10);
		if (t != NIL(char *) && *t == ',')
			t++;
	}
	else
	{	/* n => lo = hi = n */
		*lo = *hi = l;
	}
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
			t = parse_range(t, &lo, &hi);
			printf("Range: %2d -> %2d (addr = 0x%08lX)\n", lo, hi, t);
			fflush(stdout);
		}
	}
	return(0);
}
#endif /* TEST */
