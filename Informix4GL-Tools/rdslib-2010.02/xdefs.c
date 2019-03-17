/*
@(#)File:            $RCSfile: xdefs.c,v $
@(#)Version:         $Revision: 3.5 $
@(#)Last changed:    $Date: 2010/08/31 18:18:26 $
@(#)Purpose:         Collect seeks and offsets needed
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1990-92,1997,2006
@(#)Product:         RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#include "config.h"

#include <limits.h>
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#include "rdsscan.h"
#include "rdslib.h"
#include "emalloc.h"
#include "debug.h"

static int      x_nentry;   /* Number of XDEFS */
static int      x_lentry;   /* Next XDEF to return */
static char    *x_block;    /* XDEF data block */
static char    *x_string;   /* XDEF string block */

static long     seeksize = 0;
global Seek    *seeklist = NIL(Seek *);

#ifndef lint
static const char rcs[] = "@(#)$Id: xdefs.c,v 3.5 2010/08/31 18:18:26 jleffler Exp $";
#endif

/*
**  Return name for type of object
*/
static char *def_type(int type)
{
    return((RDS_TYPE(type) == RDS_FUNC) ? "function" : "variable");
}

/*
** Set up XDEF list
*/
static void set_xdef(int n, char *b, char *s)
{
    x_nentry = n;
    x_lentry = 0;
    x_block  = b;
    x_string = s;
}

/*
**  Return next XDEF
**  Return 0 if there isn't one.
*/
static int xdef(char **x_name, int *x_type, long *x_seek, long *x_size)
{
    long    x_offs;

    (void) db_newindent();

    if (x_lentry >= x_nentry)
    {
        TRACE((4, "xdef: No XDEFs\n"));
        (void) db_oldindent();
        return(0);
    }

    x_offs  = ldlong(&x_block[OP_0x22_NAME]);
    *x_type = RDS_TYPE(x_block[OP_0x22_TYPE]);
    *x_name = &x_string[x_offs];
    *x_seek = ldlong(&x_block[OP_0x22_SEEK]);
    *x_size = ldlong(&x_block[OP_0x22_SIZE]);

    x_lentry++;
    x_block += rds_block(OP_0x22)->b_multiplier;

    TRACE((4, "xdef: XDEF %s %s\n", def_type(*x_type), *x_name));
    (void) db_oldindent();

    return(1);
}

/*
** Locate next UDEF.
** Return zero if there isn't one.
** -- u_name: Out: undefined symbol name
** -- u_type: Out: undefined symbol type
** -- u_file: Out: file containing reference to undefined symbol
*/
static int udef(char **u_name, int *u_type, char **u_file)
{
    int  c;
    long u_offset;
    long u_length;

    (void) db_newindent();
    while ((c = sym_nxt(u_name, u_type, &u_offset, &u_length, u_file)) != 0)
    {
        if ((*u_type & RDS_XDEF) != RDS_XDEF)
            break;
        TRACE((5, "udef: %s %s is defined\n", def_type(*u_type), *u_name));
    }
    if (c != 0)
    {
        *u_type = RDS_TYPE(*u_type);
        TRACE((4, "udef: UDEF %s %s\n", def_type(*u_type), *u_name));
    }
    else
        TRACE((4, "udef: No (more) UDEFS\n"));
    (void) db_oldindent();
    return(c);
}

/*
**  Count number of defined symbols
**  Eric Wilde <ewilde@bsmdevelopment.com> 2006-11-15
*/
int count_defs(void)
{
    char *u_name;
    char *u_file;
    int   u_type;
    long  u_offset;
    long  u_length;
    int   def_count;

    sym_set();
    def_count = 0;
    while (sym_nxt(&u_name, &u_type, &u_offset, &u_length, &u_file) != 0)
    {
        if ((u_type & RDS_XDEF) == RDS_XDEF)
            def_count++;
    }

    return(def_count);
}

/*
**  Print still unsatisfied references
*/
void print_undefs(void)
{
    char *u_name;
    char *u_file;
    int   u_type;
    int done = FALSE;

    sym_set();
    while (udef(&u_name, &u_type, &u_file) != 0)
    {
        const char *pad = "\t";
        if (!done)
        {
            fprintf(stderr, "Unsatisfied references\n");
            done = TRUE;
        }
        if (u_file == 0)
        {
            pad = "";
            u_file = "";
        }
        fprintf(stderr, "%8.8s  %s%s%s\n", def_type(u_type), u_name, pad, u_file);
    }
}

/*
** Compare two seek values
*/
static int      seek_cmp(const void *s1, const void *s2)
{
    long            l1 = NOSTRICT(Seek *, s1)->seek;
    long            l2 = NOSTRICT(Seek *, s2)->seek;

    assert(l1 > 0);
    assert(l2 > 0);
    return(l2 - l1);
}

/*
** Locate list of seeks which will satisfy undefined references
** -- n: Number of entries in block
** -- b: Data for block
** -- s: Saved data for block (string list)
*/
int             loc_xdefs(int n, char *b, char *s)
{
    int             u_type; /* Undefined type */
    char           *u_name; /* Undefined name */
    char           *u_file; /* File refencing undef */
    char           *x_name; /* Defined name */
    int             x_type; /* Defined type */
    long            x_seek; /* Seek to file containing defined name */
    long            x_size; /* Size of file containing defined name */
    int             nseeks; /* Number of satisfied undefined symbols */
    int             c;      /* Result of string comparison */

    /**
    **  Premisses:
    **  A. sym_nxt() returns names in sorted order.
    **  B. __.RDSLIB XDEFS section refers to names in sorted order.
    **
    **  Outline of algorithm:
    **  1.  Locate first undefined symbol (UDEF).
    **  2.  For each defined symbol (XDEF) mentioned in the XDEFS section:
    **      3.  If XDEF matches UDEF, add seek to list and find next UDEF.
    **      4.  Else if UDEF comes before XDEF in sort order, find next UDEF.
    **  5.  Sort seek list.
    **  6.  Return number of seeks.
    */

    (void) db_newindent();

    /* Are there any symbols in this OP_0x22 block? */
    if (n <= 0)
    {
        TRACE((1, "loc_xdefs: No symbols in OP_0x22.  Empty archive?\n"));
        (void) db_oldindent();
        return(0);
    }

    sym_set();
    set_xdef(n, b, s);

    /* Find first undefined symbol */
    if (udef(&u_name, &u_type, &u_file) == 0)
    {
        /* No undefined symbols */
        TRACE((9, "loc_xdefs: No undefined symbols\n"));
        (void) db_oldindent();
        return(0);
    }

    /* Find first defined symbol */
    if (xdef(&x_name, &x_type, &x_seek, &x_size) == 0)
    {
        /* No defined symbols -- oops! */
        TRACE((9, "loc_xdefs: No defined symbols -- ooops!\n"));
        (void) db_oldindent();
        return(0);
    }

    /**
    ** Allocate space for seek list.
    ** Clean up existing seeklist if it is too small.
    ** Cannot need more space than one seek for every XDEF.
    */
    if (seeksize < n)
    {
        FREE(seeklist);
        seeksize = n;
        seeklist = NOSTRICT(Seek *, MALLOC(sizeof(Seek) * n));
    }

    nseeks = 0;
    while (TRUE)
    {
        c = sym_cmp(x_name, x_type, u_name, u_type);
        if (c == 0)
        {
            TRACE((3, "loc_xdefs: Located XDEF for %s %s\n", def_type(x_type), x_name));
            seeklist[nseeks].seek = x_seek;
            seeklist[nseeks].size = x_size;
            seeklist[nseeks].file = u_file;
            seeklist[nseeks].name = x_name;
            seeklist[nseeks].tail = (RDS_TYPE(x_type) == RDS_FUNC) ? "()" : "";
            nseeks++;
        }
        if (c >= 0)
        {
            if (udef(&u_name, &u_type, &u_file) == 0)
                break;
        }
        if (c <= 0)
        {
            if (xdef(&x_name, &x_type, &x_seek, &x_size) == 0)
                break;
        }
    }

    qsort((char *) seeklist, nseeks, sizeof(Seek), seek_cmp);

    TRACE((9, "loc_xdefs: returning %d\n", nseeks));
    (void) db_oldindent();
    return(nseeks);
}
