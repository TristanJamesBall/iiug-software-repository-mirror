/*
@(#)File:            $RCSfile: chklock.c,v $
@(#)Version:         $Revision: 1.2 $
@(#)Last changed:    $Date: 2000/09/27 22:00:00 $
@(#)Purpose:         Print locks on a file
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 2000
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#include <stdio.h>
#include <sys/types.h>
#include <unistd.h>
#include <fcntl.h>
#include <assert.h>
#include "stderr.h"
#include "filter.h"

#define USE_GNU_GETOPT
#include "getopt.h"

typedef struct flock Flock;

static void check_locks(FILE *fp, char *name);

static const char usestr[] = "[-rwV] file [...]";
static short lflag = F_UNLCK;

#ifndef lint
static const char rcs[] = "@(#)$Id: chklock.c,v 1.2 2000/09/27 22:00:00 jleffler Exp $";
#endif

int main(int argc, char **argv)
{
	int opt;

	setarg0(argv[0]);

	while ((opt = GETOPT(argc, argv, "rwV")) != EOF)
	{
		switch (opt)
		{
		case 'r':
			lflag = F_RDLCK;
			break;
		case 'w':
			lflag = F_WRLCK;
			break;
		case 'V':
			version("CHKLOCK", &"@(#)$Revision: 1.2 $ ($Date: 2000/09/27 22:00:00 $)"[4]);
			break;
		default:
			usage(usestr);
			break;
		}
	}

	/* Test for conflicts with write locks by default */
	if (lflag == F_UNLCK)
		lflag = F_WRLCK;

	if (argc <= 1)
		usage(usestr);
	filter(argc, argv, optind, check_locks);
	return 0;
}

static void check_locks(FILE *fp, char *name)
{
	Flock	lock;
	int		fd = fileno(fp);
	int		count = 0;

	lock.l_type = lflag;
	lock.l_whence = 0;
	lock.l_start = 0;
	lock.l_len = 0;
	lock.l_pid = 0;

	printf("%s:\n", name);

	while (fcntl(fd, F_GETLK, &lock) == 0 && lock.l_type != F_UNLCK)
	{
		count++;
		assert(lock.l_whence == 0);
		printf("   Type: %-5s  Start: %10lu  Length: %10lu  PID: %d\n",
			(lock.l_type == F_RDLCK) ? "read" : "write",
			(unsigned long)lock.l_start,
			(unsigned long)lock.l_len,
			(int)lock.l_pid);

		if (lock.l_len == 0)
			break;	/* Lock to end of file! */
		lock.l_start += lock.l_len;
		lock.l_len = 0;
		lock.l_pid = 0;
		lock.l_type = lflag;
	}
	if (count == 0)
		printf("    ** no locks found **\n");
}
