/*
@(#)File:            $RCSfile: stderr.c,v $
@(#)Version:         $Revision: 6.9 $
@(#)Last changed:    $Date: 1997/04/29 11:46:23 $
@(#)Purpose:         Error reporting routines -- using stdio
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1988-91,1996-97
@(#)Product:         JLSS Informix Administration Tools Version 2 (1997-05-12)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdarg.h>
#include "stderr.h"

static char arg0[15] = "**undefined**";

#ifndef lint
static const char sccs[] = "$Id: stderr.c,v 6.9 1997/04/29 11:46:23 johnl Exp $";
#endif	/* lint */

const char *getarg0(void)
{
	return(arg0);
}

void            remark2(const char *s1, const char *s2)
{
	err_report(ERR_REM, ERR_STAT, "%s %s\n", (s1), (s2));
}

void            remark(const char *s1)
{
	err_report(ERR_REM, ERR_STAT, "%s\n", (s1));
}

void            error2(const char *s1, const char *s2)
{
	err_report(ERR_ERR, ERR_STAT, "%s %s\n", (s1), (s2));
}

void            error(const char *s1)
{
	err_report(ERR_ERR, ERR_STAT, "%s\n", (s1));
}

void            stop(const char *s1)
{
	err_report(ERR_ABT, ERR_STAT, "%s\n", (s1));
}

void            usage(const char *s1)
{
	err_report(ERR_USE, ERR_STAT, (s1));
}

void            version(const char *s1, const char *s2)
{
	err_report(ERR_ERR, EXIT_SUCCESS, "%s Version %s\n", (s1), (s2));
}

/* Store basename of command, excluding trailing slashes */
/* Doesn't handle two pathological cases -- "/" and "" */
void            setarg0(const char *argv0)
{
	const char *cp;
	size_t nbytes = sizeof(arg0) - 1;

	if ((cp = strrchr(argv0, '/')) != (char *)0 && *(cp + 1) == '\0')
    {
        /* Skip backwards over trailing slashes */
		const char *ep = cp;
        while (ep > argv0 && *ep == '/')
            ep--;
        /* Skip backwards over non-slashes */
		cp = ep;
        while (cp > argv0 && *cp != '/')
            cp--;
		cp++;
		nbytes = ep - cp + 1;
		if (nbytes > sizeof(arg0) - 1)
			nbytes = sizeof(arg0) - 1;
    }
	else if (cp != (char *)0)
	{
		/* Regular pathname containing slashes */
		cp++;
	}
	else
	{
		/* Basename of file only */
		cp = argv0;
	}
	strncpy(arg0, cp, nbytes);
	arg0[nbytes] = '\0';
}

void            err_report(int flags, int estat, const char *string,...)
{
	va_list         args;

	va_start(args, string);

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
		exit(estat);
}

#ifdef TEST

static const char *list[] =
{
	"/usr/fred/bloggs",
	"/usr/fred/bloggs/",
	"/usr/fred/bloggs////",
	"bloggs",
	"/.",
	".",
	"/",
	"//",
	"///",
	"////",
	"",
	(char *)0
};

int main(int argc, char **argv)
{
	const char **name;
	char *data;

	setarg0(argv[0]);
	remark("testing values for argv[0]");

	for (name = list; *name != (char *)0; name++)
	{
		data = malloc(strlen(*name) + 1);
		strcpy(data, *name);
		printf("name = <<%s>>; ", *name);
		setarg0(*name);
		printf(" (<<%s>>) arg0 = <<%s>>\n", *name, getarg0());
		free(data);
	}

	setarg0(argv[0]);
	remark("reporting arguments to program");
	while (*++argv != (char *)0)
		remark2("next argument", *argv);
	return(0);
}

#endif /* TEST */
