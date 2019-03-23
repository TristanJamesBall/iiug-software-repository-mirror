/*
@(#)File:            $RCSfile: chkmsg.ec,v $
@(#)Version:         $Revision: 1.1 $
@(#)Last changed:    $Date: 1997/03/28 14:28:12 $
@(#)Purpose:         Check specified message numbers
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1997
*/

/*TABSTOP=4*/

#define MAIN_PROGRAM
#include <stdio.h>
#include <stdlib.h>
#include "stderr.h"
#include "getopt.h"
#include "range.h"

#define	NIL(x)		((x)0)

/* -- Declarations */

static const char usestr[] = "[-qV] lo[-hi] ...";

#ifndef lint
static const char sccs[] = "@(#)$Id: chkmsg.ec,v 1.1 1997/03/28 14:28:12 johnl Exp $";
#endif

static int chkmsg(char *arg, int qflag)
{
	int estat = EXIT_SUCCESS;
	long lo;
	long hi;
	char *endp;
	long msg;

	endp = numeric_range(arg, &lo, &hi);
	if (endp == arg || *endp != '\0')
		err_report(ERR_ERR, ERR_STAT,
			"Non-numeric character after range '%s'\n", arg);

	for (msg = lo; msg <= hi; msg++)
	{
		int actlen;
		long err;
		char buffer[BUFSIZ];
		if ((err = rgetlmsg(msg, buffer, sizeof(buffer), &actlen)) != 0)
		{
			err_report(ERR_REM, ERR_STAT,
				"cannot locate message %ld -- error %ld\n", msg, err);
			estat = EXIT_FAILURE;
		}
		else if (qflag == 0)
		{
			printf("%ld: %s", msg, buffer);
			if (actlen >= sizeof(buffer))
				putchar('\n');
		}
	}
	return(estat);
}

int main(int argc, char **argv)
{
	int i;
	int opt;
	int nstat;
	int estat = EXIT_SUCCESS;
	int qflag = 0;
	int nflag = 0;

	setarg0(argv[0]);

	while ((opt = getopt(argc, argv, "qV0:1:2:3:4:5:6:7:8:9:")) != EOF)
	{
		switch (opt)
		{
		case 'q':
			qflag = 1;
			break;
		case 'V':
			version("CHKMSG", "$Revision: 1.1 $ ($Date: 1997/03/28 14:28:12 $)");
			break;

		case '0':
		case '1':
		case '2':
		case '3':
		case '4':
		case '5':
		case '6':
		case '7':
		case '8':
		case '9':
			/* GETOPT() is probably not the right tool for this job! */
			nstat = chkmsg(optarg-2, qflag);
			if (estat == EXIT_SUCCESS)
				estat = nstat;
			nflag = 1;
			break;

		default:
			usage(usestr);
			break;
		}
	}

	if (optind >= argc && nflag == 0)
		usage(usestr);

	for (i = optind; i < argc; i++)
	{
		nstat = chkmsg(argv[i], qflag);
		if (estat == EXIT_SUCCESS)
			estat = nstat;
	}

	return(estat);
}
