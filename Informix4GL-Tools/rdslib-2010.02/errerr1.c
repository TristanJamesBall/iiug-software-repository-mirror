/*
@(#)File:           $RCSfile: errerr1.c,v $
@(#)Version:        $Revision: 8.3 $
@(#)Last changed:   $Date: 2005/10/10 07:41:26 $
@(#)Purpose:        Error reporting routine err_error1()
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 2003,2005
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#include "stderr.h"

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_errerr1_c[] = "@(#)$Id: errerr1.c,v 8.3 2005/10/10 07:41:26 jleffler Exp $";
#endif /* lint */

/* Report error - one string */
void (err_error1)(const char *s1)
{
	err_error(err_format1, s1);
}
