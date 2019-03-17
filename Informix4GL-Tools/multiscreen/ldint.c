/*
@(#)File:            ldint.c
@(#)Version:         1.4
@(#)Last changed:    91/12/22
@(#)Purpose:         C-ISAM style LDINT(3)
@(#)Author:          J Leffler
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#ifndef lint
static char     sccs[] = "@(#)ldint.c		1.4 91/12/22";
#endif

typedef unsigned short ushort;

/*
**	Convert 2-byte character array into real short integer
**	Works on both 680x0 and 80x86 type machines.
**	Slows 680x0 type machines up as it is then a no-op.
*/
int             ldint(s)
register char  *s;
{
	register int    i;
	register ushort j;

	for (i = j = 0; i < 2; i++)
	{
		j = (j << 8) | (*s++ & 0xFF);
	}
	return(j);
}

#ifdef TEST

#include <stdio.h>

#define DIM(x)	(sizeof(x)/sizeof(*(x)))

char            values[][2] =
{
	"\002\003",
	"\017\017"
};

main()
{
	int             i;

	for (i = 0; i < DIM(values); i++)
		printf("0x%02X%02X => 0x%04X\n",
			   (unsigned char)values[i][0], (unsigned char)values[i][1],
			   ldint(values[i]));
	return(0);
}

#endif	/* TEST */
