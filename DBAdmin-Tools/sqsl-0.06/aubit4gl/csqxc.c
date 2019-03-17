/*
	CSQXC.c  -  Expression stack primitives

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
#include <stdlib.h>

#include <datetime.h>
#include <decimal.h>
#include <locator.h> 
#include <sqltypes.h> 

#include "ccmnc.h"
#include "ccmpc.h"
#include "chstc.h"
#include "csqec.h"
#include "csqxc.h"

#define STRINGCONVSIZE 30

/*
** FIXME tests for null stack element
*/
int xpr_isnull(r)
exprstack_t *r;
{
/*    if (r->length<0)
	return 1;
    else switch (r->type)
    {
      case CDOUBLETYPE:
      case CINTTYPE:
      case CDATETYPE:
	return risnull(r->type, (char *) &(r->val.real));
      case FGWBYTETYPE:
	return 0;
      default:
	return risnull(r->type, r->val.string);
    }
*/ return (r->length<0);
}
 
/*
** assigns null int value to stack entry
*/
void xpr_setnull(r, t)
exprstack_t *r;
int t;
{
    r->type=t;
    r->length=-1;
/*
 * altough we mostly use exprstack->len<0 to signify a null entry
 * some places (eg full formatting in csqoc) expect esql/c nulling
 */
    if (t==CINTTYPE||t==CDOUBLETYPE)
	rsetnull(t, (char *) &(r->val.intvalue));
    else if (t!=FGWBYTETYPE && r->val.string)
	rsetnull(t, (char *) r->val.string);
}

/*
** assigns stack contents to variable
*/
xpr_setvar(h, s, v)
loc_t *h;
exprstack_t *s;
hst_t v;
{
    if (!v)
	return;
    switch (s->type)
    {
      case CSTRINGTYPE:
	fgw_hstidxadd(h, v, CSTRINGTYPE, s->length, s->val.string);
	break;
      case CDOUBLETYPE:
      case CINTTYPE:
      case CDATETYPE:
	fgw_hstidxadd(h, v, s->type, s->length, (char *) &(s->val.real));
	break;
      case FGWBYTETYPE:
	fgw_hstidxadd(h, v, s->type, s->length, s->val.string);
	break;
      default:
	fgw_hstidxadd(h, v, s->type, s->length, (char *) s->val.datetime);
    }
}

/*
** converts stack entries to booleans
*/
int xpr_toboolean(r, n)
exprstack_t *r;
int *n;
{
    int i;

    if (n)
	*n=xpr_isnull(r);
    switch (r->type)
    {
      case CINTTYPE:
      case CDATETYPE:
	return (r->val.intvalue!=0);
      case CDOUBLETYPE:
	return (r->val.real!=0);
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (*n || xpr_isnull(r))
	    return 0;
	status=dectoint(r->val.decimal, &i);
	return (i!=0);
      case CDTIMETYPE:
	return 1;
      case CINVTYPE:
	if (*n || xpr_isnull(r))
	    return 0;
	status=dectoint(&(r->val.interval->in_dec), &i);
	return (i!=0);
      case CSTRINGTYPE:
	return (strlen(r->val.string)>1 || *r->val.string!='0');
    }
}

/*
** converts stack entries to integers
*/
int xpr_toint(r, n)
exprstack_t *r;
int *n;
{
    int i;
    char *e;

    if (n)
	*n=xpr_isnull(r);
    switch (r->type)
    {
      case CINTTYPE:
      case CDATETYPE:
      case FGWIDTYPE:
	return r->val.intvalue;
      case CDOUBLETYPE:
	i=r->val.real;
	break;
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (status=dectoint(r->val.decimal, &i))
	    goto cantconvert;
	break;
      case CSTRINGTYPE:
/*
** we could have a float so try it first
*/
	i=strtod(r->val.string, &e);
	if (e!=r->val.string)
	{
	    if (!*e)
		break;
/*
** didn't go thru, could it be an int?
*/
	    i=strtol(r->val.string, &e, 0);
	    if (!*e)
		break;
	}
      default:
cantconvert:
	if (n)
	    *n=1;
	rsetnull(CINTTYPE, (char *) &i);
    }
    return i;
}

/*
** converts stack entries to floats
*/
double xpr_todouble(r, n)
exprstack_t *r;
int *n;
{
    double f;
    char *e;

    if (n)
	*n=xpr_isnull(r);
    switch (r->type)
    {
      case CINTTYPE:
      case CDATETYPE:
	f=r->val.intvalue;
	break;
      case CDOUBLETYPE:
	return r->val.real;
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (status=dectodbl(r->val.decimal, &f))
	    goto cantconvert;
	break;
      case CSTRINGTYPE:
	f=strtod(r->val.string, &e);
	if (e!=r->val.string && !*e)
	     break;
      default:
cantconvert:
	if (n)
	    *n=1;
	rsetnull(CDOUBLETYPE, (char *) &f);
    }
    return f;
}

/*
** converts stack entries to decimals
*/
dec_t *xpr_todecimal(r, b, n)
exprstack_t *r;
dec_t *b;
int *n;
{
    int isnull;

    isnull=xpr_isnull(r);
    if (n)
	*n=isnull;
    if (isnull)
	rsetnull(CDECIMALTYPE, b);
    else switch (r->type)
    {
      case CDECIMALTYPE:
      case CMONEYTYPE:
	return r->val.decimal;
      case CSTRINGTYPE:
	status=deccvasc(r->val.string, stleng(r->val.string), b);
	break;
      case CDATETYPE:
      case CINTTYPE:
	status=deccvint(r->val.intvalue, b);
	break;
      case CDOUBLETYPE:
	status=deccvdbl(r->val.real, b);
	break;
      default:
	if (n)
	    *n=1;
	rsetnull(CDECIMALTYPE, b);
    }
    return b;
}

/*
** converts stack entries to strings
*/
char *xpr_tostring(r, b, n)
exprstack_t *r;
char *b;
int *n;
{
    int isnull;
    char *p;

    isnull=xpr_isnull(r);
    if (n)
	*n=isnull;
    if (isnull)
	rsetnull(CSTRINGTYPE, b);
    else switch (r->type)
    {
      case CSTRINGTYPE:
	return r->val.string;
      case CDTIMETYPE:
	status=dttoasc(r->val.datetime, b);
	break;
      case CINVTYPE:
	status=intoasc(r->val.interval, b);
	break;
      case CDATETYPE:
	rdatestr(r->val.intvalue, b);
	break;
      case CINTTYPE:
	sprintf(b, "%i", r->val.intvalue);
	break;
      case CDOUBLETYPE:
	sprintf(b, "%f", r->val.real);
	break;
      case CDECIMALTYPE:
      case CMONEYTYPE:
/* FIXME: I should probably handle DBMONEY here */
	status=dectoasc(r->val.decimal, b, STRINGCONVSIZE-1, -1);
	p=b+STRINGCONVSIZE-1;
	while (*p==' ')
	    p--;
	*++p='\0';
	break;
      case FGWBYTETYPE:
	return "";
      default:
	if (n)
	    *n=1;
	rsetnull(CSTRINGTYPE, b);
    }
    return b;
}

/*
** converts stack entries to dates
*/
int xpr_todate(r, n)
exprstack_t *r;
int *n;
{
    char *e;
    int d;
    char str[STRINGCONVSIZE];
    dtime_t dt1;

    if (n)
	*n=xpr_isnull(r);
    switch (r->type)
    {
      case CINTTYPE:
      case CDATETYPE:
	d=r->val.intvalue;
	break;
      case CDTIMETYPE:
#ifdef I4GLVER
	pushdtime(r->val.datetime);
	popdate(&d);		/* FIXME in some 4gl versions popdate
				   takes an int4 *, which in turn in some 4gl
				   versions is a long and not an int */
#else
	dt1.dt_qual=TU_DTENCODE(TU_YEAR, TU_DAY);
	(void) dtextend(r->val.datetime, &dt1);
	(void) dttoasc(&dt1, (char *) &str);
	(void) rdefmtdate(&d, "yyyy-mm-dd", &dt1);
#endif
	break;
      case CDOUBLETYPE:
	d=r->val.real;
	break;
      case CDECIMALTYPE:
      case CMONEYTYPE:
	status=dectoint(r->val.decimal, &d);
	break;
      case CSTRINGTYPE:
	rstrdate(r->val.string, &d);
	break;
      default:
	if (n)
	    *n=1;
	rsetnull(CDATETYPE, (char *) &d);
    }
    return d;
}

/*
** converts stack entries to datetimes
*/
dtime_t *xpr_todtime(r, dt, q, n)
exprstack_t *r;
dtime_t *dt;
int q;
int *n;
{
    char str[STRINGCONVSIZE];
    dtime_t dt1;

    if (n)
	*n=xpr_isnull(r);
    dt->dt_qual=q;
    switch (r->type)
    {
      case CDTIMETYPE:
	if (q<0)
	    return r->val.datetime;
	status=dtextend(r->val.datetime, dt);
	return dt;
      case CDATETYPE:
	if (q<0)
	    dt->dt_qual=TU_DTENCODE(TU_YEAR, TU_DAY);
#ifdef I4GLVER
	pushdate(r->val.intvalue);
	popdtime(dt, dt->dt_qual);
#else
	(void) rfmtdate(r->val.intvalue, "yyyy-mm-dd", &str);
	dt1.dt_qual=TU_DTENCODE(TU_YEAR, TU_DAY);
	if (q<0)
	    (void) dtcvasc(str, dt);
	else
	{
	    (void) dtcvasc(str, &dt1);
	    (void) dtextend(&dt1, dt);
	}
#endif
	return dt;
      case CSTRINGTYPE:
	if (q<0)
	     dt->dt_qual=TU_DTENCODE(TU_YEAR, TU_SECOND);
	status=dtcvasc(r->val.string, dt);
	return dt;
      default:
	if (n)
	    *n=1;
	rsetnull(CDTIMETYPE, (char *) dt);
	return dt;
    }
}

/*
** converts stack entries to intervals
*/
intrvl_t *xpr_toinv(r, in, q, n)
exprstack_t *r;
intrvl_t *in;
int q;
int *n;
{
    char cbuf[STRINGCONVSIZE], *s;
 
    if (n)
	*n=xpr_isnull(r);
    in->in_qual=q;
    switch (r->type)
    {
      case CINVTYPE:
	if (q<0)
	    return r->val.interval;
	status=invextend(r->val.interval, in);
	return in;
      case CSTRINGTYPE:
	if (q<0)
	    in->in_qual=TU_IENCODE(5, TU_DAY, TU_F5);
	status=incvasc(r->val.string, in);
	return in;
      default:
	if (q>0)
	    switch (r->type)
	    {
	      case CINTTYPE:
	      case CDECIMALTYPE:
	      case CMONEYTYPE:
	      case CDOUBLETYPE:
		s=xpr_tostring(r, &cbuf, NULL);
		status=incvasc(s, in);
		return in;
	    }
	if (n)
	    *n=1;
	rsetnull(CINVTYPE, (char *) in);
	return in;
    }
}

/*
** converts stack entries to formatted strings
*/
char *xpr_tofmtstring(r, b, l, p, n)
exprstack_t *r;
char *b;
int l;
char *p;
int *n;
{
    int isnull;

    if (n && (*n=xpr_isnull(r)))
	*b='\0';
    else switch (r->type)
    {
      case CDECIMALTYPE:
      case CMONEYTYPE:
	status=rfmtdec(r->val.decimal, p, b);
	break;
      case CDOUBLETYPE:
	status=rfmtdouble(r->val.real, p, b);
	break;
      case CDATETYPE:
	status=rfmtdate(r->val.intvalue, p, b);
	break;
#ifdef HAS_DTFMT
      case CDTIMETYPE:
	status=dttofmtasc(r->val.datetime, b, l, p);
	break;
      case CINVTYPE:
	status=intofmtasc(r->val.interval, b, l, p);
	break;
#endif
      case CINTTYPE:
       	rfmtlong(r->val.intvalue, p, b);
	break;
      default:
	stcopy(p, b);
    }
    return b;
}

/*
** converts a string into a datetime exprstack_t
** the datetime buffers needs to be pre allocated 
*/
int xpr_cvfmtdtime(r, s, p)
exprstack_t *r;
char *s, *p;
{
    return dtcvfmtasc(s, p, r->val.datetime);
}

/*
** converts a string into a date exprstack_t
*/
xpr_cvfmtdate(r, s, p)
exprstack_t *r;
char *s, *p;
{
    return rdefmtdate(&r->val.intvalue, p, s);
}
