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

int openfile();
int readchar();
int readline();
int writechar();
int writeline();
int closefile();
int tmpfilename();
int getprocid();
int getpprocid();
int statfile();
int deletefile();
int createfile();
int purgefile();
int fileseek();
int renamefile();
int filetell();
int upshift();
int downshift();


cfunc_t usrcfuncs[] = 
    {
    "openfile", openfile, 2,
    "readchar", readchar, 1,
    "readline", readline, 1,
    "writechar", writechar, 2,
    "writeline", writeline, 4,
    "closefile", closefile, 1,
    "tmpfilename", tmpfilename, 2,
    "getprocid", getprocid, 0,
    "getpprocid", getpprocid, 0,
    "statfile", statfile, 1,
    "deletefile", deletefile, 1,
    "createfile", createfile, 1,
    "purgefile", purgefile, 1,
    "fileseek", fileseek, 3,
    "renamefile", renamefile, 2,
    "filetell", filetell, 1,
    0, 0, 0
    };
