/*
@(#)File:            $RCSfile: ldsint4.c,v $
@(#)Version:         $Revision: 1.3 $
@(#)Last changed:    $Date: 2000/05/30 18:09:34 $
@(#)Purpose:         C-ISAM style LD_SINT4(3)
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 2000
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#include "stldint.h"

#ifndef lint
static const char rcs[] = "@(#)$Id: ldsint4.c,v 1.3 2000/05/30 18:09:34 jleffler Exp $";
#endif

/*
**	Convert 4-byte character array into signed 4-byte integer.
*/
Sint4	ld_sint4(register const char *s)
{
	register int	i;
	register Sint4	j = 0;

	for (i = 0; i < 4; i++)
	{
		j = (j << 8) | (*s++ & 0xFF);
	}
	return(j);
}

#ifdef TEST

#include <stdio.h>

#define DIM(x)	(sizeof(x)/sizeof(*(x)))

static char     values[][4] =
{
	"\000\000\000\000",
	"\001\002\003\004",
	"\177\377\377\377",
	"\200\000\000\000",
	"\327\147\167\377",
	"\377\377\377\377",
};

int main(void)
{
	int             i;

	puts("LOAD Signed 4-Byte Integer");
	for (i = 0; i < DIM(values); i++)
	{
		printf("0x%02X%02X%02X%02X => %11ld => 0x%08lX\n",
			   (unsigned char)values[i][0], (unsigned char)values[i][1],
			   (unsigned char)values[i][2], (unsigned char)values[i][3],
			   ld_sint4(values[i]), (Uint4)ld_sint4(values[i]));
	}
	return(0);
}

#endif	/* TEST */
