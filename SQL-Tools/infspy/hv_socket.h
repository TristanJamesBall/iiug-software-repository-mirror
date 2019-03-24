/*-----------------------------------------------------------------------------
 * File name	: hv_socket.h
 * Purpose      : A header file for hv_socket.c {socket functions}
 * Author       : Hannes Visagie
 * Date written : 1998-11-01
 * Port         : Unixware 7.01, SUNOS 7
 * Version      : Ver 1.0
 * TabSize		: 4
 * Notes        : Some of the include files might not be on your system.
 *----------------------------------------------------------------------------*/

#include <sys/types.h>
#include <sys/stat.h>
#include <sys/socket.h> 
#include <netdb.h>
#include <stdarg.h>
#include <fcntl.h>
#include <termios.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <signal.h>
#include <errno.h>
#include <netdb.h>  


#define MAXHOSTNAME 255
extern char *errlogfile;			/* This must be defined global someware */

typedef int int32;					/* 32 bit Integer */
typedef unsigned char uint8;
typedef char int8;


void errlog(char *fmt, ...);
int _isdata(int s, int sec, int usec);
int isdata(int s);
int isdatafast(int s);
int isdataslow(int s);
int open_socket(char *hostname, u_short portnum);
int open_socket_rx(u_short portnum);
int accept_connection(int s);

/* END OF FILE */
