/*
@(#)File:            $RCSfile: tokenise.c,v $
@(#)Version:         $Revision: 1.3 $
@(#)Last changed:    $Date: 1991/12/22 23:05:18 $
@(#)Purpose:         Tokenise a string
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1991
@(#)Product:         JLSS Informix Administration Tools Version 2 (1997-05-12)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

/*
**  1.	A token is 0 or more characters followed by a terminator or separator.
**      The terminator is ASCII NUL '\0'.  The separators are user-defined.
**  2.	A leading separator is preceded by a zero-length token.
**      A trailing separator is followed by a zero-length token.
**  3.	The number of tokens found is returned.
**      The list of token pointers is terminated by a NULL pointer.
**  4.	The routine returns 0 if the arguments are invalid.
**      It returns -1 if too many tokens were found.
*/

#include <string.h>

#define NO	0
#define YES	1

#define IS_SEPARATOR(c,s,n)	(((c) == *(s)) || ((n) > 1 && strchr((s),(c))))
#define DIM(x)				(sizeof(x)/sizeof(*(x)))
#define	NIL(x)				((x)0)

#ifndef lint
static char     sccs[] = "$Id: tokenise.c,v 1.3 1991/12/22 23:05:18 jl Exp $";
#endif

int             tokenise(str, sep, token, maxtok, nulls)
char           *str;			/* InOut: String to be tokenised */
char           *sep;			/* In:    Token separators */
char           *token[];		/* Out:   Pointers to tokens */
int             maxtok;			/* In:    Maximum number of tokens */
int             nulls;			/* In:    Are multiple separators OK? */
{
	int             c;
	int             n_tokens;
	int             tokenfound;
	int             n_sep = strlen(sep);

	if (n_sep <= 0 || maxtok <= 2)
		return(0);

	n_tokens = 1;
	*token++ = str;
	while ((c = *str++) != '\0')
	{
		tokenfound = NO;
		while (c != '\0' && IS_SEPARATOR(c, sep, n_sep))
		{
			tokenfound = YES;
			*(str - 1) = '\0';
			if (nulls)
				break;
			c = *str++;
		}
		if (tokenfound)
		{
			if (++n_tokens >= maxtok - 1)
				return(-1);
			if (nulls)
				*token++ = str;
			else
				*token++ = str - 1;
		}
		if (c == '\0')
			break;
	}
	*token++ = NIL(char *);
	return(n_tokens);
}

#ifdef TEST

struct
{
	char           *sep;
	int             nulls;
}               data[] =
{
	"/.",	0,
	"/.",	1,
	"/",	0,
	"/",	1,
	".",	0,
	".",	1,
	"",		0
};

char            string[] = "/fred//bill.c/joe.b/";

main()
{
	int             i;
	int             j;
	int             n;
	char            input[100];
	char           *token[20];

	for (i = 0; i < DIM(data); i++)
	{
		strcpy(input, string);
		printf("\n\nTokenising <<%s>> using <<%s>>, null %d\n",
			   input, data[i].sep, data[i].nulls);
		n = tokenise(input, data[i].sep, token, DIM(token),
					 data[i].nulls);
		printf("Return value = %d\n", n);
		for (j = 0; j < n; j++)
			printf("Token %d: <<%s>>\n", j, token[j]);
		if (n > 0)
			printf("Token %d: 0x%08X\n", n, token[n]);
	}
	return(0);
}

#endif	/* TEST */
