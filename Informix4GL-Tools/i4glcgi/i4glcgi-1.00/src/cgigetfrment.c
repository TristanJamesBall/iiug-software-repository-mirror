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
 *       Title: cgigetfrment.c
 *      Sccsid: @(#)cgigetfrment.c	1.2 06/22/95 10:10:19 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *              searches through list to get form entry
 *      Author: Matthew Eichler, Systems Technology Group, MIS
 *        Date: May 30, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include "cgiusr.h"

/*
 *=========================================================================*
 * Function Name  : cgi_get_form_entry()                                   *
 * Programmer     : Matthew Eichler, William Grant                         *
 * Created        : Wed May 31 12:41:32 PDT 1995 matthew                   *
 * Description    : Based on the name passed, does a sequential scan       *
 *                  through the form entry list to find that entry, then   *
 *                  returns a pointer to the entry                         *
 * Notes          :                                                        *
 * Input(s)       : char *name (name of form entry to find)                *
 * Output(s)      : t_cgi_entry * (pointer to entry found, NULLENTRY if    *
 *                     not found)                                          *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

t_cgi_entry *
cgi_get_form_entry(name)
     char       *name;
{
    t_cgi_entry *n = entrylist_1st;

    for (; n != NULLENTRY; n = n->next)
        {
        if (strcmp(n->name, name) == 0)
            break;
        }
    return (n);
}
