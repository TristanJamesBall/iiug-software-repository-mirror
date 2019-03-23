/* sqlFuncs.h
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    TclSql library
** File      :    Header files for sqlFuncs.ec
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
** $Source: /usr5/src/tclsql/lib/RCS/sqlFuncs.h $
** $Revision: 0.3 $
** $Date: 1993/10/12 14:35:43 $
**
** $Log: sqlFuncs.h $
** Revision 0.3  1993/10/12  14:35:43  bkuhn
**   # minor changes
**
** Revision 0.2  1993/08/16  18:23:27  bkuhn
**   massive changes in naming conventions
**
** Revision 0.1  1993/08/11  11:56:19  bkuhn
**   initial version
**
*/
#ifndef SQLFUNCS_H
#define SQLFUNCS_H

  /* typedefs */

typedef long t_sqlCode;

/* function headers */
extern void      Sql_ClearSD();
extern void      Sql_InitSD();
extern t_sqlCode Sql_InvalidSD();
extern t_sqlCode Sql_TooManySD();
extern t_sqlCode Sql_CheckSqlError();
extern void      Sql_Init();
extern char     *Sql_CurrentDatabaseName();
extern char     *Sql_CurrentErrorMsg();
extern t_sqlCode Sql_Database();
extern t_sqlCode Sql_CloseDatabase();
extern t_sqlCode Sql_SetExplain();
extern t_sqlCode Sql_Exists();
extern t_sqlCode Sql_Run();
extern t_sqlCode Sql_Open();
extern t_sqlCode Sql_ReOpen();
extern t_sqlCode Sql_Fetch();
extern t_sqlCode Sql_Execute();
extern t_sqlCode Sql_Close();
extern char    **Sql_RowValues();
extern char    **Sql_SqlcaFormat();
extern int       Sql_SqldReturn();
extern char    **Sql_SqldaFormat();

#endif
