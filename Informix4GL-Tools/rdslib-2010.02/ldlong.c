/*
@(#)File:           $RCSfile: ldlong.c,v $
@(#)Version:        $Revision: 2.4 $
@(#)Last changed:   $Date: 2007/04/17 16:01:14 $
@(#)Purpose:        C-ISAM style LDLONG(3)
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-91,1997,2005,2007
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#include "stldint.h"

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_ldlong_c[] = "@(#)$Id: ldlong.c,v 2.4 2007/04/17 16:01:14 jleffler Exp $";
#endif /* lint */

/*
**  Convert 4-byte character array into real long integer.
**  Works on both 680x0 and 80x86 type machines.
**  Slows 680x0 type machines up as it is then a no-op.
*/
Ulong ldlong(const char *s)
{
    int i;
    Ulong   j;

    for (i = j = 0; i < IX_SINT4_SIZE; i++)
    {
        j = (j << 8) | (*s++ & 0xFF);
    }
    return(j);
}

#ifdef TEST

#include <stdio.h>

#define DIM(x)  (sizeof(x)/sizeof(*(x)))

static const char values[][4] =
{
    "\001\002\003\004",
    "\127\147\167\377"
};

int main(void)
{
    int             i;

    for (i = 0; i < DIM(values); i++)
        printf("0x%02X%02X%02X%02X => 0x%08lX\n",
               (unsigned char)values[i][0], (unsigned char)values[i][1],
               (unsigned char)values[i][2], (unsigned char)values[i][3],
               ldlong(values[i]));
    return(0);
}

#endif /* TEST */
