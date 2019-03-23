/*
@(#)File:            ivconv.h
@(#)Version:         1.1
@(#)Last changed:    97/03/31
@(#)Purpose:         Convert interval to decimal values
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1997
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#ifndef IVCONV_H
#define IVCONV_H

#ifdef MAIN_PROGRAM
#ifndef lint
static const char ivconv_h[] = "@(#)ivconv.h	1.1 97/03/31";
#endif	/* lint */
#endif	/* MAIN_PROGRAM */

#include <datetime.h>

/* Require input INTERVAL in the DAY-SECOND class */
extern int iv_seconds(intrvl_t *iv, dec_t *seconds);
extern int iv_minutes(intrvl_t *iv, dec_t *minutes);
extern int iv_hours(intrvl_t *iv, dec_t *hours);
extern int iv_days(intrvl_t *iv, dec_t *days);

/* Require input INTERVAL in the YEAR-MONTH class */
extern int iv_months(intrvl_t *iv, dec_t *months);
extern int iv_years(intrvl_t *iv, dec_t *years);

#endif	/* IVCONV_H */
