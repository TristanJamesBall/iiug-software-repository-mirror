/*
	Module : @(#)ESQL-Code dbperms.ec 1.12@(#)

	Extract and displays the entity permissions

*/
EXEC SQL include sqltypes.h;
EXEC SQL include sqlhdr.h;
EXEC SQL include datetime.h;
EXEC SQL include sqlca.h;
EXEC SQL include dbweb.eh;

#include "dbweb.h"
#include "coltype.h"
#include "sysinfo.h"
#include "strutil.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

/*
 Basic prototypes  for pages
*/
static const char   VER_DBPERMS_EC[] ="@(#)ESQL-Code dbperms.ec 1.12@(#)";

void roleheader(short roletype);
void chkdbaccess(char *p_username);

/*
	Get the table permissions
*/

void tabperms(char *p_tabname)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char   *tabname=p_tabname;
		char   tabauth[10];
		char   grantee[DBW_USERSIZE+1];
		char   grantor[DBW_USERSIZE+1];
		char   sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short ok=TRUE;

	#ifdef DEBUG
		fprintf(stdout, "IN: tabperms p_tabname:%s\n",p_tabname);
	#endif

	sprintf(sqlstr,"SELECT grantor, grantee, tabauth \
		FROM systables, systabauth \
		WHERE systables.tabid = systabauth.tabid \
		AND tabname = '%s'",tabname);

	EXEC SQL PREPARE s_tabperms FROM :sqlstr;
	checkit("PREPARE s_tabperms", TRUE);

	EXEC SQL DECLARE c_tabperms CURSOR FOR s_tabperms;
	checkit("DECLARE s_tabperms", TRUE);
	
	html_start_tab(10);
	html_line(TRUE);
	html_dispstr(10,"Grantee",1);
	html_dispstr(10,"Grantor",1);
	html_dispstr(10,"Select",5);
	html_dispstr(10,"Update",5);
	html_dispstr(10,"Columns",5);
	html_dispstr(10,"Insert",5);
	html_dispstr(10,"Delete",5);
	html_dispstr(10,"Index",5);
	html_dispstr(10,"Alter",5);
	html_dispstr(10,"Resources",5);
	html_line(FALSE);
	EXEC SQL OPEN c_tabperms;
	if (!checkit("OPEN c_tabperms",FALSE))
	{
		while(ok)
		{
			EXEC SQL FETCH c_tabperms INTO :grantor,:grantee,:tabauth;
			if(checkit("FETCH c_tabperms", FALSE))
				ok=!(ok);
			else
			{
				html_line(TRUE);
				html_dispstr(10,grantee,0);
				html_dispstr(10,grantor,0);
				html_dispauth(10,DBW_TABLE,tabauth);
				html_line(FALSE);
			}
		}
	}
	html_stop_tab();
	EXEC SQL FREE c_tabperms;                             
	EXEC SQL FREE p_tabperms;                             
}

/*
	Get the column permissions
*/
void colperms(char *p_tabname)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char   *tabname=p_tabname;
		char   colauth[4];
		char   grantee[DBW_USERSIZE+1];
		char   grantor[DBW_USERSIZE+1];
		char   sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short ok=TRUE;

	#ifdef DEBUG
		fprintf(stdout, "IN: colperms p_tabname:%s\n",p_tabname);
	#endif

	sprintf(sqlstr,"SELECT grantor, grantee, colauth \
		FROM systables, syscolauth \
		WHERE systables.tabid = syscolauth.tabid \
		AND tabname = '%s'",tabname);

	EXEC SQL PREPARE s_colperms FROM :sqlstr;
	checkit("PREPARE s_colperms", TRUE);

	EXEC SQL DECLARE c_colperms CURSOR FOR s_colperms;
	checkit("DECLARE s_colperms", TRUE);
	
	html_start_tab(5);
	html_tabline();
	html_line(TRUE);
	html_dispstr(20,"Grantee",1);
	html_dispstr(20,"Grantor",1);
	html_dispstr(20,"Select",5);
	html_dispstr(20,"Update",5);
	html_dispstr(20,"References",5);
	html_line(FALSE);
	EXEC SQL OPEN c_colperms;
	if (!checkit("OPEN c_colperms",FALSE))
	{
		while(ok)
		{
			EXEC SQL FETCH c_colperms INTO :grantor,:grantee,:colauth;
			if(checkit("FETCH c_colperms", FALSE))
				ok=!(ok);
			else
			{
				html_line(TRUE);
				html_dispstr(20,grantee,0);
				html_dispstr(20,grantor,0);
				html_dispauth(20,DBW_COLUMN,colauth);
				html_line(FALSE);
			}
		}
	}
	html_stop_tab();
	EXEC SQL FREE c_colperms;                             
	EXEC SQL FREE p_colperms;                             
}

/*
	Get the procedure permissions
*/
void procperms(int p_procid)
{
	EXEC SQL BEGIN DECLARE SECTION;
		int    procid=p_procid;
		char   procauth[2];
		char   grantee[DBW_USERSIZE+1];
		char   grantor[DBW_USERSIZE+1];
		char   sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short ok=TRUE;

	#ifdef DEBUG
		fprintf(stdout, "IN: procperms p_procid:%d\n",p_procid);
	#endif

	/*
		Need procid for the later engines that allow
		parameter overloading
	*/
	sprintf(sqlstr,"SELECT grantor, grantee, procauth \
		FROM sysprocauth, sysprocedures \
		WHERE sysprocauth.procid = sysprocedures.procid \
		AND sysprocedures.procid = '%d' ORDER BY 1",procid);

	EXEC SQL PREPARE s_procperms FROM :sqlstr;
	checkit("PREPARE s_procperms", TRUE);

	EXEC SQL DECLARE c_procperms CURSOR FOR s_procperms;
	checkit("DECLARE s_procperms", TRUE);
	
	html_start_tab(3);
	html_line(TRUE);
	html_dispstr(33,"Grantee",1);
	html_dispstr(33,"Grantor",1);
	html_dispstr(34,"Execute",5);
	html_line(FALSE);
	EXEC SQL OPEN c_procperms;
	if (!checkit("OPEN c_procperms",FALSE))
	{
		while(ok)
		{
			EXEC SQL FETCH c_procperms INTO :grantor,:grantee,:procauth;
			if(checkit("FETCH c_procperms", FALSE))
				ok=!(ok);
			else
			{
				html_line(TRUE);
				trimname(grantee,DBW_USERSIZE);
				trimname(grantor,DBW_USERSIZE);
				html_dispstr(33,grantee,0);
				html_dispstr(33,grantor,0);
				html_dispauth(34,DBW_PROCEDURE,procauth);
				html_line(FALSE);
			}
		}
	}
	html_stop_tab();
	EXEC SQL FREE c_procperms;                             
	EXEC SQL FREE p_procperms;                             
}

/*
	Get the database permissions
*/
void dbperms()
{
	EXEC SQL BEGIN DECLARE SECTION;
		char   username[DBW_USERSIZE+1];
		char   *usertype[]={
			"D",                
			"R",              
			"C",
			"G"};
		char   sqlstr[DBW_SQLSTR];
		short numfnd=0;
	EXEC SQL END DECLARE SECTION;
	char   *userdesc[]={
		"DBA Permission",                
		"Resource Permission",              
		"Connect Permission",
		"Roles"};
	short ok=TRUE;
	short cnt=0;
	short i=0;

	#ifdef DEBUG
		fprintf(stdout, "IN: dbperms \n");
	#endif

	sprintf(sqlstr,"SELECT username \
		FROM sysusers \
		WHERE usertype = ? ORDER BY 1");

	numfnd = ( table_exists("sysroleauth") ) ? 1 : 0;
	numfnd+=3;

	EXEC SQL PREPARE s_dbperms FROM :sqlstr;
	checkit("PREPARE s_dbperms", TRUE);

	EXEC SQL DECLARE c_dbperms CURSOR FOR s_dbperms;
	checkit("DECLARE s_dbperms", TRUE);
	
	html_start_tab(2);
	for(i=0;i<numfnd;i++)
	{
		cnt=0;
		ok=TRUE;
		EXEC SQL OPEN c_dbperms USING :usertype[i];
		if (!checkit("OPEN c_dbperms",FALSE))
		{
			html_dispstr(100,userdesc[i],1);
			while(ok)
			{
				EXEC SQL FETCH c_dbperms INTO :username;
				if(checkit("FETCH c_dbperms", FALSE))
					ok=!(ok);
				else
				{
					cnt++;
					html_line(TRUE);
					html_dispstr(50,"&nbsp;",0);
					if(i==3)
						html_disp_nav_ent(50,username,0,DBW_role,username);
					else
						html_dispstr(50,username,0);
					html_line(FALSE);
				}
				if(!cnt)
				{
					html_dispstr(50,"&nbsp;",0);
					html_dispstr(50,"None",0);
				}
			}
		}
	}
	html_stop_tab();
	EXEC SQL FREE c_dbperms;                             
	EXEC SQL FREE p_dbperms;                             
}


short roleperms(char *p_rolename)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char   *rolename=p_rolename;
		char   sqlstr[DBW_SQLSTR];
		int    roletype;
		char   roleentity[DBW_DB_SIZE+1];
		char   rolesubentity[DBW_DB_SIZE+1];
		char   roleauth[DBW_DB_SIZE+1];
	EXEC SQL END DECLARE SECTION;
	short oldroletype=0;
	short exitstat=TRUE;
	short ok=TRUE;
	short cnt=0;

	#ifdef DEBUG
		fprintf(stdout, "IN: roleperms  p_rolename:%s \n", p_rolename);
	#endif

	sprintf(sqlstr,"SELECT 1, tabname, '-', tabauth \
			FROM systabauth, systables \
			WHERE grantee = '%s' \
			AND systabauth.tabid = systables.tabid \
		UNION \
		SELECT 3, procname, '-', procauth \
			FROM sysprocauth, sysprocedures \
			WHERE grantee = '%s' \
			AND sysprocauth.procid = sysprocedures.procid \
		UNION \
		SELECT 2, tabname, colname, colauth \
			FROM syscolauth, systables, syscolumns \
			WHERE grantee = '%s' \
			AND syscolauth.tabid = systables.tabid \
			AND syscolumns.tabid = systables.tabid \
		ORDER BY 1 ",rolename, rolename, rolename);

	EXEC SQL PREPARE s_roleperms FROM :sqlstr;
	checkit("PREPARE s_roleperms", TRUE);

	EXEC SQL DECLARE c_roleperms CURSOR FOR s_roleperms;
	checkit("DECLARE s_roleperms", TRUE);
	
	html_conline(1);
	html_start_tab(2);
	cnt=0;
	ok=TRUE;
	EXEC SQL OPEN c_roleperms;
	if (!checkit("OPEN c_dbperms",FALSE))
	{
		while(ok)
		{
			EXEC SQL FETCH c_roleperms INTO :roletype, :roleentity, :rolesubentity, :roleauth;
			if(checkit("FETCH c_roleperms", FALSE))
				ok=!(ok);
			else
			{
				trimname(roleauth,DBW_DB_SIZE);
				if(roletype!=oldroletype)
				{
					if(oldroletype)
						html_stop_tab();
					roleheader(roletype);
					oldroletype=roletype;
				}
				html_line(TRUE);
				html_dispstr(10,roleentity,0);
				html_dispauth(10,roletype,roleauth);
				html_line(FALSE);
			}
		}
	}
	html_stop_tab();
	EXEC SQL FREE c_roleperms; 
	EXEC SQL FREE p_roleperms;
	return(exitstat);
}

void roleheader(short roletype)
{
	#ifdef DEBUG
		fprintf(stdout, "IN: roleheader roletype:%d \n",roletype);
	#endif
	switch(roletype)
	{
		case DBW_TABLE:
			html_start_tab(9);
			html_line(TRUE);
			html_dispstr(10,"&nbsp;",5);
			html_dispstr(11,"Select",5);
			html_dispstr(11,"Update",5);
			html_dispstr(11,"Columns",5);
			html_dispstr(11,"Insert",5);
			html_dispstr(11,"Delete",5);
			html_dispstr(11,"Index",5);
			html_dispstr(11,"Alter",5);
			html_dispstr(13,"Resources",5);
			html_line(TRUE);
			break;
		case DBW_COLUMN:
			html_start_tab(4);
			html_tabline();
			html_line(TRUE);
			html_dispstr(10,"&nbsp;",0);
			html_dispstr(30,"Select",5);
			html_dispstr(30,"Update",5);
			html_dispstr(30,"References",5);
			html_line(FALSE);
			break;
		case DBW_PROCEDURE:
			html_start_tab(2);
			html_tabline();
			html_line(TRUE);
			html_dispstr(10,"&nbsp;",5);
			html_dispstr(90,"Execute",5);
			html_line(FALSE);
			break;
	}
	html_tabline();
}

void chkdbaccess(char *p_username)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char   *username=p_username;
		short  numfnd=0;
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "IN: chkdbaccess p_username:%s\n",p_username);
	#endif

	EXEC SQL SELECT COUNT(*) INTO :numfnd FROM sysusers WHERE username = :username AND usertype =  'D';
	if(numfnd)
	{
		html_error("[Access] DBA access refused");
		exit(DBW_ERR_EAUTH);
	}
}
