/*
	Module : @(#)ESQL-Code dbconnect.ec 1.8@(#)"

	Connect to the database.

*/

EXEC SQL include sqltypes.h;
EXEC SQL include sqlhdr.h;
EXEC SQL include datetime.h;
EXEC SQL include sqlca.h;
EXEC SQL include dbweb.eh;

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dbweb.h"

static const char   VER_DBCONNECT_C[] ="@(#)ESQL-Code dbconnect.ec 1.8@(#)";
char db_sqlstr[DBW_SQLSTR];

/*
	Close the current connection to the database
*/
void closeconnect()
{
	#ifdef DEBUG
		fprintf(stdout, "IN closeconnect\n");
	#endif

	EXEC SQL DISCONNECT current;
}

/*
	Make a connection to the database
*/
short makeconnect()
{
	int exitcode=0;
	EXEC SQL BEGIN DECLARE SECTION;
    	char connection[DBW_CON_SIZE];
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "makeconnect\n");
	#endif

	/*
		Determine the current 'connect' string information
	*/
	if(numparams==2)
		sprintf(connection,"sysmaster@%s",params[DBW_PINST]->value);
	else
		sprintf(connection,"%s@%s",params[DBW_PDBNAME]->value,params[DBW_PINST]->value);
			
	/*
		Do we need to request a new username/password
	*/
	if(strcmp(params[DBW_PID]->value,"0"))
	{
		getuser();
		EXEC SQL CONNECT TO :connection USER :userinfo[DBW_USERNAME] USING :userinfo[DBW_PASSWORD];
		#ifdef DBW_NODBA
		chkdbaccess(userinfo[DBW_USERNAME]);
		#endif
		exitcode=checkit("CONNECTION",FALSE);
		if(exitcode)
		{
			/*
				OK the username/password are invalid so re-prompt
			*/
			switch(exitcode)
			{
				case(-387):
					chkaccess();
					break;
				case(-951):
				case(-952):
					newuser();
					break;
				default:
					break;
			}
			return(FALSE);
		}
		else
		{
			/*
				Ok we are in so back we go 
			*/
			numparams++;
			return(TRUE);
		}
	}
	else
		newuser();
	return(FALSE);
}

/*
	Get the username and password
*/
void getuser(void)
{
	FILE *fp1;
	char fname[256];
	char line[DBW_MAXLEN];
	char *strp;
	int  i,j,item=0;

	#ifdef DEBUG
		fprintf(stdout, "IN getuser\n");
	#endif

	/*
		This is where we store the username and password, 
		this needs some sort of encrpytion at some point, 
		but the file should only be readable by the webserver 
		owner and in a closed off directory and NOT /tmp
	*/
	sprintf(fname,"%-s/%-s%-s",DBW_TMP,DBW_FSTUB,params[DBW_PID]->value);

	/*
		Check the file access
	*/
	if(!(fp1=fopen(fname,"r")))
	{
		html_error("[Permissions] Password File");
		exit(DBW_ERR_EAUTH);
	}

	/*
		Make sure we've got some memory for the memory structure
		which is a bit daft and needs to be sorted, also this structure
		is local to this module
	*/
	for(i=0; i<2; i++) 
	{
		if(!(userinfo[i]=(char *)malloc(DBW_MAXLEN*sizeof(char)))) 
		{
			html_error("[memory] user information");
			for(j=0; j<i; j++)
				free(userinfo[j]);
			fclose(fp1);
			exit(DBW_ERR_MEMALLOC);
		}
		userinfo[i][0]='\0';
	}
	/*
		OK populate the user structure
	*/
	i=j=0;
	while(fgets((char *)&line,DBW_MAXLEN,fp1)!=NULL) 
	{
		strp=strtok(line,":");
		while(strp) 
		{
			if(item<2) 
			{
				strcpy(userinfo[item],strp);
				item++;
			}
			strp=strtok(NULL,":");
			j++;
		}
	}
	#ifdef DBW_NOINFORMIX
		if(!strcmp(userinfo[DBW_USERNAME],"informix"))
		{
			html_error("[Access] Informix access refused");
			exit(DBW_ERR_EAUTH);
		}
	#endif
	fclose(fp1);
}

