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

#include "fgicfunc.h"

int isnumeric();
int strchar();
int preclip();
int re_start(), re_match(), re_sub(), re_end();
int makelist();
int add2list();
int push2list();
int isonlist();
int del1stonlist();
int startlist();
int nextlist();
int listsize();
int unmakelist();
int qlnode2rec(), mkqlist(), del1stonqlist(), startqlist(), nextqlist();
int unmakeqlist();
int fopen_if(), fclose_if(), fgetline(), mktmpf(), fdelete(), faccess();
int fputline();
int filesize();
int system_if();
int getpid_if();
int delzero();
int chk_allocarea(), get_allocarea(), set_allocarea(), log_allocarea();
int clr_allocarea();

cfunc_t usrcfuncs[] = 
    {
    /* utility */
    "isnumeric", isnumeric, 1,
    "strchar", strchar, 2,
    "preclip", preclip, 1,

    "re_start", re_start, 1,
    "re_match", re_match, 2,
    "re_sub", re_sub, 2,
    "re_end", re_end, 1,

    "makelist", makelist, 0,
    "unmakelist", unmakelist, 1,
    "add2list", add2list, 2,
    "push2list", push2list, 2,
    "isonlist", isonlist, 2,
    "del1stonlist", del1stonlist, 1,
    "startlist", startlist, 1,
    "nextlist", nextlist, 1,
    "listsize", listsize, 1,

    "qlnode2rec", qlnode2rec, 1,
    "mkqlist", mkqlist, 1,
    "del1stonqlist", del1stonqlist, 1,
    "startqlist", startqlist, 1,
    "nextqlist", nextqlist, 1,
    "unmakeqlist", unmakeqlist, 1,

    "fopen", fopen_if, 2,
    "fclose", fclose_if, 1,
    "fgetline", fgetline, 2,
    "fputline", fputline, 2,
    "mktmpf", mktmpf, 0,
    "fdelete", fdelete, 1,
    "faccess", faccess, 1,
    "filesize", filesize, 1,
    "system", system_if, 1,
    "getpid", getpid_if, 0,

    "delzero", delzero, 1,

    /* misc application specific */
    "chk_allocarea", chk_allocarea, 0,
    "get_allocarea", get_allocarea, 0,
    "set_allocarea", set_allocarea, 1,
    "log_allocarea", log_allocarea, 1,
    "clr_allocarea", clr_allocarea, 0,
    0, 0, 0
    };
