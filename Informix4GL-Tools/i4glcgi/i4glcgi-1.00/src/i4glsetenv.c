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
 *        Title: i4glsetenv.c
 *       SCCSid: @(#)i4glsetenv.c	1.4	07/03/95	U% (c) Informix MIS/STG
 *  Description: Informix 4GL CGI Interface Functions
 *       Author: William H Grant, Systems Technology Group, MIS
 *      Created: May 30, 1995
 *
 ***************************************************************************
 */

#include <stdlib.h>
#include <string.h>
#include "cgiusr.h"

#ifndef NULL
#define NULL 0
#endif

/*
 ***************************************************************************
 * Sets environmental variables. Note: The Informix 4GL language does not
 * support this option because of potential memory leak problems. If you
 * intend for your application to be persistent, you may wish to consider
 * using a shell script or dedicated c program to set your environment
 * rather than use this function.
 ***************************************************************************
 */

int
i4gl_setenv(nargs)
     int         nargs;
{
    char        envarg[32767];

    if (nargs != 1)
        fgl_fatal(__FILE__, __LINE__, -1318);
        /* will never reach here */

    popquote(envarg, 32767);

    retint(cgi_setenv(envarg));
    return (1);
}


