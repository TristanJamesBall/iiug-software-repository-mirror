/*------------------------------------------------------------------------------
 * File name    : infspy.c
 * Purpose      : To log informix SQL statements for all users/programs where
 *				: we cannot use SQL explain such as third party apps with no
 *				: source code. The SQL can be annalized to check for correct
 *				: indexes, primary keys, etc ...
 * Author       : Hannes Visagie
 * Date written : 1998-11-01
 * Port         : Unixware 7, Also to SUNOS 7
 * Version      : Ver 1.0
 * TabSize      : 4
 *----------------------------------------------------------------------------*/


#include "hv_socket.h"					/* All socket related system calls */
//#include "hv_inflog.h"				/* All the informix log functions  */


/*--- Extra include files that may ne be needed on your OS --- */
#include <stdlib.h>	
#include <stdio.h>	
#include <string.h>
#include <signal.h>
#include <errno.h>
#include <netdb.h>
#include <sys/wait.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/resource.h>


/*--- Some defines ---*/ 
#define PORTNUM 5010 				/* random port number, we need something */
#define INFPORT 1526				/* Informix read tcp listen in sql hosts */
#define INFHOST "199.1.6.2"			/* Informix read tcp listen in sql hosts */

char *errlogfile = "/var/log/sql.log";		/* All logs go here + stdio */


/*--- Fuction prototypes ---*/
void fireman();
void do_something();
void cleanup();


/*--- Only one global var needed for cleanup purposes ---*/
int global_s;								/* Global var socket listen */



/*----------------------------------- MAIN -----------------------------------*/


/*------------------------------------------------------------------------------
 * Function     : main()
 * Description  : The start of the main program.  Will open a socket on PORTNUM
 *				: and wait for a connection. Accept and fork a child that will
 *				: try to connect to a Informix Database TCP listener.
 * Returns      : Nothing
 * Notes		: Sometimes when we break the listener, it will not close the
 *				: socket. When we try to run the listener again, we get socket
 *				: in use. It takes a wile for the socket to be free by the OS.
 *				: Workaround to use a new PORTNUM.
 *				: Next release it will be fixed.
 *----------------------------------------------------------------------------*/
main() 
{

	int s; 

	errlog("--- Informix SQL Logger, Listen to port:%d ---\n", PORTNUM);

	if ((global_s = open_socket_rx(PORTNUM)) < 0)  /* plug in the phone */
	{
 		perror("establish"); 
		exit(1); 
	}

 	if (signal(SIGINT, SIG_IGN) != SIG_IGN) signal(SIGINT, cleanup);
 	if (signal(SIGQUIT, SIG_IGN) != SIG_IGN) signal(SIGQUIT, cleanup);
 	if (signal(SIGTERM, SIG_IGN) != SIG_IGN) signal(SIGTERM, cleanup); 
 	signal(SIGCHLD, fireman);  			/* this eliminates zombies */


 	for (;;) 							/* loop for phone calls */
	{
 		signal(SIGCHLD, fireman);  		/* this eliminates zombies */


 		if ((s= accept_connection(global_s)) < 0) /* get a connection */
		{
 			if (errno == EINTR) 		/* EINTR might happen on accept(), */
 				continue; 				/* try again */ 
			perror("accept"); /* bad */ 
			exit(1); 
		}

 		switch(fork())  				/* try to handle connection */
		{
 			case -1 : /* bad news. scream and die */ 
						perror("fork"); 
						close(global_s); 
						close(s);
 						exit(1); 
			case 0 : /* we're the child, do something */ 
						do_something(s); 
						close(s);
						exit(0);
 			default : /* we're the parent so look for */ 
						close(s); /* another connection */
 						continue; 
		} 
	} 
}


/*------------------------------------------------------------------------------
 * Function     : void fireman();
 * Description  : As children die we should get catch their returns,
 *				: or else we get zombies. Bad thing. 
 *				: fireman() catches falling children. 
 * Returns      : Nothing
 *----------------------------------------------------------------------------*/
void fireman()
{ 
	int wstatus;  

	while(wait3(&wstatus,WNOHANG,NULL) > 0) ;  
}


/*------------------------------------------------------------------------------
 * Function     : void cleanup();
 * Description  : Close the global socket that is listening for connections.
 * Returns      : Nothing
 *----------------------------------------------------------------------------*/
void cleanup()
{
	close(global_s);
	exit(0);
}


/*------------------------------------------------------------------------------
 * Function     : void do_something(int s)  
 * Description  : This is the function that plays with the socket. 
 * 				: It will be called after getting a connection.
 * Returns      : Nothing
 *----------------------------------------------------------------------------*/
void do_something(int s)
{
 	/* do your thing with the socket here : : */ 
	connect_informix(s, INFHOST, INFPORT);
}


/* END OF FILE */
