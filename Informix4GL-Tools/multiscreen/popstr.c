/*
@(#)File:            popstr.c
@(#)Version:         1.2
@(#)Last changed:    90/04/05
@(#)Purpose:         Pop string and strip trailing blanks
@(#)Author:          J Leffler
*/

/* -- Declarations		*/

#ifndef lint
static	char	sccs[] = "@(#)popstr.c	1.2 90/04/05";
#endif

/* -- Routine: popstring		*/

void	popstring(s, l)
char	*s;		/* InOut: String to be stripped */
int		 l;		/* In:    Length of string      */
{
	register char *p = s + l - 1;

	popquote(s,l);

	if (l <= 1)
		return;	/* Length 1 => "" */

	while (p > s)
		if (*--p != ' ')
			break;
	*(p+1) = '\0';
}
