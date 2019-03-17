/*
@(#)File:            $RCSfile: limits.h,v $
@(#)Version:         $Revision: 1.6 $
@(#)Last changed:    $Date: 1997/06/02 16:24:26 $
@(#)Purpose:         Mimic X/OPEN limits.h
@(#)Author:          J Leffler
*/

#ifndef LIMITS_H
#define	LIMITS_H

#ifdef MAIN_PROGRAM
static const char limits_h[] = "@(#)$Id: limits.h,v 1.6 1997/06/02 16:24:26 johnl Exp $";
#endif

/********************************************************/
/* Limits for Interactive Unix System V/386 Release 3.2 */
#define	CHAR_BIT		 0x8
#define	SCHAR_MIN		-0x80
#define	SCHAR_MAX		 0x7F
#define	UCHAR_MAX		 0xFF
#define	CHAR_MIN		-0x80
#define	CHAR_MAX		 0x7F
#define	SHRT_MIN		-0x8000
#define	SHRT_MAX		 0x7FFF
#define	USHRT_MAX		 0xFFFF
#define	INT_MIN			-0x80000000
#define	INT_MAX			 0x7FFFFFFF
#define	UINT_MAX		 0xFFFFFFFF
#define	LONG_MIN		-0x80000000
#define	LONG_MAX		 0x7FFFFFFF
#define	ULONG_MAX		 0xFFFFFFFF
#define	MB_LEN_MAX		4
#define ARG_MAX			5120
#define NAME_MAX		14
#define PATH_MAX		256
#define NGROUPS_MAX		16
/* End of limits for Interactive Unix System V/386 Release 3.2 */
/***************************************************************/

/*
** All POSIX systems must support the following values
** A system may support less restrictive values
*/
#define	_POSIX_ARG_MAX		4096
#define	_POSIX_CHILD_MAX	6
#define	_POSIX_LINK_MAX		8
#define	_POSIX_MAX_CANON	255
#define	_POSIX_MAX_INPUT	255
#define	_POSIX_NAME_MAX		14
#define	_POSIX_NGROUPS_MAX	0
#define	_POSIX_OPEN_MAX		16
#define	_POSIX_PATH_MAX		255
#define	_POSIX_PIPE_BUF		512


#ifndef ARG_MAX
#define	ARG_MAX			_POSIX_ARG_MAX
#endif

#ifndef CHAR_BIT
#define	CHAR_BIT		8
#endif

#ifndef CHAR_MAX
#define	CHAR_MAX		127
#endif

#ifndef CHAR_MIN
#define	CHAR_MIN		0
#endif

#ifndef CHILD_MAX
#define	CHILD_MAX		_POSIX_CHILD_MAX
#endif

#ifndef CLK_TCK
#define	CLK_TCK			50
#endif

#ifndef DBL_DIG
#define	DBL_DIG			16
#endif

#ifndef DBL_MAX
#define	DBL_MAX			1e300
#endif

#ifndef DBL_MIN
#define	DBL_MIN			1e-300
#endif

#ifndef FCHRMAX
#define	FCHRMAX			1048576	/* 1 MB */
#endif

#ifndef FLT_DIG
#define	FLT_DIG			7
#endif

#ifndef FLT_MIN
#define	FLT_MIN			1-e37
#endif

#ifndef INT_BIT
#define	INT_BIT			32		/* Not in X/Open spec */
#endif

#ifndef INT_MAX
#define	INT_MAX			2147483647
#endif

#ifndef INT_MIN
#define	INT_MIN			-2147483648
#endif

#ifndef LINK_MAX
#define	LINK_MAX		_POSIX_LINK_MAX
#endif

#ifndef LOCK_MAX
#define	LOCK_MAX		50
#endif

#ifndef LONG_BIT
#define	LONG_BIT		32
#endif

#ifndef LONG_MAX
#define	LONG_MAX		2147483647
#endif

#ifndef LONG_MIN
#define	LONG_MIN		-2147483648
#endif

#ifndef MAX_CHAR
#define	MAX_CHAR		512
#endif

#ifndef MAX_CANON
#define MAX_CANON		_POSIX_MAX_CANON
#endif

#ifndef	MAX_INPUT
#define	MAX_INPUT		_POSIX_MAX_INPUT
#endif

#ifndef NAME_MAX
#define	NAME_MAX		_POSIX_NAME_MAX
#endif

#ifndef NGROUPS_MAX
#define	NGROUPS_MAX		_POSIX_NGROUPS_MAX
#endif

#ifndef OPEN_MAX
#define	OPEN_MAX		_POSIX_OPEN_MAX
#endif

#ifndef PASS_MAX
#define	PASS_MAX		8
#endif

#ifndef PATH_MAX
#define	PATH_MAX		_POSIX_PATH_MAX
#endif

#ifndef PID_MAX
#define	PID_MAX			32000
#endif

#ifndef PIPE_BUF
#define	PIPE_BUF		_POSIX_PIPE_BUF
#endif

#ifndef PROC_MAX
#define	PROC_MAX		100
#endif

#ifndef SHRT_MAX
#define	SHRT_MAX		32767
#endif

#ifndef SHRT_MIN
#define	SHRT_MIN		-32768
#endif

#ifndef STD_BLK
#define	STD_BLK			512
#endif

#ifndef SYSPID_MAX
#define	SYSPID_MAX		1
#endif

#ifndef SYS_NMLN
#define	SYS_NMLN		8
#endif

#ifndef SYS_OPEN
#define	SYS_OPEN		100
#endif

#ifndef TMP_MAX
#define	TMP_MAX			254
#endif

#ifndef UID_MAX
#define	UID_MAX			32000
#endif

#ifndef USI_MAX
#define	USI_MAX			4294967296
#endif

#ifndef WORD_BIT
#define	WORD_BIT		32
#endif

#endif	/* LIMITS_H */
