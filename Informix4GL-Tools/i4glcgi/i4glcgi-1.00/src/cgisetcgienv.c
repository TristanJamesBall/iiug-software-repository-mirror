/***************************************************************************
 *
 *			   INFORMIX SOFTWARE, INC.
 *
 *			      PROPRIETARY DATA
 *
 *	THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF
 *	INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
 *	CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR
 *	DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT
 *	SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
 *
 *	THIS MATERIAL IS ALSO COPYRIGHTED AS AN UNPUBLISHED WORK UNDER
 *	SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE.
 *	UNAUTHORIZED USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW.
 *
 *       Title: cgisetcgienv.c
 *      Sccsid: @(#)cgisetcgienv.c	1.2	06/22/95	10:10:27 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *      Author: William H Grant, Systems Technology Group, MIS
 *        Date: June 1, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include <ctype.h>
#include <string.h>
#include "cgiusr.h"

void       *malloc();
void       *realloc();

/*
 *=========================================================================*
 * Function Name  : cgi_setcgienv()                                        *
 * Programmer     : William Grant, Matthew Eichler                         *
 * Created        : Fri Jun  2 14:56:44 PDT 1995 wgrant                    *
 * Description    : Sets up a standard environmental variable              *
 * Notes          :                                                        *
 * Input(s)       :                                                        *
 * Output(s)      : Pass/Fail                                              *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

int
cgi_setcgienv(envarg)
     char       *envarg;
{
    char       *buf;
    char       *c;

    trim(envarg);

    buf = malloc(strlen(envarg) + 500);
    if (buf == NULL)
        return (-1);

    cgi_encode(buf, envarg);

    /*
     * Test for the existence of an equal sign. If not exists,
     * then create it!
     */

    for (c = buf; *buf != '\0'; buf++)
        if (*c == '=')
            break;

    if (*c == '\0')
        {
        c[0] = '=';
        c[1] = '\0';
        }

    return (putenv(trim(buf)));
}
