/*
@(#)File:           $RCSfile: stdfilter.c,v $
@(#)Version:        $Revision: 2008.1 $
@(#)Last changed:   $Date: 2008/02/11 08:43:58 $
@(#)Purpose:        Standard File Filter
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1987-89,1991,1993,1996-99,2002-05,2008
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#include "filter.h"
#include "stderr.h"
#include <string.h>
#include <stdlib.h>
#include <errno.h>

static char *no_args[] = { "-", 0 };
static const char em_invoptnum[] = "invalid (negative) option number";

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_stdfilter_c[] = "@(#)$Id: stdfilter.c,v 2008.1 2008/02/11 08:43:58 jleffler Exp $";
#endif /* lint */

/*
**  Purpose:    Standard File Filter - output to stdout
**
**  Maintenance Log
**  ---------------
**  09/03/1987  JL    Original version stabilised
**  18/04/1988  JL    Now pass fp and file name to function
**  15/12/1991  JL    Upgrade for ANSI C
**  29/06/1993  JL    Rename to filter and accept optind argument
**  15/10/1996  JL    Remove non-ANSI support and ffilter(); rename file
**  31/03/1998  JL    Add support for continuing on error opening a file
**  01/08/2003  JL    Improved error handling (default continue, status
**                    from called function, status to calling code).
**  05/06/2004  JL    Return EXIT_SUCCESS or EXIT_FAILURE.
**
**  Arguments
**  ---------
**  argc            In: Number of arguments
**  argv            In: Argument list of program
**  optind          In: Offset in list to start at
**  function        In: Function to process file
**
**  Comments
**  --------
**  1.  For every non-flag option in the argument list, or standard input
**      if there are no non-flag arguments, run 'function' on file.
**  2.  If a file name is '-', use standard input.
**  3.  The optnum argument should normally be the value of optind as
**      supplied by getopt(3).  But it should be the index of the first
**      non-flag argument.
**  4.  Called function returns its status - 0 on success, other on failure.
**  5.  Function returns 0 if all files processed successfully, -1 otherwise.
*/

int filter_stdout(int argc, char **argv, int optnum, StdoutFilter function)
{
    int         i;
    FILE       *fp;
    const char *file;
    int         rc = EXIT_SUCCESS;

    if (optnum < 0)
        err_abort(em_invoptnum);
    else if (optnum >= argc)
    {
        argc = 1;
        argv = no_args;
        optnum = 0;
    }

    for (i = optnum; i < argc; i++)
    {
        if (strcmp(argv[i], "-") == 0)
        {
            file = "(standard input)";
            if ((*function)(stdin, file) != 0)
                rc = EXIT_FAILURE;
        }
        else if ((fp = fopen(argv[i], "r")) != NULL)
        {
            file = argv[i];
            if ((*function)(fp, file) != 0 ||
                filter_io_check(fp, file, stdout) != 0)
                rc = EXIT_FAILURE;
            fclose(fp);
        }
        else
        {
            err_sysrem("failed to open file %s\n", argv[i]);
            rc = EXIT_FAILURE;
        }
    }
    return(rc);
}

#ifdef TEST

/*
** Test program
** -- with no arguments, copies named files to standard output
** -- with -v argument, makes non-printing characters visible
** -- with -V argument, prints version information
*/

#include <ctype.h>
#include "getopt.h"

static void fcopy(FILE *f1, FILE *f2)
{
    char            buffer[BUFSIZ];
    int             n;

    while ((n = fread(buffer, sizeof(char), sizeof(buffer), f1)) > 0)
    {
        if (fwrite(buffer, sizeof(char), n, f2) != n)
            err_syserr("write failed");
    }
}

static int vis(FILE *ifp, const char *fn)
{
    int c;

    fprintf(stdout, "%s:\n", fn);
    while ((c = getc(ifp)) != EOF)
    {
        if (c == '\n' || c == '\t')
            putc(c, stdout);
        else if (c > 127 || !isprint(c))
            fprintf(stdout, "\\%03o", c);
        else
            putc(c, stdout);
    }
    return(0);
}

static int cat(FILE *ifp, const char *fn)
{
    fprintf(stdout, "%s:\n", fn);
    fcopy(ifp, stdout);
    return(0);
}

int main(int argc, char **argv)
{
    StdoutFilter fn = cat;
    int          rc;
    int          opt;

    err_setarg0(argv[0]);
    opterr = 0;
    while ((opt = getopt(argc, argv, "vV")) != EOF)
    {
        if (opt == 'V')
            err_version("STDFILTER", "$Revision: 2008.1 $ ($Date)");
        else if (opt == 'v')
            fn = vis;
        else
            err_usage("[-vV] [file ...]");
    }
    rc = filter_stdout(argc, argv, optind, fn);
    return(rc);
}

#endif /* TEST */
