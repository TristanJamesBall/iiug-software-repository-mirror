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
 *        Title: i4glsetuid.c
 *       SCCSid: @(#)i4glsetuid.c	1.3	06/22/95	U% (c) Informix MIS/STG
 *  Description: Informix 4GL CGI Interface Functions
 *       Author: William H Grant, Systems Technology Group, MIS
 *      Created: May 30, 1995
 *
 ***************************************************************************
 */

#include "cgiusr.h"

/*
 ***************************************************************************
 * Does a setuid for the parent program. The executable must be owned by
 * root. Note, this is device independent. You may have to set the shared
 * (sticky) bit on for this to work. Refer to your reference manual
 *
 ***************************************************************************
 */

int
i4gl_setuid(nargs)
     int         nargs;
{
    char       *username[21];

    if (nargs != 1)
        {
        fgl_fatal(__FILE__, __LINE__, -1318);
        return (1);
        }

    popquote(username, 21);
    trim(username);

    retint(cgi_setuid(username));
    return (1);
}
