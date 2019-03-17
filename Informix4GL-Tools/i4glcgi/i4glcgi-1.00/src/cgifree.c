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
 *       Title: cgistart.c
 *      Sccsid: @(#)cgifree.c	1.3 07/06/95 12:14:12 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *              frees memory used for list of form entries
 *      Author: Matthew Eichler, Systems Technology Group, MIS
 *        Date: May 30, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include "cgiusr.h"

/*
 *=========================================================================*
 * Function Name  : cgi_free()                                             *
 * Programmer     : Matthew Eichler                                        *
 * Created        : Wed May 31 12:26:19 PDT 1995 matthew                   *
 * Description    : Frees from heap memory the list of form entries.       *
 * Notes          :                                                        *
 * Input(s)       : NONE                                                   *
 * Output(s)      : NONE                                                   *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

void
cgi_free()
{
    t_cgi_entry *n = entrylist_1st;
    t_cgi_entry *tmp = NULLENTRY;

    while (n != NULLENTRY)
        {
        /* free the data */
        if (n->name != (char *) 0)
            free(n->name);
        if (n->value != (char *) 0)
            free(n->value);
        tmp = n->next;
        /* free the node itself */
        free(n);
        n = tmp;
        }

	/*
	 * make the list empty
	 */
	entrylist_1st = entrylist_last = NULLENTRY;

    return;
}
