/* sqlFuncs.ec
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    TclSql library
** File      :    Implementation of ESQL/C database commands
** Functions :
**  Sql_Init()                -- initialize the File level globals
**  Sql_CurrentDatabaseName() -- return the current database name
**  Sql_CurrentErrorMsg()     -- return the current formatted error message
**  Sql_Database()            -- set the current database
**  Sql_CloseDatabase()       -- close the current database
**  Sql_SetExplain()          -- turn sqlexplain on or off
**  Sql_Exists()              -- check to see if a field or table exists
**  Sql_Run()                 -- run a simple sql statement(open,execute,close)
**  Sql_Open()                -- open an sql statement
**  Sql_ReOpen()              -- reopen an sql statement to redo it
**  Sql_Fetch()               -- fetch row for a statement
**  Sql_Execute()             -- execute a statement
**  Sql_Close()               -- close an sql statement
**  Sql_RowValues()           -- get the row values from the last fetch
**  Sql_SqlcaFormat()         -- format values in the sqlca structure
**  Sql_SqldReturn()          -- get the value of sqlda->sqld
**  Sql_SqldaFormat()         -- format a specifix sqlda->sqlvar row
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
** $Source: /usr5/src/tclsql/lib/RCS/sqlFuncs.ec $
** $Revision: 0.7 $
** $Date: 1994/06/06 19:48:10 $
**
** $Log: sqlFuncs.ec $
** Revision 0.7  1994/06/06  19:48:10  bkuhn
**   -- added fix for "" problem
**
** Revision 0.6  1993/10/12  18:21:53  bkuhn
**   -- made it work :-)
**
** Revision 0.5  1993/09/28  15:43:48  bkuhn
**   -- changed Sql_Database() to be a simpler function.
**
** Revision 0.4  1993/08/26  17:17:39  bkuhn
**   changes to fix memory problems.
**
** Revision 0.3  1993/08/16  21:20:20  bkuhn
**   major naming convention changes; some semantic changes
**
** Revision 0.2  1993/08/12  18:51:18  bkuhn
**   major changes, mostly just naming conventions
**
** Revision 0.1  1993/08/11  18:14:09  bkuhn
**   initial version -- it works
**
*/
#include <stdio.h>
#include "tclsqlP.h"        
#include "sqlFuncsP.h"
#include "sqlFuncs.h"

EXEC SQL include sqlca;
EXEC SQL include sqlda;
EXEC SQL include sqltypes;

static char rcsid[] =
  "$Id: sqlFuncs.ec 0.7 1994/06/06 19:48:10 bkuhn Exp $";

static t_sqlStatement FsqlStatement[SQL_SD_MAX];
static char *FdatabaseName = NULL;

static char FcurrentErrorMsg[SQL_ERR_MSG_LEN+1];

/*****************************************************************************
** Sql_ClearSD -- clear the sd element in FsqlStatement arr.
*/
void Sql_ClearSD(sd)
    int sd;
{
    struct sqlda *udesc;
    register struct sqlvar_struct *col;
    register int ii;

    SqlP_FreeSD(sd, FsqlStatement[sd].isPrepared);

    FsqlStatement[sd].inUse = FsqlStatement[sd].isPrepared =
      FsqlStatement[sd].isOpened = FsqlStatement[sd].isSelectStatement = FALSE;

    CheckFree(FsqlStatement[sd].command);
    FsqlStatement[sd].command = NULL;

    if (FsqlStatement[sd].inputSqlda != NULL) {
        udesc = FsqlStatement[sd].inputSqlda;
        if (udesc->sqlvar != NULL) {
            for (ii = 0, col = udesc->sqlvar; ii < udesc->sqld; ii++, col++)
              CheckFree(col->sqldata);
            CheckFree(udesc->sqlvar);
        }
        CheckFree(udesc);
        FsqlStatement[sd].inputSqlda = NULL;
    }

    return;
}
/*****************************************************************************
** Sql_InitSD -- initialize the sd element in FsqlStatement arr.
*/
void Sql_InitSD(sd)
    int sd;
{
    FsqlStatement[sd].inUse = FsqlStatement[sd].isPrepared = 
      FsqlStatement[sd].isOpened = FsqlStatement[sd].isSelectStatement = FALSE;

    FsqlStatement[sd].command = NULL;
    FsqlStatement[sd].inputSqlda = NULL;
    FsqlStatement[sd].outputSqlda = NULL;

    return;
}
/******************************************************************************
** Sql_InvalidSD() -- format the FcurrentErrorMsg for an invalid statement
**                     discriptor
**   PRECONDITIONS: sd is not a valid sql descriptor
**   POSTCONDITIONS: FcurrentErrorMsg will contain an appropriate message;
**                   -1 will be returned.
*/
t_sqlCode Sql_InvalidSD(sd)
    int sd;
{
    sprintf(FcurrentErrorMsg, "%s%d%s",
            "Unknown sql statement discriptor(", sd, ")");
    return -1;
}
/******************************************************************************
** Sql_TooManySD() -- format the FcurrentErrorMsg for attempting to open
**                     too many statements
**   PRECONDITIONS: The user has attempted to open more than SQL_SD_MAX
**                  sql statements
**   POSTCONDITIONS: FcurrentErrorMsg will contain an appropriate message;
**                   -1 will be returned.
*/
t_sqlCode Sql_TooManySD()
{
    sprintf(FcurrentErrorMsg, "%s%d",
            "No more sql statements are permitted; maximum is ", SQL_SD_MAX);
    return -1;
}
/******************************************************************************
** Sql_CheckSqlError() -- check for an sqlcode error.
**    PRECONDITIONS: None
**    POSTCONDTIONS: formats the FcurrentErrorMsg string if the sqlcode is
**                   less than 0; returns sqlcode regardless.
*/
t_sqlCode Sql_CheckSqlError()
{
    char *sqlMsg;
    t_sqlCode retCode = sqlca.sqlcode;

    if (retCode < 0) {
        struct sqlca_s sqlcaSave;

        FcurrentErrorMsg[0] = '\0';
        memcpy(&sqlcaSave, &sqlca, sizeof(sqlca));

        sqlMsg = FormatSqlcaMsg(sqlcaSave);

        sprintf(FcurrentErrorMsg,
            "ISAM(%d), SQL(%d):%s",
            sqlcaSave.sqlerrd[1], sqlcaSave.sqlcode, sqlMsg);
    }
    return retCode;
}
/*****************************************************************************
** Sql_Init -- initalize the Sql suite
*/
void Sql_Init()
{
    register int ii;

    CheckFree(FdatabaseName);
    FdatabaseName = NULL;
    FcurrentErrorMsg[0] = '\0';
    for(ii = 0; ii < SQL_SD_MAX; ii++)  Sql_InitSD(ii);
    return;
}
/*****************************************************************************
** Sql_CurrentDatabaseName()
**   access function for file level global, FdatabaseName
*/
char *Sql_CurrentDatabaseName() {
    return FdatabaseName;
}
/******************************************************************************
** Sql_CurrentErrorMsg()
**   access function for file level global, FcurrentErrorMsg
*/
char *Sql_CurrentErrorMsg() {
    return FcurrentErrorMsg;
}
/******************************************************************************
** Sql_Database()
**   connects to the database specified by dbname or if dbname is "" or
**   cannot be opened uses the DATABASE environment variable
*/
t_sqlCode Sql_Database(dbname)
    char *dbname;
{
    EXEC SQL BEGIN DECLARE SECTION 
      char db[256];
    EXEC SQL END DECLARE SECTION
    int len;
    t_sqlCode ret = 0;

    if (strlen(dbname) >= 256) {
        fprintf(stderr, "Database name is too long...\n");
        exit(-1);
    }
    strcpy(db, dbname);

    CheckFree(FdatabaseName);
    FdatabaseName = NULL;

    EXEC SQL database $db;
    ret = Sql_CheckSqlError();
    if (ret == 0) {
        len = strlen(db) + 1;
        FdatabaseName = (char *) CheckMalloc(len * sizeof(char));
        strcpy(FdatabaseName, db);
    }
    return ret;
}
/******************************************************************************
** Sql_CloseDatabase()
**   close the current database
*/
t_sqlCode Sql_CloseDatabase() {

  EXEC SQL close database;
  return Sql_CheckSqlError();
}
/******************************************************************************
** t_sqlCode Sql_SetExplain(bool)
**     sets explain on if flag is TRUE, otherwise, turns explain off
*/
t_sqlCode Sql_SetExplain(flag)
    bool flag;
{
    if (flag)
      EXEC SQL set explain on;
    else 
      EXEC SQL set explain off;

    return Sql_CheckSqlError();
}
/******************************************************************************
** Sql_Exists(char *table, char *field, char *value, char *where)
**        check for existence of field in table optionally with value and
**        optionally with a where clause, where.
**  PRECONDITIONS: None    
**  POSTCONDITIONS: returns sqlca.sqlcode, or 0 if everything was ok.
*/
t_sqlCode Sql_Exists(table, field, value, where)
    char *table, *field, *where;
    $char *value;
{
    EXEC SQL BEGIN DECLARE SECTION
      char *stmt;
    EXEC SQL END DECLARE SECTION
    t_sqlCode fetchCode = 0;
    bool haveValue, haveWhere;

    /* malloc enough for each value passed and the literals I am putting in */
    stmt = (char *) CheckMalloc(
                       (strlen(where) + strlen(table) + strlen(field) +
                        strlen(value) + 40) * sizeof(char));
    stmt[0] = '\0';

    haveValue = ( (value != NULL) && (*value != '\0') );
    haveWhere = ( (where != NULL) && (*where != '\0') );
    if (haveValue) {
        sprintf(stmt, "select '1' from %s where (%s == ?)", table, field);
        if (haveWhere)
            sprintf(&stmt[strlen(stmt)], " and (%s)", where);
    }
    else {
        sprintf(stmt, "select '1' from %s", table, field);
        if (haveWhere)
            sprintf(&stmt[strlen(stmt)], " where %s", where);
    }
    EXEC SQL prepare q_sql_pexist from $stmt;
    fetchCode = Sql_CheckSqlError();
    if (fetchCode < 0) { CheckFree(stmt); return fetchCode; }

    EXEC SQL declare c_sql_pexist cursor for q_sql_pexist;
    fetchCode = Sql_CheckSqlError();
    if (fetchCode < 0) { CheckFree(stmt); return fetchCode; }

    if (haveValue)
        EXEC SQL open c_sql_pexist using $value;
    else
        EXEC SQL open c_sql_pexist;
    fetchCode = Sql_CheckSqlError();
    if (fetchCode < 0)  { CheckFree(stmt); return fetchCode; }

    EXEC SQL fetch c_sql_pexist into $stmt;
    fetchCode = sqlca.sqlcode;

    EXEC SQL close c_sql_pexist;

    CheckFree(stmt);
    return fetchCode;
}
/*****************************************************************************
** t_sqlCode Sql_Run(char *stmt, int argc, char **argv)
**    calls Sql_Open, Sql_Execute and then Sql_Close for simple statements
**   PRECONDITONS:  sd is a valid statement descriptior; stmt contains
**                  argc ?'s in it and argv has values for each.
**   POSTCONDITONS:  returns sqlca.sqlcode for command
*/
t_sqlCode Sql_Run(stmt, argc, argv)
    char *stmt;
    int argc;
    char **argv;
{
    t_sqlCode ret;
    int sd;

    sd = Sql_Open(stmt, argc, argv);
    if (sd < 0) return sd;
    ret = Sql_Execute(sd);
    Sql_Close(sd);

    return ret;
}
/******************************************************************************
** t_sqlCode Sql_Open(char *stmt, int argc, char **argv)
**      -  open the query specified by statement and substitute all ? with
**         parameters specified
**      -  compiles the query and allocates space for return values
**         if it is a select statement.
**   PRECONDITIONS: stmt must have exactly argc ?'s in it; argv must have argc
**                  strings in it; sd is a valid statement descriptior
**   POSTCONDTIONS: the query will be open and described; the assigned
**                  statement descriptor will be returned
*/
t_sqlCode Sql_Open(stmt, argc, argv) 
    $char *stmt;
    int argc;
    char **argv;
{
    struct sqlvar_struct *col;
    struct sqlda *inputDesc = NULL, *outputDesc = NULL;
    register int ii;
    int sd, len, rowMallocSize;
    char *mallocBuffer = NULL;
    register char *cp;
    bool fnd;
    t_sqlCode ret = 0;

    /* find the next available query location */
    for (ii = 0, fnd = FALSE; ii < SQL_SD_MAX; ii++)  {
        
        fnd = (! FsqlStatement[ii].inUse);
        if (fnd) break;
    }
    
    if (fnd) sd = ii;
    else return Sql_TooManySD(ii);

    FsqlStatement[sd].inUse = TRUE;   /* set this statement to be in use  */

    /* save the statement string */
    len = strlen(stmt);
    FsqlStatement[sd].command = (char *) CheckMalloc( (len+1) * sizeof(char));
    strcpy(FsqlStatement[sd].command, stmt);

    ret = SqlP_PrepareSD(sd, FsqlStatement[sd].command);
    FsqlStatement[sd].isPrepared = TRUE;
    if (ret < 0) { Sql_Close(sd); return ret; }

    /* if we have any arguments (i.e. ?'s) to put into the description
    **  do it now.  malloc space and load them into the sqlvar array.
    **  see ESQL/C Programmer's Manual V4.00, 2-28 for more information
    */
    if (argc > 0) {
        inputDesc = FsqlStatement[sd].inputSqlda = (struct sqlda *)
                                          CheckMalloc(sizeof(struct sqlda));
        inputDesc->sqld = argc;
        inputDesc->sqlvar = (struct sqlvar_struct *)
                              CheckMalloc(argc * sizeof(struct sqlvar_struct));

        /* for every argument, load into into the next successive location
        **  in the sqlvar array, mallocing space while going through */

        for (ii = 0, col = inputDesc->sqlvar; ii < argc; ii++, col++) {
            /* set the length and data for this field */
            int valLen;

            valLen = strlen(argv[ii]);
            
            col->sqllen = valLen + 1;
            col->sqldata = (char *) CheckMalloc(col->sqllen+1);

            /* we found that empty strings confuse Informix, so we force
             ** a single space */
            if (valLen == 0) {
                strcpy(col->sqldata, " ");
            } else {
                strcpy(col->sqldata, argv[ii]);
            }

            /* argv contained all strings; tell informix so, and it will
            **  take care of conversions as needed */
            col->sqltype = CSTRINGTYPE;

            col->sqlname = NULL; /* name of column; don't need it */
            col->sqlind = NULL;    /* indicator is NULL; don't need it */
        }
    }
    if (! SqlP_isSelectStatement(stmt)) {
        FsqlStatement[sd].isSelectStatement = FALSE;
        return sd;
    }
    /* if it is a select statment, then we need to prepare for rows returned */

    FsqlStatement[sd].isSelectStatement = TRUE;

    ret = SqlP_DescribeSD(sd, &outputDesc);
    if (ret < 0)  { Sql_Close(sd); return ret; }

    /* Save the descriptor that informix gave us
    ** See ESQL/C Programmer's Manual V4.00, 2-23
    */
    FsqlStatement[sd].outputSqlda = outputDesc;

    rowMallocSize = 0;
    for (ii = 0,col = outputDesc->sqlvar; ii < outputDesc->sqld; ii++, col++) {

        /* rtypwidth returns the size we need */
        col->sqllen = rtypwidth(col->sqltype, col->sqllen) + 1;

        /* INFORMIX will convert everything to char for us...See the
        ** ESQL/C Programmer's manual V4.00, 2-26, paragraph 2, last sentence
        */
        col->sqltype = CCHARTYPE;

        /* keep a sum of how much to malloc after we know how much there is */

        rowMallocSize = (int) rtypalign(rowMallocSize, col->sqltype)
                            + col->sqllen;

        /* make the indicator NULL */
        col->sqlind = NULL;
    }
    /* The following code is modeled after the code in the ESQL/C Programmer's
    ** manual V4.00, 2-43, Step 3.  It mallocs the complete amount for the
    ** entire row and then places pointers into that large buffer for each
    ** column.
    */
    mallocBuffer = (char *) CheckMalloc(rowMallocSize);
    cp = mallocBuffer;
    for (ii = 0,col = outputDesc->sqlvar; ii < outputDesc->sqld; ii++, col++) {
        cp = (char *) rtypalign(cp, col->sqltype);
        col->sqldata = cp;
        cp += col->sqllen;
    }

    ret = SqlP_DeclareSD(sd);
    if (ret < 0) { Sql_Close(sd); return ret; }

    ret = Sql_ReOpen(sd);
    if (ret < 0) { Sql_Close(sd); return ret; }

    FsqlStatement[sd].isOpened = TRUE;
    return sd;
}
/*****************************************************************************
** Sql_ReOpen() -- opens the cursor of sd so that fetches may be done from the 
**                  beginning.
**   PRECONDITIONS: The statement for sd has been described and a cursor
**                  declared, if needed; sd is a valid statement descriptior
**   POSTCONDITIONS: the statment will be open from the beginning
*/
t_sqlCode Sql_ReOpen(sd)
    int sd;
{
    struct sqlda *inputDesc;
    t_sqlCode ret = 0;

    inputDesc = FsqlStatement[sd].inputSqlda;
    ret = SqlP_OpenSD(sd, inputDesc);
    if (ret < 0) return ret;
    return ret;
}
/*****************************************************************************
** Sql_Fetch -- fetch a single row into the allocated space
**    PRECONDITONS: sd is a valid statement descriptor
**    POSTCONDITIONS: fetch will be performed
*/
t_sqlCode Sql_Fetch(sd)
     int sd;
{
    t_sqlCode ret = 0;
    
    if (! FsqlStatement[sd].isSelectStatement) {
        sprintf(FcurrentErrorMsg, "can only fetch a select statement");
        ret = -1;
    }
    else   ret = SqlP_FetchSD(sd, FsqlStatement[sd].outputSqlda);

    return ret;
}
/*****************************************************************************
** Sql_Execute -- execute it if not a select statement
**    PRECONDITONS: sd is a valid statement descriptior
**    POSTCONDITIONS: execute will be performed
*/
t_sqlCode Sql_Execute(sd)
     int sd;
{
    t_sqlCode ret = 0;
    
    if (FsqlStatement[sd].isSelectStatement) {
        sprintf(FcurrentErrorMsg, "cannot execute a select statement");
        ret = -1;
    }
    else
      ret = SqlP_ExecuteSD(sd, FsqlStatement[sd].inputSqlda);
    return ret;
}
/******************************************************************************
** Sql_Close() -- close the compiled query and release memory allocated for it.
**    PRECONDITIONS: sd is a valid statement descriptior
**    POSTCONDITIONS: the statement will closed if it was open.
*/
t_sqlCode Sql_Close(sd)
    int sd;
{
    t_sqlCode ret = 0;

    if (FsqlStatement[sd].isOpened) ret = SqlP_CloseSD(sd);
    Sql_ClearSD(sd);
    return ret;
}
/******************************************************************************
** Sql_RowValues() -- return the values from the current row of a select st.
**     PRECONDTIONS: sd is a valid statement descriptior
**     POSTCONDITIONS: current row will be returned in an argv-type vector;
**                     the count will be returned through the parameter, argc;
**                    if doStrip is TRUE, all trailing blanks will be stripped;
**
**     NOTE: there is no need to free the Sql_RowValues return value!
**           the program manages this space efficiently by reallocating more 
**           space if needed and does not do repeated malloc and free.
*/
char **Sql_RowValues(sd, argcPtr, doStrip)
    int sd, *argcPtr;
    bool doStrip;
{
    char **argv;
    struct sqlda *udesc;
    struct sqlvar_struct *col;
    register int len, ii;
    register char *cp;

    if ( ( ! FsqlStatement[sd].isSelectStatement) ||
       ( ! FsqlStatement[sd].isOpened) ) {
        sprintf(FcurrentErrorMsg, 
                "Cannot get values for a non-select/non-Opened statement(%d)",
                sd);
        return NULL;
    }
    udesc = FsqlStatement[sd].outputSqlda;
    if (udesc == NULL) return NULL;  /* if its not allocated, return nothing */

    argv = (char **) CheckMalloc(udesc->sqld * sizeof(char *));

    for (ii = 0, col = udesc->sqlvar; ii < udesc->sqld; ii++, col++) {
        if (col->sqldata == NULL)
          argv[ii] = "";
        else {
            argv[ii] = (char *) CheckMalloc(strlen(col->sqldata) + 1);
            strcpy(argv[ii], col->sqldata);
        }
        if (doStrip) {  /* get rid of space padding */
            len = strlen(argv[ii]);
            cp = argv[ii] + len - 1;
            while ( (len > 1) && (*cp == ' ') ) {
                *cp = '\0';
                len--, cp--;
            }
        }
    }
    if (argcPtr != NULL) *argcPtr = (int) udesc->sqld;
    return argv;
}
/*****************************************************************************
**  Sql_SqlcaFormat  -- return the sqlca strcuture formatted as a string
**    PRECONDTIONS: None
**    POSTCONDTIONS: a fomatted version of the sqlca struct will be returned;
**                   the number of things in argv will be returned in argcPtr.
*/
char **Sql_SqlcaFormat(argcPtr)
    int *argcPtr;
{
    static char **argv = NULL;
    static char sqlcodeStr[15], sqlerrdStr[15*6], sqlwarnStr[25];

    if (argv == NULL)   argv = (char **) CheckMalloc(4 * sizeof(char *));

    sprintf(sqlcodeStr, "%d", sqlca.sqlcode);
    sprintf(sqlerrdStr, "%d %d %d %d %d %d", 
            sqlca.sqlerrd[0], sqlca.sqlerrd[1], sqlca.sqlerrd[2], 
            sqlca.sqlerrd[3], sqlca.sqlerrd[4], sqlca.sqlerrd[5]);
    sprintf(sqlwarnStr, "%c %c %c %c %c %c %c %c",
            sqlca.sqlwarn.sqlwarn0, sqlca.sqlwarn.sqlwarn1, 
            sqlca.sqlwarn.sqlwarn2, sqlca.sqlwarn.sqlwarn3,
            sqlca.sqlwarn.sqlwarn4, sqlca.sqlwarn.sqlwarn5, 
            sqlca.sqlwarn.sqlwarn6, sqlca.sqlwarn.sqlwarn7);

    argv[0] = sqlcodeStr;
    argv[1] = sqlca.sqlerrm;
    argv[2] = sqlca.sqlerrp;
    argv[3] = sqlerrdStr;

    if (argcPtr) *argcPtr = 5;
    return argv;
}
/*****************************************************************************
**  Sql_SqldReturn  -- return the sqld value
**    PRECONDTIONS: sd is a valid statement descriptior
**    POSTCONDITIONS: if in is TRUE, it returns sqld from input descriptor
**                    otherwise from output descriptior, if the chosen 
**                    descriptor is NULL, then -2 is returned
*/
int Sql_SqldReturn(sd, in)
    int sd;
    bool in;
{
    struct sqlda *udesc;

    if (in) udesc = FsqlStatement[sd].inputSqlda;
    else udesc = FsqlStatement[sd].outputSqlda;

    if (udesc != NULL) return udesc->sqld;
    else {
        sprintf(FcurrentErrorMsg,
                "no sqlda %s struct defined from statement %d", 
                in ? "input" : "output", sd);
        return -2;
    }
}
/*****************************************************************************
**  Sql_SqldaFormat  -- return the sqlda strcuture
**    PRECONDTIONS: sd is a valid statement descriptior
**    POSTCONDTIONS: a fomatted version of the sqlda struct for 
**                   inputSqlda if in == TRUE, otherwise outputSqlda
**                   for element, elementNum will be returned;
**                   the number of things in argv will be returned in argcPtr.
*/
char **Sql_SqldaFormat(sd, in, elementNum, argcPtr)
    int sd;
    bool in;
    int elementNum;
    int *argcPtr;
{
    static char **argv = NULL;
    static char sqltypeStr[15], sqllenStr[15],
                sqlitypeStr[15], sqlilenStr[15];

    struct sqlda *udesc;
    struct sqlvar_struct *col;

    if (in) udesc = FsqlStatement[sd].inputSqlda;
    else    udesc = FsqlStatement[sd].outputSqlda;

    if (elementNum < 0 || elementNum >= udesc->sqld) {
        sprintf(FcurrentErrorMsg,
                "descriptor %d's %s sqlda struct has no element, %d",
                sd, in ? "input" : "output", elementNum);
        return NULL;
    }
    if (argv == NULL) argv = (char **)CheckMalloc(8 * sizeof(char *));

    col = udesc->sqlvar + elementNum;

    sprintf(sqltypeStr, "%d", col->sqltype);
    sprintf(sqllenStr, "%d", col->sqllen);
    sprintf(sqlitypeStr, "%d", col->sqlitype);
    sprintf(sqlilenStr, "%d", col->sqlilen);
    argv[0] = sqltypeStr;
    argv[1] = sqllenStr;
    argv[2] = (col->sqldata == NULL) ? "" : col->sqldata;
    argv[3] = (col->sqlname == NULL) ? "" : col->sqlname;
    argv[4] = (col->sqlformat == NULL) ? "" : col->sqlformat;
    argv[5] = sqlitypeStr;
    argv[6] = sqlilenStr;

    if (argcPtr != NULL) *argcPtr = 7;
    return argv;
}
