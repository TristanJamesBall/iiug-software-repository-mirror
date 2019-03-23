/*
@(#)File:            stderr.c
@(#)Version:         6.2
@(#)Last changed:    91/12/22
@(#)Purpose:         Error reporting routines -- using stdio
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1991
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#include "stderr.h"

#ifdef __STDC__
#include <stdarg.h>
#else
#include <varargs.h>
#endif /* __STDC__ */

#define global		/* Defined here -- accessible elsewhere */
#define NIL(x)		((x)0)
#define MAX_CLEANUPS	32	/* Same as Standard C for atexit */

static void     (*cleanuplist[MAX_CLEANUPS])();
static int      n_cleanups = 0;
static char     _arg0[15] = "**undefined**";	/* Actual string */
global char    *arg0 = _arg0;	/* Name of command */

#ifndef lint
static char     sccs[] = "@(#)stderr.c	6.2 91/12/22";
#endif	/* lint */

void            err_setcleanup(p)
void            (*p)();
{
	if (n_cleanups < MAX_CLEANUPS)
		cleanuplist[n_cleanups++] = p;
}

void            remark2(s1, s2)
char           *s1;			/* In: First  error message string */
char           *s2;			/* In: Second error message string */
{
	err_report(ERR_REM, ERR_STAT, "%s %s\n", (s1), (s2));
}

void            remark(s1)
char           *s1;			/* In: Error message */
{
	err_report(ERR_REM, ERR_STAT, "%s\n", (s1));
}

void            error2(s1, s2)
char           *s1;			/* In: First  error message string */
char           *s2;			/* In: Second error message string */
{
	err_report(ERR_ERR, ERR_STAT, "%s %s\n", (s1), (s2));
}

void            error(s1)
char           *s1;			/* In: Error message */
{
	err_report(ERR_ERR, ERR_STAT, "%s\n", (s1));
}

void            stop(s1)
char           *s1;			/* In: Error message */
{
	err_report(ERR_ABT, ERR_STAT, "%s\n", (s1));
}

void            usage(s1)
char           *s1;			/* In: Usage message */
{
	err_report(ERR_USE, ERR_STAT, (s1));
}

void            setarg0(s)
char           *s;				/* In: argv[0] */
{
	char           *cp;

	while ((cp = strrchr(s, '/')) != NIL(char *) &&*(cp + 1) == '\0')
		*cp = '\0';
	(void)strncpy(_arg0, ((cp == NIL(char *)) ? s : cp + 1), 14);
}

/* VARARGS */
#ifdef __STDC__
void            err_report(int flags, int estat, char *string,...)
#else
void            err_report(va_alist)
va_dcl
#endif	/* __STDC__ */
{
	int             i;
	va_list         args;

#ifndef __STDC__
	int             flags;
	int             estat;
	char           *string;

	va_start(args);
	flags = va_arg(args, int);
	estat = va_arg(args, int);
	string = va_arg(args, char *);
#else
	va_start(args, string);
#endif	/* __STDC__ */

	if (flags & ERR_FLUSH)
		(void)fflush(stdout);
	if (flags & ERR_USAGE)
		(void)fprintf(stderr, "Usage: %s %s\n", arg0, string);
	else if (flags & ERR_COMM)
	{
		(void)fprintf(stderr, "%s: ", arg0);
		(void)vfprintf(stderr, string, args);
	}
	if (flags & ERR_ABORT)
		abort();
	if (flags & ERR_EXIT)
	{
		for (i = 0; i < n_cleanups; i++)
			(*cleanuplist[i])();
		exit(estat);
	}
}
