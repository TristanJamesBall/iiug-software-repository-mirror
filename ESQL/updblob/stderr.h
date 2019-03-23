/*
@(#)File:           stderr.h
@(#)Version:        6.1
@(#)Last changed:   91/12/15
@(#)Purpose:        Header file for standard error functions
@(#)Author:         J Leffler
*/

#ifndef STDERR_H
#define STDERR_H

#ifdef MAIN_PROGRAM
#ifndef lint
static char stderr_h[] = "@(#)stderr.h	6.1 91/12/15";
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

extern	char	*arg0;

#ifdef __STDC__

extern	void	err_report(int flags, int estat, char *string, ...);
extern	void	err_setcleanup(void (*func)());
extern	void	error(char *s1);
extern	void	error2(char *s1, char *s2);
extern	void	remark(char *s1);
extern	void	remark2(char *s1, char *s2);
extern	void	setarg0(char *arg0);
extern	void	stop(char *s1);
extern	void	usage(char *s1);

#else

/* VARARGS */
extern	void	err_report();
extern	void	err_setcleanup();
extern	void	error();
extern	void	error2();
extern	void	remark();
extern	void	remark2();
extern	void	setarg0();
extern	void	stop();
extern	void	usage();

#endif /* __STDC__ */

#endif /* STDERR_H */
