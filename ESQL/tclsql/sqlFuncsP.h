/* sqlFuncsP.h
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    TclSql library
** File      :    Private header files for sqlFuncs.ec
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
** $Source: /usr5/src/tclsql/lib/RCS/sqlFuncsP.h $
** $Revision: 0.2 $
** $Date: 1993/10/12 16:13:45 $
**
** $Log: sqlFuncsP.h $
** Revision 0.2  1993/10/12  16:13:45  bkuhn
**   # minor changes
**
** Revision 0.1  1993/08/16  18:17:55  bkuhn
**   massive changes in naming conventions
**
**
*/
#ifndef SQLFUNCS_P_H
#define SQLFUNCS_P_H

/* includes */
#include "tclsql.h"             /* need bool data type */
#include "sqlFuncs.h"

/* defines */
#define SQL_SD_MAX 20           /* maximum number of open sql statements */
#define SQL_ERR_MSG_LEN 256     /* should be long enough for any error msg */
/* typedefs */

typedef struct {
    bool inUse, isPrepared, isOpened, isSelectStatement;
    char *command;
    struct sqlda *inputSqlda;
    struct sqlda *outputSqlda;
} t_sqlStatement;

/* function headers */

extern char *getenv();          /* there was no header file for these on  */
extern char *regcmp();          /* AT&T 3B2/600, SYS V R3.2.3 */

extern char *rtypalign();       /* INFORMIX ESQL/C function */
/* Private functions */

extern t_sqlCode SqlP_PrepareSD();
extern t_sqlCode SqlP_DescribeSD();
extern t_sqlCode SqlP_DeclareSD();
extern t_sqlCode SqlP_OpenSD();
extern t_sqlCode SqlP_ExecuteSD();
extern t_sqlCode SqlP_FreeSD();
extern t_sqlCode SqlP_CloseSD();
extern bool SqlP_isSelectStatement();


#endif
