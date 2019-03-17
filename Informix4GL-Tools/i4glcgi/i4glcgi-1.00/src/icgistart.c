/***************************************************************************
 *
 *			                INFORMIX SOFTWARE, INC.
 *			                   PROPRIETARY DATA
 *
 *	THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF
 *	INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
 *	CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR
 *	DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT
 *	SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
 *
 *	THIS MATERIAL IS PROTECTED BY COPYRIGHT AS AN UNPUBLISHED WORK UNDER
 *	SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE. UNAUTHORIZED
 *  USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW, AND MAY GIVE
 *  RISE TO CIVIL AND CRIMINAL LIABLILTIES.
 *
 *        Title: icgistart.c
 *       SCCSid: @(#)icgistart.c	1.4	06/22/95	U% (c) Informix MIS/STG
 *  Description: Informix 4GL CGI Interface Functions
 *       Author: William H Grant, Systems Technology Group, MIS
 *      Created: May 26, 1995
 *
 ***************************************************************************
 */

#include "cgiusr.h"

/*
 ***************************************************************************
 * Calls cgi_start, returning status condition
 ***************************************************************************
 */

int
icgi_start(nargs)
     int         nargs;
{

    if (nargs != 0)
        {
        fgl_fatal(__FILE__, __LINE__, -1318);
        return (1);
        }

    retint(cgi_start());
    return (1);
}
