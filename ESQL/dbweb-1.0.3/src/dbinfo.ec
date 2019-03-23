EXEC SQL include sqltypes.h;
EXEC SQL include sqlhdr.h;
EXEC SQL include datetime.h;
EXEC SQL include sqlca.h;
EXEC SQL include "dbweb.eh";

#include "dbweb.h"
#include "coltype.h"
#include "sysinfo.h"
#include "strutil.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const char VER_DBINFO_EC_[] ="@(#)ESQL-Code dbinfo.ec 1.17@(#)";

void gettabxtd(char *p_tabname);

/* 
	High level database name retrieval function.
	Ignores the system databases.
	Provide links at a database level for all the major entity
	breakdowns for the database.
*/

void getdb()
{
	short cnt=0;
	int ok=TRUE;
	char     htmlline[100];
	EXEC SQL BEGIN DECLARE SECTION;
		char    dbname[DBW_DB_SIZE+1];
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "getdb\n");
	#endif

	html_conline(0);

    EXEC SQL DATABASE sysmaster;

	EXEC SQL DECLARE c_dbname CURSOR FOR 
		SELECT name
			FROM sysdatabases
			WHERE name NOT MATCHES "sys*"
			ORDER BY 1;

	EXEC SQL OPEN c_dbname;
	if (!checkit("OPEN c_dbname",FALSE))
	{
    	cnt=0;
		/*
			Ok 'cos the navigation relies on knowing where you 
			are heading make sure that the params structure as the 
			relevant elements added
		*/
		paramadd(DBW_PDBNAME);
		paramadd(DBW_PENTTYPE);
		numparams++;

		html_start_tab(6);
    	while(ok)
		{
			EXEC SQL FETCH c_dbname INTO :dbname;
			if (checkit("FETCH c_dbname",FALSE))
				ok=(!ok);
			else
			{
				trimname(dbname, DBW_DB_SIZE);
				sprintf(params[DBW_PDBNAME]->value,"%s",dbname);
				html_line(TRUE);
				sprintf(params[DBW_PENTTYPE]->value,"D");
				html_disp_nav(16,dbname,0);
				sprintf(params[DBW_PENTTYPE]->value,"T");
				html_disp_nav(16,"Tables",0);
				sprintf(params[DBW_PENTTYPE]->value,"I");
				html_disp_nav(16,"Indexes",0);
				sprintf(params[DBW_PENTTYPE]->value,"V");
				html_disp_nav(16,"Views",0);
				sprintf(params[DBW_PENTTYPE]->value,"G");
				html_disp_nav(16,"Triggers",0);
				sprintf(params[DBW_PENTTYPE]->value,"P");
				html_disp_nav(16,"Procedures",0);
				html_line(FALSE);
				html_tabline();
				cnt++;
			}
		}
		EXEC SQL FREE c_dbname;
    	EXEC SQL CLOSE database;
		html_stop_tab();
		html_separator();
		html_start_tab(1);
		sprintf(htmlline,"Number of Databases: %d",cnt);
		html_dispstr(100,htmlline,1);
		html_stop_tab();
	}
}

short gettabcols()
{
	EXEC SQL BEGIN DECLARE SECTION;
    	char    tabname[DBW_DB_SIZE+1]; 
    	char    colname[DBW_DB_SIZE+1]; 
    	char    name[DBW_DB_SIZE+1]; 
    	char    sbspace[DBW_DB_SIZE+1]; 
    	int     coltype;
    	int     collength;
    	int     colno;
		char    sqlstr[DBW_SQLSTR];
		int	    extended_id;
	EXEC SQL END DECLARE SECTION;

	short    cnt=0;
	short    exitstat=TRUE;
	int      ok=TRUE;
	char     htmlline[100];
	char     nullstat[2];
	col_data_t	*col_data;
	col_info_t	*col_info;

	#ifdef DEBUG
		fprintf(stdout, "IN: gettabcols\n");
	#endif

	col_data=new_col_data();
	col_info=new_col_info();

	strcpy(tabname,params[DBW_PENTNAME]->value);

	/*
		Look for the extension tables for named columns types, 
		if we find it then assume it's a V9 engine.  Can't use
		the Version element in systables 'cos it can reflect the
		engine version when the database was created and not the
		current version
	*/

	if	( table_exists("sysxtdtypes") )
	{
		if	( strcmp(params[DBW_PENTTYPE]->value,"s") )
		{
			sprintf(sqlstr, "SELECT syscolumns.colname, syscolumns.colno, \
				syscolumns.coltype, syscolumns.collength, \
					syscolumns.extended_id, sysxtdtypes.name, \
					syscolattribs.sbspace \
				FROM systables, syscolumns, OUTER(sysxtdtypes), \
					OUTER(syscolattribs) \
				WHERE systables.tabname = '%s' \
				AND systables.tabid = syscolumns.tabid \
				AND syscolumns.extended_id =  sysxtdtypes.extended_id \
				AND syscolattribs.colno = syscolumns.colno \
				AND syscolattribs.tabid = systables.tabid \
				ORDER BY syscolumns.colno;", tabname);
		}
		else
		{
			sprintf(sqlstr, "SELECT syscolumns.colname, syscolumns.colno, \
				syscolumns.coltype, syscolumns.collength, \
					syscolumns.extended_id, sysxtdtypes.name, \
					syscolattribs.sbspace \
				FROM systables, syscolumns, sysindexes, OUTER(sysxtdtypes), \
					OUTER(syscolattribs) \
				WHERE systables.tabname = '%s' \
				AND systables.tabid = syscolumns.tabid \
				AND syscolumns.extended_id =  sysxtdtypes.extended_id \
				AND systables.tabid = sysindexes.tabid \
				AND syscolattribs.colno = syscolumns.colno \
				AND syscolattribs.tabid = systables.tabid \
				ORDER BY syscolumns.colno;", tabname);
		}
	}
	else
	{
		if	( strcmp(params[DBW_PENTTYPE]->value,"s") )
		{
			sprintf(sqlstr,"SELECT colname, colno, coltype, \
				collength, 0, 0,'-'  FROM systables, syscolumns \
				WHERE tabname = '%s'  \
				AND systables.tabid = syscolumns.tabid \
				ORDER BY 2", tabname);
		}
		else
		{
			sprintf(sqlstr,"SELECT colname, colno, coltype, \
				collength, 0, 0, '-' FROM systables, syscolumns, sysindexes \
				WHERE idxname = '%s'  \
				AND systables.tabid = syscolumns.tabid \
				AND systables.tabid = sysindexes.tabid \
				ORDER BY 2", tabname);
		}
	}

	EXEC SQL PREPARE s_tabdata FROM :sqlstr;
	checkit("PREPARE s_tabdata", TRUE);

	EXEC SQL DECLARE c_tabdata CURSOR FOR s_tabdata;
	checkit("DECLARE s_tabdata", TRUE);

	EXEC SQL OPEN c_tabdata;
	if (!checkit("OPEN c_dbdata",FALSE))
	{
		gettabxtd(tabname);
		html_start_tab(5);
		html_line(TRUE);
		html_dispstr(10,"No",1);
		html_dispstr(30,"Name",1);
		html_dispstr(40,"Description",1);
		html_dispstr(5,"Null",1);
		html_dispstr(15,"Location",1);
		html_line(FALSE);
		html_tabline();
    	cnt=0;
    	while(ok)
		{
			EXEC SQL FETCH c_tabdata INTO :colname, :colno, :coltype, :collength, :extended_id, :name, :sbspace;
			if (checkit("FETCH c_tabdata",FALSE))
				ok=(!ok);
			else
			{
				trimname(colname, DBW_DB_SIZE);
				trimname(name, DBW_DB_SIZE);	
				trimname(sbspace, DBW_DB_SIZE);
				/*
					Bit of fudge so we can use the Oninit standard
					column conversion code
				*/
				strcpy(col_data->colname, colname);
				col_data->coltype=coltype;	
				col_data->collength=collength;	
				col_data->extended_id=extended_id;	
				strcpy(col_data->xtd_name, name);	

				if(get_col_info(col_data, col_info)==0)
				{
					if	( col_info->allow_nulls )
						strcpy(nullstat,"N");
					else
						strcpy(nullstat,"Y");

					html_line(TRUE);
					html_dispnum(10,colno,0);
					html_dispstr(30,col_data->colname,0);
					html_dispstr(40,col_info->datatype,0);
					html_dispstr(5,nullstat,0);

					if(strcmp(sbspace,"-"))
						if(strlen(sbspace))
							html_disp_nav_ent(15,sbspace,0,(char *)DBW_DBS,sbspace);
						else
							html_dispstr(15," ",0);
					else
						html_dispstr(15,"Not Applicable",0);
					html_line(FALSE);
				}
				html_tabline();
				cnt++;
			}
		}
		html_stop_tab();
		html_separator();
		/*
			Get the column permissions
		*/
		colperms(tabname);
		html_separator();

		EXEC SQL CLOSE c_tabdata;
		html_start_tab(1);
		sprintf(htmlline,"Number of Columns: %d",cnt);
		html_dispstr(100,htmlline,1);
		html_tabline();
		html_stop_tab();
	}
	EXEC SQL FREE p_tabdata;
	EXEC SQL FREE c_tabdata;
	#ifdef DEBUG
		fprintf(stdout, "OUT: gettabcols exitstat:%d\n",exitstat);
	#endif
	return(exitstat);
}

short gettabidx(short option)
{
	EXEC SQL BEGIN DECLARE SECTION;
    	char    entname[DBW_DB_SIZE+1]; 
    	char    idxname[DBW_DB_SIZE+1]; 
    	char    idxtype[2];
		char    clustered[2];
		char    sqlstr[DBW_SQLSTR];
    	int     tabid;
	EXEC SQL END DECLARE SECTION;
	short    cnt=0;
	short    exitstat=TRUE;
	int      ok=TRUE;
	char     htmlline[100];

	#ifdef DEBUG
		fprintf(stdout, "gettabidx\n");
	#endif

	strcpy(entname,params[DBW_PENTNAME]->value);

	if(option)
		sprintf(sqlstr,"SELECT idxname, idxtype, sysindexes.tabid, clustered \
				FROM systables, sysindexes \
				WHERE tabname = ? \
					AND idxname[1] != ' ' \
					AND systables.tabid = sysindexes.tabid \
				ORDER BY 1");
	else
		sprintf(sqlstr,"SELECT idxname, idxtype, tabid, clustered \
				FROM sysindexes \
				WHERE idxname = ? ORDER BY 1");

	EXEC SQL PREPARE s_idxdata FROM :sqlstr;
	checkit("PREPARE s_idxdata", TRUE);

	EXEC SQL DECLARE c_idxdata CURSOR FOR s_idxdata;
	checkit("DECLARE s_idxdata", TRUE);

	EXEC SQL OPEN c_idxdata USING :entname;
	if (!checkit("OPEN c_dbdata",FALSE))
	{
    	cnt=0;
    	while(ok)
		{

			EXEC SQL FETCH c_idxdata INTO :idxname, :idxtype, :tabid, 
				:clustered;
			if (checkit("FETCH c_idxdata",FALSE))
				ok=(!ok);
			else
			{
				trimname(idxname, DBW_DB_SIZE);
				html_start_tab(3);
				html_line(TRUE);
				html_dispstr(40,"Index name",1);
				html_dispstr(30,"Index Type",5);
				html_dispstr(30,"Cluster",5);
				html_line(FALSE);
				html_tabline();
				html_line(TRUE);
				html_dispstr(60,idxname,0);
				if(strcmp(idxtype,"D"))
					html_dispstr(20,"Unique",4);
				else
					html_dispstr(20,"Duplicates",4);
				if(strcmp(idxtype,"C"))
					html_dispstr(20,"-",4);
				else
					html_dispstr(20,"Clustered",4);
				html_dispstr(20,clustered,4);
				html_line(FALSE);
				html_tabline();
				html_line(TRUE);
				html_dispstr(60," ",0);
				html_dispstr(40,"Columns",1);
				html_line(FALSE);
				getidxline(tabid,idxname,1);
				html_tabline();
				cnt++;
				html_stop_tab();
				html_separator();
				entfrag(idxname,1);
				html_separator();
			}
		}
		html_start_tab(1);
		EXEC SQL CLOSE c_idxdata;
		sprintf(htmlline,"Number of Indexes: %d",cnt);
		html_dispstr(100,htmlline,1);
		html_stop_tab();
	}
	EXEC SQL FREE c_idxdata;
	return(exitstat);
}

short gettabconst()
{
	EXEC SQL BEGIN DECLARE SECTION;
    	char    tabname[DBW_DB_SIZE+1]; 
    	char    idxname[DBW_DB_SIZE+1]; 
    	char    constrname[DBW_DB_SIZE+1]; 
    	char    constrtype[2];
    	int     tabid;
		char    sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short    cnt=0;
	short    exitstat=TRUE;
	int      ok=TRUE;
	char     htmlline[100];

	#ifdef DEBUG
		fprintf(stdout, "gettabconst\n");
	#endif

	strcpy(tabname,params[DBW_PENTNAME]->value);

	sprintf(sqlstr, "SELECT idxname, constrname, constrtype, sysconstraints.tabid FROM systables, sysconstraints WHERE tabname = ? AND systables.tabid = sysconstraints.tabid AND constrtype = ?;");

	EXEC SQL PREPARE s_constrdata FROM :sqlstr;
	checkit("PREPARE s_constrdata", TRUE);

	EXEC SQL DECLARE c_constrdata CURSOR FOR s_constrdata;
	checkit("DECLARE s_constrdata", TRUE);

	strcpy(constrtype,"N");
	EXEC SQL OPEN c_constrdata USING :tabname, :constrtype;
	if (!checkit("OPEN c_dbdata",FALSE))
	{
    	cnt=0;
    	while(ok)
		{
			EXEC SQL FETCH c_constrdata INTO :idxname, :constrname, 
				:constrtype, :tabid;
			if (checkit("FETCH c_idxdata",FALSE))
				ok=(!ok);
			else
			{
				if(!cnt)
				{
					html_start_tab(3);
					html_line(TRUE);
					html_dispstr(40,"Not Null",1);
					html_dispstr(20,"Col Name",1);
					html_dispstr(40,"Col Type",1);
					html_line(FALSE);
					html_tabline();
				}
				trimname(constrname, DBW_DB_SIZE);
				html_line(TRUE);
				html_dispstr(40,constrname,0);
				getconstrcol(constrname);
				html_line(FALSE);
				html_tabline();
				cnt++;
			}
		}
		if(cnt)
		{
			html_stop_tab();
			html_separator();
		}
	}
	EXEC SQL CLOSE c_iconstrata;

	ok=TRUE;
	strcpy(constrtype,"C");
	EXEC SQL OPEN c_constrdata USING :tabname, :constrtype;
	if (!checkit("OPEN c_dbdata",FALSE))
	{
		cnt=0;
    	while(ok)
		{
			EXEC SQL FETCH c_constrdata INTO :idxname, :constrname;
			if(checkit("FETCH c_idxdata",FALSE))
				ok=(!ok);
			else
			{
				if(!cnt)
				{
					html_start_tab(3);
					html_line(TRUE);
					html_dispstr(40,"Check Constraint",1);
					html_dispstr(20,"Col Name",1);
					html_dispstr(40,"Check",1);
					html_line(FALSE);
					html_tabline();
				}
				trimname(constrname, DBW_DB_SIZE);
				html_line(TRUE);
				html_dispstr(40,constrname,0);
				getconstrchk(constrname);
				html_line(FALSE);
				html_tabline();
				cnt++;
			}
		}
		if(cnt)
		{
			html_stop_tab();
			html_separator();
		}
	}
	EXEC SQL CLOSE c_constrdata;

	ok=TRUE;
	strcpy(constrtype,"P");
	EXEC SQL OPEN c_constrdata USING :tabname, :constrtype;
	if (!checkit("OPEN c_dbdata",FALSE))
	{
		cnt=0;
    	while(ok)
		{
			EXEC SQL FETCH c_constrdata INTO :idxname, :constrname;
			if (checkit("FETCH c_idxdata",FALSE))
				ok=(!ok);
			else
			{
				if(!cnt)
				{
					html_start_tab(3);
					html_line(TRUE);
					html_dispstr(40,"Primary Key Constraint",1);
					html_dispstr(20,"Col Name",1);
					html_dispstr(40,"Col Type",1);
					html_line(FALSE);
					html_tabline();
				}
				trimname(constrname, DBW_DB_SIZE);
				html_line(TRUE);
				html_dispstr(40,constrname,0);
				getidxline(tabid,idxname,0);
				html_line(FALSE);
				html_tabline();
				cnt++;
			}
		}
		if(cnt)
		{
			html_stop_tab();
			html_separator();
		}
	}
	EXEC SQL CLOSE c_constrdata;
			
	ok=TRUE;
	strcpy(constrtype,"R");
	EXEC SQL OPEN c_constrdata USING :tabname, :constrtype;
	if (!checkit("OPEN c_dbdata",FALSE))
	{
		cnt=0;
    	while(ok)
		{
			EXEC SQL FETCH c_constrdata INTO :idxname, :constrname;
			if (checkit("FETCH c_idxdata",FALSE))
				ok=(!ok);
			else
			{
				if(!cnt)
				{
					html_start_tab(3);
					html_line(TRUE);
					html_dispstr(40,"Referential Constraint",1);
					html_dispstr(20,"Col Name",1);
					html_dispstr(40,"Col Type",1);
					html_line(FALSE);
					html_tabline();
				}
				trimname(constrname, DBW_DB_SIZE);
				html_line(TRUE);
				html_dispstr(40,constrname,0);
				getconstrref(constrname);
				html_line(FALSE);
				html_tabline();
				cnt++;
			}
		}
		if(cnt)
		{
			html_stop_tab();
			html_separator();
		}
	}
	EXEC SQL CLOSE c_constrdata;
			
	ok=TRUE;
	strcpy(constrtype,"U");
	EXEC SQL OPEN c_constrdata USING :tabname, :constrtype;
	if (!checkit("OPEN c_dbdata",FALSE))
	{
		cnt=0;
    	while(ok)
		{
			EXEC SQL FETCH c_constrdata INTO :idxname, :constrname;
			if (checkit("FETCH c_idxdata",FALSE))
				ok=(!ok);
			else
			{
				if(!cnt)
				{
					html_start_tab(3);
					html_line(TRUE);
					html_dispstr(40,"Unique Constraint",1);
					html_dispstr(20,"Col Name",1);
					html_dispstr(40,"Col Type",1);
					html_line(FALSE);
					html_tabline();
				}
				trimname(constrname, DBW_DB_SIZE);
				html_line(TRUE);
				html_dispstr(40,constrname,0);
				getidxline(tabid,idxname,0);
				html_line(FALSE);
				html_tabline();
				cnt++;
			}
		}
		if(cnt)
		{
			html_stop_tab();
			html_separator();
		}
	}
	EXEC SQL CLOSE c_constrdata;
	html_start_tab(1);
	html_tabline();
	sprintf(htmlline,"Number of Constraints: %d",cnt);
	html_dispstr(100,htmlline,1);
	html_tabline();
	html_stop_tab();

	EXEC SQL FREE c_constrdata;
	EXEC SQL FREE p_constrdata;
	return(exitstat);
}

void getdbent()
{
	short    cnt=0;
	int      ok=TRUE;
	char     enttype[DBW_SERV_SIZE+1];
	EXEC SQL BEGIN DECLARE SECTION;
    	char    tabname[DBW_DB_SIZE+1];
    	char    entname[DBW_DB_SIZE+1];
		int     entid;
		char    sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "getdbent\n");
	#endif

	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_TAB))
		strcpy(sqlstr,"SELECT tabid, tabname, tabname FROM systables \
			WHERE tabid > 99 AND tabtype = 'T' ORDER BY 2;");
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_IDX))
		strcpy(sqlstr,"SELECT a.tabid, a.tabname, b.idxname FROM \
			systables a, sysindexes b WHERE a.tabid = b.tabid \
			and idxname[1] != ' ' \
			AND a.tabid > 99 ORDER BY 3;");
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_VIEW))
		strcpy(sqlstr,"SELECT tabid, tabname, tabname FROM systables \
			WHERE tabid > 99 AND tabtype = 'V' ORDER BY 2;");
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_TRIG))
		strcpy(sqlstr,"SELECT trigid, trigname, trigname FROM systriggers \
			ORDER BY 2;");
	if(!strcmp(params[DBW_PENTTYPE]->value,DBW_PROC))
		strcpy(sqlstr,"SELECT DISTINCT 0, procname,procname FROM sysprocedures \
			WHERE mode != 'P' ORDER BY 2;");

	EXEC SQL PREPARE s_entname FROM :sqlstr;
	checkit("PREPARE s_entname", TRUE);

	EXEC SQL DECLARE c_entname CURSOR FOR s_entname;
	checkit("DECLARE c_entname", TRUE);

	EXEC SQL OPEN c_entname;
	if (!checkit("OPEN c_entame", FALSE))
	{	
		/* Take a copy of the current enttype */
		strcpy(enttype,params[DBW_PENTTYPE]->value);
		paramadd(DBW_PENTNAME);
		html_ent_title();
		html_start_tab(4);
    	cnt=0;
    	while(ok)
		{
			EXEC SQL FETCH c_entname INTO :entid, :tabname, :entname;
			if (checkit("FETCH c_entname",FALSE))
				ok=(!ok);
			else
			{
				trimname(entname, DBW_DB_SIZE);
				strcpy(params[DBW_PENTNAME]->value,entname);
				html_line(TRUE);
				html_entdisp(enttype,entid,entname);
				html_line(FALSE);
				html_tabline();
				cnt++;
			}
		}
		if(!cnt)
			html_dispstr(100,"Nothing Found",8);
		EXEC SQL FREE c_entname;
		EXEC SQL FREE p_entname;
		html_stop_tab();
		html_separator();
		html_ent_sum(enttype,cnt);
	}
}

short gettabsum()
{
	EXEC SQL BEGIN DECLARE SECTION;
    	char    tabname[DBW_DB_SIZE+1]; 
    	char    dbname[DBW_DB_SIZE+1]; 
		int     ti_nextns; 
		int     ti_nptotal; 
		int     ti_npused; 
		int     ti_npdata; 
		int     ti_nrows; 
		int     ti_rowsize;
		char    locklevel[2];
		int     fextsize;
		int     nextsize;
	EXEC SQL END DECLARE SECTION;
	short exitstat=TRUE;

	#ifdef DEBUG
		fprintf(stdout, "gettabsum\n");
	#endif

	strcpy(tabname,params[DBW_PENTNAME]->value);
	strcpy(dbname,params[DBW_PDBNAME]->value);

	EXEC SQL SELECT locklevel, nextsize, fextsize
		INTO :locklevel, :nextsize, :fextsize
		FROM systables
		WHERE tabname = :tabname;

	EXEC SQL SELECT sum(ti_nextns), sum(ti_nptotal), sum(ti_npused), 
			sum(ti_npdata), sum(ti_nrows), sum(ti_rowsize)
		INTO :ti_nextns, :ti_nptotal, :ti_npused, :ti_npdata, 
			:ti_nrows, :ti_rowsize
		FROM sysmaster:systabnames, sysmaster:systabinfo
		WHERE partnum = ti_partnum
			AND dbsname = :dbname
			AND tabname = :tabname;

	if(!checkit("FETCH c_tabdata",FALSE))
	{
		trimname(tabname, DBW_DB_SIZE);
		/*
			Display the basic table usage
		*/
		html_start_tab(3);
		html_line(TRUE);
		html_dispstr(34,"Lock Mode",5);
		html_dispstr(33,"Initial Extent",5);
		html_dispstr(33,"Next Extent",5);
		html_line(FALSE);
		html_line(TRUE);
		switch(locklevel[0])
		{
			case 'T':
				html_dispstr(34,"Table",4);
				break;
			case 'R':
				html_dispstr(34,"Row",4);
				break;
			case 'B':
			case 'P':
				html_dispstr(34,"Page",4);
				break;
		}
		html_dispnum(33,fextsize,4);
		html_dispnum(33,nextsize,4);
		html_line(FALSE);
		html_stop_tab();
		html_start_tab(6);
		html_line(TRUE);
		html_dispstr(10,"Extents",5);
		html_dispstr(17,"Pages",5);
		html_dispstr(17,"Used",5);
		html_dispstr(17,"Data",5);
		html_dispstr(17,"Rows",5);
		html_dispstr(17,"Size",5);
		html_line(FALSE);
		html_line(TRUE);
		html_dispnum(10,ti_nextns,4);
		html_dispnum(17,ti_nptotal,4);
		html_dispnum(17,ti_npused,4);
		html_dispnum(17,ti_npdata,4);
		html_dispnum(17,ti_nrows,4);
		html_dispnum(17,ti_rowsize,4);
		html_line(FALSE);
		html_stop_tab();
		html_separator();
		/*
			Display the table stats
		*/
		tabbusy(dbname,tabname);
		html_separator();
		/*
			Display the table permission
		*/
		tabperms(tabname);
		html_separator();
		/*
			Display the fragment stuff
		*/
		entfrag(tabname,0);
		html_separator();
		/*
			Display the dbspace stuff
		*/
		tabdbs(dbname,tabname);
		html_separator();
		/*
			Display the Chunk stuff 
		*/
		getentchunks(tabname,1);
	}
	return(exitstat);
}

void getconst()
{
	short    cnt=0;
	int      ok=TRUE;
	char     htmlline[100];
	char     coldesc[100];
	char     nullstat[2];
	EXEC SQL BEGIN DECLARE SECTION;
    	char    tabname[DBW_DB_SIZE+1]; 
    	char    colname[DBW_DB_SIZE+1]; 
    	int     coltype;
    	int     collength;
    	int     colno;
    	int     tabid;
		char    sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "gettabcols\n");
	#endif

	strcpy(tabname,params[DBW_PENTNAME]->value);

	sprintf(sqlstr,"SELECT syscolumns.tabid, colno, colname, coltype, \
		collength FROM systables, syscolumns \
		WHERE tabname = '%s'  \
		AND systables.tabid = syscolumns.tabid \
		ORDER BY 2", tabname);

	EXEC SQL PREPARE s_constdata FROM :sqlstr;
	checkit("PREPARE s_constdata", TRUE);

	EXEC SQL DECLARE c_constdata CURSOR FOR s_constdata;
	checkit("DECLARE s_constdata", TRUE);

	EXEC SQL OPEN c_constdata;
	if (!checkit("OPEN c_dbdata",FALSE))
	{
		html_start_tab(4);
		html_line(TRUE);
		html_dispstr(10,"No",1);
		html_dispstr(30,"Name",1);
		html_dispstr(40,"Description",1);
		html_dispstr(20,"Null",1);
		html_line(FALSE);
		html_tabline();
    	cnt=0;
    	while(ok)
		{
			EXEC SQL FETCH c_constdata INTO :tabid, :colno, :colname, :coltype, 
				:collength;
			if (checkit("FETCH c_constdata",FALSE))
				ok=(!ok);
			else
			{
				xyzzy(tabid, colno, colname, coldesc, nullstat);

				html_line(TRUE);
				html_dispnum(10,colno,0);
				html_dispstr(30,colname,0);
				html_dispstr(30,coldesc,0);
				html_dispstr(30,nullstat,0);
				html_line(FALSE);
				html_tabline();
				cnt++;
			}

		}
		EXEC SQL CLOSE c_constdata;
		sprintf(htmlline,"Number of Columns: %d",cnt);
		html_dispstr(100,htmlline,1);
		html_tabline();
	}
	EXEC SQL FREE c_constdata;
	EXEC SQL FREE p_constdata;
}

/*
	Get the database sumamry information
*/
void getdbsum()
{
	int      ok=TRUE;
	EXEC SQL BEGIN DECLARE SECTION;
    	char    dbsname[DBW_DB_SIZE+1]; 
    	char    dbname[DBW_DB_SIZE+1]; 
		date    created;
		int     flags;
		int     dbsize;
		short   pgsize;
    	char    owner[9]; 
		char    sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	char logstr[32];
	char datestr[32];

	#ifdef DEBUG
		fprintf(stdout, "getdbsum\n");
	#endif

	strcpy(dbname,params[DBW_PDBNAME]->value);
	paramadd(DBW_PENTNAME);

	/* 
		Get the pagesize for the current instance - remember 
		it might be somewhere else so it can be hard coded per install
	*/
	EXEC SQL SELECT sh_pagesize INTO :pgsize FROM sysmaster:sysshmvals;
	checkit("Pagesize", TRUE);

	/*
		Get a the total space allocated to the database, and convert it
		into K
	*/
	EXEC SQL SELECT sum(size) 
		INTO :dbsize 
		FROM sysmaster:sysextents 
		WHERE dbsname = :dbname
		AND tabname != "TBLspace";
	checkit("DBsize", TRUE);
	dbsize=dbsize/1024*pgsize;

	/*
		Ok lets get the database summary information 
	*/
	sprintf(sqlstr,"SELECT sysdatabases.owner, created, sysdatabases.flags,  \
		sysdbspaces.name \
		FROM  sysmaster:sysdbspaces sysdbspaces, \
		sysmaster:sysdatabases sysdatabases \
		WHERE dbsnum = TRUNC(partnum / 1048576) \
		AND sysdatabases.name = '%s';", dbname);

	EXEC SQL PREPARE s_dbsum FROM :sqlstr;
	checkit("PREPARE s_dbsum", TRUE);

	EXEC SQL DECLARE c_dbsum CURSOR FOR s_dbsum;
	checkit("DECLARE s_dbsum", TRUE);

	EXEC SQL OPEN c_dbsum;
	if (!checkit("OPEN c_dbsum",FALSE))
	{
		html_start_tab(2);
    	while(ok)
		{
			EXEC SQL FETCH c_dbsum INTO :owner, :created, :flags, :dbsname;
			if (checkit("FETCH c_dbsum",FALSE))
				ok=(!ok);
			else
			{
				datestr[0]='\0';
				logstr[0]='\0';
				html_line(TRUE);
				html_dispstr(50,"Owner",1);
				html_dispstr(50,owner,0);
				html_line(FALSE);
				html_line(TRUE);
				html_dispstr(50,"Created in ",1);
				sprintf(params[DBW_PENTTYPE]->value,"C");
				sprintf(params[DBW_PENTNAME]->value,"%s",dbsname);
				html_disp_nav(50,dbsname,0);
				html_line(FALSE);
				html_line(TRUE);
				rfmtdate(created,"dd-mm-yyyy",datestr);
				html_dispstr(50,"Created",1);
				html_dispstr(50,datestr,0);
				html_line(FALSE);
				html_line(TRUE);
				html_dispstr(50,"Logging",1);
				logmode(flags,logstr);
				html_dispstr(50,logstr,0);
				html_line(FALSE);
				html_line(TRUE);
				html_dispstr(50,"Allocated [k]",1);
				html_dispnum(50,dbsize,0);
				html_line(FALSE);
	
			}
		}
		EXEC SQL CLOSE c_dbsum;
		html_stop_tab();
		html_separator();
		dbssum(dbname);
		html_separator();
		dbperms();
	}
	EXEC SQL FREE c_dbsum;
	EXEC SQL FREE p_dbsum;
}

/*
	Get the view details
*/
short getview()
{
	EXEC SQL BEGIN DECLARE SECTION;
    	char    tabname[DBW_DB_SIZE+1]; 
    	char    data[DBW_VIEWSIZE+1]; 
		int     seqno;
		char    sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short    exitstat=TRUE;
	short    cnt=0;
	int      ok=TRUE;
	char     *fulltext='\0';
	int      datasize=DBW_BUFFSIZE;

	#ifdef DEBUG
		fprintf(stdout, "getviews\n");
	#endif


	strcpy(tabname,params[DBW_PENTNAME]->value);

	fulltext=(char *)realloc(fulltext,DBW_BUFFSIZE);
	fulltext[0]='\0';

	sprintf(sqlstr,"SELECT seqno, viewtext FROM sysviews , systables \
		WHERE sysviews.tabid = systables.tabid \
			AND tabname = '%s' \
			ORDER BY seqno", tabname);

	EXEC SQL PREPARE s_viewdata FROM :sqlstr;
	checkit("PREPARE s_viewdata", TRUE);

	EXEC SQL DECLARE c_viewdata CURSOR FOR s_viewdata;
	checkit("DECLARE s_viewdata", TRUE);

	EXEC SQL OPEN c_viewdata;
	if (!checkit("OPEN c_viewdata",FALSE))
	{
		html_start_tab(1);
		html_dispstr(100,tabname,1);
		html_tabline();
    	cnt=0;
    	while(ok)
		{
			EXEC SQL FETCH c_viewdata INTO :seqno, :data;
			if (checkit("FETCH c_viewdata",FALSE))
				ok=(!ok);
			else
			{
				if((int)(strlen(fulltext)+strlen(data))>=(int)datasize)  
				{
					datasize+=DBW_BUFFSIZE;
					fulltext=(char *)realloc(fulltext,datasize); 
				}
				strcat(fulltext,data);
			 }
		}
		/* stripowner(fulltext,fulltext); */
		format_view(fulltext);
		html_stop_tab();
		EXEC SQL CLOSE c_viewdata;
		html_separator();
	}
	/*
		Display the table permission
	*/
	tabperms(tabname);
	EXEC SQL FREE c_viewdata;
	EXEC SQL FREE p_viewdata;
	free(fulltext);
	return(exitstat);
}

/*
	Get the trigger details 
*/
short gettrigger()
{
	EXEC SQL BEGIN DECLARE SECTION;
    	char    trigname[DBW_DB_SIZE+1]; 
    	char    datakey[2]; 
    	char    data[DBW_TRIGSIZE+1]; 
		int     seqno;
		char    sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short    exitstat=TRUE;
	short    cnt=0;
	int      ok=TRUE;
	char     *fulltext='\0';
	int      datasize=DBW_BUFFSIZE;

	#ifdef DEBUG
		fprintf(stdout, "gettrigger\n");
	#endif

	strcpy(trigname,params[DBW_PENTNAME]->value);
	
	fulltext=(char *)realloc(fulltext,DBW_BUFFSIZE);
	fulltext[0]='\0';

	sprintf(sqlstr,"SELECT seqno, datakey, data FROM systriggers, systrigbody \
		WHERE systriggers.trigid = systrigbody.trigid \
			AND trigname = '%s' \
			AND (datakey = 'D' OR datakey = 'A') \
		 ORDER BY seqno, datakey DESC", trigname);

	EXEC SQL PREPARE s_trigdata FROM :sqlstr;
	checkit("PREPARE s_trigdata", TRUE);

	EXEC SQL DECLARE c_trigdata CURSOR FOR s_trigdata;
	checkit("DECLARE s_trigdata", TRUE);

	EXEC SQL OPEN c_trigdata;
	if (!checkit("OPEN c_trigdata",FALSE))
	{
		html_start_tab(1);
		html_dispstr(100,trigname,1);
		html_tabline();
    	cnt=0;
    	while(ok)
		{
			EXEC SQL FETCH c_trigdata INTO :seqno, :datakey, :data;
			if (checkit("FETCH c_trigdata",FALSE))
				ok=(!ok);
			else
			{
				if((int)(strlen(fulltext)+strlen(data))>=(int)datasize)  
				{
					datasize+=DBW_BUFFSIZE;
					fulltext=(char *)realloc(fulltext,datasize); 
				}
				strcat(fulltext,data);
			}
		}
		/* stripowner(fulltext,fulltext); */
		format_trigger(fulltext);
		EXEC SQL CLOSE c_trigdata;
		html_tabline();
		html_stop_tab();
	}
	EXEC SQL FREE c_trigdata;
	EXEC SQL FREE p_trigdata;
	free(fulltext);
	return(exitstat);
}

/*
	Get the procedure details 
*/
short getprocedure()
{
	EXEC SQL BEGIN DECLARE SECTION;
    	char    procname[DBW_DB_SIZE+1]; 
    	char    data[DBW_PROCSIZE+1]; 
		int     seqno;
		int     procid;
		char    sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;
	short    exitstat=TRUE;
	int      ok=TRUE;
	int      inner=TRUE;
	char     *fulltext='\0';
	int      datasize=DBW_BUFFSIZE;

	#ifdef DEBUG
		fprintf(stdout, "IN: getprocedure\n");
	#endif

	strcpy(procname,params[DBW_PENTNAME]->value);

	fulltext=(char *)realloc(fulltext,DBW_BUFFSIZE);
	fulltext[0]='\0';

	/*
		Get the Procid for processing, we can't rely on the name
		cos of the overloading 
	*/
	EXEC SQL DECLARE c_procid CURSOR FOR 
		SELECT procid
		FROM sysprocedures 
		WHERE procname = :procname;

	/*
		Include the procid to ensure it works correctly on the
		engines that allow procedure parameter overloading
	*/
	sprintf(sqlstr,"SELECT seqno, data \
		FROM sysprocbody \
		WHERE sysprocbody.procid = ? \
		AND datakey = 'T' \
		ORDER BY seqno");

	EXEC SQL PREPARE s_procdata FROM :sqlstr;
	checkit("PREPARE s_procdata", TRUE);

	EXEC SQL DECLARE c_procdata CURSOR FOR s_procdata;
	checkit("DECLARE s_procdata", TRUE);

	EXEC SQL OPEN c_procid;
	if (!checkit("OPEN c_procid",FALSE))
	{
    	while(ok)
		{
			EXEC SQL FETCH c_procid INTO :procid;
			if (checkit("FETCH c_procdata",FALSE))
				ok=(!ok);
			else
			{
				inner=TRUE;
				EXEC SQL OPEN c_procdata USING :procid;
				if (!checkit("OPEN c_procdata",FALSE))
				{
					memset(fulltext,'\0',sizeof(fulltext));
    				while(inner)
					{
						EXEC SQL FETCH c_procdata INTO :seqno, :data;
						if (checkit("FETCH c_procdata",FALSE))
							inner=(!inner);
						else
						{
						/*
						nametrim(data,DBW_PROCSIZE); 
						*/
							if((int)(strlen(fulltext)+strlen(data))>=(int)datasize)  
							{
								datasize+=DBW_BUFFSIZE;
								fulltext=(char *)realloc(fulltext,datasize); 
							}
							strcat(fulltext,data);
						}
					}
					html_start_tab(1);
					html_dispstr(100,procname,1);
					html_tabline();
					html_stop_tab();
					format_procedures(fulltext);
					html_separator();
					html_start_tab(1);	/* ??? */
					procperms(procid);
					html_stop_tab();
					html_separator();
					html_close();
					EXEC SQL CLOSE c_procdata;
				}
			}
		}
	}
	EXEC SQL CLOSE c_procdata;
	EXEC SQL FREE c_procdata;
	EXEC SQL FREE c_procdata;
	EXEC SQL FREE p_procdata;
	free(fulltext);
	#ifdef DEBUG
		fprintf(stdout, "OUT: getprocedure\n");
	#endif
	return(exitstat);
}

void gettabxtd(char *p_tabname)
{
	char	super_table[129];
	char	of_rowtype[129];

	if	( get_oftype(p_tabname, of_rowtype) )
	{
		html_start_tab(2);
		html_dispstr(25,"Named table of type",0);
		html_dispstr(75,of_rowtype,1);
		html_stop_tab();
	}

	if	( get_supertable(p_tabname, super_table) )
	{
		html_start_tab(2);
		html_dispstr(25,"Sub-Table of", 0);
		html_dispstr(75,super_table,1);
		html_stop_tab();
	}
}
