/*
@(#)File:           $RCSfile: emalloc.c,v $
@(#)Version:        $Revision: 5.10 $
@(#)Last changed:   $Date: 2008/02/11 08:44:50 $
@(#)Purpose:        More secure memory allocation
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1989-93,1996-97,2003,2005,2008
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_emalloc_c[] = "@(#)$Id: emalloc.c,v 5.10 2008/02/11 08:44:50 jleffler Exp $";
#endif /* lint */

#include "emalloc.h"
#include "debug.h"
#include "stderr.h"
#include <stdlib.h>

/*
**  Note: under normal circumstances
**      MALLOC  <=> emalloc  <=> malloc
**      REALLOC <=> erealloc <=> realloc
**      FREE    <=> efree    <=> free
**  Under error conditions, the behaviour of these routines is different:
**  1.  FREE    does no damage when given a null pointer
**  2.  REALLOC does no damage when given a null pointer
**  3.  REALLOC does an error exit if it fails to allocate memory
**  4.  MALLOC  does an error exit if it fails to allocate memory
*/

#define ITEMSIZE    8

static void err_reporter(const char *);

static void (*err_function)(const char *) = err_reporter;

static const char no_memory[] = "out of memory\n";

static long     counter = 1;
static const char sz_format[] = "%07ld:%-17s: 0x%08X %8lu\n";
static const char pt_format[] = "%07ld:%-17s: 0x%08X\n";

static void err_reporter(const char *str)
{
    err_error("%s", str);
}

void emallocerror(void (*function)(const char *))
{
    err_function = function;
}

/* Secure memory allocation */
void *emalloc(size_t u)
{
    void           *cp;

    if ((cp = malloc(u)) == 0)
        (*err_function)(no_memory);
    TRACE((10, sz_format, counter++, "emalloc", cp, u));
    return(cp);
}

/* Secure allocation of zeroed memory */
void *ecalloc(size_t n, size_t s)
{
    void           *cp;

    if ((cp = calloc(n, s)) == 0)
        (*err_function)(no_memory);
    TRACE((10, sz_format, counter++, "ecalloc", cp, n * s));
    return(cp);
}

/* Secure memory re-allocation */
void *erealloc(void *s, size_t n)
{
    void           *cp;

    if (s == 0)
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

    if (cp == 0)
        (*err_function)(no_memory);

    return(cp);
}

/* Secure memory de-allocation */
void efree(void *s)
{
    if (s != 0)
    {
        TRACE((10, pt_format, counter++, "efree", s));
        free(s);
    }
}
