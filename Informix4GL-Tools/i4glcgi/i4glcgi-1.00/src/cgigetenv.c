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
 *       Title: cgigetenv.c
 *      Sccsid: @(#)cgigetenv.c	1.4	06/22/95	10:10:18 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *      Author: William H Grant, Systems Technology Group, MIS
 *        Date: May 18, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include "cgiusr.h"

extern char *getenv();
extern char *trim();

/*
 *=========================================================================*
 * Function Name  : cgi_getenv()                                           *
 * Programmer     : Matthew Eichler, William Grant                         *
 * Created        : Wed May 31 12:29:54 PDT 1995 matthew                   *
 * Description    : Populates the CGI environment struct with pointers to  *
 *                  the string values, convertes CONTENT_LENGTH into an    *
 *                  integer.                                               *
 * Notes          :                                                        *
 * Input(s)       : t_cgi_env *cenv (pointer to CGI environment struct)    *
 * Output(s)      : int (returns -2 if SERVER_NAME or REQUEST_METHOD are   *
 *                      null pointers, zero otherwise)                     *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

int
cgi_getenv(cenv)
     t_cgi_env  *cenv;
{
    char       *s;

    cenv->content_length = trim(getenv("CONTENT_LENGTH"));
    cenv->server_software = trim(getenv("SERVER_SOFTWARE"));
    cenv->server_name = trim(getenv("SERVER_NAME"));
    cenv->gateway_interface = trim(getenv("GATEWAY_INTERFACE"));
    cenv->server_protocol = trim(getenv("SERVER_PROTOCOL"));
    cenv->server_port = trim(getenv("SERVER_PORT"));
    cenv->request_method = trim(getenv("REQUEST_METHOD"));
    cenv->path_translated = trim(getenv("PATH_TRANSLATED"));
    cenv->script_name = trim(getenv("SCRIPT_NAME"));
    cenv->query_string = trim(getenv("QUERY_STRING"));
    cenv->remote_host = trim(getenv("REMOTE_HOST"));
    cenv->remote_addr = trim(getenv("REMOTE_ADDR"));
    cenv->auth_type = trim(getenv("AUTH_TYPE"));
    cenv->remote_user = trim(getenv("REMOTE_USER"));
    cenv->remote_ident = trim(getenv("REMOTE_IDENT"));
    cenv->content_type = trim(getenv("CONTENT_TYPE"));
    cenv->http_accept = trim(getenv("HTTP_ACCEPT"));
    cenv->http_user_agent = trim(getenv("HTTP_USER_AGENT"));
    cenv->http_referer = trim(getenv("HTTP_REFERER"));
    cenv->path_info = trim(getenv("PATH_INFO"));

    if ((cenv->server_name == (char *) 0) ||
        (cenv->request_method == (char *) 0))
        return (-2);
    else
        return (0);
}
