/*
@(#)File:            $RCSfile: testmain.ec,v $
@(#)Version:         $Revision: 1.6 $
@(#)Last changed:    $Date: 1999/03/16 19:16:01 $
@(#)Purpose:         Simple test application for ESQL++
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1997-99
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
static const char rcs[] = "@(#)$Id: testmain.ec,v 1.6 1999/03/16 19:16:01 jleffler Exp $";
#endif

int main()
{

	cout << "ESQL/C++ Test Application -- compiled with ESQL/C Version ";
	cout << ESQLC_VERSION << endl;
	EXEC SQL WHENEVER ERROR CALL sqlerror;
	EXEC SQL DATABASE stores;

	int tabid = sql_select("SELECT Tabid FROM Systables"
							" WHERE TabName = 'syscolumns'");

	cout << "TabID of SysColumns table is " << tabid << endl;

	return(pure_c_function());
}
