/*
	CSQXC.h  -  SQSL interpreter definitions, expression stack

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

#ifndef CSQXC_H
#ifndef FGWSOURCE
#include <sqltypes.h>
#include <datetime.h>
#include <decimal.h>
#else
/*
** sources can't be expected to include IFMX esql/c stuff, as in general
** two different include paths containing files by the same name (think sqlca.h
** or sqlda.h) lead to conflicts, yet they need to know about these mostly for
** conversion issues. so in case of emergency, we let them know about the
** bare minimum:
*/

/* FIXME: this needs to be in sync with IFMX esql/c header files! */

#define CINTTYPE        102
#define CDOUBLETYPE     105
#define CDECIMALTYPE    107
#define CSTRINGTYPE     109
#define CDATETYPE       110
#define CMONEYTYPE      111
#define CDTIMETYPE      112
#define CINVTYPE        115

#define DECSIZE 16
typedef struct decimal
{
    short dec_exp;		/* base 100 exponent */
    short dec_pos;		/* positive: 1, negative: 0, null: -1 */
    short dec_ndgts;		/* significant digits */
    char dec_dgts[DECSIZE];	/* digits (base 100) */
} dec_t;

typedef struct dtime
{
    short dt_qual;
    dec_t dt_dec;
} dtime_t;

typedef struct intrvl
{
    short in_qual;
    dec_t in_dec;
} intrvl_t;

#define TU_YEAR 0
#define TU_MONTH 2
#define TU_DAY 4
#define TU_HOUR 6
#define TU_MINUTE 8
#define TU_SECOND 10
#define TU_FRAC 12
#define TU_F1 11
#define TU_F2 12
#define TU_F3 13
#define TU_F4 14
#define TU_F5 15

#define TU_END(qual) (qual & 0xf)
#define TU_START(qual) ((qual>>4) & 0xf)
#define TU_LEN(qual) ((qual>>8) & 0xff)

#define TU_ENCODE(len,s,e) (((len)<<8) | ((s)<<4) | (e))
#define TU_DTENCODE(s,e) TU_ENCODE(((e)-(s)+((s)==TU_YEAR?4:2)), s, e)
#define TU_IENCODE(len,s,e) TU_ENCODE(((e)-(s)+(len)),s,e)

#define loc_t void
#endif
#include "chstc.h"

typedef struct exprstack
{
    int type;			/* see sqltypes.h */
    int flags;			/* ever present */
    int length;			/* length indicator for blobs
				   -1 is a null indicator */
    int count;			/* # of expressions in list */
    union
    {
	char *string;		/* strings */
	int intvalue;		/* integers */
	double real;		/* floats */
	dec_t *decimal;		/* decimals & money */
	dtime_t *datetime;	/* datetimes */
	intrvl_t *interval;	/* intervals */
	hst_t identifier;	/* identifiers */
    } val; 
} exprstack_t;

/* should be safe values */
#define FGWIDTYPE	1000		/* hash table entry */
#define FGWBYTETYPE	1001		/* unhandleable expression type! */
#define FGWVARTYPE	CSTRINGTYPE	/* backwards compatibility */

/*
** conversion functions forward declarations
*/
int xpr_toboolean();
int xpr_toint();
int xpr_todate();
double xpr_todouble();
dtime_t *xpr_todtime();
intrvl_t *xpr_toinv();
dec_t *xpr_todecimal();
char *xpr_tostring();
char *xpr_tofmtstring();

/*
** function API forward declariations
*/
char *xpr_malloc();
exprstack_t *xpr_arglist();
void xpr_pushresult();
void xpr_no();

#define FGW_EXPRDURATION 0
#define FGW_STMTDURATION 1

#define CSQXC_H
#endif
