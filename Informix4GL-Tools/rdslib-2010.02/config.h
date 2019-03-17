/*
@(#)File:           $RCSfile: config.h,v $
@(#)Version:        $Revision: 1.22 $
@(#)Last changed:   $Date: 2010/08/31 20:10:42 $
@(#)Purpose:        Generic System Configuration File
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-93,1995-99,2003,2010
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

#ifndef CONFIG_H
#define CONFIG_H

#ifdef MAIN_PROGRAM
#ifndef lint
const char jlss_id_config_h[] = "@(#)$Id: config.h,v 1.22 2010/08/31 20:10:42 jleffler Exp $";
#endif /* lint */
#endif /* MAIN_PROGRAM */

/* Even with an ANSI mode compiler, we want to be able to use POSIX.1 facilities */
#define _POSIX_SOURCE 1

/**************************\
** PRE-CONFIGURED SYSTEMS **
\**************************/

/*
**  Choose one of the pre-configured systems if possible.
**  If not, create a new configuration for your system and
**  assign a new number to your system, distinct from any other system.
**  Do not forget to adjust __JLSS_SYS_MAX__
*/

#define XENIX		1
#define SUNOS_3		2
#define SUNOS_4		3
#define USG_SVR3	4
#define PYRAMID		5
#define TOWER_32	6
#define M68030		7
#define I386_IX		8
#define HPUX_8		9
#define AIX			10
#define SOLARIS_2x	11
#define DYNIX		12
#define LINUX_GLIBC21		13
#define MACOSX      14

/****************************\
** CONFIGURATION DEFINITION **
\****************************/

#define __JLSS_SYS_MIN__	1
#define __JLSS_SYS_MAX__	14
#define __JLSS_UNKNOWN__	-1	/* Not known whether feature is available */
#define __JLSS_PRESENT__	1	/* Feature is known to be available       */
#define __JLSS_MISSING__	0	/* Feature is known to be unavailable     */

#if SYSTEM <= __JLSS_SYS_MIN__ || SYSTEM > __JLSS_SYS_MAX__
You have not set the value of SYSTEM
#endif

/***********************************************************************\
**      RECOGNISED FEATURES PECULIAR TO THE SYSTEMS IDENTIFIED         **
*************************************************************************
** A feature is defined as __JLSS_UNKNOWN__ if no port has been made   **
** to the O/S since the feature was recognised.  A feature is define   **
** as __JLSS_MISSING__ if it is known that the O/S does not require    **
** the patch defined by the feature.  This is apt to lead to double    **
** negatives in the logic: #define NO_STRCHR __JLSS_MISSING__ means    **
** that the routines strchr and strrchr are present on the system.     **
** A feature is defined as __JLSS_PRESENT__ if the O/S requires the    **
** feature to be fixed by the mechanisms in this file.                 **
*************************************************************************
** If there is no predefined system for your machine, build a new      **
** definition by copying the closest available definition and making   **
** the appropriate changes.                                            **
*************************************************************************
** AR_BINARY      -- if archives use 2-byte magic number, not string   **
** AR_ASCII       -- if archives use string magic number, not binary   **
** NO_SEEK_SET    -- SEEK_SET, SEEK_CUR, SEEK_END not in stdio.h       **
** NO_STRCHR      -- if strchr(3) is not a standard library function   **
** NO_STRDUP      -- if strdup(3) is not a standard library function   **
** NO_UCHAR       -- if uchar is not defined/typedef'd in sys/types.h  **
** NO_ULONG       -- if ulong is not defined/typedef'd in sys/types.h  **
** NO_USHORT      -- if ushort is not defined/typedef'd in sys/types.h **
** NO_VOID        -- if C compiler does not recognise type void        **
** SIGVOID        -- signal(2) returns void (*)(), not int (*)()       **
** UNDEF_CALLOC   -- calloc() is not declared in <malloc.h>            **
** NO_PROTOTYPES  -- if ANSI C function prototypes are not supported   **
** UTIMBUF_IN_UTIME_H                                                  **
**                -- if struct utimbuf is defined in <utime.h>         **  
**                   (as required by POSIX)                            **
** UTIMBUF_IN_SYS_TYPES_H                                              **
**                -- if struct utimbuf is defined in <sys/types.h>     **  
**                   (as required by X/OPEN)                           **
** NO_UTIMBUF     -- if struct utimbuf is not defined anywhere, but a  **
**                   structure like utimbuf is passed to utime(2)      **  
** V7_UTIME       -- if `time_t tm[2]; utime("file", tm);' is correct  **
\***********************************************************************/

#if SYSTEM == XENIX
#ifndef STR_SYSTEM
#define STR_SYSTEM "(XENIX 2.3.1)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_MISSING__
#define AR_BINARY			__JLSS_PRESENT__
#define NO_SEEK_SET			__JLSS_UNKNOWN__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_PRESENT__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_MISSING__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_PRESENT__
#define USE_GETTIMEOFDAY	__JLSS_UNKNOWN__
#define USE_GETTIMER		__JLSS_UNKNOWN__
#define USE_TIMES			__JLSS_PRESENT__
#define NO_UTIMBUF			__JLSS_PRESENT__
#endif	/* XENIX */

#if SYSTEM == SUNOS_3
#ifndef STR_SYSTEM
#define STR_SYSTEM "(SUNOS 3.5)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_UNKNOWN__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_PRESENT__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_MISSING__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_PRESENT__
#define USE_GETTIMEOFDAY	__JLSS_UNKNOWN__
#define USE_GETTIMER		__JLSS_UNKNOWN__
#define USE_TIMES			__JLSS_UNKNOWN__
#define NO_UTIMBUF          __JLSS_UNKNOWN__
#endif /* SUNOS_3 */

#if SYSTEM == SUNOS_4
#ifndef STR_SYSTEM
#define STR_SYSTEM "(SUNOS 4.1.1)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_PRESENT__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_PRESENT__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_MISSING__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_PRESENT__
#define USE_GETTIMEOFDAY	__JLSS_PRESENT__
#define USE_GETTIMER		__JLSS_UNKNOWN__
#define USE_TIMES			__JLSS_UNKNOWN__
#define UTIMBUF_IN_UTIME_H	__JLSS_PRESENT__
#endif /* SUNOS_4 */

#if SYSTEM == TOWER_32
#ifndef STR_SYSTEM
#define STR_SYSTEM "(NCR Tower 32/800 UNIX System V)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_UNKNOWN__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_PRESENT__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_PRESENT__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_PRESENT__
#define USE_GETTIMEOFDAY	__JLSS_UNKNOWN__
#define USE_GETTIMER		__JLSS_UNKNOWN__
#define USE_TIMES			__JLSS_UNKNOWN__
#define NO_UTIMBUF          __JLSS_UNKNOWN__
#endif /* TOWER_32 */

#if SYSTEM == USG_SVR3
#ifndef STR_SYSTEM
#define STR_SYSTEM "(UNIX System V Release 3.0)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_UNKNOWN__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_MISSING__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_PRESENT__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_PRESENT__
#define USE_GETTIMEOFDAY	__JLSS_UNKNOWN__
#define USE_GETTIMER		__JLSS_UNKNOWN__
#define USE_TIMES			__JLSS_PRESENT__
#define NO_UTIMBUF          __JLSS_UNKNOWN__
#endif /* USG_SVR3 */

#if SYSTEM == PYRAMID
#ifndef STR_SYSTEM
#define STR_SYSTEM "(Pyramid 9825 OSx128M 4.4c)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_UNKNOWN__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_PRESENT__
#define NO_USHORT			__JLSS_PRESENT__
#define SIGVOID				__JLSS_PRESENT__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_PRESENT__
#define USE_GETTIMEOFDAY	__JLSS_UNKNOWN__
#define USE_GETTIMER		__JLSS_UNKNOWN__
#define USE_TIMES			__JLSS_UNKNOWN__
#define NO_UTIMBUF          __JLSS_PRESENT__
#endif /* PYRAMID */

#if SYSTEM == M68030
#ifndef STR_SYSTEM
#define STR_SYSTEM "(Motorola 68030 Unix System V/68 R3V3)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_UNKNOWN__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_MISSING__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_PRESENT__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_PRESENT__
#define USE_GETTIMEOFDAY	__JLSS_UNKNOWN__
#define USE_GETTIMER		__JLSS_UNKNOWN__
#define USE_TIMES			__JLSS_UNKNOWN__
#define NO_UTIMBUF          __JLSS_UNKNOWN__
#endif /* M68030 */

#if SYSTEM == I386_IX
#ifndef STR_SYSTEM
#define STR_SYSTEM "(Interactive 386/ix 3.2.2)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_UNKNOWN__
#define NO_STRDUP			__JLSS_MISSING__
#define NO_UCHAR			__JLSS_PRESENT__
#define SIGVOID				__JLSS_PRESENT__
#define UNDEF_CALLOC		__JLSS_MISSING__
#define NO_PROTOTYPES		__JLSS_PRESENT__
#define PORTAR              1
#define USE_GETTIMEOFDAY	__JLSS_MISSING__
#define USE_GETTIMER		__JLSS_MISSING__
#define USE_TIMES			__JLSS_PRESENT__
#define NO_UTIMBUF          __JLSS_PRESENT__
#endif /* I386_IX */

#if SYSTEM == HPUX_8
#ifndef	STR_SYSTEM
#define STR_SYSTEM "(Hewlett-Packard HP-UX A.B8.00)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_MISSING__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_UNKNOWN__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_MISSING__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_PRESENT__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_PRESENT__
#define USE_GETTIMEOFDAY	__JLSS_UNKNOWN__
#define USE_GETTIMER		__JLSS_PRESENT__
#define USE_TIMES			__JLSS_MISSING__	/* Translation: do not use */
#define NO_UTIMBUF          __JLSS_UNKNOWN__
#endif /* HPUX_8 */

#if SYSTEM == AIX
#ifndef STR_SYSTEM
#define STR_SYSTEM "(IBM RS6000 AIX)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_UNKNOWN__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_MISSING__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_PRESENT__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_PRESENT__
#define USE_GETTIMEOFDAY	__JLSS_PRESENT__
#define USE_GETTIMER		__JLSS_MISSING__
#define USE_TIMES			__JLSS_MISSING__	/* Translation: do not use */
#define NO_UTIMBUF          __JLSS_UNKNOWN__
#endif /* AIX */

#if SYSTEM == SOLARIS_2x
#ifndef STR_SYSTEM
#define STR_SYSTEM "(Solaris 2.5.1)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_MISSING__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_MISSING__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_PRESENT__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_MISSING__
#define USE_GETTIMEOFDAY	__JLSS_PRESENT__
#define USE_GETTIMER		__JLSS_UNKNOWN__
#define USE_TIMES			__JLSS_UNKNOWN__
#define UTIMBUF_IN_UTIME_H	__JLSS_PRESENT__
#define NO_STRDUP			__JLSS_PRESENT__
#endif /* SOLARIS_2x */

#if SYSTEM == LINUX_GLIBC21
#ifndef STR_SYSTEM
#define STR_SYSTEM "(Linux with GLIBC 2.1.x)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_MISSING__
#define NO_UCHAR			__JLSS_PRESENT__
#define NO_ULONG			__JLSS_MISSING__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_PRESENT__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_MISSING__
#define USE_GETTIMEOFDAY	__JLSS_PRESENT__
#define USE_GETTIMER		__JLSS_UNKNOWN__
#define USE_TIMES			__JLSS_UNKNOWN__
#define UTIMBUF_IN_UTIME_H	__JLSS_PRESENT__
#define NO_STRDUP			__JLSS_MISSING__
#endif /* LINUX_GLIBC21 */

#if SYSTEM == DYNIX
/* Dynix Configuration -- clarks@one.net (Bob & Julie Clark) Nov 1995 */
#ifndef STR_SYSTEM
#define STR_SYSTEM "(DYNIX)"
#endif /* STR_SYSTEM */
#define AR_ASCII              __JLSS_PRESENT__
#define AR_BINARY             __JLSS_MISSING__
#define LIBMALLOC             __JLSS_MISSING__
#define NO_SEEK_SET           __JLSS_MISSING__
#define NO_UCHAR              __JLSS_MISSING__
#define NO_ULONG              __JLSS_MISSING__
#define NO_USHORT             __JLSS_MISSING__
#define SIGTYPE                       int
#define UNDEF_CALLOC  __JLSS_UNKNOWN__
#endif /* DYNIX */

#if SYSTEM == MACOSX
#ifndef STR_SYSTEM
#define STR_SYSTEM "(MacOS X 10.6.4 Snow Leopard)"
#endif /* STR_SYSTEM */
#define AR_ASCII			__JLSS_PRESENT__
#define AR_BINARY			__JLSS_MISSING__
#define NO_SEEK_SET			__JLSS_MISSING__
#define NO_UCHAR			__JLSS_MISSING__
#define NO_ULONG			__JLSS_MISSING__
#define NO_USHORT			__JLSS_MISSING__
#define SIGVOID				__JLSS_PRESENT__
#define UNDEF_CALLOC		__JLSS_UNKNOWN__
#define NO_PROTOTYPES		__JLSS_MISSING__
#define USE_GETTIMEOFDAY	__JLSS_PRESENT__
#define USE_GETTIMER		__JLSS_UNKNOWN__
#define USE_TIMES			__JLSS_UNKNOWN__
#define UTIMBUF_IN_UTIME_H	__JLSS_PRESENT__
#define NO_STRDUP			__JLSS_MISSING__
#endif /* SOLARIS_2x */

/***************************\
** Compiler line overrides **
\***************************/

#ifdef NOSTRDUP
#define NO_STRDUP				__JLSS_PRESENT__
#undef NOSTRDUP
#endif	/* NOSTRDUP */

/*************************\
** CONFIGURATION CONTROL **
\*************************/

/*
** From here to the end of the file should not need changing.  Do not
** make any changes -- unless you are sure you know what you are doing.
*/

/* Remove unknown and unneeded quantities from system */
#if AR_ASCII == __JLSS_UNKNOWN__ || AR_ASCII == __JLSS_MISSING__
#undef AR_ASCII
#endif
#if AR_BINARY == __JLSS_UNKNOWN__ || AR_BINARY == __JLSS_MISSING__
#undef AR_BINARY
#endif
#if NO_SEEK_SET == __JLSS_UNKNOWN__ || NO_SEEK_SET == __JLSS_MISSING__
#undef NO_SEEK_SET
#endif
#if NO_STRCHR == __JLSS_UNKNOWN__ || NO_STRCHR == __JLSS_MISSING__
#undef NO_STRCHR
#endif
#if NO_STRDUP == __JLSS_UNKNOWN__ || NO_STRDUP == __JLSS_MISSING__
#undef NO_STRDUP
#endif
#if NO_UCHAR == __JLSS_UNKNOWN__ || NO_UCHAR == __JLSS_MISSING__
#undef NO_UCHAR
#endif
#if NO_ULONG == __JLSS_UNKNOWN__ || NO_ULONG == __JLSS_MISSING__
#undef NO_ULONG
#endif
#if NO_USHORT == __JLSS_UNKNOWN__ || NO_USHORT == __JLSS_MISSING__
#undef NO_USHORT
#endif
#if NO_VOID == __JLSS_UNKNOWN__ || NO_VOID == __JLSS_MISSING__
#undef NO_VOID
#endif
#if SIGVOID == __JLSS_UNKNOWN__ || SIGVOID == __JLSS_MISSING__
#undef SIGVOID
#endif
#if UNDEF_CALLOC == __JLSS_UNKNOWN__ || UNDEF_CALLOC == __JLSS_MISSING__
#undef UNDEF_CALLOC
#endif
#if NO_PROTOTYPES == __JLSS_UNKNOWN__ || NO_PROTOTYPES == __JLSS_MISSING__
#undef NO_PROTOTYPES
#endif
#if USE_GETTIMER == __JLSS_UNKNOWN__ || USE_GETTIMER == __JLSS_MISSING__
#undef USE_GETTIMER
#endif
#if USE_GETTIMEOFDAY == __JLSS_UNKNOWN__ || USE_GETTIMEOFDAY == __JLSS_MISSING__
#undef USE_GETTIMEOFDAY
#endif
#if USE_TIMES == __JLSS_UNKNOWN__ || USE_TIMES == __JLSS_MISSING__
#undef USE_TIMES
#endif

/* In case the configuration missed it! */
#ifndef STR_SYSTEM
#define STR_SYSTEM "(Unspecified UNIX)"
#endif	/* STR_SYSTEM */

#ifdef NO_STRCHR
#define strchr		index
#define strrchr		rindex
#endif	/* NO_STRCHR */

#ifdef NO_UCHAR
typedef unsigned char uchar;
#endif	/* NO_UCHAR */

#ifdef NO_USHORT
typedef unsigned short ushort;
#endif	/* NO_USHORT */

#ifdef NO_ULONG
typedef unsigned long ulong;
#endif	/* NO_ULONG */

#ifdef NO_VOID
typedef int void;
#endif	/* NO_VOID */

#if __STDC__ == 1
#undef NO_PROTOTYPES
#endif

#ifdef HAS_PROTOTYPES
#undef NO_PROTOTYPES
#undef HAS_PROTOTYPES
#endif	/* HAS_PROTOTYPES */

#ifdef NO_PROTOTYPES
#define PROTOTYPE(f, x)		f()
#else
#define PROTOTYPE(f, x)		f x
#endif	/* NO_PROTOTYPES */

#ifdef SIGVOID
#define SIGTYPE		void
#else
#define SIGTYPE		int
#endif	/* SIGVOID */

/* Third argument for lseek(2) and fseek(3) */
#ifdef NO_SEEK_SET
#undef NO_SEEK_SET
#define SEEK_SET       0
#define SEEK_CUR       1
#define SEEK_END       2
#endif	/* NO_SEEK_SET */

#ifdef NO_STRDUP
#undef NO_STRDUP
#ifdef NO_PROTOTYPES
extern char    *strdup();
#else
extern char    *strdup(const char *s);
#endif	/* NO_PROTOTYPES */
#endif	/* NO_STRDUP */

#ifdef AR_ASCII
#ifdef AR_BINARY
You have defined both AR_BINARY and AR_ASCII.
You must choose one or the other!
#endif	/* AR_BINARY */
#endif	/* AR_ASCII */

/* High resolution timing */
#if USE_GETTIMER == __JLSS_PRESENT__
#undef USE_GETTIMEOFDAY
#undef USE_TIMES
#endif

#if USE_GETTIMEOFDAY == __JLSS_PRESENT__
#undef USE_GETTIMER
#undef USE_TIMES
#endif

#if USE_TIMES == __JLSS_PRESENT__
#undef USE_GETTIMER
#undef USE_GETTIMEOFDAY
#endif

#ifndef __JLSS_TYPE_Data__
#define __JLSS_TYPE_Data__
#ifdef NO_VOID
typedef char    Data;
#else
typedef void    Data;
#endif  /* NO_VOID */
#endif  /* __JLSS_TYPE_Data__ */

#endif	/* CONFIG_H */
