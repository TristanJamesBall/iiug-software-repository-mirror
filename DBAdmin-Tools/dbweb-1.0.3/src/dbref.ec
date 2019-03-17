EXEC SQL include sqltypes.h;
EXEC SQL include sqlhdr.h;
EXEC SQL include datetime.h;
EXEC SQL include sqlca.h;
EXEC SQL include locator.h;
EXEC SQL include dbweb.eh;

#include "dbweb.h"
#include "strutil.h"
#include "sysinfo.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const char   VER_DBREF_EC[] ="@(#)ESQL-Code dbref.ec 1.6@(#)";

/*
	Get the elements for the passed entity and tabid 
*/
int entcnt(char *p_enttype, int p_entid)
{
	EXEC SQL BEGIN DECLARE SECTION;
		int numidx=0;
		int entid=p_entid;
		char *enttype=p_enttype;
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "IN: entcnt p_enttype:%s p_entid:%d\n",p_enttype, p_entid);
	#endif

	/* 
		Columns at a summary level or table level
	*/
	if(!strcmp(enttype,DBW_col))
	{
		EXEC SQL SELECT COUNT(*)
			INTO :numidx
			FROM syscolumns
			WHERE tabid = :entid;
		checkit("SELECT entcnt c",FALSE);
	}
	/* 
		Indexes 
	*/
	if(!strcmp(enttype,DBW_idx))
	{
		EXEC SQL SELECT COUNT(*)
			INTO :numidx
			FROM sysindexes
			WHERE tabid = :entid
			AND idxname[1] != " ";
		checkit("SELECT entcnt i",FALSE);
	}
	if(!strcmp(enttype,DBW_const))
	{
		EXEC SQL SELECT COUNT(*)
			INTO :numidx
			FROM sysconstraints
			WHERE tabid = :entid;
		checkit("SELECT entcnt r",FALSE);
	}
	return(numidx);
}

int realidx(char *p_entname, char *p_tabname)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char tabname[DBW_DB_SIZE+1];
		char *entname=p_entname;
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "IN: realidx p_entname:%s  p_tabname:%s\n",p_entname,p_tabname);
	#endif

	EXEC SQL SELECT tabname
		INTO :tabname
		FROM systables, sysindexes
		WHERE systables.tabid = sysindexes.tabid
		AND idxname = :entname;
	checkit("SELECT realidx",FALSE);
	if(SQLCODE==100)
		return(FALSE);
	trimname(tabname,DBW_DB_SIZE);
	strcpy(p_tabname, tabname);
	return(TRUE);
}

/*
	Is the entity really a view or table
*/
int realtab(char *p_entname, char *p_enttype)
{
	EXEC SQL BEGIN DECLARE SECTION;
		int tabid;
		char *entname=p_entname;
		char *enttype=p_enttype;
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "IN: realtab  p_entname:%s p_enttype:%s\n",p_entname,p_enttype);
	#endif

	EXEC SQL SELECT tabid
		INTO :tabid
		FROM systables
		WHERE tabname = :entname
		AND tabtype = :enttype; 
	checkit("SELECT realtab",FALSE);
	if(SQLCODE==100)
		return(FALSE);
	else
		return(TRUE);

}

/*
	Get the dbspace for the passed dbname/table
*/
void tabdbs(char *p_dbname, char *p_tabname)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char     dbspace[DBW_CON_SIZE+1];
		char     *dbname=p_dbname;
		char     *tabname=p_tabname;
		char     sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short ok=TRUE;

	#ifdef DEBUG
		fprintf(stdout, "IN: tabdbs p_dbname:%s  p_tabname:%s\n",p_dbname, p_tabname);
	#endif
	
	sprintf(sqlstr,"SELECT sysdbspaces.name \
		FROM sysmaster:systabnames systabnames, \
			sysmaster:sysdbspaces sysdbspaces \
		WHERE sysdbspaces.dbsnum = TRUNC(systabnames.partnum/1048576) \
		AND tabname = '%s' AND dbsname = '%s'",tabname,dbname);

	/* 
		Have we got extended information 
	*/
	if	( table_exists("syscolattribs") )
	{
		strcat(sqlstr," UNION SELECT sbspace FROM syscolattribs, systables WHERE systables.tabid = syscolattribs.tabid and systables.tabname = '");
		strcat(sqlstr,tabname);
		strcat(sqlstr,"'");
	}

	EXEC SQL PREPARE s_tabdbs FROM :sqlstr;
	checkit("PREPARE s_tabdbs", TRUE);
	
	EXEC SQL DECLARE c_tabdbs CURSOR FOR s_tabdbs;
	checkit("DECLARE s_tabdbs", TRUE);

	html_start_tab(2);
	EXEC SQL OPEN c_tabdbs;
	if (!checkit("OPEN c_tabdbs",FALSE))
	{
		html_line(TRUE);
		html_dispstr(30,"DBSpaces",1);
		html_dispstr(70,"&nbsp;",1);
		html_line(FALSE);
		while(ok)
		{
			EXEC SQL FETCH c_tabdbs INTO :dbspace;
			if(checkit("OPEN c_tabdbs",FALSE))
				ok=(!ok);
			else
			{
				html_line(TRUE);
				trimname(dbspace,DBW_DB_SIZE);
				html_dispstr(30,"&nbsp;",0);
				html_disp_nav_ent(70,dbspace,0,"C",dbspace);
				html_line(FALSE);
			}
		}
	}
	html_stop_tab();

	EXEC SQL FREE s_tabdbs;
	EXEC SQL FREE p_tabdbs;

}

/*
	Get the usage stats for the passed dbname/table
*/
void tabbusy(char *p_dbname, char *p_tabname)
{
	EXEC SQL BEGIN DECLARE SECTION;
		int isread;
		int iswrite;
		int isrwrite;
		int isdelete;
		int seqscans;
		char *dbname=p_dbname;
		char *tabname=p_tabname;
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "IN: tabbusy p_dbname:%s  p_tabname:%s\n",p_dbname,p_tabname);
	#endif

	EXEC SQL SELECT sum(sysptntab.pf_isread), sum(sysptntab.pf_iswrite),
		sum(sysptntab.pf_isrwrite), sum(sysptntab.pf_isdelete), 
		sum(sysptntab.pf_seqscans)
	INTO :isread, :iswrite, :isrwrite, :isdelete, :seqscans 
	FROM sysmaster:systabnames systabnames, sysmaster:sysptntab sysptntab
	WHERE systabnames.partnum = sysptntab.partnum
		AND tabname = :tabname
		AND dbsname = :dbname;
	checkit("SELECT tabbusy",FALSE);

	html_start_tab(5);
	html_line(TRUE);
	html_dispstr(20,"Read",1);
	html_dispstr(20,"Write",1);
	html_dispstr(20,"RWrite",1);
	html_dispstr(20,"Delete",1);
	html_dispstr(20,"SeqScans",1);
	html_line(FALSE);
	html_line(TRUE);
	html_dispnum(20,isread,0);
	html_dispnum(20,iswrite,0);
	html_dispnum(20,isrwrite,0);
	html_dispnum(20,isdelete,0);
	html_dispnum(20,seqscans,0);
	html_line(FALSE);
	html_stop_tab();
}

/*
	Get the elements for the passed entity and tabid 
*/
int entcntidx(char *p_idxname)
{
	EXEC SQL BEGIN DECLARE SECTION;
		int  part[16];
		char *idxname=p_idxname;
	EXEC SQL END DECLARE SECTION;
	short i=0;
	short numidx=0;

	#ifdef DEBUG
		fprintf(stdout, "IN: entcntidx p_idxname:%s\n",p_idxname);
	#endif

	EXEC SQL SELECT part1,part2,part3,part4,part5,part6,part7,part8,
		part9, part10,part11,part12,part13,part14,part15,part16
		INTO :part[0],:part[1],:part[2],:part[3],:part[4],:part[5], 
			:part[6],:part[7],:part[8],:part[9],:part[10],:part[11], 
			:part[12],:part[13],:part[14],:part[15]
		FROM sysindexes
		WHERE idxname = :idxname;
	checkit("SELECT entcntidx",FALSE);
	for(i=0;i<16;i++)
	{
		if(part[i]!=0)
			numidx++;
		else
			i=16;
	}
	return(numidx);
}

void enttrigsum(int p_tabid)
{
	EXEC SQL BEGIN DECLARE SECTION;
		int  tabid=p_tabid;
		char tabname[DBW_DB_SIZE+1];
		char event[DBW_DB_SIZE];
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "IN: enttrigsum p_tabid:%d\n",p_tabid);
	#endif

	EXEC SQL SELECT event, tabname 
		INTO :event, :tabname
		FROM systriggers, systables
		WHERE systriggers.trigid = :tabid
		AND systables.tabid = systriggers.tabid;

	if(!checkit("enttrigsum",TRUE))
	{
		trimname(tabname,DBW_DB_SIZE);
		switch (event[0])
		{
			case 'I':
				html_dispstr(30,"Insert",0);
				break;
			case 'U':
				html_dispstr(30,"Update",0);
				break;
			case 'D':
				html_dispstr(30,"Delete",0);
				break;
			default:
				html_dispstr(30,"Unknown",0);
				break;

		}
					
		html_disp_nav_ent(40,tabname,0,"t",tabname);                  
	}

	
}

void entfrag(char *p_entname, short enttype)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char   *entname=p_entname;
		char   strategy[2];
		int    evalpos;
		char   dbspace[DBW_DB_SIZE+1];
		loc_t  exprtext;
		int    npused;
		int    nrows;
		char   sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short ok=TRUE;
	short cnt=0;

	#ifdef DEBUG
		fprintf(stdout, "IN: entfrag p_entname:%s entype:%d\n",p_entname,enttype);
	#endif


	html_start_tab(1);
	html_dispstr(100,"Fragmentation",1);
	html_stop_tab();
	if(enttype)
		sprintf(sqlstr,"SELECT strategy, evalpos, dbspace, exprtext, npused, \
			nrows \
			FROM sysfragments \
			WHERE fragtype = 'I' \
			AND indexname = '%s'",entname);
	else
		sprintf(sqlstr,"SELECT strategy, evalpos, dbspace, exprtext, \
			sysfragments.npused, sysfragments.nrows \
			FROM sysfragments, systables \
			WHERE fragtype = 'T' \
			AND sysfragments.tabid = systables.tabid \
			AND tabname = '%s'",entname);

	
	EXEC SQL PREPARE s_entfrag FROM :sqlstr;
	checkit("PREPARE s_entfrag", TRUE);

	EXEC SQL DECLARE c_entfrag CURSOR FOR s_entfrag;
	checkit("DECLARE s_entfrag", TRUE);

	/*
		Do the BLOB stuff
	*/
	exprtext.loc_loctype=LOCMEMORY;
	exprtext.loc_bufsize=-1;
	exprtext.loc_oflags=0;
	exprtext.loc_mflags=0;
	
	EXEC SQL OPEN c_entfrag;
	if(!checkit("OPEN c_entfrag",FALSE))
	{
		html_start_tab(4);
		while(ok)
		{
			EXEC SQL FETCH c_entfrag INTO :strategy, :evalpos, :dbspace, :exprtext, :npused, :nrows;
			if(checkit("FETCH c_entfrag", FALSE))
				ok=!(ok);
			else
			{
				exprtext.loc_mflags=LOC_ALLOC;
				if(!cnt)
				{
					html_dispstr(35,"Strategy",1);
					switch(strategy[0])
					{
						case'E':
							html_dispstr(65,"Expression",0);
							break;
						case'I':
							html_dispstr(65,"Detached",0);
							break;
						case'R':
							html_dispstr(65,"Round Robin",0);
							break;
						case'T':
							html_dispstr(65,"Table Based",0);
							break;
					}
					html_line(FALSE);
					html_stop_tab();
					html_start_tab(4);
					html_line(TRUE);
					html_dispstr(15,"DBSpace",1);
					html_dispstr(65,"&nbsp;",1);
					if(enttype)
					{
						html_dispstr(10,"Leaves",1);
						html_dispstr(10,"Keys",1);
					}
					else
					{
						html_dispstr(10,"Alloc",1);
						html_dispstr(10,"Rows",1);
					}
					html_line(FALSE);
				}
				html_line(TRUE);
				numparams--;
				html_disp_nav(15,dbspace,0);
				numparams++;
				if((int)exprtext.loc_size)
					html_dispstr(65,exprtext.loc_buffer,0);
				else
					html_dispstr(65,"&nbsp;",0);
				html_dispnum(10,npused,0);
				html_dispnum(10,nrows,0);
				html_line(FALSE);
				cnt++;
			}
		}
		if(!cnt)
			html_dispstr(100,"Not Fragmented",4);
		html_stop_tab();
	}
	EXEC SQL FREE c_entfrag;                             
	EXEC SQL FREE p_entfrag;                             
}

