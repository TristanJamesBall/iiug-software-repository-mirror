/*
	CSQOC.c  -  SQSL interpreter output/format support functions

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

#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <signal.h>
#include <locator.h>
#include "ccmnc.h"
#include "cascc.h"
#include "cfioc.h"
#include "chstc.h"
#include "csqec.h"
#include "csqoc.h"
#include "csqrc.h"
#include "csqxc.h"
#include "csqsc.h"

#define STARTENTRYSIZE	10

#define FLD_NEXT 0
#define FLD_NL 1
#define FLD_TAB 2
#define FLD_BLANK 3
#define FLD_STRING 4
#define FLD_4gl 5
#define FLD_date 6
#define FLD_s 7
#define FLD_i 8
#define FLD_f 9
#define FLD_ds 10

#define UNKHLEN -1

fgw_fmttype *fgw_fmtstart();
char *fgw_fmtnew();

static char *tostring_xpr();
static ffheaders_sql();
static vertical_sql();
static oneperline_sql();
static fullformat_sql();
static brief_sql();
static delimited_sql();
static char *blobfixup_sql();
static format_sql();
static rightmargin_sql();
static leftmargin_sql();
static strlen_sql();
static void addstring_sql();
static void addstringdel_sql();
static tobytestring_xpr();
static padline_sql();

static char dummy[1024];
static int fgw_fieldcount=0;
static fgw_fdesc *ofd=NULL;
static int txtoffset=0;
static int txtlines=0;

/*
** sets output stream
*/
sql_openfile(txtvar, fd)
loc_t *txtvar;
fgw_fdesc *fd;
{
    ofd=fd;
    if (ofd && ofd!=(fgw_fdesc *) -1)
    {
	txtoffset=txtvar->loc_size;
	txtlines=fgw_text(txtvar)->nolines;
    }
}

/*
** flushes output stream
*/
sql_flush(txtvar, all)
loc_t *txtvar;
int all;
{
    int l;
 
    if (!(txtvar->loc_size-txtoffset) || !ofd)
	return;
    if (ofd==(fgw_fdesc *)-1)
    {
	txtlines=0;
	txtoffset=0;
	txtvar->loc_size=0;
	fgw_recompindex(txtvar, 0);
    }
    if (all || !txtvar->loc_size ||
	*(txtvar->loc_buffer+txtvar->loc_size-1)=='\n')
	l=txtvar->loc_size;
    else
	l=fgw_text(txtvar)->textindex[fgw_text(txtvar)->nolines-1];
    if (l-txtoffset)
    {
/*
** FIXME: formalize IO error handling. right now a display will fail
** a select might survive
*/
	fgw_fdwrite(ofd, txtvar->loc_buffer+txtoffset, l-txtoffset);
	fgw_move(txtvar->loc_buffer+txtoffset, txtvar->loc_buffer+l,
	    txtvar->loc_size-l);
	txtvar->loc_size-=(l-txtoffset);
	fgw_recompindex(txtvar, txtlines);
    }
}

/*
**  parse & set format specifiers
*/
sql_setformat(st_p, f)
fgw_stmttype *st_p;
char *f;
{
    char *p, *q, *s, *t, *e;
    int l, et;
    int explicit; /* true if all columns have an explicit field delimiter */
    int html;	  /* true if there's no explicit formatting */
    int field, fieldlen;
    int fieldpos, templen;
    int nulldel, partcnt;
    int haveheader, implicit;

/*
**  Overall goal is to have a UNKHLEN length for headers whose field size
**  cannot be readily recognised. DO_MOD to avoid problems (?) with %
*/
#define SET_HEADER_SIZE(arg1, arg2) \
	arg1=(arg1==UNKHLEN||arg2==UNKHLEN)? UNKHLEN: arg1+arg2
#define DO_MOD(arg1, arg2) (arg1==UNKHLEN)? 0: arg1 % arg2

    if (f==NULL ||
	st_p==NULL)
    {
	status=RC_INSID;
        rsetnull(CINTTYPE, (char *) &explicit);
        return explicit;
    }
    status=0;
    st_p->formats=fgw_fmtstart();
    s=f;
    field=0;
    fieldlen=0;
    fieldpos=0;
    implicit=0;
    explicit=1;
    nulldel=0;
    partcnt=0;
/*
**  there's a couple of places where we should set html and we don't
**  truth is, it either doesn't break the logic, or it isn't really necessary
*/
    html=1;
    haveheader=st_p->headers? st_p->headers->entries: 0;
    while (t=strpbrk(s, "|%\\\n\t["))
    {
/*
**  see if we have a string to save, first
*/
	if (l=t-s)
	    if (p=fgw_fmtnew(&st_p->formats, l+1))
	    {
		strncpy(p, s, l);
		*(p+l)=0;
		html=html && (strspn(p, " ")==l);
		st_p->formats->fmt[st_p->formats->entries-1].etype=FLD_STRING;
		SET_HEADER_SIZE(fieldlen, l);
	    }
	partcnt++;
	switch (*t)
	{
/*
**  backslash only applies to t & n, anything else we just skip it
**  it will not escape %, [, and |
*/
	  case '\\':
	    if (*(++t)=='n')
		goto TOKEN_n;
	    else if (*t!='t')
	    {
		s=t;
		break;
	    }
/*
**  a real TAB
*/
	  case '\t':
	    html=0;
	    if (!fgw_fmtadd(&st_p->formats, NULL))
	    {
		status=RC_NOMEM;
		return 0;
	    }
	    st_p->formats->fmt[st_p->formats->entries-1].etype=FLD_TAB;
	    l=DO_MOD((fieldlen+fieldpos), st_p->width);
	    SET_HEADER_SIZE(fieldlen, 8*(1+l/8));
	    s=++t;
	    break;
/*
**  a real NL
*/
	  case '\n':
TOKEN_n:
	    html=0;
	    if (!fgw_fmtadd(&st_p->formats, NULL))
	    {
		status=RC_NOMEM;
		return 0;
	    }
/*
**  for NL we just pretend the current line is filled with blanks
*/
	    st_p->formats->fmt[st_p->formats->entries-1].etype=FLD_NL;
	    l=DO_MOD((fieldlen+fieldpos), st_p->width);
	    SET_HEADER_SIZE(fieldlen, st_p->width-l);
	    s=++t;
	    break;
/*
**  a format specifier or field delimiter
*/
	  case '[':
	  case '%':
	  case '|':
/*
**  see if it is escaped
*/
	    if (*t==*(t+1))
	    {
		if (!(p=fgw_fmtnew(&st_p->formats, 2)))
		{
		    status=RC_NOMEM;
		    return 0;
		}
		st_p->formats->fmt[st_p->formats->entries-1].etype=FLD_STRING;
		*p++=*t;
		*p=0;
		s=t+2;
		break;
	    }
/*
**  set start, entry & length as if this was an invalid entry
*/
	    e=t;
	    l=1;
	    et=FLD_STRING;
	    s=t+1;
	    templen=1;
/*
**  a c format specifier
*/
	    if (*t=='%')
	    {
		if (p=strpbrk(t, "diouxXeEfgs"))
		{
/*
**  determine the type...
*/
		    switch (*p)
		    {
		      case 's':
			et=FLD_s;
			nulldel=1;
			break;
		      case 'e':
		      case 'E':
		      case 'f':
		      case 'g':
			et=FLD_f;
			break;
		      default:
			et=FLD_i;
		    }
/*
**  ...the length of the formatted string...
*/
		    e=t;
		    while(!isdigit(*e) && e<p)
			e++;
		    if (p-e)
		    {
			templen=atoi(e);
			nulldel=0;
		    }
		    else
			templen=UNKHLEN;
/*
**  ...and start, length, new scan ptr
*/
		    l=p-t+1;
		    e=t;
		    s=p+1;
		    implicit++;
		}
	    }
/*
**  a 4gl format specifier
*/
	    else if (*t=='[')
	    {
/*
**  find specifier terminator
*/
		q=t;
		do
		{
		   p=strpbrk(q, "]");
		   e=q+1;
		}
/*
**  skipping escaped ones
*/
		while (p && *(p+1)==*p);
		if (p)
		{
/*
**  found it, set stuff as above
*/
		    e=t+1;
		    l=p-t-1;
		    s=p+1;
		    et=FLD_4gl;
		}
		templen=l;
		implicit++;
	    }
/*
**  format specifiers might act as implicit field separators
*/
	    if (*t=='|' || (et!=FLD_STRING && implicit>1))
	    {
		explicit=explicit && (*t=='|');
/*
** if explicit fields, then the implicit count starts from 0
** otherwise, we are about to put a field, so implicit is one already
*/
		implicit=(*t!='|');
		if (haveheader)
		{
		    st_p->headers->fmt[field].esize=fieldlen;
		    haveheader=st_p->headers->entries>field+1;
		}
/*
** set previous entry to allow empty non null string markers
** if string, no length specified, and no other formatting entry in field
*/
		if (partcnt==2 && nulldel)
		    st_p->formats->fmt[st_p->formats->entries-1].etype=FLD_ds;
/*
**  reset field info
*/
		partcnt=0;
		nulldel=0;
		if (fieldlen+fieldpos>st_p->width)
		    fieldpos=(fieldlen+fieldpos) % st_p->width;
		else if  (fieldlen!=UNKHLEN)
		    fieldpos=fieldlen;
		else
		    fieldpos=0;
		fieldlen=0;
		field++;
		if (!fgw_fmtadd(&st_p->formats, NULL))
		{
		    status=RC_NOMEM;
		    return 0;
		}
		st_p->formats->fmt[st_p->formats->entries-1].etype=FLD_NEXT;
	    }
/*
**  field separator, we're thru with this one
*/
	    if (*t=='|')
		continue;
/*
**  we have the format entry, go store it
*/
	    if (!(p=fgw_fmtnew(&st_p->formats, l+1)))
	    {
		status=RC_NOMEM;
		return 0;
	    }
	    strncpy(p, e, l);
	    *(p+l)=0;
/*
**  for formats with 0 length, we have a special entry
*/
	    if (!templen)
		et=FLD_BLANK;
#ifdef BROKEN_DATE_FORMATTING
/*
**  try to figure out whether this is a date format
*/
	    else if (et==FLD_4gl)
		if (q=strpbrk(p, "dmy"))
		    if (*q==*++q)
			et=FLD_date;
#endif
	    st_p->formats->fmt[st_p->formats->entries-1].etype=et;
	    st_p->formats->fmt[st_p->formats->entries-1].esize=templen;
	    SET_HEADER_SIZE(fieldlen, templen);
	}
    }
/*
**  enter any remainder string
*/
    if (l=strlen(s))
	if (p=fgw_fmtnew(&st_p->formats, l+1))
	{
	    strcpy(p, s);
	    st_p->formats->fmt[st_p->formats->entries-1].etype=FLD_STRING;
	    SET_HEADER_SIZE(fieldlen, l);
	}
/*
**  field width is saved only to make sure that last header does not exceed
**  prescribed width
*/
    if (haveheader && fieldlen)
	st_p->headers->fmt[field].esize=fieldlen;
    if (explicit || html)
	st_p->options|=SO_TABULAR;
}

/*
**  sets next header
**  all the headers should be in place before calling sql_setformat
*/
sql_setheader(st_p, c)
fgw_stmttype *st_p;
char *c;
{
    char *d;
    int l;

    if (st_p==NULL)
	return;
    if (!st_p->headers)
    {
	st_p->headers=fgw_fmtstart();
	st_p->headwidth=0;
    }
    l=strlen(c);
    if (!(d=fgw_fmtnew(&st_p->headers, l+1)))
	status=RC_NOMEM;
    else
    {
	strcpy(d, c); 
	if ((st_p->headers->fmt[st_p->headers->entries-1].etype=strlen(c))>
	    st_p->headwidth)
	    st_p->headwidth=st_p->headers->fmt[st_p->headers->entries-1].etype;
	st_p->headers->fmt[st_p->headers->entries-1].esize=UNKHLEN;
    }
}

/*
**  sets field count flags (HTML only)
*/
sql_countfields(st_p, countfields, clear)
fgw_stmttype *st_p;
int countfields, clear;
{
    if (st_p==NULL)
	return;
    st_p->countfields=countfields;
    if (clear)
	if (countfields && st_p->headers)
	    fgw_fieldcount=st_p->headers->entries;
	else
	    fgw_fieldcount=0;
}

/*
**  gets field count (HTML only)
*/
sql_fieldcount()
{
    return fgw_fieldcount;
}

/*
**  sets output width
*/
sql_setwidth(st_p, w)
fgw_stmttype *st_p;
int w;
{
    if (st_p==NULL)
	return;
    if (w<MINWIDTH)
	st_p->width=MINWIDTH;
    else if (w>MAXWIDTH)
	st_p->width=MAXWIDTH;
    else
	st_p->width=w;
}

/*
**  executes a statement
*/
sql_dorows(st_p, textvar, finish)
fgw_stmttype *st_p;
loc_t *textvar;
int finish;
{
    int display;

    display=st_p->fmt_type!=FMT_NULL;
    if (fgw_testtext(textvar))
    {
	status=FGW_EINVAL;
	return;
    }
    else if (st_p==NULL)
    {
	status=RC_INSID;
	return;
    }
    else if (st_p->curstate<ST_DECLARED)
    {
	status=RC_INSID;
	return;
    }
    sql_nextrow(st_p);
    if (status=st_p->ca->sqlcode)
    {
	finish=1;
	goto allrows_end;
    }
    if (display)
    {
	if (st_p->pretable)
	    addstring_sql(textvar, st_p->pretable, NULL);
	switch(st_p->fmt_type)
	{
	  case FMT_BRIEF:
	    do
		brief_sql(st_p, textvar);
	    while (finish && !(status ||
			       (sql_nextrow(st_p), status=st_p->ca->sqlcode)));
	    break;
	  case FMT_FULL:
	    ffheaders_sql(st_p, textvar);
	    fullformat_sql(st_p, textvar, finish);
	    break;
	  case FMT_VERTICAL:
	    do
	        vertical_sql(st_p, textvar);
	    while (finish && !(status ||
			       (sql_nextrow(st_p), status=st_p->ca->sqlcode)));
	    break;
	  case FMT_DELIMITED:
	    do
		delimited_sql(st_p, textvar);
	    while (finish && !(status ||
			       (sql_nextrow(st_p), status=st_p->ca->sqlcode)));
	    break;
	}
	if (st_p->posttable)
	    addstring_sql(textvar, st_p->posttable, NULL);
    }
allrows_end:
    if (st_p->field>fgw_fieldcount && st_p->countfields)
	fgw_fieldcount=st_p->field;
}

/*
**  expression display
*/
sql_display(st_p, textvar, e, c)
fgw_stmttype *st_p;
loc_t *textvar;
exprstack_t *e;
int c;
{
    char *f, b[MAXNUMLEN];
    int r;

    if (st_p==NULL)
	return;
    if (st_p->pretable)
	addstring_sql(textvar, st_p->pretable, NULL);
    if (st_p->fmt_type==FMT_FULL)
	ffheaders_sql(st_p, textvar);
    if (st_p->prerow)
	addstring_sql(textvar, st_p->prerow, NULL);
    st_p->field=0;
    st_p->format=0;
    switch(st_p->fmt_type)
    {
      case FMT_BRIEF:
	for (; c; e++, c--)
	{
	    f=tostring_xpr(e, &b, NULL);
	    if (((st_p->field? strlen_sql(textvar, fgw_text(textvar)->nolines)+1:
		 0)+strlen(f))<=st_p->width)
	    {
		if (st_p->field)
		    addstring_sql(textvar, ",", NULL);
		addstring_sql(textvar, f, NULL);
	    }
	    st_p->field++;
	}
	break;
      case FMT_FULL:
	for (; c; e++, c--)
	{
	    if (st_p->prefield)
		addstring_sql(textvar, st_p->prefield, NULL);
	    format_sql(textvar, e, st_p, 0);
	    if (st_p->postfield)
		addstring_sql(textvar, st_p->postfield, NULL);
	    st_p->field++;
	}
	break;
      case FMT_VERTICAL:
	for (; c; e++, c--)
	{
	    if (st_p->prefield)
		oneperline_sql(st_p, textvar, e, 0);
	    else
		oneperline_sql(st_p, textvar, e, st_p->headwidth);
	}
	break;
      case FMT_DELIMITED:
	for (; c; e++, c--)
	{
	    r=fgw_text(textvar)->nolines;
	    format_sql(textvar, e, st_p, -1);
	    addstring_sql(textvar, st_p->del, NULL);
	    st_p->field++;
	}
	break;
    }
    if (st_p->postrow)
    {
	addstring_sql(textvar, st_p->postrow, NULL);
	if (st_p->fmt_type==FMT_VERTICAL)
	    addstring_sql(textvar, "\n", NULL);
    }
    else
	addstring_sql(textvar, "\n", NULL);
    if (st_p->posttable)
	addstring_sql(textvar, st_p->posttable, NULL);
    if (st_p->field>fgw_fieldcount && st_p->countfields)
	fgw_fieldcount=st_p->field;
    sql_flush(textvar, 0);
}

/*
**  outputs full format headers
*/
static ffheaders_sql(st_p, textvar)
fgw_stmttype *st_p;
loc_t *textvar;
{
    char *f, p[20], *q;
    int c, i, r;

/*
**  first row is headers, if HTML, not too much of a problem
*/
    if (st_p->headers)
    {
	if (st_p->prerow)
	    addstring_sql(textvar, st_p->prerow, NULL);
	if (st_p->preheader)
	    for (c=0; c<st_p->headers->entries; c++)
	    {
		if (st_p->headers->fmt[c].esize)
		{
		    addstring_sql(textvar, st_p->preheader, NULL);
		    addstring_sql(textvar, st_p->headers->fmt[c].entry, NULL);
		    addstring_sql(textvar, st_p->postheader, NULL);
		}
	    }
	else
/*
**  plain text, here
*/
	    for (c=0; c<st_p->headers->entries; c++)
	    {
		r=fgw_text(textvar)->nolines;
/*
**  we have some kind of format - in which case, the length of the field
**  has already been worked out in sql_setformat. will enter the header
**  padded to that length
*/
		if (st_p->headers->fmt[c].esize==UNKHLEN)
		{
/*
** no format for this header - just stick it in
*/
		    addstring_sql(textvar, st_p->headers->fmt[c].entry, NULL);
		    addstring_sql(textvar, " ", NULL);
		}
		else if (st_p->headers->fmt[c].esize)
		{
/*
**  make sure that the header does not exceed the calculated width
*/
		    if (q=(char *) malloc(st_p->headers->fmt[c].esize+1))
		    {
			sprintf((char *) &p, "%%-%i.%is",
				st_p->headers->fmt[c].esize,
				st_p->headers->fmt[c].esize);
			sprintf(q, p, st_p->headers->fmt[c].entry);
			addstring_sql(textvar, q, NULL);
			free(q);
		    }
		}
/*
**  and now, make sure we do not exceed the maximum width
**  rightmargin_sql will also get rid of extra spaces we have created
**  to take into account NL's. Not entirely efficient, but this is only
**  done once, so who cares
*/
		while ((i=rightmargin_sql(textvar, r++, st_p->width, 0))>0);
		if (i)
		    return;
	    }
	if (st_p->postrow)
	    addstring_sql(textvar, st_p->postrow, NULL);
	else
	    addstring_sql(textvar, "\n", NULL);
    }
}

/*
**  vertical format
*/
static vertical_sql(st_p, textvar)
fgw_stmttype *st_p;
loc_t *textvar;
{
    exprstack_t *e;
    int o;
    int doable;

    if (st_p->prefield)
	o=0;
    else
	o=st_p->headwidth;
    st_p->field=0;
    st_p->format=0;
    if (st_p->prerow)
	addstring_sql(textvar, st_p->prerow, NULL);
    while ((!status) && (e=sql_nexttoken(st_p->field, st_p)))
	oneperline_sql(st_p, textvar, e, o);
    if (st_p->postrow)
	addstring_sql(textvar, st_p->postrow, NULL);
    addstring_sql(textvar, "\n", NULL);
    sql_flush(textvar, 0);
}

/*
**  one field per line field output
*/
static oneperline_sql(st_p, textvar, e, o)
fgw_stmttype *st_p;
loc_t *textvar;
exprstack_t *e;
int o;
{
    int s;

/*
** headers first, if we have them
*/
    s=o+1;
    if (st_p->preheader)
	addstring_sql(textvar, st_p->preheader, NULL);
    if (st_p->headers && st_p->headers->entries>st_p->field)
    {
	 addstring_sql(textvar, st_p->headers->fmt[st_p->field].entry, NULL);
/*
**  work out how much padding we might need
*/
	 s-=st_p->headers->fmt[st_p->field].etype;
    }
    if (st_p->postheader)
	addstring_sql(textvar, st_p->postheader, NULL);
    else if (s>0)
	padline_sql(textvar, s);
/*
**  and then the actual field
*/
    if (st_p->prefield)
	addstring_sql(textvar, st_p->prefield, NULL);
    format_sql(textvar, e, st_p, o);
    if (st_p->postfield)
	addstring_sql(textvar, st_p->postfield, NULL);
    else
	addstring_sql(textvar, "\n", NULL);
    st_p->field++;
}

/* FIXME: plain full mode with headers but missing field format might want to
   trim/extend field to header width? (not last header) */
/*
**  full format mode
*/
static fullformat_sql(st_p, textvar, finish)
fgw_stmttype *st_p;
loc_t *textvar;
int finish;
{
    exprstack_t *e;
    char *p, *q;
    int c, i, r;

    st_p->format=0;
/*
**  output next format
*/
    do
    {
	st_p->field=0;
	if (!st_p->formats && st_p->prerow && !st_p->format)
	    addstring_sql(textvar, st_p->prerow, NULL);
/*
**  format all fields
*/
	while ((!status) && (e=sql_nexttoken(st_p->field, st_p)))
	{
	    st_p->field++;
	    if (st_p->prefield)
		addstring_sql(textvar, st_p->prefield, NULL);
	    format_sql(textvar, e, st_p, 0);
	    if (st_p->postfield)
		addstring_sql(textvar, st_p->postfield, NULL);
	}
/*
**  are we through with this format?
*/
	if (!st_p->formats || st_p->format>=st_p->formats->entries)
	{
	    if (st_p->postrow)
		addstring_sql(textvar, st_p->postrow, NULL);
	    else
		addstring_sql(textvar, "\n", NULL);
	    sql_flush(textvar, 0);
	    if (finish)
		st_p->format=0;
	    else
		return;
	}
    }
    while (!(status || (sql_nextrow(st_p), status=st_p->ca->sqlcode)));
}

/*
**  brief format
*/
static brief_sql(st_p, textvar)
fgw_stmttype *st_p;
loc_t *textvar;
{
    exprstack_t *e;
    char *f, b[MAXNUMLEN];
    int l, ll=0, ml=st_p->width;

    st_p->field=0;
    while ((!status) && (e=sql_nexttoken(st_p->field++, st_p)))
    {
	f=tostring_xpr(e, &b, NULL);
	l=strlen(f);
	if (ll+l>ml)
	   break;
	if (ml!=st_p->width)
	    addstring_sql(textvar, ",", NULL);
	addstring_sql(textvar, f, NULL);
	ml=st_p->width-1;
	ll+=l;
    }
    addstring_sql(textvar, "\n", NULL);
    sql_flush(textvar, 0);
}

/*
**  delimited format
*/
static delimited_sql(st_p, textvar)
fgw_stmttype *st_p;
loc_t *textvar;
{
    exprstack_t *e;
    int r;

    st_p->field=0;
    while ((!status) && (e=sql_nexttoken(st_p->field++, st_p)))
    {
	r=fgw_text(textvar)->nolines;
	format_sql(textvar, e, st_p, -1);
	addstring_sql(textvar, st_p->del, NULL);
    }
    addstring_sql(textvar, "\n", NULL);
    sql_flush(textvar, 0);
}

/*
**  adds non null empty string representation
*/
static emptystring_sql(t, e, st_p)
loc_t *t;
exprstack_t *e;
fgw_stmttype *st_p;
{
    if (st_p->del[0] && (e->type==CSTRINGTYPE) &&
	!xpr_isnull(e) && !strlen(e->val.string))
    {
	addstring_sql(t, st_p->esc, NULL);
	addstring_sql(t, " ", NULL);
    }
}

/*
**  format field
*/
static format_sql(t, e, st_p, ro)
loc_t *t;
exprstack_t *e;
fgw_stmttype *st_p;
int ro;
{
    int tok, nl, i, n, r;
    double d;
    char fld[MAXNUMLEN];
    char *p;
    fgw_fmtentry *fmt;
    void (*addstring)()=st_p->del[0]? addstringdel_sql: addstring_sql;

    nl=0;
    do
    {
	r=fgw_text(t)->nolines;
/*
** no format entry, here
*/
	if (!st_p->formats || st_p->format>=st_p->formats->entries)
	{
	    if (st_p->del[0])
	    {
		if (e->type==FGWBYTETYPE)
		    tobytestring_xpr(t, e);
		else
		    emptystring_sql(t, e, st_p);
	    }
/*
** if not first field & fully formatted, leave a space here
*/
	    else if (st_p->format && st_p->fmt_type==FMT_FULL)
		(*addstring)(t, " ", st_p);
	    (*addstring)(t, tostring_xpr(e, &fld, NULL), st_p);
	    tok=FLD_NEXT;
	}
/*
** if valid format entry
*/
	else if ((tok=(fmt=&st_p->formats->fmt[st_p->format])->etype)!=FLD_NEXT)
	{
/*
** if start of line & offset, pad with blanks here
*/
	    if (nl && ro>0)
	    {
		nl--;
		padline_sql(t, ro);
		r++;
	    }
	    fld[0]='\0';		/* in case of formatting errors */
/*
** got a format entry
*/
	    switch (tok)
	    {
	      case FLD_BLANK:
		break;
	      case FLD_NL:
/*
**  drop needless blanks other formats might have left
*/
		p=t->loc_buffer+t->loc_size-1;
		while (t->loc_size && *p--==' ')
		    t->loc_size--;
		(*addstring)(t, "\n", st_p);
		nl++;
		break;
	      case FLD_STRING:
		(*addstring)(t, fmt->entry, st_p);
		break;
	      case FLD_TAB:
		if (*(t->loc_buffer+t->loc_size-1)=='\n')
		    i=0;
		else
		    i=strlen_sql(t, r);
		padline_sql(t, 8*(1+i/8)-i);
		break;
	      case FLD_4gl:
/*
**  anything that's not float, int or dec gets converted to a float first
*/
		switch (e->type)
		{
		  case CDOUBLETYPE:
		  case SQLFLOAT:
		    i=rfmtdouble(e->val.real, fmt->entry, fld);
		    break;
		  case CDATETYPE:
		  case SQLDATE:
		    i=rfmtdate(e->val.intvalue, fmt->entry, fld);
		    break;
#ifdef HAS_DTFMT
		  case SQLDTIME:
		  case CDTIMETYPE:
		    i=dttofmtasc(e->val.datetime, fld, sizeof(fld),
				 fmt->entry);
		    break;
		  case SQLINTERVAL:
		  case CINVTYPE:
		    i=intofmtasc(e->val.interval, fld, sizeof(fld),
				 fmt->entry);
		    break;
#endif
		  case CINTTYPE:
		  case SQLINT:
		    i=rfmtlong(e->val.intvalue, fmt->entry, fld);
		    break;
		  case CDECIMALTYPE:
		  case SQLDECIMAL:
		  case CMONEYTYPE:
		  case SQLMONEY:
		    i=rfmtdec(e->val.decimal, fmt->entry, fld);
		    break;
		  default:
		    i=rfmtdouble(e->val.real, fmt->entry, fld);
		}
		if (!i)
		    (*addstring)(t, fld, st_p);
		break;
#ifdef BROKEN_DATE_FORMATTING
	      case FLD_date:
		if (e->type!=SQLDATE && e->type!=CDATETYPE)
		    status=rstrdate(xpr_tostring(e, &fld, NULL), &e->intvalue);
		else if (!rfmtdate(e->intvalue, fmt->entry, fld))
		    (*addstring)(t, fld, st_p);
		break;
#endif
	      case FLD_s:
	      case FLD_ds:
		switch (e->type)
		{
		  case CSTRINGTYPE:
		    i=strlen(e->val.string);
		    break;
		  default:
		    i=MAXNUMLEN;
		}
		if (i<fmt->esize)
		    i=fmt->esize;
		if (i<MAXNUMLEN)
		    i=MAXNUMLEN;
/*
** strings & plain format we can do straight
*/
		if (addstring==addstring_sql)
		{
		    if (fgw_resizebuffer(t, i))
		    {
			status=RC_NOMEM;
			return;
		    }
		    sprintf(t->loc_buffer+t->loc_size, fmt->entry,
			tostring_xpr(e, &fld, NULL));
		    t->loc_size+=strlen(t->loc_buffer+t->loc_size);
		    if (fgw_text(t)->nolines)
			i=fgw_text(t)->nolines-1;
		    else
			i=0;
		    fgw_recompindex(t, i);
		}
/*
** strings & all other formats we have to do it in two steps
*/
		else
		{
		    char *b, *s;

		    if (!(b=(char *) malloc(i+1)))
		    {
			status=RC_NOMEM;
			return;
		    }
		    sprintf(b, fmt->entry, tostring_xpr(e, &fld, NULL));
		    if (strlen(b))
			(*addstring)(t, b, st_p);
		    else if (tok==FLD_ds)
			emptystring_sql(t, e, st_p);
		    free(b);
		}
		break;
	      case FLD_i:
		i=xpr_toint(e, &n);
                if (!n)
                {
                    sprintf(fld, fmt->entry, i);
                    (*addstring)(t, fld, st_p);
                }
		break;
	      case FLD_f:
		d=xpr_todouble(e, &n);
                if (!n)
                {
                    sprintf(fld, fmt->entry, d);
                    (*addstring)(t, fld, st_p);
                }
		break;
	    }
	}
	if (status)		/* catch ENOMEMs */
	    return;
	if (ro>=0)
	{
/*
**  and now, make sure we do not exceed the maximum width
*/
	    while ((i=rightmargin_sql(t, r++, st_p->width, ro))>0);
	    if (i)
		return;
/*
**  and finally, if we had multiple lines (maybe a text blob?)
**  make sure that they are left margined decently
*/
	    while ((i=leftmargin_sql(t, r++, st_p->width, ro))>0);
	    if (i)
		return;
	}
	nl=*(t->loc_buffer+t->loc_size-1)=='\n';
	st_p->format++;
	fmt++;
    }
    while (tok!=FLD_NEXT && st_p->formats->entries>st_p->format);
}

/*
**  right margin specific line in blob
*/
static rightmargin_sql(t, r, rl, ro)
loc_t *t;
int r, rl, ro;
{
    int i, j, l;
    char *pd, *ps;

    if (r>fgw_text(t)->nolines || !fgw_text(t)->nolines)
	return 0;
    if ((l=strlen_sql(t, r))>rl)
    {
/*
**  see if we have to do clipping
*/
	pd=t->loc_buffer+fgw_text(t)->textindex[r-1]+rl;
	ps=pd;
	i=1;
	j=rl;
	while (j-- && *--pd==' ')
	    i--;
	pd++;
/*
**  resizing might be necessary
*/
	if (fgw_resizebuffer(t, i+ro))
	{
	    status=RC_NOMEM;
	    return -1;
	}
/*
**  make room for NL & padding
*/
	fgw_move(pd+ro+1, ps, t->loc_size-fgw_text(t)->textindex[r-1]-rl);
/*
**  adj blob size
*/
	t->loc_size+=i+ro;
/*
**  add NL & padding
*/
	*pd++='\n';
	i=ro;
	while (i--)
	    *pd++=' ';
/*
** finally recompute line index
*/
	fgw_recompindex(t, r-1);
	return 1;
    }
    return 0;
}

/*
**  left & optionally right margin specific line in blob
*/
static leftmargin_sql(t, r, rl, ro)
loc_t *t;
int r, rl, ro;
{
    int i, l, nl, lo;
    char *pd, *ps;

    if (r>fgw_text(t)->nolines || !fgw_text(t)->nolines)
	return 0;
    l=strlen_sql(t, r);
    if (l+ro>rl)
    {
	nl=rl;
	i=1;
	lo=l+ro-rl;
    }
    else
    {
	nl=l+ro;
	i=0;
	lo=0;
    }
    ps=t->loc_buffer+fgw_text(t)->textindex[r-1]+nl-ro;
/*
**  either margin or split to do
*/
    if (i || ro)
    {
/*
**  see if we have to do clipping
*/
	while (ps>t->loc_buffer && *--ps==' ')
	    i--;
	ps++;
	pd=ps+i+ro;
/*
**  resizing might be necessary
*/
	if (fgw_resizebuffer(t, i+ro))
	{
	    status=RC_NOMEM;
	    return -1;
	}
/*
**  make room for NL & padding
*/
	fgw_move(pd, ps, t->loc_size-fgw_text(t)->textindex[r]+lo);
/*
**  adj blob size
*/
	t->loc_size+=i+ro;
/*
**  add a NL
*/
	*--pd='\n';
/*
**  make room for padding;
*/
	pd=t->loc_buffer+fgw_text(t)->textindex[r-1]+ro;
	fgw_move(pd, pd-ro, nl-ro);
/*
**  pad
*/
	i=ro;
	while (i--)
	    *--pd=' ';
/*
** finally recompute line index
*/
	fgw_recompindex(t, r-1);
    }
    return 1;
}

/*
**  returns the length of the last line in the blob
*/
static strlen_sql(t, r)
loc_t *t;
int r;
{
    int s;

    if (!r)
	return 0;
    s=fgw_text(t)->textindex[r]-fgw_text(t)->textindex[r-1];
    if (r<fgw_text(t)->nolines || *(t->loc_buffer+t->loc_size-1)=='\n')
	s--;
    return s;
}

/*
** add a string to text variable
*/
static void addstring_sql(textvar, str, st_p)
loc_t *textvar;
char *str;
fgw_stmttype *st_p;
{
    int l, s;

    if (!str)
	return;
    s=strlen(str);
    if (!s)
	return;
    if (fgw_resizebuffer(textvar, s))
    {
	status=RC_NOMEM;
	return;
    }
    fgw_move(textvar->loc_buffer+textvar->loc_size, str, s);
    textvar->loc_size+=s;
    if (fgw_text(textvar)->nolines)
	l=fgw_text(textvar)->nolines-1;
    else
	l=0;
    fgw_recompindex(textvar, l);
}

/*
** add a string to text variable
*/
static void addstringdel_sql(textvar, str, st_p)
loc_t *textvar;
char *str;
fgw_stmttype *st_p;
{
    int l, s;
    char *d;

    if (!str)
	return;
    s=strlen(str);
    if (!s)
	return;
    if (fgw_resizebuffer(textvar, 2*s))
    {
	status=RC_NOMEM;
	return;
    }
    for (d=textvar->loc_buffer+textvar->loc_size, l=s; l; l--)
    {
        if (*str=='\n' || *str==st_p->del[0])
	{
	    *d++=st_p->esc[0];
	    textvar->loc_size++;
	}
	*d++=*str++;
	textvar->loc_size++;
    }
    if (fgw_text(textvar)->nolines)
	l=fgw_text(textvar)->nolines-1;
    else
	l=0;
    fgw_recompindex(textvar, l);
}

/*
**  converts expr to string taking care of byte columns
**  for display purposes
*/
static char *tostring_xpr(e, b, n)
exprstack_t *e;
char *b;
int *n;
{
    if (e->type==FGWBYTETYPE)
    {
	if (n)
	    *n=xpr_isnull(e);
	return "<BYTE value>";
    }
    else
	return xpr_tostring(e, b, n);
}

/*
**  converts byte to hex string sequence
*/
static tobytestring_xpr(t, e)
loc_t *t;
exprstack_t *e;
{
    int l, n;
    char *d, *s;

    if (e->length<=0)
	return;
    if (fgw_resizebuffer(t, 2*e->length))
    {
	status=RC_NOMEM;
	return;
    }
    for (d=t->loc_buffer+t->loc_size, 
	 s=e->val.string, l=e->length; l; l--, s++)
    {
	n=*s >> 4;
	*d++=n>9? 'A'-10+n: '0'+n;
	n=*s & 0xF;
	*d++=n>9? 'A'-10+n: '0'+n;
	t->loc_size+=2;
    }
}

/*
**  adds spaces to last line in blob
*/
static padline_sql(textvar, c)
loc_t *textvar;
int c;
{
    int i, l;
    char *p;

    if (c<1)
	return;
    if (fgw_resizebuffer(textvar, c))
    {
	status=RC_NOMEM;
	return;
    }
    p=textvar->loc_buffer+textvar->loc_size;
    for (i=0; i<c; i++)
	*p++=' ';
    textvar->loc_size+=c;
    if (fgw_text(textvar)->nolines)
	l=fgw_text(textvar)->nolines-1;
    else
	l=0;
    fgw_recompindex(textvar, l);
}

/*
**  allocates a fmt structure
*/
fgw_fmttype *fgw_fmtstart()
{
    fgw_fmttype *h;

    h=(fgw_fmttype *) malloc(sizeof(fgw_fmttype)+
			  (STARTENTRYSIZE-1)*sizeof(fgw_fmtentry));
    h->entries=0;
    h->size=STARTENTRYSIZE;
    return(h);
}

/*
**  adds an entry to a fmt structure
*/
fgw_fmtadd(h, e)
fgw_fmttype **h;
char *e;
{
    fgw_fmttype *s;
    fgw_fmtentry *el;
    int c;

    if ((*h)->size==(*h)->entries)
    {
	s=*h;
	(*h)->size+=STARTENTRYSIZE;
	if (!(*h=(fgw_fmttype *) realloc(*h, sizeof(fgw_fmttype)+
			((*h)->size-1)*sizeof(fgw_fmtentry))))
	{
/*
** not enough space to realloc - we have lost whatever entry we had in
** the fgw_fmt struct, thus free everything there to avoid a memory leak
*/
	    for (c=0; c<s->entries; c++)
		free(s->fmt[c].entry);
	    return(0);
	}
    }
    el=(fgw_fmtentry *) &(*h)->fmt+(*h)->entries++;
    el->entry=e;
    el->etype=0;
    el->esize=0;
    return(1);
}

/*
**  allocates & adds an entry to a fmt structure
*/
char *fgw_fmtnew(h, s)
fgw_fmttype **h;
int s;
{
    char *c;

    if (c=(char *) malloc(s))
	if (!fgw_fmtadd(h, c))
	{
	    free(c);
	    c=NULL;
	}
    return(c);
}

/*
**  deallocates a fmt structure
*/
fgw_fmtclear(h)
fgw_fmttype *h;
{
    int i;

    for (i=0; i<h->entries; i++)
	free(h->fmt[i].entry);
    free(h);
}
