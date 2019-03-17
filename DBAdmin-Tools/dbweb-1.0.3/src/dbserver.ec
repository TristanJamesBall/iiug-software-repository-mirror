/*
	Module : @(#)ESQL-Code dbserver.ec 1.9@(#)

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
#include <sys/types.h>
#include <sys/stat.h>
#include "dbweb.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#endif

#ifndef DBW_CGIBIN
	#define DBW_CGIBIN "/cgi-bin"
#endif

static const char   VER_DBSERVER_C[] ="@(#)ESQL-Code dbserver.ec 1.9@(#)";
char         *setsqlcmd(char *sqlcmd);
void         dbsqlcmd(short depth, char *sqlstr);
void         dbsqlcmdrun(char *sqlstr);
void         dbgetsql(char *sqlstr);
void         dbresults(short disptype);

extern short bld_line(char *htmlline);

short dbserver()
{
	short exitstat;
	char  htmlline[256];
	char  *sqlstr;

	#ifdef DEBUG
		fprintf(stdout, "dbserver\n");
	#endif

	if((sqlstr=(char *)malloc(DBW_BUFFSIZE*sizeof(char)))==NULL)
	{
		html_error("[Memory] sqlstr");
		exit(DBW_ERR_MEMALLOC);
	}

	dbgetsql(sqlstr);

	exitstat=bld_line(htmlline);
	if(exitstat)
	{
		html_start_page(htmlline);
		exitstat=makeconnect();
		if(exitstat)
		{
			html_conline(1);
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_SQLCMD))
				dbsqlcmd(15,sqlstr);
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_SQLRUN))
				dbsqlcmdrun(sqlstr);
			html_separator();
		}
		html_stop_page();
	}
	free(sqlstr);
	return(exitstat);
}

char *setsqlcmd(char *sqlcmd)
{
	FILE *fp1;
	char *envptr;

	#ifdef DEBUG
		fprintf(stdout, "setsqlcmd  sqlcmd:%s\n",sqlcmd);
	#endif

	if((envptr=(char *)getenv("DBW_SQLCMD"))==NULL)
	{
		if((envptr=(char *)getenv("INFORMIXDIR"))==NULL)
			strcpy(sqlcmd,"/usr/informix");
		else
			strcpy(sqlcmd,envptr);
		strcat(sqlcmd,"/bin/sqlcmd");
	}
	else
		strcpy(sqlcmd,envptr);

	if(!(fp1=fopen(sqlcmd,"r")))
		sqlcmd[0]='\0';
	else
		fclose(fp1);
	return(sqlcmd);
}

short havesqlcmd()
{
	char sqlcmd[DBW_SQLSTR];

	#ifdef DEBUG
		fprintf(stdout, "havesqlcmd\n");
	#endif

	sqlcmd[0]='\0';

	strcpy(sqlcmd,setsqlcmd(sqlcmd));
	if(strlen(sqlcmd)==0)
		return(FALSE);
	else
		return(TRUE);
}

void dbsqlcmdrun(char *sqlstr)
{
	char sqlcmd[DBW_SQLSTR];
	char fstub[256];

	sqlcmd[0]='\0';

	sprintf(fstub,"%-s/%-s%-s",DBW_TMP,DBW_FSTUB,params[DBW_PID]->value);

	dbsqlcmd(5,sqlstr);
	sprintf(sqlcmd,"%s -u%-s -p%-s -d %-s@%-s -Ffixed -f%-s.sql > %-s.out 2>%-s.err", setsqlcmd(sqlcmd), userinfo[DBW_USERNAME], userinfo[DBW_PASSWORD], params[DBW_PDBNAME]->value, params[DBW_PINST]->value,fstub,fstub,fstub);

	system(sqlcmd);
	html_separator();
	html_start_tab(1);
	html_tabline();
	html_dispstr(100,"Results",5);
	html_tabline();
	dbresults(1);
	html_stop_tab();
	html_separator();
	html_start_tab(1);
	html_tabline();
	html_dispstr(100,"Error",5);
	dbresults(0);
	html_stop_tab();


}

void dbsqlcmd(short depth, char *sqlstr)
{
	short i=0;
	
	printf("<form method=\"POST\" action=\"%s/dbweb.pl\">\n", DBW_CGIBIN);
	html_start_tab(2);
	for (i=0;i<numparams-2;i++)
		printf("<tr><td><input type=\"hidden\" name=\"%s\" value=\"%s\"></td></tr>\n",params[i]->name,params[i]->value);
	printf("<tr><td><input type=\"hidden\" name=\"%s\" value=\"z\"></td></tr>\n",params[i]->name);
	html_line(TRUE);
	html_dispstr(25,"SQL:",1);
	html_dispstr(75,"&nbsp;",1);
	html_line(FALSE);
	printf("<td colspan=2 align=center><textarea rows=\"%d\" name=\"sql\" cols=\"50\">%s</textarea></td>\n",depth, sqlstr);
	html_tabline();
	html_line(TRUE);
	printf("<td colspan=\"2\" align=\"center\" width=\"100%%\">\n");
	printf("<input type=\"submit\" value=\"Execute\" name=\"submit\"></td>\n");
	html_line(FALSE);
	html_stop_tab();
	printf("</form>\n");
}

void dbgetsql(char *sqlstr)
{
	FILE *fp1;
	struct stat fileinfo;
	char fname[256];
	char line[DBW_MAXLEN];

	#ifdef DEBUG
		fprintf(stdout, "getdbsql sqlstr:%s\n",sqlstr);
	#endif

	sprintf(fname,"%-s/dbweb%-s.sql",DBW_TMP,params[DBW_PID]->value);

	/*
		Does the file exist?
	*/
	if(!stat(fname,&fileinfo))
	{
		/*
			Check the file access
		*/
		if(!(fp1=fopen(fname,"r")))
		{
			html_error("[Permissions] SQL File");
			exit(DBW_ERR_EAUTH);
		}
	
		while(fgets((char *)&line,DBW_MAXLEN,fp1)!=NULL)
			strcat(sqlstr,line);
		fclose(fp1);
	}
}

void dbresults(short disptype)
{
	FILE *fp1;
	struct stat fileinfo;
	char fname[256];
	char line[DBW_MAXLEN];

	#ifdef DEBUG
		fprintf(stdout, "dbresults dispttype:%d", disptype);
	#endif

	if(disptype)
		sprintf(fname,"%-s/dbweb%-s.out",DBW_TMP,params[DBW_PID]->value);
	else
		sprintf(fname,"%-s/dbweb%-s.err",DBW_TMP,params[DBW_PID]->value);

	/*
		Does the file exist?
	*/
	if(!stat(fname,&fileinfo))
	{
		/*
			Check the file access
		*/
		if(!(fp1=fopen(fname,"r")))
		{
			html_error("[Permissions] SQL Results File");
			exit(DBW_ERR_EAUTH);
		}
	
		while(fgets((char *)&line,DBW_MAXLEN,fp1)!=NULL)
			html_dispstr(100,line,16);
		fclose(fp1);
	}
	else
	{
		if(disptype)
			html_dispstr(100,"Results file not found",1);
		else
			html_dispstr(100,"Error file not found",1);
	}
}

