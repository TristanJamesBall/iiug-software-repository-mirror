/*
@(#)File:            $RCSfile: escape.c,v $
@(#)Version:         $Revision: 1.5 $
@(#)Last changed:    $Date: 1997/02/04 14:34:25 $
@(#)Purpose:         Escape argument list for passing to eval or rsh
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1989,1992,1996-97
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

/*
** Usage1:          eval thingy `escape "$@"`
** Usage2:          rsh remote cmd `escape "$@"`
*/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NIL(x)	((x)0)
#define SPECIALCHARS " \t\n\f$`\"\'\\()[];#!^|&<>*?~"

#ifndef lint
static const char sccs[] = "@(#)$Id: escape.c,v 1.5 1997/02/04 14:34:25 johnl Exp $";
#endif

/* Print string in single quotes accounting for embedded single quotes */
static void doescape(char *s, FILE *fp)
{
	char c;
    
	putc('\'', fp);
	while ((c = *s++) != '\0')
	{
		if (c == '\'')
		{
			putc('\'', fp);
			putc('\\', fp);
			putc('\'', fp);
		}
		putc(c, fp);
	}
	putc('\'', fp);
}

/* Decide whether string needs to be escaped and print appropriately */
static void escape(char *s, FILE *fp)
{
	if (strpbrk(s, SPECIALCHARS) != NIL(char *))
		doescape(s, fp);
	else
		fputs(s, fp);
}

/*
 * Print arguments so that they will be unchanged when subjected to shell
 * command evaluation (eval ...)
 */
int main(int argc, char **argv)
{
	char           *s;
	char           delim[2];

	strncpy(delim, "", 2);
	while ((s = *++argv) != NIL(char *))
	{
		fputs(delim, stdout);
		escape(s, stdout);
		delim[0] = ' ';
	}
	fputs("\n", stdout);

	return(EXIT_SUCCESS);
}
