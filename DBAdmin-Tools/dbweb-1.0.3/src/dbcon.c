/*

	Module: @(#)C-Code dbcon.c 1.11@(#)

	This module opens the sqlhosts file and displays the list
	of connections available to all the instances that can be 
	seen.  All non local shm connections are not displayed

	Functions
		getcon
		tokenline
		hostcmp
		getip

*/


#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <netdb.h>
#include <unistd.h>
#include "dbweb.h"

char VER_DBCON_C[] ="@(#)C-Code dbcon.c 1.11@(#)";

/* Prototype stuff */
void tokenline(char *p_line, server *ifxserver, int maxitems);
short  hostcmp(char *hostname, char *ifxhost);
char *getip(char *hostname, char *hostip);

/*
	Main control function for the connection information
*/
void getcon(char *sqlhosts)
{
	server ifxserver;
	FILE *fp1;
	char line[120];
	char hostname[DBW_HOST_SIZE];
	char *contype;
	
	/* Open sqlhosts */
	if (!(fp1 = fopen(sqlhosts, "r")))
	{
		html_error("[env] sqlhosts not found");
		exit(DBW_ERR_FILENF);
	}

	/*
		We need to know the hostname from connection filtering
	*/
	gethostname(hostname, DBW_HOST_SIZE);

	/*
		Start html
	*/
	html_separator();
	html_start_tab(4);
	html_tabline();
	html_line(TRUE);
	html_dispstr(25,"Informix Server",1);
	html_dispstr(25,"Connection",1);
	html_dispstr(25,"Hostname",1);
	html_dispstr(25,"Service",1);
	html_line(FALSE);
	html_tabline();

	if (!(params[DBW_PINST]=(cmdline *)malloc(sizeof(cmdline))))
	{
		html_error("[memory] params structure");
		exit(DBW_ERR_MEMALLOC);
	}

	numparams++;	/* Global? Ick! Will be sorted at some point */
	while(fgets(line,sizeof(line),fp1)!=NULL)
	{
		/*
		 	Ignore the comments and blank lines
		*/
		if (line[0] == '#' || line[0] == '\n')
			continue;

		tokenline(line, &ifxserver, 4);
		/*
			If it is an shm or ipc connection and not local then 
			don't display the connection
		*/
		contype=&ifxserver.ifxctype[5];
		if(((strcmp(contype,"shm")!=0)&&(strcmp(contype,"ipc")!=0))||(!hostcmp(ifxserver.host,hostname)))
		{
			sprintf(params[DBW_PINST]->name,"conn");
			sprintf(params[DBW_PINST]->value,"%s",ifxserver.ifxsrv);
			html_line(TRUE);
			html_disp_nav(25,params[DBW_PINST]->value,0);
			html_dispstr(25,ifxserver.ifxctype,0);
			html_dispstr(25,ifxserver.host,0);
			html_dispstr(25,ifxserver.ifxserv,0);
			html_line(FALSE);
			html_tabline();
		}
	}
	/*
	Close html
	*/
	html_stop_tab();
	html_separator();

	/* Close everything that you open */
	fclose(fp1);
}

/*
	Take the passed line and strip out the bits that are required, 
	and put them in the structure
*/
void tokenline(char *p_line, server *ifxserver, int maxitems)
{
	int item=0;
	char *strp;

	while(item<maxitems)
	{
		strp=strtok(p_line," \t");
		while(strp) 
		{
			switch(item++)
			{
				case(0):
					strcpy(ifxserver->ifxsrv,strp);
					break;
				case(1):
					strcpy(ifxserver->ifxctype,strp);
					break;
				case(2):
					strcpy(ifxserver->host,strp);
					break;
				case(3):
					strcpy(ifxserver->ifxserv,strp);
					break;
				default:
					break;
			}
			strp=strtok(NULL," \t");
		}
	}
}

/*
	Is the host from the sqlhosts file the same as the host being 
	returned by the OS, ie compare IPs
*/
short hostcmp(char *hostname, char *ifxhost)
{
	char hostip[32];
	char ifxhostip[32];

	hostip[0]='\0';
	ifxhostip[0]='\0';

	return(strcmp(getip(hostname,hostip),getip(ifxhost,ifxhostip)));

	/*return(strcmp(hostip,ifxhostip));*/
}

/*
	Get the ip for the passed host, if this fails then error out.
*/
char *getip(char *hostname, char *hostip)
{
	struct hostent *hp;
	struct in_addr in;

	hp=gethostbyname(hostname);
	if(hp==NULL)
		exit(DBW_ERR_HOSTINFO);
	memcpy(&in.s_addr, *hp->h_addr_list, sizeof (in.s_addr));
	strcpy(hostip,inet_ntoa(in));
	return(hostip);
}
