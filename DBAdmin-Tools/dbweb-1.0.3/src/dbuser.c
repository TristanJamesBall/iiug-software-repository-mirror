#include <stdio.h>
#include <string.h>
#include "dbweb.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#endif

#ifndef DBW_CGIBIN
	#define DBW_CGIBIN "/cgi-bin"
#endif

char VER_DBUSER_C[] ="@(#)C-Code dbuser.c 1.3@(#)";

/*
	Generate a login form
*/
void newuser(void)
{
	short i=0;

	printf("<form method=\"POST\" action=\"%s/dbweb.pl\">\n", DBW_CGIBIN);

	for (i=0;i<numparams;i++)
		printf("<input type=\"hidden\" name=\"%s\" value=\"%s\">\n",params[i]->name,params[i]->value);
	html_start_tab(2);
	printf("<tr><td width=\"25%%\" align=\"left\">Login Name:</td>\n");
	printf("<td width=\"75%%\">\n");
	printf("<input type=\"text\" name=\"login\" size=\"30\"></td>\n");
	printf("</tr>\n");
	printf("<tr>\n");
	printf("<td width=\"25%%\" align=\"left\">Password:</td>\n");
	printf("<td width=\"75%%\">\n");
	printf("<input type=\"password\" name=\"password\" size=\"30\"></td>\n");
	printf("</tr>\n");
	html_tabline();
	printf("<tr>\n");
	printf("<td colspan=\"2\" align=\"center\" width=\"100%%\">\n");
	printf("<input type=\"submit\" value=\"Login\" name=\"submit\"></td>\n");
	printf("</tr>\n");
	html_stop_tab();
	printf("</form>\n");

}

/*
	Generate access denied screen
*/
void chkaccess(void)
{

	html_conline(1);
	html_start_tab(1);
	html_dispstr(100,"Access to this database is Denied",5);
	html_stop_tab();

}


