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
 *       Title: cgitrim.c
 *      Sccsid: @(#)cgitrim.c	1.3	06/22/95	10:10:32 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *      Author: William H Grant, Systems Technology Group, MIS
 *        Date: May 18, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include "cgiusr.h"

#ifndef NULL
#define NULL 0
#endif

/*
 *=========================================================================*
 * Function Name  : trim()                                                 *
 * Programmer     : William Grant                                          *
 * Created        : Wed May 31 13:42:01 PDT 1995 wgrant                    *
 * Description    : Trims trailing blanks from strings as a convenience    *
 * Notes          :                                                        *
 * Input(s)       : char *s (input string)                                 *
 * Output(s)      : char * (pointer to the input string)                   *
 * Impact Globals :                                                        *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

char       *
trim(s)
     char       *s;
{
    register char *t = s;

    if (s != (char *) 0)
        {

        while (*t != NULL)
            t++;

        for (t--; (t > s) && (*t == SPACE); t--)
            *t = NULL;
        }

    return (s);
}
