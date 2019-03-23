/* tclFucs.ec
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    TclSql library
** File      :    Tcl calls to ESQL/C database commands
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
** $Source: /usr5/src/tclsql/lib/RCS/tclFuncs.c $
** $Revision: 0.3 $
** $Date: 1993/10/12 18:21:55 $
**
** $Log: tclFuncs.c $
** Revision 0.3  1993/10/12  18:21:55  bkuhn
**   -- made it work :-)
**
** Revision 0.2  1993/08/26  15:01:50  bkuhn
**   # took quotes off of the error messages
**
** Revision 0.1  1993/08/16  20:37:03  bkuhn
**   major naming convention changes; some semantic changes
**
** Revision 0.1  1993/08/08  22:51:22  bkuhn
**   revision before added INTERNET stuff
**
**
** HISTORY    : started by Bradley M. Kuhn on 26 May 1993
*/
#include <limits.h>             /* to get NAME_MAX, max size of a file name */
#include <datetime.h>
#include <malloc.h>             /* need a declaration of free() */
#include "tclsqlP.h"
#include "sqlFuncs.h"

#include <stdio.h>

static char rcsid[] =
  "$Id: tclFuncs.c 0.3 1993/10/12 18:21:55 bkuhn Exp $";

/*****************************************************************************/
int Tcl_Sql_Database_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    char buf[25];
    t_sqlCode ret = 0;
    char *db = NULL;

    if (argc >= 2) db = argv[1];

    ret = Sql_Database(db);

    if (ret < 0) {
        Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else {
        sprintf(buf, "%d", ret);
        Tcl_SetResult(interp, buf, TCL_VOLATILE);
        return TCL_OK;
    }
}
/*****************************************************************************/
int Tcl_Sql_GetDatabase_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    char *db;
    t_sqlCode ret = 0;

    db = Sql_CurrentDatabaseName();
    if (db == NULL) db = "";
    Tcl_SetResult(interp, db, TCL_VOLATILE);
    return TCL_OK;
}
/***************************************************************************/
int Tcl_Sql_CloseDatabase_Cmd(dummy, interp, argc, argv)
    ClientData dummy;           /* Not used. */
    Tcl_Interp *interp;         /* Current interpreter. */
    int argc;                   /* Number of arguments. */
    char **argv;                /* Argument strings. */
{
    t_sqlCode ret = 0;
    
    if (argc != 1) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                         CHARNULL);
        return TCL_ERROR;
    }
    ret = Sql_CloseDatabase();

    if (ret < 0) {
        Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else {
        Tcl_ResetResult(interp);
        return TCL_OK;
    }
}
/*****************************************************************************/
int Tcl_Sql_Run_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    char *stmt, *arg0;
    char buf[25];
    t_sqlCode ret = 0;

    if (argc < 2) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                " <STATEMENT> ?arg ...?\"", (char *) NULL);
        return TCL_ERROR;
    }

    arg0 = argv[0];
    argc--;   argv++;
    stmt = argv[0];
    argc--;  argv++;

    ret = Sql_Run(stmt, argc, argv);
    if (ret < 0) {
        Tcl_AppendResult(interp, arg0, ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else {
        sprintf(buf, "%d", ret);
        Tcl_SetResult(interp, buf, TCL_VOLATILE);
        return TCL_OK;
    }
}
/*****************************************************************************/
int Tcl_Sql_Open_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    char *stmt, *arg0;
    char buf[25];
    t_sqlCode ret = 0;

    if (argc < 2) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                " <STATEMENT> ?arg ...?\"", (char *) NULL);
        return TCL_ERROR;
    }
    arg0 = argv[0];
    argc--;  argv++;
    stmt = argv[0];
    argc--;  argv++;

    ret = Sql_Open(stmt, argc, argv);

    if (ret < 0) {
        Tcl_AppendResult(interp, arg0, ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else {
        sprintf(buf, "%d", ret);
        Tcl_SetResult(interp, buf, TCL_VOLATILE);
        return TCL_OK;
    }
}
/*****************************************************************************/
int Tcl_Sql_Close_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    int sd;
    t_sqlCode ret = 0;

    if (argc != 2) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                " <STATEMENT_ID>\"", (char *) NULL);
        return TCL_ERROR;
    }

    if (Tcl_GetInt(interp, argv[1], &sd) != TCL_OK) return TCL_ERROR;

    ret = Sql_Close(sd);

    if (ret < 0) {
        Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    return TCL_OK;
}
/*****************************************************************************/
int Tcl_Sql_Fetch_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    int sd;
    int retArgc;
    char **retArgv;
    register char *cp;
    register int ii;
    t_sqlCode ret = 0;
    bool doStrip = TRUE;        /* default is to trim args */

    if ( (argc < 2) || (argc > 3) ) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                " <STATEMENT_ID> ?<TRIM_OUTPUT_FLAG>?\"", (char *) NULL);
        return TCL_ERROR;
    }
    if (Tcl_GetInt(interp, argv[1], &sd) != TCL_OK) return TCL_ERROR;

    if (argc == 3)
      if (Tcl_GetBoolean(interp,argv[2], &doStrip) != TCL_OK) return TCL_ERROR;

    ret = Sql_Fetch(sd);

    if (ret < 0) {
        Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else if (ret == 0) {             /* if a row was found */
        retArgv = Sql_RowValues(sd, &retArgc, doStrip);
        if (retArgv == NULL) {
            Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(),
                             (char *) NULL);
            return TCL_ERROR;
        }
        interp->result = Tcl_Merge(retArgc, retArgv);
        interp->freeProc = (Tcl_FreeProc *) free;
        /* free up retArgv since Tcl won't need it after the merge */
        for (ii = 0; ii < retArgc; ii++)   CheckFree(retArgv[ii]);
        CheckFree(retArgv);
    }
    else   Tcl_ResetResult(interp);

    return TCL_OK;
}
/*****************************************************************************/
int Tcl_Sql_Execute_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    int sd;
    t_sqlCode ret = 0;

    if (argc != 2)  {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                " <STATEMENT_ID>\"", (char *) NULL);
        return TCL_ERROR;
    }

    if (Tcl_GetInt(interp, argv[1], &sd) != TCL_OK) return TCL_ERROR;

    ret = Sql_Execute(sd);

    if (ret < 0) {
        Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else   return TCL_OK;
}
/*****************************************************************************/
int Tcl_Sql_Exists_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    char *table, *column, *value = NULL, *where = NULL;
    char buf[25];
    t_sqlCode ret = 0;

    if (argc < 3) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                " table column ?value ?where?\"", (char *) NULL);
        return TCL_ERROR;
    }
    table = argv[1];
    column = argv[2];

    if (argv[3] != NULL) {
        value = argv[3];
        if (argv[4] != NULL)   where = argv[4];
    }

    ret = Sql_Exists(table, column, value, where);

    if (ret < 0) {
        Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else {
        sprintf(buf, "%d", ret);
        Tcl_SetResult(interp, buf, TCL_VOLATILE);
        return TCL_OK;
    }
}
/*****************************************************************************/
int Tcl_Sql_ReOpen_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    int sd;
    char buf[25];
    t_sqlCode ret = 0;

    if (argc != 2) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                " <STATEMENT_ID>\"", (char *) NULL);
        return TCL_ERROR;
    }

    if (Tcl_GetInt(interp, argv[1], &sd) != TCL_OK) return TCL_ERROR;

    ret = Sql_ReOpen(ret);

    if (ret < 0) {
        Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else {
        sprintf(buf, "%d", ret);
        Tcl_SetResult(interp, buf, TCL_VOLATILE);
        return TCL_OK;
    }
}
/*****************************************************************************/
int Tcl_Sql_SetExplain_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    char buf[25];
    t_sqlCode ret = 0;
    bool onFlag;

    if ( (argc < 1) || (argc > 2) ) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                "?<ON/OFF FLAG>?\"", (char *) NULL);
        return TCL_ERROR;
    }

    /* argc == 1 is ok, default to OFF, just like isql */
    if (argc == 1) onFlag = FALSE;
    else {
        if (Tcl_GetBoolean(interp, argv[1], &onFlag) != TCL_OK)
          return TCL_ERROR;
    }

    ret = Sql_SetExplain(onFlag);

    if (ret < 0) {
        Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else {
        sprintf(buf, "%d", ret);
        Tcl_SetResult(interp, buf, TCL_VOLATILE);
        return TCL_OK;
    }
}
/*****************************************************************************/
int Tcl_Sql_GetError_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    char *err;

    if (argc != 1) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                         "\"", (char *) NULL);
        return TCL_ERROR;
    }
    err = Sql_CurrentErrorMsg();
    if (err == NULL) err = "";
    Tcl_SetResult(interp, err, TCL_VOLATILE);
    return TCL_OK;
}
/*****************************************************************************/
int Tcl_Sql_SqlcaFormat_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    int retargc;
    char **retargv;

    if (argc != 1) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                         "\"", (char *) NULL);
        return TCL_ERROR;
    }

    retargv = Sql_SqlcaFormat(&retargc);

    if (retargv == NULL) {
        Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else {
        interp->result = Tcl_Merge(retargc, retargv);
        interp->freeProc = (Tcl_FreeProc *) free;
        return TCL_OK;
    }
}
/*****************************************************************************/
int Tcl_Sql_SqldReturn_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    char buf[25];
    int sd;
    t_sqlCode ret = 0;
    bool inputWantedFlag;

    if (argc != 3) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                " <STATEMENT_ID> <FLAG, TRUE-IF-INPUT> \"", (char *) NULL);
        return TCL_ERROR;
    }
    if (Tcl_GetInt(interp, argv[1], &sd) != TCL_OK) return TCL_ERROR;

    if (Tcl_GetBoolean(interp, argv[2], &inputWantedFlag) != TCL_OK)
      return TCL_ERROR;
    
    ret = Sql_SqldReturn(sd, inputWantedFlag);

    if (ret == -2) {
        Tcl_AppendResult(interp,  argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else {
        sprintf(buf, "%d", ret);
        Tcl_SetResult(interp, buf, TCL_VOLATILE);
        return TCL_OK;
    }
}
/*****************************************************************************/
int Tcl_Sql_SqldaFormat_Cmd(dummy, interp, argc, argv)
    ClientData dummy;                   /* Not used. */
    Tcl_Interp *interp;                 /* Current interpreter. */
    int argc;                           /* Number of arguments. */
    char **argv;                        /* Argument strings. */
{
    char *stmt, *arg0;
    char buf[25];
    int sd;
    bool inputWantedFlag;
    int  rowNum;
    int retArgc;
    char **retArgv;
    t_sqlCode ret = 0;

    if (argc != 4) {
        Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                " <STATEMENT_ID> <FLAG, TRUE-IF-INPUT> <ROW_NUMBER> \"",
                (char *) NULL);
        return TCL_ERROR;
    }

    if (Tcl_GetInt(interp, argv[1], &sd) != TCL_OK) return TCL_ERROR;

    if (Tcl_GetBoolean(interp, argv[2], &inputWantedFlag) != TCL_OK)
      return TCL_ERROR;
    
   
    if (Tcl_GetInt(interp, argv[3], &rowNum) != TCL_OK) return TCL_ERROR;

    retArgv = Sql_SqldaFormat(sd, inputWantedFlag, rowNum, &retArgc);

    if (retArgv == NULL) {
        Tcl_AppendResult(interp, argv[0], ":", Sql_CurrentErrorMsg(), 
                         (char *) NULL);
        return TCL_ERROR;
    }
    else {
        interp->result = Tcl_Merge(retArgc, retArgv);
        interp->freeProc = (Tcl_FreeProc *) free;
        return TCL_OK;
    }
}
