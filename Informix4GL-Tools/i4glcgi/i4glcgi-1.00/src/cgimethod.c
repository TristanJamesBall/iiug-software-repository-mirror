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
 *       Title: cgimethod.c
 *      Sccsid: @(#)cgimethod.c	1.4	06/22/95	10:10:22 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *      Author: William H Grant, Systems Technology Group, MIS
 *        Date: May 22, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include "cgiusr.h"

/*
 *=========================================================================*
 * Function Name  : cgi_method()                                           *
 * Programmer     : William Grant                                          *
 * Created        : Wed May 31 13:13:38 PDT 1995 wgrant                    *
 * Description    : Determines the request method from the CGI environment *
 * Notes          : GET and HEAD mean the query string is stored in the    *
 *                  QUERY_STRING CGI environment variable, POST mean the   *
 *                  query string will be passed through stdin              *
 * Input(s)       : t_cgi_env *cenv (pointer to the CGI env. struct)       *
 * Output(s)      : int (constant expression of request method, see        *
 *                  cgiuser.h)                                             *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

int
cgi_method(cenv)
     t_cgi_env  *cenv;

{
    if ((cenv->request_method == (char *) 0) ||
        (cenv->request_method[0] == NULL))
        return REQUEST_BAD;

    if (strcmp(cenv->request_method, "HEAD") == 0)
        return (REQUEST_HEAD);

    else if (strcmp(cenv->request_method, "GET") == 0)
        return (REQUEST_GET);

    else if (strcmp(cenv->request_method, "POST") == 0)
        return (REQUEST_POST);

    else if (strcmp(cenv->request_method, "PUT") == 0)
        return (REQUEST_PUT);

    else if (strcmp(cenv->request_method, "DELETE") == 0)
        return (REQUEST_DELETE);

    else
        return (REQUEST_BAD);
}
