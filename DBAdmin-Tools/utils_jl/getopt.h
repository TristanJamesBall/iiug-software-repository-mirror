/*
@(#)File:            $RCSfile: getopt.h,v $
@(#)Version:         $Revision: 1.8 $
@(#)Last changed:    $Date: 1997/05/07 10:17:05 $
@(#)Purpose:         Declarations for GETOPT(3) and GETSUBOPT(3)
@(#)Author:          J Leffler
@(#)Copyright:       JLSS (C) 1992-93,1996-97
@(#)Product:         JLSS Informix Administration Tools Version 2 (1997-05-12)
*/

#ifndef GETOPT_H
#define GETOPT_H

/*
** GNU getopt provides facilities not available in standard getopt.
** Specifically, it will reorder all option arguments before all non-option
** arguments, and it can also handle optional arguments (must be attached
** to option letter) and it can be told to return all arguments in order,
** with a value of '\0' indicating a file option...
** It has a different interface from standard getopt -- the second argument
** is not const.
*/

extern int      optopt;
extern int      opterr;
extern int      optind;
extern char    *optarg;

extern int      getopt(int argc, char *const*argv, const char *opts);
extern int      getsubopt(char **opt, char *const*names, char **value);
extern int      gnu_getopt(int argc, char **argv, const char *opts);

#ifndef GETOPT
#ifdef USE_GNU_GETOPT
#define GETOPT(argc, argv, opts)	gnu_getopt(argc, argv, opts)
#else
#define GETOPT(argc, argv, opts)	getopt(argc, argv, opts)
#endif /* USE_GNU_GETOPT */
#endif /* GETOPT */

#endif	/* GETOPT_H */
