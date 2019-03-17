#include "dbweb.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>

static const char   VER_DBMAIN_C[] ="%A%";

char     *setsqlhosts(char *sqlhosts);
short    bld_line(char *htmlline);

int main(int argc, char *argv[])
{
	char   *sqlhosts;
	short  livecon=0;
	short  i=0;
	short  j=0;
	char   htmlline[100];

	nested=0;

	if((sqlhosts=(char *)malloc(256 * sizeof(char)))==NULL)
	{
		html_error("[memory] sqlhosts");
		exit(DBW_ERR_MEMALLOC);
	}

	/* Put this here 'cos all errors should go to the browser */
	printf("Content-type: text/html\n\n");

	/*
		Populate the passed variables, but first check noone is
		being nasty - if they are then just exit - no message
	*/
	numparams=argc-1;
	if(numparams>DBW_MAXPARAMS)
		exit(DBW_ERR_PARAMETER);
	sprintf(sqlhosts,"%s",setsqlhosts(sqlhosts));
	/* Load up the command line so we play later */
	for(i=0;i<numparams;i++)
	{
		if(strlen(argv[i])>DBW_PARAMLEN)
		{
			for(j=0;j<i;j++)
			{
				free(params[j]);
				exit(DBW_ERR_PARAMETER);
			}
		}
		paramadd(i);
		strcpy(params[i]->value,argv[i+1]);
	}

	/* Now process */

	switch(numparams)
	{
		case(1):
			/* Look in sqlhosts */
			sprintf(htmlline,"Connection Listing from %s", sqlhosts);
			html_start_page(htmlline);
			getcon(sqlhosts);
			html_stop_page();
			break;
		case(2):
			/* get a list of databases */
			sprintf(htmlline,"Database Listing for %s",params[DBW_PINST]->value);
			html_start_page(htmlline);
			livecon=makeconnect();
			if(livecon)
				getdb();
			html_stop_page();
			break;
		case(4):
			/* get the request entity */
			if((!strcmp(params[DBW_PENTTYPE]->value,DBW_ONSTAT))||(!strcmp(params[DBW_PENTTYPE]->value,DBW_SQLCMD))||(!strcmp(params[DBW_PENTTYPE]->value,DBW_SQLRUN)))
			{
				if(!strcmp(params[DBW_PENTTYPE]->value,DBW_ONSTAT))
					livecon=dbmonitor(sqlhosts);
				else
					livecon=dbserver();
			}
			else
				livecon=dblevel();
			break;
		case(5):
			/* process at entity level */
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_ONSTAT))
				livecon=dbmonitor(sqlhosts);
			else
				livecon=entlevel();
			break;
		default:
			html_error("[environment] command line");
			exit(DBW_ERR_PARAMETER);
			break;
	}

	if(livecon)
		closeconnect();

	for(i=0;i<numparams;i++)
		free(params[i]);

	free(sqlhosts);
	exit(0);

}

/* 
	Get the entity requested
*/
short dblevel()
{
	short exitstat;
	char  htmlline[256];

	#ifdef DEBUG
		fprintf(stdout, "dblevel\n");
	#endif

	exitstat=bld_line(htmlline);
	if(exitstat)
	{
		html_start_page(htmlline);
		exitstat=makeconnect();
		if(exitstat)
		{
			html_conline(1);
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_DB))
				getdbsum();
			else
				getdbent();
		}
		html_separator();
		html_stop_page();
	}
	return(exitstat);
}

/*
	Process the requested entity, the lowest level 
*/
short entlevel()
{
	short exitstat;
	char  htmlline[256];

	#ifdef DEBUG
		fprintf(stdout, "entlevel\n");
	#endif

	exitstat=bld_line(htmlline);
	if(exitstat)
	{
		html_start_page(htmlline);
		exitstat=makeconnect();
		if(exitstat)
		{
			html_layout(TRUE);
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_DBS))
				exitstat=getdbssum();
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_col))
				exitstat=gettabcols();
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_trig))
				exitstat=gettrigger();
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_idx))
				exitstat=gettabidx(1);
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_proc))
				exitstat=getprocedure();
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_const))
				exitstat=gettabconst();
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_constidx))
				exitstat=gettabidx(0);
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_tab))
				exitstat=gettabsum();
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_view))
				exitstat=getview();
			if(!strcmp(params[DBW_PENTTYPE]->value,DBW_role))
				exitstat=roleperms(params[DBW_PENTNAME]->value);
			if(!exitstat)
				html_error("[Internal] Failed to process requested entity");
			html_layout(FALSE);
		}
		html_stop_page();
	}
	return(exitstat);
}

/*
	The main display line in the html to tell us where we are, 
	follows the std informix systax of connection@server:table format
*/
short bld_line(char *htmlline)
{
	#ifdef DEBUG
		fprintf(stdout, "bld_line\n");
	#endif

	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_DB))
		sprintf(htmlline,"Database Detail for %s@%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_DBS))
		sprintf(htmlline,"DBSpace Detail for %s from %s@%s",
			params[DBW_PENTNAME]->value,
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_TAB))
		sprintf(htmlline,"Table Listing for %s@%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_IDX))
		sprintf(htmlline,"Index Listing for %s@%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_PROC))
		sprintf(htmlline,"Procedure Listing for %s@%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_TRIG))
		sprintf(htmlline,"Trigger Listing for %s@%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_VIEW))
		sprintf(htmlline,"View Listing for %s@%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_constidx))
		sprintf(htmlline,"Columns Listing for %s@%s:%s",
		params[DBW_PDBNAME]->value,params[DBW_PINST]->value,
		params[DBW_PENTNAME]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_col))
		sprintf(htmlline,"Columns Listing for %s@%s:%s",
		params[DBW_PDBNAME]->value,params[DBW_PINST]->value,
		params[DBW_PENTNAME]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_idx))
		sprintf(htmlline,"Index Listing for %s@%s:%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value,
			params[DBW_PENTNAME]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_proc))
		sprintf(htmlline,"Procedure Details for %s@%s:%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value,
			params[DBW_PENTNAME]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_const))
		sprintf(htmlline,"Constraint Listing for %s@%s:%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value,
			params[DBW_PENTNAME]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_tab))
		sprintf(htmlline,"Table Detail Listing for %s@%s:%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value,
			params[DBW_PENTNAME]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_view))
		sprintf(htmlline,"View Detail Listing for %s@%s:%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value,
			params[DBW_PENTNAME]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_trig))
		sprintf(htmlline,"Trigger Detail Listing for %s@%s:%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value,
			params[DBW_PENTNAME]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_role))
		sprintf(htmlline,"Role Detail Listing for %s@%s:%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value,
			params[DBW_PENTNAME]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_ONSTAT))
		sprintf(htmlline,"Server Monitoring  %s",
			params[DBW_PINST]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_SQLCMD))
		sprintf(htmlline,"SQL mode for %s@%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_SQLRUN))
		sprintf(htmlline,"Query Result %s@%s",
			params[DBW_PDBNAME]->value,params[DBW_PINST]->value);

	if(strlen(htmlline)==0)
	{
		html_error("Invalid Command Line Option");
		return(FALSE);
	}
	else
		return(TRUE);
}

char *setsqlhosts(char *sqlhosts)
{
	FILE *fp1;
	char *tmpstr;
	char *envptr;

	if((tmpstr=(char *)malloc(256 * sizeof(char)))==NULL)
	{
		html_error("[memory] setsqlhosts");
		exit(DBW_ERR_MEMALLOC);
	}

	if((envptr=(char *)getenv("INFORMIXSQLHOSTS"))==NULL)
		strcpy(sqlhosts,&DBW_DBSQLHOST[0]);
	else
		strcpy(sqlhosts,envptr);

	if((envptr=(char *)getenv("INFORMIXDIR"))==NULL)
	{
		strcpy(sqlhosts,"/usr/informix");
	}

	strcpy(tmpstr,envptr);
	strcat(tmpstr,"/etc/");
	strcat(tmpstr, sqlhosts);
	if(!(fp1=fopen(tmpstr,"r")))
	{
		html_error("[environment] load sqlhosts");
		exit(DBW_ERR_FILENF);
	}
	fclose(fp1);
	strcpy(sqlhosts,tmpstr);
	free(tmpstr);
	return(sqlhosts);
}

