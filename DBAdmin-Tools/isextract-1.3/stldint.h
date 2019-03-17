/*
@(#)File:            $RCSfile: stldint.h,v $
@(#)Version:         $Revision: 1.4 $
@(#)Last changed:    $Date: 2000/05/30 18:58:17 $
@(#)Purpose:         C-ISAM Compatible load and store functions
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1997,2000
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#ifndef STLDINT_H
#define STLDINT_H

#ifdef MAIN_PROGRAM
#ifndef lint
static const char stldint_h[] = "@(#)$Id: stldint.h,v 1.4 2000/05/30 18:58:17 jleffler Exp $";
#endif	/* lint */
#endif	/* MAIN_PROGRAM */

#ifdef HAVE_CONFIG_H
#include "config.h"
#endif /* HAVE_CONFIG_H */

#include <stddef.h>		/* size_t */
#include "decimal.h"	/* struct decimal */

#ifndef JLSS_ULONG_TYPE		/* Legacy only */
typedef unsigned long Ulong;
#define JLSS_ULONG_TYPE
#endif

#ifndef JLSS_USHORT_TYPE		/* Legacy only */
typedef unsigned short Ushort;
#define JLSS_USHORT_TYPE
#endif

/* Old-fashioned C-ISAM compatibility functions */
extern Ushort ldint(register char *s);
extern Ulong  ldlong(register char *s);
extern void   stint(register short int i, register char *s);
extern void   stlong(register long int l, register char *s);

/* Spiffy new code (in 2000-05-30) */

#define IX_SINT2_NULL	((Sint2)0x8000)
#define IX_SINT4_NULL	((Sint4)0x80000000)

#ifndef NO_EIGHTBYTE_INTEGERS
#define IX_SINT8_NULL	((Sint8)0x8000000000000000)
#endif /* NO_EIGHTBYTE_INTEGERS */

#if defined(HAVE_INTTYPES_H)

typedef int8_t  Sint1;
typedef int16_t Sint2;
typedef int32_t Sint4;
#ifndef NO_EIGHTBYTE_INTEGERS
typedef int64_t Sint8;
#endif /* NO_EIGHTBYTE_INTEGERS */

typedef uint8_t  Uint1;
typedef uint16_t Uint2;
typedef uint32_t Uint4;
#ifndef NO_EIGHTBYTE_INTEGERS
typedef uint64_t Uint8;
#endif /* NO_EIGHTBYTE_INTEGERS */

#elif defined(HAVE_64BIT_LONG)

/* 64-bit platforms with 32-bit int */
/*
#if sizeof(int) != 4
error sizeof(int) != 4
#endif
*/

typedef signed char  Sint1;
typedef signed short Sint2;
typedef signed int   Sint4;
typedef signed long  Sint8;

typedef unsigned char  Uint1;
typedef unsigned short Uint2;
typedef unsigned int   Uint4;
typedef unsigned long  Uint8;

#else

/* 32-bit platforms with 64-bit long long */

typedef signed char  Sint1;
typedef signed short Sint2;
typedef signed long  Sint4;
#ifndef NO_EIGHTBYTE_INTEGERS
typedef signed long long Sint8;
#endif /* NO_EIGHTBYTE_INTEGERS */

typedef unsigned char  Uint1;
typedef unsigned short Uint2;
typedef unsigned long  Uint4;
#ifndef NO_EIGHTBYTE_INTEGERS
typedef unsigned long long Uint8;
#endif /* NO_EIGHTBYTE_INTEGERS */

#endif

/* New-fangled C-ISAM non-compatible functions */
extern Sint1 ld_sint1(register const char *s);
extern Sint2 ld_sint2(register const char *s);
extern Sint4 ld_sint4(register const char *s);
extern Uint1 ld_uint1(register const char *s);
extern Uint2 ld_uint2(register const char *s);
extern Uint4 ld_uint4(register const char *s);

extern void  st_sint1(register Sint1 i, register char *s);
extern void  st_sint2(register Sint2 i, register char *s);
extern void  st_sint4(register Sint4 i, register char *s);
extern void  st_uint1(register Uint1 i, register char *s);
extern void  st_uint2(register Uint2 i, register char *s);
extern void  st_uint4(register Uint4 i, register char *s);

#ifndef NO_EIGHTBYTE_INTEGERS
extern Sint8 ld_sint8(register const char *s);
extern Uint8 ld_uint8(register const char *s);
extern void  st_sint8(register Sint8 i, register char *s);
extern void  st_uint8(register Uint8 i, register char *s);
#endif /* NO_EIGHTBYTE_INTEGERS */

extern double ld_double(const char *p);
extern double ld_double_null(const char *cptr, short *nullflag);
extern float ld_float(const char *p);
extern float ld_float_null(const char *cptr, short *nullflag);
extern size_t ld_char(const char *from, size_t size, char *to);

extern void st_char(const char *from, char *to, size_t size);
extern void st_double(double dval, char *p);
extern void st_double_null(double dval, char *ptr, short nullflag);
extern void st_float(float fval, char *p);
extern void st_float_null(float fval, char *ptr, short nullflag);

extern int ld_decimal(const char *cp, int len, struct decimal *np);
extern void st_decimal(const struct decimal *np, char *cp, int len);

#endif	/* STLDINT_H */
