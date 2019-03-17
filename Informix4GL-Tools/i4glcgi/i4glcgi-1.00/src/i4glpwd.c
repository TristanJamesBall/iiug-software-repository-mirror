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
 *        Title: i4glpwd.c
 *       SCCSid: @(#)i4glpwd.c	1.2	06/22/95	U% (c) Informix MIS/STG
 *  Description: Informix 4GL CGI Interface Functions
 *       Author: William H Grant, Systems Technology Group, MIS
 *      Created: May 25, 1995
 *
 ***************************************************************************
 */

#include <unistd.h>
#include "cgiusr.h"

/*
 ***************************************************************************
 * Returns the present working directory
 ***************************************************************************
 */

int
i4gl_pwd(nargs)
     int         nargs;
{
    char        pwdir[257];

    if (nargs != 0)
        {
        fgl_fatal(__FILE__, __LINE__, -1318);
        return (1);
        }
    strcpy(pwdir, "");
    retquote(trim(getcwd(pwdir, 256)));
    return (1);
}
