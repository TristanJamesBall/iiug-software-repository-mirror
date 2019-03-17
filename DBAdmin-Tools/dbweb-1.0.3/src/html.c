/*
	Module : %A%"

	Controls, builds and displays the result using HTML

	Note: With HTMLDB on this generates a significant output to 
	track down HTML formatting problems

*/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include "dbweb.h"
#include "html.h"
#include "strutil.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#endif

#ifndef DBW_CGIBIN
	#define DBW_CGIBIN "/cgi-bin"
#endif

/*

 Basic prototypes  for pages
 
*/

static const char VER_HTML_C[] ="%A%";

static void html_style(short onoff, short disptype, char *dispstr);
void html_cntentidx(short linesize, char *enttype, char *entname, short disptype);
void html_entnavline(char *urlstr, char *navstr);

static short pageclosed=TRUE;

/*
	Display the header information for the page
*/
void html_header(char *title)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_header title:%s\n",title);
	#endif

	pageclosed=FALSE;
	printf("<HTML>");
	printf("<HEAD>");
	printf("<TITLE>DBWeb: %s</TITLE>",title);
	printf("<LINK REL=\"stylesheet\" type=\"text/css\" href=\"%-s/dbweb/stylesheet/dbweb.css\" />", DBW_HTMLROOT);
	printf("</HEAD>\n");
	printf("<BODY BGCOLOR=\"%7s\" TEXT=\"%7s\">\n", FGCOLOR, TXTCOLOR);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_header\n");
	#endif
}

/*
	Page title
*/

void html_title(char *title)
{
	char helpstr[256];

	#ifdef HTMLDB
		fprintf(stdout, "IN html_title title:%s\n",title);
	#endif

	html_start_tab(3);
	printf("<TR><TD ALIGN=\"LEFT\" WIDTH=\"25%%\"><a href=\"http://www.oninit.com/dbweb/index.html\"><IMG SRC=\"%-s/images/dbweb.jpg\" border=\"0\"></a></TD>", DBW_HTMLROOT);
	printf("<TD ALIGN=\"CENTER\" WIDTH=\"50%%\"><STRONG>%s</STRONG></TD>",title);
	printf("<TD ALIGN=\"RIGHT\" WIDTH=\"25%%\">");
	if((numparams==4)||(numparams==5))
	{
		strcpy(helpstr,"index.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_ONSTAT))
			strcpy(helpstr,"onstat.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_SQLCMD))
			strcpy(helpstr,"sql.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_SQLRUN))
			strcpy(helpstr,"sql.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_DBS))
			strcpy(helpstr,"dbspaces.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_col))
			strcpy(helpstr,"ent_columns.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_TRIG))
			strcpy(helpstr,"triggers.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_trig))
			strcpy(helpstr,"ent_triggers.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_IDX))
			strcpy(helpstr,"indexes.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_idx))
			strcpy(helpstr,"ent_indexes.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_PROC))
			strcpy(helpstr,"procedures.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_proc))
			strcpy(helpstr,"ent_procedures.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_const))
			strcpy(helpstr,"constraints.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_constidx))
			strcpy(helpstr,"constidx.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_TAB))
			strcpy(helpstr,"tables.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_tab))
			strcpy(helpstr,"ent_tables.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_VIEW))
			strcpy(helpstr,"views.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_view))
			strcpy(helpstr,"ent_views.html");
		if(!strcmp(params[DBW_PENTTYPE]->value,DBW_role))
			strcpy(helpstr,"role.html");
	}
	if(numparams==1)
			strcpy(helpstr,"connections.html");
	printf("<A HREF=\"%-s/dbweb/help/%-s\">",DBW_HTMLROOT,helpstr);
	printf("<IMG SRC=\"%-s/dbweb/images/help.gif\" border=\"0\"></A></TD></TR>\n",DBW_HTMLROOT);
	html_stop_tab();

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_title\n");
	#endif
}

/*
	Start a new table with the number of columns passed
*/
void html_start_tab(short colnum)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_start_tab  colnum:%d\n",colnum);
	#endif

	/*
		Set the global variable that always contains the number 
		of columns in the current html table
	*/
	currentcols=colnum;

	printf("\n<table border=\"0\" cols=\"%d\"", colnum);
	if(!nested)
	{
		#ifdef DBW_TABWIDTHFIXED
			printf(" cellpadding=\"0\" cellspacing=\"0\" width=\"%d\">\n",DBW_TABWIDTH);
		#else
			printf(" cellpadding=\"0\" cellspacing=\"0\" width=\"%d%%\">\n",DBW_TABWIDTH);
		#endif
	}
	else
		printf(" cellpadding=\"0\" cellspacing=\"0\" width=\"100%%\">\n");

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_start_tab\n");
	#endif
}

/*
	Close a table
*/

void html_stop_tab(void)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_stop_tab\n");
	#endif

	/*html_tabline();*/
	printf("</table>\n");

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_stop_tab\n");
	#endif
}

/*
	Close the HTML page 
*/
void html_close(void)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_close\n");
	#endif

	printf("</HTML>\n");
	pageclosed=TRUE;

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_close\n");
	#endif
}

/*
	Blank table line
*/
void html_tabline(void)
{
	#ifdef HTMLDB
		fprintf(stdout, "IN html_tabline\n");
	#endif

	printf("<TR><TD WIDTH=100%% COLSPAN=\"%d\">&nbsp;</TD></TR>\n",currentcols);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_tabline\n");
	#endif
}

/*
	Start or close the line in the current table
*/
void html_line(short status)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_line status:%d\n",status);
	#endif

	if(status)
		printf("<TR>\n");
	else
		printf("</TR>\n");

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_line\n");
	#endif
}

void html_line_centre(short status) 
{
	#ifdef HTMLDB
		fprintf(stdout, "IN html_line_centre status:%d\n",status);
	#endif

	if(status)
	printf("<TR><TD ALIGN=CENTER>\n");
	else
		printf("</TD></TR>\n");

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_line_centre\n");
	#endif
}

/*
	Display the passed string
*/
void html_dispstr(short linesize, char *line, short disptype)
{
	char dispon[256];
	char dispoff[256];

	#ifdef HTMLDB
		fprintf(stdout, "IN html_dispstr linesize:%d line:%s disptype:%d\n", linesize,line,disptype);
	#endif

	dispon[0]='\0';
	dispoff[0]='\0';
	/*
		Setup up the style for this display
	*/
	html_style(TRUE, disptype, dispon);
	html_style(FALSE,disptype, dispoff);

	if(linesize==100)
		html_line(TRUE);

	/* 
		Finally we can display the string in the
		correct format with the correct column size
	*/
	if(!nested)
	{
		if(linesize==100)
		{
			#ifdef DBW_TABWIDTHFIXED
				printf("<TD WIDTH=\"%d\" COLSPAN=\"%d\">%s%s%s</TD>\n", (linesize*DBW_TABWIDTH/100),currentcols,dispon,line,dispoff);
			#else
				printf("<TD WIDTH=\"100%%\" COLSPAN=\"%d\">%s%s%s</TD>\n", currentcols, dispon, line, dispoff);
			#endif
		}
		else
		{
			#ifdef DBW_TABWIDTHFIXED
				printf("<TD WIDTH=\"%d\">%s%s%s</TD>\n", (linesize*DBW_TABWIDTH/100), dispon, line, dispoff);
			#else
				printf("<TD WIDTH=\"%d%%\">%s%s%s</TD>\n", linesize, dispon, line, dispoff);
			#endif
		}
	}
	else
	{
		if(linesize==100)
			printf("<TD WIDTH=\"100%%\" COLSPAN=\"%d\">%s%s%s</TD>\n", currentcols, dispon, line, dispoff);
		else
			printf("<TD WIDTH=\"%d%%\">%s%s%s</TD>\n", linesize, dispon, line, dispoff);
	}

	if(linesize==100)
		html_line(FALSE);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_dispstr\n");
	#endif
}

/*
	Display a number in the current table
*/
void html_dispnum(short linesize, int line, short disptype)
{
	char dispon[256];
	char dispoff[256];

	#ifdef HTMLDB
		fprintf(stdout, "IN html_dispnum linesize:%d line:%d disptype:%d\n", linesize,line,disptype);
	#endif

	dispon[0]='\0';
	dispoff[0]='\0';

	html_style(TRUE,disptype,dispon);
	html_style(FALSE,disptype,dispoff);

	if(!nested)
	{
		#ifdef DBW_TABWIDTHFIXED
			printf("<TD WIDTH=\"%d\">%s%d%s</TD>\n", (linesize*DBW_TABWIDTH/100), dispon, line, dispoff);
		#else
			printf("<TD WIDTH=\"%d%%\">%s%d%s</TD>\n", linesize, dispon, line, dispoff);
		#endif
	}
	else
		printf("<TD WIDTH=\"%d%%\">%s%d%s</TD>\n", linesize, dispon, line, dispoff);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_dispnum\n");
	#endif
}

/*
	Display in the required style, basically bold or underline or both
*/
static void html_style(short onoff, short disptype, char *dispstr)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_style onoff:%d distype:%d dispstr:%s\n",onoff,disptype,dispstr);
	#endif

	if(onoff)
	{
		if(disptype & 1)
			strcat(dispstr,"<strong>");
		if(disptype & 2)
			strcat(dispstr,"<ul>");
		if(disptype & 4)
			strcat(dispstr,"<center>");
		if(disptype & 8)
			strcat(dispstr,"<i>");
		if(disptype & 16)
			strcat(dispstr,"<pre><font size=2>");
	}
	else
	{
		if(disptype & 16)
			strcat(dispstr,"</font></pre>");
		if(disptype & 8)
			strcat(dispstr,"</i>");
		if(disptype & 4)
			strcat(dispstr,"</center>");
		if(disptype & 2)
			strcat(dispstr,"<ul>");
		if(disptype & 1)
			strcat(dispstr,"</strong>");
	}

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_style onoff:%d distype:%d dispstr:%s\n",onoff,disptype,dispstr);
	#endif
}

/*

 Summarised html formatting
 
*/
void html_start_page(char *title)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_start_page title:%s\n",title);
	#endif

	html_header(title);
	html_title(title);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_start_page\n");
	#endif
}

void html_stop_page(void)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_stop_page\n");
	#endif

	html_start_tab(3);
	html_tabline();
	printf("<TR><TD ALIGN=\"CENTER\"><A HREF=\"%s/dbweb.pl?id=0\"><IMG SRC=\"%-s/dbweb/images/switch.gif\" ALT=\"Switch User\" BORDER=\"0\"></A></TD>", DBW_CGIBIN,DBW_HTMLROOT);
	html_cwrite();
	if(numparams)
		printf("<TD ALIGN=\"CENTER\"><A HREF=\"%s/dbweb.pl?id=-%-s\"><img src=\"%-s/dbweb/images/logout.gif\" ALT=\"Logout\" BORDER=\"0\"></A></TD></TR>", DBW_CGIBIN,params[DBW_PID]->value,DBW_HTMLROOT);

	html_stop_tab();
	html_close();

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_stop_page\n");
	#endif
}

void html_error(char *errstr)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_error errstr:%s\n",errstr);
	#endif

	/* 
		If we are already in a page then we can't redisplay the 
	   	head info 'cos it can upset some browsers
	*/
	if(pageclosed)
		html_start_page("Dbweb Error:");
	html_start_tab(1);
	html_tabline();
	html_dispstr(100,errstr,5);
	html_tabline();
	html_stop_tab();
	html_separator();
	html_stop_page();

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_error\n");
	#endif
}

/*
	Builds a entity navigation line for the page
*/
void html_entnavline(char *urlstr, char *navstr)
{
	#ifdef HTMLDB
		fprintf(stdout, "IN html_entnavline urlstr:%s navstr:%s\n",urlstr,navstr);
	#endif
	printf("<tr><td>");
	html_navline(urlstr,navstr);
	printf("</td></tr>");

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_entnavline\n");
	#endif
}

/*
	Builds a navigation line for the page
*/
void html_navline(char *urlstr, char *navstr)
{
	#ifdef HTMLDB
		fprintf(stdout, "IN html_navline urlstr:%s navstr:%s\n",urlstr,navstr);
	#endif

	if(strlen(navstr)!=0)
		printf("<A HREF=\"%s/dbweb.pl%s\">%s</A>&nbsp;",DBW_CGIBIN, urlstr, navstr);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_navline\n");
	#endif
}

/*
	Builds a navigation line for the page
*/
void html_navimg(char *urlstr, char *navstr)
{
	char imgstr[256];

	#ifdef HTMLDB
		fprintf(stdout, "IN html_navline urlstr:%s navstr:%s\n",urlstr,navstr);
	#endif

	if(strlen(navstr)!=0)
	{
		strcpy(imgstr,navstr);
		strtolower(imgstr);
		printf("<A HREF=\"%s/dbweb.pl%s\"><IMG SRC=\"%-s/dbweb/images/%-s\" BORDER=0 ALT=\"%-s\"></A>&nbsp;", DBW_CGIBIN, urlstr, DBW_HTMLROOT,imgstr,navstr);
	}
	#ifdef HTMLDB
		fprintf(stdout, "OUT html_navline\n");
	#endif
}

/*
	Builds the top level navigation line 
*/
void html_disp_nav(short linesize, char *line, short disptype)
{
	char dispon[256];
	char dispoff[256];
	char separater;
	short i=0;

	#ifdef HTMLDB
		fprintf(stdout, "IN html_disp_nav  linesize:%d line:%s disptype:%d\n",linesize,line,disptype);
	#endif

	dispon[0]='\0';
	dispoff[0]='\0';

	separater='?';
	html_style(FALSE,disptype, dispon);
	html_style(TRUE,disptype, dispoff);
	if(linesize==100)
		html_line(TRUE);

	if(!nested)
	{
		#ifdef DBW_TABWIDTHFIXED
			printf("<TD WIDTH=\"%d\">%s",(linesize*600/100), dispon);
		#else
			printf("<TD WIDTH=\"%d%%\">%s",linesize, dispon);
		#endif
	}
	else
		printf("<TD WIDTH=\"%d%%\">%s",linesize, dispon);

	printf("<A HREF=\"%s/dbweb.pl",DBW_CGIBIN);
	for (i=0;i<numparams;i++)
	{
		printf("%c%s=%s",separater,params[i]->name,params[i]->value);
		separater='&';
	}
	printf("\">%s</A>%s</TD>\n",line,dispoff);
	if(linesize==100)
		html_line(FALSE);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_disp_nav\n");
	#endif

}

/*
	Builds the top level navigation line 
*/
void html_disp_nav_ent(short linesize, char *line, short disptype, char *enttype, char *entname)
{
	char dispon[256];
	char dispoff[256];
	char separater;
	short i=0;

	#ifdef HTMLDB
		fprintf(stdout, "IN html_disp_ent  linesize:%d line:%s disptype:%d enttype:%s entname:%s\n",linesize,line,disptype, enttype, entname);
	#endif

	dispon[0]='\0';
	dispoff[0]='\0';

	separater='?';
	html_style(FALSE,disptype, dispon);
	html_style(TRUE,disptype, dispoff);
	if(linesize==100)
		html_line(TRUE);

	if(!nested)
	{
		#ifdef DBW_TABWIDTHFIXED
			printf("<TD WIDTH=\"%d\">%s",(linesize*600/100), dispon);
		#else
			printf("<TD WIDTH=\"%d%%\">%s",linesize, dispon);
		#endif
	}
	else
		printf("<TD WIDTH=\"%d%%\">%s",linesize, dispon);

	printf("<A HREF=\"%s/dbweb.pl",DBW_CGIBIN);
	for (i=0;i<3;i++)
	{
		printf("%c%s=%s",separater,params[i]->name,params[i]->value);
		separater='&';
	}
	printf("&enttype=%s",enttype);
	printf("&entname=%s",entname);
	printf("\">%s</A>%s</TD>\n",line,dispoff);
	if(linesize==100)
		html_line(FALSE);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_disp_nav\n");
	#endif

}


/*
	Display the entity count for the passed entity
*/
void html_cntent(short linesize, char *enttype, int entid, short disptype)
{
	char navstr[256];
	int  numfnd=0;

	#ifdef HTMLDB
		fprintf(stdout, "IN html_cntent linesize:%d enttype:%s entid:%d disptype:%d\n", linesize, enttype, entid, disptype);
	#endif

	sprintf(params[DBW_PENTTYPE]->value,"%s",enttype);
	numfnd=entcnt(enttype,entid);
	if(numfnd)
	{
		sprintf(navstr,"%0d",numfnd);
		html_disp_nav(linesize,navstr,disptype);
	}
	else
		html_dispnum(linesize,0,disptype);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_cntent\n");
	#endif
}

void html_cntentidx(short linesize, char *enttype, char *entname, short disptype)
{
	char navstr[256];
	int  numfnd=0;

	#ifdef HTMLDB
		fprintf(stdout, "IN html_cntentidx linesize:%d entname:%s entid:%s disptype:%d\n", linesize, enttype, entname, disptype);
	#endif

	sprintf(params[DBW_PENTTYPE]->value,"%s",enttype);
	numfnd=entcntidx(entname);
	if(numfnd)
	{
		sprintf(navstr,"%0d",numfnd);
		html_disp_nav(linesize,navstr,disptype);
	}
	else
		html_dispnum(linesize,0,disptype);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_cntentidx\n");
	#endif
}

/*
	Controlling function for the top level navigation 
	line
*/
void html_ent_nav(void)
{
	char navstr[256];
	char tabname[128];
	char *entities[]={
		"Table",
		"Columns",
		"Indexes",
		"Constraints",
		"View"
	};

	#ifdef HTMLDB
		fprintf(stdout, "IN html_ent_nav\n");
	#endif
	tabname[0]='\0';

	html_start_tab(1);
	navstr[0]='\0';
	if(realtab(params[DBW_PENTNAME]->value,DBW_TAB))
	{
		if(strcmp(params[DBW_PENTTYPE]->value,DBW_tab))
		{
			sprintf(navstr,"?%s=%s&%s=%s&%s=%s&enttype=%s&entname=%s",
				params[DBW_PID]->name,
				params[DBW_PID]->value,
				params[DBW_PINST]->name,
				params[DBW_PINST]->value,
				params[DBW_PDBNAME]->name,
				params[DBW_PDBNAME]->value,
				DBW_tab,
				params[DBW_PENTNAME]->value);
			html_entnavline(navstr,entities[0]);
		}
	
		if(strcmp(params[DBW_PENTTYPE]->value,DBW_col))
		{
			sprintf(navstr,"?%s=%s&%s=%s&%s=%s&enttype=%s&entname=%s",
				params[DBW_PID]->name,
				params[DBW_PID]->value,
				params[DBW_PINST]->name,
				params[DBW_PINST]->value,
				params[DBW_PDBNAME]->name,
				params[DBW_PDBNAME]->value,
				DBW_col,
				params[DBW_PENTNAME]->value);
			html_entnavline(navstr,entities[1]);
		}
	
		if(strcmp(params[DBW_PENTTYPE]->value,DBW_idx))
		{
			sprintf(navstr,"?%s=%s&%s=%s&%s=%s&enttype=%s&entname=%s",
				params[DBW_PID]->name,
				params[DBW_PID]->value,
				params[DBW_PINST]->name,
				params[DBW_PINST]->value,
				params[DBW_PDBNAME]->name,
				params[DBW_PDBNAME]->value,
				DBW_idx,
				params[DBW_PENTNAME]->value);
			html_entnavline(navstr,entities[2]);
		}
	
		if(strcmp(params[DBW_PENTTYPE]->value,DBW_const))
		{
			sprintf(navstr,"?%s=%s&%s=%s&%s=%s&enttype=%s&entname=%s",
				params[DBW_PID]->name,
				params[DBW_PID]->value,
				params[DBW_PINST]->name,
				params[DBW_PINST]->value,
				params[DBW_PDBNAME]->name,
				params[DBW_PDBNAME]->value,
				DBW_const,
				params[DBW_PENTNAME]->value);
			html_entnavline(navstr,entities[3]);
		}
	}
	if(realidx(params[DBW_PENTNAME]->value, tabname))
	{
		sprintf(navstr,"?%s=%s&%s=%s&%s=%s&enttype=%s&entname=%s",
			params[DBW_PID]->name,
			params[DBW_PID]->value,
			params[DBW_PINST]->name,
			params[DBW_PINST]->value,
			params[DBW_PDBNAME]->name,
			params[DBW_PDBNAME]->value,
			DBW_tab,
			tabname);
		html_entnavline(navstr,entities[0]);
	}


	if(realtab(params[DBW_PENTNAME]->value,DBW_VIEW))
	{
		if(strcmp(params[DBW_PENTTYPE]->value,DBW_view))
		{
			sprintf(navstr,"?%s=%s&%s=%s&%s=%s&enttype=%s&entname=%s",
				params[DBW_PID]->name,
				params[DBW_PID]->value,
				params[DBW_PINST]->name,
				params[DBW_PINST]->value,
				params[DBW_PDBNAME]->name,
				params[DBW_PDBNAME]->value,
				DBW_view,
				params[DBW_PENTNAME]->value);
			html_entnavline(navstr,entities[4]);
		}
		else
		{
			sprintf(navstr,"?%s=%s&%s=%s&%s=%s&enttype=%s&entname=%s",
				params[DBW_PID]->name,
				params[DBW_PID]->value,
				params[DBW_PINST]->name,
				params[DBW_PINST]->value,
				params[DBW_PDBNAME]->name,
				params[DBW_PDBNAME]->value,
				DBW_col,
				params[DBW_PENTNAME]->value);
			html_entnavline(navstr,entities[1]);
		}
	}
	html_stop_tab();
	#ifdef HTMLDB
		fprintf(stdout, "OUT html_ent_nav\n");
	#endif

}

/*
	Display the connection line
*/
void html_conline(short conntype)
{
	char navstr[256];

	#ifdef HTMLDB
		fprintf(stdout, "IN html_conline conntype:%d\n",conntype);
	#endif

	html_start_tab(1);
	html_line_centre(TRUE);
	sprintf(navstr,"?%s=%s",
		params[DBW_PID]->name,
		params[DBW_PID]->value);
	html_navimg(navstr,"Connections");
	if(conntype==1)
	{
		if(havesqlcmd())
		{
			sprintf(navstr,"?%s=%s&%s=%s&%s=%s&%s=%s",
				params[DBW_PID]->name,
				params[DBW_PID]->value,
				params[DBW_PINST]->name,
				params[DBW_PINST]->value,
				params[DBW_PDBNAME]->name,
				params[DBW_PDBNAME]->value,
				params[DBW_PENTTYPE]->name,
				DBW_SQLCMD);
			html_navimg(navstr,"SQL");
		}
		sprintf(navstr,"?%s=%s&%s=%s&%s=%s&%s=%s",
			params[DBW_PID]->name,
			params[DBW_PID]->value,
			params[DBW_PINST]->name,
			params[DBW_PINST]->value,
			params[DBW_PDBNAME]->name,
			params[DBW_PDBNAME]->value,
			params[DBW_PENTTYPE]->name,
			DBW_ONSTAT);
		html_navimg(navstr,"Server");
		sprintf(navstr,"?%s=%s&%s=%s",
			params[DBW_PID]->name,
			params[DBW_PID]->value,
			params[DBW_PINST]->name,
			params[DBW_PINST]->value);
		html_navimg(navstr,"Databases");
		sprintf(navstr,"?%s=%s&%s=%s&%s=%s&%s=%s",
			params[DBW_PID]->name,
			params[DBW_PID]->value,
			params[DBW_PINST]->name,
			params[DBW_PINST]->value,
			params[DBW_PDBNAME]->name,
			params[DBW_PDBNAME]->value,
			params[DBW_PENTTYPE]->name,
			DBW_TAB);
		html_navimg(navstr,"Tables");
		sprintf(navstr,"?%s=%s&%s=%s&%s=%s&%s=%s",
			params[DBW_PID]->name,
			params[DBW_PID]->value,
			params[DBW_PINST]->name,
			params[DBW_PINST]->value,
			params[DBW_PDBNAME]->name,
			params[DBW_PDBNAME]->value,
			params[DBW_PENTTYPE]->name,
			DBW_IDX);
		html_navimg(navstr,"Indexes");
		sprintf(navstr,"?%s=%s&%s=%s&%s=%s&%s=%s",
			params[DBW_PID]->name,
			params[DBW_PID]->value,
			params[DBW_PINST]->name,
			params[DBW_PINST]->value,
			params[DBW_PDBNAME]->name,
			params[DBW_PDBNAME]->value,
			params[DBW_PENTTYPE]->name,
			DBW_VIEW);
		html_navimg(navstr,"Views");
		sprintf(navstr,"?%s=%s&%s=%s&%s=%s&%s=%s",
			params[DBW_PID]->name,
			params[DBW_PID]->value,
			params[DBW_PINST]->name,
			params[DBW_PINST]->value,
			params[DBW_PDBNAME]->name,
			params[DBW_PDBNAME]->value,
			params[DBW_PENTTYPE]->name,
			DBW_TRIG);
		html_navimg(navstr,"Triggers");
		sprintf(navstr,"?%s=%s&%s=%s&%s=%s&%s=%s",
			params[DBW_PID]->name,
			params[DBW_PID]->value,
			params[DBW_PINST]->name,
			params[DBW_PINST]->value,
			params[DBW_PDBNAME]->name,
			params[DBW_PDBNAME]->value,
			params[DBW_PENTTYPE]->name,
			DBW_PROC);
		html_navimg(navstr,"Procedures");
	}
	html_line_centre(FALSE);
	html_stop_tab();
	html_separator();

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_conline\n");
	#endif
}

/*
	Entity table title line
*/
void html_ent_title(void)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_ent_title\n");
	#endif

	html_start_tab(4);
	html_line(TRUE);
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_IDX))
	{
			html_dispstr(40,"Index Name",1);
			html_dispstr(30,"&nbsp;",1);
			html_dispstr(30,"No Columns",1);
	}
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_TAB))
	{
			html_dispstr(40,"Table Name",1);
			html_dispstr(20,"No Columns",1);
			html_dispstr(20,"No Indexes",1);
			html_dispstr(20,"No Constraints",1);
	}
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_PROC))
	{
			html_dispstr(40,"Procedure Name",1);
			html_dispstr(60,"&nbsp;",1);
	}
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_TRIG))
	{
			html_dispstr(40,"Trigger Name",1);
			html_dispstr(30,"Type",1);
			html_dispstr(30,"Table",1);
	}
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_VIEW))
	{
			html_dispstr(40,"View Name",1);
			html_dispstr(30,"&nbsp;",1);
			html_dispstr(30,"No Columns",1);
	}
	html_line(FALSE);
	html_stop_tab();

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_ent_title\n");
	#endif
}

/* 
	Controlling function for displaying the entities
*/
void html_entdisp(char *enttype, int entid, char *entname)
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_entdisp\n");
	#endif

	if(!strcmp(enttype,DBW_IDX))
	{
		html_dispstr(70,entname,0);
		html_cntentidx(30,DBW_constidx,entname,0);
	}
	if(!strcmp(enttype,DBW_TAB))
	{
		html_disp_nav_ent(40,entname,0,DBW_tab,entname);
		html_cntent(20,DBW_col,entid,0);
		html_cntent(20,DBW_idx,entid,0);
		html_cntent(20,DBW_const,entid,0);
	}
	if(!strcmp(enttype,DBW_PROC))
	{
		html_disp_nav_ent(100,entname,0,DBW_proc,entname);
	}
	if(!strcmp(enttype,DBW_TRIG))
	{
		html_disp_nav_ent(40,entname,0,DBW_trig,entname);
		enttrigsum(entid);
	}
	if(!strcmp(enttype,DBW_VIEW))
	{
		html_disp_nav_ent(70,entname,0,DBW_view,entname);
		html_cntent(30,DBW_col,entid,0);
	}

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_entdisp\n");
	#endif
}

/*
	Display the entity summary information
*/
void html_ent_sum(char *enttype, int cnt)
{
	#ifdef HTMLDB
		fprintf(stdout, "IN html_ent_sum\n");
	#endif

	html_start_tab(2);
	if(!strcmp(enttype,DBW_IDX))
		html_dispstr(40,"Number of Indexes",1);
	if(!strcmp(enttype,DBW_PROC))
		html_dispstr(40,"Number of Procedures",1);
	if(!strcmp(enttype,DBW_TRIG))
		html_dispstr(40,"Number of Triggers",1);
	if(!strcmp(enttype,DBW_TAB))
		html_dispstr(40,"Number of Tables",1);
	if(!strcmp(enttype,DBW_VIEW))
		html_dispstr(40,"Number of Views",1);
	html_dispnum(60,cnt,0);
	html_stop_tab();

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_ent_sum\n");
	#endif
}


void html_separator() 
{

	#ifdef HTMLDB
		fprintf(stdout, "IN html_separator\n");
	#endif

	printf("<HR>\n");

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_separator\n");
	#endif
}

void html_cwrite(void)
{
	#ifdef HTMLDB
		fprintf(stdout, "IN html_cwrite\n");
	#endif

	printf("<TD ALIGN=CENTER VALIGN=CENTER><A HREF=\"http://www.oninit.com\"><IMG SRC=\"%-s/images/oninit.gif\" BORDER=0 ALT=\"Oninit Ltd\"></A>",DBW_HTMLROOT);
	printf("<br><FONT SIZE=2><A HREF=\"%-s/dbweb/copyright.html\">[copyright Oninit]</A><br>",DBW_HTMLROOT);
	printf("<A HREF=\"%-s/dbweb/credits.html\">Credits</A></FONT></TD>",DBW_HTMLROOT);

	#ifdef HTMLDB
		fprintf(stdout, "OUT html_cwrite\n");
	#endif
}

void html_dispauth(short width,short enttype, char *auth)
{
	short i=0;

	#ifdef DEBUG
		fprintf(stdout, "IN: html_dispauth width:%d enttype:%d auth:%s\n",width,enttype,auth);
	#endif

	for(i=0;i<strlen(auth);i++)
	{
		if(auth[i]=='-')
			html_dispstr(width,"&nbsp;",0);
		else
		{
			if(tolower(auth[i])==auth[i])
				html_dispstr(width,"x",4);
			else
				html_dispstr(width,"X",4);
		}
	}
}


void html_layout(short layout)
{
	#ifdef DEBUG
		fprintf(stdout, "IN: html_layout layout:%d \n",layout);
	#endif

	if((!strcmp(params[DBW_PENTTYPE]->value,DBW_DBS))|| (!strcmp(params[DBW_PENTTYPE]->value,DBW_trig))||
		(!strcmp(params[DBW_PENTTYPE]->value,DBW_proc))||(!strcmp(params[DBW_PENTTYPE]->value,DBW_role)))
	{
		if(layout)
			html_conline(1);
		else
			html_separator();
	}
	else
	{
		if(layout)
		{
			html_conline(1);
			html_start_tab(2);
			printf("<tr><td width=15%% valign=top>");
			nested++;
			html_ent_nav();
			printf("</td><td>");
		}
		else
		{
			printf("</td></tr>");
			html_stop_tab();
			html_separator();
			nested--;
		}
	}
}

