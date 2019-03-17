/*
	CSQSC.c  -  SQSL interpreter dynamic sql outer layer

	The 4glWorks application framework
	The Structured Query Scripting Language
	Copyright (C) 1992-2009 Marco Greco (marco@4glworks.com)

	Initial release: Jan 97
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

#include <dlfcn.h>
#include <string.h>
#include <stdlib.h>
#include <stdio.h>
#include <sqlca.h>
#include "ccmnc.h"
#include "cfnmc.h"
#include "chstc.h"
#include "csqoc.h"
#include "csqpc.h"
#include "csqrc.h"
#include "csqsc.h"
#include "csqxc.h"

extern void sqd_connect();
extern void sqd_setconnection();
extern void sqd_disconnect();
extern char *sqd_newstatement();
extern void sqd_freestatement();
extern void sqd_closestatement();
extern void sqd_setcursor();
extern void sqd_prepare();
extern void sqd_allocateda();
extern void sqd_bindda();
extern void sqd_immediate();
extern void sqd_nextrow();
extern exprstack_t *sqd_nexttoken();
extern int sqd_counttokens();
extern void sqd_errmsg();

#ifndef FGW_DEFSOURCE
#define FGW_DEFSOURCE "ifmx"
#endif

/* some cc's think hex constants >0x8000000 are unsigned ints */
static FGW_LISTSERIAL(stlist, (int) RC_INSID);
static FGW_LISTCHAR(connlist, (int) RC_INCON);

/* we maintain two lists from sources: by name and by id */
static FGW_LISTCHAR(srclist, (int) RC_INSRC);
static FGW_LISTSERIAL(srcser, (int) RC_INSRC);

static fgw_tsstype *sqshead=NULL;
static fgw_sourcetype *currsrc;

static char *funclist[]=
{
    "sqd_connect",
    "sqd_setconnection",
    "sqd_disconnect",
    "sqd_newstatement",
    "sqd_freestatement",
    "sqd_closestatement",
    "sqd_setcursor",
    "sqd_prepare",
    "sqd_allocateda",
    "sqd_bindda",
    "sqd_immediate",
    "sqd_nextrow",
    "sqd_nexttoken",
    "sqd_counttokens",
    "sqd_errmsg",
    NULL
};

static exprstack_t nullexpr;
static char n[2];

/*
**  maps sql driver sql code to parser sqlcodes
*/
static int fromsqlcode(c, d)
int c, d;
{
    if (!c || c==SQLNOTFOUND || SQ_TOSRC(c)==0xfe)
	return c;
    else
	return SQ_FROMSQLCODE(c, d);
}

/*
** stores string in local tss
*/
static char *fgw_strcpy(c)
char *c;
{
    char *d;

    if (!(d=fgw_tssmalloc(&sqshead, strlen(c)+1)))
	return NULL;
    fgw_move(d, c, strlen(c)+1);
    return d;
}

/*
** opens shared object file
*/
static fgw_sourcetype *fgw_dlload(pstate, s)
parserstate_t *pstate;
char *s;
{
    char fname[FNAMESIZE], *c;
    int l;
    void *handle;
    int flags, (*init)();
    char **f;
    void **p;
    fgw_sourcetype *src;

    if (!(c=(char *) getenv(FGW_RESOURCEDIR)))
	c=".";
    l=sizeof(fname)-strlen(c)-1;
    fname[FNAMESIZE-1]='\0';
    strncpy((char *) &fname, c, (l>0? l: 0));
    l=sizeof(fname)-strlen(fname)-1;
    strncat((char *) &fname, "/fgw", (l>0? l: 0));
    l=sizeof(fname)-strlen(fname)-1;
    strncat((char *) &fname, s, (l>0? l: 0));
    l=sizeof(fname)-strlen(fname)-1;
    strncat((char *) &fname, SL_EXT, (l>0? l: 0));
    pstate->ca.sqlcode=RC_INSRC;
    if (!(handle=dlopen((char *) &fname, RTLD_GLOBAL | RTLD_NOW)))
	return NULL;
    if (!(init=(int (*)()) dlsym(handle, "sqd_init")))
	goto badexit3;
    flags=(*init)();
    if ((flags & SO_MASK)!=SO_MASK)
	goto badexit3;
    flags&=~SO_MASK;
    if (!(src=(fgw_sourcetype *) malloc(sizeof(fgw_sourcetype))))
	goto badexit2;
    byfill(src, sizeof(fgw_sourcetype), 0);
    if (!(src->sr_entry.char_id=fgw_strcpy(s)))
	goto badexit;
    src->object.cmpr=fgw_strcmp;
    src->object.hash=fgw_strhash;
    src->object.root.size=FGW_LISTHASHSZ;
/*
** look for dynamic sql routines
*/
    p=(void **) &src->sqd_connect;
    f=(char **) &funclist;
    while (*f)
	if (!(*p++=dlsym(handle, *f++)))
	    flags&=~SO_SRCFLG;
    fgw_newentry(src, &srclist);
    src->sr_serial.signature=0;
    fgw_newentry(&src->sr_serial, &srcser);
    src->handle=handle;
    src->flags=flags;
    pstate->ca.sqlcode=0;
    return src;
badexit:
    free(src);
badexit2:
    pstate->ca.sqlcode=RC_NOMEM;
badexit3:
    dlclose(handle);
    return NULL;
}

/*
** returns pointer to external function
*/
int (*sql_getobject(pstate, s, n))()
parserstate_t *pstate;
char *s, *n;
{
    fgw_listentry e;
    fgw_sourcetype *src=NULL;
    fgw_objtype *o;
    int (*func)();

    e.char_id=s;
    e.signature=0;
    if (!(src=(fgw_sourcetype *) fgw_listsearch(&e, &srclist)))
	src=fgw_dlload(pstate, s);
    if (src && (src->flags | SO_XPRFLG))
    {
	e.char_id=n;
	if (o=(fgw_objtype *) fgw_listsearch(&e, &src->object))
	    return o->obj;
	else
	{
	    if (!(func=(int (*)()) dlsym(src->handle, n)))
	    {
		pstate->ca.sqlcode=RC_INOBJ;
		return NULL;
	    }
/*
** fixme scan functions
*/
	    if (o=(fgw_objtype *) malloc(sizeof(fgw_objtype)))
	    {
		o->ob_entry.signature=0;
		o->obj=func;
/*
** if not enough memory to make a copy of the object name, we won't return
** an error, as it isn't a major problem. of course we will fail with an
** RC_NOMEM somewhere else..
*/
		if (o->ob_entry.char_id=fgw_strcpy(n))
		    fgw_newentry(&src->object, o);
		else
		    free(o);
	    }
	    return func;
	}
    }
    return NULL;
}

/*
** finds a sql source structure
*/
static fgw_sourcetype *fgw_findsource(pstate, c, l)
parserstate_t *pstate;
char *c;
int l;
{
    fgw_listentry e;
    fgw_sourcetype *src=NULL;

    e.char_id=c;
    e.signature=0;
    if ((!(src=(fgw_sourcetype *) fgw_listsearch(&e, &srclist))) && l)
	src=fgw_dlload(pstate, c);
    if (src && (src->flags & SO_SRCFLG))
	return src;
    return NULL;
}

/*
** finds a connection structure
*/
static fgw_conntype *fgw_findconn(c, s)
char *c;
int s;
{
    fgw_listentry e;

    e.char_id=c;
    e.signature=s;
    return (fgw_conntype *) fgw_listsearch(&e, &connlist);
}

/*
 * source initialization
 */
int sqs_init(lastcon)
int lastcon;
{
    parserstate_t state;

    if (!srclist.head)
    {
	byfill(&state, sizeof(parserstate_t), 0);
	currsrc=fgw_dlload(&state, FGW_DEFSOURCE);
	if (state.ca.sqlcode)
	    return state.ca.sqlcode;
/*
** if no connection has been attempted, then we have a current implicit
** default connection, otherwise the default connection is not current
** (we try and avoid spurious -1803)
*/
	if (lastcon)
	    currsrc->lastcon=(fgw_conntype *) -1;
	nullexpr.val.string=(char *) &n;
	nullexpr.length=-1;
	rsetnull(CSTRINGTYPE, (char *) &n);
    }
    return 0;
}

/*
**  connect to an engine
*/
sql_connect(pstate, host, source, as, user, passwd, opt)
parserstate_t *pstate;
char *host;
char *source;
char *as;
char *user;
char *passwd;
char *opt;
{
    fgw_sourcetype *src;
    fgw_conntype *con;
    char *cname=as? as: host;
    char *private=NULL;

    byfill(&pstate->ca, sizeof(ca_t), 0);
/*
** cannot have duplicate connection names
*/
    if (fgw_findconn(cname, pstate->signature))
    {
	pstate->ca.sqlcode=RC_DUPCN;
	return;
    }
    if (!source)
	src=currsrc;
    else if (!(src=fgw_findsource(pstate, source, 1)))
    {
	if (!pstate->ca.sqlcode)
	     pstate->ca.sqlcode=RC_INSRC;
	return;
    }
    (src->sqd_connect)(host, as, user, passwd, opt, &pstate->ca, &private);
    pstate->ca.sqlcode=fromsqlcode(pstate->ca.sqlcode, src->sr_serial.int_id);
    if (!pstate->ca.sqlcode)
    {
	if (!(con=(fgw_conntype *) malloc(sizeof(fgw_conntype))))
	    goto badexit2;
	else
	{
	    con->host=NULL;
	    if (!(con->cn_entry.char_id=fgw_strcpy(cname)))
		goto badexit;
	    if (host && cname!=host && !(con->host=fgw_strcpy(host)))
		goto badexit1;
	    con->cn_entry.signature=pstate->signature;
	    con->source=src;
	    con->refcnt=0;
	    con->state=1;
	    con->private=private;
	    fgw_newentry(con, &connlist);
	    src->currcon=con;
	    src->lastcon=con;
	    currsrc=src;
	}
    }
    return;
badexit:
    fgw_tssfree(&sqshead, con->cn_entry.char_id);
badexit1:
    free(con);
badexit2:
    (src->sqd_disconnect)(host, cname, &pstate->ca, private);
    pstate->ca.sqlcode=RC_NOMEM;
}
 
/*
** set current connection
*/
sql_setconnection(pstate, cname, source)
parserstate_t *pstate;
char *cname;
char *source;
{
    fgw_sourcetype *src=NULL;
    fgw_conntype *c=NULL;

    byfill(&pstate->ca, sizeof(ca_t), 0);
    if (cname)
    {
	if (c=fgw_findconn(cname, pstate->signature))
	    src=c->source;
    }
    else if (!source)
	src=currsrc;
    else
	src=fgw_findsource(pstate, source, 1);
    if (src)
    {
	if (src->lastcon!=c)
	{
	    (src->sqd_setconnection)(c? c->host: NULL, cname, &pstate->ca,
				     c? c->private: NULL);
	    if (!(pstate->ca.sqlcode=fromsqlcode(pstate->ca.sqlcode,
						 src->sr_serial.int_id)))
	    {
		src->currcon=c;
		src->lastcon=c;
	    }
	}
	currsrc=src;
    }
    else if (!pstate->ca.sqlcode)
	pstate->ca.sqlcode=status;
}
 
/*
** disconnect from engine
*/
sql_disconnect(pstate, cname, source)
parserstate_t *pstate;
char *cname;
char *source;
{
    fgw_sourcetype *src=NULL;
    fgw_conntype *c=NULL;

    byfill(&pstate->ca, sizeof(ca_t), 0);
    if (cname)
    {
	if (c=fgw_findconn(cname, pstate->signature))
	    src=c->source;
    }
    else if (!source)
	src=currsrc;
    else
	src=fgw_findsource(pstate, source, 0);
    if (src)
    {
	(src->sqd_disconnect)(c? c->host: NULL, cname, &pstate->ca, 
			      c? c->private: NULL);
	if (!(pstate->ca.sqlcode=fromsqlcode(pstate->ca.sqlcode,
					     src->sr_serial.int_id)))
	{
/*
** avoid affecting the current source if at all possible
*/
	    src->currcon=NULL;
	    src->lastcon=(fgw_conntype *) -1;
	    if (c)
		if (c->refcnt)
		    c->state=0;
		else
		{
		    if (c->host && c->host!=c->cn_entry.char_id)
			fgw_tssfree(&sqshead, c->host);
		    fgw_tssfree(&sqshead, c->cn_entry.char_id);
		    fgw_dropentry(c, &connlist);
		}
	}
    }
    else if (!pstate->ca.sqlcode)
	pstate->ca.sqlcode=status;
}

/*
** set temporary connection
*/
sql_setstmtcon(st_p, as, source, pstate)
fgw_stmttype *st_p;
char *as;
char *source;
parserstate_t *pstate;
{
    fgw_sourcetype *src=NULL;

    byfill(st_p->ca, sizeof(ca_t), 0);
    if (as)
    {
	if (st_p->con=fgw_findconn(as, pstate->signature))
	{
	    st_p->con->refcnt++;
	    st_p->source=st_p->con->source;
	}
    }
    else if (source)
	st_p->source=fgw_findsource(pstate, source, 1);
    else
	st_p->source=currsrc;
    if (!st_p->con && !st_p->source)
	st_p->ca->sqlcode=status;
    else if (!(st_p->sqlstmt=(st_p->source->sqd_newstatement)()))
	st_p->ca->sqlcode=RC_NOMEM;
}

/*
** returns current source name
*/
char *sql_getsource()
{
    return currsrc->sr_entry.char_id;
}

/*
** returns current connection name
*/
char *sql_getconnection()
{
    if (currsrc->currcon)
	return currsrc->currcon->cn_entry.char_id;
    else
	return NULL;
}

/*
**  finds a statement
*/
fgw_stmttype *fgw_findstmt(st_id, s)
int st_id, s;
{
    fgw_listentry e;

    e.int_id=st_id;
    e.signature=s;
    return (fgw_stmttype *) fgw_listsearch(&e, &stlist);
}

/*
**  instantiate statement structure
**  FIXME, might not need to instantiate source, connection
*/
fgw_stmttype *sql_newstatement(pstate)
parserstate_t *pstate;
{
    fgw_stmttype *st_n;
    static ca_t ca;

    if ((st_n=(struct fgw_stmt *) malloc(sizeof(struct fgw_stmt)))!=NULL)
    {
	byfill(st_n, sizeof(struct fgw_stmt), 0);
	st_n->width=MINWIDTH;
	if (pstate)
	    st_n->st_entry.signature=pstate->signature;
	else
	    st_n->st_entry.signature=0;
	if (pstate)
	{
	    st_n->ca=&(pstate->ca);
	    st_n->vars=pstate->vars;
	}
	else
	    st_n->ca=&ca;
	fgw_stackinit(&st_n->stack, sizeof(exprstack_t));
	fgw_newentry(st_n, &stlist);
    }
    return st_n;
}

/*
**  free used statement resources
*/
sql_freestatement(st_p)
fgw_stmttype *st_p;
{
    hst_t *v;
    int i;

    if (st_p)
    {
	if (st_p->source)
	    (st_p->source->sqd_freestatement)(st_p, 1);
	if (st_p->formats)
	    fgw_fmtclear(st_p->formats);
	if (st_p->headers)
	    fgw_fmtclear(st_p->headers);
	if (st_p->htmlhead)
	    fgw_tssdrop(&st_p->htmlhead);
	sqt_droppcode(st_p->intovars);
	sqt_droppcode(st_p->aggregates);
	sqt_droppcode(st_p->usingvars);
	fgw_tssdrop(&st_p->usinghead);
	fgw_stackfree(&st_p->stack, NULL);
	if (st_p->con)
	{
	    st_p->con->refcnt--;
/*
**  need to free connection too
*/
	    if (!st_p->con->state && !st_p->con->refcnt)
	    {
		if (st_p->con->host!=st_p->con->cn_entry.char_id)
		    fgw_tssfree(&sqshead, st_p->con->host);
		fgw_tssfree(&sqshead, st_p->con->cn_entry.char_id);
		fgw_dropentry(st_p->con, &connlist);
	    }
	}
	fgw_dropentry(st_p, &stlist);
    }
}

/*
**  close statement for later reuse
*/
sql_closestatement(st_p)
fgw_stmttype *st_p;
{
    hst_t *v;
    int i;

    if (st_p)
    {
	if (st_p->source)
	    (st_p->source->sqd_closestatement)(st_p);
	if (st_p->options & SO_CLRFMT)
	{
	    if (st_p->htmlhead)
		fgw_tssdrop(&st_p->htmlhead);
	    if (st_p->formats)
		fgw_fmtclear(st_p->formats);
	    if (st_p->headers)
		fgw_fmtclear(st_p->headers);
	    st_p->formats=NULL;
	    st_p->headers=NULL;
	    st_p->fmt_type=0;
	}
	if (st_p->options & SO_CLRDST)
	    sqt_droppcode(&st_p->intovars);
	if (st_p->options & SO_CLRAGG)
	    sqt_droppcode(&st_p->aggregates);
	if (st_p->options & SO_CLRVAR)
	    sqt_droppcode(&st_p->usingvars);
    }
}

/*
** free all connections and statements of a give signature
**
** a negative signature means clean all statements and connections
** (necessary for forked children), while a zero signature just closes
** all connections (sufficient for executing a new image)
*/
sql_zapstmt(signature)
int signature;
{
    fgw_stmttype *st_p, *st_f;
    fgw_conntype *cn_p, *cn_f;
    fgw_sourcetype *src;
    ca_t ca;
    hst_t *v;
    int i;

/*
** zap statements
*/
    st_p=(fgw_stmttype *) fgw_listnext(&stlist, NULL);
    if (signature)
	while (st_p)
	{
	    st_f=st_p;
	    st_p=(fgw_stmttype *) fgw_listnext(&stlist, st_p);
	    if (signature<0 || st_f->st_entry.signature==signature)
	    {
		(st_f->source->sqd_freestatement)(st_f, (signature>0));
		if (st_f->formats)
		    fgw_fmtclear(st_f->formats);
		if (st_f->headers)
		    fgw_fmtclear(st_f->headers);
		if (st_f->htmlhead)
		    fgw_tssdrop(&st_f->htmlhead);
		sqt_droppcode(st_p->intovars);
		sqt_droppcode(st_p->aggregates);
		sqt_droppcode(st_p->usingvars);
		fgw_tssdrop(&st_p->usinghead);
		fgw_stackfree(&st_p->stack, NULL);

/* FIXME: may want to just have the statement return SQLNOTFOUND */
		if (signature<0)
		    st_f->curstate=ST_UNINITIALIZED;
		else
		    fgw_dropentry(st_f, &stlist);
	    }
	}
/*
** zap connections
*/
    cn_p=(fgw_conntype *) fgw_listnext(&connlist, NULL);
    while (cn_p)
    {
	cn_f=cn_p;
	cn_p=(fgw_conntype *) fgw_listnext(&connlist, cn_p);
	if (cn_f->cn_entry.signature==signature || signature<=0)
	{
	    src=cn_f->source;
	    if (cn_f==src->currcon)
	    {
		src->currcon=NULL;
		src->lastcon=(fgw_conntype *) -1;
	    }
	    (src->sqd_disconnect)(cn_f->host, cn_f->cn_entry.char_id, &ca,
				  cn_f->private);
	    cn_f->state=0;
	    if (!cn_f->refcnt)
	    {
		if (cn_f->host && cn_f->cn_entry.char_id!=cn_f->host)
			fgw_tssfree(&sqshead, cn_f->host);
		fgw_tssfree(&sqshead, cn_f->cn_entry.char_id);
		fgw_dropentry(cn_f, &connlist);
	    }
	}
    }
}

/*
** set cursor name
** needs to be called after sql_setstmtcon
*/
void sql_setcursor(st_p, curs)
fgw_stmttype *st_p;
char *curs;
{
    (st_p->source->sqd_setcursor)(st_p, curs);
}
 
/*
**  execute a statement
*/
sql_run(i_query, st_p, touch)
char *i_query;
fgw_stmttype *st_p;
int touch;
{
    if (st_p->curstate==ST_UNINITIALIZED)
    {
	sql_prepare(st_p, i_query);
	if (st_p->ca->sqlcode)
	   return;
    }
    if (st_p->curstate==ST_EXECUTABLE)
    {
	if (sqsl_asktouch(touch))
	{
	    sql_immediate(st_p);
	    if (!st_p->ca->sqlcode)
	    {
		st_p->ca->sqlcode=RC_NROWS;
		return;
	    }
	}
	else
	    st_p->ca->sqlcode=RC_UINTR;
    }
}

/*
**  prepare statement
*/
sql_prepare(st_p, query)
fgw_stmttype *st_p;
char *query;
{
    fgw_sourcetype *src=st_p->source;

    if (src->lastcon!=st_p->con)
    {
	(src->sqd_setconnection)(st_p->con? st_p->con->host: NULL,
				 st_p->con? st_p->con->cn_entry.char_id: NULL,
				 st_p->ca);
	if (!(st_p->ca->sqlcode=fromsqlcode(st_p->ca->sqlcode,
					    src->sr_serial.int_id)))
	    src->lastcon=src->currcon;
	else
	    return;
    }
    byfill(st_p->ca, sizeof(ca_t), 0);
    if (query)
	(src->sqd_prepare)(st_p, query);
    else if (st_p)
	st_p->ca->sqlcode=RC_INSID;
    st_p->ca->sqlcode=fromsqlcode(st_p->ca->sqlcode, src->sr_serial.int_id);
}

/*
** executes USING pcode
*/
static int processusing_sql(st_p, src, bind)
fgw_stmttype *st_p;
fgw_sourcetype *src;
int bind;
{
    int rc, i;
    exprstack_t *e;

    if (st_p->usingvars.pcodehead)
    {
	st_p->ca->sqlcode=0;
        if (rc=sqt_execute(&st_p->usingvars, st_p))
            return rc;
	if (!(st_p->options & SO_BOUND))
	{
	    (src->sqd_allocateda)(st_p, st_p->stack.count);
	    if (st_p->ca->sqlcode)
		goto bad_exit;
	}
	for (i=0, e=(exprstack_t *) st_p->stack.stack;
	     i<st_p->stack.count; i++, e++)
	{
	    (src->sqd_bindda)(st_p, i, e->type, e->length,
			      (e->type==CDOUBLETYPE || e->type==CINTTYPE ||
			       e->type==CDATETYPE)? (char *) &e->val.real:
			       e->val.string);
	    if (st_p->ca->sqlcode)
		goto bad_exit;
	}
	fgw_stackdrop(&st_p->stack, st_p->stack.count);
    }
    return 0;
bad_exit:
    fgw_stackdrop(&st_p->stack, st_p->stack.count);
    return fromsqlcode(st_p->ca->sqlcode, src->sr_serial.int_id);
}

/*
**  execute non select statement
*/
sql_immediate(st_p)
fgw_stmttype *st_p;
{
    fgw_sourcetype *src=st_p->source;
    fgw_hstentry *e;
    int i, rc;
    hst_t *v;

    if (src->lastcon!=st_p->con)
    {
	(src->sqd_setconnection)(st_p->con? st_p->con->host: NULL,
				 st_p->con? st_p->con->cn_entry.char_id: NULL,
				 st_p->ca);
	if (st_p->ca->sqlcode)
	    goto badexit;
	src->lastcon=st_p->con;
    }
    if (st_p->ca->sqlcode=processusing_sql(st_p, src, 1))
	return;
    (src->sqd_immediate)(st_p);
/* FIXME: need to remove using expr from stack */
badexit:
    st_p->ca->sqlcode=fromsqlcode(st_p->ca->sqlcode, src->sr_serial.int_id);
}

/*
** moves data from stream to stream
*/
sql_move(st_1, st_2)
fgw_stmttype *st_1, *st_2;
{
    fgw_sourcetype *src1=st_1->source,
		   *src2=st_2->source;
    fgw_hstentry *e;
    exprstack_t *x;
    int i, bind=1, colcount, rc, nrows=0;
    hst_t *v;

/*
** set connection for stmt 1, bind using variables
*/
    if (src1->lastcon!=st_1->con)
    {
	(src1->sqd_setconnection)(st_1->con? st_1->con->host: NULL,
				  st_1->con? st_1->con->cn_entry.char_id: NULL,
				  st_1->ca);
	if (st_1->ca->sqlcode)
	    goto badexit1;
	src1->lastcon=st_1->con;
    }
    if (st_1->ca->sqlcode=processusing_sql(st_1, src1, 1))
	return;
/*
** now process all rows
*/
    for (;;)
    {
/*
** get from source stream
*/
	if (src1->lastcon!=st_1->con)
	{
	    (src1->sqd_setconnection)(st_1->con? st_1->con: NULL,
				      st_1->con? st_1->con->cn_entry.char_id:
				      NULL, st_1->ca);
	    if (st_1->ca->sqlcode)
		goto badexit1;
	    src1->lastcon=st_1->con;
	}

	for (;;)
	{
	    (src1->sqd_nextrow)(st_1);

/* FIXME: cleanup expression stack after USING */
/*
** that's our exit point
*/
	    if (st_1->ca->sqlcode==SQLNOTFOUND)
	    {
		st_1->ca->sqlcode=0;		/* order is important */
		st_2->ca->sqlcode=RC_NROWS;
		st_2->ca->sqlerrd2=nrows;
		return;
	    }
	    else if (st_1->ca->sqlcode)
		goto badexit1;
/*
** process aggregates
*/
	    if (st_1->aggregates.pcodehead)
	    {
		st_1->ca->sqlcode=sqt_execute(&st_1->aggregates, st_1);
		fgw_stackdrop(&st_1->stack, st_1->stack.count);
		if (!st_1->ca->sqlcode)
		    break;
		else if (st_1->ca->sqlcode!=RC_CONTINUE)
		    return;
	    }
	    else
		break;
	}
	if (src2->lastcon!=st_2->con)
	{
	    (src2->sqd_setconnection)(st_2->con? st_2->con->host: NULL, 
				      st_2->con? st_1->con->cn_entry.char_id:
				      NULL, st_2->ca);
	    if (st_2->ca->sqlcode)
		goto badexit2;
	    src2->lastcon=st_2->con;
	}
/*
** bind on target stream if needed, and execute
*/
	if (bind)
	{
	    if (!(st_2->options & SO_BOUND))
	    {
		colcount=(src1->sqd_counttokens)(st_1);
		(src2->sqd_allocateda)(st_2, colcount);
		if (st_2->ca->sqlcode)
		    goto badexit2;
	    }
	    if (colcount!=(src1->sqd_counttokens)(st_1))
	    {
		st_2->ca->sqlcode=RC_BTCNT;
		goto badexit2;
	    }
	    for (i=0; i<colcount; i++)
	    {
		x=sql_nexttoken(i, st_1);
		(src2->sqd_bindda)(st_2, i, x->type, x->length,
				   (x->type==CINTTYPE ||
				   x->type==CDATETYPE ||
				   x->type==CDOUBLETYPE)?
				   (char *) &x->val.intvalue:
				   (char *) x->val.string);
		if (st_2->ca->sqlcode)
		    goto badexit2;
		nrows+=st_2->ca->sqlerrd2;
	    }
	    bind=(!(st_1->options & SO_STATICBUF) || (st_2->options & SO_BUFCNV));
	}
	(src2->sqd_immediate)(st_2);
	if (st_2->ca->sqlcode)
	    goto badexit2;
    }
/*
** one ought to be enough, but for completeness...
*/
badexit1:
    st_1->ca->sqlcode=fromsqlcode(st_1->ca->sqlcode, src1->sr_serial.int_id);
    return;
badexit2:
    st_2->ca->sqlcode=fromsqlcode(st_2->ca->sqlcode, src2->sr_serial.int_id);
    return;
}

/*
**  loads next row
*/
sql_nextrow(st_p)
fgw_stmttype *st_p;
{
    fgw_sourcetype *src=st_p->source;
    fgw_hstentry *e;
    int i, rc;
    hst_t *v;

    if (src->lastcon!=st_p->con)
    {
	(src->sqd_setconnection)(st_p->con? st_p->con->host: NULL,
				 st_p->con? st_p->con->cn_entry.char_id: NULL,
				 st_p->ca);
	if (st_p->ca->sqlcode)
	    goto badexit;
	src->lastcon=st_p->con;
    }
    if (st_p->ca->sqlcode=processusing_sql(st_p, src,
			(st_p->curstate==ST_DECLARED)))
	return;
    for (;;)
    {
	(src->sqd_nextrow)(st_p);

/* FIXME: clean up stack after USING here */
	if (st_p->ca->sqlcode)
	    goto badexit;
/*
** process aggregates
*/
	if (st_p->aggregates.pcodehead)
	{
	    st_p->ca->sqlcode=sqt_execute(&st_p->aggregates, st_p);
	    fgw_stackdrop(&st_p->stack, st_p->stack.count);
	    if (!st_p->ca->sqlcode)
		break;
	    else if (st_p->ca->sqlcode!=RC_CONTINUE)
		return;
	}
	else
	    break;
    }
/*
** stores values into vars, if needs be the case
*/
    if (st_p->intovars.pcodehead)
    {
        int fld_id=0;
        exprstack_t *e, *into;

        if (st_p->ca->sqlcode=sqt_execute(&st_p->intovars, st_p))
        {
	    fgw_stackdrop(&st_p->stack, st_p->stack.count);
            return;
	}
	into=(exprstack_t *) st_p->stack.stack;
        while ((fld_id<st_p->stack.count) && (!status) &&
                (e=sql_nexttoken(fld_id++, st_p)))
            xpr_setvar(st_p->vars, e, (into++)->val.identifier);
	fgw_stackdrop(&st_p->stack, st_p->stack.count);
    }
badexit:
    st_p->ca->sqlcode=fromsqlcode(st_p->ca->sqlcode, src->sr_serial.int_id);
}

/*
** returns next field in buffer
*/
exprstack_t *sql_nexttoken(field, st_p)
int field;
fgw_stmttype *st_p;
{
    fgw_sourcetype *src=st_p->source;
    exprstack_t *e;

    e=(src->sqd_nexttoken)(field, st_p);
    st_p->ca->sqlcode=fromsqlcode(st_p->ca->sqlcode, src->sr_serial.int_id);
    if (e && e->length<0)
	if (e->type==CINTTYPE || e->type==CDOUBLETYPE)
	    rsetnull(e->type, (char *) &e->val.real);
	else
	    return &nullexpr;
    return e;
}

/*
** returns error message string
*/
sql_errmsg(e, s, m, l)
int e, s;
char *m;
int l;
{
    fgw_listentry le, *lf;
    fgw_sourcetype *src;

    le.int_id=s;
    le.signature=0;
    if (lf=fgw_listsearch(&le, &srcser))
    {
	src=(fgw_sourcetype *) (lf-1);		/* FIXME a hack */
	if (src->sqd_errmsg)
	{
	    (src->sqd_errmsg)(e, m, l);
	    return;
	}
    }
    sprintf(m, "Unknown source %i, error %i", s, e);
}
