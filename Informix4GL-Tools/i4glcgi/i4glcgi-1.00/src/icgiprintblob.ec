/***************************************************************************
 *
 *                          INFORMIX SOFTWARE, INC.
 *                             PROPRIETARY DATA
 *
 *  THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF
 *  INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
 *  CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR
 *  DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT
 *  SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
 *
 *  THIS MATERIAL IS PROTECTED BY COPYRIGHT AS AN UNPUBLISHED WORK UNDER
 *  SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE. UNAUTHORIZED
 *  USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW, AND MAY GIVE
 *  RISE TO CIVIL AND CRIMINAL LIABLILTIES.
 *
 *        Title: icgiprintblob.ec
 *       SCCSid: @(#)icgiprintblob.ec	1.5 %G 11:12:40 (c) Informix MIS/STG
 *  Description: Informix 4GL CGI Interface Functions
 *       Author: William H Grant, Systems Technology Group, MIS
 *      Created: May 26, 1995
 *
 ***************************************************************************
 */

#include "cgiusr.h"
$include    sqltypes.h;
$include    locator.h;

/*
 ***************************************************************************
 * Calls cgi_print_blob() returning error status
 ***************************************************************************
 */

int
icgi_print_blob(nargs)
     int         nargs;
{
    $char       mimetype[129];
    $loc_t     *blob_loc;

    if (nargs != 2)
        {
        fgl_fatal(__FILE__, __LINE__, -1318);
        return (1);
        }
    poplocator(&blob_loc);
    popquote(mimetype, 129);

    if (risnull(CCHARTYPE, mimetype))
        mimetype[0] = '\0';
    else
        trim(mimetype);

    cgi_print_blob(mimetype, blob_loc);

    return (0);
}
