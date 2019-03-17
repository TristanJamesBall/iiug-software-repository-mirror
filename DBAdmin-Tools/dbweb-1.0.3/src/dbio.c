/*

	Module: @(#)C-Code dbio.c 1.5@(#)

*/

#include <stdio.h>
#include <unistd.h>
#include <ctype.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <netdb.h>
#include <signal.h>
#include "dbwebd.h"
#include "dbweb.h"

/*
 Basic prototypes  for pages
*/
static const char   VER_DBIO_C[] ="@(#)C-Code dbio.c 1.5@(#)";

static int tout_connection(void);

/*
	Timed out on the connection attempt
*/

static int tout_connection()
{
	fprintf(stderr, "dbwebd: connection timed out\n");
	return(0);
}


/*
	Generic socket reader
*/
int read_data(int s, char *buf, int n)
{
	int bcount=0;
	int br=0;

	#ifdef DEBUG 
		printf("read_data: [%d]..%s..\n",n,buf);
	#endif

	/*
		While data is being presented just read it
	*/
	while(bcount<n)
	{
		#ifdef DEBUG 
			printf("Loop: bcount:%d  n:%d buf:%s\n", bcount,n,buf);
		#endif
		if((br=read(s,buf,n-bcount))>0)
		{
			bcount+=br;
			buf+=br;
		}
		if(br<0)
			return(-1);
		return(bcount);
	}
	return(0);
}

/*
	Generic Write to socket
*/
int write_data(int s, char *buf, int n)
{
	int bcount=0;
	int br=0;

	#ifdef DEBUG 
		printf("write_data: -[%d]..%s..\n",n,buf);
	#endif

	/*
		While there is data to write send it to the socket
	*/
	while(bcount<n)
	{
		#ifdef DEBUG 
			printf("Loop: bcount:%d  n:%d buf:%s\n", bcount,n,buf);
		#endif
		if((br=write(s,buf,n-bcount))>0)
		{
			bcount+=br;
			buf+=br;
		}
		if(br<0)
			return(-1);
		/* Return number of bytes written */
		return(bcount);
	}
	/* This should be unreachable but just in case */
	return(0);
}

/*
	Rather than relying on the alarm to close the send, 
	put an end of record marker instead.  This is really 
	to save a little time, 'cos the alarm is set to 5 seconds
*/
void sendeot(int fh)
{
	char eodbweb[10];

	strcpy(eodbweb,"<DBWEB>");
	write_data(fh,eodbweb,strlen(eodbweb));
}

/*
	Make the connection
*/
int call_connection(char *hostname)
{ 
	struct hostent *hp=0;
	int                sockfd;
	struct sockaddr_in serv_addr;
	struct in_addr     in;
	
	/* 
		Loose the leading spaces 
	*/
	while(isspace((int)*hostname))
		hostname++;

	/*
		Is this a dot notation or a name
	*/
	if((in.s_addr=inet_addr(hostname))==-1) 
	{ 
		/*
			Ok not in 'dot' format so use the name to get the ip, 
			use the standard host up code, which by default is 
			DNS etc aware
		*/
		if(*hostname=='\0') 
		{
			#ifdef DEBUG
				printf("dbwebd: Local hostname\n");
			#endif
			hp=gethostbyname("localhost");
		}
		else 
			hp=gethostbyname(hostname);

		/*
			If I have not idea who you are then report else
			Ok populate the structure for the final connection
		*/
		if(hp==NULL) 
		{
			fprintf(stderr, "dbwebd: Unknown host: %s\n", hostname);
			return(-1);
		}
		else
			memcpy(&in.s_addr, hp->h_addr, hp->h_length);
	}

	/*
		Ok if we've got this far we know enought to try and 
		open the port
	*/
	memset((char *)&serv_addr,0,sizeof(serv_addr));
	serv_addr.sin_family=AF_INET;
	serv_addr.sin_addr.s_addr=in.s_addr;
	serv_addr.sin_port=htons(DBW_PORT);
	/*
		If the server is not there I can wait but it takes a while so
		let's hack our way out
	#ifdef SIGSETJMP
		if(sigsetjmp(env,1)!= 0) 
			#ifdef DEBUG
				printf("CALLING SETJMP\n");
			#endif
	#else
		if(setjmp(env)!=0) 
			#ifdef DEBUG
				printf("CALLING SETJMP\n");
			#endif
	#endif
	*/

	signal(SIGALRM, (void (*)(int))tout_connection);
	alarm(DBW_ALARM);

	/* 
		open socket
	*/
	if((sockfd=socket(AF_INET,SOCK_STREAM,0))<0)
	{
		fprintf(stderr, "dbwebd: Can't open requested socket\n");
		sockfd=-1;
	}
	else if(connect(sockfd,(struct sockaddr *)&serv_addr,sizeof(serv_addr))<0)
	{
		fprintf(stderr,"dbwebd: can't connect to dbwebd @ %s\n",hostname);
		sockfd=-1;
	}
	alarm(0);
	return(sockfd);
}

