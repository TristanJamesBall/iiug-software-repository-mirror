/*

  Module: @(#)C-Code dbwebd.c 1.5@(#)
 
*/
#include <string.h>
#include <stdlib.h>
#include <errno.h>
#include <stdio.h>
#include <ctype.h>
#include <unistd.h>
#include <utime.h>	
#include <signal.h>
#include <syslog.h>	
#include <sys/time.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <netinet/in.h>
#ifdef BSDI4
	#include <arpa/inet.h>
#endif

#include "dbwebd.h"

char *inet_ntoa(const struct in_addr in);
void dbwebcmd(char *req,int newsockfd,char *dbwebdhome);

char dbwebpid[DBW_MAXLINE];		/* DBWEBD PID FILE */
char dbweb[DBW_MAXLINE];		/* PROGRAM LOCATION */


char *ipdotaddr;     /* IP address of the end connection in dot notation */

/*
	Functions
*/
void clean_string(char *str,char *rm_chars);
int  die(char *msg);
static int reset(void);

static int reset()
{
	fprintf(stderr, "dbwebd: reset\n");
 	return(0);
}


/* 	
	Make sure the passed command is 'safe', the usual request is
	to remove "`"
*/
void clean_string(char *str,char *rm_chars)
{
	char *tmpstr;

	while(*rm_chars)
	{
		while((tmpstr=(char *)strchr(str,(int)*rm_chars)))
			*tmpstr=' ';
		rm_chars++;
	}
}

int main(int argc, char *argv[])
{
    struct sockaddr_in serv_addr;
	struct sockaddr_in cli_addr ;
	struct in_addr     inc;
	FILE *fh;
	static char line[DBW_MAXLINE];
	static char cmdline[DBW_MAXLINE];
	char shwrapper[128];
	char *dbwebdhome;		
	char *eodbweb;
	int child;
	int len;
	int newsockfd;
	int numbytes=1;
	int on=1;
 	int sockfd;


	#ifdef DEBUG
		printf("** Starting dbwebdd **: PID %d - PPID %d\n",getpid(),getppid());
	#endif

	dbwebdhome=(char *)getenv("DBW_HOME");
	if(dbwebdhome){
		len=strlen(dbwebdhome);
		if(len>DBW_MAXLINE-50)
		{	
			fprintf(stderr,"dbwebd: DBW_HOME is too large\n");
			exit(1);
		}
		sprintf(dbwebpid, "%s/DBWEBPID", dbwebdhome);
		sprintf(dbweb, "%s/dbweb", dbwebdhome);
	}
	else
	{
		printf("dbwebd: No DBW_HOME\n");
		exit(1);
	}
	sprintf(shwrapper,"%s/dbwebd.sh",DBW_BINPATH);
	if(!(fh=fopen(shwrapper,"r")))
	{
		printf("[Shell Wrapper] %s Not Found\n",shwrapper);
		exit(1);
	}
	fclose(fh);
	#ifdef DEBUG
		printf("dbwebd: making initial connection...\n");
	#endif
	if((sockfd=socket(AF_INET,SOCK_STREAM,0))<0)
	{
		fprintf(stderr, "dbwebd: Can't open socket\n");
		exit(1);
	}
	#ifdef DEBUG
		printf("dbwebd: socket connected ok: %d\n",sockfd);
	#endif

	(void)setsockopt(sockfd,SOL_SOCKET,SO_REUSEADDR,(char *)&on,sizeof on);

    memset((char *)&serv_addr,0,sizeof(serv_addr));
    serv_addr.sin_family = AF_INET;
    serv_addr.sin_addr.s_addr = htonl(INADDR_ANY);
    serv_addr.sin_port = htons(DBW_PORT);

    #ifdef DEBUG 
		printf("dbwebd: binding to socket...\n");
	#endif
    if(bind(sockfd,(struct sockaddr *)&serv_addr,sizeof(serv_addr))<0)
	{
    	fprintf(stderr,"dbwebd: Can't bind to port %d [%d]- \n", DBW_PORT,errno);
		if(errno==125)	
			fprintf(stderr,"dbwebd: Port in use\n");
		exit(2);
    }
    #ifdef DEBUG 
		printf("dbwebd: socket bound to port OK...\n");
	#endif


	/*
	* OK this this the parent/child forking stuff
	*/
	
	if((child=fork())!=0)
	{
		#ifdef DEBUG
			printf("dbwebd:trying to open pid file %s\n", dbwebpid);
		#endif
		fh=fopen(dbwebpid,"w");
		if(fh)
		{
			fprintf(fh, "%d ", child);
			fclose(fh);
		}
		exit(0);  
	}

	setsid();					/* release tty */

	#ifndef ZOMBIE
		signal(SIGCHLD,SIG_IGN);
	#endif /* NO ZOMBIE */


	/*
		Now start listening
    */
	listen(sockfd, 250);

	for(;;)
	{
		#ifdef DEBUG
			printf("dbwebd: about to accept\n");
		#endif
		len=sizeof(cli_addr);
		newsockfd=accept(sockfd,(struct sockaddr*)&cli_addr,&len);
		if(newsockfd<0)
		{
			#ifdef DEBUG
				printf("dbwebd: accept: %d : %d\n", newsockfd, errno);
			#endif
			if(errno==EINTR)
				continue;
			else
			{
				#ifdef DEBUG
					printf("dbwebd: sleeping prior to signal");
				#endif
				sleep(5);
				/* Just to be safe we'll reset */
				signal(SIGHUP,(void *)reset);
				continue;
			}
		}

		inc.s_addr=cli_addr.sin_addr.s_addr;
		ipdotaddr=(char *)inet_ntoa(cli_addr.sin_addr);
		#ifdef DEBUG
			printf("dbwebd: Duck incoming: %u - %s\n",inc.s_addr,ipdotaddr);
		#endif
	
		/*
			Now do the Child stuff
	 	*/
 		if((child=fork())<0)
			die("fork error"); 
	
		if (child != 0)
		{			
			close(newsockfd);
			#ifdef ZOMBIE
				#ifdef DEBUG
					printf("dbwebd: waiting for infantcide...\n");
				#endif
				wait(&status);
				#ifdef DEBUG
					printf("dbwebd: child cleaned: %d\n", status);
				#endif
			#else
				#ifdef DEBUG
					printf("dbwebd: cleaned up child\n");
				#endif
			#endif /* ZOMBIE */
		}
		else 
		{	
			/* No funnies if someone tries SIGHUP'ing the child */
			signal(SIGHUP,SIG_IGN);
			close(sockfd); 
			/*
  			Now start doing the real work
			*/
			memset(line,'\0',DBW_MAXLINE);
			while(numbytes>0)
			{
				numbytes=read_data(newsockfd,line,DBW_MAXLINE);
				strcat(cmdline,line);
				eodbweb=&cmdline[strlen(cmdline)-7];
				if(!strcmp(eodbweb,"<DBWEB>"))
				{
					numbytes=0;
					cmdline[strlen(cmdline)-7]='\0';
				}
				else
					memset(line,'\0',sizeof(line));
			}
			dbwebcmd(cmdline,newsockfd,dbwebdhome);
			close(newsockfd);
			exit(0);
		}
	}
}

/*
  OK can't cope just die painlessly
 */
int die(char *msg)
{
	static char message[DBW_MAXLINE];

	sprintf(message, "dbwebd: %s\n", msg);
	fprintf(stderr, message);
	exit(1);
}


/*
	Execute the requested command
*/

void dbwebcmd(char *req, int newsockfd,char *dbwebdhome)
{
	FILE *fp1;
	char shwrapper[128]; 
	char dbwebd_cmd[DBW_MAXLINE]; 
	char fname[128]; 
	char reply[DBW_MAXLINE];
	int  numbytes=0;

	#ifdef DEBUG
		fprintf(stdout, "dbwebd:  req:%s", req);
	#endif

	sprintf(fname,"%s/dbwebd.%-d",dbwebdhome,rand());
	sprintf(shwrapper,"%s/dbwebd.sh",DBW_BINPATH);

	#ifdef DEBUG
		fprintf(stderr,"dbwebd: command %s %s\n", shwrapper,req);
	#endif

	sprintf(dbwebd_cmd,"%s  %s >%s 2>&1 ",shwrapper,req,fname);
	clean_string(dbwebd_cmd,"`");
	system(dbwebd_cmd);

	if(!(fp1=fopen(fname,"r")))
	{
		printf("[Permissions] DBWebd Results File");
		exit(DBW_ERR_EAUTH);
	}

	while(fgets((char *)&reply,DBW_MAXLINE,fp1)!=NULL)
		numbytes=write_data(newsockfd,reply,strlen(reply));
	sendeot(newsockfd);
	fclose(fp1);
	unlink(fname);

}

