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
 *      Sccsid: @(#)cgistart.c	1.6 07/06/95 12:14:16 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 *              does all the work of getting the form entries
 *              from CGI
 *      Author: Matthew Eichler, Systems Technology Group, MIS
 *        Date: May 25, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#define _MAINMODULE_
#include "cgiusr.h"

/*
 *=========================================================================*
 * Function Name  : cgi_start()                                            *
 * Programmer     : Matthew Eichler, William Grant                         *
 * Created        : Wed May 31 13:37:06 PDT 1995 matthew                   *
 * Description    : Does all the work of determining the request type,     *
 *                  reading stdin if necessary, and parsing/decoding the   *
 *                  form entries into a list                               *
 * Notes          : see cgi_getenv(), cgi_method(), cgi_parse()            *
 *                  POST, HEAD and GET request methods are supported,      *
 *                  PUT and DELETE are not.                                *
 * Input(s)       : NONE                                                   *
 * Output(s)      : int (FALSE if successful, TRUE if unsuccessful)        *
 * Impact Globals : NONE                                                   *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

int
cgi_start()
{
    static int  done = FALSE;
    int         method = 0;
    int         content_length = 0;

    char       *qstring = (char *) 0;

	/*
	 * if cgi_start has already been run, 
	 * exit right away
	 */
	if ( done == TRUE )
	  return(FALSE);

    /*
     *********************************************************************
     * populate environmental variables as required and populate the
     * cgi_env record structure
     *********************************************************************
     */

    if (cgi_getenv(&cgi_env) != 0)
        return (TRUE);

  /**************************************************************************
   * Test to see if the appropriate variables have been set. If not return an
   * error to the calling program. Otherwise set the length variable.
   **************************************************************************
   */

    if ((method = cgi_method(&cgi_env)) == REQUEST_BAD)
        return (TRUE);

    /*
     * convert CONTENT_LENGTH variable into an int
     * Zero is OK, don't need to continue
     */

    content_length = (NULL==cgi_env.content_length ? 
                      0 : atoi(cgi_env.content_length));

    if (content_length <= 0)
        return (FALSE);

    switch (method)
        {

        case REQUEST_HEAD:
        case REQUEST_GET:

    /**********************************************************
     * If content_type is a GET or HEAD, use QUERY_STRING
     **********************************************************
     */
            if ((qstring = cgi_env.query_string) == (char *) 0)
                return (TRUE);
            break;

        case REQUEST_POST:

    /*********************************************************
     * if the request_method is POST, use stdin
     *********************************************************
     */

            if ((qstring = cgi_getstdin(content_length)) == (char *) 0)
                return (TRUE);
            break;

        case REQUEST_PUT:      /* not supported */
        case REQUEST_DELETE:   /* not supported */
        default:

            return (TRUE);

        }

    /*
     *************************************************************
     * populate the form record link list, decoding as necessary
     * only if the query string has something in it
     *************************************************************
     */

    if (qstring[0] != NULL)
        {

        if (cgi_parse(qstring, content_length))
            return (TRUE);

        if (method == REQUEST_POST)
            free(qstring);
        }

  cgistart_exit:
	done = TRUE;
    return (FALSE);

}
