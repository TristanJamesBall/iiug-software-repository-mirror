/*
@(#)File:            dbnames.ec
@(#)Version:         1.3
@(#)Last changed:    93/07/19
@(#)Purpose:         Print list of visible databases
@(#)Author:          John Cooke/Mark Jeske/Jonathan Leffler
*/

/*
**********************************************************
**	This code is derived from two almost identical      **
**	programs with the identifications preserved below:  **
**********************************************************
**	dbnames.ec                                          **
**	List all available database names.                  **
**	Mark J (Informix) 3-13-91                           **
**********************************************************
**	From: johnc@obelix (John Cooke)                     **
**	Quite a coincidence ....  I wrote THIS program:     **
**	program to get the names of all visible databases   **
**********************************************************
**	Compile using:                                      **
**	esql -o dbnames dbnames.ec $INFORMIXDIR/lib/librds.a       **
**********************************************************
*/

#ifndef lint
static char     sccs[] = "@(#)dbnames.ec	1.3 93/07/19";
#endif

#include <stdio.h>

#define MAXDBS    100
#define FASIZ     (MAXDBS * 19)

main(argc, argv)
int		argc;
char	**argv;
{
	int             ndbs;
	int             sqlcode;
	int             i;
	char           *dbsname[MAXDBS + 1];
	char            dbsarea[FASIZ];

	if ((sqlcode = sqgetdbs(&ndbs, dbsname, MAXDBS, dbsarea, FASIZ)) != 0)
	{
		fprintf(stderr, "%s: error code %d from sqgetdbs\n", argv[0], sqlcode);
		exit(1);
	}
	else
	{
		for (i = 0; i < ndbs; ++i)
			printf("%s\n", dbsname[i]);
	}

	return (0);
}

/*
** Routines compact and frmcmpr provided in e-mail from:
** Message-Id: <9209131735.AA01780@spsgate.sps.mot.com>
** From: uunet!hermes1.sps.mot.com!baskett (Bob Baskett)
** Date: Sun, 13 Sep 92 10:27:52 MST
*/

compact(frm, fcnt)
char          **frm;
int             fcnt;
{
	register char **to;
	register char **from;
	register char  *last = " ";
	int             same;

	from = to = frm;
	while (fcnt-- > 0)
	{
		same = stcmpr(last, *from);
		last = *from;
		if (same != 0)
			*to++ = *from++;
		else
			from++;
	}
	return(to - frm);
}

frmcmpr(n1, n2)
char          **n1;
char          **n2;
{
	return(stcmpr(*n1, *n2));
}
