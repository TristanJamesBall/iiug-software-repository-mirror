/*
	Module : @(#)ESQL-Code dbchunks.ec 1.10@(#)

	Extract and displays the DBspace/chunk information

*/
EXEC SQL include sqltypes.h;
EXEC SQL include sqlhdr.h;
EXEC SQL include datetime.h;
EXEC SQL include sqlca.h;
EXEC SQL include dbweb.eh;

#include "dbweb.h"
#include "coltype.h"
#include "strutil.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>


/*
 Basic prototypes  for pages
*/
static const char   VER_DBCHUNKS_EC[] ="@(#)ESQL-Code dbchunks.ec 1.10@(#)";

short getdbssum()
{
	EXEC SQL BEGIN DECLARE SECTION;
		char       dbspace[DBW_DB_SIZE+1];
		int        is_mirrored;
		int        is_blobspace;
		int        is_temp;
		int        flags;
		char       sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short     exitstat=TRUE;
	short     ok=TRUE;
	char      flagstr[256];

	#ifdef DEBUG
		fprintf(stdout, "IN: getdbssum \n");
	#endif
	flagstr[0]='\0';

	sprintf(dbspace,"%s", params[DBW_PENTNAME]->value);

	html_start_tab(1);
	html_tabline();
	html_line(TRUE);
	html_dispstr(100,"DBSpace",1);
	html_stop_tab();
	sprintf(sqlstr,"SELECT is_mirrored, is_blobspace, is_temp, flags \
		FROM sysmaster:sysdbspaces \
		WHERE name = '%s'",dbspace);

	EXEC SQL PREPARE s_getdbssum FROM :sqlstr;
	checkit("PREPARE s_getdbssum", TRUE);

	EXEC SQL DECLARE c_getdbssum CURSOR FOR s_getdbssum;
	checkit("DECLARE s_getdbssum", TRUE);

	EXEC SQL OPEN c_getdbssum;
	if (!checkit("OPEN c_getdbssum",FALSE))
	{
		html_start_tab(4);
		html_dispstr(15,"Mirrored",5);
		html_dispstr(15,"BlobSpace",5);
		html_dispstr(15,"Temp",5);
		html_dispstr(55,"Status",5);
		while(ok)
		{
			EXEC SQL FETCH c_getdbssum INTO :is_mirrored, :is_blobspace, :is_temp, :flags;
			if(checkit("FETCH c_getdbssum", FALSE))
				ok=!(ok);
			else
			{
				html_line(TRUE);
				if(is_mirrored)
					html_dispstr(15,"X",4);
				else	
					html_dispstr(15,"-",4);
				if(is_blobspace)
					html_dispstr(15,"X",4);
				else	
					html_dispstr(15,"-",4);
				if(is_temp)
					html_dispstr(15,"X",4);
				else	
					html_dispstr(15,"-",4);
				dbsflags(flags,flagstr);
				html_dispstr(55,flagstr,4);
				html_line(FALSE);
			}
		}
		html_stop_tab();
		html_separator();
	}

	getentchunks(dbspace,0);

	EXEC SQL FREE c_getdbssum;                             
	EXEC SQL FREE p_getdbssum;                             
	return(exitstat);
}

void getentchunks(char *p_entname, short outopt)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char       *entname=p_entname;
		int        chknum;
		int        chksize;
		int        offset;
		int        nfree;
		char       fname[129];
		char       mfname[129];
		int        moffset;
		int        flags;
		int        is_mirrored;
		char       sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short ok=TRUE;
	char flagstr[256];

	#ifdef DEBUG
		fprintf(stdout, "IN: getdbschunks \n");
	#endif
	flagstr[0]='\0';

	html_start_tab(1);
	html_line(TRUE);
	html_dispstr(100,"Chunks",1);
	html_stop_tab();
	if(outopt)
		sprintf(sqlstr,"SELECT DISTINCT syschunks.chknum, chksize, offset, \
			nfree, fname, mfname, moffset, syschunks.flags, is_mirrored \
			FROM sysmaster:sysdbspaces sysdbspaces, \
			sysmaster:syschunks syschunks, \
			sysmaster:sysextents sysextents \
			WHERE tabname = '%s' \
			AND sysdbspaces.dbsnum = syschunks.dbsnum \
			AND HEX(start/1048576) = chknum \
			AND dbsname = '%s'",entname, params[DBW_PDBNAME]->value);
	else
		sprintf(sqlstr,"SELECT syschunks.chknum, chksize, offset, nfree, \
			fname, mfname, moffset, syschunks.flags, is_mirrored \
			FROM sysmaster:sysdbspaces sysdbspaces, \
			sysmaster:syschunks syschunks \
			WHERE name = '%s' \
			AND sysdbspaces.dbsnum = syschunks.dbsnum", entname);

	EXEC SQL PREPARE s_getdbschunks FROM :sqlstr;
	checkit("PREPARE s_getdbschunks", TRUE);

	EXEC SQL DECLARE c_getdbschunks CURSOR FOR s_getdbschunks;
	checkit("DECLARE s_getdbschunks", TRUE);

	EXEC SQL OPEN c_getdbschunks;
	if (!checkit("OPEN c_getdbschunks",FALSE))
	{
		html_start_tab(7);
		html_line(TRUE);
		html_dispstr(10,"No",1);
		html_dispstr(10,"Size",1);
		html_dispstr(10,"Free",1);
		html_dispstr(40,"Path",1);
		html_dispstr(10,"Offset",1);
		html_dispstr(20,"Status",5);
		html_line(FALSE);
		while(ok)
		{
			EXEC SQL FETCH c_getdbschunks INTO :chknum, :chksize, :offset, :nfree, :fname, :mfname, :moffset, :flags, :is_mirrored;
			if(checkit("FETCH c_getdbschunks", FALSE))
				ok=!(ok);
			else
			{
				flagstr[0]='\0';
				html_line(TRUE);
				html_dispnum(10,chknum,0);
				html_dispnum(10,chksize,0);
				html_dispnum(10,nfree,0);
				html_dispstr(40,fname,0);
				html_dispnum(10,offset,0);
				chkflags(flags,flagstr);
				html_dispstr(20,flagstr,4);
				html_line(FALSE);

				if(is_mirrored)
				{
					html_line(TRUE);
					html_dispstr(10,"&nbsp;",0);
					html_dispstr(10,"&nbsp;",0);
					html_dispstr(10,"&nbsp;",0);
					html_dispstr(40,fname,0);
					html_dispnum(10,offset,0);
					html_dispstr(20,"&nbsp;",0);
					html_line(FALSE);
				}
				html_tabline();
			}
		}
		html_stop_tab();
	}

	EXEC SQL FREE c_getdbschunks;                             
	EXEC SQL FREE p_getdbschunks;                             
}

void dbssum(char *p_dbname)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char	*dbname=p_dbname;
		char	name[DBW_DB_SIZE+1];
		int		dbsnum;
		char	sqlstr[DBW_SQLSTR];
		int		pctfree;
	EXEC SQL END DECLARE SECTION;
	short ok=TRUE;

	#ifdef DEBUG
		fprintf(stdout, "IN: dbssum  p_dbname:%s \n", p_dbname);
	#endif

	html_start_tab(3);
	html_line(TRUE);
	html_dispstr(25,"&nbsp;",1);
	html_dispstr(50,"DBSpaces",1);
	html_dispstr(25,"% Free",1);
	html_stop_tab();
	sprintf(sqlstr,"SELECT DISTINCT sysdbspaces.dbsnum, name, \
		(100*SUM(nfree)/SUM(chksize)) \
		FROM sysmaster:syschunks syschunks, \
		sysmaster:sysextents sysextents, \
		sysmaster:sysdbspaces sysdbspaces \
		WHERE sysdbspaces.dbsnum = syschunks.dbsnum \
		AND HEX(start/1048576) = chknum \
		AND dbsname = '%s' \
		GROUP BY 1,2 \
		ORDER BY 1",dbname);

	EXEC SQL PREPARE s_dbssum FROM :sqlstr;
	checkit("PREPARE s_dbssum", TRUE);

	EXEC SQL DECLARE c_dbssum CURSOR FOR s_dbssum;
	checkit("DECLARE s_dbssum", TRUE);

	EXEC SQL OPEN c_dbssum;
	if (!checkit("OPEN c_dbssum",FALSE))
	{
		html_start_tab(3);
		while(ok)
		{
			EXEC SQL FETCH c_dbssum INTO :dbsnum, :name, :pctfree;
			if(checkit("FETCH c_dbssum", FALSE))
				ok=!(ok);
			else
			{
				trimname(name, DBW_DB_SIZE);
				html_line(TRUE);
				html_dispstr(25,"&nbsp;",0);
				sprintf(params[DBW_PENTTYPE]->value,"C");
				sprintf(params[DBW_PENTNAME]->value,"%s",name);
				html_disp_nav(50,name,0);
				html_dispnum(25,pctfree,0);
				html_line(FALSE);
			}
		}
		html_stop_tab();
	}

	EXEC SQL FREE c_dbssum;                             
	EXEC SQL FREE p_dbssum;                             
}

