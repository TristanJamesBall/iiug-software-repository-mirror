/*
@(#)File:            $RCSfile: getpwd.c,v $
@(#)Version:         $Revision: 1.7 $
@(#)Last changed:    $Date: 1991/12/22 14:13:15 $
@(#)Purpose:         Evaluate present working directory
@(#)Author:          J Leffler
@(#)Product:         JLSS Informix Administration Tools Version 2 (1997-05-12)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

/* -- Include Files		*/

#include <stdlib.h>
#include <sys/types.h>
#include <sys/stat.h>

#if defined(_POSIX_SOURCE) || defined(USG_DIRENT)
#include "dirent.h"
#elif defined(BSD_DIRENT)
#include <sys/dir.h>
#define dirent direct
#else
What type of directory handling do you have?
#endif

/* -- Constant Definitions	*/

#define PUBLIC
#define	PRIVATE		static
#define RECURSIVE
#define READONLY	0
#define DIRSIZ		256

/* -- Macro Definitions	*/

#define NIL(x)		((x)0)

/* -- Type Definitions		*/

typedef struct stat   Stat;

/* -- Declarations		*/

static Stat     root;

#ifndef lint
static char     sccs[] = "$Id: getpwd.c,v 1.7 1991/12/22 14:13:15 jl Exp $";
#endif

/* -- Routine: getpwd		*/

PUBLIC char    *getpwd(pwd, plen)

char           *pwd;			/* In: buffer for name of current directory */
int             plen;			/* In: length of buffer */

/*
	Purpose:	Evaluate name of current directory

	Maintenance Log
	---------------
	10/11/86  JL	Original version stabilised
	25/09/88  JL	Short circuit if pwd = /
	25/09/90  JL	Revise interface; check length

	Known Bugs
	----------
	1.	Uses chdir() and could possibly get lost in some other directory

*/
{
	int             status;
	Stat            here;

	if (pwd == NIL(char *))
		pwd = malloc(plen);
	if (pwd == NIL(char *))
		return (pwd);

	if (stat("/", &root) || stat(".", &here))
		status = -1;
	else if (root.st_ino == here.st_ino && root.st_dev == here.st_dev)
	{
		strcpy(pwd, "/");
		status = 0;
	}
	else
		status = finddir(here.st_ino, here.st_dev, pwd, plen);
	if (status != 0)
		pwd = NIL(char *);
	return (pwd);
}

/* -- Routine: inode_number	*/

PRIVATE ino_t   inode_number(path, name)
char           *path;
char           *name;
{
	ino_t           inode;
	Stat            st;
	char            buff[DIRSIZ + 6];

	strcpy(buff, path);
	strcat(buff, "/");
	strcat(buff, name);
	if (stat(buff, &st))
		inode = 0;
	else
		inode = st.st_ino;
	return(inode);
}

/* -- Routine: finddir		*/

PRIVATE RECURSIVE int finddir(inode, device, path, plen)

ino_t           inode;			/* In:  Inode of current directory    */
dev_t           device;		/* In:  Device for current directory  */
char           *path;			/* Out: pathname of current directory */
int             plen;			/* In:  Length of buffer for pathname */

/*
	Purpose:	Find name of present working directory

	Maintenance Log
	---------------
	10/11/86  JL	Original version stabilised
	25/09/88  JL	Rewritten to use opendir/readdir/closedir
	25/09/90  JL	Modified to pay attention to length

*/
{
	register char  *src;
	register char  *dst;
	char           *end;
	DIR            *dp;
	struct dirent  *d_entry;
	Stat            dotdot;
	Stat            file;
	ino_t           d_inode;
	int             status;
	static char     name[] = "../123456789.abcd";
	char            d_name[DIRSIZ + 1];

	if (stat("..", &dotdot) || (dp = opendir("..")) == NIL(DIR *))
		return(-1);
	/* Skip over "." and ".." */
	if ((d_entry = readdir(dp)) == NIL(struct dirent *) ||
		(d_entry = readdir(dp)) == NIL(struct dirent *))
	{
		/* Should never happen  */
		closedir(dp);
		return(-1);
	}

	status = 1;
	while (status)
	{
		if ((d_entry = readdir(dp)) == NIL(struct dirent *))
		{
			/* Got to end of directory without finding what we wanted */
			/* Probably a corrupt file system */
			closedir(dp);
			return(-1);
		}
		else if ((d_inode = inode_number("..", d_entry->d_name)) != 0 &&
				 (dotdot.st_dev != device))
		{
			/* Mounted file system */
			dst = &name[3];
			src = d_entry->d_name;
			while (*dst++ = *src++)
				;
			if (stat(name, &file))
			{
				/* Can't stat this file */
				continue;
			}
			status = (file.st_ino != inode || file.st_dev != device);
		}
		else
		{
			/* Ordinary directory hierarchy */
			status = (d_inode != inode);
		}
	}
	strncpy(d_name, d_entry->d_name, DIRSIZ);
	closedir(dp);

	/**
	** NB: we have closed the directory we are reading before we move out of it.
	** This means that we should only be using one extra file descriptor.
	** It also means that the space d_entry points to is now invalid.
	*/
	src = d_name;
	dst = path;
	end = path + plen;
	if (dotdot.st_ino == root.st_ino && dotdot.st_dev == root.st_dev)
	{
		/* Found root */
		status = 0;
		if (dst < end)
			*dst++ = '/';
		while (dst < end && (*dst++ = *src++) != '\0')
			;
	}
	else if (chdir(".."))
		status = -1;
	else
	{
		/* RECURSE */
		status = finddir(dotdot.st_ino, dotdot.st_dev, path, plen);
		(void)chdir(d_name);	/* We've been here before */
		if (status == 0)
		{
			while (*dst)
				dst++;
			if (dst < end)
				*dst++ = '/';
			while (dst < end && (*dst++ = *src++) != '\0')
				;
		}
	}

	if (dst >= end)
		status = -1;
	return(status);
}

#ifdef TEST
/* -- Routine: main		*/

PUBLIC int      main()

/*
	Purpose:	Test getpwd()

	Maintenance Log
	---------------
	10/11/86  JL	Original version stabilised
	25/09/90  JL	Modified interface; use GETCWD to check result

*/
{
	char            pwd[512];
	int             pwd_len;
	extern char    *getcwd();

	if (getpwd(pwd, sizeof(pwd)) == NIL(char *))
		printf("GETPWD failed to evaluate pwd\n");
	else
		printf("GETPWD: %s\n", pwd);
	if (getcwd(pwd, sizeof(pwd)) == NIL(char *))
		printf("GETCWD failed to evaluate pwd\n");
	else
		printf("GETCWD: %s\n", pwd);
	pwd_len = strlen(pwd);
	if (getpwd(pwd, pwd_len - 1) == NIL(char *))
		printf("GETPWD failed to evaluate pwd (correct!)\n");
	else
		printf("GETPWD: %s (but should have failed!!!)\n", pwd);
	return(0);
}

#endif
