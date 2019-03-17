/*
@(#)File:           $RCSfile: symbol.c,v $
@(#)Version:        $Revision: 3.6 $
@(#)Last changed:   $Date: 2010/02/28 17:20:36 $
@(#)Purpose:        Symbol table management for RDSLIB and RDSLINK
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-92,1997,1999,2006,2010
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

/* -- Include Files */

#include "config.h"

#include <limits.h>
#include <string.h>

#include "emalloc.h"
#include "debug.h"
#include "rdslib.h"

/* -- Type Definitions */

typedef struct  Symbol  Symbol;

struct  Symbol
{
    Symbol  *next;      /* Link to next symbol */
    char    *name;      /* Name of symbol */
    int      flag;      /* Type of symbol */
    long     offset;    /* Offset of file which defines symbol in archive */
    long     size;      /* Size of file which defines symbol in archive */
    char    *file;      /* File (and archive) referring to this symbol */
};

/* -- Declarations */

static  Symbol   symlist[2] =           /* Empty list */
{
    { &symlist[1], NIL(char *), 0, 0, 0 },
    { &symlist[0], NIL(char *), 0, 0, 0 }
};
static  Symbol  *symhead = &symlist[0]; /* Head end of list */
static  Symbol  *symtail = &symlist[1]; /* Tail end of list */
static  Symbol  *symptr  = &symlist[0]; /* Position when stepping thru list */

#ifndef lint
static const char rcs[] = "@(#)$Id: symbol.c,v 3.6 2010/02/28 17:20:36 jleffler Exp $";
#endif

/* Compare two symbol entries */
int             sym_cmp(char *n1, int t1, char *n2, int t2)
{
    int             c1;

    if ((c1 = strcmp(n1, n2)) != 0)
        return (c1);
    else
        return (RDS_TYPE(t1) - RDS_TYPE(t2));
}

void sym_dump(const char *tag, FILE *fp)
{
    Symbol  *sp;

    fprintf(fp, "sym_dump: %s\n", tag);
    for (sp = symhead->next; sp != symtail; sp = sp->next)
    {
        const char *pad = " - ";
        const char *file = sp->file;
        if (file == 0)
        {
            pad = "";
            file = "";
        }
        fprintf(fp, "  0x%04X: %5ld : %5ld : %s%s%s\n",
                sp->flag, sp->size, sp->offset, sp->name, pad, file);
    }
    fprintf(fp, "sym_dump: complete (%s)\n", tag);
    fflush(fp);
}

/* Create new symbol entry -- insert at correct point in list */
static  Symbol  *sym_new(char *name, int type)
{
    Symbol  *sp;    /* New symbol */
    Symbol  *pp;    /* Following symbol in list */
    Symbol  *np;    /* Previous symbol in list */

    sp         = NOSTRICT(Symbol *, MALLOC(sizeof(Symbol)));
    sp->name   = NOSTRICT(char *,   MALLOC(strlen(name) + 1));
    sp->flag   = 0;
    sp->size   = 0;
    sp->offset = 0;
    sp->file   = NIL(char *);
    (void)strcpy(sp->name, name);

    /*
    **  Find where to insert new symbol.
    **  After loop, np is symbol prior to new symbol,
    **  and pp is symbol after new symbol.
    */
    for (np = symhead; (pp = np->next) != symtail; np = pp)
    {
        if (sym_cmp(pp->name, pp->flag, name, type) >= 0)
            break;
    }

    sp->next = pp;
    np->next = sp;

    return(sp);
}

/* Locate name in symbol table */
static  Symbol  *sym_find(char *name, int type)
{
    Symbol  *sp;
    int      c;

    for (sp = symhead->next; sp != symtail; sp = sp->next)
    {
        if ((c = sym_cmp(sp->name, sp->flag, name, type)) == 0)
            return(sp);
        else if (c > 0)
            break;
    }
    return(NIL(Symbol *));
}

/* Add name to table */
void    sym_put(char *name, int flag, long int offset, long int size, char *file)
{
    Symbol  *sp;

    if ((sp = sym_find(name, RDS_TYPE(flag))) == NIL(Symbol *))
        sp = sym_new(name, RDS_TYPE(flag));
    sp->flag |= flag;
    if (RDS_DEFN(flag))
    {
        if (sp->offset == 0)
        {
            sp->offset = offset;
            sp->size   = size;
        }
        else
            db_print(1, "warning - doubly defined symbol %s\n", sp->name);
    }
    else
        sp->file = file;
}

/*
**  Set system to return 1st symbol on next call to sym_nxt()
*/
void    sym_set(void)
{
    symptr = symhead->next;
}

/*
**  Return details of next symbol in list.
*/
int     sym_nxt(char **name, int *flag, long int *offset, long int *size, char **file)
{
    int status;

    if ((status = (symptr != symtail)))
    {
        *name   = symptr->name;
        *flag   = symptr->flag;
        *offset = symptr->offset;
        *size   = symptr->size;
        *file   = symptr->file;
        symptr  = symptr->next;
    }
    return(status);
}

/*
**  Zero list
*/
void    sym_zap(void)
{
    register Symbol *sp;
    register Symbol *np;

    for (sp = symhead; sp != symtail; sp = np)
    {
        np = sp->next;
        if (sp->name != NIL(char *))
        {
            FREE(sp->name);
            FREE(sp->file);
            FREE(sp);
        }
    }
    symhead->next = symtail;
}
