/*------------------------------------------------------------------------------
 * File name    : hv_socket.c
 * Purpose      : Functions to create connections {sockets}
 * Author       : Hannes Visagie
 * Date written : 1998-11-01
 * Port     	: Unixware 7, Also to SUNOS 7                                   
 * Version  	: Ver 1.0
 * TabSize		: 4
 *----------------------------------------------------------------------------*/

#include "hv_socket.h"


/*------------------------------------------------------------------------------
 * Function		: void errlog(const char *fmt, ...)
 * Description	: Logs to stderr and to logfile
 * Returns		: Nothing
 *----------------------------------------------------------------------------*/
int _errlog_first = 1;

void errlog(char *fmt, ...)
{
	va_list ap;
	FILE * fout;
	time_t t;
	char str[100];
	struct tm *timeptr;

	str[0] = 0;
	t = time(NULL);
	timeptr = localtime(&t);
	if (_errlog_first)
	{
		_errlog_first = 0;
		strftime(str, sizeof(str), "%Y-%m-%d %T", timeptr);	
/*		cftime(str, "%N", &t); */
	}
/*	else cftime(str, "%T", &t); */
	else strftime(str, sizeof(str), "%T", timeptr);	

	fout = fopen(errlogfile, "a");
	if (fout == NULL)
	{
		perror(errlogfile);
		exit(1);
	}

   	va_start(ap, fmt); 
	fprintf(stderr, "%s ", str);
    vfprintf(stderr, fmt, ap);
	fprintf(fout, "%s ", str);
    vfprintf(fout, fmt, ap);
    va_end(ap);

	fflush(stderr);
	fflush(fout);
	fclose(fout);
} 



void errlog1(char *fname, char *fmt, ...)
{
	va_list ap;
	FILE * fout;
	char str[100];


	fout = fopen(fname, "a");
	if (fout == NULL)
	{
		perror(fname);
		exit(1);
	}

   	va_start(ap, fmt); 
    vfprintf(stderr, fmt, ap);
    vfprintf(fout, fmt, ap);
    va_end(ap);

	fflush(stderr);
	fflush(fout);
	fclose(fout);
} 



/*------------------------------------------------------------------------------
 * Function		: int _isdata(int s, int sec, int usec)
 * Description	: Check if there is any data readable on socket, timing out
 *				: after seconds, milliseconds. 
 * Returns		: Returns 1 if data, else 0 no data
 *----------------------------------------------------------------------------*/
int _isdata(int s, int sec, int usec)
{
        int res = 0;
        struct timeval timeout;
        fd_set readmask;


        /*--- Setup the readmask and the timeout values ---*/
        readmask.fds_bits[0] = 1 << s;
        FD_ZERO(&readmask);
        FD_SET(s, &readmask);
        timeout.tv_sec = sec;
        timeout.tv_usec = usec;

        res = select(s+1, &readmask, 0, 0, &timeout);
		if (res < 0) res = 0;

		if (FD_ISSET(s, &readmask)) return(res);
		return(0);
}


/*------------------------------------------------------------------------------
 * Same as _isdata, times out after 10 seconds
 *----------------------------------------------------------------------------*/
int isdata(int s)
{
	return(_isdata(s, 10, 0));
}


/*------------------------------------------------------------------------------
 * Same as _isdata, times out after 500 milliseconds
 *----------------------------------------------------------------------------*/
int isdatafast(int s)
{
	return(_isdata(s, 0, 500));
}


/*------------------------------------------------------------------------------
 * Same as _isdata, times out after 1 minute
 *----------------------------------------------------------------------------*/
int isdataslow(int s)
{
	return(_isdata(s, 60, 0));
}



/*------------------------------------------------------------------------------
 * Function     : int open_socket(char *hostname, u_short portnum)
 * Description  : Opens a socket a remote host on portnumber
 * Returns      : Returns the socket, or -1 if a error
 *----------------------------------------------------------------------------*/
int open_socket(char *hostname, u_short portnum)
{
	char *fn = "open_socket:";
	struct sockaddr_in sa;
 	struct hostent *hp; int a, s;


 	/*--- Get our address info ---*/
    hp = gethostbyname(hostname);
    if (hp == NULL)
    {
		errno = ECONNREFUSED;
      /*  errlog("%s gethostbyname error %d\n", fn, h_errno); */
        errlog("%s gethostbyname error %d\n", fn, errno);
        return(-1);
    }


 	bzero(&sa,sizeof(sa));
 	bcopy(hp->h_addr,(char *)&sa.sin_addr,hp->h_length); /* set address */

 	sa.sin_family= hp->h_addrtype; 
	sa.sin_port= htons(portnum);
	s = socket(hp->h_addrtype,SOCK_STREAM,0);
    if (s == -1)
    {
        errlog("%s socket error %d\n", fn, errno);
        return(-1);
    }


	/*--- Connect, 0 OK, -1 err ---*/
 	if (connect(s, (struct sockaddr *)&sa,sizeof(sa)) < 0) 
	{
		errlog("%s connect error %d\n", fn,errno);
	 	close(s); 
		return(-1); 
	}

 	return(s); 
}



/*------------------------------------------------------------------------------
 * Function     : int open_socket_rx( u_short portnum)
 * Description  : Opens a socket and listen on portnumber
 * Returns      : Returns the socket, or -1 if a error
 *----------------------------------------------------------------------------*/
int open_socket_rx(u_short portnum)
{
	char *fn = "open_socket_rx:";
    char myname[MAXHOSTNAME+1];
    int s;
    struct sockaddr_in sa;
    struct hostent *hp;

    bzero(&sa,sizeof(sa));                  /* clear our address */

    /* Who are we? , 0 OK, -1 error */
    if (gethostname(myname, MAXHOSTNAME))
    {
        errlog("%s gethostname\n", fn);
        return(-1);
    }

    /* Get our address info */
    hp = gethostbyname(myname);
    if (hp == NULL)
    {
       	errno = ECONNREFUSED;
     /*   errlog("%s gethostbyname error %d\n", fn, h_errno); */
        errlog("%s gethostbyname error %d\n", fn, errno);
        return(-1);
    }

   /* Create Socket, -1 Error, > 0 OK */
    sa.sin_family = hp->h_addrtype;     /* this is our host address */
    sa.sin_port = htons(portnum);       /* this is our port number */
    s = socket(AF_INET,SOCK_STREAM,0);
    if (s == -1)
    {
        errlog("%s socket error %d\n", fn, errno);
        return(-1);
    }

    /* Bind address to socket, 0 OK, -1 error */
    if (bind(s, (struct sockaddr *)&sa, sizeof(sa)))
    {
        errlog("%s bind error %d\n", fn, errno);
        close(s);
        return(-1);
    }

    listen(s, 3); /* max # of queued connects */
    return(s);
}



/*------------------------------------------------------------------------------
 * Function     : int accept_connection(int s)
 * Description  : Accept a connection, socket created with establish.
 * Returns      : Returns the socket, or -1 if a error
 *----------------------------------------------------------------------------*/
int accept_connection(int s)
{
    struct sockaddr_in isa;     		/* address of socket */
    size_t i;               			/* size of address */
    int t;                      		/* socket of connection */

    i = sizeof(isa);            		/* find socket's address */
    getsockname(s,(struct sockaddr *)&isa,&i);  /* for accept() */
    t = accept(s,(struct sockaddr *)&isa,&i);
    if (t < 0) return(-1);				/* No connection */

    return(t);							/* accept connection if there is one */
}



/* END OF FILE */
