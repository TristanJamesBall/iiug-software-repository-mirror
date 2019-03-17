/*
@(#)File:           $RCSfile: stderr.h,v $
@(#)Version:        $Revision: 6.8 $
@(#)Last changed:   $Date: 1997/04/29 11:47:03 $
@(#)Purpose:        Header file for standard error functions
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1989-93,1996-97
@(#)Product:        JLSS Informix Administration Tools Version 2 (1997-05-12)
*/

#ifndef STDERR_H
#define STDERR_H

#ifdef MAIN_PROGRAM
#ifndef lint
static const char stderr_h[] = "$Id: stderr.h,v 6.8 1997/04/29 11:47:03 johnl Exp $";
#endif
#endif

/* -- Definitions for error handling */

#define ERR_STAT	(1)			/* Default exit status     */

#define ERR_COMM	(0x01)		/* Print message on stderr */
#define ERR_USAGE	(0x02)		/* Print usage   on stderr */
#define ERR_EXIT	(0x04)		/* Exit  -- do not return  */
#define ERR_ABORT	(0x08)		/* Abort -- do not return  */
#define ERR_FLUSH	(0x10)		/* Flush stdout            */

/* -- Standard combinations of flags */

#define ERR_USE	(ERR_USAGE|ERR_EXIT|ERR_FLUSH)
#define ERR_REM	(ERR_COMM|ERR_FLUSH)
#define ERR_ERR	(ERR_COMM|ERR_EXIT|ERR_FLUSH)
#define ERR_ABT	(ERR_COMM|ERR_ABORT|ERR_FLUSH)

/* -- Global definitions */

extern const char *getarg0(void);

extern void err_report(int flags, int estat, const char *string, ...);
extern void error(const char *s1);
extern void error2(const char *s1, const char *s2);
extern void remark(const char *s1);
extern void remark2(const char *s1, const char *s2);
extern void setarg0(const char *argv0);
extern void stop(const char *s1);
extern void usage(const char *s1);
extern void version(const char *s1, const char *s2);

#endif /* STDERR_H */
