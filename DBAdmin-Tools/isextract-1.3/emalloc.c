/*
@(#)File:            $RCSfile: emalloc.c,v $
@(#)Version:         $Revision: 5.3 $
@(#)Last changed:    $Date: 1997/06/02 16:41:57 $
@(#)Purpose:         More secure memory allocation
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1989-93,1996-97
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#ifndef lint
static const char rcs[] = "@(#)$Id: emalloc.c,v 5.3 1997/06/02 16:41:57 johnl Exp $";
#endif

#include <stdlib.h>
#include <stdio.h>
#include "emalloc.h"
#include "debug.h"
#include "stderr.h"

/*
**	Note: under normal circumstances
**		MALLOC  <=> emalloc  <=> malloc
**		REALLOC <=> erealloc <=> realloc
**		FREE    <=> efree    <=> free
**	Under error conditions, the behaviour of these routines is different:
**	1.	FREE    does no damage when given a null pointer
**	2.	REALLOC does no damage when given a null pointer
**	3.	REALLOC does an error exit if it fails to allocate memory
**	4.	MALLOC  does an error exit if it fails to allocate memory
*/

#define	NIL(x)		((x)0)
#define ITEMSIZE	8

static const char no_memory[] = "out of memory";

#ifdef DEBUG
static long     counter = 1;
static const char sz_format[] = "%07ld:%-17s: 0x%08X %8lu\n";
static const char pt_format[] = "%07ld:%-17s: 0x%08X\n";
#endif	/* DEBUG */

/* Secure memory allocation */
void           *emalloc(size_t u)
{
	void           *cp;

	if ((cp = malloc(u)) == NIL(void *))
		error(no_memory);
	TRACE((10, sz_format, counter++, "emalloc", cp, u));
	return(cp);
}

/* Secure allocation of zeroed memory */
void           *ecalloc(size_t n, size_t s)
{
	void           *cp;

	if ((cp = calloc(n, s)) == NIL(void *))
		error(no_memory);
	TRACE((10, sz_format, counter++, "ecalloc", cp, n * s));
	return(cp);
}

/* Secure memory re-allocation */
void           *erealloc(void *s, size_t n)
{
	void           *cp;

	if (s == NIL(void *))
	{
		cp = malloc(n);
		TRACE((10, sz_format, counter++, "erealloc-malloc", cp, n));
	}
	else
	{
		TRACE((10, pt_format, counter++, "erealloc-realloc1", s));
		cp = realloc(s, n);
		TRACE((10, sz_format, counter++, "erealloc-realloc2", cp, n));
	}

	if (cp == NIL(void *))
		error(no_memory);

	return(cp);
}

/* Secure memory de-allocation */
void            efree(void *s)
{
	if (s != NIL(void *))
	{
		TRACE((10, pt_format, counter++, "efree", s));
		free(s);
	}
}
