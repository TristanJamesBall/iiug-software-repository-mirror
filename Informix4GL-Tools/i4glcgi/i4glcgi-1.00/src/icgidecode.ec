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
 *        Title: icgidecode.ec
 *       SCCSid: @(#)icgidecode.ec	1.2	06/22/95	U% (c) Informix MIS/STG
 *  Description: Informix 4GL CGI Interface Functions
 *       Author: Matthew Eichler, Systems Technology Group, MIS
 *      Created: Thu Jun 15 10:55:42 PDT 1995 matthew
 *
 ***************************************************************************
 */

#include "cgiusr.h"
$include    sqltypes.h;

/*
 ***************************************************************************
 * Simply passes values to cgi_decode, returning string and length.
 * Returns NULL and -1 on error.
 ***************************************************************************
 */

int
icgi_decode(nargs)
     int         nargs;
{
    char        in[32767];
    $char       out[32767];

    if (nargs != 1)
        {
        fgl_fatal(__FILE__, __LINE__, -1318);
        return (1);
        }

    popquote(in, 32767);
    trim(in);
    if (cgi_decode(out, in) <= 0)
        rsetnull(CCHARTYPE, out);

    retquote(out);
    return (1);
}
