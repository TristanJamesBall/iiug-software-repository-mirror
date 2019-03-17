/*
@(#)File:            $RCSfile: unistd.h,v $
@(#)Version:         $Revision: 1.1 $
@(#)Last changed:    $Date: 1990/02/01 18:44:36 $
@(#)Purpose:         Simulate X/Open <unistd.h>
@(#)Author:          J Leffler
*/

#ifndef UNISTD_H
#define UNISTD_H

/* Symbolic constants for access(2) */
#define	R_OK	04		/* Test for read permission */
#define W_OK	02		/* Test for write permission */
#define X_OK	01		/* Test for execute/search permission */
#define	F_OK	0		/* Test for existence of file */

/* Symbolic constants for lockf(3) */
#define F_ULOCK	0		/* Unlock previously locked section */
#define F_LOCK	1		/* Lock a section for exclusive use */
#define F_TLOCK	2		/* Test and lock a section (non-blocking) */
#define F_TEST	3		/* Test section for other process' locks */

/* Symbolic constants for lseek(2) */
#define SEEK_SET	0	/* Set file pointer to start of file plus offset */
#define SEEK_CUR	1	/* Set file pointer to current plus offset */
#define SEEK_END	2	/* Set file pointer to end of file plus offset */

/* Path names of the passwd and group files */
#define GF_PATH		"/etc/group"	/* Path name of group file */
#define PF_PATH		"/etc/passwd"	/* Path name of passwd file */
#define IF_PATH		"/usr/include"	/* Path name for <...> files */

#endif	/* UNISTD_H */
