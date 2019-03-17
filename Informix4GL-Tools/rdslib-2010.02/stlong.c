/*
@(#)File:           $RCSfile: stlong.c,v $
@(#)Version:        $Revision: 2.4 $
@(#)Last changed:   $Date: 2007/04/17 16:01:14 $
@(#)Purpose:        C-ISAM style STLONG(3)
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-91,1997,2005,2007
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#include "stldint.h"

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_stlong_c[] = "@(#)$Id: stlong.c,v 2.4 2007/04/17 16:01:14 jleffler Exp $";
#endif /* lint */

/*
**	Convert long integer into 4-byte character array.
**	Works on both 680x0 and 80x86 type machines.
**	Slows 680x0 type machines up as it is then a no-op.
*/
void stlong(long int l, char *s)
{
	s += IX_SINT4_SIZE - 1;
	*s-- = l & 0xFF;
	l >>= 8;
	*s-- = l & 0xFF;
	l >>= 8;
	*s-- = l & 0xFF;
	l >>= 8;
	*s   = l & 0xFF;
}

#ifdef TEST

#include <stdio.h>

#define DIM(x)	(sizeof(x)/sizeof(*(x)))

static const long values[] =
{
	 0x01020304,
	 0x576777FF
};

int main(void)
{
	char            buff[4];
	long            i;

	for (i = 0; i < DIM(values); i++)
	{
		stlong(values[i], buff);
		printf("0x%08lX => 0x%02X%02X%02X%02X \n", values[i],
			   (unsigned char)buff[0], (unsigned char)buff[1],
			   (unsigned char)buff[2], (unsigned char)buff[3]);
	}
	return(0);
}

#endif	/* TEST */
