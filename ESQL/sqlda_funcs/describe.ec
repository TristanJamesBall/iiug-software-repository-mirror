/*
@(#)File:           describe.ec
@(#)Version:        1.6
@(#)Last changed:   93/05/16
@(#)Purpose:        Allocate space for SQLDA structure
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1992
@(#)Product:        :PRODUCT:
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

#include <fcntl.h>
#include <stdlib.h>
#include "emalloc.h"
#include "esqlc.h"
#include "describe.h"
#include "stderr.h"

#define FILENAMESIZE	128
#define DEFAULT_TMPDIR	"/tmp"

#define BLOB_IN_MEMORY	1
#define BLOB_IN_FILE	2

#ifndef BLOB_LOCATION
#define BLOB_LOCATION	BLOB_IN_MEMORY
#endif	/* BLOB_LOCATION */

#if BLOB_LOCATION == BLOB_IN_FILE
extern char    *strdup();
#endif

#ifndef lint
static char     sccs[] = "@(#)describe.ec	1.6 93/05/16";
#endif

char           *dbtemp()
{
	static char    *db_temp;

	if (db_temp == (char *)0)
	{
		db_temp = getenv("DBTEMP");
		if (db_temp == (char *)0)
			db_temp = DEFAULT_TMPDIR;
	}
	return(db_temp);
}

/*
** Initialise a Blob data structure ready for use.
*/
#ifdef __STDC__
void            blob_locate(Blob * blob)
#else
void            blob_locate(blob)
Blob           *blob;
#endif	/* __STDC__ */
{
#if BLOB_LOCATION == BLOB_IN_FILE
	char            tmp[FILENAMESIZE];

	/* Open a file and then delete it, but keep it open. */
	/* The system cleans it up regardless of how we exit */
	vstrcpy(tmp, 2, dbtemp(), "/blob.XXXXXX");
	blob->loc_loctype = LOCFILE;
	blob->loc_fname = (char *)0;
	blob->loc_mode = 0666;
	blob->loc_oflags = LOC_WONLY | LOC_RONLY;
	blob->loc_size = -1;
	blob->loc_indicator = 0;
	mktemp(tmp);
	blob->loc_fd = open(tmp, 0666, O_RDWR);
	if (blob->loc_fd < 0)
		error2("failed to create temporary file", tmp);
	unlink(tmp);
#else
	/* Use memory only */
	blob->loc_loctype = LOCMEMORY;
	blob->loc_bufsize = -1;
	blob->loc_buffer = (char *)0;
	blob->loc_indicator = 0;
#endif	/* BLOB_LOCATION == BLOB_IN_FILE */
#ifdef DEBUG
	dump_blob(blob);
#endif	/* DEBUG */
}

/*
** Where necessary, convert an SQL* type to a C*TYPE type.
*/
#ifdef __STDC__
static int      rtypctype(int sqltype)
#else
static int      rtypctype(sqltype)
int             sqltype;
#endif	/* __STDC__ */
{
	int             rtype;

	switch (sqltype)
	{
	case SQLCHAR:
	case SQLVCHAR:
		rtype = CCHARTYPE;
		break;
	default:
		rtype = sqltype;
		break;
	}
	return(rtype);
}

#ifdef __STDC__
static int      rtypcsize(int sqltype, int sqllen)
#else
static int      rtypcsize(sqltype, sqllen)
int             sqltype;
int             sqllen;
#endif	/* __STDC__ */
{
	int             rlen;

	switch (sqltype)
	{
	case SQLCHAR:
		rlen = sqllen + 1;
		break;
	case SQLVCHAR:
		rlen = VCMAX(sqllen) + 1;
		break;
	default:
		rlen = sqllen;
		break;
	}
	return(rlen);
}

/*
** Calculate and store the offsets of data in an SQLDA structure.
** Return the total amount of memory needed.
** This code assumes that pointers and longs are compatible.
** It also assumes that the Sqlda structure only contains SQLxxx types.
**
** KLUDGE: There are bugs in both rtypmsize and rtypalign in Versions
** 4.00 & 4.10 which require long and tedious code to circumvent them.
** rtypmsize fibs about the size of SQLDTIME and SQLINTERVAL
** (returning sizeof(dec_t) instead of sizeof(dtime_t) and
** sizeof(intrvl_t)), and doesn't recognise CDTIMETYPE, CINVTYPE,
** SQLBYTES, SQLTEXT, and CLOCATORTYPE at all, returning size 0.
** rtypalign fibs about the alignment requirements of CDTIMETYPE,
** CINVTYPE, SQLBYTES, SQLTEXT, and CLOCATORTYPE, saying they can be
** byte-aligned when they cannot necessarily be byte-aligned.
**
** These bugs have all been fixed in Version 5.00.
**
** Additionally, in Version 4.00 and 4.10, if the type in the SQLDA
** structure is left as SQLCHAR or SQLVCHAR and the length field is
** not modified, then the string types are truncated.  This is a pain
** since the size allocated allows for a terminating null.  The
** routines rtypcsize and rtypctype have been invented to allow for
** these anomalies.
*/
#ifdef __STDC__
static long     sql_descsize(Sqlda * sqlda)
#else
static long     sql_descsize(sqlda)
Sqlda          *sqlda;			/* InOut: SQL dynamic allocation structure */
#endif	/* __STDC__ */
{
	Sqlva          *col;
	int             offset;
	int             i;

	offset = 0;
	for (col = sqlda->sqlvar, i = 0; i < sqlda->sqld; col++, i++)
	{
#ifdef ESQLC_5_00
		static char sqlver[] = "@(#)ESCL/C Version 5.00";
		int             size;
		size = rtypmsize(col->sqltype, col->sqllen);
		offset = rtypalign(offset, col->sqltype);
		col->sqldata = (char *)offset;
		col->sqllen  = rtypcsize(col->sqltype, col->sqllen);
		col->sqltype = rtypctype(col->sqltype);
		offset += size;
#else
		static char sqlver[] = "@(#)ESCL/C Version 4.00 or 4.10";
		int             m_type;	/* Memory (alignment) type */
		int             m_size;	/* Memory size */

		m_type = col->sqltype;
		switch (col->sqltype)
		{
		case SQLINT:
		case SQLSERIAL:
		case SQLSMINT:
		case SQLSMFLOAT:
		case SQLFLOAT:
		case SQLMONEY:
		case SQLDECIMAL:
		case SQLDATE:
		case SQLVCHAR:
		case SQLCHAR:
			m_size = rtypmsize(col->sqltype, col->sqllen);
			break;
		case SQLDTIME:
			m_type = CDECIMALTYPE;
			m_size = sizeof(dtime_t);
			break;
		case SQLINTERVAL:
			m_type = CDECIMALTYPE;
			m_size = sizeof(intrvl_t);
			break;
		case SQLBYTES:
		case SQLTEXT:
			m_size = sizeof(Blob);
			break;
		default:
			err_report(ERR_ERR, ERR_STAT, "Unknown type found in sqlda %d\n",
					   col->sqltype);
			break;
		}
		offset = (int)rtypalign((char *)offset, m_type);
		col->sqldata = (char *)offset;
		col->sqllen  = rtypcsize(col->sqltype, col->sqllen);
		col->sqltype = rtypctype(col->sqltype);
		offset += m_size;
#endif	/* ESQLC_5_00 */
	}
	return(offset);
}

/*
** Allocate the memory for the data described by an SQLDA structure.
** This code assumes that pointers and longs are compatible.
*/
#ifdef __STDC__
char           *sql_describe(Sqlda * sqlda)
#else
char           *sql_describe(sqlda)
Sqlda          *sqlda;			/* InOut: SQL dynamic allocation structure */
#endif	/* __STDC__ */
{
	Sqlva          *col;
	char           *buffer;
	long            size;
	long            offset;
	int             i;

	/* Step 1 -- calculate memory required */
	size = sql_descsize(sqlda);

	/* Step 2 -- allocate memory */
	buffer = (char *)MALLOC(size);

	/* Step 3 -- fix up pointers */
	offset = (long)buffer;
	col = sqlda->sqlvar;
	for (i = 0; i < sqlda->sqld; i++, col++)
	{
		col->sqldata += offset;
		if (col->sqltype == CLOCATORTYPE ||
			col->sqltype == SQLTEXT ||
			col->sqltype == SQLBYTES)
			blob_locate((Blob *)col->sqldata);
	}

	return(buffer);
}
