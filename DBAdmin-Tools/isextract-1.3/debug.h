/*
@(#)File:            $RCSfile: debug.h,v $
@(#)Version:         $Revision: 3.1 $
@(#)Last changed:    $Date: 1999/09/13 06:11:33 $
@(#)Purpose:         Definitions for the debugging system
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1990-93,1997-99
@(#)Product:         :PRODUCT:
*/

#ifndef DEBUG_H
#define DEBUG_H

/* -- Macro Definitions	*/

/*
** Usage:  TRACE((level, fmt, ...))
** "level" is the debugging level which must be operational for the output
** to appear. "fmt" is a printf format string. "..." is whatever extra
** arguments fmt requires (possibly nothing).
*/
#ifdef DEBUG
#define TRACE(x)	db_print x
#else
#define TRACE(x)	((void)0)
#endif /* DEBUG */

/* -- Declarations */

#ifndef lint
#ifdef DEBUG
/*@unused@*/
static const char _debug_enabled[] = "@(#)*** DEBUG ***";
#endif /* DEBUG */

#ifdef MAIN_PROGRAM
/*@unused@*/
static const char debug_h[] = "@(#)$Id: debug.h,v 3.1 1999/09/13 06:11:33 jleffler Exp jleffler $";
#endif /* MAIN_PROGRAM */
#endif /* lint */

#include <stdio.h>

extern int      db_getdebug(void);
extern int      db_newindent(void);
extern int      db_oldindent(void);
extern int      db_setdebug(int level);
extern int      db_setindent(int i);
extern void     db_print(int level, const char *fmt,...);
extern void     db_setfilename(const char *fn);
extern void     db_setfileptr(FILE *fp);
extern FILE    *db_getfileptr(void);

/* Semi-private function */
extern const char *db_indent(void);

/**************************************\
** MULTIPLE DEBUGGING SUBSYSTEMS CODE **
\**************************************/

/*
** Usage:  MDTRACE((subsys, level, fmt, ...))
** "subsys" is the debugging system to which this statement belongs.
** The significance of the subsystems is determined by the programmer,
** except that the functions such as db_print refer to subsystem 0.
** "level" is the debugging level which must be operational for the
** output to appear. "fmt" is a printf format string. "..." is
** whatever extra arguments fmt requires (possibly nothing).
*/
#ifdef DEBUG
#define MDTRACE(x)	db_mdprint x
#else
#define MDTRACE(x)	((void)0)
#endif /* DEBUG */

extern int      db_mdgetdebug(int subsys);
extern int      db_mdparsearg(char *arg);
extern int      db_mdsetdebug(int subsys, int level);
extern void     db_mdprint(int subsys, int level, const char *fmt,...);
extern void     db_mdsubsysnames(char const * const *names);

#endif	/* DEBUG_H */
