/*
	CLDDC.c  -  SQSL stream input functions, delimited pattern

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
	Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307 USA
*/

/* FIXME: oversimplified
   - we only handle escapes against newlines, not delimiters
   - we require the final terminator (but then again, we don't know how many
     columns we're loading against, so no easy way to make a choice
   - don't check that rows have the same number of fields (rely on the source
     to complain...)
*/

#include <errno.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <sqlca.h>
#include <sqltypes.h>
#include "ccmnc.h"
#include "cfioc.h"
#include "csqrc.h"
#include "csqsc.h"

static void ldd_setconnection();
static void ldd_freestatement();
static void ldd_prepare();
static void ldd_nextrow();
static exprstack_t *ldd_nexttoken();
static int ldd_counttokens();

typedef struct fgw_stream
{
    fgw_fdesc *stream;		/* file handle to above */
    exprstack_t *exprlist;	/* stack containing one row of data */
    int type;
    char del, esc;
} fgw_streamtype;

/*
** this source doesn't go in the source list, can't be used directly,
** so NULLs are OK in most places
*/
static fgw_sourcetype lddsrc = {
    { NULL },			/* some c don't like empty initializer
				   lists */
    { NULL }, 
    SO_SRCFLG,
    NULL,
    { 0 },			/* ditto */
    NULL,			/* there's only the default connection */
    NULL,			/* just to fool the dynamic loader code.... */
    NULL,
    ldd_setconnection,		/* this just to be on the safe side */
    NULL,
    NULL,
    ldd_freestatement,
    NULL,
    NULL,
    ldd_prepare,
    NULL,
    NULL,
    NULL,
    ldd_nextrow,
    ldd_nexttoken,
    ldd_counttokens,
    NULL
};

/*
** just in case the dynamic loader code erroneusly decides to set a connection
*/
static void ldd_setconnection(host, name, ca, private)
char *host, name;
ca_t *ca;
char *private;
{
}

/*
**  instantiate stmt structure
*/
int ldd_newstatement(st, d, e, t)
fgw_stmttype *st;
char *d, *e;
int t;
{
    fgw_streamtype *st_p;
 
    if ((st_p=(fgw_streamtype *) malloc(sizeof(fgw_streamtype)))!=NULL)
    {
	byfill(st_p, sizeof(fgw_streamtype), 0);
	st->sqlstmt=st_p;
	st->source=&lddsrc;
	if (*d)
	    st_p->del=*d;
	if (*e)
	    st_p->esc=*e;
	st_p->type=t;
	return 0;
    }
    return RC_NOMEM;
}

/*
**  free used resources
*/
static void ldd_freestatement(st, clean)
fgw_stmttype *st;
int clean;
{
    fgw_streamtype *st_p;
    int nr, dummy;

    if (st && (st_p=(fgw_streamtype *) st->sqlstmt))
    {
	if (st_p->exprlist)
	    free(st_p->exprlist);
	if (st_p->stream && st_p->stream->fd_entry.signature>0)
	    fgw_fdclose(st_p->stream);
    }
}

/*
**  opens stream
*/
static void ldd_prepare(st, query)
fgw_stmttype *st;
char *query;
{
    int r;
    int nr, dummy;
    fgw_streamtype *st_p;

    if (st && st->curstate==ST_UNINITIALIZED &&
        (st_p=(fgw_streamtype *) st->sqlstmt))
    {
	byfill(st->ca, sizeof(ca_t), 0);
	if (!st_p->stream)
	{
	    switch (st_p->type)
	    {
	      case 0:
		st_p->stream=fgw_fileopen(query, "r");
		break;
	      case -1:
		st_p->stream=fgw_pipeopen(query, "r");
		break;
	      default:
		st_p->stream=fgw_findfd(st_p->type, -st->st_entry.signature);

	    }
	    if (st_p->stream)
	    {
		if (!st_p->stream->fd_entry.signature)
		    st_p->stream->fd_entry.signature=st->st_entry.signature;
	    }
	    else
	    {
		st->ca->sqlcode=errno;
		return;
	    }
	}
	st->curstate=ST_DECLARED;
    }
    else if (st)
        st->ca->sqlcode=RC_INSID;
}

/*
**  loads next line from stream
*/
static void ldd_nextrow(st)
fgw_stmttype *st;
{
    fgw_streamtype *st_p;
    fgw_fdesc *fd_p;
    char *p, *buf;
    int l, s;
    int cnt, i, r;
    exprstack_t *e;

    if (!st)
	return;
    else if (!(st_p=(fgw_streamtype *) st->sqlstmt))
    {
	st->ca->sqlcode=RC_INSID;
	return;
    }
    else if (st->curstate<ST_DECLARED)
    {
	st->ca->sqlcode=RC_NDECL;
	return;
    }
    byfill(st->ca, sizeof(st->ca), 0);
/*
** needs buffer & field description
*/
    fd_p=st_p->stream;
    fd_p->fd_linelen=0;		/* automatic reallocation */
/*
** get rid of previous row
** FIXME: need proper length stored somewhere
*/
    if (st_p->exprlist)
    {
	e=st_p->exprlist+st_p->exprlist->count-1;
/* have to take into account delimiter + lf */
	s=2+strlen(e->val.string)+(e->val.string-fd_p->fd_buf);
	fd_p->fd_buflen-=s;
	fgw_move(fd_p->fd_buf, fd_p->fd_buf+s, fd_p->fd_buflen+1);
    }
    else
	st->curstate=ST_NEWLYOPENED;
/*
** external loop
*/
    for (;;)
    {
/*
** look for lf
*/
	if (fd_p->fd_buflen)
	{
/*
** get rid of lf
*/
	    if (p=strchr(fd_p->fd_buf, '\n'))
	    {
		while (*p=='\r' || *p=='\n')
		    p--;
/*
** if delimiter, we're done
*/
		if (*p==st_p->del)
		{
		    *++p=0;
/*
** we have to allocate it first & count the fields
*/
		    if (!st_p->exprlist)
		    {
			p=fd_p->fd_buf;
			cnt=0;
			while (*p)
			    if (*p++==st_p->del)
				cnt++;
			if (!(st_p->exprlist=(exprstack_t *)
				malloc(sizeof(exprstack_t)*cnt)))
			{
			    st->ca->sqlcode=RC_NOMEM;
			    return;
			}
			st_p->exprlist->count=cnt;
/*
** set the type
*/
			for (i=cnt, e=st_p->exprlist; i; i--, e++)
			{
			    e->type=CSTRINGTYPE;
			    e->length=0;
			}
		    }
/*
** now fix pointers & lengths
*/
		    p=fd_p->fd_buf;
		    buf=p;
		    for (i=0, e=st_p->exprlist; i<st_p->exprlist->count; i++, e++)
		    {
			for (; p; p++)
			    if (*p==st_p->del)
			    {
				*p++='\0';
				break;
			    }
/*
** FIXME: need to properly handle mismatching # of cols
*/
			e->val.string=buf;
			buf=p;
		    }
/*
** we're done
*/
		    return;
		}
/*
** if escape, then haven't finished yet....
*/
		else if (*p==st_p->esc)
		{
		    strcpy(p, p+1);
		    fd_p->fd_buflen--;
		}
	    }
	    
	}
/*
** need to read some more & maybe realloc buffer
*/
	if ((r=fgw_fdread(st_p->stream))>0)
	    st->curstate=ST_OPENED;
	else if (r<0)
	{
	    st->ca->sqlcode=errno;
	    return;
	}
/*
** haven't read anything, we're done
*/
	else
	{
	    st->ca->sqlcode=SQLNOTFOUND;
	    return;
	}
    }
}

/*
** returns next field in stream buffer
*/
static exprstack_t *ldd_nexttoken(field, st_p)
int field;
fgw_stmttype *st_p;
{
    exprstack_t *e;

    if (field>=((fgw_streamtype *) st_p->sqlstmt)->exprlist->count)
	return NULL;
    e=((fgw_streamtype *) st_p->sqlstmt)->exprlist+field;
    if (!*e->val.string)
	e->length=-1;
    else
    {
	e->length=0;
/*
 * "\ " is empty non null string
 */
	if (*e->val.string==((fgw_streamtype *) st_p->sqlstmt)->esc &&
	    *(e->val.string+1)==' ' &&
	    !*(e->val.string+2))
	    *e->val.string='\0';
    }
    return e;
}

/*
** returns field count in stream buffer
*/
static int ldd_counttokens(st_p)
fgw_stmttype *st_p;
{
    return ((fgw_streamtype *) st_p->sqlstmt)->exprlist->count;
}
