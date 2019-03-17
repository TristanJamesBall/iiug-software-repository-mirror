/*
@(#)File:           $RCSfile: bitmap.c,v $
@(#)Version:        $Revision: 1.10 $
@(#)Last changed:   $Date: 2008/07/06 16:03:27 $
@(#)Purpose:        Bitmap functions
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-91,1997,2000,2005,2008
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

/*
**  BITMAP Functions.
**  bm_reset()      -- zero entire bitmap
**  bm_setbit()     -- set indicated bit
**  bm_rstbit()     -- reset indicated bit
**  bm_tstbit()     -- test indicated bit
**  bm_restart()    -- reset iterator to start of bitmap
**  bm_nxtbit()     -- get next bit number (iterator)
**
**  BITMAP Limitations.
**  Bit numbers in range 0..0x7FFF are supported.
**  Larger bit numbers are treated as zero by bm_tstbit(),
**  and cannot be set by bm_setbit() or reset by bm_rstbit(),
**  and cannot be iterated over by bm_nxtbit().
*/

#include "bitmap.h"
#include "debug.h"
#include <limits.h>

#ifndef LONG_BIT
#ifndef CHAR_BIT
/* No LONG_BIT defined, nor CHAR_BIT. Damn <limits.h>!!! */
/* Assume 8-bit characters */
#define CHAR_BIT    8
#endif /* CHAR_BIT */
#define LONG_BIT    (sizeof(long)*CHAR_BIT)
#endif /* LONG_BIT */

typedef unsigned long   Ulong;

static  Ulong   bitmap[(MAXBITNUM+1)/LONG_BIT];
static  int     maxbitset = -1;     /* Maximum bit set   by bm_setbit() */
static  int     lstbitret = -1;     /* Last bit returned by bm_nxtbit() */

/* Used to set and reset specified bit */
static const Ulong bitmask[] =
{
    0x00000001, 0x00000002, 0x00000004, 0x00000008,
    0x00000010, 0x00000020, 0x00000040, 0x00000080,
    0x00000100, 0x00000200, 0x00000400, 0x00000800,
    0x00001000, 0x00002000, 0x00004000, 0x00008000,
    0x00010000, 0x00020000, 0x00040000, 0x00080000,
    0x00100000, 0x00200000, 0x00400000, 0x00800000,
    0x01000000, 0x02000000, 0x04000000, 0x08000000,
    0x10000000, 0x20000000, 0x40000000, 0x80000000,
    0x00000000
};

/* Used to test whether any bits are set in higher order bits */
static const Ulong tstmask[] =
{
    0xFFFFFFFF, 0xFFFFFFFE, 0xFFFFFFFC, 0xFFFFFFF8,
    0xFFFFFFF0, 0xFFFFFFE0, 0xFFFFFFC0, 0xFFFFFF80,
    0xFFFFFF00, 0xFFFFFE00, 0xFFFFFC00, 0xFFFFF800,
    0xFFFFF000, 0xFFFFE000, 0xFFFFC000, 0xFFFF8000,
    0xFFFF0000, 0xFFFE0000, 0xFFFC0000, 0xFFF80000,
    0xFFF00000, 0xFFE00000, 0xFFC00000, 0xFF800000,
    0xFF000000, 0xFE000000, 0xFC000000, 0xF8000000,
    0xF0000000, 0xE0000000, 0xC0000000, 0x80000000,
    0x00000000
};

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_bitmap_c[] = "@(#)$Id: bitmap.c,v 1.10 2008/07/06 16:03:27 jleffler Exp $";
#endif /* lint */

/* Zero entire bitmap */
void bm_reset(void)
{
    register Ulong  *lp;
    register Ulong  *ep;

    ep = bitmap + ((maxbitset + LONG_BIT - 1) / LONG_BIT);
    lp = bitmap;
    while (lp < ep)
        *lp++ = 0;
    maxbitset = -1;
    lstbitret = -1;
}

/* Set bit in bitmap */
void bm_setbit(int bitno)
{
    register Ulong  *lp;
    register Ulong   mask;

    if (bitno > MAXBITNUM || bitno < 0)
        return;
    lp   = bitmap + (bitno / LONG_BIT);
    mask = bitmask[bitno % LONG_BIT];
    *lp |= mask;
    if (bitno > maxbitset)
        maxbitset = bitno;
    TRACE((10, "Bit %d set in bitmap[%d]\n", bitno, lp-bitmap));
}

/* Reset bit in bitmap */
void bm_rstbit(int bitno)
{
    register Ulong  *lp;
    register Ulong   mask;

    /* NB: bm_rstbit() is asymmetric with bm_setbit() */
    if (bitno > maxbitset || bitno < 0)
        return;
    lp   = bitmap + (bitno / LONG_BIT);
    mask = bitmask[bitno % LONG_BIT];
    *lp &= ~mask;
    TRACE((10, "Bit %d reset in bitmap[%d]\n", bitno, lp-bitmap));
}

/* Test bit in bitmap */
int bm_tstbit(int bitno)
{
    register Ulong  *lp;
    register Ulong   mask;

    /* NB: bm_tstbit() is asymmetric with bm_setbit() */
    if (bitno > maxbitset || bitno < 0)
        return(0);
    lp   = bitmap + (bitno / LONG_BIT);
    mask = bitmask[bitno % LONG_BIT];
    TRACE((10, "Bit %d tested in bitmap[%d]\n", bitno, lp-bitmap));
    return((*lp & mask) != 0);
}

/* Restart iteration through bitmap */
void bm_restart(void)
{
    lstbitret = -1;
}

/* Fetch number of next set bit -- non-destructive */
int bm_nxtbit(void)
{
    register Ulong  *lp;
    register Ulong  *ep;
    register Ulong   mask;
    register Ulong   mapval;
    register int     bitno;

    bitno = lstbitret + 1;
    if (bitno > maxbitset)
    {
        TRACE((10, "All set bits returned -- 1\n"));
        return(-1);
    }
    TRACE((20, "bitno = %d, maxbitset = %d\n", bitno, maxbitset));
    lp   = bitmap + (bitno / LONG_BIT);
    ep   = bitmap + ((maxbitset + LONG_BIT - 1) / LONG_BIT);
    mask = tstmask[bitno % LONG_BIT];
    TRACE((20, "Lp = %d, Ep = %d, Mask = 0x%08lX\n", lp - bitmap, ep - bitmap, mask));

    /* Skip all-zero fields */
    while (lp < ep && (*lp & mask) == 0)
    {
        TRACE((20, "Skip all-zeroes (idx = %d)\n", lp - bitmap));
        mask = tstmask[0];
        lp++;
    }

    /* *lp should have at least one bit set unless bm_rstbit() was used */
    if ((*lp & mask) != 0)
    {
        /* There's a bit set in the current Ulong */
        mapval = (*lp & mask);
        TRACE((20, "mapval = %d\n", mapval));
        bitno = 0;
        while ((mapval & 0x01) == 0)
        {
            mapval >>= 1;
            bitno++;
        }
        TRACE((20, "idx = %d, bitno = %d\n", lp - bitmap, bitno));
        lstbitret = bitno + (lp - bitmap) * LONG_BIT;
        TRACE((10, "Bit %d returned by bm_nxtbit()\n", lstbitret));
        return(lstbitret);
    }
    else
    {
        lstbitret = maxbitset;
        TRACE((10, "All set bits returned -- 1\n"));
        return(-1);
    }
}

#ifdef TEST
#include <stdio.h>
/*
** KSH random number generator script
** pad=""
** for i in 1 2 3 4 5 6 7 8 9 0
** do
**     for j in 1 2 3 4 5 6 7 8 9 0
**     do
**         echo "$pad$RANDOM\c"
**         pad=", "
**     done
**     echo
** done
*/

#define DIM(x)  (sizeof(x)/sizeof(*(x)))

static int bitnos[] =
{
/* Non-random data: */
0, 1, 32766, 32767, 32768, -1,  /* Extrema testing */
0, 1, 32766, 32767,             /* Duplicate testing */
30, 31, 32, 33, 34,             /* Boundary testing (32-bit longs) */
62, 63, 64, 65, 66,             /* Boundary testing (64-bit longs) */
2, 4, 6, 7, 9, 13, 18,          /* Semi-random small values */

/* Random data: */
10953, 19262, 19041, 5776, 4959, 3942, 31635, 18926, 31484, 4122,
2549, 11827, 28048, 23408, 23354, 28097, 7807, 26327, 17283, 17679,
18056, 3522, 23712, 28468, 857, 20240, 5381, 20276, 5358, 30013,
12942, 25102, 5293, 5451, 17650, 17793, 579, 4206, 17417, 24482,
16956, 1146, 21950, 29471, 27237, 22285, 30674, 11345, 30689, 18300,
2389, 29443, 19213, 13182, 28645, 3332, 1301, 31387, 21669, 23919,
9043, 11346, 13565, 19637, 29803, 27917, 17171, 9583, 17191, 15813,
21004, 29157, 21267, 4725, 18947, 9821, 2776, 25408, 24518, 9253,
26713, 9313, 3155, 24928, 6799, 20694, 21, 16784, 23845, 29644,
3550, 27367, 29139, 23753, 18851, 9293, 21370, 27292, 22267, 2096
};

extern void test_fetch(void);
extern void test_reset(void);
extern void test_set(void);
extern void test_test(void);

int main(void)
{
    test_set();
    test_fetch();

    printf("zero bitmap\n");
    bm_reset();
    test_fetch();

    test_set();
    test_reset();
    test_fetch();
    test_test();

    return(0);
}

void test_fetch(void)
{
    int             i;
    int             j;
    char           *pad;

    bm_restart();
    pad = "fetch ";
    printf("fetching bits\n%s", pad);
    for (j = 1; (i = bm_nxtbit()) >= 0; j++)
    {
        printf("%5d%s", i, (j % 10 == 0) ? pad : " ");
        pad = "\nfetch ";
    }
    putchar('\n');
}

void test_set(void)
{
    int             i;
    char           *pad;

    pad = "set ";
    printf("setting bits\n%s", pad);
    for (i = 0; i < DIM(bitnos); i++)
    {
        printf("%5d%s", bitnos[i], ((i + 1) % 10 == 0) ? pad : " ");
        bm_setbit(bitnos[i]);
        pad = "\nset ";
    }
    putchar('\n');
}

void test_reset(void)
{
    int             i;
    int             j;
    char           *pad;

    pad = "reset ";
    printf("resetting half the set bits\n%s", pad);
    j = 0;
    for (i = 0; i < DIM(bitnos); i += 2)
    {
        printf("%5d%s", bitnos[i], (++j % 10 == 0) ? pad : " ");
        bm_rstbit(bitnos[i]);
        pad = "\nreset ";
    }
    putchar('\n');
}

void test_test(void)
{
    int             i;
    int             j;
    char           *pad;

    pad = "test ";
    printf("testing bits\n%s", pad);
    j = 0;
    for (i = 0; i < DIM(bitnos); i++)
    {
        j++;
        printf("%5d = %d;%s", bitnos[i], bm_tstbit(bitnos[i]),
               (j % 5 == 0) ? pad : " ");
        pad = "\ntest ";
    }
    putchar('\n');
}

#endif /* TEST */
