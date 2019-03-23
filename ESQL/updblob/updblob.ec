/*
@(#)File:            updblob.ec
@(#)Version:         1.1
@(#)Last changed:    92/10/13
@(#)Purpose:         General program to update a blob from file
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1992
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#include <stdio.h>
#include <string.h>
#include <sqlca.h>
#include <locator.h>
#include <sqltypes.h>
#include "stderr.h"
#include "getopt.h"

#define BUFFSIZE	2048
#define NIL(x)		((x)0)
#define DIM(x)		(sizeof(x)/sizeof(*(x)))

extern void sql_error();
extern void locate_file();

static char usestr[] =
	"[-Vx] -d dbase -t table -c blobcolumn -k column=value,...  [-f] blobfile";

#ifndef lint
static char     sccs[] = "@(#)updblob.ec	1.1 92/10/13";
#endif

main(argc, argv)
int	argc;
char	**argv;
{
	EXEC SQL BEGIN DECLARE SECTION;
	char	*dbase = (char *)0;
	loc_t	blob;
	char	 stmt[BUFFSIZE];
	EXEC SQL END DECLARE SECTION;
	char	*table = (char *)0;
	char	*blobcol = (char *)0;
	int		 nkeycols = 0;
	char	*keycol[16];
	char	*keyval[16];
	char	*blobfile = (char *)0;
	int		 opt;
	char	*pad;
	char	*s;
	int		 i;
	int		 xflag = 0;
	int		 len;

	setarg0(argv[0]);
	while ((opt = getopt(argc, argv, "Vxd:t:c:k:f:")) != EOF)
	{
		switch (opt)
		{
		case 'x':
			xflag = 1;
			break;
		case 'V':
			puts(&"@(#):UPDBLOB:"[4]);
			exit(0);
			/*NOTREACHED*/
		case 't':
			table = optarg;
			break;
		case 'c':
			blobcol = optarg;
			break;
		case 'd':
			dbase = optarg;
			break;
		case 'f':
			blobfile = optarg;
			break;
		case 'k':
			nkeycols = parse_columns(optarg, keycol, keyval, DIM(keyval));
			break;
		default:
			usage(usestr);
			/*NOTREACHED*/
		}
	}

	if (blobfile == (char *)0 && optind == argc - 1)
		blobfile = argv[optind++];
	if (optind != argc || blobfile == NIL(char *) || dbase == NIL(char *) ||
		table == NIL(char *) || nkeycols == 0 || blobcol == NIL(char *))
		usage(usestr);

	locate_file(&blob, SQLBYTES, blobfile);
	EXEC SQL DATABASE :dbase;
	if (sqlca.sqlcode != 0)
		sql_error("database", dbase);

	sprintf(stmt, "UPDATE %s SET %s = ? WHERE", table, blobcol);
	pad = "";
	s = stmt + strlen(stmt);
	for (i = 0; i < nkeycols; i++)
	{
		sprintf(s, "%s %s = '%s'", pad, keycol[i], keyval[i]);
		pad = " AND";
		s += strlen(s);
	}

	if (xflag)
	{
		len = strlen(stmt);
		for (i = 0; i < len; i += 75)
			printf("%.75s\n", &stmt[i]);
	}

	EXEC SQL PREPARE p_update FROM :stmt;
	if (sqlca.sqlcode != 0)
		sql_error("prepare update", table);
	EXEC SQL EXECUTE p_update USING :blob;
	if (sqlca.sqlcode != 0)
		sql_error("execute update", table);

	return(0);
}

void locate_file(blob, type, file)
loc_t	*blob;
int		 type;
char	*file;
{
	blob->loc_indicator = 0;
	blob->loc_type = type;
	blob->loc_loctype = LOCFNAME;
	blob->loc_fname = file;
	blob->loc_oflags = LOC_RONLY;
	blob->loc_size = -1;
}

/* Database generated error */
void            sql_error(s1, s2)
char           *s1;
char           *s2;
{
	char            buffer[512];

	fflush(stdout);
	rgetmsg(sqlca.sqlcode, buffer, sizeof(buffer));
	fprintf(stderr, "SQL %d: ", sqlca.sqlcode);
	if (sqlca.sqlerrd[1] != 0)
		fprintf(stderr, "(ISAM %d) ", sqlca.sqlerrd[1]);
	fprintf(stderr, buffer, sqlca.sqlerrm);
	if (s1 != NIL(char *))
		fprintf(stderr, "%s %s\n", s1, (s2 ? s2 : ""));
}

char	*process_quote(optarg)
char	**optarg;
{
	char	*s = *optarg;
	char	 q = *s++;
	char	*p = s;
	char	 oc = '\0';		/* Anything except the quote in q */
	char	 c;

	while ((c == *s++) != '\0')
	{
		if (c == q && oc != '\\')
		{
			*(s-1) = '\0';
			break;
		}
		oc = c;
	}

	if (c != q)
		error2("unclosed quotes in key value", p - 1);

	*optarg = s;
	return(p);
}

int	 parse_columns(optarg, keycol, keyval, maxkey)
char	*optarg;
char	**keycol;
char	**keyval;
int		  maxkey;
{
	int		i;
	char	*s;

	for (i = 0; i < maxkey && *optarg != '\0'; i++)
	{
		if ((s = strchr(optarg, '=')) == NIL(char *))
			error2("key column format error (no '=')", optarg);
		*keycol++ = optarg;
		*s = '\0';
		optarg = s + 1;
		if (!*optarg)
			error2("key column with no key value", *(keycol-1));
		if (*optarg == '\'' || *optarg == '"')
			*keyval++ = process_quote(&optarg);
		else if ((s = strchr(optarg, ',')) == NIL(char *))
		{
			/* All done -- the only normal return from this code */
			*keyval++ = optarg;
			return(i+1);
		}
		else
		{
			*keyval++ = optarg;
			*s = '\0';
			optarg = s + 1;
		}
	}
	error2("too many key columns specified", optarg);
	/*NOTREACHED*/
}
