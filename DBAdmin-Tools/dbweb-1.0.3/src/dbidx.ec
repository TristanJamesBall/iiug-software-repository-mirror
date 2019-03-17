/*
	Module : @(#)ESQL-Code dbidx.ec 1.9@(#)

	Extracts and displays index information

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

/*
 Basic prototypes  for pages
*/
static const char   VER_DBIDX_EC[] ="@(#)ESQL-Code dbidx.ec 1.9@(#)";

/*
	Get the index structure
*/
void getidxline(int p_tabid, char *p_idxname, short outopt)
{
    int i     = 0; 
	EXEC SQL BEGIN DECLARE SECTION;
		int    tabid=p_tabid;
		char   *idxname=p_idxname;
		char   colname[DBW_DB_SIZE+1];
		char   name[DBW_DB_SIZE+1];
		int    coltype;
		int    collength;
		int    part[16];
		int    extended_id;
		char   sqlstr[DBW_SQLSTR];
		int    numfnd;
	EXEC SQL END DECLARE SECTION;
	col_data_t  *col_data;
	col_info_t  *col_info;

	#ifdef DEBUG
		fprintf(stdout, "IN: getidxline p_tabid:%d  p_idxname:%s outopt:%d\n",p_tabid,p_idxname,outopt);
	#endif
	/*
		Nothing clever here, but remember to check for extended data types
	*/
	col_data=new_col_data();
	col_info=new_col_info();

	numfnd=0;

	for(i=15;i>0;i--)
		part[i]=0;

	EXEC SQL SELECT COUNT(*) INTO :numfnd FROM systables WHERE tabname ='sysxtdtypes';
	if(numfnd)
	{
		sprintf(sqlstr, "SELECT syscolumns.colname, \
			syscolumns.coltype, syscolumns.collength, \
			syscolumns.extended_id, sysxtdtypes.name \
			FROM syscolumns, OUTER(sysxtdtypes ) \
			WHERE syscolumns.tabid = ? \
			AND colno = ? \
			AND syscolumns.extended_id =  sysxtdtypes.extended_id");
	}
	else
	{
		sprintf(sqlstr,"SELECT colname , coltype, collength, 0, 0 FROM syscolumns WHERE tabid = ? AND colno = ?");
	}
	
	EXEC SQL PREPARE s_getidx FROM :sqlstr;
	checkit("PREPARE s_getidx", TRUE);

	EXEC SQL DECLARE c_getidx CURSOR FOR s_getidx;
	checkit("DECLARE s_getidx", TRUE);
	
	
	EXEC SQL SELECT part1,part2,part3,part4,part5,part6,part7,part8,part9, 
			part10,part11,part12,part13,part14,part15,part16
		INTO :part[0],:part[1],:part[2],:part[3],:part[4],:part[5], 
			:part[6],:part[7],:part[8],:part[9],:part[10],:part[11], 
			:part[12],:part[13],:part[14],:part[15]
		FROM sysindexes
		WHERE idxname = :idxname;
	checkit("FETCH select index details",FALSE);

	for(i=0;i<16;i++)
	{
   		if(part[i]) 
		{
			if(part[i]<0)
				part[i]=part[i]*(-1);

			EXEC SQL OPEN c_getidx USING :tabid, :part[i];
			if (!checkit("OPEN c_getidx",FALSE))
			{
				EXEC SQL FETCH c_getidx INTO :colname,:coltype,:collength, :extended_id, :name;

				null_col_data(col_data);
				null_col_info(col_info);
				checkit("FETCH c_getidx",FALSE);
				trimname(colname, DBW_DB_SIZE);
				strcpy(col_data->colname, colname);
				col_data->coltype=coltype;
				col_data->collength=collength;
				col_data->extended_id=extended_id;
				trimname(name, DBW_DB_SIZE);
				strcpy(col_data->xtd_name, name);
				if(get_col_info(col_data,col_info)==0)
				{
					if(outopt)
					{
						html_line(TRUE);
						html_dispstr(40,"&nbsp;",0);
						html_dispstr(20,colname,0);
						html_dispstr(40,col_info->datatype,0);
						html_line(FALSE);
					}
					else
					{
						if(i)
						{
							html_line(TRUE);
							html_dispstr(10,"&nbsp;",0);
						}
						html_dispstr(40,colname,0);
						html_dispstr(50,col_info->datatype,0);
						html_line(FALSE);
					}
				}
				EXEC SQL CLOSE c_getidx;                        
			}
		}
	}
	if(!part[0])
	{
		html_line(TRUE);
		html_dispstr(10,"&nbsp;",0);
		html_dispstr(90,"Extended Data Type",8);
		html_line(FALSE);
	}
	EXEC SQL FREE c_getidx;                             
	EXEC SQL FREE p_getidx;                             
	free(col_data);
	free(col_info);
}

void getconstrcol(char *p_constrname)
{
	char	coldesc[512];
	char	nulls[2];

	EXEC SQL BEGIN DECLARE SECTION;
		char	colname[129];
		char	*constrname=p_constrname;
		int		tabid;
		int		colno;
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "getconstrcol\n");
	#endif

	EXEC SQL
		SELECT	c.tabid, c.colno
		INTO	:tabid, :colno
		FROM	syscoldepend d,
				sysconstraints n,
				syscolumns c
		WHERE	d.tabid = n.tabid
		AND		c.tabid = d.tabid
		AND		d.colno = c.colno
		AND		d.constrid = n.constrid
		AND		n.constrname = :constrname;

	xyzzy(tabid, colno, colname, coldesc, nulls);

	trimname(colname, DBW_DB_SIZE);
	html_dispstr(20,colname,0);
	html_dispstr(20,coldesc,0);
}

/*
	Get the check constraint
*/
void getconstrchk(char *p_constrname)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char   *constrname=p_constrname;
		char   colname[DBW_DB_SIZE+1];
		char   checktext[33];
		int    seqno;
		char   sqlstr[DBW_SQLSTR];
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "getidxline\n");
	#endif
	/*
		Nothing clever here, just loop through the index and
		display the info
	*/

	sprintf(sqlstr,"SELECT seqno, checktext, colname FROM sysconstraints, syschecks, syscoldepend, syscolumns WHERE sysconstraints.constrid = syschecks.constrid AND syscoldepend.constrid = syschecks.constrid AND syscoldepend.colno = syscolumns.colno AND syscolumns.tabid = syscoldepend.tabid AND type = 'T' AND constrname = ? order by 1");

	EXEC SQL PREPARE s_getconstraint FROM :sqlstr;
	checkit("PREPARE s_getconstraint", TRUE);

	EXEC SQL DECLARE c_getconstraint CURSOR FOR s_getconstraint;
	checkit("DECLARE s_getconstraint", TRUE);
	
	EXEC SQL OPEN c_getconstraint USING :constrname;
	if (!checkit("OPEN c_getconstraint",FALSE))
	{
		EXEC SQL FETCH c_getconstraint INTO :seqno,:checktext,:colname;
		trimname(colname, DBW_DB_SIZE);
		html_dispstr(20,colname,0);
		html_dispstr(40,checktext,0);
		EXEC SQL CLOSE c_getconstraint;                        
	}
	EXEC SQL FREE c_getconstraint;                             
}

/*
	Get the referential constraint information
*/
void getconstrref(char *p_constrname)
{
	EXEC SQL BEGIN DECLARE SECTION;
		char   rtabname[DBW_DB_SIZE+1];
		char   sidxname[DBW_DB_SIZE+1];
		char   ridxname[DBW_DB_SIZE+1];
		char   delrule[2];
		int    stabid;
		int    rtabid;
		char   *constrname=p_constrname;
	EXEC SQL END DECLARE SECTION;

	#ifdef DEBUG
		fprintf(stdout, "getconstrref\n");
	#endif

	/*
		Again nothing clever, get the constraints 
		and then display them 
	*/
	EXEC SQL 
	SELECT st.tabid, si.idxname, sr.delrule, rt.tabname, rt.tabid, ri.idxname
	INTO :stabid, :sidxname, :delrule, :rtabname, :rtabid, :ridxname
	FROM systables st, sysconstraints sc, sysindexes si, sysreferences sr,
		systables rt , sysconstraints rc, sysindexes ri                       
		WHERE st.tabid = sc.tabid 
		AND sc.constrid = sr.constrid
		AND sc.tabid = si.tabid
		AND sc.idxname = si.idxname
		AND rt.tabid = sr.ptabid
		AND rc.constrid = sr.primary
		AND rc.idxname = ri.idxname
		AND sc.constrname = :constrname;
	
	getidxline(stabid, sidxname,0);
	html_line(TRUE);
	trimname(rtabname,DBW_DB_SIZE);
	html_disp_nav_ent(40,rtabname, 0, DBW_tab, rtabname);
	getidxline(rtabid, ridxname,0);
	html_tabline();
	html_line(TRUE);
	html_dispstr(50,"&nbsp;",0);
	if(strcmp(delrule,"R"))
		html_dispstr(50,"Cascading Delete",8);
	else
		html_dispstr(50,"Restricted Delete",8);
	html_line(FALSE);
	
}



