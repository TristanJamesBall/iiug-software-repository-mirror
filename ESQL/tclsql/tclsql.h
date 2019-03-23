/* tclsql.h
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    TclSql library
** File      :    Public include file for ESQL/C function Tcl interfaces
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
** $Source: /usr5/src/tclsql/lib/RCS/tclsql.h $
** $Revision: 0.5 $
** $Date: 1993/12/29 15:58:23 $
**
** $Log: tclsql.h $
** Revision 0.5  1993/12/29  15:58:23  bkuhn
**   -- re-added Tcl_Sql_Init
**
** Revision 0.4  1993/12/29  12:55:04  bkuhn
**   -- added prototype for Tcl_AppInit
**
** Revision 0.3  1993/12/28  19:30:37  bkuhn
**   -- changed header for sql init function
**
** Revision 0.2  1993/08/16  17:43:18  bkuhn
**   massive changes in naming conventions
**
** Revision 0.1  1993/08/08  22:34:55  bkuhn
**   revision before adding INTERNET stuff
**
**
** HISTORY    :  started by Bradley M. Kuhn on 26 May 1993
*/

#ifndef TCLSQL_H
#define TCLSQL_H

/* includes */
#include <tcl.h>

/* defines */
#define CHARNULL (char *) NULL

/* typedefs */
typedef enum e_bool { FALSE = 0, TRUE = 1 } bool;

/* function prototypes */

  /* from tclFuncs.c */
extern int Tcl_Sql_Database_Cmd();
extern int Tcl_Sql_CloseDatabase_Cmd();
extern int Tcl_Sql_SetExplain_Cmd();
extern int Tcl_Sql_GetDatabase_Cmd();
extern int Tcl_Sql_Run_Cmd();
extern int Tcl_Sql_Open_Cmd();
extern int Tcl_Sql_ReOpen_Cmd();
extern int Tcl_Sql_Fetch_Cmd();
extern int Tcl_Sql_Execute_Cmd();
extern int Tcl_Sql_Close_Cmd();
extern int Tcl_Sql_Exists_Cmd();
extern int Tcl_Sql_GetError_Cmd();
extern int Tcl_Sql_SqlcaFormat_Cmd();
extern int Tcl_Sql_SqldaFormat_Cmd();
extern int Tcl_Sql_SqldReturn_Cmd();

  /* from tclDecimal.c */
extern int Tcl_dec_add_Cmd();
extern int Tcl_dec_minus_Cmd();
extern int Tcl_dec_mul_Cmd();
extern int Tcl_dec_div_Cmd();
extern int Tcl_dec_compare_Cmd();
extern int Tcl_dec_format_Cmd();

  /* from init.c */
extern int Tcl_AppInit();
extern int Tcl_Init_Sql();
  /* from misc.ec */
extern char *FormatSqlcaMsg();
extern void *CheckMalloc();
extern void CheckFree();


#endif
