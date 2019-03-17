/*
@(#)File:            $RCSfile: clnpath.h,v $
@(#)Version:         $Revision: 1.2 $
@(#)Last changed:    $Date: 1997/02/04 14:51:05 $
@(#)Purpose:         Prototypes for path cleaning routines
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1995,1997
@(#)Product:         JLSS Informix Administration Tools Version 2 (1997-05-12)
*/

/*TABSTOP=4*/

#ifndef CLNPATH_H
#define CLNPATH_H

#ifdef MAIN_PROGRAM
#ifndef lint
static const char clnpath_h[] = "$Id: clnpath.h,v 1.2 1997/02/04 14:51:05 johnl Exp $";
#endif	/* lint */
#endif	/* MAIN_PROGRAM */

extern void clnpath(char *path);
extern void clnpath2(char *path);

#endif	/* CLNPATH_H */
