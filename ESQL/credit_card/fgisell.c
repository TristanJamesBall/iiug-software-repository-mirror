/***************************************************************************
 *
 * fgisell.c    Guy St-Amant
 * This code is modified from Informix doc.
 * This table is for user-defined C functions.
 *
 * Each initializer has the form:
 *
 *	"name", name, nargs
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
 *		"mycfunc", mycfunc, 2
 *
 ***************************************************************************
 */

#include "fgicfunc.h"

int makepas();
int numit();
int tempname();
int get_env();
int chk_file();
int credit_chk();

cfunc_t usrcfuncs[] =
    {
    "chk_file", chk_file, 1,
    "credit_chk",credit_chk, 8,
    0, 0, 0
    };

