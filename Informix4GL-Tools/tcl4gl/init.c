/* hsTcl4gl.c
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    HS Tcl4gl library
** File      :    Tcl functions to interface w/ Hogg's Software 4gl libraries
** Functions :
**    Tcl4gl_Init  --  initialize the Tcl-4gl interpreter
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
** $Source: /usr5/src/tcl4gl/lib/RCS/init.c $
** $Revision: 0.1 $
** $Date: 1993/12/30 17:47:39 $
**
** $Log: init.c $
 * Revision 0.1  1993/12/30  17:47:39  bkuhn
 *   #  initial version
 *
*/
#include <tcl.h>
#include <tclsql.h>
#include "tcl4glP.h"

static char rcsid[] =
  "$Id: init.c 0.1 1993/12/30 17:47:39 bkuhn Exp $";

/*****************************************************************************/
int Tcl4gl_Init(interp)
    Tcl_Interp *interp;
{
    Tcl_CreateCommand(interp, "Hs:Message", Tcl4gl_HsMessageCmd,
                      (ClientData)NULL, (void (*)())NULL);
    Tcl_SetVar(interp, "TCL4GL", "1",
               TCL_GLOBAL_ONLY | TCL_LEAVE_ERR_MSG);
    return TCL_OK;
}
