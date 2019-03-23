EXEC SQL INCLUDE dbweb.eh;

#include "coltype.h"

#include "sysinfo.h"
#include "dbweb.h"

#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <stdlib.h>

EXEC SQL include sqlca.h;

static const char   VER_COLTYPE_EC_[] ="@(#)ESQL-Code coltype.ec 1.7@(#)";

int	g_attrtype_curs=0;

int	get_col_info(const col_data_t *col_data,  col_info_t *col_info)
{
	int		retval;

	#ifdef DEBUG
		fprintf(stdout,"IN: get_col_info\n");
	#endif

	retval=0;

	col_info->allow_nulls = (col_data->coltype & 0x100) ? 1 : 0;

	switch	(col_data->coltype & 0xFFFFFEFF)
	{
		case 0:
			sprintf(col_info->datatype, "CHAR(%i)", col_data->collength);
			break;
		case 1:
			strcpy(col_info->datatype, "SMALLINT");
			break;
		case 2:
			strcpy(col_info->datatype, "INTEGER");
			break;
		case 3:
			strcpy(col_info->datatype, "FLOAT");
			break;
		case 4:
			strcpy(col_info->datatype, "SMALLFLOAT");
			break;
		case 5:
			decode_decimal(col_data->collength,0,col_info->datatype);
			break;
		case 6:
			strcpy(col_info->datatype, "SERIAL");
			break;
		case 7:
			strcpy(col_info->datatype, "DATE");
			break;
		case 8:
			decode_decimal(col_data->collength,1,col_info->datatype);
			break;
		case 9:
			strcpy(col_info->datatype, "NULL");
			break;
		case 10:
			decode_datetime(col_data->collength,1,col_info->datatype);
			break;
		case 11:
			strcpy(col_info->datatype, "BYTE");
			break;
		case 12:
			strcpy(col_info->datatype, "TEXT");
			break;
		case 13:
			decode_varchar(col_data->collength, 0, col_info->datatype);
			break;
		case 14:
			decode_datetime(col_data->collength,0,col_info->datatype);
			break;
		case 15:
			sprintf(col_info->datatype, "NCHAR(%i)", col_data->collength);
			break;
		case 16:
			decode_varchar(col_data->collength, 1, col_info->datatype);
			break;
		case 17:
			strcpy(col_info->datatype, "INT8");
			break;
		case 18:
			strcpy(col_info->datatype, "SERIAL8");
			break;
		case 19:
			decode_set(col_data->extended_id, col_info->datatype);
			break;
		case 20:
			decode_multiset(col_data->extended_id, col_info->datatype);
			break;
		case 21:
			decode_list(col_data->extended_id, col_info->datatype);
			break;
		case 22:
			decode_row_unnamed(col_data->extended_id, col_info->datatype);
			break;
		case 23:
			decode_collection("??? Collection", col_data->extended_id, col_info->datatype);
			break;
		case 24:
			strcpy(col_info->datatype, "ROWREF"); /* what? */
			break;
		case 40:
			/* strcpy(col_info->datatype, "OPAQUE-VARLEN"); */
			decode_opaque_var(col_data->xtd_name, col_data->extended_id, col_info->datatype);
			break;
		case 41:
			decode_opaque_fix(col_data->xtd_name, col_data->extended_id, col_info->datatype);
			break;
		case 4118:
			sprintf(col_info->datatype, "%s", col_data->xtd_name);
			break;
		default:
			sprintf(col_info->datatype, "%s", col_data->xtd_name);
			retval=0; /* !!! */
	}

	#ifdef DBW_COLUPPER
	strtoupper(col_info->datatype);
	#endif

	return	retval;
}

void	dump_coldata(const col_data_t *col_data)
{
	fprintf(stderr, "col_data:\n");
	fprintf(stderr, "\tcolname\t%s\n", col_data->colname);
	fprintf(stderr, "\tcoltype\t%i\n", col_data->coltype);
	fprintf(stderr, "\tcollength\t%i\n", col_data->collength);
	fprintf(stderr, "\textended_id\t%i\n", col_data->extended_id);
	fprintf(stderr, "\txtd_name\t%s\n", col_data->xtd_name);
}

void	dump_colinfo(const col_info_t *col_info)
{
	fprintf(stderr, "col_info:\n");
	fprintf(stderr, "\tdatatype\t%s\n", col_info->datatype);
	fprintf(stderr, "\tallow_nulls\t%i\n", col_info->allow_nulls);
	fprintf(stderr, "\tdefaults\t%s\n", col_info->defaults);
}

col_data_t	*new_col_data()
{
	col_data_t	*col_data;

	if((col_data=(col_data_t*) malloc(sizeof(col_data_t)))==NULL)
	{
		fprintf(stderr, "Cannot allocate ->col_data_t\n");
		exit(DBW_ERR_MEMALLOC);
	}
	null_col_data(col_data);

	return	col_data;
}

void null_col_data(col_data_t *col_data)
{
	col_data->colname[0]='\0';
	col_data->coltype=0;
	col_data->collength=0;
	col_data->extended_id=0;
	col_data->xtd_name[0]='\0';
}

col_info_t *new_col_info()
{
	col_info_t *col_info;

	if((col_info=(col_info_t*) malloc(sizeof(col_info_t)))==NULL)
	{
		fprintf(stderr, "Cannot allocate ->col_info_t\n");
		exit(DBW_ERR_MEMALLOC);
	}

	null_col_info(col_info);

	return col_info;
}

void null_col_info(col_info_t *col_info)
{
	col_info->datatype[0]='\0';
	col_info->allow_nulls=0;
	col_info->defaults[0]='\0';
}

void	decode_decimal(const short collength, const short ismoney, char *result)
{
	int		m, n;
	char	*txt;

	if	(ismoney)
		txt="MONEY";
	else
		txt="DECIMAL";

	m=collength/256;
	n=collength%256;

	if	( n==255 || n==0 )
		sprintf(result,"%s(%i)", txt, m);
	else                                             
		sprintf(result,"%s(%i,%i)", txt, m, n);
}

void	decode_varchar(const short collength, const short isnvarchar, char *result)
{
	int		m, n;
	int		c;
	char	*txt;

	if	( collength < 0 )
		c=collength+(2^16);
	else
		c=collength;

	m=c%256;
	n=c/256;

	if	(isnvarchar)
		txt="NVARCHAR";
	else
		txt="VARCHAR";

	if	( n==255 || n==0 )
		sprintf(result,"%s(%i)", txt, m);
	else                                             
		sprintf(result,"%s(%i,%i)", txt, m, n);
}

void	decode_datetime(const short collength, const short isdatetime, char *result)
{
	char	inhex[5];
	char	max_qual[13], min_qual[13];
	char	*dt_intv;

	if	(isdatetime)
		dt_intv="DATETIME";
	else
		dt_intv="INTERVAL";
		
	sprintf(inhex, "%4x", collength);

	get_dt_qual('l', inhex[2], max_qual);
	get_dt_qual('s', inhex[3], min_qual);

	sprintf(result, "%s %s TO %s", dt_intv, max_qual, min_qual);
}

void	get_dt_qual(const char ftype, const char fvalue, char *result)
{
	switch( fvalue )
	{
		case  '0':
			strcpy(result,"YEAR");
			break;
		case  '2':
			strcpy(result,"MONTH");
			break;
		case  '4':
			strcpy(result,"DAY");
			break;
		case  '6':
			strcpy(result,"HOUR");
			break;
		case  '8':
			strcpy(result,"MINUTE");
			break;
		case  'A':
		case  'a':
			strcpy(result,"SECOND");
			break;
		case  'B':
		case  'b':
			strcpy(result,"FRACTION (1)");
			break;
		case  'C':
		case  'c':
			if(ftype== 'l')
				strcpy(result,"FRACTION");
			else
				strcpy(result,"FRACTION (2)");
			break;
		case  'D':
		case  'd':
			strcpy (result,"FRACTION");
			break;
		case  'E':
		case  'e':
			strcpy(result,"FRACTION (4)");
			break;
		case  'F':
		case  'f':
			strcpy(result,"FRACTION (5)");
			break;
		default:
			sprintf(result,"UNKNOWN:%c",fvalue);
			break;
	}
}

void	decode_row_unnamed(const int extended_id, char *result)
{
	short	need_comma;

	col_data_t	*tmp_coldata;
	col_info_t	*tmp_colinfo;

	EXEC SQL BEGIN DECLARE SECTION;
		int		xtd_id;
		short	seqno;
		short	levelno;
		short	parent_no;
		char	fieldname[19];
		short	fieldno;
		short	coltype;
		short	collength;
		int		xtd_type_id;
		char	name[129];
	EXEC SQL END DECLARE SECTION;

	xtd_id=extended_id;

	tmp_coldata=new_col_data();
	tmp_colinfo=new_col_info();

	strcpy(result, "ROW(");

	EXEC SQL
		DECLARE attrtype_curs
		CURSOR FOR 
			SELECT	a.seqno,
					a.levelno,
					a.parent_no,
					a.fieldname,
					a.fieldno,
					a.type,
					a.length,
					a.xtd_type_id,
					x.name
			FROM	sysattrtypes a, outer(sysxtdtypes x)
			WHERE	a.extended_id = :xtd_id
			AND		a.parent_no != 0
			AND		a.xtd_type_id = x.extended_id
			ORDER BY seqno, levelno, parent_no, fieldno;

	EXEC SQL
		OPEN attrtype_curs;

	need_comma=0;

	for (;;)
	{
		EXEC SQL
			FETCH attrtype_curs
			INTO	:seqno,
				:levelno,
				:parent_no,
				:fieldname,
				:fieldno,
				:coltype,
				:collength,
				:xtd_type_id,
				:name;

		if	(sqlca.sqlcode == 100 )
		{
			break;
		}

		if	(need_comma)
		{
			strcat(result, ", ");
		}

		strcpy(tmp_coldata->colname, fieldname);
		tmp_coldata->coltype=coltype;
		tmp_coldata->collength=collength;
		tmp_coldata->extended_id=xtd_type_id;
		strcpy(tmp_coldata->xtd_name, name);

		get_col_info(tmp_coldata, tmp_colinfo);

		trimname(fieldname, DBW_DB_SIZE);
		strcat(result, fieldname);
		strcat(result, " ");
		strcat(result, colinfo_to_string(tmp_colinfo));

		null_col_info(tmp_colinfo);
		null_col_data(tmp_coldata);
		
		need_comma=1;
	}

	strcat(result, ")");

	free(tmp_colinfo);
	free(tmp_coldata);
}

void	decode_set(const int extended_id, char *result)
{
	decode_collection("SET", extended_id, result);
}

void	decode_multiset(const int extended_id, char *result)
{
	decode_collection("MULTISET", extended_id, result);
}

void	decode_list(const int extended_id, char *result)
{
	decode_collection("LIST", extended_id, result);
}

void	decode_collection(const char *typename, const int extended_id, char *result)
{
EXEC SQL BEGIN DECLARE SECTION;
	int	xtd_id;
	short	coltype;
	short	collength;
	int	xtd_type_id;
	char	name[129];
EXEC SQL END DECLARE SECTION;

	col_data_t	*tmp_coldata;
	col_info_t	*tmp_colinfo;

	tmp_coldata=new_col_data();
	tmp_colinfo=new_col_info();

	xtd_id=extended_id;

	strcpy(result, typename);
	strcat(result, "(");

	EXEC SQL
		SELECT	a.type,
				a.length,
				a.xtd_type_id,
				x.name
		INTO	:coltype,
				:collength,
				:xtd_type_id,
				:name
		FROM	sysattrtypes a, outer(sysxtdtypes x)
		WHERE	a.extended_id = :xtd_id
		AND		a.parent_no != 0
		AND		a.xtd_type_id = x.extended_id;

	tmp_coldata->coltype=coltype;
	tmp_coldata->collength=collength;
	tmp_coldata->extended_id=xtd_type_id;
	strcpy(tmp_coldata->xtd_name, name);

	if	( get_col_info(tmp_coldata, tmp_colinfo)==0 )
		strcat(result, colinfo_to_string(tmp_colinfo));
	else
		strcat(result, "??? type ???");

	strcat(result, ")");

	free(tmp_coldata);
	free(tmp_colinfo);
}

void	decode_opaque(const char *name, const int extended_id, char *result)
{
	sprintf(result, "%s", name);
}

void	decode_opaque_fix(const char *name, const int extended_id, char *result)
{
	decode_opaque(name, extended_id, result);
}

void	decode_opaque_var(const char *name, const int extended_id, char *result)
{
	decode_opaque(name, extended_id, result);
}


char *colinfo_to_string(const col_info_t *col_info)
{
	char *col_description;

	if((col_description=(char*)malloc(sizeof(char)*4096))==NULL)
	{
		fprintf(stderr, "Cannot allocate ->char\n");
		exit(DBW_ERR_MEMALLOC);
	}
	strcpy(col_description, col_info->datatype);

	if	( col_info->allow_nulls )
		strcat(col_description, " NOT NULL");

	return(col_description);
}


void	xyzzy(int tabid, int colno,
				char *col_name, char *data_type, char *nulls)
{
EXEC SQL BEGIN DECLARE SECTION;
	char	colname[129];
	int		coltype;
	int		collength;
	int		extended_id;
	char	name[129];
	int		tab_id;
	int		col_no;
EXEC SQL END DECLARE SECTION;

	col_data_t	*col_data;
	col_info_t	*col_info;

	col_data=new_col_data();
	col_info=new_col_info();

	tab_id=tabid;
	col_no=colno;

	if	( table_exists("sysxtdtypes") )
	{
		EXEC SQL
			SELECT	c.colname,
					c.coltype,
					c.collength,
					c.extended_id,
					x.name
			INTO	:colname,
					:coltype,
					:collength,
					:extended_id,
					:name
			FROM	syscolumns c,
					OUTER(sysxtdtypes x)
			WHERE	c.tabid = :tab_id
			AND		c.colno = :col_no
			AND		c.extended_id = x.extended_id;
	}
	else
	{
		EXEC SQL
			SELECT	c.colname,
					c.coltype,
					c.collength,
					0,
					"none"
			INTO	:colname,
					:coltype,
					:collength,
					:extended_id,
					:name
			FROM	syscolumns c
			WHERE	c.tabid = :tab_id
			AND		c.colno = :col_no;
	}

	if	( sqlca.sqlcode != 0 )
	{
		strcpy(col_name, "? column ?");
		strcpy(data_type, "? datatype ?");
		strcpy(nulls, "?");

		return;
	}

	strcpy(col_data->colname, colname);
	col_data->coltype=coltype;	
	col_data->collength=collength;	
	col_data->extended_id=extended_id;	
	strcpy(col_data->xtd_name, name);	

	if	( get_col_info(col_data, col_info)==0 )
	{
		strcpy(col_name, col_data->colname);
		strcpy(data_type, col_info->datatype);

		if	( col_info->allow_nulls )
			strcpy(nulls, "N");
		else
			strcpy(nulls, "Y");
	}
	else
	{
		strcpy(col_name, col_data->colname);
		strcpy(data_type, "? datatype ?");
		strcpy(nulls, "?");
	}
}
