/*

 * Module: @(#)C-Code dbcom.c 1.4@(#)
 
*/


/* 
	All the boring stuff
*/
#include <string.h>
#include <stdlib.h>
#include <errno.h>

#include <sys/stat.h>
#include <sys/signal.h>
#include <ctype.h>
#include <sys/time.h>
#include <sys/types.h>
#include <unistd.h>
#include <stdio.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <netdb.h>
#include <sys/wait.h>
#include <syslog.h>  
#include <setjmp.h>   

/*
	Our includes
*/

#include "dbwebd.h"

static const char   VER_DBCOM_C[] ="@(#)C-Code dbcom.c 1.4@(#)";

short getremotedata(char *machine,char *cmdreq,char *remotedata);
 
/*
	Get the remote data, and put the reply in the remotedate buffer
*/
short getremotedata(char *machine, char *cmdreq, char *remotedata)
{
	int   sockfd;
	char  msgbuf[DBW_MAXLINE];
	char  *eodbweb;
	int   numbytes=0;
	int   datasize=DBW_BUFFSIZE;

	#ifdef DEBUG
		printf("IN getremotedata: machine:%s cmdreq:%s\n", machine,cmdreq);
	#endif

	/*
		Must have a socket connection to talk on
	*/
	sockfd=call_connection(machine);
	if(sockfd>0)
	{
		/*
			Send the request, and then tell the other end we've finished, 
			use strncat for the data concat to ensure we catch all the 
			data when the return buffer is exactly full
		*/
		numbytes=write_data(sockfd,cmdreq,strlen(cmdreq));
		sendeot(sockfd);

		numbytes=1;
		while(numbytes>0)
		{
			/*
				Clear down the msgbuf so we know it's safe, and start
				getting the reply, just set the entire contents to null
			*/
			memset(msgbuf,'\0',DBW_MAXLINE);
			/*
				Get the data and set the end of message marker
			*/
			numbytes=read_data(sockfd,msgbuf,DBW_MAXLINE);
			eodbweb=&msgbuf[numbytes-7];
			/*
				Before we stick in the remotedata make sure
				there's enough space
			*/
			if((int)(strlen(remotedata)+numbytes)>=(int)datasize)
			{
				datasize+=DBW_BUFFSIZE;
				remotedata=(char *)realloc(remotedata,datasize);
			}
			/*
				Have we got all the data
			*/
			if(!strcmp(eodbweb,"<DBWEB>"))
			{
				msgbuf[numbytes-7]='\0';
				strcat(remotedata,msgbuf);
				numbytes=0;
			}
			else
				strncat(remotedata,msgbuf,DBW_MAXLINE);
		}
	}
	close(sockfd);
	return(0);
}

