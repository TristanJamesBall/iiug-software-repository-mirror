/*
	DB2CLI.c  -  SQSL interpreter db2 cli dynamic sql driver

	The 4glWorks application framework
	The Structured Query Scripting Language
	Copyright (C) 1992-2009 Marco Greco (marco@4glworks.com)

	Initial release: Oct 05
	Current release: Jan 09

	This library is free software; you can redistribute it and/or
	modify it under the terms of the GNU Lesser General Public
	License as published by the Free Software Foundation; either
	version 2.1 of the License, or (at your option) any later version.

	This library is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
	Lesser General Public License for more details.

	You should have received a copy of the GNU Lesser General Public
	License along with this library; if not, write to the Free Software
	Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA
*/

/* FIXME in & out da: convert decimals properly */
/* FIXME default connection */
/* FIXME connection private data */

#include <string.h>
#include <stdlib.h>
#include <sys/types.h>
#include "sqlcli1.h"
#include "sqlenv.h"
#include "ccmnc.h"
#include "chstc.h"
#include "csqrc.h"
#include "csqxc.h"
#include "csqsc.h"
#include "db2cli.h"

#define NONOCHARS "\n\r\t"	/* characters db2 doesn't like */
#define DTIMESIZE 32		/* multiple of 8, needs to be large enough to 
				   accomodate datetimes & decimals */
#define CNVSTRSIZE 32		/* as above, thankyou */

typedef struct sqslda
{
    SQLSMALLINT sqltype;
    SQLSMALLINT convtype;
    SQLUINTEGER sqllen;
    SQLSMALLINT scale;
    SQLSMALLINT nullable;
    SQLINTEGER rlen;
    char *sqldata;
} sqslda_t;

typedef struct fgw_db2stmt
{
    SQLHANDLE stmtid;		/* statement identifier */
    int	stmttype;		/* statement type (internally handled) */
    char *outbuf;		/* data returned from engine */
    SQLSMALLINT colcount;
    sqslda_t *sqslda_out;
    char *inbuf;		/* placeholders buffer */
    int phcount;
    sqslda_t *sqslda_in;
    exprstack_t *exprlist;	/* stack containing one row of data */
} fgw_db2stmttype;

static SQLHANDLE envhandle;

#define ERRBUFLEN 256
static char errbuf[ERRBUFLEN];
static int errbuflen, sqlcode;

/*
**  initialize shared object
*/
int sqd_init()
{

    if (SQLAllocHandle(SQL_HANDLE_ENV, SQL_NULL_HANDLE,
			&envhandle)==SQL_SUCCESS &&
	SQLSetEnvAttr(envhandle, SQL_ATTR_ODBC_VERSION,
		      (void *)SQL_OV_ODBC3, 0)==SQL_SUCCESS)
    {
/*
** Although this should be the default, it's best reiterated here, or the
** CLI layer might decide to return a CLI0126E
*/
	SQLSetEnvAttr(envhandle, SQL_ATTR_CONNECTTYPE,
			  (SQLPOINTER) SQL_CONCURRENT_TRANS, 0);
	return SO_MASK|SO_SRCFLG;
    }


/* FIXME: proper error handling, currently we identify ourselves as not a
   valid source if allocating an env handle fails */
    else
        return 0;
}

/*
** obtain error description from troublesome handle
**
** Do not get me started on CLI error handling, or CLI itself...
*/
static void sqd_fillca(ca, htype, handle)
ca_t *ca;
int htype;
SQLHANDLE handle;
{
    char dummy[5];
    
    (void) SQLGetDiagRec(htype, handle,
			 (SQLSMALLINT) 1, (char *) &dummy,
			 (SQLINTEGER *) &sqlcode,
			 (char *) &errbuf, (SQLSMALLINT) ERRBUFLEN,
			 (SQLSMALLINT *) &errbuflen);
    if (errbuflen>=0 && errbuflen<ERRBUFLEN)
	errbuf[errbuflen]='\0';
    ca->sqlcode=sqlcode;
}

static void sqd_zeroca(ca)
ca_t *ca;
{
    memset(ca, 0, sizeof(ca_t));
    sqlcode=0;
    errbuflen=0;
    errbuf[errbuflen]='\0';
}

/*
**  connect to an engine
*/
sqd_connect(host, as, user, passwd, opt, ca, private)
char *host;
char *as;
char *user;
char *passwd;
char *opt;
ca_t *ca;
char **private;
{
    int exclusive=0;
    char *h;
    SQLHANDLE conhandle;

    sqd_zeroca(ca);
    if (opt)
	exclusive=db2api_parser(opt, 1, &ca->sqlcode);
    if (ca->sqlcode)
	return;
    h=as && !host? as: host;
    if (!h || exclusive)
    {
	ca->sqlcode=RC_NIMPL;
	return;
    }
    if (SQLAllocHandle(SQL_HANDLE_DBC, envhandle, &conhandle)!=SQL_SUCCESS)
    {
	sqd_fillca(ca, SQL_HANDLE_ENV, envhandle);
	return;
    }

/* FIXME: exclusive
    if (exclusive && (SQLSetConnectAttr(&conhandle,...)!=SQL_SUCCESS)
    {
	sqd_fillca(ca, SQL_HANDLE_ENV, envhandle);
	return;
    } */
    if (SQLSetConnectAttr(conhandle, SQL_ATTR_AUTOCOMMIT,
			  (SQLPOINTER) SQL_AUTOCOMMIT_OFF, 0)!=SQL_SUCCESS)
	goto bad_exit;
/*
** Although this is the documented default, it has to be set somewhere
** and its best not done here, because, although all other connections
** have been set to SQL_CONCURRENT_TRANS, this call might still fail with
** a CLI0126E
** 
    if (SQLSetConnectAttr(conhandle, SQL_ATTR_CONNECTTYPE,
			  (SQLPOINTER) SQL_CONCURRENT_TRANS, 0)!=SQL_SUCCESS)
	goto bad_exit;
*/    if (SQLConnect(conhandle, h, SQL_NTS, user,
		   SQL_NTS, passwd, SQL_NTS)!=SQL_SUCCESS)
    {
	sqd_fillca(ca, SQL_HANDLE_DBC, conhandle);
	(void) SQLFreeHandle((SQLSMALLINT) SQL_HANDLE_DBC,
			     conhandle);
	return;
    }
allcool:
    if (*private=malloc(sizeof(SQLHANDLE)))
	memcpy(*private, &conhandle, sizeof(SQLHANDLE));
    return;

bad_exit:
    sqd_fillca(ca, SQL_HANDLE_DBC, conhandle);
}
 
/*
** set current connection
*/
sqd_setconnection(host, name, ca, private)
char *host;
char *name;
ca_t *ca;
char *private;
{
    if (!host && !name)
	ca->sqlcode=RC_NIMPL;
    else
	ca->sqlcode=0;
}
 
/*
** disconnect from engine
*/
sqd_disconnect(host, name, ca, private)
char *host;
char *name;
ca_t *ca;
char *private;
{
    if (host==(void *) -1 || name==(void *) -1)
	return;					/* functionality is obsolete */
    else if (!host && !name)
	ca->sqlcode=RC_NIMPL;
    else if (private)
    {
	SQLHANDLE conhandle=*((SQLHANDLE *) private);

	sqd_zeroca(ca);
/*
** and there I thought that database engines would rollback open transactions
** on disconnection....
*/
	(void) SQLEndTran(SQL_HANDLE_DBC, conhandle, SQL_ROLLBACK);
	if (SQLDisconnect(conhandle)!=SQL_SUCCESS)
	    sqd_fillca(ca, SQL_HANDLE_DBC, conhandle);
	(void) SQLFreeHandle((SQLSMALLINT) SQL_HANDLE_DBC, conhandle);
	free(private);
    }
    else
	ca->sqlcode=EINVAL;
}

/*
**  instantiate stmt structure
*/
fgw_db2stmttype *sqd_newstatement()
{
    fgw_db2stmttype *st;
    int i;

    if ((st=(fgw_db2stmttype *) malloc(sizeof(fgw_db2stmttype)))!=NULL)
	memset(st, 0, sizeof(fgw_db2stmttype));
    return st;
}

/*
**  free used statement resources
*/
sqd_freestatement(st, clean)
fgw_stmttype *st;
int clean;
{
    struct fgw_db2stmt *st_p;
    int i;
    struct sqlvar *c;

    if (st && (st_p=(fgw_db2stmttype *) st->sqlstmt))
    {
	if (clean && st->curstate>=ST_EXECUTABLE)
	    (void) SQLFreeHandle((SQLSMALLINT) SQL_HANDLE_STMT, st_p->stmtid);
	if (st_p->sqslda_out)
	    free(st_p->sqslda_out);
	if (st_p->sqslda_in)
	    free(st_p->sqslda_in);
	if (st_p->outbuf)
	    free(st_p->outbuf);
	if (st_p->inbuf)
	    free(st_p->inbuf);
	if (st_p->exprlist)
	    free(st_p->exprlist);
	free(st_p);
    }
}

/*
**  mark statement resources for later usage
*/
sqd_closestatement(st)
fgw_stmttype *st;
{
    struct fgw_db2stmt *st_p;
    int i;
    struct sqlvar *c;

    if (st && (st_p=(fgw_db2stmttype *) st->sqlstmt) &&
	st->curstate>=ST_NEWLYOPENED)
    {
	i=SQLFreeStmt(st_p->stmtid, SQL_CLOSE);
	st->curstate=ST_DECLARED;
    }
}

/*
** set cursor name
*/
sqd_setcursor(st, curs)
fgw_stmttype *st;
char *curs;
{
    char *end;

    (void) SQLSetCursorName(((fgw_db2stmttype *) st->sqlstmt)->stmtid, curs,
			    strlen(curs));
}
 
static sqd_describe(st)
fgw_stmttype *st;
{
    fgw_db2stmttype *st_p=(fgw_db2stmttype *) st->sqlstmt;
    long colsize, bufsize=0;
    int i, es, ss;
    char dummyd[256];
    SQLSMALLINT dummyl;
    
    sqslda_t *c;
    exprstack_t *e;
    short *n;

    sqd_zeroca(st->ca);
/*
** allocate expression holder and sqslda
*/
    i=sizeof(exprstack_t)*st_p->colcount;
    if (!(st_p->exprlist=(exprstack_t *) malloc(es=sizeof(exprstack_t)*
						   st_p->colcount)) ||
	!(st_p->sqslda_out=(sqslda_t *) malloc(ss=sizeof(sqslda_t)*
						   st_p->colcount)))
    {
	st->ca->sqlcode=RC_NOMEM;
	return;
    }
    memset(st_p->exprlist, 0, es);
    memset(st_p->sqslda_out, 0, ss);
/*
** Now's the tricky bit: first we scan the columns converting types &
** adjusting sizes if necessary, adding up the total memory required
*/
    for (i=0, c=st_p->sqslda_out, e=st_p->exprlist;
	 i<st_p->colcount; i++, c++, e++)
    {
	if (st->ca->sqlcode=SQLDescribeCol(st_p->stmtid, i+1,
					   (char *) &dummyd,
					   (SQLSMALLINT) 256,
					   &dummyl, &c->sqltype,
					   &c->sqllen, &c->scale, &c->nullable))
	{
	    sqd_fillca(st->ca, SQL_HANDLE_STMT, st_p->stmtid);
	    return;
	}
	switch (c->convtype=c->sqltype)
	{
	  case SQL_INTEGER:
	  case SQL_BIGINT:
	  case SQL_SMALLINT:
	    e->type=CINTTYPE;
	    c->convtype=SQL_INTEGER;
	    c->sqllen=sizeof(int);
	    c->sqldata=(char *) &e->val.intvalue;
	    break;
	  case SQL_DECIMAL:
	    e->type=CDECIMALTYPE;
	    e->val.string=(char *) bufsize; /* just an offset for now! */
	    colsize=1+(((char *) &c->sqllen)[0]| 7);
	    bufsize+=DTIMESIZE+colsize;
	    c->sqllen=c->sqllen*256+c->scale;
	    break;
	  case SQL_FLOAT:
	  case SQL_DOUBLE:
	  case SQL_NUMERIC:
	  case SQL_REAL:
	    e->type=CDOUBLETYPE;
	    c->convtype=SQL_DOUBLE;
	    c->sqllen=sizeof(double);
	    c->sqldata=(char *) &e->val.real;
	    break;
	  case SQL_BINARY:
	  case SQL_VARBINARY:
	  case SQL_LONGVARBINARY:
	  case SQL_BLOB:
	    e->type=FGWBYTETYPE;
	    e->val.string=(char *) bufsize; /* just an offset for now! */
	    colsize=c->rlen=c->sqllen;
	    bufsize+=colsize;
	    break;
	  case SQL_CLOB:
	  case SQL_DBCLOB:
	    e->type=CSTRINGTYPE;
	    e->val.string=(char *) bufsize; /* just an offset for now! */
	    colsize=c->rlen=c->sqllen;
	    bufsize+=colsize;
	    break;
	  case SQL_DATETIME:
	  case SQL_TYPE_TIME:
	  case SQL_TYPE_TIMESTAMP:
	    e->type=CDTIMETYPE;
	    e->val.string=(char *) bufsize; /* just an offset for now! */
	    c->convtype=SQL_CHAR;
	    c->sqllen++;	/* take into account string terminator */
	    colsize=1+(c->sqllen | 7);
	    bufsize+=DTIMESIZE+colsize;
	    break;
	  case SQL_TYPE_DATE:
	    e->type=CDATETYPE;
/* dirty, as we will overwrite the string union member with a date, but works */
	    e->val.string=(char *) bufsize; /* just an offset for now! */
	    c->convtype=SQL_CHAR;
	    c->sqllen++;	/* take into account string terminator */
	    colsize=1+(c->sqllen | 7);
	    bufsize+=colsize;
	    break;
	  default:
	    e->type=CSTRINGTYPE;
	    e->val.string=(char *) bufsize; /* just an offset for now! */
	    c->convtype=SQL_CHAR;
	    c->sqllen++;	/* take into account string terminator */
	    colsize=1+(c->sqllen | 7);
	    bufsize+=colsize;
	    break;
	}
    }
/*
** then we allocate memory & fixup the pointers
*/
    if (!(st_p->outbuf=(char *) malloc(bufsize+
				   st_p->colcount*sizeof(int))))
    {
	st->ca->sqlcode=RC_NOMEM;
	return;
    }
    for (i=st_p->colcount, c=st_p->sqslda_out,
	 e=st_p->exprlist, n=(short *) (st_p->outbuf+bufsize);
	 i; i--, c++, e++, n++)
    {
	if (!c->sqldata)
	{
	    e->val.string+=(long) (st_p->outbuf);
	    if (e->type==CDTIMETYPE)
	    {
		c->sqldata=e->val.string+DTIMESIZE;
		if (c->sqllen>10)	/* dirty but it works */
		    e->val.datetime->dt_qual=TU_DTENCODE(TU_YEAR, TU_F5);
		else
		    e->val.datetime->dt_qual=TU_DTENCODE(TU_HOUR, TU_SECOND);
	    }
	    else if (e->type==CDECIMALTYPE)
		c->sqldata=e->val.string+DTIMESIZE;
	    else
		c->sqldata=e->val.string;
	}
    }
/*
** finally go bind the buffers
*/
    for (i=1, c=st_p->sqslda_out; i<=st_p->colcount; i++, c++)
    {
	if (st->ca->sqlcode=SQLBindCol(st_p->stmtid, (SQLUSMALLINT) i,
				       c->convtype, c->sqldata, c->sqllen,
				       &c->rlen))
	{
	    sqd_fillca(st->ca, SQL_HANDLE_STMT, st_p->stmtid);
	    return;
	}
    }
    st->options|=SO_STATICBUF;
    st->ca->sqlcode=0;
}

/*
**  prepare statement
*/
sqd_prepare(st, query)
fgw_stmttype *st;
char *query;
{
    struct fgw_db2stmt *st_p;
    char *nq=NULL;
    int params;
    SQLHANDLE conhandle;

    if (st && st->curstate==ST_UNINITIALIZED &&
	(st_p=(fgw_db2stmttype *) st->sqlstmt))
    {
	sqd_zeroca(st->ca);
/*
** api kind of statement?
** STOP PRESS - SET ISOLATION made it in V8, these are implemented not to
** upset the DB2 hard cores...
*/
	if ((st_p->stmttype=db2api_parser(query, 0, &st->ca->sqlcode))>=CLI_UR)
	{
	    st->curstate=ST_EXECUTABLE;
	    return;
	}
	else if (st->ca->sqlcode)
	    return;
/*
** db2 doesn't like certain chars so if we find any, we just get
** them out of the way
** FIXME: this fixes string constants too, while it probably ought to
** return an error
*/
	if (strpbrk(query, NONOCHARS))
	{
	    char *s, *d;

	    if (!(nq=(char *) malloc(strlen(query))))
	    {
		st->ca->sqlcode=RC_NOMEM;
		return;
	    }
	    for (s=query, d=nq; *s; s++, d++)
	    {
		if (strchr(NONOCHARS, *s))
		    *d=' ';
		else
		    *d=*s;
	    }
	    *d='\0';
	}
	conhandle=*((SQLHANDLE *) st->con->private);
	if (SQLAllocHandle(SQL_HANDLE_STMT, conhandle,
			   &st_p->stmtid)!=SQL_SUCCESS)
	{
	    sqd_fillca(st->ca, SQL_HANDLE_DBC, conhandle);
	    if (nq)
		free(nq);
	    return;
	}
	if (SQLPrepare(st_p->stmtid, (char *) (nq? nq: query),
		       SQL_NTS)!=SQL_SUCCESS)
	    goto badexit;
	if (SQLNumResultCols(st_p->stmtid, (SQLSMALLINT *) &st_p->colcount)!=
		SQL_SUCCESS)
	    goto badexit;
	if (st_p->colcount || (st_p->stmttype==CLI_CALL &&
			      !(st->options & SO_INSCURS)))
	{
	    sqd_describe(st);
	    if (st->ca->sqlcode)
	    {
		if (nq)
		    free(nq);
		return;
	    }
	    if (SQLSetStmtAttr(st_p->stmtid, SQL_ATTR_CURSOR_HOLD,
			(SQLPOINTER) ((st->options & SO_WITHHOLD)?
			 SQL_CURSOR_HOLD_ON: SQL_CURSOR_HOLD_OFF), 0)!=
		  SQL_SUCCESS)
		goto badexit;
	    st->curstate=ST_DECLARED;
	}
/*
** just an executable statement with placeholders
*/
	else
	{
	    st->curstate=ST_EXECUTABLE;
	    st->ca->sqlcode=0;
	}
    }
    else if (st)
	st->ca->sqlcode=RC_INSID;
    if (nq)
	free(nq);
    return;

badexit:
    if (nq)
	free(nq);
    sqd_fillca(st->ca, SQL_HANDLE_STMT, st_p->stmtid);
    SQLFreeHandle((SQLSMALLINT) SQL_HANDLE_STMT, st_p->stmtid);
}

/*
** allocates input sqlda
*/
sqd_allocateda(st, entries)
fgw_stmttype *st;
int entries;
{
    fgw_db2stmttype *st_p=(fgw_db2stmttype *) st->sqlstmt;
    sqslda_t *c;
    int i;
    char *s;

    if (st->options & SO_BOUND)
	return;
    else if (st_p==NULL)
	st->ca->sqlcode=RC_INSID;
    else if ((st_p->inbuf=(char *) malloc(entries*CNVSTRSIZE)) &&
	     (st_p->sqslda_in=(sqslda_t *) malloc(entries*sizeof(sqslda_t))))
    {
	st_p->phcount=entries;
/*
** initialize placeholders
*/
	for (i=0, c=st_p->sqslda_in, s=st_p->inbuf;
	     i<entries; i++, c++)
	{
	    c->sqltype=SQL_CHAR;
	    c->sqldata=s;
	    *s='\0';
	    s+=CNVSTRSIZE;
	}
	st->options|=SO_BOUND;
    }
    else
	st->ca->sqlcode=RC_NOMEM;
}

/*
** sets next placeholder
*/
sqd_bindda(st, entry, type, size, value)
fgw_stmttype *st;
int entry;
int type;
int size;
char *value;
{
    fgw_db2stmttype *st_p=(fgw_db2stmttype *) st->sqlstmt;
    sqslda_t *c;
    exprstack_t e;
    int ind;
    char *scale, *prec;

    if (st_p==NULL || entry<0 || entry>=st_p->phcount)
	return;
    c=st_p->sqslda_in+entry;
    e.type=type;
    e.length=size;
    c->sqllen=xpr_isnull(&e)? SQL_NULL_DATA: size;
    scale=(char *) &c->scale;
    switch (type)
    {
      case FGWBYTETYPE:
	c->sqltype=SQL_BLOB;
	c->sqldata=value;
	e.val.string=value;
	break;
      case CINTTYPE:
	c->sqltype=SQL_INTEGER;
	c->sqldata=value;
	break;
      case CDOUBLETYPE:
	c->sqltype=SQL_DOUBLE;
	c->sqldata=value;
	break;
      case CDECIMALTYPE:
      case CMONEYTYPE:
	st->options|=SO_BUFCNV;
	c->sqltype=SQL_DECIMAL;
	e.val.string=value;
	if (!xpr_isnull(&e))
	{
	    char *s, *d;
	    dec_t *dec=(dec_t *) value;
	    int i;

	    prec=(char *) &c->sqllen;
	    scale=prec+1;
/*
** copy digits
*/
	    for (s=(char *) &dec->dec_dgts, d=c->sqldata, i=0;
		 i<dec->dec_ndgts;
		 s++, d++, i++)
		*d=((*s/10)<<4)+(*s %10);
/*
** pad mantissa with zeroes if needed
*/
	    i=dec->dec_exp-dec->dec_ndgts;
	    while (i--)
		*d++=0;
/*
** set sign
*/
	    *d=dec->dec_pos? 0xF: 0xD;
/*
** set precision and scale taking into account extra digit
*/
	    *prec=(dec->dec_exp>dec->dec_ndgts? dec->dec_exp: dec->dec_ndgts)*2+1;
	    *scale=dec->dec_ndgts>dec->dec_exp? dec->dec_ndgts-dec->dec_exp*2+0: 1;
	}
	break;
      case CDATETYPE:
	st->options|=SO_BUFCNV;
	c->sqltype=SQL_CHAR;
	e.val.intvalue=*(int *) value;
/* ditto */
	c->sqldata=xpr_tofmtstring(&e, c->sqldata, CNVSTRSIZE,
			 		"yyyy-mm-dd", &ind);
	if (!ind)
	    c->sqllen=strlen(c->sqldata)+1;
	break;
/*
** timestamps handled here as db2 accepts ODBC format. datetimes
** need to be either year to second/fraction or hour to second
*/
      default:
	c->sqltype=SQL_CHAR;
	e.val.string=value;
/* ditto */
	c->sqldata=xpr_tostring(&e, c->sqldata, &ind);
	if (!ind)
	    c->sqllen=strlen(c->sqldata)+1;
	break;
    }
    if (SQLBindParameter(st_p->stmtid, (SQLUSMALLINT) entry+1, SQL_PARAM_INPUT,			    c->sqltype, c->sqltype /* FIXME */, size,
			    (SQLSMALLINT) *scale, c->sqldata, size /* FIXME */,
			    &c->sqllen)!=SQL_SUCCESS)
	sqd_fillca(st->ca, SQL_HANDLE_STMT, st_p->stmtid);
}

/*
**  execute non select statement
*/
sqd_immediate(st)
fgw_stmttype *st;
{
    struct fgw_db2stmt *st_p;
    int i, r;

    sqd_zeroca(st->ca);
    if (!st)
	return;
    else if (!(st_p=(fgw_db2stmttype *) st->sqlstmt))
	st->ca->sqlcode=RC_INSID;
    else if (st->curstate!=ST_EXECUTABLE)
	st->ca->sqlcode=RC_NEXEC;
    else switch(st_p->stmttype)
    {
      case CLI_UR:
	r=SQLSetConnectAttr((SQLHANDLE) st->con->private,
				   SQL_ATTR_TXN_ISOLATION,
				   (SQLPOINTER) SQL_TXN_READ_UNCOMMITTED, 0);
	break;
      case CLI_CS:
	r=SQLSetConnectAttr((SQLHANDLE) st->con->private,
				   SQL_ATTR_TXN_ISOLATION,
				   (SQLPOINTER) SQL_TXN_READ_COMMITTED, 0);
	break;
      case CLI_RR:
	r=SQLSetConnectAttr((SQLHANDLE) st->con->private,
				   SQL_ATTR_TXN_ISOLATION,
				   (SQLPOINTER) SQL_TXN_REPEATABLE_READ, 0);
	break;
      case CLI_RS:
	r=SQLSetConnectAttr((SQLHANDLE) st->con->private,
				   SQL_ATTR_TXN_ISOLATION,
				   (SQLPOINTER) SQL_TXN_SERIALIZABLE, 0);
	break;
      default:
	r=SQLExecute(st_p->stmtid);
	if (r==SQL_SUCCESS ||
/*
** updates and deletes with no where clause fail with SQL_NO_DATA 
** or SQL_SUCCESS_WITH INFO but succeed!
** how annoying!
*/
	    r==SQL_SUCCESS_WITH_INFO)
	{
	    (void) SQLRowCount(st_p->stmtid, (SQLINTEGER *) &st->ca->sqlerrd2);
/*
** this returns -1 for anything that isn't an insert, update, delete, merge
** how annoying!
*/
	    if (st->ca->sqlerrd2<0)
		st->ca->sqlerrd2=0;
	}
	else if (r==SQL_NO_DATA)
	    st->ca->sqlcode=SQLNOTFOUND;
	else
	    sqd_fillca(st->ca, SQL_HANDLE_STMT, st_p->stmtid);
	return;
    }
    if (r!=SQL_SUCCESS)
	sqd_fillca(st->ca, SQL_HANDLE_STMT, st_p->stmtid);
}

/*
**  loads next row
*/
sqd_nextrow(st)
fgw_stmttype *st;
{
    struct fgw_db2stmt *st_p;
    int r;

    if (!st)
	return;
    else if (!(st_p=(fgw_db2stmttype *) st->sqlstmt))
    {
	st->ca->sqlcode=RC_INSID;
	return;
    }
    else if (st->curstate<ST_DECLARED)
    {
	st->ca->sqlcode=RC_NDECL;
	return;
    }
    if (st->curstate==ST_DECLARED)
    {
	st->curstate=ST_NEWLYOPENED;
	sqd_zeroca(st->ca);
	if (SQLExecute(st_p->stmtid)!=SQL_SUCCESS)
	{
	    sqd_fillca(st->ca, SQL_HANDLE_STMT, st_p->stmtid);
	    return;
	}
/*
** for CALL statements, we do not get to now if a procedure returns anything
** or not until we execute it, which is a bit of a pain. we assume all routines
** to be cursory, unless part of the redirection clause, and if they return
** nothing, we set SQLNOTFOUND to skip FOREACH blocks
**
** the moron who thought that implementing routines this way was a good
** idea ought to be lined against a wall for humanity's and his own good...
*/
	if (st_p->stmttype==CLI_CALL)
	{
	    sqd_describe(st);
	    if (st->ca->sqlcode)
		return;
	    if (!st_p->colcount)
	    {
		st->ca->sqlcode=SQLNOTFOUND;
		return;
	    }
	}
    }
    if ((r=SQLFetch(st_p->stmtid))==SQL_SUCCESS || r==SQL_SUCCESS_WITH_INFO)
	st->curstate=ST_OPENED;
    else if (r==SQL_NO_DATA)
	st->ca->sqlcode=SQLNOTFOUND;
    else
	sqd_fillca(st->ca, SQL_HANDLE_STMT, st_p->stmtid);
}

/*
** returns next field in buffer
*/
exprstack_t *sqd_nexttoken(field, st_p)
int field;
fgw_stmttype *st_p;
{
    exprstack_t *e;
    sqslda_t *col;
    char *c;
    loc_t *b;

    if (field>=((fgw_db2stmttype *) st_p->sqlstmt)->colcount)
	return NULL;
    col=((fgw_db2stmttype *) st_p->sqlstmt)->sqslda_out+field;
    e=((fgw_db2stmttype *) st_p->sqlstmt)->exprlist+field;
    if (col->rlen==SQL_NULL_DATA)
	e->length=-1;
    else switch (e->type)
    {
      case FGWBYTETYPE:
	e->length=col->rlen;
	break;
      case CSTRINGTYPE:
	*(e->val.string+col->rlen)='\0';
	break;
/*
** sqldata gets nullified to avoid needless conversions in subsequent
** calls over the same row+column
*/
      case CDTIMETYPE:
	if (*col->sqldata)
	{
	    if (col->rlen>10)			/* dirty but it works */
	    {
/*
** db2 returns a 6 digit fraction and this upsets dtcvfmtasc(), however,
** setting sqllen to 26 doesn't seem to work: fraction still comes up with
** 6 digits!  db2, as expected, truncates the fraction to 4 digits when
** sqllen is set to 25. To avoid any further debate, we just axe it by hand!
*/
		*(col->sqldata+25)='\0';
		(void) xpr_cvfmtdtime(e, col->sqldata, "%Y-%m-%d-%H.%M.%S%F5");
	    }
	    else
		(void) xpr_cvfmtdtime(e, col->sqldata, "%H.%M.%S");
	    *col->sqldata='\0';
	}
	break;
      case CDATETYPE:
	if (*col->sqldata)
	{
	    (void) xpr_cvfmtdate(e, col->sqldata, "yyyy-mm-dd");
	    *col->sqldata='\0';
	}
	break;
      case CDECIMALTYPE:
	if (*col->sqldata!=(char) -1)
	{
	    int prec=((char *) &col->rlen)[0];
	    int scale=((char *) &col->rlen)[1];
	    int nskip=0;
	    int exp, i;
	    char *s=col->sqldata;
	    char *d=(char *) &(e->val.decimal->dec_dgts);

/*
** last decimal digit contains sign - since we have two digits per char, it
** follows that the precision must be odd at all times, so make it odd if
** it isn't (topmost digit will be zero at all times in this case)
*/
	    if (!(prec % 2))
		prec++;
/*
** now this sign as the last digit business means that we may have to mix
** and match top of source digit with bottom of dest, depending on the
** scale!
*/
	    i=prec;
	    *d=0;		/* needed for even scale */
	    if (scale%2)
	    	for (;;)
		{
		    *d=(*s>>4)*10;
		    if (!--i)
			break;
		    *d+=*s++ & 0xF;
		    --i;
/*
** skip leading 0, if any
*/
		    if (nskip || *d)
		    {
		    	d++;
			nskip=1;
		    }
		    else if (prec>2)
			prec-=2;
		}
	    else
	    	for (;;)
		{
		    *d+=(*s>>4);
/*
** ditto
*/
		    if (nskip || *d)
		    {
		    	d++;
			nskip=1;
		    }
		    else if (prec>2)
			prec-=2;
		    if (!--i)
			break;
		    *d=(*s++ &0xF)*10;
		    i--;
		}
/*
** set the sign. don't ask me why D or B
*/
	    e->val.decimal->dec_pos=((*s & 0xF)==0xD || (*s & 0xF)==0xB)? 0: 1;
/*
** now get rid of the trailing zeros
*/
	    while (!*d && prec>2)
	    {
		prec-=2;
		scale-=2;
		d--;
	    }
/*
** finally set digits and exponent
*/
	    e->val.decimal->dec_ndgts=prec%2? prec/2+1: prec/2;
	    exp=prec-scale;
	    if (exp%2)
		exp++;
	    e->val.decimal->dec_exp=exp/2;
/*
** flag that this has been done
*/
	    *col->sqldata=(char) -1;
	}
	break;
    }
    return e;
}

/*
** returns field count
*/
int sqd_counttokens(st_p)
fgw_stmttype *st_p;
{
    return ((fgw_db2stmttype *) st_p->sqlstmt)->colcount;
}

/*
** returns error message string
*/
sqd_errmsg(err, buf, len)
int err;
char *buf;
int len;
{
    int l=(errbuflen>len)? len: errbuflen;

    if (l<1)
	l=1;

    /* FIXME */
    if (err==sqlcode)
    {
	memcpy(buf, errbuf, l);
	buf[l]='\0';
    }
}
