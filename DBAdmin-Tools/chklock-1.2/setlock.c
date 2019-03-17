/*
@(#)File:            $RCSfile: setlock.c,v $
@(#)Version:         $Revision: 1.3 $
@(#)Last changed:    $Date: 2000/09/27 21:58:42 $
@(#)Purpose:         Set one or more locks on file(s)
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 2000
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#include <assert.h>
#include <stdio.h>
#include <signal.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>
#include <fcntl.h>
#include "stderr.h"

#define USE_GNU_GETOPT
#include "getopt.h"

typedef struct flock Flock;

static const char usestr[] = "[-Vqv] -f file [-s seek] -[rw] whence,offset,length [-t time]";

#ifndef lint
static const char rcs[] = "@(#)$Id: setlock.c,v 1.3 2000/09/27 21:58:42 jleffler Exp $";
#endif

static void scan_triple(char *opt, Flock *lock)
{
	static const char err1[] = "invalid %s in (whence,offset,length) triple %s\n";
	static const char err2[] = "invalid %s after %s in (whence,offset,length) triple %s\n";
	char *end;
	char *src;
	int whence;
	off_t off;
	off_t len;

	src = opt;
	whence = strtol(src, &end, 0);
	if (end == src || whence < 0 || whence > 2)
		err_error(err1, "whence", opt);
	if (*end != ',')
		err_error(err2, "separator", "whence", opt);
	src = end + 1;
	off = strtol(src, &end, 0);
	if (end == src)
		err_error(err1, "offset", opt);
	if (*end != ',')
		err_error(err2, "separator", "offset", opt);
	src = end + 1;
	len = strtol(src, &end, 0);
	if (end == src)
		err_error(err1, "length", opt);
	if (*end != '\0')
		err_error(err2, "terminator", "length", opt);
	lock->l_whence = whence;
	lock->l_start = off;
	lock->l_len = len;
}

static void handler(int signum)
{
	assert(signum == SIGTERM);
	/* Assume our child completed OK */
	/*puts("** Locks ready **"); */
	/*fflush(stdout); */
	exit(0);
}

int main(int argc, char **argv)
{
	Flock lock;
	char *curfile = 0;
	int fd = -1;
	int opt;
	int vflag = 0;
	int qflag = 1;
	off_t seek;
	pid_t child;
	pid_t parent = getpid();
	unsigned int nap = 0;
	struct sigaction act;

	setarg0(argv[0]);

	if (sigfillset(&act.sa_mask) != 0)
		err_syserr("sigfillset failed: ");
	if (sigdelset(&act.sa_mask, SIGTERM) != 0)
		err_syserr("sigdelset failed: ");
	act.sa_handler = handler;
	act.sa_flags = 0;
	if (sigaction(SIGTERM, &act, 0) != 0)
		err_syserr("failed to set signal handler\n");

	if ((child = fork()) < 0)
		err_syserr("failed to fork\n");
	else if (child != 0)
	{
		/* Wait for child to notify us that they've done the locking */
		int status;
		pid_t corpse;
		while ((corpse = waitpid(child, &status, 0)) != -1 && corpse != child)
			printf("child died: PID %ld (status = 0x%04X)\n", (long)corpse,
					(status & 0xFFFF));
		if (corpse != child)
			error("dying without notification from child\n");
		exit(1);
	}
	else
	{
		/* Child process: do the locking */
		while ((opt = GETOPT(argc, argv, "f:s:r:w:t:qvV")) != EOF)
		{
			switch (opt)
			{
			case 'q':
				qflag = 0;
				break;
			case 'v':
				vflag = 1;
				break;
			case 'f':
				curfile = optarg;
				/* File must be open for reading and writing for general locking */
				if ((fd = open(curfile, O_RDWR)) < 0)
					err_syserr("unable to open file %s for read/write\n", curfile);
				if (vflag)
					printf("%s:\n", curfile);
				break;
			case 'r':
			case 'w':
				if (opt == 'r')
					lock.l_type = F_RDLCK;
				else
					lock.l_type = F_WRLCK;
				scan_triple(optarg, &lock);
				if (fd == -1)
					err_error("no file specified before -%c %s option\n", opt, optarg);
				if (fcntl(fd, F_SETLK, &lock) != 0)
					err_syserr("failed to set lock -%c %s on file %s\n", opt,
							optarg, curfile);
				if (vflag)
					printf("    Type: %-5s, Whence: %d, Offset: %10ld, Length: %10ld\n",
						(lock.l_type == F_RDLCK) ? "read" : "write",
						lock.l_whence, (long)lock.l_start, (long)lock.l_len);
				break;
			case 't':
				nap = strtoul(optarg, 0, 0);
				if (nap == 0)
					error2("invalid sleep time", optarg);
				break;
			case 's':
				seek = strtol(optarg, 0, 0);
				if (seek == 0)
					error2("invalid seek distance", optarg);
				if (fd == -1)
					err_error("no file specified before -s %s option\n", optarg);
				if (lseek(fd, seek, SEEK_SET) != seek)
					err_syserr("unable to seek to %s on file %s\n", optarg, curfile);
				if (vflag)
					printf("    Seek: %10ld\n", (long)seek);
				break;
			case 'V':
				version("SETLOCK", &"@(#)$Revision: 1.3 $ ($Date: 2000/09/27 21:58:42 $)"[4]);
				break;
			default:
				usage(usestr);
				break;
			}
		}

		if (fd == -1 || optind != argc)
			usage(usestr);

		if (qflag)
			err_remark("PID = %lu\n", (unsigned long)getpid());

		if (vflag)
			remark("locks all set");

		if (kill(parent, SIGTERM) != 0)
			err_syserr("failed to notify parent process\n");

		if (nap == 0)
			pause();
		sleep(nap);
		if (vflag)
			remark("exiting");
	}

	return 0;
}
