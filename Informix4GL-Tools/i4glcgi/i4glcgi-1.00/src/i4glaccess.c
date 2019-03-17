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
 *        Title: i4glaccess.c
 *       SCCSid: @(#)i4glaccess.c	1.3	06/22/95	U% (c) Informix MIS/STG
 *  Description: Informix 4GL CGI Interface Functions
 *       Author: William H Grant, Systems Technology Group, MIS
 *      Created: May 25, 1995
 *
 ***************************************************************************
 */

#include <unistd.h>
#include <string.h>
#include <ctype.h>
#include "cgiusr.h"

/*
 ***************************************************************************
 * Simply determines file accessability and returns pass or fail.
 ***************************************************************************
 */

i4gl_access(nargs)
     int         nargs;
{
    char        filename[257];
    char        perms[5];
    int         mode = 0;
    char       *pc;

    if (nargs != 2)
        {
        fgl_fatal(__FILE__, __LINE__, -1318);
        return (1);
        }

    popquote(perms, 5);
    popquote(filename, 257);

    trim(perms);
    trim(filename);

    for (pc=perms; *pc!=NULL;*pc=(char)tolower(*pc), pc++);

    if (strchr(perms, 'r') != 0)
        mode |= R_OK;

    if (strchr(perms, 'w') != 0)
        mode |= W_OK;

    if (strchr(perms, 'x') != 0)
        mode |= X_OK;

    retint(access(filename, mode));
    return (1);
}
