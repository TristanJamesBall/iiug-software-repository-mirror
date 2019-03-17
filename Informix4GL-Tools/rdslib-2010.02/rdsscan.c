/*
@(#)File:           $RCSfile: rdsscan.c,v $
@(#)Version:        $Revision: 3.14 $
@(#)Last changed:   $Date: 2010/08/31 18:18:40 $
@(#)Purpose:        Scan `.4go' files
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-92,1997,1999,2002-03,2006,2010
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

/* -- Include Files */

#define MAIN_PROGRAM
#define USE_JLSS_GETOPT

#include "config.h"

#include <assert.h>
#include <limits.h>
#include <stdio.h>
#include <string.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <ar.h>

#include "archive.h"
#include "debug.h"
#include "emalloc.h"
#include "rdslib.h"
#include "rdsscan.h"
#include "stderr.h"
#include "getopt.h"
#include "filter.h"

/* -- Type Definitions */

typedef struct stat Stat;

/* -- Declarations */

static const char usestr[] = "[-adpV][-D #] file [...]";

static int      rdsscan(FILE *fp, const char *name);
static void     rdslib(FILE *fp, const char *archive);

#ifndef lint
static const char rcs[] = "@(#)$Id: rdsscan.c,v 3.14 2010/08/31 18:18:40 jleffler Exp $";
#endif

int main(int argc, char **argv)
{
    int             opt;

    err_setarg0(argv[0]);
    opterr = 0;

    while ((opt = GETOPT(argc, argv, "adD:pV")) != EOF)
    {
        switch (opt)
        {
        case 'd':
            db_setdebug(2);
            break;
        case 'D':
            db_setdebug(atoi(optarg));
            break;
        case 'a':
            show_all_blocks++;
            break;
        case 'p':
            show_pcode_version++;
            break;
        case 'V':
            err_version("RDSSCAN", &"@(#)2010.02 " STR_SYSTEM[4]);
            break;
        default:
            err_usage(usestr);
            break;
        }
    }

    if (optind >= argc)
        err_usage(usestr);

    filter_stdout(argc, argv, optind, rdsscan);
    return (0);
}

/*
**  Process each file in turn
*/
static int rdsscan(FILE *fp, const char *name)
{
    Stat            s;
    char           *dot;

    if ((dot = strrchr(name, '.')) != NIL(char *) &&strcmp(dot, RDS_LIBEXT) == 0)
        rdslib(fp, name);
    else
    {
        if (fstat(fileno(fp), &s) != 0)
            err_error2("failed to stat file", name);
        scanfile(fp, NIL(char *), name, s.st_size, 0L, NIL(FILE *));
    }
    return(0);
}

/*
**  Process named library file
*/
static void     rdslib(FILE *fp, const char *archive)
{
    Archive         header;
    long            offset;

    db_print(1, "Processing archive %s\n", archive);
    (void) db_newindent();

    if ((fp = ar_check(fp)) == NIL(FILE *))
    {
        assert(ar_errno == -2);
        err_error2(archive, "is not an archive");
    }

    for (offset = ar_set(fp);
        (offset = ar_next(fp, offset, &header)) > 0;
        offset += AR_ROUND(header.ar_size))
    {
        TRACE((3, "About to scan: %s size %d offset 0x%08X\n",
                ar_member(&header), header.ar_size, offset));
        scanfile(fp, archive, ar_member(&header), header.ar_size, offset, NIL(FILE *));
    }

    (void) db_oldindent();
    db_print(1, "Finished archive %s\n", archive);
}

/*
**  Return name for type of object
*/
static char    *def_type(int type)
{
    return ((RDS_TYPE(type) == RDS_FUNC) ? "function" : "variable");
}

/*
** Process __.RDSLIB XDEFS section
** -- n:    Number of XDEFS in this block
** -- b:    XDEF data
** -- save: XDEF string list
** -- fp:   Input file (used in RDSLINK)
*/
/*ARGSUSED*/
void            block_0x22(int n, char *b, char *save, const char *archive, FILE *fp)
{
    int             i;
    long            x_offs;
    long            x_seek;
    long            x_size;
    int             x_type;
    char           *x_name;

    for (i = 0; i < n; i++)
    {
        x_offs = ldlong(&b[OP_0x22_NAME]);
        x_seek = ldlong(&b[OP_0x22_SEEK]);
        x_size = ldlong(&b[OP_0x22_SIZE]);
        x_type = b[OP_0x22_TYPE];
        x_name = &save[x_offs];
        db_print(2, "XDEF %s %s (offset %ld = 0x%04lx, size %ld)\n",
                 def_type(x_type), x_name, x_seek, x_seek, x_size);
        b += rds_block(OP_0x22)->b_multiplier;
    }
}
