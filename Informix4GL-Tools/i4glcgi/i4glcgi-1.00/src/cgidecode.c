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
 *       Title: cgidecode.c
 *      Sccsid: @(#)cgidecode.c	1.2	06/22/95	10:10:14 (c) Informix MIS/STG
 * Description: Decodes a CGI query string by converting plus signs to
 *              spaces and escaped hexadecimal sequences to actual chars
 *      Author: William H Grant & Matthew Eichler,
 *              Systems Technology Group, MIS
 *        Date: May 26, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include <ctype.h>
#include "cgiusr.h"

/*
 *=========================================================================*
 * Function Name  : cgi_decode()                                           *
 * Programmer     : Matthew Eichler                                        *
 * Created        : Wed May 31 11:09:33 PDT 1995 matthew                   *
 * Description    : Decodes a string received from CGI:                    *
 *                  -- plus signs are coverted to spaces                   *
 *                  -- escaped chars in the format %dd (where dd is a      *
 *                        hexadecimal number) are converted to actual      *
 *                        ASCII chars                                      *
 *                  -- all other chars are passed through                  *
 * Notes          :                                                        *
 * Input(s)       : char *out (decoded string),                            *
 *                  char *in (encoded string)                              *
 * Output(s)      : int (number of chars in decoded string)                *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

int
cgi_decode(out, in)
     char       *out;
     char       *in;
{
    unsigned char dd2c();
    register int i,
                j;

    for (i = 0, j = 0; in[j] != NULL; i++, j++)
        {
        switch (in[j])
            {
            case PLUS:
                out[i] = SPACE;
                break;

            case PERCENT:
                out[i] = (char) dd2c(in[j + 1], in[j + 2]);
                j += 2;
                break;

            default:
                out[i] = in[j];
            }
        }

    out[i] = NULL;
    return (j - 1);

}

/*
 *=========================================================================*
 * Function Name  : dd2c()                                                 *
 * Programmer     : ?                                                      *
 * Created        : ?                                                      *
 * Description    : Converts the 2 chars representing a hexadecimal number *
 *                  into an actual ASCII char.                             *
 * Notes          : Taken directly from Enterprise Integration             *
 *                  Technologies Corporation freeware CGILIB (1994)        *
 * Input(s)       : char d1 (first digit of hex num),                      *
 *                  char d2 (second digit of hex num)                      *
 * Output(s)      : unsigned char (converted ASCII char)                   *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

unsigned char
dd2c(d1, d2)
     char        d1;
     char        d2;
{
    register unsigned char digit;

    digit = (d1 >= 'A' ? ((d1 & 0xdf) - 'A') + 10 : (d1 - '0'));
    digit *= 16;
    digit += (d2 >= 'A' ? ((d2 & 0xdf) - 'A') + 10 : (d2 - '0'));
    return (digit);
}
