/*
@(#)File:            $RCSfile: testsub.ec,v $
@(#)Version:         $Revision: 1.4 $
@(#)Last changed:    $Date: 1999/03/16 19:16:01 $
@(#)Purpose:         Simple test application for ESQL++
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1997,1999
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#ifdef ISO14882_HEADERS
#include <iostream>
#include <cstdlib>
#else
#include <iostream.h>
#include <stdlib.h>
#endif /* ISO14882_HEADERS */

#include "testapp.h"

#ifndef lint
static const char rcs[] = "@(#)$Id: testsub.ec,v 1.4 1999/03/16 19:16:01 jleffler Exp $";
#endif

void sqlerror(void)
{
	cerr << "SQL = " << sqlca.sqlcode;
	if (sqlca.sqlerrd[1] != 0)
		cerr << ", ISAM = " << sqlca.sqlerrd[1];
	cerr << endl;
	exit(1);
}

int sql_select(char *txt)
{
	EXEC SQL BEGIN DECLARE SECTION;
	char *stmt = txt;
	int	retval;
	EXEC SQL END DECLARE SECTION;

	const_tester(txt);
	EXEC SQL WHENEVER ERROR CALL sqlerror;
	EXEC SQL PREPARE p_select FROM :stmt;
	EXEC SQL DECLARE c_select CURSOR FOR p_select;
	EXEC SQL OPEN c_select;
	EXEC SQL FETCH c_select INTO :retval;
	EXEC SQL CLOSE c_select;
	EXEC SQL FREE c_select;

#if ESQLC_VERSION >= 600
	EXEC SQL FREE p_select;
#endif

	return(retval);
}
