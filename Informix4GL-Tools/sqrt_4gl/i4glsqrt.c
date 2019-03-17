/*
@(#)File:            i4glsqrt.c
@(#)Version:         1.1
@(#)Last changed:    96/10/09
@(#)Purpose:         I4GL-callable SQRT routine i4gl_sqrt()
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1996
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#include <decimal.h>
#include <fglsys.h>

#ifndef lint
static const char sccs[] = "@(#)i4glsqrt.c	1.1 96/10/09";
#endif

int i4gl_sqrt(int n)
{
	dec_t	d;
	dec_t	r;
	int     s;

	if (n != 1)
		fgl_fatal("i4gl_sqrt", 1, -1318);

	popdec(&d);
	s = decsqrt(&d, &r);
	if (s != 0)
		fgl_fatal("i4gl_sqrt", 2, s);

	retdec(&r);
	return(1);
}


