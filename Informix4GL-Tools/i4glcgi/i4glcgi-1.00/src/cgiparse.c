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
 *       Title: cgiparse.c
 *      Sccsid: @(#)cgiparse.c	1.3	06/22/95	10:10:24 (c) Informix MIS/STG
 * Description: Esql/c functions for CGI interface
 * If the method_type is a GET and the QUERY_STRING environmental variable
 * is null or not defined, or if the method_type is a POST, this function
 * scans the standard input as a continuous string. If the standard input
 * is not null, this function first populates the QUERY_STRING environmental
 * variable. If the type is a POST it continues by breaking apart name=value
 * pairs into separate field values. Name entries just point the beginning
 * address of the name=value pairs. Pairs with no value (name=&) are turned
 * into NULL values. The number of pairs are returned. If the standard
 * input is null, a -1 is returned.
 *
 *      Author: Matthew Eichler, Systems Technology Group, MIS
 *        Date: May 25, 1995
 *
 ***************************************************************************
 */

#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include "cgiusr.h"

/* pointers to string space */
char       *encoded;
char       *decoded;
char       *name;
char       *value;

/*
 *=========================================================================*
 * Function Name  : cgi_parse()                                            *
 * Programmer     : Matthew Eichler                                        *
 * Created        : Wed May 31 12:54:03 PDT 1995 matthew                   *
 * Description    : Parses the query string passed to it into individual   *
 *                  form entries which are allocated into heap memory      *
 *                  as a linked list.  The name and value strings are      *
 *                  decoded (see cgi_decode) before placing them in the    *
 *                  list.                                                  *
 * Notes          : String space is allocated based on the maximum length  *
 *                  passed to it.  This is usually CONTENT_LENGTH from the *
 *                  CGI environment variable.                              *
 * Input(s)       : char *qstring (query string either read from stdin     *
 *                     or the value of the QUERY_STRING CGI var.),         *
 *                  int length (length of the query string)                *
 * Output(s)      : int (FALSE if successful, TRUE if unsuccessful)        *
 * Impact Globals : t_cgi_entry *entrylist_1st (first node in entry list,  *
 *                     use this to begin traversal through the list),      *
 *                  t_cgi_entry *entrlist_last (last node in entry list)   *
 *                  These will be set to NULLENTRY if unsuccessful or      *
 *                  no valid entries parsed.                               *
 *=========================================================================*
 * Revisions      :                                                        *
 *=========================================================================*
 */

int
cgi_parse(qstring, length)
     char       *qstring;
     int         length;
{
    int         parse_alloc();
    void        parse_free();
    t_cgi_entry *addentry();
    void        parse_entry();

    int         i = 0;
    int         j = 0;
    size_t      strsize = length * sizeof(char) + 1;
    t_cgi_entry *newentry = NULLENTRY;
    int         retval = FALSE;

    entrylist_1st = entrylist_last = NULLENTRY;

    /* allocate string space */
    if ((retval = parse_alloc(strsize)))
        goto cgi_parse_exit;

    for (; qstring[i] != NULL; i++)
        {

        memset(encoded, 0, strsize);
        memset(decoded, 0, strsize);

        for (j = 0; (qstring[i] != AMPERSAND) && (qstring[i] != NULL);
             j++, i++)
            encoded[j] = qstring[i];

        if (cgi_decode(decoded, encoded) == 0)
            break;

        if ((newentry = addentry()) == NULLENTRY)
            break;

        parse_entry(decoded);

        /* insert parsed entry into the list node */
        newentry->name = (char *) malloc(strlen(name) * sizeof(char) + 1);
        strcpy(newentry->name, name);
        newentry->value = (char *) malloc(strlen(value) * sizeof(char) + 1);
        strcpy(newentry->value, value);
        }

  cgi_parse_exit:
    parse_free();
    return (retval);
}

int
parse_alloc(s)
     size_t      s;
{
    int         retval = FALSE;

    /* allocate memory */
    if ((encoded = (char *) malloc(s)) == (char *) 0)
        {
        retval = TRUE;
        goto parse_alloc_exit;
        }
    if ((decoded = (char *) malloc(s)) == (char *) 0)
        {
        retval = TRUE;
        goto parse_alloc_exit;
        }
    if ((name = (char *) malloc(s)) == (char *) 0)
        {
        retval = TRUE;
        goto parse_alloc_exit;
        }
    if ((value = (char *) malloc(s)) == (char *) 0)
        {
        retval = TRUE;
        goto parse_alloc_exit;
        }

    /* initialize to null */
    memset(name, 0, s);
    memset(value, 0, s);

  parse_alloc_exit:
    return (retval);

}

void
parse_free()
{
    if (encoded != (char *) 0)
        free(encoded);
    if (decoded != (char *) 0)
        free(encoded);
    if (name != (char *) 0)
        free(encoded);
    if (value != (char *) 0)
        free(encoded);

    return;
}

t_cgi_entry *
addentry()
{
    t_cgi_entry *n = NULLENTRY;

    n = (t_cgi_entry *) malloc(sizeof(t_cgi_entry));
    if (n == NULLENTRY)
        return (NULLENTRY);
    n->next = NULLENTRY;

    /* add entry to end of list */
    if (entrylist_1st == NULLENTRY)
        entrylist_1st = entrylist_last = n;
    else if (entrylist_1st == entrylist_last)
        {
        entrylist_1st->next = n;
        entrylist_last = n;
        }
    else
        {
        entrylist_last->next = n;
        entrylist_last = n;
        }

  addentry_exit:
    return (n);

}

void
parse_entry(in)
     char       *in;
{
    int         i = 0;

    /* parse the name out */
    while ((in[i] != EQUALS) && (in[i] != NULL))
        {
        name[i] = in[i];
        i++;
        }

    name[i] = NULL;

    if (in[i] == NULL)
        return;                 /* value is empty */

    i++;

    strcpy(value, &in[i]);

    return;

}
