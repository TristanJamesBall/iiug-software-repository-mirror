/*
@(#)File:            $RCSfile: dirname.c,v $
@(#)Version:         $Revision: 1.6 $
@(#)Last changed:    $Date: 1997/04/17 12:14:05 $
@(#)Purpose:         Return directory name for filename
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1989,1991-93,1997
@(#)Product:         JLSS Informix Administration Tools Version 2 (1997-05-12)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#include <stdlib.h>
#include <string.h>
#include "stderr.h"

#define NIL(x)	((x)0)

static char     s_buf[64];
static size_t   s_len = sizeof(s_buf);
static char    *s_str = s_buf;

#ifndef lint
static const char sccs[] = "$Id: dirname.c,v 1.6 1997/04/17 12:14:05 johnl Exp $";
#endif

const char *dirname(const char *s)
{
	const char *cp;
	int         c_len;

	/* Strip trailing slashes, worrying about "/" */
	if ((cp = strrchr(s, '/')) != NIL(char *) && cp > s && cp[1] == '\0')
	{
		/* Skip backwards over trailing slashes */
		while (cp > s && *cp == '/')
			cp--;
		/* Skip backwards over non-slashes */
		while (cp > s && *cp != '/')
			cp--;
	}

	if (cp == NIL(char *))
		(void)strcpy(s_str, ".");
	else if (cp == s)
		(void)strcpy(s_str, "/");
	else
	{
		c_len = cp - s;
		if (c_len > s_len)
		{
			if (s_str != s_buf)
				free(s_str);
			s_len = cp - s + 1;
			s_str = (char *)malloc(s_len);
			if (s_str == NIL(char *))
				error("out of memory");
		}
		(void)strncpy(s_str, s, c_len);
		s_str[c_len] = '\0';
	}
	return(s_str);
}

#ifdef TEST
#include <stdio.h>

#define DIM(x)	(sizeof(x)/sizeof(*(x)))

static const char *files[] =
{
	"/usr/lib",
	"/usr/",
	"usr",
	"/",
	".",
	"..",
"/the/lion/is/the/king/of/the/jungle/and/this/is/more/than/64/chars/long",
"/the/lion/is/the/king/of/the/jungle/and/this/is/much/longer/than/the/other/is",
};
static const char *dirs[]  =
{
	"/usr",
	"/",
	".",
	"/",
	".",
	".",
"/the/lion/is/the/king/of/the/jungle/and/this/is/more/than/64/chars",
"/the/lion/is/the/king/of/the/jungle/and/this/is/much/longer/than/the/other",
};

/*
** The test must interact with malloc in its own right to show up the bug in
** version 1.4 (where the free released the argument s instead of s_str).
*/
int main(void)
{
	const char **p1;
	const char **p2;
	char        *p;

	for (p1 = files, p2 = dirs; p1 < files + DIM(files); p1++, p2++)
	{
		printf("File = %-10s Dirname = %-10s Correct = %s\n", *p1, dirname(*p1),
				(strcmp(dirname(*p1), *p2) == 0) ? "Yes" : "No");
		p = malloc(32);
		strncpy(p, "complete and utter garbage", 32);
	}

#if 0
	{
		char            buff[512];
		printf("Name? ");
		while (fgets(buff, sizeof(buff), stdin) != NIL(char *))
		{
			buff[strlen(buff) - 1] = '\0';
			printf("Full Name: %s\nDirectory: %s\n", buff, dirname(buff));
			printf("Name? ");
		}
		putchar('\n');
	}
#endif /* 0 */

	return(0);
}

#endif	/* TEST */
