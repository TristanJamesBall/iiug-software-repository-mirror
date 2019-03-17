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
 *        Title: icgiprinttext.c
 *       SCCSid: @(#)icgiprinttext.c	1.4	06/22/95	U% (c) Informix MIS/STG
 *  Description: Informix 4GL CGI Interface Functions
 *       Author: William H Grant, Systems Technology Group, MIS
 *      Created: Jun  8, 1995
 *
 ***************************************************************************
 */

#include "cgiusr.h"

#define NL "\n"

/*
 ***************************************************************************
 * Calls cgi_print_text returning nothing
 ***************************************************************************
 */

int
icgi_print_text(nargs)
     int         nargs;
{
    char        text[32767];

    if (nargs != 1)
        {
        fgl_fatal(__FILE__, __LINE__, -1318);
        return (0);
        }
    popquote(text, 32767);

    /*
     * I'm not sure about trimming the trailing blanks.  The user
     * may not want that.  On the other hand, because the 4gl stack copies
     * strings with padded blanks, we may be sending a lot of unecessary
     * space chars out to httpd. -- matthew
     */
    trim(text);

    cgi_print_text(text);

    /*
     * This is also questionable.  Does the user really want a NL? On
     * the other hand, the 4gl stack strips NL's out when passing them
     * down, so how would you send one when you wanted it?
     * Food for thought. -- matthew
     */
    cgi_print_text(NL);

    return (0);
}
