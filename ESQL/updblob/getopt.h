/*
@(#)File:            getopt.h
@(#)Version:         1.1
@(#)Last changed:    92/03/23
@(#)Purpose:         Definitions for GETOPT(3)
@(#)Author:          J Leffler
@(#)Copyright:       JLSS (C) 1992
*/

#ifndef GETOPT_H
#define GETOPT_H

extern int      optopt;
extern int      opterr;
extern int      optind;
extern char    *optarg;

#ifdef __STDC__
extern int      getopt(int argc, char **argv, char *opts);
#else
extern int      getopt();
#endif	/* __STDC__ */

#endif	/* GETOPT_H */
