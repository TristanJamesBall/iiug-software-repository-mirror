/*
@(#)File:            decsqrt.c
@(#)Version:         1.2
@(#)Last changed:    95/05/26
@(#)Purpose:         Square root of DECIMAL value
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1992
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#include <decimal.h>
#include <math.h>
#include <errno.h>

#ifdef TEST
#define PRINTLEN    32
#define MAXITER		5
#define	ITERATIONS	iter
static int		iter;
#else
#define ITERATIONS	2		/* Empirically, one would suffice! */
#endif	/* TEST */

#ifndef lint
static char     sccs[] = "@(#)decsqrt.c	1.2 95/05/26";
#endif

decsqrt(x, r1)
dec_t	*x;
dec_t	*r1;
{
	int		s;
	dec_t	r;
	dec_t	t;
	dec_t	two;
	double	d;
	int		e;
	int     i;

	/* Check for zero and negative numbers */
	deccvdbl(0.0, &t);
	if ((s = deccmp(x, &t)) <= 0)
	{
		*r1 = t;
		return((s == 0) ? 0 : -EDOM);
	}

	/* Deduce initial guess */
	r = *x;
	e = r.dec_exp;
	r.dec_exp &= 0x01;
	dectodbl(&r, &d);
	d = sqrt(d);
	deccvdbl(d, &r);
	r.dec_exp = (e + 1) / 2;

	deccvdbl(2.0, &two);

	for (i = 0; i < ITERATIONS; i++)
	{
		if ((s = decdiv(x, &r, &t)) != 0)
			return(s);
		if ((s = decadd(&r, &t, &t)) != 0)
			return(s);
		if ((s = decdiv(&t, &two, &r)) != 0)
			return(s);
	}
	*r1 = r;
	return(0);
}

#ifdef TEST

#include <stdio.h>

/*
#define NO_DECSCI
*/

#define DIM(x)	(sizeof(x)/sizeof(*(x)))

char	*decimals[] =
{
	"-1.0",
	"0.0",
	"1.0",
	"2.0",
	"10.0",
	"20.0",
	"200.0",
	"2000.0",
	"20000.0",
	"200000.0",
	"2e30",
	"2e31",
	"2e32",
	"2e33",
	"2e-30",
	"2e-31",
	"2e-32",
	"2e-33",
	"2e120"
};

main()
{
	int		i;
	int		j;
	int     k;
	dec_t	num;
	dec_t	res;
	char    buffer[40];
	char    bufnum[40];

	for (j = 0; j < DIM(decimals); j++)
	{
		if ((i = deccvasc(decimals[j], strlen(decimals[j]), &num)) != 0)
		{
			fprintf(stderr, "error %d from deccvasc processing %s\n",
					i, decimals[j]);
			exit(0);
		}

		for (i = 1; i < MAXITER; i++)
		{
			iter = i;
			k = decsqrt(&num, &res);

#ifdef NO_DECSCI
			dectoasc(&num, bufnum, sizeof(bufnum)-1, 16);
			bufnum[sizeof(bufnum)-1] = '\0';
			dectoasc(&res, buffer, sizeof(buffer)-1, 16);
			buffer[sizeof(buffer)-1] = '\0';
#else
			strcpy(bufnum, decsci(&num, PRINTLEN, 0));
			strcpy(buffer, decsci(&res, PRINTLEN, 0));
#endif	/* NO_DECSCI */

			printf("%2d: %5d: SQRT(%s) = %s\n", i, k, bufnum, buffer);
			num = res;
		}
	}
	return(0);
}

#endif	/* TEST */
