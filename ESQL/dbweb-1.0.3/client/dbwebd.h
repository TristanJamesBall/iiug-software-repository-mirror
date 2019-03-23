/*
	Module: @(#)Include dbwebd.h 1.3@(#)
	
*/
#include <stdio.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <sys/signal.h>
#include <sys/wait.h> 
#include <syslog.h>  
#include <setjmp.h> 

#include "config.h"
#ifndef DBW_BUFFSIZE
	#define DBW_BUFFSIZE 65536
#endif

#ifndef DBW_ERR_EAUTH
	#define DBW_ERR_EAUTH 5
#endif


#define DEBUG
#undef  DEBUG

#ifndef DBWEBD_H  /* To handle multiple includes */
	#define DBWEBD_H

	void sendeot(int fh);

	int call_connection(char *hostname);
	int read_data(int s, char *buf, int n);
	int write_data(int s, char *buf, int n);

#endif


