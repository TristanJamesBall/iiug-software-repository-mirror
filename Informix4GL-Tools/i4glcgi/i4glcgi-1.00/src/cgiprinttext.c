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
 *       Title: cgiprinttext.c
 *      Sccsid: @(#)cgiprinttext.c	1.3	06/22/95	10:10:26 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *      Author: Matthew Eichler, Systems Technology Group, MIS
 *        Date: Wed May 31 14:51:54 PDT 1995 matthew
 *
 ***************************************************************************
 */

#include <stdio.h>
#include "cgiusr.h"

/*
 *=========================================================================*
 * Function Name  : cgi_print_text()                                       *
 * Programmer     : Matthew Eichler                                        *
 * Created        : Wed May 31 14:57:32 PDT 1995 matthew                   *
 * Description    : Prints text out to CGI (stdout)                        *
 * Notes          : Don't use this for binary output.                      *
 * Input(s)       : char *s (string to print out)                          *
 * Output(s)      : NONE                                                   *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

void
cgi_print_text(s)
     char       *s;
{
    if (s != (char *) 0)
        {

        for (; *s != NULL; s++)
            putchar(*s);

        }

    return;

}
