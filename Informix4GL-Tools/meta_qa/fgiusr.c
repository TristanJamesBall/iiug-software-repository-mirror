/***************************************************************************
 * @(#) fgiusr.c 1.1.1.7 00/10/05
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
 *
 *  Title:	fgiusr.c
 *  Sccsid:	@(#)fgiusr.c	7.2	7/8/90  13:50:19
 *  Description:
 *		definition of user C functions
 *
 ***************************************************************************
 */

/***************************************************************************
 *
 * This table is for user-defined C functions.
 *
 * Each initializer has the form:
 *
 *	"name", name, nargs,
 *
 * Variable # of arguments:
 *
 *	set nargs to -(maximum # args)
 *
 * Be sure to declare name before the table and to leave the
 * line of 0's at the end of the table.
 *
 * Example:
 *
 *	You want to call your C function named "mycfunc" and it expects
 *	2 arguments.  You must declare it:
 *
 *		int mycfunc();
 *
 *	and then insert an initializer for it in the table:
 *
 *		"mycfunc", mycfunc, 2,
 *
 ***************************************************************************
 */

/***************************************************************************
 * Refer to 4glaccess.c
 */

#include "fgicfunc.h"

int _run();
int get_my_pid();
int check_pid();
int get_tmp_name();
int get_env_var();
int open_ascii();
int open_ascii_a();
int open_ascii_w();
int read_ascii();
int write_ascii();
int close_ascii();
int open_file();
int read_file();
int write_file();
int close_file();
int getexp();

cfunc_t usrcfuncs[] = 
    {
    "_run", _run, 1,
    "get_my_pid", get_my_pid, 0,
    "check_pid", check_pid, 1,
    "get_tmp_name", get_tmp_name, 1,
    "get_env_var", get_env_var, 1,
    "open_ascii", open_ascii, 1,
    "open_ascii_a", open_ascii_a, 1,
    "open_ascii_w", open_ascii_w, 1,
    "read_ascii", read_ascii, 0,
    "write_ascii", write_ascii, 1,
    "close_ascii", close_ascii, 0,
    "open_file", open_file, 2,
    "read_file", read_file, 1,
    "write_file", write_file, 2,
    "close_file", close_file, 1,
    "getexp", getexp, 2,
    0, 0, 0
    };
