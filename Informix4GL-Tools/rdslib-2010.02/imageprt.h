/*
@(#)File:           $RCSfile: imageprt.h,v $
@(#)Version:        $Revision: 2008.3 $
@(#)Last changed:   $Date: 2008/08/18 22:06:40 $
@(#)Purpose:        Print assembler-style text/hex data dump.
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 2005-06,2008
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#ifndef IMAGEPRT_H
#define IMAGEPRT_H

#ifdef  __cplusplus
extern "C" {
#endif

#ifdef HAVE_CONFIG_H
#include "config.h"
#endif /* HAVE_CONFIG_H */

#include <stdio.h>

#ifdef MAIN_PROGRAM
#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_imageprt_h[] = "@(#)$Id: imageprt.h,v 2008.3 2008/08/18 22:06:40 jleffler Exp $";
#endif /* lint */
#endif /* MAIN_PROGRAM */

/* Do hex/text dump of data to file - compressing repeated output lines */
extern void image_print(FILE *fp, long offset, const char *buffer, long nbytes);
extern void image_print_compressed(FILE *fp, long offset, const char *buffer, long nbytes);

#ifdef  __cplusplus
}
#endif

#endif /* IMAGEPRT_H */
