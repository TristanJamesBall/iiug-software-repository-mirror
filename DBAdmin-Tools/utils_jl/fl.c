/*
@(#)File:            $RCSfile: fl.c,v $
@(#)Version:         $Revision: 1.9 $
@(#)Last changed:    $Date: 1997/02/04 14:54:34 $
@(#)Purpose:         Variation on the theme of LS(1)
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1991,1996-97
*/

/*TABSTOP=4*/

/*
**  This program is a variation on the theme of LS(1).
**  Essentially, it does the same job, but the attributes which are printed
**  can be selected individually, and can be ordered in any required manner.
**  Also, things like dates are handled more systematically.
**
**  One major change is that the program does no sorting itself.
**  If you need sorted output, use SORT(1).  This may seem unfriendly, but
**  the program is intended for use in scripts, and people who can write
**  shell scripts can also use SORT(1).
**
**  Options:
**  -A  access time (number)
**  -C  change time (number)
**  -D  list directory, not elements of directory
**  -F  date/time format (for strftime(3))
**  -G  gid of group
**  -L  follow symbolic links (use stat(2) in place of lstat(2))
**  -M  modification time (number)
**  -N  absolute name
**  -O  uid of owner
**  -P  permissions (octal, including type)
**  -Q  permissions (octal, excluding type)
**  -R  list recursively
**  -S  print file size in 512-byte blocks (or maj,min for specials)
**  -K  name symbolic link points to (result of readlink(2))
**  -a  access time (formatted date)
**  -c  change time (formatted date)
**  -g  name of group
**  -i  inode
**  -l  link count
**  -m  modification time (formatted date)
**  -n  name as specified
**  -o  name of owner
**  -p  permissions (as in ls -l, including type)
**  -q  permissions (as in ls -l, excluding type)
**  -s  size in bytes (or maj,min for specials)
**  -t  type (single letter)
**
**  The comments provided below provide some provenance for this software.
**  The details of the changes are irrelevant to this program.
*/

/*
***************************************************
** ls - list files			Author: Peter Housel **
***************************************************
**
** From: ast@cs.vu.nl (Andy Tanenbaum)
** Newsgroups: comp.os.minix
** Message-ID: <5068@ast.cs.vu.nl>
** Date: 11 Jan 90 23:30:24 GMT
** Sender: ast@cs.vu.nl
** Organization: Fac. Wiskunde & Informatica, VU, Amsterdam
**
** Introduction.
** This file is part of ls for Minix. It was written in the spring
** of 1989 by Peter S. Housel. This program is in the public domain and may
** be redistributed without restriction. As such, no warranty of any kind
** is provided.
**
** The following changes to the program have been made:
** Version 1.1 - removed references to -q option, added |ONECOLUMN|
** and other compile-time options.
**
** Ls is a version of standard Minix directory listing program. Because
** it is used so often used, it should be as fast as possible. It should be
** somewhat "featureful" (Rob Pike nonwithstanding), but not in a way
** that interferes with its use as a "software tool."
*/

#define major(x) ((x>>8) & 0377)
#define minor(x) (x & 0377)
#define NIL(x)	 ((x)0)
#define BLOCK_CHAR_DEV(mode)	((mode&S_IFMT)==S_IFCHR||(mode&S_IFMT)==S_IFBLK)

#ifndef NO_SYMLINKS
/* To get lstat from <sys/stat.h> and readlink from <unistd.h> on Solaris 2.4 */
#define __EXTENSIONS__
#endif

#define MAIN_PROGRAM
#include <sys/types.h>
#include <sys/stat.h>
#include <errno.h>
#include <limits.h>
#include <stdio.h>
#include <dirent.h>
#include <pwd.h>
#include <grp.h>
#include <time.h>
#include <unistd.h>
#include <stdlib.h>
#include "getopt.h"
#include "stderr.h"
#include "clnpath.h"

/*
** DOTDIR determines whether or not a given name is one of the
** special directory files "." or "..".
*/
#define DOTDIR(s)	(s[0]=='.'&&(s[1]=='\0'||(s[1]=='.'&&s[2]=='\0')))

#define VALID_FLAGS "ACDF:GKLMNOPQRSTVXacgilmnopqst"
static const char usestr[] =
	"[-ACDGKLMNOPQRSTVXacgilmnopqst][-F dateformat] [file ...]";

static int      flags_D;		/* Print directory, not contents of directory */
static int      flags_L;		/* Follow symbolic links */
static int      flags_R;		/* Print directories recursively */
static int      flags_X;		/* Print all files in directories */
static int      flags_n;		/* Either -n or -N specified */
static int      flags_x;		/* Internal flag to print all files */

/*
**	By default, all dates are printed in the format 1991-08-04 11:30:21
*/
#ifndef DEF_DATETIME
#define DEF_DATETIME "%Y-%m-%d %H:%M:%S"
#endif
static char    *date_time = DEF_DATETIME;

/*
**	We have to store the output in a template string.
**	This one is ridiculously large, but we won't check on its bounds!
*/
static char     template[BUFSIZ];

static char    *absdotname(char *filename);
static char    *absname(char *filename);
static char    *anydotname(char *filename, char *(*function)(char *));
static char    *groupname(int gid);
static char    *lsperms(int mode);
static char    *ownername(int uid);
static char    *reldotname(char *filename);
static char    *relname(char *filename);
static char    *typename(int mode);
static int      typeletter(int mode);
static long     nblocks(long size);
static void     filelist(char *st_name, char *pr_name, int level);
static void     listone(char *name, struct stat	*sb, int dotdir);
static void     prdate(time_t filetime);

extern char    *basename(char *filename);
extern char    *dirname(char *filename);
extern char    *vstrcpy(char *s0, int n, char *s1, ...);
extern int      getpwd(const char *buff, size_t len);

#ifndef lint
static const char sccs[] = "@(#)$Id: fl.c,v 1.9 1997/02/04 14:54:34 johnl Exp $";
#endif

int main(int argc, char **argv)
{
	int             c;			/* option character */
	char           *s;			/* pointer into template */

	setarg0(argv[0]);
	opterr = 0;

	s = template;
	while ((c = getopt(argc, argv, VALID_FLAGS)) != EOF)
	{
		switch (c)
		{
		case 'n':
		case 'N':
			flags_n = 1;
			/*DROPTHROUGH*/
		case 'A':
		case 'C':
		case 'G':
		case 'K':
		case 'M':
		case 'O':
		case 'P':
		case 'Q':
		case 'S':
		case 'T':
		case 'a':
		case 'c':
		case 'g':
		case 'i':
		case 'l':
		case 'm':
		case 'o':
		case 'p':
		case 'q':
		case 's':
		case 't':
			*s++ = c;
			break;

		case 'L':
			flags_L = 1;
			break;
		case 'R':
			flags_R = 1;
			break;
		case 'D':
			flags_D = 1;
			break;
		case 'X':				/* Print all entries */
			flags_X = 1;
			break;
		case 'F':
			date_time = optarg;
			break;
		case 'V':
			version("FL", "$Revision: 1.9 $ ($Date: 1997/02/04 14:54:34 $)");
			break;
		case '?':
			usage(usestr);
			break;
		}
	}

	/* Check that name is specified.  If not, add it at the end */
	if (flags_n == 0)
		*s++ = 'n';

	*s = '\0';					/* Terminate template */

	if (geteuid() == 0 && !flags_X)
		flags_x = 1;

	argc -= optind - 1;
	argv += optind - 1;

	/*
	** Process each named argument in turn.
	** If no arguments named, use ".", the current directory.
	*/
	if (argc <= 1)
		filelist(".", ".", 0);
	else
	{
		while (*++argv != NIL(char *))
			filelist(*argv, *argv, 0);
	}

	return (0);
}

/*
** The filelist() function is the "heart" of this program.
** It uses listone() to print the details of a file,
** and if the file is a directory, invokes itself recursively
** to list the files in the sub-directory.  This means that there
** is a limit to the depth of hierarchy which it will traverse,
** imposed by the number of files which it can have open.
**
** To simulate ls as closely as possible, the three arguments are necessary.
** If the argument on the command line is a directory, we list the contents
** of that directory, unless the -X flag was specified.
*/
static void filelist(
char           *st_name,	/* Name for stat(3) */
char           *pr_name,	/* Name for printing */
int				level)		/* level == 0 => command-line argument */
{
	DIR            *dirp;
	struct dirent  *dp;
	char            buffer[BUFSIZ];
	char		   *file;
	struct stat     sb;
	int				isdir;

#ifndef NO_SYMLINKS
	if (flags_L == 0)
	{
		if (lstat(st_name, &sb) < 0)
		{
			remark2("can't lstat", st_name);
			return;
		}
	}
	else
#endif /* NO_SYMLINKS */
	if (stat(st_name, &sb) < 0)
	{
		remark2("can't stat", st_name);
		return;
	}

	isdir = (sb.st_mode & S_IFMT) == S_IFDIR;
	if (level > 0 || !isdir || flags_D != 0)
		listone(pr_name, &sb, 0);

	if (isdir && (flags_R || (level == 0 && flags_D == 0)))
	{
		if ((dirp = opendir(st_name)) == NULL)
		{
			remark2("can't open directory", st_name);
			return;
		}
		while ((dp = readdir(dirp)) != NULL)
		{
			/* Skip files starting with . unless requested or root */
			if (dp->d_name[0] == '.' && !(flags_x || flags_X))
				continue;
			else if (DOTDIR(dp->d_name))
			{
				if (flags_X || flags_x)
				{
					vstrcpy(buffer, 3, pr_name, "/", dp->d_name);
					if (stat(buffer, &sb) < 0)
						remark2("can't stat", buffer);
					else
						listone(buffer, &sb, 1);
				}
				continue;
			}
			/* VSTRCPY -- use is not efficient: assign prefix out of loop. */
			vstrcpy(buffer, 3, st_name, "/", dp->d_name);
			if (level > 0)
				file = buffer;
			else
				file = dp->d_name;
			filelist(buffer, file, level + 1);
		}
		(void) closedir(dirp);
	}
}

/*
** linkname() returns a pointer to the file pointed to by a symbolic link,
** or an empty string.
*/

static char *linkname(char *name)
{
	static char buffer[BUFSIZ];
	size_t nchars;
	
	strcpy(buffer, "-> ");
#ifndef NO_SYMLINKS
	if ((nchars = readlink(name, &buffer[3], sizeof(buffer)-3)) < 0)
		buffer[2] = '\0';
	else
		buffer[3+nchars] = '\0';
#else
		buffer[2] = '\0';
#endif /* NOSYMLINKS */
	return(buffer);
}

/*
**	listone() prints the data for the named file using the template.
**	Each field is printed as requested, separated by blanks.
*/
static void     listone(char *name, struct stat	*sb, int dotdir)
{
	register char  *s;
	register char   c;
	char            pad = '\0';

	s = template;
	while ((c = *s++) != '\0')
	{
		if (pad != '\0')
			putchar(pad);
		pad = ' ';
		switch (c)
		{
		case 'a':
			prdate(sb->st_atime);
			break;
		case 'c':
			prdate(sb->st_ctime);
			break;
		case 'm':
			prdate(sb->st_mtime);
			break;
		case 'A':
			printf("%9lu", (unsigned long)sb->st_atime);
			break;
		case 'C':
			printf("%9lu", (unsigned long)sb->st_ctime);
			break;
		case 'K':
			printf("%s", linkname(name));
			break;
		case 'M':
			printf("%9lu", (unsigned long)sb->st_mtime);
			break;
		case 'i':
			printf("%5lu", (unsigned long)sb->st_ino);
			break;
		case 'S':
			if (BLOCK_CHAR_DEV(sb->st_mode))
				printf("%3ld,%-3ld", major(sb->st_rdev), minor(sb->st_rdev));
			else
				printf("%7ld", nblocks(sb->st_size));
			break;
		case 's':
			if (BLOCK_CHAR_DEV(sb->st_mode))
				printf("%3ld,%-3ld", major(sb->st_rdev), minor(sb->st_rdev));
			else
				printf("%7ld", sb->st_size);
			break;
		case 'l':
			printf("%3ld", sb->st_nlink);
			break;
		case 'G':
			printf("%5ld", (long)sb->st_gid);
			break;
		case 'O':
			printf("%5ld", (long)sb->st_uid);
			break;
		case 'g':
			printf("%8s", groupname(sb->st_gid));
			break;
		case 'o':
			printf("%8s", ownername(sb->st_uid));
			break;
		case 'n':
			if (dotdir)
				printf("%s", reldotname(name));
			else
				printf("%s", relname(name));
			break;
		case 'N':
			if (dotdir)
				printf("%s", absdotname(name));
			else
				printf("%s", absname(name));
			break;
		case 't':
			printf("%c", typeletter(sb->st_mode));
			break;
		case 'T':
			printf("%-9s", typename(sb->st_mode));
			break;
		case 'p':
			printf("%s", lsperms(sb->st_mode));
			break;
		case 'q':
			printf("%s", lsperms(sb->st_mode) + 1);
			break;
		case 'P':
			printf("%07lo", (unsigned long)sb->st_mode);
			break;
		case 'Q':
			printf("%04lo", (unsigned long)(sb->st_mode & ~S_IFMT));
			break;
		}
	}
	putchar('\n');
}

/*
** Convert a mode field into "ls -l" type perms field.
*/
static char    *lsperms(int mode)
{
	static char    *rwx[] = {"---", "--x", "-w-", "-wx",
							 "r--", "r-x", "rw-", "rwx"};
	static char     bits[11];

	bits[0] = typeletter(mode);
	strcpy(&bits[1], rwx[(mode >> 6) & 7]);
	strcpy(&bits[4], rwx[(mode >> 3) & 7]);
	strcpy(&bits[7], rwx[(mode & 7)]);
	if (mode & S_ISUID)
		bits[3] = (mode & 0100) ? 's' : 'S';
	if (mode & S_ISGID)
		bits[6] = (mode & 0010) ? 's' : 'l';
	if (mode & S_ISVTX)
		bits[9] = (mode & 0100) ? 't' : 'T';
	bits[10] = '\0';
	return (bits);
}

static char     unknown[] = "unknown";
static char    *type_name[] =
{
 unknown,
 "fifo",
 "character",
 "block",
 unknown,
 "directory",
 unknown,
 unknown,
 "file",
 unknown,
 unknown,
 unknown,
 unknown,
 unknown,
 unknown,
 unknown
};

static char *typename(int mode)
{
	mode = (mode >> 12) & 0xF;
	return (type_name[mode]);
}

static int typeletter(int mode)
{
	char            c;

	switch (mode & S_IFMT)
	{
	case S_IFDIR:
		c = 'd';
		break;
	case S_IFBLK:
		c = 'b';
		break;
	case S_IFCHR:
		c = 'c';
		break;
#ifdef S_IFIFO
	case S_IFIFO:
		c = 'p';
		break;
#endif /* S_IFIFO */
#ifdef S_IFLNK
	case S_IFLNK:
		c = 'l';
		break;
#endif /* S_IFLNK */
#ifdef S_ISOCK
	case S_ISOCK:
		c = 's';
		break;
#endif /* S_ISOCK */
	default:
		c = '-';
		break;
	}
	return (c);
}

/*
** User and group id's.
** ownername() and groupname() are used to translate user and group
** id's to names. The last id translated is cached.
*/

static char *ownername(int uid)
{
	static int      ouid = -1;
	static char     uname[16];
	struct passwd  *pw;

	if (uid == ouid)
		return uname;

	if ((pw = getpwuid(uid)) == NULL)
		sprintf(uname, "%d", uid);
	else
		strcpy(uname, pw->pw_name);

	return uname;
}

static char *groupname(int gid)
{
	static int      ogid = -1;
	static char     gname[16];
	struct group   *gr;

	if (gid == ogid)
		return gname;

	if ((gr = getgrgid(gid)) == NULL)
		sprintf(gname, "%d", gid);
	else
		strcpy(gname, gr->gr_name);

	return gname;
}

/*
** Date and time. prdate prints the specified time in the format specified
** by date_time (set with the -F option) using the function strftime(3).
*/

static void prdate(time_t filetime)
{
	struct tm      *timep;
	char            buffer[BUFSIZ];

	timep = localtime(&filetime);
	strftime(buffer, sizeof(buffer), date_time, timep);

	printf("%s", buffer);
}

#define BLOCK_SIZE				512	/* Reporting blocks */
#define PHYS_BLOCK_SIZE			(BLOCK_SIZE*2)	/* Blocks on disc */
#define N_DIRECT_PER_INODE		10	/* 10 direct blocks in inode */
#define N_POINTERS_PER_BLOCK	(PHYS_BLOCK_SIZE/sizeof(long))
#define REPORT_BLOCKS(x)	((x)*(PHYS_BLOCK_SIZE/BLOCK_SIZE))

/* Convert file length to blocks, including indirect blocks. */
static long nblocks(long size)
{
	long            blocks;
	long            fileb;

	fileb = (size + (long) PHYS_BLOCK_SIZE - 1) / PHYS_BLOCK_SIZE;
	blocks = fileb;
	if ((fileb -= N_DIRECT_PER_INODE) <= 0)
		return (REPORT_BLOCKS(blocks));

	fileb = (fileb + N_POINTERS_PER_BLOCK - 1) / N_POINTERS_PER_BLOCK;
	blocks += fileb;			/* Indirect blocks */
	if (--fileb <= 0)
		return (REPORT_BLOCKS(blocks));

	fileb = (fileb + N_POINTERS_PER_BLOCK - 1) / N_POINTERS_PER_BLOCK;
	blocks += fileb;			/* Double Indirect blocks */
	if (--fileb <= 0)
		return (REPORT_BLOCKS(blocks));

	blocks++;					/* Triple indirect block */

	return (REPORT_BLOCKS(blocks));
}

/*
** Return relative pathname of a file
*/
static char *relname(char *name)
{
	clnpath(name);
	return (name);
}

/*
** Return absolute pathname of a file
*/
static char *absname(char *name)
{
	static char     buffer[BUFSIZ];
	static char     pwd[BUFSIZ];

	if (*name != '/')
	{
		if (pwd[0] == '\0')
			getpwd(pwd, sizeof(pwd));
		vstrcpy(buffer, 3, pwd, "/", name);
	}
	else
		strcpy(buffer, name);
	clnpath(buffer);

	return (buffer);
}

/*
** Return relative pathname of file ending with . or ..
*/
static char    *reldotname(char *name)
{
	return(anydotname(name, relname));
}

/*
** Return absolute pathname of file ending with . or ..
*/
static char    *absdotname(char *name)
{
	return(anydotname(name, absname));
}

/*
** Return pathname of file ending with /. or xyz/..
*/
static char *anydotname(char *name, char *(*function)(char *))
{
	char	*cp1;
	char	*cp2;
	int		dotdot;
	static char buffer[BUFSIZ];

	dotdot = strcmp(basename(name), "..") == 0;
	cp1 = dirname(name);
	cp2 = (*function)(cp1);

	if (!DOTDIR(cp2))
		(void)vstrcpy(buffer, 2, cp2, (dotdot ? "/.." : "/."));
	else
		strcpy(buffer, (dotdot ? ".." : "."));
	return (buffer);
}
