/* readn.c - Non-blocking read function.  Options, depending on the value of
 * flag to behave like fgets, similarly with an arbritrary EOR string, or after
 * a fixed length.  Timeouts are supported.  
 */

/*
   RCS Header:
   -----------
   $Header: /bb/source/db/mstrserv/RCS/readn.c,v 1.1 1998/07/17 14:55:10 kagel Exp $

   RCS Log:
   --------
   $Log: readn.c,v $
 * Revision 1.1  1998/07/17  14:55:10  kagel
 * Initial revision
 *

*/

static char RCSHeader[] = "$Header: /bb/source/db/mstrserv/RCS/readn.c,v 1.1 1998/07/17 14:55:10 kagel Exp $";
static char RCSWhat[] = "$What:  <@(#) readn.c,v	1.1>  $ $Date: 1998/07/17 14:55:10 $";
static char RCSCompile[] = "$cc: " __FILE__ " " __DATE__ " " __TIME__ " $";

#include <stdlib.h>
#include <stdio.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/signal.h>
#include <sys/errno.h>
#include <limits.h>

#define FEXPNL   1
#define FEXPST   2
#define FREQRD   4

extern int errno;
int readn_errno = 0;

static int timeout_secs = 10;
static int timeout_usec = 0;

void set_timeout( int secs, int usec ) {
    timeout_secs = secs >= 0 ? secs : timeout_secs;
    timeout_usec = usec >= 0 ? usec : timeout_usec;
    if (timeout_usec > 1000000) {
	timeout_secs += (timeout_usec / 1000000);
	timeout_usec %= 1000000;
    }
}

int readn( int fd, char *buf, int len, int flag )
{
    char *ptr = buf, EndOfRec[1024];
    long nread = 0, nready=0, nleft = len, tread = 0, nl=0, str=0, reqd=0, adj;
    fd_set readfds;
    long maxfd = fd + 1;
    struct timeval starttime, currtime, maxtime;
    
    readn_errno = 0;
    if (flag & FEXPNL) {
	nl=1;
    }
    if (flag & FEXPST) {
	str=1;
	strcpy( EndOfRec, buf );
	adj = strlen( EndOfRec );
    }
    if (flag & FREQRD)
	reqd=1;
    errno = 0;
    signal( SIGPIPE, SIG_IGN );
    FD_ZERO( &readfds );
    FD_SET( fd, &readfds );
    if (timeout_secs || timeout_usec) {
	maxtime.tv_sec = timeout_secs;
	maxtime.tv_usec = timeout_usec;
	gettimeofday( &starttime, NULL );
        currtime.tv_sec = starttime.tv_sec;
        currtime.tv_usec = starttime.tv_usec;
    }
    
    while (1) {
        if (nready && FD_ISSET( fd, &readfds )) {
            nread = read(fd, ptr, 1);
            if ((ssize_t)nread < 0
                && (errno != EAGAIN && errno != EWOULDBLOCK))
            {
                return (ssize_t)LONG_MIN; /* error, return HUGE negative */
            } else if ((ssize_t)nread < 0)
                nread = 0;
            nleft -= nread;
            tread += nread;
            ptr   += nread;
	    *ptr = (char)0;
            if (nleft == 0)
                break;
	    if (nl && *(ptr-nread) == '\n')
		break;
	    if (str && strncmp( EndOfRec, (ptr-adj), adj ) == 0)
		break;
        }
        if (timeout_secs || timeout_usec) {
            maxtime.tv_sec -= (currtime.tv_sec - starttime.tv_sec);
            maxtime.tv_usec -= (currtime.tv_usec - starttime.tv_usec);
            if (maxtime.tv_usec < 0) {
                maxtime.tv_sec--;
                maxtime.tv_usec += 1000000;
            }
            if (maxtime.tv_sec < 0
                || (maxtime.tv_sec == 0 && maxtime.tv_usec <= 0)) {
                readn_errno = -6;
                if (tread) {
                    return (-1 * (ssize_t)tread);
                } else
                    return LONG_MIN;
            }
            starttime.tv_sec = currtime.tv_sec;
            starttime.tv_usec = currtime.tv_usec;
        }
        FD_ZERO( &readfds );
        FD_SET( fd, &readfds );
        nready = select( fd + 1, &readfds, NULL, NULL, &maxtime );
        if (timeout_secs || timeout_usec)
            gettimeofday( &currtime, NULL );
    }

    return tread;
}
