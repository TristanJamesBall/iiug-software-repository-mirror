/*
@(#)File:            $RCSfile: testc.c,v $
@(#)Version:         $Revision: 1.2 $
@(#)Last changed:    $Date: 1998/08/17 23:24:07 $
@(#)Purpose:         Simple test application for ESQL++
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1998
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#include <stdlib.h>

/*
** Do not include testapp.h so that if a C++ compiler is used to compile
** this file, it will fail to compile (because the function is not declared
** before it is defined), and would fail to link if it was compiled because
** the name would be mangled by the C++ compiler and the linker would not
** find the function defined.  Note the GCC set fussy will complain about
** the lack of a prior declaration and the absence of a prototype (the
** keyword void would appear in the parentheses if it was an ANSI C
** prototyped function).
*/

#ifndef lint
static const char rcs[] = "@(#)$Id: testc.c,v 1.2 1998/08/17 23:24:07 jleffler Exp $";
#endif

int pure_c_function()
{
	return EXIT_SUCCESS;
}
