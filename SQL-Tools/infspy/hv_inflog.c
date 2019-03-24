/*------------------------------------------------------------------------------
 * File name    : hv_inflog.c
 * Purpose      : Functions to log informix sql
 * Author       : Hannes Visagie
 * Date written : 1998-11-01
 * Port         : Unixware 7, Also to SUNOS 7
 * Version      : Ver 1.0
 * TabSize      : 4
 *----------------------------------------------------------------------------*/


#include "hv_socket.h"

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

typedef short    int16;                  /* 16 bit Integer */
typedef struct
{
    int16   func;
    int16   pare;
    int16   len;
}
inf_header;

typedef struct
{
    int16   h1;
    int16   inf_err;
    int16   isam_err;
    int16   h4;
    int16   len;
	char str;
}
inf_header1;

void connect_db_nolog(int client, int server);
void connect_db_log(int client, int server, char *fname);

/*------------------------------------------------------------------------------
 * Function     : int connect_informix(int client, char *infhost, u_short infport)
 * Description  : Check if socket1 is a informix product trying to connect
 *              : If so then depending on code, {user version} connect to 
 *				: a informix listener {socket2} with loggin or no logging
 * Returns      : Returns 1 if data, else 0 no data
 * Notes		: Still give problems when not using dbaccess dbname
 *----------------------------------------------------------------------------*/
int connect_informix(int client, char *infhost, u_short infport)
{
	int server;
	char buf[1024];
	char *ptr;
	int j;
	int n;
	int i;
	char user[100];
	char version[10];
	char infserial[15];
	char fname[100];


	/*--- Get sqlexec version ---*/
    if (isdatafast(client))
    {
        bzero(&buf,sizeof(buf));
        j = read(client, buf, sizeof(buf)-1);
        if (j < 0) 
		{
			errlog("No data from sender\n");
			return(1);
		}
	}
	/*    for (i=0; i<j; i++) 
		{
			if (isprint(buf[i])) printf("%c", buf[i]);
			else printf("X");
		}
		printf("\n");   */


	ptr = strstr(buf, "sqlexec");
	if (*ptr == NULL)
	{
		errlog("No sqlexec found\n");
		return(1);
	}
	if ((ptr-buf) != 10)
	{
		errlog("sqlexec not at position 10\n");
		return(1);
	}


	/*--- Get User ---*/
	bzero(&user, sizeof(user));
	for (i=0; i<sizeof(user); i++)
	{
		if ((buf[18+i] == 0) || (buf[18+i] == ' ')) break;
		user[i] = buf[18+i];
	}
	while ((buf[18+i] != 0) && (buf[18+i] == ' ')) i++;	
	if (buf[18+i] == 0) 
	{
		puts(buf+10);
		errlog("User = [%s], no version\n", user);
		return(1);
	}


	/*--- Get Version ---*/
	bzero(&version, sizeof(version));
	strncpy(version, buf+18+i, 8);
	while ((buf[26+i] != 0) && (buf[26+i] == ' ')) i++;	
	if (buf[26+i] == 0) 
	{
		puts(buf+10);
		errlog("User = [%s], no Informix serial\n", user);
		return(1);
	}


	/*--- Get Informix serial ---*/
	bzero(&infserial, sizeof(infserial));
	strncpy(infserial, buf+26+i, 11);


	/*--- Open second socket to informix tcp service ---*/  
    /* server = open_socket("199.1.6.2", 1526); */
    server = open_socket(infhost, infport);
    if (server < 0)
    {
        errlog("Cannot connect to informix service\n");
        return(1);
    }

	write(server, buf, j);			/* Write the connect buf */

	/*--- If no r4gl do not debug ---*/
/*	if (strcmp(version, "7.20.UD7") == 0)  */
/*	if (strcmp(infserial, "AAC#J745838") == 0)   */
	{
		sprintf(fname, "/var/log/sql.%s", user);
		errlog("Connect [%s] [%s]\n", user, version);
		connect_db_log(client, server, fname);
		errlog1(fname, "------\n");
		errlog("Disconnect [%s] [%s]\n", user, version);
	}
/*	else connect_db_nolog(client, server);  */


	close(server);
	return(0);
}



/*------------------------------------------------------------------------------
 * Function     : void connect_db_nolog(int client, int server);
 * Description  : Just be a gateway between client and server;
 * Returns      : Returns nothing
 *----------------------------------------------------------------------------*/
void connect_db_nolog(int client, int server)
{
	char buf[1024];
	int j;
	int z = 0;

  	while (1)
	{	
		if (isdatafast(server))
		{
   	    	bzero(&buf,sizeof(buf));
   	    	j = read(server, buf, sizeof(buf)-1);
			if (j == 0) z++;
  	     	if ((j < 0) || (z > 10)) return;
 	       if (j > 0) {z = 0; write(client, buf, j);}
		}

	 	if (isdatafast(client))
  	  	{
	        bzero(&buf,sizeof(buf));
   	     	j = read(client, buf, sizeof(buf)-1);
			if (j == 0) z++;
  	     	if ((j < 0) || (z > 10)) return;
  	      	if (j > 0) {z = 0; write(server, buf, j);}
		}
	}
}



/*------------------------------------------------------------------------------
 * Function     : void connect_db_log(int client, int server, char *fname);
 * Description  : Be a gateway between client and server;
 *				: Log all sucsessful sql to fname
 * Returns      : Returns nothing
 * Notes		: This function is based on "connect_db_nolog"
 *				: We hardcoded to take fourgen internal codengs out
 *				: This function needs to be slimplefied in next version
 *----------------------------------------------------------------------------*/
void connect_db_log(int client, int server, char *fname)
{
	char buf[1024];
	char sqlbuf[32000];
	int i;
	int j;
    inf_header *hptr;
    inf_header1 *hp1;
	int newsql = 0;
	int fgen = 0;
	int z = 0;

	sqlbuf[0] = 0;

loop2:
	
	if (isdatafast(server))
	{
		bzero(&buf,sizeof(buf));
    	j = read(server, buf, sizeof(buf)-1);
/*		printf("\nR[%d]:", j);  */
		if (j < 0) return;
   		if (j > 0) write(client, buf, j);
/*	    if (j >= 16) for (i=0; i<16; i++) printf("%x ", buf[i]);
		printf("\n"); */
		hp1 = (inf_header1 *)buf;
		if (newsql)
		{
			newsql = 0;
			if (hp1->h1 != 13) 
			{
				/*--- Ignore fourgen sql ---*/
	/*			if (strstr(sqlbuf, "d_") != NULL)  */
				{
/*				if (strstr(sqlbuf, "systables") != NULL) fgen = 1;
				else if (strstr(sqlbuf, "sysusers") != NULL) fgen = 1;
				else if (strstr(sqlbuf, "sysindexes") != NULL) fgen = 1;
				else if (strstr(sqlbuf, "syscolumns") != NULL) fgen = 1;
				else if (strstr(sqlbuf, "from stx") != NULL) fgen = 1;
				else if (strstr(sqlbuf, "t1rmessg") != NULL) fgen = 1;
				else if (strstr(sqlbuf, "tmpnoted") != NULL) fgen = 1;
				else if (strstr(sqlbuf, "table browse") != NULL) fgen = 1;
				else if (strstr(sqlbuf, "into browse") != NULL) fgen = 1;
				else if (strstr(sqlbuf, "from browse") != NULL) fgen = 1;
				else if (strstr(sqlbuf, "on browse") != NULL) fgen = 1;
				else errlog1(fname, "%s\n", sqlbuf);  */
				errlog1(fname, "%s\n", sqlbuf); 
				}
			}
		}

/*	    if ((hp1->h1 == 13) && (newsql))
		{
			newsql = 0;
			printf("%d %d %d %d %d %s\n", hp1->h1, hp1->inf_err, hp1->isam_err, hp1->h4, hp1->len, &hp1->str);
		}
	    if (j >= 16) for (i=0; i<16; i++) 
		{
			if (isprint(buf[i])) printf("%c ", buf[i]);
			else printf("XX");
		}
		printf("\n");   */
	}


	if (isdatafast(client))
	{
		bzero(&buf,sizeof(buf));
    	j = read(client, buf, sizeof(buf)-1);
		if (j == 0) z++;
		if ((j < 0) || (z > 5)) return;
    	if (j > 0) 
		{
			z = 0;
			write(server, buf, j);
/*			printf("\nS[%d]:", j);   */

			hptr = (inf_header *)buf;
			if (hptr->func == 2) 
			{
				newsql = 1;
				sprintf(sqlbuf, "%s", buf+6);
/*				if (strstr(sqlbuf, "close database") != NULL) return;
				puts(buf+6); */
			}
/*        	else  
			{
				for (i=0; i<j; i++) printf("%x ", buf[i]);
				printf("\n");	
				for (i=0; i<j; i++) 
				{
					if (isprint(buf[i])) printf("%c", buf[i]);
					else printf("-");
				}
			}  */
		}
	}


	goto loop2;
}



/* END OF FILE */
