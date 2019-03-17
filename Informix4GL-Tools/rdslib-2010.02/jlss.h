/*
@(#)File:           $RCSfile: jlss.h,v $
@(#)Version:        $Revision: 2010.1 $
@(#)Last changed:   $Date: 2010/05/16 21:11:13 $
@(#)Purpose:        JLSS Library Functions
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1997-2001,2003-05,2008-10
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

#ifndef JLSS_H
#define JLSS_H

#ifdef MAIN_PROGRAM
#ifndef lint
static const char jlss_h[] = "@(#)$Id: jlss.h,v 2010.1 2010/05/16 21:11:13 jleffler Exp $";
#endif /* lint */
#endif /* MAIN_PROGRAM */

#ifdef HAVE_CONFIG_H
#include "config.h"
#endif /* HAVE_CONFIG_H */

#include <stdio.h>
#include <sys/types.h>  /* mode_t */

/* memmem() -- search for byte pattern in memory */
/* m1, l1: Block to be searched; m2, l2: Pattern to be searched for */
extern const void *memmem(const void *m1, size_t l1, const void *m2, size_t l2);

/* Open temporary file via mkstemp() - read/write - name ends XXXXXX */
extern FILE *fmkstemp(char *name); 
/* Open file or quit on failure */
extern FILE *efopen(const char *name, const char *mode);
/* Case-insensitive string search */
extern const char *cistrstr(const char *s1, const char *s2);
/* Case-insensitive string compare */
extern int  cistrcmp(const char *s1, const char *s2);
/* Case-insensitive length-limited string compare */
extern int  cistrncmp(const char *s1, const char *s2, size_t len);

/* Destructively convert string into tokens */
extern int tokenise(char *str, char *sep, char **token, int maxtok, int nulls);
/* Copy contents of file1 to file2 */
extern void fcopy(FILE *f1, FILE *f2);
/* Read line of data - prefix avoids conflict with POSIX 2008 getline() */
extern int jlss_getline(FILE *fp, char *buffer, size_t buflen);

/* strncpy() except for argument order and guaranteed null terminated */
/* Argument order is different to ensure you call the function you mean! */
extern void nstrcpy(char *dst, size_t sz, const char *src);

/* Concatenate variable number of strings */
extern char *vstrcpy(char *dst, int n, ...);

/* Concatenate variable number of strings into sized target string */
extern char *nvstrcpy(char *tgt, size_t sz, int n, ...);

/* Case-convert strings in situ.  Return pointer to terminal null character */
extern char *strupper(char *s);
extern char *strlower(char *s);

/* Test for prefix of string */
extern int strprefix(const char *prefix, const char *str);

/* Capitalize first character; convert rest to lower case */
extern char *strcapital(char *s);

/* Insert string t in front of string s in string s */
extern char *strinsert(char *s, const char *t);

/* Create all directories in path */
extern int mkpath(const char *path, mode_t mode);

/* Convert C String Literal in (str..end] (excluding surrounding quotes) */
/* to string, returning length of string, or -1 if conversion error, or */
/* -2 if there is not enough room for the output */
extern int cstrlit_str(const char *str, const char *end, char *buffer, size_t buflen);
/* Convert C Character Literal in (str..end] (excluding surrounding quotes) */
/* to character, returning converted char or -1 if string is invalid. */
/* If non-null, eptr is set to first non-converted (or non-convertible) character */
extern int cstrlit_chr(const char *str, const char *end, char const ** const eptr);

/* Convert character to C Character Literal. */
/* buffer[0] = '\0' if there isn't enough room in buffer */
extern void chr_cstrlit(unsigned char c, char *buffer, size_t buflen);
/* Convert string to C String Literal */
extern void str_cstrlit(const char *str, char *buffer, size_t buflen);

/* Convert character [0-9a-zA-Z] to digit in given base (2-36), */
/* returning -1 for invalid bases and characters. */
extern int basedigit(char c, int base);

/* JLSS-specific variant on basename() */
extern const char *jlss_basename(const char *s);
/* JLSS-specific variant on dirname().  Not thread-safe. */
/* It allocates but never frees memory (without leaking). */
extern const char *jlss_dirname(const char *s);

#endif /* JLSS_H */
