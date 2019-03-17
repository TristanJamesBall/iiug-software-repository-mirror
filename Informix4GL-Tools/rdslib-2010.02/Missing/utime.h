/*
@(#)File:            $RCSfile: utime.h,v $
@(#)Version:         $Revision: 1.2 $
@(#)Last changed:    $Date: 1990/05/08 13:50:16 $
@(#)Purpose:         Substitute for <sys/utime.h> (for Xenix V 2.3.1)
@(#)Author:          J Leffler
*/

#ifndef SYS_UTIME_H
#define SYS_UTIME_H

/*
**	Requires <sys/types.h> to be included first.
**	Conforms to POSIX.
*/

struct utimbuf
{
	time_t	actime;
	time_t	modtime;
};

#endif	/* SYS_UTIME_H */
