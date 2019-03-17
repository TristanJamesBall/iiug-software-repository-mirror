/*
@(#)File:            $RCSfile: clnpath.c,v $
@(#)Version:         $Revision: 2.4 $
@(#)Last changed:    $Date: 1995/04/05 09:34:18 $
@(#)Purpose:         Clean up pathname (lexical analysis only)
@(#)Author:          J Leffler
@(#)Product:         JLSS Informix Administration Tools Version 2 (1997-05-12)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#include <string.h>
#include "clnpath.h"

#define MAX_PATH_ELEMENTS	64	/* Number of levels of directory */
#define strequal(a,b)		(strcmp((a),(b)) == 0)
#define DIM(x)				(sizeof(x)/sizeof(*(x)))

#ifdef NO_PROTOTYPES
extern int      tokenise();
#else
extern int      tokenise(char *, char *, char **, int, int);
#endif	/* NO_PROTOTYPES */

#ifndef lint
static char     sccs[] = "$Id: clnpath.c,v 2.4 1995/04/05 09:34:18 johnl Exp $";
#endif

#ifdef NO_PROTOTYPES
void            clnpath(path)
char           *path;			/* InOut: Pathname to be cleaned up */
#else
void            clnpath(char *path)
#endif	/* NO_PROTOTYPES */
{
	char           *src;
	char           *dst;
	char            c;
	int             slash = 0;

	/* Convert multiple adjacent slashes to single slash */
	src = dst = path;
	while (c = *dst++ = *src++)
	{
		if (c == '/')
		{
			slash = 1;
			while (*src == '/')
				src++;
		}
	}

	if (slash == 0)
		return;

	/* Remove "./" from "./xxx" but leave "./" alone. */
	/* Remove "/." from "xxx/." but reduce "/." to "/". */
	/* Reduce "xxx/./yyy" to "xxx/yyy" */
	src = dst = (*path == '/') ? path + 1 : path;
	while (src[0] == '.' && src[1] == '/' && src[2] != '\0')
		src += 2;
	while ((c = *dst++ = *src++) != '\0')
	{
		if (c == '/' && src[0] == '.' && (src[1] == '\0' || src[1] == '/'))
		{
			src++;
			dst--;
		}
	}
	if (path[0] == '/' && path[1] == '.' &&
		(path[2] == '\0' || (path[2] == '/' && path[3] == '\0')))
		path[1] = '\0';

	/* Remove trailing slash, if any.  There is at most one! */
	/* dst is pointing one beyond terminating null */
	if ((dst -= 2) > path && *dst == '/')
		*dst++ = '\0';
}


/*
** clnpath2() is not part of the basic clnpath() function because it can
** change the meaning of a path name if there are symbolic links on the
** system.  For example, suppose /usr/tmp is a symbolic link to /var/tmp.
** If the user supplies /usr/tmp/../abcdef as the directory name, clnpath
** would transform that to /usr/abcdef, not to /var/abcdef which is what
** the kernel would interpret it as.
** One of these days. it should be revised to use strtok().
*/

#ifdef __STDC__
void clnpath2(char *path)
#else
void clnpath2(path)
char *path;
#endif	/* __STDC__ */
{
	char *src;
	char *dst;
	char           *token[MAX_PATH_ELEMENTS];
	int             i;
	int             ntok;

	/* Reduce "<name>/.." to "/" */
	if ((ntok = tokenise(path, "/", token, DIM(token), 0)) > 1)
	{
		for (i = 0; i < ntok - 1; i++)
		{
			if (!strequal(token[i], "..") && strequal(token[i + 1], ".."))
			{
				if (*token[i] == '\0')
					continue;
				while (i < ntok - 1)
				{
					token[i] = token[i + 2];
					i++;
				}
				ntok -= 2;
				i = -1;		/* Restart enclosing for loop */
			}
		}
	}
	/* Reassemble string */
	dst = path;
	for (i = 0; i < ntok; i++)
	{
		src = token[i];
		while (*dst++ = *src++)
			;
		*(dst - 1) = '/';
	}
	*(dst - 1) = '\0';
}

#ifdef TEST

/*
** "Certificate of test coverage from LPROF(1)"
**
** Coverage Data Source: clnpath.cnt
** Date of Coverage Data Source: Mon Jul  5 08:16:20 1993
** Object: ./clnpath
**
** percent   lines   total	function
** covered  covered  lines	name
**
**  100.0      19      19	clnpath
**  100.0       8       8	main
**
**  100.0      27      27	TOTAL
*/

#ifndef DIM
#define DIM(x)	(sizeof(x)/sizeof(*(x)))
#endif

#include <stdio.h>

/* This lot stress tests the cleaning, concentrating on the boundaries. */
static char    *grubby[] =
{
	"/",
	"//",
	"///",
	"/.",
	"/./",
	"/./.",
	"/././.profile",
	"./",
	"./.",
	"././",
	"./././.profile",
	"abc/.",
	"abc/./def",
	"./abc",
	"//abcd///./abcd////",
	"//abcd///././../defg///ddd//.",
	"/abcd/./../././defg/./././ddd",
	"//abcd//././../defg///ddd//.///",
	"/usr/tmp/clnpath.c",
	"/usr/tmp/",
	"sub/directory",
	"sub/directory/file"
};

int             main()
{
	char            buffer[256];
	char          **namep;

	for (namep = grubby; namep < grubby + DIM(grubby); namep++)
	{
		strcpy(buffer, *namep);
		clnpath(buffer);
		printf("Before: %-32s   After: %s\n", *namep, buffer);
	}

#if 0
	/* Interactive testing */
	printf("Enter pathname: ");
	while (fgets(buffer, sizeof(buffer), stdin) != NULL)
	{
		buffer[strlen(buffer) - 1] = '\0';	/* Zap newline */
		printf("Unclean: <<%s>>\n", buffer);
		clnpath(buffer);
		printf("Clean  : <<%s>>\n", buffer);
		printf("Enter pathname: ");
	}
	putchar('\n');
#endif	/* 0 */

	return(0);
}

#endif	/* TEST */
