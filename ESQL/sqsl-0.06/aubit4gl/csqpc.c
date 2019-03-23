/*
	CSQPC.c  -  SQSL interpreter outer layer

	The 4glWorks application framework
	The Structured Query Scripting Language
	Copyright (C) 1992-2009 Marco Greco (marco@4glworks.com)

	Initial release: Mar 00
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

#include <errno.h>
#include <math.h>
#include <ctype.h>
/* #include <pwd.h> */
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include <unistd.h>

#include <locator.h>
#include <sqlca.h>
#include "ccmnc.h"
#include "chstc.h"
#include "csqoc.h"
#include "csqpc.h"
#include "csqrc.h"
#include "csqxc.h"
#include "csqsc.h"

#define BUFSIZE	32768
#define CHARSIZE 32767

extern int fgw_sqlexec();
static int signature=0;

/*
**  preprocessor (expansion, comments, and statement breakup)
*/
int fgw_sqlexec(i_query, i_size, def_fd, flags, width, vars, txtvar)
char *i_query;
int i_size, def_fd, flags, width;
loc_t *vars, *txtvar;
{
    parserstate_t state;		/* passed in bulk to yyparse */
    int expstart=-1;			/* expansion start & end */
    int expend=-1;			/* (used to optimize while loops */
    int lastcode=0;			/* sql error */
    int expstate=1;			/* expansion (dis)abilitation */
    int innerloop;

    byfill(&state, sizeof(parserstate_t), 0);
    state.i_query=i_query;
    state.i_size=i_size;

    state.vars=vars;

    if (lastcode=sqs_init(flags & K_connection))
	return lastcode;
/*
** initialize variables and signature
** FIXME: improper use of K_preserve, or tampering with hash might
** cause a connection and statement memory leak
*/
    if ((flags & K_preserve) && !fgw_testhash(vars))
    {
	fgw_hstentry *e;
	long dummy;

/*
** find private node
*/
	e=fgw_hstget(vars, 0, "\377private", &dummy);
	if (e && e->type==T_HASH)
	{
	    hst_t private=e->magic;
/*
** restore signature
*/
	    e=fgw_hstget(vars, private, "signature", &dummy);
	    if (e && e->type==CINTTYPE)
	    {
		state.signature=*(int *) &(e->entry);
/*
** current connection if any
*/
		e=fgw_hstget(vars, private, "connection", &dummy);
		if (e && e->type==CSTRINGTYPE)
		    sql_setconnection(&state, &e->entry, NULL);
		else
		{
		    e=fgw_hstget(vars, private, "source", &dummy);
		    if (e && e->type==CSTRINGTYPE)
			sql_setconnection(&state, NULL, &e->entry);
		}
/*
** stream
*/
		state.ca.sqlcode=0;
	        e=fgw_hstget(vars, private, "stream", &dummy);
		if (e && e->type==CINTTYPE)
		    state.curr_fd=fgw_findfd(*(int *) &(e->entry),
					     state.signature);
/*
** and output width
*/
	        e=fgw_hstget(vars, private, "width", &dummy);
		if (e && e->type==CINTTYPE)
		    state.width=*(int *) &(e->entry);
	    }
	    fgw_hstidxdrop(vars, private, -1);
	}
    }
    else
	sql_setconnection(&state, NULL, "ifmx");
    if (!state.signature)
    {
	fgw_locatehash(vars, 32);
	state.signature=++signature;
    }

    state.error_cont=flags & K_errorcont;
    state.verbose=flags & K_verbose;
    state.isbatch=(flags & K_isbatch? -1: 1);
    state.html=flags & K_html;
    state.quit=flags & K_quit;
/*
**  touch is true if dml+ddl allowed & no user confirmation required
**	     null if user confirmation required
**	     false if only selects allowed
*/
    state.touch=flags & (K_dml+K_noconf);
    if (state.touch==K_dml && !state.isbatch)
	rsetnull(CINTTYPE, &state.touch);
    else if (state.touch!=K_dml+K_noconf)
	state.touch=0;

    if (state.width<MINWIDTH)
	state.width=width;
    state.def_fd=fgw_findfd(def_fd, 0);
    if (!state.curr_fd)
	state.curr_fd=state.def_fd;
    state.txtvar=txtvar;
    fgw_locatetext(state.txtvar);
    sql_openfile(state.txtvar, state.def_fd);
    fgw_stackinit(&state.exprlist, sizeof(exprstack_t));
    fgw_stackinit(&state.control, sizeof(controlstack_t));
    sql_parserinit(&state);
    while (state.phase1.input_char<state.i_size)
    {
/*
**  this ought to be part of the fork() code, but doesn't do any harm here
**
**  for children, we have to cut down on verbage & disallow interactive
**  expansions
*/
	if (state.verbose && fgw_ischild())
	{
	    state.verbose=0;
	    state.isbatch=-1;
	}
	if (expend<state.phase1.stmt_start ||
	    expstart>state.phase1.output_buffer_len)
	{
	    expstart=-1;
	    expend=-1;
	}
	else if (expend<state.phase1.output_buffer_len)
	    expend-=state.phase1.output_buffer_len;
	else if (expstart<state.phase1.stmt_start)
	    expstart=state.phase1.stmt_start;
/*
**  fire expansion
*/
	{
	    int r, ip, s, e, l;
	    char txt[CHARSIZE];		/* FIXME: fixed length buffer */
	    controlstack_t *c;

	    r=fgw_sqlexplode(state.i_query,
			     state.i_size, state.vars, state.verbose,
			     (state.control.count?
				(c=(controlstack_t *)
				   fgw_stackpeek(&state.control),
				     c->state>S_DISABLED):
				   (expstate? state.isbatch: 0)),
			     state.phase1.input_char+1, &ip, &txt,
			     &s, &e, sizeof(txt));
/*
** error in expansion? abort
*/
	    if (r!=0)
	    {
		lastcode=r;
		goto bad_exit;
	    }
/*
** resize output buffer
*/
	    if (state.o_size<
		(risnull(CINTTYPE, (char *) &s)? 0: e-s)+strlen(txt)+2)
	    {
		char *newbuf;

		newbuf=realloc(state.o_query, state.o_size+BUFSIZE);
		if (!newbuf)
		{
		     lastcode=RC_NOMEM;
		     goto bad_exit;
		}
		state.o_query=newbuf;
		state.o_size+=BUFSIZE;
	    }
/*
** finally, copy strings
*/
	    if (!risnull(CINTTYPE, (char *) &s) && (l=e-s+1))
	    {
		fgw_move(state.o_query+state.phase1.output_buffer_len,
		       state.i_query+s-1, l);
		state.phase1.output_buffer_len+=l;
		*(state.o_query+state.phase1.output_buffer_len)='\0';
	    }
	    if (l=strlen(txt))
	    {
		if (expstart<state.phase1.stmt_start)
		{
		    expstart=state.phase1.output_buffer_len;
		    state.phase1.prev_input_char=state.phase1.input_char;
		}
		strcpy(state.o_query+state.phase1.output_buffer_len, txt);
		state.phase1.output_buffer_len+=l;
		expend=state.phase1.output_buffer_len;
	    }
	    if (risnull(CINTTYPE, (char *) &ip))
		state.phase1.input_char=state.i_size;
	    else
		state.phase1.input_char=ip-1;
	}
	innerloop=state.phase1.output_buffer_len;
	while (innerloop)
	{
	    int foundstmt=0;
	    char *c, *c1, *r, *s;

		state.prevphase1=state.phase1;
	    state.phase1.next_stmt_start=state.phase1.stmt_start;
/*
**  identify the next statement, cleaning comments in the way
*/
	    while (state.phase1.next_stmt_start<state.phase1.output_buffer_len &&
		   !foundstmt)
	    {
		if (!(c=strpbrk(state.o_query+state.phase1.next_stmt_start,
				"{-\\\"\';")))
		{
		    state.phase1.next_stmt_start=state.phase1.output_buffer_len;
		    break;
		}
		state.phase1.next_stmt_start=(int) (c-state.o_query)+1;
		c1=c+1;
/*
**  found it!
*/
		if (*c==';')
		{
		    *c='\0';
		    foundstmt=1;
		    break;
		}
/*
**  found something, but not enough chars to see what it is
**  will postpone till more chars available
*/
		else if (state.phase1.next_stmt_start>=
			 state.phase1.output_buffer_len)
		{
		    state.phase1.next_stmt_start--;
		    break;
		}
/*
** comments
*/
		else if (*c=='-' && *c1=='-')
		    s="\n";
		else if (*c=='{')
		    s="}";
/*
**  skip escaped chars
*/
		else if (*c=='\\')
		{
		    state.phase1.next_stmt_start++;
		    continue;
		}
/*
**  quotes
*/
		else if (*c=='\'')
		    s="\'\\";
	        else if (*c=='\"')
		    s="\"\\";
/*
** not interesting
*/
		else
		    continue;
		r=state.o_query+state.phase1.next_stmt_start;
/*
**  find the other side of the comment or quote
*/
		while (c=strpbrk(r, s))
		{
		    if (*c!='\\')
			break;
		    else if (!*(c+1))
		    {
			c=NULL;
			break;
		    }
		    else
			r=c+1;
		}
/*
**  the other side not found
*/
		if (!c)
		{
/*
**  and there is nothing else to expand -- syntax error
*/
		    if (state.phase1.input_char==state.i_size)
		    {
			lastcode=-201;
			goto bad_exit;
		    }
/*
**  well, we'll start from scratch next time around
*/
		    state.phase1.next_stmt_start--;
		    break;
		}
/*
** found end of comment or quote, can now resume looking for statement end
*/
		state.phase1.next_stmt_start=c-state.o_query+1;
	    }
/*
**  test for the interrupt key every so often
*/
	    if (int_flag)
	    {
		lastcode=RC_UINTR;
		goto bad_exit;
	    }
/*
**  process statement
*/
	    if (state.phase1.input_char==state.i_size || foundstmt)
	    {
		state.parseroptions=0;
		if (!(state.phase1.stmt_start>expend ||
		     (foundstmt && expstart>=state.phase1.next_stmt_start)))
		    state.states|=PS_INSIDEEXPANSION;
		else
		    state.states&=~PS_INSIDEEXPANSION;
		lastcode=sql_parser(&state);
/*
**  stored procedures and control statements require that statements be
**  concatenated by semicolons, so undo string termination
*/
		if (foundstmt)
		    *state.ibufe=';';
/*
**  terminate output buffer again - just in case we are looping back
*/
		*(state.o_query+state.phase1.output_buffer_len)='\0';
		switch(lastcode)
		{
		  case RC_NROWS:
		    if (state.verbose)
		    	sqsl_numrows(state.ca.sqlerrd2);
		  case SQLNOTFOUND:
		    lastcode=0;
		  case 0:
		    break;
		  case RC_EXIT:
		    lastcode=0;
		  default:
		    goto bad_exit;
		}
/*
**  remove processed statements from ouput buffer
*/
		if (!state.control.count)
		{
		    if (state.phase1.next_stmt_start>=state.o_size)
		    {
			state.phase1.output_buffer_len=0;
			state.phase1.next_stmt_start=0;
			expstart=0;
			expend=0;
		    }
		    else
		    {
			strcpy(state.o_query,
			       state.o_query+state.phase1.next_stmt_start);
			state.phase1.output_buffer_len-=
			    state.phase1.next_stmt_start;
			state.phase1.next_stmt_start=0;
		    }
		}
/*
** no initialization of prevphase1 as for now the byfill on state is enough
*/
/*		state.prevphase1=state.phase1;
*/
/*
**  skip to next statement
*/
		state.phase1.stmt_start=state.phase1.next_stmt_start;
	    }
	    innerloop=(state.phase1.stmt_start<state.phase1.output_buffer_len) &&
		      (state.phase1.input_char==state.i_size || foundstmt);
	}
    }
/*
** non terminated loops are an error
*/
    if (state.control.count)
	lastcode=-201;
bad_exit:
/*
** close output streams
*/
    while (state.control.count>state.forkbase)
    {
	controlstack_t *c;

	c=(controlstack_t *) fgw_stackpop(&state.control);
	if (c->curr_fd && c->curr_fd!=(fgw_fdesc *) -1 &&
	    !(--(c->curr_fd->fd_refcount)))
	{
	    sql_flush(state.txtvar, 1);
	    if (c->curr_fd->fd_entry.signature>0)
		fgw_fdclose(c->curr_fd);
	    if (c->curr_fd==state.curr_fd)
		state.curr_fd=NULL;
	}
/*
** and free FOREACH prepared statements, while we are at it
*/
	if (c->stmt)
	    if (c->stmt->st_entry.signature>0)
		sql_freestatement(c->stmt);
	    else
		c->stmt->refcnt--;
    }
/*
** save stream, statement and connection info, if required
*/
    if (state.curr_fd && state.curr_fd!=(fgw_fdesc *) -1)
	sql_flush(state.txtvar, 1);
    if ((flags & K_preserve) && !fgw_ischild())
    {
	hst_t private;

	private=fgw_hstaddnode(vars, 0, "\377private", 8);
	fgw_hstadd(vars, private, "signature", CINTTYPE, 0,
		   &state.signature);
	if (state.curr_fd!=state.def_fd &&
	    state.curr_fd!=(fgw_fdesc *) -1)
	    fgw_hstadd(vars, private, "stream", CINTTYPE, 0,
		       &state.curr_fd->fd_entry.int_id);
	fgw_hstadd(vars, private, "width", CINTTYPE, 0, &state.width);
	if (sql_getconnection())
	    fgw_hstadd(vars, private, "connection", CSTRINGTYPE, 0,
		       sql_getconnection());
	if (sql_getsource())
	    fgw_hstadd(vars, private, "source", CSTRINGTYPE, 0,
		       sql_getsource());
    }
/*
** or free them now
*/
    else
    {
	sql_zapstmt(state.signature);
	sql_zapstmt(state.signature | SS_INTERNAL);
	fgw_zapfd(state.signature);
	fgw_zapfd(state.signature | SS_INTERNAL);
    }
    fgw_stackfree(&state.control, NULL);
    fgw_stackfree(&state.exprlist, NULL);
    fgw_tssdrop(&state.exphead);
    sql_parserfree(&state);
    if (state.o_query)
	free(state.o_query);
    if (lastcode && strlen(state.errorlog))
    {
	fgw_fdesc *fd;
	char errmsg[80];

	sqsl_getmessage(lastcode, (char *) errmsg, sizeof(errmsg));
	if (fd=fgw_fileopen(&state.errorlog, "a"))
	{
	    fgw_fdwrite(fd, errmsg, strlen(errmsg));
	    fgw_fdwrite(fd, "\n", 1);
	    (void) fgw_fdclose(fd);
	}
    }
    if (fgw_ischild())
	exit(fgw_ischild() & 0x7f);
    if (!lastcode && state.states & PS_DONEDISPLAY)
	SETNULLINT((char *) &lastcode)
    return lastcode;
}

/*
** evaluate assignment expression
*/
int fgw_evalassign(instr, vars)
char *instr;
loc_t *vars;
{
    parserstate_t state;		/* passed in bulk to yyparse */
    int rc;

    byfill(&state, sizeof(parserstate_t), 0);
    state.vars=vars;
    state.o_query=instr;
    state.phase1.output_buffer_len=strlen(instr);
    state.parseroptions=VASONLY;
    fgw_stackinit(&state.exprlist, sizeof(exprstack_t));
    sql_parserinit(&state);
    rc=sql_parser(&state);
    if (state.o_query+strlen(instr)!=state.ibufp)
	rc=-201;
    fgw_stackfree(&state.exprlist, NULL);
    fgw_tssdrop(&state.exphead);
    sql_parserfree(&state);
    return rc;
}

/*
** release script resources
*/
void fgw_sqlrelease(vars)
loc_t *vars;
{
    if (!fgw_testhash(vars))
    {
	fgw_hstentry *e;
	long dummy;

/*
** find private node and signature
*/
	e=fgw_hstget(vars, 0, "\377private", &dummy);
	if (e && e->type==T_HASH)
	{
	    e=fgw_hstget(vars, e->magic, "signature", &dummy);
	    if (e && e->type==CINTTYPE)
	    {
/*
** free statement and stream resources (all streams will have been 
** flushed on exit from sql_execute()
*/
		sql_zapstmt(*(int *) &(e->entry));
		sql_zapstmt(*(int *) &(e->entry)) | SS_INTERNAL;
		fgw_zapfd(*(int *) &(e->entry));
		fgw_zapfd(*(int *) &(e->entry) | SS_INTERNAL);
	    }
	}
    }
}
