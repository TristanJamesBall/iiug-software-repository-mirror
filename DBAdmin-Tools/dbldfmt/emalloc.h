/*
@(#)File:            $RCSfile: emalloc.h,v $
@(#)Version:         $Revision: 5.4 $
@(#)Last changed:    $Date: 1997/06/17 18:53:28 $
@(#)Purpose:         Interfaces to routines in emalloc.c
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1990,1992-93,1996-97
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#ifndef EMALLOC_H
#define EMALLOC_H

#ifdef MAIN_PROGRAM
#ifndef lint
static const char emalloc_h[] = "@(#)$Id: emalloc.h,v 5.4 1997/06/17 18:53:28 johnl Exp $";
#endif	/* lint */
#endif	/* MAIN_PROGRAM */

#include <stdlib.h>

/* -- Macro Definitions	*/

/* Make it easier to avoid using emalloc() et al */
#ifdef USE_REAL_MALLOC
#define MALLOC(n)		malloc((n))
#define CALLOC(n, s)	calloc((n), (s))
#define REALLOC(s, n)	realloc((s), (n))
#define FREE(s)			free((s))
#endif /* USE_REAL_MALLOC */

#ifndef MALLOC
#define MALLOC(n)		emalloc((size_t)(n))
#endif /* MALLOC */

#ifndef CALLOC
#define CALLOC(n, s)	ecalloc((size_t)(n), (size_t)(s))
#endif /* CALLOC */

#ifndef REALLOC
#define REALLOC(s, n)	erealloc((void *)(s), (size_t)(n))
#endif /* REALLOC */

#ifndef FREE
#define FREE(s)			efree((void *)(s))
#endif /* FREE */

#ifndef NOSTRICT
#ifdef lint
#define NOSTRICT(type, exp)	((type)((exp) ? 0 : 0))
#else
#define NOSTRICT(type, exp)	((type)(exp))
#endif
#endif /* NOSTRICT */

/* -- Declarations */

extern void     *emalloc(size_t nbytes);
extern void     *ecalloc(size_t nitems, size_t size);
extern void     *erealloc(void *space, size_t nbytes);
extern void     efree(void *space);

#endif	/* EMALLOC_H */
