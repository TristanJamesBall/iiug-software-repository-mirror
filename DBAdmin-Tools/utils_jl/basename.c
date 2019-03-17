/*
@(#)File:            $RCSfile: basename.c,v $
@(#)Version:         $Revision: 1.3 $
@(#)Last changed:    $Date: 1997/04/17 12:14:04 $
@(#)Purpose:         Return basename of filename
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1989,1991,1997
@(#)Product:         JLSS Informix Administration Tools Version 2 (1997-05-12)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#include <string.h>

#define NIL(x)	((x)0)

#ifndef lint
static const char sccs[] = "$Id: basename.c,v 1.3 1997/04/17 12:14:04 johnl Exp $";
#endif

const char *basename(const char *s)
{
	const char	*cp;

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

	return((cp == NIL(char *) || (cp == s && cp[1] == '\0')) ? s : cp + 1);
}

#ifdef TEST
#include <stdio.h>

static char *list[] =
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
	NIL(char *)
};

int main(void)
{
	char	**name;

	for (name = list; *name != NIL(char *); name++)
	{
		printf("%-20s ->", *name);
		printf(" '%s'\n", basename(*name));
	}
	return(0);
}
#endif	/* TEST */
