/*
@(#)File:           $RCSfile: bitmap.h,v $
@(#)Version:        $Revision: 1.8 $
@(#)Last changed:   $Date: 2008/02/11 07:39:36 $
@(#)Purpose:        Definitions for BitMap Package
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-92,1997,2005,2008
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

#ifndef BITMAP_H
#define BITMAP_H

#ifdef MAIN_PROGRAM
#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_bitmap_h[] = "@(#)$Id: bitmap.h,v 1.8 2008/02/11 07:39:36 jleffler Exp $";
#endif /* lint */
#endif /* MAIN_PROGRAM */

/* -- Constant Definitions */

#define MAXBITNUM   0x7FFF      /* 32k - 1 */

/* -- Declarations */

extern void bm_reset(void);
extern void bm_setbit(int);
extern void bm_rstbit(int);
extern int  bm_tstbit(int);
extern void bm_restart(void);
extern int  bm_nxtbit(void);

#endif /* BITMAP_H */
