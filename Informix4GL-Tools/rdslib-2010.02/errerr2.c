/*
@(#)File:           $RCSfile: errerr2.c,v $
@(#)Version:        $Revision: 8.4 $
@(#)Last changed:   $Date: 2005/10/10 07:41:26 $
@(#)Purpose:        Error reporting routine err_error2()
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 2003-05
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#include "stderr.h"

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_errerr2_c[] = "@(#)$Id: errerr2.c,v 8.4 2005/10/10 07:41:26 jleffler Exp $";
#endif /* lint */

/* Report error - two strings */
void (err_error2)(const char *s1, const char *s2)
{
	err_error(err_format2, s1, s2);
}
