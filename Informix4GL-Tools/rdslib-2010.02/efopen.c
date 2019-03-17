/*
@(#)File:           $RCSfile: efopen.c,v $
@(#)Version:        $Revision: 1.10 $
@(#)Last changed:   $Date: 2008/02/11 07:28:06 $
@(#)Purpose:        Open a file, exiting if it cannot be opened
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1991,1997,1999,2003,2005,2008
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#include "jlss.h"
#include "stderr.h"

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_efopen_c[] = "@(#)$Id: efopen.c,v 1.10 2008/02/11 07:28:06 jleffler Exp $";
#endif /* lint */

FILE *efopen(const char	*file, const char *mode)
{
	FILE	*fp;

	if ((fp = fopen(file, mode)) == NULL)
		err_syserr("failed to open file %s\n", file);
	return(fp);
}

#ifdef TEST

static const char non_file[] = "/some/incredibly/improbable/file/name";

int main(int argc, char **argv)
{
	FILE *fp;

	err_setarg0(argv[0]);

	fp = efopen("/dev/null", "r");
	fclose(fp);
	fp = efopen(non_file, "r");
	err_error("accidentally managed to open file %s\n", non_file);
	return(0);
}

#endif /* TEST */
