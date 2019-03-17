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
 *       Title: cgiheader.c
 *      Sccsid: @(#)cgimimetype.c	1.2 06/22/95 10:10:23 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *      Author: William H. Grant, Systems Technology Group, MIS
 *        Date: Tue Jun 13 15:07:25 PDT 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include <ctype.h>
#include "cgiusr.h"

/*
 *=========================================================================*
 * Function Name  : cgi_mimetype()                                         *
 * Programmer     : William Grant                                          *
 * Created        : Tue Jun 13 15:07:25 PDT 1995                           *
 * Description    : Outputs the MIME-type header to stdout.  This should   *
 *                  be used at the beginning of the CGI output.            *
 * Notes          :                                                        *
 * Input(s)       : char *s (string containing MIME-type)                  *
 * Output(s)      : NONE                                                   *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

void
cgi_mimetype(s)
     char       *s;
{
    if (s != (char *) 0)
        {

        if (s[0] != '\0')
            printf("Content-Type: %s\n\n", s);

        }

    return;
}
