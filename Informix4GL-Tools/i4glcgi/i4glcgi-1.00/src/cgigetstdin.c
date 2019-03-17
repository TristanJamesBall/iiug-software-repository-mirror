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
 *       Title: cgigetstdin.c
 *      Sccsid: @(#)cgigetstdin.c	1.3	06/22/95	10:10:20 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *              Loads the stream from stdin into string space
 *              and returns a pointer to it.
 *      Author: Matthew Eichler, Systems Technology Group, MIS
 *        Date: May 25, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include "cgiusr.h"

/*
 *=========================================================================*
 * Function Name  : cgi_getstdin()                                         *
 * Programmer     : Matthew Eichler                                        *
 * Created        : Wed May 31 12:46:32 PDT 1995 matthew                   *
 * Description    : Allocates heap memory for a string based on length     *
 *                  given and reads the stdin into it.                     *
 * Notes          : Length can be gotten from CONTENT_LENGTH CGI env.      *
 *                  variable.                                              *
 * Input(s)       : int length (length of string to read in)               *
 * Output(s)      : char * (pointer to string read in)                     *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

char       *
cgi_getstdin(length)
     int         length;
{
    char       *getenv();

    char       *ret_str = (char *) 0;
    char       *str_ptr = (char *) 0;
    int         cnt = 0;

    ret_str = (char *) malloc(length * sizeof(char) + 1);
    if (ret_str == (char *) 0)
        return (ret_str);

    (void) memset((void *) ret_str, 0, length * sizeof(char) + 1);

    for (str_ptr = ret_str;
         (cnt < length) && (*str_ptr != EOF); cnt++, str_ptr++)
        *str_ptr = (char) getchar();

    return (ret_str);
}
