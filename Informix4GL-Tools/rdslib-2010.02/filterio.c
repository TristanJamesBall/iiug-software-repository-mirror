/*
@(#)File:           $RCSfile: filterio.c,v $
@(#)Version:        $Revision: 3.6 $
@(#)Last changed:   $Date: 2008/02/11 08:44:50 $
@(#)Purpose:        Perform standardized I/O error check for filter programs
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 2003,2005,2008
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#include "filter.h"
#include "stderr.h"

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_filterio_c[] = "@(#)$Id: filterio.c,v 3.6 2008/02/11 08:44:50 jleffler Exp $";
#endif /* lint */

int filter_io_check(FILE *ifp, const char *ifn, FILE *ofp)
{
    int rc = 0;
    if (ferror(ifp))
    {
        err_sysrem("read error on file %s\n", ifn);
        rc = -1;
    }
    if (ferror(ofp))
    {
        err_sysrem("write error on output file\n");
        rc = -1;
    }
    return(rc);
}

#ifdef TEST

#include <stdlib.h>

static int cat(FILE *ifp, const char *ifn, FILE *ofp)
{
    char buffer[4096];
    size_t nbytes;

    while ((nbytes = fread(buffer, sizeof(char), sizeof(buffer), ifp)) != 0)
    {
        if (fwrite(buffer, sizeof(char), nbytes, ofp) != nbytes)
        {
            err_syserr1("write failed");
            break;
        }
    }
    return(filter_io_check(ifp, ifn, ofp));
}

int main(int argc, char **argv)
{
    int rc = EXIT_SUCCESS;
    err_setarg0(argv[0]);
    if (filter_output(argc, argv, 1, cat) != 0)
        rc = EXIT_FAILURE;
    return(rc);
}

#endif /* TEST */
