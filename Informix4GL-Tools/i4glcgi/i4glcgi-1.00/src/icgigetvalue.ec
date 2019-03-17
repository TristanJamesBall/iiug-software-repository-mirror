/***************************************************************************
 *
 *			                INFORMIX SOFTWARE, INC.
 *			                   PROPRIETARY DATA
 *
 *	THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF
 *	INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
 *	CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR
 *	DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT
 *	SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
 *
 *	THIS MATERIAL IS PROTECTED BY COPYRIGHT AS AN UNPUBLISHED WORK UNDER
 *	SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE. UNAUTHORIZED
 *  USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW, AND MAY GIVE
 *  RISE TO CIVIL AND CRIMINAL LIABLILTIES.
 *
 *        Title: icgigetvalue.c
 *       SCCSid: @(#)icgigetvalue.ec	1.5	06/22/95	U% (c) Informix MIS/STG
 *  Description: Informix 4GL CGI Interface Functions
 *       Author: William H Grant, Systems Technology Group, MIS
 *      Created: May 25, 1995
 *
 ***************************************************************************
 */

#include <ctype.h>
#include <sqltypes.h>
#include "cgiusr.h"

#ifdef NULL
#undef NULL
#endif
#define NULL 0
#define NULLSTRPTR (char *)0

/*
 ***************************************************************************
 * Simply returns the value from a call to cgi_getvalue(field_name)
 ***************************************************************************
 */

int
icgi_getvalue(nargs)
     int         nargs;
{
    $char       name[257];
    $char       nullstr[2];
    $char      *value;
    t_cgi_entry *entry;

    char       *match_cgienv();

    if (nargs != 1)
        {
        fgl_fatal(__FILE__, __LINE__, -1318);
        return (1);
        }

    popquote(name, 257);
    rsetnull(CCHARTYPE, nullstr);

    if (risnull(CCHARTYPE, name))
        {
        retquote(nullstr);
        return (1);
        }

    trim(name);

    /*
     * check the CGI environment
     */
    value = match_cgienv(name);

    if (value == NULLSTRPTR)
        {

        /*
         * field was not found among CGI environment variables,
         * search among form entries
         */
        entry = cgi_get_form_entry(name);

        /*
         * check form entries list
         */
        if (entry != NULLENTRY)
            {

            if (entry->value[0] == NULL)
                value = nullstr;
            else
                value = entry->value;

            }
        else
            /*
             * if not found in the form entries list,
             * return a database NULL string
             */
            value = nullstr;

        }

  icgi_getvalue_exit:
    retquote(value);
    return (1);

}

char       *
match_cgienv(name)
     char       *name;
{
    char        downshifted[257];
    char       *ret_ptr = NULLSTRPTR;
    register int i;

    /*
     * downshift input string
     */
    for (i = 0; i < 257; i++)
        downshifted[i] = _tolower(name[i]);

    /*
     * search for match in CGI environment variables
     */

    if (strcmp(downshifted, "content_length") == 0)
        ret_ptr = cgi_env.content_length;

    else if (strcmp(downshifted, "server_software") == 0)
        ret_ptr = cgi_env.server_software;

    else if (strcmp(downshifted, "server_name") == 0)
        ret_ptr = cgi_env.server_software;

    else if (strcmp(downshifted, "gateway_interface") == 0)
        ret_ptr = cgi_env.gateway_interface;

    else if (strcmp(downshifted, "server_protocol") == 0)
        ret_ptr = cgi_env.server_protocol;

    else if (strcmp(downshifted, "server_port") == 0)
        ret_ptr = cgi_env.server_port;

    else if (strcmp(downshifted, "request_method") == 0)
        ret_ptr = cgi_env.request_method;

    else if (strcmp(downshifted, "path_translated") == 0)
        ret_ptr = cgi_env.path_translated;

    else if (strcmp(downshifted, "script_name") == 0)
        ret_ptr = cgi_env.script_name;

    else if (strcmp(downshifted, "query_string") == 0)
        ret_ptr = cgi_env.query_string;

    else if (strcmp(downshifted, "remote_host") == 0)
        ret_ptr = cgi_env.remote_host;

    else if (strcmp(downshifted, "remote_addr") == 0)
        ret_ptr = cgi_env.remote_addr;

    else if (strcmp(downshifted, "auth_type") == 0)
        ret_ptr = cgi_env.auth_type;

    else if (strcmp(downshifted, "remote_user") == 0)
        ret_ptr = cgi_env.remote_user;

    else if (strcmp(downshifted, "remote_ident") == 0)
        ret_ptr = cgi_env.remote_ident;

    else if (strcmp(downshifted, "content_type") == 0)
        ret_ptr = cgi_env.content_type;

    else if (strcmp(downshifted, "http_accept") == 0)
        ret_ptr = cgi_env.http_accept;

    else if (strcmp(downshifted, "http_user_agent") == 0)
        ret_ptr = cgi_env.http_user_agent;

    else if (strcmp(downshifted, "http_referer") == 0)
        ret_ptr = cgi_env.http_referer;

    else if (strcmp(downshifted, "path_info") == 0)
        ret_ptr = cgi_env.path_info;

  match_cgienv_exit:
    return (ret_ptr);
}
