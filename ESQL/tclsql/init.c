/* init.c
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    TclSql library
** File      :    Initialization functions for the tclsql lib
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
** $Source: /usr5/src/tclsql/lib/RCS/init.c $
** $Revision: 0.6 $
** $Date: 1994/03/25 15:52:35 $
**
** $Log: init.c $
** Revision 0.6  1994/03/25  15:52:35  bkuhn
**   -- added keyed list initialize
**
** Revision 0.5  1993/12/29  12:55:17  bkuhn
**   -- added Tcl_AppInit
**
** Revision 0.4  1993/12/28  19:30:55  bkuhn
**   -- made function return TCL_OK
**
** Revision 0.3  1993/08/23  12:13:01  bkuhn
**   found that I initialized sql:close twice...took out the first one
**
** Revision 0.2  1993/08/16  21:20:18  bkuhn
**   major naming convention changes; some semantic changes
**
** Revision 0.1  1993/08/08  22:32:44  bkuhn
**   revision before adding INTERNET stuff
**
**
** HISTORY  : started by Bradley M. Kuhn on 26 May 1993
*/
#include "tclsqlP.h"
#include "sqlFuncs.h"

static char rcsid[] =
  "$Id: init.c 0.6 1994/03/25 15:52:35 bkuhn Exp $";
/*****************************************************************************
** function to initialize Tcl SQL functions
**  PRECONDITIONS: None
**  POSTCONDITIONS: The TCL commands corresponding to the functions will 
**                  be available to the Tcl interpreter interp.
*/
int Tcl_Init_Sql(interp)
    Tcl_Interp *interp;
{
    /* from sql-funs.c */
    Tcl_CreateCommand(interp, "sql:database", Tcl_Sql_Database_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:database_name", Tcl_Sql_GetDatabase_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:close_database", Tcl_Sql_CloseDatabase_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:set_explain", Tcl_Sql_SetExplain_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:run", Tcl_Sql_Run_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:open", Tcl_Sql_Open_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:reopen", Tcl_Sql_ReOpen_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:fetch", Tcl_Sql_Fetch_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:execute", Tcl_Sql_Execute_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:close", Tcl_Sql_Close_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:exists", Tcl_Sql_Exists_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:get_error", Tcl_Sql_GetError_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:sqlca", Tcl_Sql_SqlcaFormat_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:sqlda", Tcl_Sql_SqldaFormat_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "sql:sqld", Tcl_Sql_SqldReturn_Cmd,
                      (ClientData)NULL, (void (*)())NULL);

    Sql_Init();                 /* initialize the sql data */

    /* from tclDecimal.c */
    Tcl_CreateCommand(interp, "dec:add", Tcl_dec_add_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:+", Tcl_dec_add_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:minus", Tcl_dec_minus_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:-", Tcl_dec_minus_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:mul", Tcl_dec_mul_Cmd,
                    (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:*", Tcl_dec_mul_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:div", Tcl_dec_div_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:/", Tcl_dec_div_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:>", Tcl_dec_compare_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:<", Tcl_dec_compare_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:==", Tcl_dec_compare_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:!=", Tcl_dec_compare_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:>=", Tcl_dec_compare_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:<=", Tcl_dec_compare_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_CreateCommand(interp, "dec:format", Tcl_dec_format_Cmd,
                      (ClientData)NULL, (void (*)())NULL);
  return TCL_OK;
}
/*-----------------------------------------------------------------------------
 * Copyright 1991-1993 Karl Lehenbauer and Mark Diekhans.
 *
 * Permission to use, copy, modify, and distribute this software and its
 * documentation for any purpose and without fee is hereby granted, provided
 * that the above copyright notice appear in all copies.  Karl Lehenbauer and
 * Mark Diekhans make no representations about the suitability of this
 * software for any purpose.  It is provided "as is" without express or
 * implied warranty.
 *-----------------------------------------------------------------------------
 * $Id: init.c 0.6 1994/03/25 15:52:35 bkuhn Exp $
 *-----------------------------------------------------------------------------
 * Copyright (c) 1993 The Regents of the University of California.
 * All rights reserved.
 *
 * Permission is hereby granted, without written agreement and without
 * license or royalty fees, to use, copy, modify, and distribute this
 * software and its documentation for any purpose, provided that the
 * above copyright notice and the following two paragraphs appear in
 * all copies of this software.
 * 
 * IN NO EVENT SHALL THE UNIVERSITY OF CALIFORNIA BE LIABLE TO ANY PARTY FOR
 * DIRECT, INDIRECT, SPECIAL, INCIDENTAL, OR CONSEQUENTIAL DAMAGES ARISING OUT
 * OF THE USE OF THIS SOFTWARE AND ITS DOCUMENTATION, EVEN IF THE UNIVERSITY OF
 * CALIFORNIA HAS BEEN ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 *
 * THE UNIVERSITY OF CALIFORNIA SPECIFICALLY DISCLAIMS ANY WARRANTIES,
 * INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY
 * AND FITNESS FOR A PARTICULAR PURPOSE.  THE SOFTWARE PROVIDED HEREUNDER IS
 * ON AN "AS IS" BASIS, AND THE UNIVERSITY OF CALIFORNIA HAS NO OBLIGATION TO
 * PROVIDE MAINTENANCE, SUPPORT, UPDATES, ENHANCEMENTS, OR MODIFICATIONS.
 */
/*
 *----------------------------------------------------------------------
 *
 * Tcl_AppInit --
 *
 *      This procedure performs application-specific initialization.
 *      Most applications, especially those that incorporate additional
 *      packages, will have their own version of this procedure.
 *
 * Results:
 *      Returns a standard Tcl completion code, and leaves an error
 *      message in interp->result if an error occurs.
 *
 * Side effects:
 *      Depends on the startup script.
 *
 *----------------------------------------------------------------------
 */
int
Tcl_AppInit(interp)
    Tcl_Interp *interp;         /* Interpreter for application. */
{
    /*
     * Call the init procedures for included packages.  Each call should
     * look like this:
     *
     * if (Mod_Init(interp) == TCL_ERROR) {
     *     return TCL_ERROR;
     * }
     *
     * where "Mod" is the name of the module.
     */

    if (Tcl_Init_KeyL(interp) == TCL_ERROR) {
        return TCL_ERROR;     /* initialize keyl functions */
    }

    if (Tcl_Init_Sql(interp) == TCL_ERROR) {
        return TCL_ERROR;     /* initialize sql functions */
    }
    /*
     * Add in Extended Tcl commands and source TclX initialization file.
     */
    if (TclX_Init (interp) == TCL_ERROR) {
        return TCL_ERROR;
    }

    /*
     * Specify a user-specific startup file to invoke if the application
     * is run interactively.  Typically the startup file is "~/.apprc"
     * where "app" is the name of the application.  If this line is deleted
     * then no user-specific startup file will be run under any conditions.
     */

    tcl_RcFileName = "~/.tclrc";
    return TCL_OK;
}
