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
 *        Title: icgimimetype.ec
 *       SCCSid: @(#)icgimimetype.ec	1.3	06/22/95	U% (c) Informix MIS/ST
 *  Description: Informix 4GL CGI Interface Functions
 *       Author: William H Grant, Systems Technology Group, MIS
 *      Created: Wed Jun 14 09:05:18 PDT 1995 matthew
 *
 ***************************************************************************
 */

#include <stdio.h>
#include "cgiusr.h"
$include    sqltypes.h;

/*
 ***************************************************************************
 * Simply prints a mime-type compliant header to the standard out
 ***************************************************************************
 */

int
icgi_mimetype(nargs)
     int         nargs;
{
    $char       mime_type[129];

    if (nargs != 1)
        {
        fgl_fatal(__FILE__, __LINE__, -1318);
        return (1);
        }

    popquote(mime_type, 129);

    if (!risnull(CCHARTYPE, mime_type))
        {
        trim(mime_type);
        cgi_mimetype(mime_type);
        }

    return (0);
}
