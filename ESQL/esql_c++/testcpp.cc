/*
@(#)File:            $RCSfile: testcpp.cc,v $
@(#)Version:         $Revision: 1.2 $
@(#)Last changed:    $Date: 1999/03/16 19:16:01 $
@(#)Purpose:         Simple test application for ESQL++
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1997,1999
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#ifdef ISO14882_HEADERS
#include <iostream>
#else
#include <iostream.h>
#endif /* ISO14882_HEADERS */

#include "testapp.h"

#ifndef lint
static const char rcs[] = "@(#)$Id: testcpp.cc,v 1.2 1999/03/16 19:16:01 jleffler Exp $";
#endif

void const_tester(const char *arg)
{
	cout << "SQL statement: <<" << arg << ">>\n";
}
