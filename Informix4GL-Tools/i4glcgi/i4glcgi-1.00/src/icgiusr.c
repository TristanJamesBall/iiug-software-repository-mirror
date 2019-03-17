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
 *       Title: icgiusr.c
 *      Sccsid: @(#)icgiusr.c	1.4	06/22/95	U% (c) Informix MIS/STG
 * Description: Definition of user C functions for CGI interface
 *      Author: William H Grant, Systems Technology Group, MIS
 *        Date: May 26, 1995
 *
 ***************************************************************************
 */

/***************************************************************************
 *
 * This table is for user-defined C functions.
 * Each initializer has the form:
 *	"name", name, nargs,
 * Variable # of arguments:
 *	set nargs to -(maximum # args)
 * Be sure to declare name before the table and to leave the
 * line of 0's at the end of the table.
 * Example:
 *	You want to call your C function named "mycfunc" and it expects
 *	2 arguments.  You must declare it:
 *		int mycfunc();
 *	and then insert an initializer for it in the table:
 *		"mycfunc", mycfunc, 2,
 *
 ***************************************************************************
 */

#include "tools/fgicfunc.h"
#include "cgiusr.h"

/***************************************************************************
 * Data structures
 ***************************************************************************
 */

/***************************************************************************
 * This structure is a link list of POST type form arguments. The maximum
 * length of the "value" variable should be 32 K to preclude Informix-4GL
 * allocation problems with earlier versions.
 ***************************************************************************
 */

t_cgi_entry *icgi_entrylist_1st;
t_cgi_entry *icgi_entrylist_last;
t_cgi_env   icgi_cgi_env;

/***************************************************************************
 * Unix prototype declarations
 ***************************************************************************
 */

int         i4gl_setenv();      /* sets environmental variables */
int         i4gl_setuid();      /* change a new user for db permissions */
int         i4gl_tmpfile();     /* Returns a unique /usr/tmp file name */
int         i4gl_getpid();      /* return current pid */
int         i4gl_access();      /* check access of file or directory */
int         i4gl_pwd();         /* return current working directory */
int         i4gl_cd();          /* change working directory */
int         i4gl_chmod();       /* change file or directory permissions */
int         i4gl_rm();          /* remove a file */

/***************************************************************************
 * Common Gateway Interface (CGI) prototype declarations
 ***************************************************************************
*/

int         icgi_start();       /* prepare program for CGI */
int         icgi_setenv();      /* sets CGI environmental variables */
int         icgi_getvalue();    /* returns value from link list */
int         icgi_encode();      /* CGI encodes a string */
int         icgi_decode();      /* CGI decodes a string */
int         icgi_free();        /* free link list and instring */
int         icgi_construct();   /* constructs a where clause from table */
int         icgi_mimetype();    /* prints the mime header to standard out */
int         icgi_print_text();  /* prints string to stdout */
int         icgi_print_blob();  /* fwrites blob to stdout */

/***************************************************************************
 * Informix 4GL User Defined C-Functions
 ***************************************************************************
*/

cfunc_t     usrcfuncs[] =
{
    "i4gl_setenv", i4gl_setenv, 1,
    "i4gl_setuid", i4gl_setuid, 1,
    "i4gl_getpid", i4gl_getpid, 0,
    "i4gl_access", i4gl_access, 2,
    "i4gl_pwd", i4gl_pwd, 0,
    "i4gl_cd", i4gl_cd, 1,
    "i4gl_chmod", i4gl_chmod, 2,
    "i4gl_rm", i4gl_rm, 1,
    "i4gl_tmpfile", i4gl_tmpfile, 0,
    "icgi_start", icgi_start, 0,
    "icgi_setenv", icgi_setenv, 1,
    "icgi_getvalue", icgi_getvalue, 1,
    "icgi_encode", icgi_encode, 1,
    "icgi_decode", icgi_decode, 1,
    "icgi_free", icgi_free, 0,
    "icgi_construct", icgi_construct, 1,
    "icgi_mimetype", icgi_mimetype, 1,
    "icgi_print_text", icgi_print_text, 1,
    "icgi_print_blob", icgi_print_blob, 2,
    0, 0, 0
};
