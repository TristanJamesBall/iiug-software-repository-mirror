/*
@(#)File:           $RCSfile: estrdup.c,v $
@(#)Version:        $Revision: 5.6 $
@(#)Last changed:   $Date: 2008/02/11 07:01:09 $
@(#)Purpose:        Simulate STRDUP(3) with error exit on
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 2001,2005,2008
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#include "emalloc.h"
#include <string.h>

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_estrdup_c[] = "@(#)$Id: estrdup.c,v 5.6 2008/02/11 07:01:09 jleffler Exp $";
#endif /* lint */

char *estrdup(char const *s)
{
	const char *src = s ? s : "";
	char *dst = (char *)MALLOC(strlen(src) + 1);	/*=C++=*/
	strcpy(dst, src);
	return(dst);
}
