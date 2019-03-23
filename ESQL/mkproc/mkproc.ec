/*
@(#)File:            $RCSfile: mkproc.ec,v $
@(#)Version:         $Revision: 2.2 $
@(#)Last Changed:    $Date: 1998/05/14 20:57:20 $
@(#)Purpose:         Create stored procedures from named files
@(#)Author:          Jonathan Leffler
@(#)Copyright:       (C) JLSS 1992-93,1998
*/

#include <stdio.h>
#include <sqlca.h>
#include "getopt.h"
#include "stderr.h"

static void mkproc(char *file, int tflag);
static void sql_error(const char *stmt, const char *obj);

static const char usestr[] = "[-stV] -d dbase procfile [...]";

#ifndef lint
static const char rcs[] = "@(#)$Id: mkproc.ec,v 2.2 1998/05/14 20:57:20 jleffler Exp $";
#endif

int     main(int argc, char **argv)
{
	int     i;
	int     dflag = 0;			/* Database selected */
	int     sflag = 1;			/* Echo file names? */
	int     tflag = 1;			/* Do transactions? */
	EXEC SQL BEGIN DECLARE SECTION;
	char   *dbase;
	EXEC SQL END DECLARE SECTION;

	setarg0(argv[0]);
	while ((i = GETOPT(argc, argv, "d:stV")) != EOF)
	{
		switch (i)
		{
		case 'd':
			dbase = optarg;
			dflag = 1;
			EXEC SQL DATABASE:dbase;
			sql_error("database", dbase);
			break;
		case 's':
			sflag = 0;
			break;
		case 't':
			tflag = 0;
			break;
		case 'V':
			version("MKPROC", &"@(#)$Revision: 2.2 $ ($Date: 1998/05/14 20:57:20 $)"[4]);
			break;
		default:
			usage(usestr);
			break;
		}
	}
	if (optind == argc || dflag == 0)
		usage(usestr);

	/* Don't echo file names if there is only one file */
	if (optind == argc - 1)
		sflag = 0;

	/* Transactions? */
	if (sqlca.sqlwarn.sqlwarn1 != 'W' && tflag == 1)
		tflag = 0;

	for (i = optind; i < argc; i++)
	{
		if (sflag)
			puts(argv[i]);
		mkproc(argv[i], tflag);
	}

	return(0);
}

static void sql_error(const char *stmt, const char *obj)
{
	char    buffer[512];

	if (sqlca.sqlcode != 0)
	{
		fprintf(stderr, "%s: %s %s\n", getarg0(), stmt, obj);
		rgetmsg(sqlca.sqlcode, buffer, sizeof(buffer));
		fprintf(stderr, "SQL %ld: ", sqlca.sqlcode);
		fprintf(stderr, buffer, sqlca.sqlerrm);
		if (sqlca.sqlerrd[1] != 0)
		{
			rgetmsg(sqlca.sqlerrd[1], buffer, sizeof(buffer));
			fprintf(stderr, "ISAM %ld: ", sqlca.sqlerrd[1]);
			fprintf(stderr, buffer, sqlca.sqlerrm);
		}
		exit(1);
	}
}

static void mkproc(char *file, int tflag)
{
	EXEC SQL BEGIN DECLARE SECTION;
	char   *procfile = file;
	EXEC SQL END DECLARE SECTION;

	if (tflag)
	{
		EXEC SQL BEGIN WORK;
		sql_error("begin", "work");;
	}

	EXEC SQL CREATE PROCEDURE FROM $procfile;
	sql_error("create procedure from", procfile);

	if (tflag)
	{
		EXEC SQL COMMIT WORK;
		sql_error("commit", "work");;
	}
}
