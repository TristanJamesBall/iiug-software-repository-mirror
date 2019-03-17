/*
	Module : @(#)ESQL-Code dbmonitor.ec 1.7@(#)";

	Monitor the instance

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

static const char  VER_DBMONITOR_C[] ="@(#)ESQL-Code dbmonitor.ec 1.7@(#)";

extern short bld_line(char *htmlline);
extern void tokenline(char *p_line,server *ifxserver,int maxitems);
extern short getremotedata(char *machine,char *cmdreq,char *remotedata);

short setmondb(char *mondb);
short setmonitor(void);
void  check_option(char *entype, char *entname);
void  dbmonitorrun(char *sqlhosts);
void  dbsummary(char *mondb);
void  setremotehost(char *sqlhosts, char *remotehost);

short dbmonitor(char *sqlhosts)
{
	short exitstat;
	char  htmlline[256];

	#ifdef DEBUG
		fprintf(stdout, "dbmonitor\n");
	#endif

	exitstat=bld_line(htmlline);
	if(exitstat)
	{
		html_start_page(htmlline);
		exitstat=makeconnect();
		if(exitstat)
		{
			html_conline(1);
			dbmonitorrun(sqlhosts);
			html_separator();
		}
		html_stop_page();
	}
	return(exitstat);
}


void dbmonitorrun(char *sqlhosts)
{
	char opt[DBW_PARAMLEN];
	char mondb[256];
	char remotehost[MAXHOSTNAMELEN];
	int  i=0;
	char *remotedata=(char *)NULL;

	#ifdef DEBUG
		fprintf(stdout, "dbmonitorrun sqlhosts:%s\n",sqlhosts);
	#endif

	mondb[0]='\0';
	remotehost[0]='\0';
	if((remotedata=(char *)realloc(remotedata,DBW_BUFFSIZE))==NULL)
	{
		html_error("dbmonitor: failed to allocate memory");
		exit(DBW_ERR_MEMALLOC);
	}
	remotedata[0]='\0';
	strcpy(opt,params[DBW_PINST]->value);
	strcat(opt," -");
	if(numparams==6)
	{
		check_option(params[DBW_PENTTYPE]->value,params[DBW_PENTNAME]->value);
		for(i=0;i<strlen(params[DBW_PENTNAME]->value);i++)
		{
			if(params[DBW_PENTNAME]->value[i]=='_')
				params[DBW_PENTNAME]->value[i]=' ';
		}
		strcat(opt,params[DBW_PENTNAME]->value);
	}

	setmondb(mondb);

	setremotehost(sqlhosts,remotehost);

	#ifdef DBW_DBWEBD
		getremotedata(remotehost,opt,remotedata);
		if(strlen(remotedata)==0)
		{
			html_error("Failed to connect to dbwebd");
			exit(DBW_ERR_NODBWEBD);
		}
		else
		{
			html_start_tab(2);
			printf("<tr><td valign=top width=15%%>");
			dbsummary(mondb);
			printf("</td><td valign=top width=85%%>");
			printf("<pre>");
			printf("%s",remotedata);
			printf("</pre>");
			printf("</td></tr>");
			html_stop_tab();
		}
	#else
		html_start_tab(1);
		html_tabline();
		html_dispstr(100,"Coming Soon Remote Monitoring via Central Control",5);
		html_tabline();
		html_stop_tab();
	#endif
	if(strlen(mondb))
	{
		html_start_tab(1);
		html_dispstr(100,"Server Monitor database not found",12);
		html_stop_tab();
	}
	free(remotedata);
}

/*
	Have we got a control database
*/
short setmondb(char *p_mondb)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char   *mondb=p_mondb;
		char   moninst[256];
		int    numfnd;
		char   sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	char *envptr;

	#ifdef DEBUG
		fprintf(stdout, "setmondb  p_mondb:%s\n",p_mondb);
	#endif

	/*
		Check for the environment variable for database location
	*/
	if((envptr=(char *)getenv("DBW_MONDB"))==NULL)
		strcpy(mondb,"dbweb");
	else 
		strcpy(mondb,envptr);

	if((envptr=(char *)getenv("DBW_INST"))==NULL)
		sprintf(moninst,"@%-s",params[DBW_PINST]->value);
	else 
		sprintf(moninst,"@%-s",envptr);
	
	/*
		Is the database specified actually there
	*/
	sprintf(sqlstr,"select count(*) from sysmaster%-s:sysdatabases where name ='%s';",moninst,mondb);
	strcat(mondb,moninst);
	EXEC SQL PREPARE s_setmondb FROM :sqlstr;
	checkit("PREPARE s_setmondb",TRUE);
	EXEC SQL EXECUTE s_setmondb INTO :numfnd;
	checkit("PREPARE s_setmondb",FALSE);

	EXEC SQL FREE s_setmondb;

	return(numfnd);
}


void setremotehost(char *sqlhosts, char *remotehost)
{
	server ifxserver;
	FILE *fp1;
	char line[120];
	
	#ifdef DEBUG
		fprintf(stdout, "IN setremotehost sqlhosts:%s remotehost:%s.\n",sqlhosts, remotehost);
	#endif

	/* Open sqlhosts */
	if (!(fp1 = fopen(sqlhosts, "r")))
	{
		html_error("[env] sqlhosts not found");
		exit(DBW_ERR_FILENF);
	}

	while(fgets(line,sizeof(line),fp1)!=NULL)
	{
		/* 	
			Ignore the comments and blank lines 
		*/
		if(line[0]=='#'||line[0]=='\n')
			continue;
		line[strlen(line)-1]='\0';
		tokenline(line,&ifxserver,4);
		if(!strcmp(ifxserver.ifxsrv,params[DBW_PINST]->value))
			strcpy(remotehost, ifxserver.host);
	}
	/* Close everything that you open */
	fclose(fp1);
	#ifdef DEBUG
		fprintf(stdout, "OUT setremotehost sqlhosts:%s remotehost:%s.\n",sqlhosts, remotehost);
	#endif
}

/*
	This is minimum screen that is displayed, ie no file, no database
*/
void dbsummary(char *mondb)
{
	#ifdef DEBUG
		fprintf(stdout, "IN dbsummary \n");
	#endif

	if(strlen(mondb))
	{
		if(!setmonitor())
		{
			html_start_tab(1);
			html_disp_nav_ent(100,"Configuration",1,DBW_ONSTAT,"c");
			html_disp_nav_ent(100,"Disks",1,DBW_ONSTAT,"d");
			html_disp_nav_ent(100,"Locks",1,DBW_ONSTAT,"k");
			html_disp_nav_ent(100,"Logs",1,DBW_ONSTAT,"l");
			html_disp_nav_ent(100,"LRU",1,DBW_ONSTAT,"R");
			html_disp_nav_ent(100,"Memory",1,DBW_ONSTAT,"g_seg");
			html_disp_nav_ent(100,"Messages",1,DBW_ONSTAT,"m");
			html_disp_nav_ent(100,"Profile",1,DBW_ONSTAT,"p");
			html_disp_nav_ent(100,"Session",1,DBW_ONSTAT,"g_ses");
			html_disp_nav_ent(100,"SQL",1,DBW_ONSTAT,"g_sql");
			html_disp_nav_ent(100,"Users",1,DBW_ONSTAT,"u");
			html_stop_tab();
		}
	}
}

/*
	Check what is being access for is OK ie take out the dumb requests
	r repeat, i interactive, and o output
*/
void check_option(char *enttype, char *entname)
{
	#ifdef DEBUG
		fprintf(stdout, "IN check_option enttype:%s entname:%s\n",enttype, entname);
	#endif

	/*
		Only check the entname level if we've got a entity level
		information
	*/
	if(numparams==6)
	{
		/*
			Onstat  options
		*/
		if((entname[0]=='i')||(entname[0]=='r')||(entname[0]=='o'))
		{
			html_error("onstat: Invalid Option");
			exit(DBW_ERR_MEMALLOC);
		}
	}
}

/*
	Is there a monitor file
*/
short setmonitor()
{
	short exitstat=FALSE;
	FILE *fp1;
	char *envptr;
	char monfile[256];
	char line[DBW_MAXLEN];
	char menuopt[2][DBW_MAXLEN];
	char *strp;
	int  i;

	#ifdef DEBUG
		fprintf(stdout, "setmonitor  monfile:%s\n",monfile);
	#endif

	monfile[0]='\0';

	if((envptr=(char *)getenv("DBW_MONFILE"))==NULL)
		strcpy(monfile,DBW_MONFILE);
	else
		strcpy(monfile,envptr);
	
	html_start_tab(1);
	if((fp1=fopen(monfile,"r")))
	{
		exitstat=TRUE;
		while(fgets(line,DBW_MAXLEN,fp1)!=NULL)
		{
			/*
		 		Ignore the comments and blank lines
			*/
			if (line[0] == '#' || line[0] == '\n')
				continue;
			/*
				Display the options
			*/
			i=0;
			menuopt[0][0]='\0';
			menuopt[1][0]='\0';
			strp=strtok(line,":");
			while(strp) 
			{
				switch(i)
				{
					case 0:
					case 1:
						strcpy(menuopt[i],strp);
						i++;
						;;
					default:
						break;
						;;
				}
				strp=strtok(NULL,":");
			}
			sptouscore(menuopt[1],strlen(menuopt[1]));
			html_disp_nav_ent(100,menuopt[0],1,DBW_ONSTAT,menuopt[1]);
		}
		fclose(fp1);
	}
	html_stop_tab();
	return(exitstat);
}

