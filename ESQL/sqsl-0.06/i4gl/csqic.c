/*
	CSQIC.c  -  SQSL interpreter 4gl interface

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

#include <string.h>
#include <locator.h>

#include "ccmpc.h"
#include "ccmnc.h"
#include "csqpc.h"
#include "csqrc.h"

extern int sql_parser();
extern int fgw_sqlexec();

/*
** sql_execute entry point
*/
int FGLGLOB(sql_execute)(nargs)
int nargs;
{
    char *i_query;
    int def_fd, flags, width;
    loc_t vars;
    LOC_T(txtvar)

    POPLOCATOR(txtvar)
    popint(&width);
    popint(&flags);
    popint(&def_fd);
    byfill(&vars, sizeof(loc_t), 0);
    if (!(i_query=fgw_popquote()))
	retint(RC_NOMEM);
    else
    {
	retint(fgw_sqlexec(i_query, strlen(i_query)+1, def_fd, flags&~K_preserve, 
			   width, &vars, txtvar));
	free(i_query);
	RESTORELOCATOR(txtvar)
    }
    return(1);
}

/*
** sql_execute2 entry point
*/
int FGLGLOB(sql_execute2)(nargs)
int nargs;
{
    LOC_T(i_query)
    int def_fd, flags, width;
    LOC_T(vars)
    LOC_T(txtvar)
    char *query;
    int qsize;

    POPLOCATOR(txtvar)
    POPLOCATOR(vars)
    popint(&width);
    popint(&flags);
    popint(&def_fd);
    POPLOCATOR(i_query)
    if (i_query->loc_type!=SQLTEXT || i_query->loc_loctype!=LOCMEMORY)
    {
	retint(FGW_EINVAL);
	return(1);
    }
    else if (!i_query->loc_buffer || !i_query->loc_size ||
	     i_query->loc_indicator)
    {
	query=" ";
	qsize=1;
    }
    else
    {
	query=i_query->loc_buffer;
	qsize=i_query->loc_size;
    }
    retint(fgw_sqlexec(query, qsize, def_fd, flags, width, vars, txtvar));
    RESTORELOCATOR(txtvar)
    RESTORELOCATOR(vars)
    return(1);
}

/*
** parses an inline expression, returns index of first invalid char
*/
int FGLGLOB(sql_evalexpr)(nargs)
int nargs;
{
    parserstate_t state;                /* passed in bulk to yyparse */
    char *buf, *r, cbuf[30];
    int s, e, l;
    exprstack_t *exprlist;
    LOC_T(vars)
 
    byfill(&state, sizeof(parserstate_t), 0);
    POPLOCATOR(vars)
    state.vars=vars;
    popint(&e);
    popint(&s);
    buf=fgw_popquote();
    l=strlen(buf);
/*
** only parse if we have a proper string, start & end
*/
    if (buf && s>0 && s<=l && s<=e)
    {
/*
** adjust string start & zero terminate end
*/
	state.o_query=buf+s-1;
	if (e>l)
	    e=l;
	*(buf+e)='\0';
	state.phase1.output_buffer_len=s-e+1;
	state.parseroptions=EXPRONLY;
	fgw_stackinit(&state.exprlist, sizeof(exprstack_t));
/*
** do the parsing & pop the result
*/
	if (status=sql_parser(&state))
	    retquote("");
	else
	{
	    exprlist=(exprstack_t *) fgw_stackpop(&state.exprlist);
	    switch (exprlist->type)
	    {
#ifndef A4GL
	      case CDTIMETYPE:
		retdtime(exprlist->val.datetime);
		break;
	      case CINVTYPE:
		retinv(exprlist->val.interval);
		break;
	      case CDECIMALTYPE:
	      case CMONEYTYPE:
		retdec(exprlist->val.decimal);
		break;
#endif
	      case CDOUBLETYPE:
		retdub(&exprlist->val.real);
		break;
	      case CINTTYPE:
		retint(exprlist->val.intvalue);
		break;
	      case CDATETYPE:
		retdate(exprlist->val.intvalue);
		break;
	      case FGWBYTETYPE:
		retquote("");
		break;
	      default:
#ifdef A4GL
		retquote(xpr_tostring(exprlist, &cbuf, NULL));
#else
		retquote(exprlist->val.string);
#endif
	    }
/*
** work out next character
*/
	    s=(int) (state.ibufp-buf)+1;
	}
	free(buf);
    }
    else
	retquote("");
    retint(s);
    fgw_stackfree(&state.exprlist, NULL);
    fgw_tssdrop(&state.exphead);
    RESTORELOCATOR(vars)
    return(2);
}

/*
** returns first variable name, continuation from char buffer
*/
int FGLGLOB(sql_getvar)(nargs)
int nargs;
{
    parserstate_t state;                /* passed in bulk to yyparse */
    char *buf, *r;
    int s, e, l;
    exprstack_t *exprlist;
    LOC_T(vars)

    byfill(&state, sizeof(parserstate_t), 0);
    POPLOCATOR(vars)
    state.vars=vars;
    popint(&e);
    popint(&s);
    buf=fgw_popquote();
    l=strlen(buf);
/*
** only parse if we have a proper string, start & end
*/
    if (buf && s>0 && s<=l && s<=e)
    {
/*
** adjust string start & zero terminate end
*/
	state.o_query=buf+s-1;
	if (e>l)
	    e=l;
	*(buf+e)='\0';
	state.phase1.output_buffer_len=s-e+1;
	state.parseroptions=VARONLY;
	fgw_stackinit(&state.exprlist, sizeof(exprstack_t));
/*
** do the parsing & pop the result
*/
	if (status=sql_parser(&state))
	    retint(0);
	else
	{
	    exprlist=(exprstack_t *) fgw_stackpop(&state.exprlist);
	    retint(xpr_toint(exprlist, NULL));
/*
** work out next character
*/
	    s=(int) (state.ibufp-buf)+1;
	}
	free(buf);
    }
    else
	retint(0);
    retint(s);
    fgw_stackfree(&state.exprlist, NULL);
    fgw_tssdrop(&state.exphead);
    RESTORELOCATOR(vars)
    return(2);
}

/*
** assigns an inline expression to a variable,
** returns index of first invalid char
*/
int FGLGLOB(sql_evalassign)(nargs)
int nargs;
{
    parserstate_t state;                /* passed in bulk to yyparse */
    char *buf, *r, cbuf[30];
    int s, e, l;
    exprstack_t *exprlist;
    LOC_T(vars)
 
    byfill(&state, sizeof(parserstate_t), 0);
    POPLOCATOR(vars)
    state.vars=vars;
    popint(&e);
    popint(&s);
    buf=fgw_popquote();
    l=strlen(buf);
/*
** only parse if we have a proper string, start & end
*/
    if (buf && s>0 && s<=l && s<=e)
    {
/*
** adjust string start & zero terminate end
*/
	state.o_query=buf+s-1;
	if (e>l)
	    e=l;
	*(buf+e)='\0';
	state.phase1.output_buffer_len=s-e+1;
	state.parseroptions=VASONLY;
	fgw_stackinit(&state.exprlist, sizeof(exprstack_t));
/*
** do the parsing & pop the result
*/
	if (status=sql_parser(&state))
	    retquote("");
	else
	{
/*
** work out next character
*/
	    s=(int) (state.ibufp-buf)+1;
	}
	free(buf);
    }
    else
	status=-1;
    retint(s);
    fgw_stackfree(&state.exprlist, NULL);
    fgw_tssdrop(&state.exphead);
    RESTORELOCATOR(vars)
    return(1);
}

/*
** frees script resources
*/
int FGLGLOB(sql_release)(nargs)
int nargs;
{
    LOC_T(vars)

    POPLOCATOR(vars)
    fgw_sqlrelease(vars);
    RESTORELOCATOR(vars)
    return(0);
}

/*
** returns appropriate error message string
*/
int FGLGLOB(sql_message)(nargs)
int nargs;
{
    int e;
    char b[80];

    popint(&e);
    sqsl_getmessage(e, &b, 80);
    retquote(b);
    return(1);
}

/*
** set default source /default connection (rather than current)
*/
int FGLGLOB(sql_sourceinit)(nargs)
int nargs;
{
    parserstate_t state;

    byfill(&state, sizeof(parserstate_t), 0);
    sqs_init(1);
    sql_setconnection(&state, NULL, "ifmx");
    return 0;
}

/*
** instantiates dynamic sql query
*/
int FGLGLOB(sql_open)(nargs)
int nargs;
{
    char *buf;
    fgw_stmttype *stmt;
    int s;

    SETNULLINT((char *) &s)
    if (!(buf=fgw_popquote()))
    {
	status=RC_NOMEM;
	goto badexit;
    }
    if (!(stmt=(fgw_stmttype *) sql_newstatement(NULL, 1)))
    {
	status=RC_NOMEM;
	goto badexit;
    }
    sql_setstmtcon(stmt, NULL, NULL, NULL);

    sql_prepare(stmt, buf);
    if (status=stmt->ca->sqlcode)
	sql_freestatement(stmt);
    else
	s=stmt->st_entry.int_id;
badexit:
    retint(s);
    return(1);
}

/*
** gets next row
*/
int FGLGLOB(sql_fetch)(nargs)
int nargs;
{
    int st_id, r;
    fgw_stmttype *stmt;

    popint(&st_id);
    if (stmt=fgw_findstmt(st_id, 0))
    {
	if (stmt->curstate==ST_EXECUTABLE)
	    retint((status=RC_NDECL));
	else
	{
	    sql_nextrow(stmt);
	    retint((status=stmt->ca->sqlcode));
	}
    }
    else
	retint((status=RC_INSID));
    return(1);
}

/*
** gets n'th column
*/
int FGLGLOB(sql_field)(nargs)
int nargs;
{
    int st_id, f;
    fgw_stmttype *stmt;
    exprstack_t *e;
    char cbuf[30];

    popint(&f);
    popint(&st_id);
    if (stmt=fgw_findstmt(st_id, 0))
    {
	if (stmt->curstate==ST_EXECUTABLE)
	    status=RC_NDECL;
	else if (f<1)
	    status=RC_CRNGE;
	else if (e=(exprstack_t *) sql_nexttoken(f-1, stmt))
	{
	    switch (e->type)
	    {
#ifndef A4GL
	      case CDTIMETYPE:
	      case SQLDTIME:
		retdtime(e->val.datetime);
		break;
	      case CINVTYPE:
	      case SQLINTERVAL:
		retinv(e->val.interval);
		break;
	      case CDECIMALTYPE:
	      case SQLDECIMAL:
	      case CMONEYTYPE:
	      case SQLMONEY:
		retdec(e->val.decimal);
		break;
#endif
	      case CDOUBLETYPE:
		retdub(&e->val.real);
		break;
	      case CINTTYPE:
		retint(e->val.intvalue);
		break;
	      case CDATETYPE:
	      case SQLDATE:
		retdate(e->val.intvalue);
		break;
	      case SQLBYTES:
/* FIXME */	retquote("");
		break;
	      default:
#ifdef A4GL
		retquote(xpr_tostring(e, &cbuf, NULL));
#else
		retquote(e->val.string);
#endif
	    }
	    return(1);
	}
	else
	    status=RC_CRNGE;
    }
    else
	status=RC_INSID;
    retquote("");
    return(1);
}

/*
** frees dynamic sql resources
*/
int FGLGLOB(sql_free)(nargs)
int nargs;
{
    int st_id, r;
    fgw_stmttype *stmt;

    popint(&st_id);
    if (stmt=fgw_findstmt(st_id, 0))
	sql_freestatement(stmt);
    else
	status=RC_INSID;
    return 0;
}

/*
** sql_explode entry point
*/
int FGLGLOB(sql_explode)(nargs)
int nargs;
{
    char *i_query;
    LOC_T(vars)
    int verbose, expstate, iidx, oidx;
    int s, e, r;
    char exp[513];

    popint(&iidx);
    popint(&expstate);
    popint(&verbose);
    POPLOCATOR(vars)
    i_query=fgw_popquote();
    status=fgw_sqlexplode(i_query, strlen(i_query), vars, verbose, expstate, 
			  iidx, &oidx, &exp, &s, &e, sizeof(exp));

    if (i_query)
	free(i_query);
    retint(s);
    retint(e);
    retquote(exp);
    retint(oidx);
    RESTORELOCATOR(vars)
    return 4;
}
