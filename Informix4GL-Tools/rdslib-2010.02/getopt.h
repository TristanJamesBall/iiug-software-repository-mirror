/*
@(#)File:           $RCSfile: getopt.h,v $
@(#)Version:        $Revision: 2010.1 $
@(#)Last changed:   $Date: 2010/03/14 04:30:17 $
@(#)Purpose:        Declarations for GETOPT(3) and GETSUBOPT(3)
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1992-93,1996-2000,2003,2006,2008,2010
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

#ifndef GETOPT_H
#define GETOPT_H

#ifdef MAIN_PROGRAM
#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_getopt_h[] = "@(#)$Id: getopt.h,v 2010.1 2010/03/14 04:30:17 jleffler Exp $";
#endif /* lint */
#endif /* MAIN_PROGRAM */

#ifdef HAVE_CONFIG_H
#include "config.h"
#endif /* HAVE_CONFIG_H */

/* Note that POSIX says getopt() returns -1 rather than EOF */
#include <stdio.h>  /* Declares getopt() and getsubopt() on Solaris 7, 8 */
#ifdef HAVE_UNISTD_H
#include <unistd.h> /* Declares getopt() under SUS v3 aka POSIX 1003.1 2001 */
#endif /* HAVE_UNISTD_H */
#include <stdlib.h> /* Declares getsubopt() under SUS v3 aka POSIX 1003.1 2001 */

/* MS Visual Studio 2008 Express does not include getopt() or getsubopt() */
#ifdef _MSC_VER     /* Used by MS VS 2008 Express in <sys/stat.h> */
#if !defined(HAVE_GETOPT) || !defined(HAVE_GETSUBOPT)
#undef USE_JLSS_GETOPT
#define USE_JLSS_GETOPT
#endif /* !HAVE_GETOPT || !HAVE_GETSUBOPT */
#endif /* _MSC_VER */

/*
** GNU getopt (and JLSS getopt, which is built on an ancient GNU getopt)
** provides facilities not available in standard getopt.
** Specifically, it will reorder all option arguments before all non-option
** arguments unless the environment variable POSIXLY_CORRECT is
** defined.  It can also handle optional arguments, which must be attached
** to option letter on the command line, indicated by two colons after the
** option letter.  It can be told to return all arguments in order, with a
** value of '\0' indicating a file option by starting the options string
** with a '-'.  It also has a different interface from standard getopt
** because the second (argv) argument is not const.
*/

#ifdef USE_JLSS_GETOPT
#define GETOPT(argc, argv, opts)    jlss_getopt(argc, argv, opts)
#define opterr  jlss_opterr
#define optind  jlss_optind
#define optarg  jlss_optarg
#define optopt  jlss_optopt
#else
#define GETOPT(argc, argv, opts)    getopt(argc, argv, opts)
#endif /* USE_JLSS_GETOPT */

#ifdef USE_JLSS_GETSUBOPT
#define GETSUBOPT(argc, argv, opts) jlss_getsubopt(argc, argv, opts)
#else
#define GETSUBOPT(argc, argv, opts) getsubopt(argc, argv, opts)
#endif /* USE_JLSS_GETSUBOPT */

extern int      optopt;
extern int      opterr;
extern int      optind;
extern char    *optarg;

/*
** Declaring either getopt() or getsubopt() has proven incredibly
** problematic, with varying alternative headers declaring them with
** varying feature test macros and with varying degrees of constness
** in the arguments, so only do it if explicitly requested to do so.
*/
#ifdef DECLARE_GETOPT
extern int getopt(int argc, char *const*argv, const char *opts);
#endif /* DECLARE_GETOPT */
#ifdef DECLARE_GETSUBOPT
extern int getsubopt(char **opt, char *const*names, char **value);
#endif /* DECLARE_GETSUBOPT */

extern int jlss_getsubopt(char **opt, char const*const*names, char **value);
extern int jlss_getopt(int argc, char **argv, const char *opts);

#endif /* GETOPT_H */
