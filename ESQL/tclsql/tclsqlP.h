/* tclsqlP.h
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    TclSql library
** File      :    Private include file for ESQL/C function Tcl interfaces
**
** Written   :    Bradley M. Kuhn        Computer Systems Development, Inc.
**   By                                  5916 Glenoak Ave.
**                                       Baltimore, MD 21214-2009
**                                       410-254-7060
**
** Written   :    BALTIMORE RH TYPING Laboratory, Inc.
**   For          400 West Franklin Street
**                Baltimore, MD 21201
**                410-225-9595
**
** RCS        :
** $Source: /usr5/src/tclsql/lib/RCS/tclsqlP.h $
** $Revision: 0.2 $
** $Date: 1993/08/16 18:35:42 $
**
** $Log: tclsqlP.h $
** Revision 0.2  1993/08/16  18:35:42  bkuhn
**   massive changes in naming conventions
**
** Revision 0.1  1993/08/08  22:46:27  bkuhn
**   revision before adding INTERNET stuff
**
**
** HISTORY    : started by Bradley M. Kuhn on 29 May 1993
*/

#ifndef TCLSQLP_H
#define TCLSQLP_H

/* includes */
#include <string.h>
#include "sqlFuncs.h"
#include "tclsql.h"


#define strequal(x, y) ( (strcmp((x), (y))) == 0 )

/* defines for tclDecimal.c */
#define DEC_T_STR_LEN 64         /* the biggest a dec_t can be */

/* defines for misc.c */
#define MISC_FORMAT_STR_LEN 80  /* 80 is arbitrarly picked  */
#define MISC_MSG_STR_LEN 152    /* FORMAT_STR_LEN + 72 for sqlerrm */

/* typedefs for tclDecimal.c */
typedef char dec_t_string[DEC_T_STR_LEN];

  /* functions from misc.c */
char *FormatSqlcaMsg();
void *CheckMalloc();


#endif
