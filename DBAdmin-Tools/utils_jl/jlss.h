/*
@(#)File:            $RCSfile: jlss.h,v $
@(#)Version:         $Revision: 1.3 $
@(#)Last changed:    $Date: 1997/05/01 10:43:18 $
@(#)Purpose:         JLSS Library Functions
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1997
@(#)Product:         JLSS Informix Administration Tools Version 2 (1997-05-12)
*/

/*TABSTOP=4*/

#ifndef JLSS_H
#define JLSS_H

#ifdef MAIN_PROGRAM
#ifndef lint
static const char jlss_h[] = "$Id: jlss.h,v 1.3 1997/05/01 10:43:18 johnl Exp $";
#endif	/* lint */
#endif	/* MAIN_PROGRAM */

#include <stdio.h>

extern FILE *efopen(const char *name, const char *mode);
extern char *vstrcpy(char *s1, int n, ...);
extern const char *cistrstr(const char *s1, const char *s2);
extern int  cistrcmp(const char *s1, const char *s2);
extern void fcopy(FILE *f1, FILE *f2);
extern void image_print(FILE *fp, long offset, char *buffer, long nbytes);

#endif	/* JLSS_H */
