/***************************************************************************
 *
 *             INFORMIX SOFTWARE, INC.
 *
 *                PROPRIETARY DATA
 *
 *  THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF
 *  INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
 *  CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR
 *  DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT
 *  SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
 *
 *  THIS MATERIAL IS ALSO COPYRIGHTED AS AN UNPUBLISHED WORK UNDER
 *  SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE.
 *  UNAUTHORIZED USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW.
 *
 *       Title: cgiencode.c
 *      Sccsid: @(#)cgiencode.c	1.2 06/22/95 10:10:16 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *      Author: Matthew Eichler, Systems Technology Group, MIS
 *        Date: May 22, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include <ctype.h>
#include "cgiusr.h"

/*
 *=========================================================================*
 * Function Name  : cgi_encode                                             *
 * Programmer     : Matthew Eichler                                        *
 * Created        : Wed May 31 10:56:14 PDT 1995 matthew                   *
 * Description    : Encodes a string for sending out to CGI                *
 *                    -- spaces are converted to plus signs                *
 *                    -- valid CGI characters are passed through           *
 *                    -- all other characters are escaped to hexadecimal   *
 *                         in the format "%dd" where dd is a hexadecimal   *
 *                         number                                          *
 * Notes          : Assumes valid (unescaped) CGI characters fit the       *
 *                  regular expression [a-zA-Z0-9_\-+ \t\/@%] (found in    *
 *                  O'Reilly & Associates "Managing Internet Information   *
 *                  Services" pg. 364)                                     *
 * Input(s)       : char *out (encoded string),                            *
 *                  char *in (decoded string)                              *
 * Output(s)      : int (number of chars in encoded string)                *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

int
cgi_encode(out, in)
     char       *out;
     char       *in;
{
    char       *tmp = out;
    int         cnt = 0;
    int         isvalid_cgichar();

    for (; *in != NULL; in++, tmp++, cnt++)
        {

        if (*in == SPACE)
            *tmp = PLUS;        /* convert spaces to plus signs */

        else if (isvalid_cgichar(*in))
            *tmp = *in;         /* pass valid CGI chars through */

        else
            {
            sprintf(tmp, "%%%2X", *in);  /* otherwise escape to hexadecimal */
            cnt += 2;
            tmp += 2;
            }

        }

    /* terminate string */
    *tmp = NULL;

    if (cnt > 0)
        (void) trim(out);

    return (cnt);

}

/*
 *=========================================================================*
 * Function Name  : isvalid_cgichar()                                      *
 * Programmer     : Matthew Eichler                                        *
 * Created        : Wed May 31 11:03:06 PDT 1995 matthew                   *
 * Description    : Determines if a char is a valid CGI char based on      *
 *                : the regular expression [a-zA-Z0-9_\-+ \t\/@%]          *
 * Notes          :                                                        *
 * Input(s)       : char c (character to evaluate)                         *
 * Output(s)      : int (TRUE or FALSE)                                    *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

int
isvalid_cgichar(c)
     char        c;
{
    if (isalnum(c) ||
        (c == UNDERSCORE) ||
        (c == HYPHEN) ||
        (c == PLUS) ||
        (c == TAB) ||
        (c == SLASH) ||
        (c == ATSIGN) ||
        (c == PERCENT))
        return (TRUE);

    else
        return (FALSE);

}
