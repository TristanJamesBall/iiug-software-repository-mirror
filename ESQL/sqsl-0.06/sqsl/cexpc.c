/*
	CEXPC.c  -  SQSL interpreter: expansion facility

	The 4glWorks application framework
	The Structured Query Scripting Language
	Copyright (C) 1992-2009 Marco Greco (marco@4glworks.com)

	Initial release: May 05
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
#include <string.h>
#include <locator.h>
#include <sqltypes.h>
#include <sqlca.h>
#include "ccmnc.h"
#include "cfioc.h"
#include "cexpc.h"
#include "csqpc.h"
#include "csqrc.h"

#define SCRIPTBUF 32767

#define TK_BEGEXP 1
#define TK_ENDEXP 2
#define TK_BEGCMT 3
#define TK_ENDCMT 4
#define TK_BORING -1
#define TK_DONE 0

typedef struct
{
    int tokid;
    char *token;
    int minlen;
} toklist_t;

static toklist_t toklist[] = {
    TOK_READ, "read", 1,
    TOK_EXEC, "exec", 1,
    TOK_SELECT, "select", 6,
    TOK_GET, "get", 1,
    TOK_PROMPT, "prompt", 2,
    TOK_PASSWD, "passwd", 2,

    TOK_SILENT, "silent", 3,
    TOK_CODED, "coded", 1,
    TOK_LONE, "lone", 1,
    TOK_PUT, "put", 2,

    TOK_QUOTES, "quotes", 1,
    TOK_SEPARATOR, "separator", 3,
    TOK_SINGLE, "single", 3,
    TOK_MULTI, "multiple", 1,
    0, NULL, 0
};

static int get_exptoken();
static int fgw_evalget();
static hst_t fgw_evalput();
static int fgw_evalstr();
static int fgw_evalsilent();
static int fgw_streamsilent();
static void fgw_expandlist();

/*
** expansion facility
*/
int fgw_sqlexplode(src, srclen, vars, verbose, expstate, iidx, oidx, exp,
		   s, e, explen)
char *src;
int srclen;
loc_t *vars;
int verbose;
int expstate;
int iidx;
int *oidx;
char *exp;
int *s;
int *e; 
int explen;
{
    char *qbase, q_buf[2*SCRIPTBUF+1];
    char *cbase;
    char *iptr, *eptr, *sptr;
    int rc;
    int ccnt=0;
    fgw_stacktype stack;

    char *t, *ot;
    toklist_t *tl;
    int tokid, opts;

    char quotes[3], separator[81];
    hst_t putdest;

    char e_buf[SCRIPTBUF+1];
    int buflen=SCRIPTBUF;

/*
** just to be on the safe side
*/
    if (iidx<1 || iidx>srclen)
    {
	rc=-1;
	goto oopsadaisy;
    }
    *exp='\0';
    e_buf[0]='\0';
    fgw_stackinit(&stack, sizeof(char *));
    sptr=src+iidx-1;
    iptr=sptr;
    eptr=src+srclen;
    qbase=(char *) &q_buf;
    for (;;)
    {
/*
** no more stuff
*/
	if (!*iptr || iptr>=eptr)
	    goto nomore;
/*
** uninteresting character
*/
	if (!strchr("<*+\\", *iptr))
	{
/*
** copy in expansion buffer if in an active expansion
*/
	     if (!ccnt && stack.count)
		*qbase++=*iptr;
	     iptr++;
	     continue;
	}
/*
** we have an escape
*/
	if (*iptr=='\\')
	{
	    switch (get_exptoken(iptr+1))
	    {
/*
** alas, there's not much after it - so don't have much else to do
*/
	      case TK_DONE:
		goto nomore;
/*
** nothing interesting, save and continue
*/
	      case TK_BORING:
		if (!ccnt & stack.count)
		{
		    *qbase++=*iptr;
		    *qbase++=*(iptr+1);
		}
		iptr+=2;
		break;
/*
** valid expansion to be escaped
*/
	      default:
/*
** inside comment, just skip
*/
		if (ccnt)
		    iptr+=3;
/*
** inside expansion, copy in buffer
*/
		else if (stack.count)
		{
		    *qbase++=*++iptr;
		    *qbase++=*++iptr;
		    iptr++;
		}
/*
** neither, pass back to previous layer
*/
		else
		{
		    *e=iptr-sptr;
		    *exp++=*++iptr;
		    *exp++=*++iptr;
		    *exp='\0';
		    iptr++;
		    goto wayout;
		}
		continue;
	    }
	}
	else switch (get_exptoken(iptr))
	{
/*
** Comment start
*/
	  case TK_BEGCMT:
	    if (!ccnt && !stack.count)
		cbase=iptr;
	    ccnt++;
	    iptr+=2;
	    break;
/*
** Comment end
*/
	  case TK_ENDCMT:
	    ccnt--;
	    iptr+=2;
	    if (ccnt>0)
		continue;
	    else if (ccnt<0)
	    {
		rc=RC_XNBLC;
		goto oopsadaisy;
	    }
	    else if (stack.count>0)
		continue;
	    else
	    {
		*e=cbase-sptr;
		goto wayout;
	    }
/*
** Expansion start
*/
	  case TK_BEGEXP:
/*
** within comment, skip
*/
	    if (ccnt)
		continue;
/*
** we postpone expansion execution until after the sql interpreter has
** parsed & executed whatever command is already available, so that
** we can take advantage of it. this does not affect the usage of the
** expansion facility by other modules
*/
	    else if (stack.count==0 && (*e=iptr-sptr))
		goto wayout;
	    iptr+=2;
	    fgw_stackpush((fgw_stacktype *) &stack, (char **) &qbase);
	    break;
/*
** Expansion end
*/
	  case TK_ENDEXP:
	    iptr+=2;
/*
** within comment, skip
*/
	    if (ccnt)
		continue;
/*
** unbalanced expansion, tsk! tsk! tsk!
*/
	    else if (!stack.count)
	    {
		rc=RC_XNBLC;
		goto oopsadaisy;
	    }
	    *qbase='\0';
	    qbase=*(char **) fgw_stackpop((fgw_stacktype *) &stack);
	    t=qbase;
	    opts=0;
	    putdest=0;
	    quotes[0]='\0';
	    separator[0]='\0';
/*
** parse expansion and expansion options
*/
	    for (;;)
	    {
/*
** skip separators
*/
		while (*t && strchr(" \t\n", *t))
		    t++;
		ot=t;
		tokid=0;
/*
** identify next token
*/
		for (tl=(toklist_t *) &toklist; tl->tokid; tl++)
		{
		    char *tptr=tl->token;
		    int tlen=tl->minlen;

/*
** do lowercase comparison
*/
		    for (;tolower(*t)==*tptr; t++, tptr++, tlen--);
/*
** if at the end of a token and on a separator boundary, skip separators
** and return the match
*/
		    if (tlen<=0 && strchr(" \t\n", *t))
		    {
			while (*t && strchr(" \t\n", *t))
			    t++;
			tokid=tl->tokid;
			break;
		    }
		    else
			t=ot;
		}
		if (tokid==TOK_READ)
		    break;
		else if (tokid==TOK_EXEC)
		    break;
		else if (tokid==TOK_SELECT)
		{
		    t=ot;
		    break;
		}
		else if (tokid==TOK_GET && !(opts & (MOD_ROWS|MOD_COLS)))
		    break;
		else if (tokid==TOK_PROMPT && !(opts & MOD_OPTS))
		    break;
		else if (tokid==TOK_PASSWD && !(opts & MOD_OPTS))
		    break;

		else if (tokid==TOK_LONE && !(opts & (MOD_COLS|TOK_SILENT)))
		    opts|=tokid;
		else if (tokid==TOK_CODED && !(opts & (MOD_COLS|TOK_SILENT)))
		    opts|=tokid;
		else if (tokid==TOK_SILENT && !(opts & MOD_COLS))
		    opts|=tokid;

		else if (tokid==TOK_PUT)
		{
		    if (rc=fgw_evalput(t, &putdest, vars, &ot))
			goto oopsadaisy;
		    t=ot;
		}
		else if (tokid==TOK_QUOTES && !(opts & TOK_SINGLE))
		{
		    if (rc=fgw_evalstr(t, &quotes, sizeof(quotes)-1, vars, &ot))
			goto oopsadaisy;
		    t=ot;
		}
		else if (tokid==TOK_SEPARATOR && !(opts & TOK_SINGLE))
		{
		    if (rc=fgw_evalstr(t, &separator, sizeof(separator)-1,
					vars, &ot))
			goto oopsadaisy;
		    t=ot;
		}
		else if (tokid==TOK_SINGLE && !(opts & MOD_ROWS))
		    opts|=tokid;
		else if (tokid==TOK_MULTI && !(opts & TOK_SINGLE))
		    opts|=tokid;
/*
** whatever it is it's not right
*/
		else
		{
		    rc=RC_EXSTX;
		    goto oopsadaisy;
		}
	    }
/*
** fix some defaults
*/
	   if (tokid!=TOK_PROMPT && tokid!=TOK_PASSWD &&
	       !(opts & MOD_ROWS))
		opts|=TOK_SINGLE;
	   if (tokid!=TOK_PROMPT && tokid!=TOK_PASSWD &&
	       !(opts & (TOK_SILENT|MOD_COLS)))
		opts|=TOK_CODED;

	   
	   if (expstate)
	   {
/*
** and now that we have something to do, better not hang about
*/
		if (tokid==TOK_GET)
		{
		    if (rc=fgw_evalget(t, &e_buf, &buflen, separator,
					quotes, vars))
			goto oopsadaisy;
		}
		else if (opts & TOK_SILENT)
		{
		    if (rc=fgw_evalsilent(tokid, opts, t, &e_buf, &buflen,
						separator, quotes))
			goto oopsadaisy;
		}
		else if (expstate<0)
		{
		    rc=RC_NWNDW;
		    goto oopsadaisy;
		}
		else if (tokid==TOK_PROMPT || tokid==TOK_PASSWD)
		{
		    char *d;

		    if (rc=fgw_evalstr(t, &e_buf, sizeof(e_buf)-1,
					vars, &d))
			goto oopsadaisy;
		    if (rc=sqsl_promptpasswd(tokid, opts, &e_buf, &e_buf,
						&buflen, verbose))
			goto oopsadaisy;
		}
		else if (rc=sqsl_picklist(tokid,  opts, t, &e_buf, &buflen,
					  separator, quotes, verbose))
		    goto oopsadaisy;
/*
** store result if necessary
*/
		if (putdest)
		    fgw_hstidxadd(vars, putdest, CSTRINGTYPE, strlen(e_buf),
				  e_buf);

/*
** we done yet, or still expansions in the stack?
*/
		if (stack.count)
		{
		    strcpy(qbase, (char *) &e_buf);
		    qbase+=strlen((char *) &e_buf);
		    continue;
		}
		else
		{
		    strncpy(exp, (char *) &e_buf, explen-1);
		    exp[explen]='\0';
		    goto wayout;
		}
	    }
	    else if (stack.count)
		continue;
	    else
		goto wayout;
/*
** as we were saying, nothing interesting
*/
	  case TK_BORING:
/*
** copy in expansion buffer if in an active expansion
*/
	     if (!ccnt && stack.count)
		*qbase++=*iptr;
	  case TK_DONE:
	    iptr++;
	}
    }

/*
** *e carries the length of the string that can be copied verbatim
** iptr is the character we're supposed to restart from
*/ 
wayout:
    fgw_stackfree(&stack, NULL);
    if (!*e)
    {
	rsetnull(CINTTYPE, (char *) s);
	rsetnull(CINTTYPE, (char *) e);
    }
    else
    {
	*e+=iidx-1;
	*s=iidx;
    }
    if ((*oidx=iptr-src+1)>srclen)
	rsetnull(CINTTYPE, (char *) oidx);
    return 0;

nomore:
    if (ccnt || stack.count)
    {
	rc=RC_XNBLC;
	goto oopsadaisy;
    }

thatsallfolks:
    fgw_stackfree(&stack, NULL);
    rsetnull(CINTTYPE, (char *) oidx);
    *exp='\0';
    *s=iidx;
    *e=srclen;
    return 0;

oopsadaisy:
    fgw_stackfree(&stack, NULL);
    rsetnull(CINTTYPE, (char *) oidx);
    *exp='\0';
    rsetnull(CINTTYPE, (char *) s);
    rsetnull(CINTTYPE, (char *) e);
    return rc;
}

/*
** identifies next expansion token
*/
static int get_exptoken(c)
char *c;
{
    if (!*c || !*(c+1))
	return TK_DONE;
    switch (*c)
    {
      case '<':
	if (*(c+1)=='+')
	    return TK_BEGEXP;
	else if (*(c+1)=='*')
	    return TK_BEGCMT;
	return TK_BORING;
      case '+':
	if (*(c+1)=='>')
	    return TK_ENDEXP;
	return TK_BORING;
      case '*':
	if (*(c+1)=='>')
	    return TK_ENDCMT;
      default:
	return TK_BORING;
    }
}

/*
** parses get expression list
*/
static int fgw_evalget(instr, outstr, len, separator, quotes, vars)
char *instr, *outstr;
int *len;
char *separator, *quotes;
loc_t *vars;
{
    parserstate_t state;                /* passed in bulk to yyparse */
    char *r, cbuf[30];
    int loops=0;
    int sl=separator? strlen(separator): 0;
    int rc;
    exprstack_t *exprlist;
 
    byfill(&state, sizeof(parserstate_t), 0);
    state.vars=vars;
    state.o_query=instr;
    state.phase1.output_buffer_len=strlen(instr);
    state.parseroptions=EXPRONLY;
    fgw_stackinit(&state.exprlist, sizeof(exprstack_t));
    sql_parserinit(&state);
    *outstr='\0';
    outstr[*len]='\0';
/*
**  for every element in the list do the parsing & pop the result
*/
    for (;;)
    {
	if (rc=sql_parser(&state))
	    break;
	else
	{
	    if (state.o_query==state.ibufp)
	    {
		rc=RC_XEVAL;
		break;
	    }
	    exprlist=(exprstack_t *) fgw_stackpop(&state.exprlist);
	    fgw_expandlist(outstr, len, loops, quotes, separator, sl,
			   xpr_tostring(exprlist, &cbuf, NULL));
/*
** skip spaces, separator, if any
*/
	    while (*state.ibufp && strchr(" \t\n", *state.ibufp))
		state.ibufp++;
/*
** all done
*/
	    if (!*state.ibufp)
		break;
	    else if (*state.ibufp!=',')
	    {
		rc=RC_XEVAL;
		break;
	    }
	    else state.ibufp++;
	}
/*
** adjust len and restart
*/
	state.phase1.output_buffer_len-=(state.ibufp-state.o_query);
	state.o_query=state.ibufp;
	loops++;
    }
    fgw_stackfree(&state.exprlist, NULL);
    fgw_tssdrop(&state.exphead);
    sql_parserfree(&state);
    return rc;
}

/*
** parses put variable
*/
static hst_t fgw_evalput(instr, outvar, vars, n)
char *instr;
int *outvar;
loc_t *vars;
char **n;
{
    parserstate_t state;                /* passed in bulk to yyparse */
    int rc;
    exprstack_t *exprlist;
 
    byfill(&state, sizeof(parserstate_t), 0);
    state.vars=vars;
    state.o_query=instr;
    state.phase1.output_buffer_len=strlen(instr);
    state.parseroptions=VARONLY;
    fgw_stackinit(&state.exprlist, sizeof(exprstack_t));
    sql_parserinit(&state);
    if (!(rc=sql_parser(&state)))
	if (state.o_query==state.ibufp)
	    rc=RC_XEVAL;
	else
	{
	    exprlist=(exprstack_t *) fgw_stackpop(&state.exprlist);
	    *outvar=xpr_toint(exprlist, NULL);
	    *n=state.ibufp;
	}
    fgw_stackfree(&state.exprlist, NULL);
    fgw_tssdrop(&state.exphead);
    sql_parserfree(&state);
    return rc;
}

/*
** parses an inline expression, returns index of first invalid char
*/
static int fgw_evalstr(instr, outstr, len, vars, n)
char *instr, *outstr;
int len;
loc_t *vars;
char **n;
{
    parserstate_t state;                /* passed in bulk to yyparse */
    char cbuf[30];
    int rc;
    exprstack_t *exprlist;
 
    byfill(&state, sizeof(parserstate_t), 0);
    state.vars=vars;
    state.o_query=instr;
    state.phase1.output_buffer_len=strlen(instr);
    state.parseroptions=EXPRONLY;
    fgw_stackinit(&state.exprlist, sizeof(exprstack_t));
    sql_parserinit(&state);
    *outstr='\0';
    if (!(rc=sql_parser(&state)))
	if (state.o_query==state.ibufp)
	    rc=RC_XEVAL;
	else
	{
	    exprlist=(exprstack_t *) fgw_stackpop(&state.exprlist);
	    strncat(outstr, xpr_tostring(exprlist, &cbuf, NULL), len);
	    outstr[len]='\0';
	    *n=state.ibufp;
	}
    fgw_stackfree(&state.exprlist, NULL);
    fgw_tssdrop(&state.exphead);
    sql_parserfree(&state);
    return rc;
}

/*
** execs silent expansions
*/
static int fgw_evalsilent(tokid, opts, instr, outstr, len, separator, quotes)
int tokid, opts;
char *instr, *outstr;
int *len;
char *separator, *quotes;
{
    int r, rc;
    fgw_stmttype *stmt;
    fgw_fdesc *sd;
    exprstack_t *e;
    char cbuf[30];
    int loops=0;
    int sl=separator? strlen(separator): 0;
    char *space;
    char *filename;

/* FIXME: file & pipe to provide for filenames with spaces */
    *outstr='\0';
    outstr[*len]='\0';
    switch (tokid)
    {
/*
** file?
*/
      case TOK_READ:
	filename=instr;
	for (;;)
	{
	    while (*filename && strchr(" \t\n", *filename))
		filename++;
	    if (!*filename)
		 break;
	    if (space=strpbrk(filename, " \t\n"))
		*space='\0';
	    if (!(sd=fgw_fileopen(filename, "r")))
	    {
		rc=errno;
		break;
	    }
	    sd->fd_linelen=0;		/* automatic reallocation */
	    r=fgw_streamsilent(sd, outstr, len, quotes, separator, sl,
			       opts & TOK_MULTI);
	    rc=errno;
	    fgw_fdclose(sd);
	    if (r || !space || !(opts & TOK_MULTI))
		break;
	    filename=space+1;
	}
	break;
/*
** pipe
*/
      case TOK_EXEC:
	if (!(sd=fgw_pipeopen(instr, "r")))
	{
	    rc=errno;
	    break;
	}
	sd->fd_linelen=0;		/* automatic reallocation */
	r=fgw_streamsilent(sd, outstr, len, quotes, separator, sl,
			   opts & TOK_MULTI);
	rc=errno;
	fgw_fdclose(sd);
	break;
/*
** SQL is what is required of us
*/
      case TOK_SELECT:
/*
** initial stuff: grab a statement descriptor, set connection
*/
	if (!(stmt=(fgw_stmttype *) sql_newstatement(NULL)))
	{
	    rc=RC_NOMEM;
	    goto rats;
	}
	sql_setstmtcon(stmt, NULL, NULL, NULL);
/*
** prepare the statement, complain if it's not cursory
*/
	sql_prepare(stmt, instr);
	if (rc=stmt->ca->sqlcode)
	    goto didntworkout;
	if (stmt->curstate==ST_EXECUTABLE)
	{
	    rc=RC_NDECL;
	    goto forcryingoutloud;
	}
/*
** now grab all rows
*/
	for (;;)
	{
	    sql_nextrow(stmt);
	    if (rc=stmt->ca->sqlcode)
	    {
/*
** no more rows not a prob if we have found something
*/
		if (rc==SQLNOTFOUND && loops)
		    rc=0;
		goto didntworkout;
	    }
	    if (!(e=(exprstack_t *) sql_nexttoken(0, stmt)))
	    {
		rc=RC_CRNGE;
		goto forcryingoutloud;
	    }
	    fgw_expandlist(outstr, len, loops, quotes, separator, sl,
			   xpr_tostring(e, &cbuf, NULL));
/*
** unless we only wanted one, that is
*/
	    if (!(opts & TOK_MULTI))
		break;
	    loops++;
	}
	    
forcryingoutloud:
didntworkout:
	sql_freestatement(stmt);
    }
rats:
    return rc;
}

/*
** expand input from stream
*/
fgw_streamsilent(sd, outstr, len, quotes, separator, sl, multi)
fgw_fdesc *sd;
char *outstr;
int *len;
char *quotes;
char *separator;
int sl;
int multi;
{
    int r;
    char *tok=NULL;
    int state=0;
    int nextstate=1;
    int loops=0;
    int ol=strlen(outstr);

    for (;;)
    {
	switch (state)
	{
/*
** state 0: read some more
*/
	  case 0:
	    if ((r=fgw_fdread(sd))<0)
		return -1;
	    else if (!r && nextstate!=2)
		if (loops)
		    return 0;
		else
		{
		    errno=SQLNOTFOUND;
		    return -1;
		}
	    tok=sd->fd_buf;
	    state=nextstate;
	    break;
/*
** state 1: at the beginning of the line
*/
	  case 1:
/*
** if single, then we're happy with one value
*/
	    if (loops && !multi)
		return 0;
/*
** skip leading spaces
*/
	    while (*tok==' ' || *tok=='\t')
		*tok++;
	    switch (*tok++)
	    {
/*
** need to read some more
*/
	      case '\0':
		 nextstate=1;
		 state=0;
		 break;
/*
** skip comment
*/
	      case '#':
		state=4;
		break;
/*
** EOL, restart from scratch
*/
	      case '\n':
		state=1;
		break;
/*
** have a token
*/
	      default:
		tok--;
		state=2;
	    }
	    break;
/*
** state 2: copy token, part 1: separator and opening quote
*/
	  case 2:
/*
** if not first time round, then a comma is in order
*/
	    if (*len && loops && *separator)
	    {
		strncpy(outstr+ol, separator, *len);
		*len-=sl;
		ol+=sl;
	    }
/*
** quote before the result
*/
	    if (*len && *quotes)
	    {
		outstr[ol++]=*quotes;
		outstr[ol]='\0';
		(*len)--;
	    }
/*
** state 3: copy token, part 2: copy the actual token
*/
	    for (; (*len)--; tok++, ol++)
		switch (*tok)
		{
/*
** have to read some more & then continue
*/
		  case '\0':
		    state=0;
		    nextstate=3;
		    goto switchstate;
/*
** next line
*/
		  case '\n':
		    state=1;
		    goto endofthetoken;
/*
** skip to the end of the line
*/
		  case ' ':
		  case '\t':
		  case '#':
		    state=4;
		    goto endofthetoken;
		  default:
		    outstr[ol]=*tok;
		}
endofthetoken:
	    loops++;
/*
** and a quote after
*/
	    if (*len && *quotes)
	    {
	        if (*(quotes+1))
		    outstr[ol++]=*(quotes+1);
		else
		    outstr[ol++]=*quotes;
		outstr[ol]='\0';
		(*len)--;
	    }
switchstate:
	    break;
/*
** state 4: skip to end of line
*/
	  case 4:
	    for (;; tok++)
		if (!*tok)
		{
		    state=0;
		    nextstate=4;
		    break;
		}
		else if (*tok=='\n')
		{
		    state=1;
		    tok++;
		    break;
		}
	    break;
	}
    }
}

/*
** handles quotes and separator clauses in expansion
*/
static void fgw_expandlist(outstr, len, loops, quotes, separator, sl, instr)
char *outstr;
int *len;
int loops;
char *quotes;
char *separator;
int sl;
char *instr;
{
    int ol=strlen(outstr);
    int il=strlen(instr);
/*
** if not first time round, then a comma is in order
*/
    if (*len && loops && *separator)
    {
	strncpy(outstr+ol, separator, *len);
	*len-=sl;
	ol+=sl;
    }
/*
** quote before the result
*/
    if (*len && *quotes)
    {
	outstr[ol++]=*quotes;
	outstr[ol]='\0';
	(*len)--;
    }
/*
** next the result
*/
    if (*len)
    {
	strncpy(outstr+ol, instr, *len);
	*len-=il;
	ol+=il;
    }
/*
** and a quote after
*/
    if (*len && *quotes)
    {
        if (*(quotes+1))
	    outstr[ol++]=*(quotes+1);
	else
	    outstr[ol++]=*quotes;
	outstr[ol]='\0';
	(*len)--;
    }
}
