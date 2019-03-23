%{
/*
	CSQPY.y  -  SQSL interpreter parser and scanner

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
#include <pwd.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>
#include <stdio.h>


#include "ccmnc.h"
#include "ccmpc.h"
#include "cfioc.h"
#include "chstc.h"
#include "csqec.h"
#include "csqhc.h"
#include "csqoc.h"
#include "csqpc.h"
#include "csqrc.h"
#include "csqsc.h"
#include "csqxc.h"
#include <sqlca.h>

#ifndef YYBISON
#define yyparse yyparse_sqp     /* just in case we decide to have */
#define yylex yylex_sqp         /* multiple parsers */
#define yyerror yyerror_sqp
#define yyval yyval_sqp
#define yylval yylval_sqp
#define yyvs yyvs_sqp
#define yycheck yycheck_sqp
#define yychar yychar_sqp
#define yylhs yylhs_sqp
#define yylen yylen_sqp
#define yydefred yydefred_sqp
#define yydgoto yydgoto_sqp
#define yysindex yysindex_sqp
#define yyrindex yyrindex_sqp
#define yygindex yygindex_sqp
#define yytable yytable_sqp
#endif

#define FAIL(e)		{ \
			    status=e; \
			    yyerror(""); \
			    YYERROR; \
			}

#define FAILSYN		{ \
			    yyerror(""); \
			    YYERROR; \
			}

#define FAILCHECK	if (status) \
			{ \
			    yyerror(""); \
			    YYERROR; \
			}

#define FAILTEST(a)	if (status==a) \
			{ \
			    yyerror(""); \
			    YYERROR; \
			}

#define NUMTOKENS (sizeof(tokenlist)/sizeof(tokenlist_t))
#define STRINGCONVSIZE 30

/*
** function & reserved words descriptor list
*/
typedef struct tokenlist
{
    char *name;
    int (*func)();
    int type;
    int alttype;
    int parms;
    struct tokenlist *next;
} tokenlist_t;

/*
** parser kludges
*/
#define NOOPTION	0x0000
#define STMTHACK	0x0001
#define EXPRHACK	0x0002
#define LASTHACK	0x0004

#define PREPAREHACK	0x0008
#define DMLHACK		0x0010
#define SELECTHACK	0x0020
#define SQLHACK		0x0040
#define FOREACHHACK	0x0080

#define DTHACK		0x0100
#define FUNCHACK	0x0200

#define RESVARHACK	0x0400
#define SAFECOPYHACK	0x0800

#define AGGREGATEHACK	0x1000
#define VALUESHACK	0x2000

/*
** runtime hacks
*/
#define RT_HASHASH	0x0001
#define RT_HASSUB1	0x0002
#define RT_HASSUB2	0x0004
#define RT_SAFECOPY	0x0008
#define RT_RESVAR	0x1000
#define RT_HASHVAR	0x2000

/*
** stack markers and flags
*/
#define EMPTYMARKER	-1
#define RETSTACK	 0x0001
#define HASHONSTACK	 0x0002
#define NOTONTSS	 0x0004

/*
** parser and scanner state
*/
static parserstate_t *pstate;
static int delimident=-1;

/*
** fork/exec status
*/
static int is_child=0;
static int childstatus=0;

/*
** stack memory (dis)allocation
*/
#define fgw_smalloc(s) fgw_tssmalloc(&pstate->exphead, s)
#define fgw_sfree(str) fgw_tssfree(&pstate->exphead, str)

/*
** intermediate buffers for ops
*/
static int iholder1, iholder2;
static double fholder1, fholder2;
static dec_t *dholder1, *dholder2;
static char *sholder1, *sholder2;
static int nullind;

/*
** current statements:
**
** sql move op: statement stack
*/
typedef struct {
    fgw_stmttype *stmt;
    char *sqlstart;
    char *sqlend;
    char sqlsv;
} stmtstack_t;

#define STMTSTACKSZ 2
stmtstack_t stmtstack[STMTSTACKSZ], *ssp;
int stmtcnt;

/*
** column() op: current statement
** this normally corresponds to stmtstack[0].stmt, but just for clarity...
*/
fgw_stmttype *curstmt;

/*
** forward declarations
**
** runtime execution
*/
static instruction_t *sqt_newinstr();
static instruction_t *sqt_setjump();
static void sqt_emptypcode();
static void sqt_swappcode();
static int sqt_jump();

static int sqt_aggrbreak();
static int sqt_aggrcont();
static int sqt_column();

static int sqt_constant();
static int sqt_identifier();
static int sqt_variable();
static int sqt_dohashstar();
static int sqt_to();
static int sqt_emptylist();
static int sqt_listcount();
static int sqt_checkfunc();
static int sqt_assign();
static int sqt_assign2();
static int sqt_assign3();

static int sqt_whenbool();
static int sqt_whenexpr();
static int sqt_elseexpr();

static int sqt_dpipe();
static int sqt_picture();
static int sqt_add();
static int sqt_sub();
static int sqt_mul();
static int sqt_div();
static int sqt_units();
static int sqt_tointeger();
static int sqt_todouble();
static int sqt_todecimal();
static int sqt_todate();
static int sqt_todatetime();
static int sqt_tointerval();
static int sqt_tostring();
static int sqt_tobyte();
static int sqt_plus();
static int sqt_minus();

static int sqt_in();
static int sqt_inend();
static int sqt_ni();
static int sqt_niend();
static int sqt_between();
static int sqt_matches();
static int sqt_like();
static int sqt_and();
static int sqt_or();
static int sqt_not();
static int sqt_isnull();
static int sqt_eq();
static int sqt_ne();
static int sqt_gt();
static int sqt_ge();
static int sqt_lt();
static int sqt_le();

/*
** known functions
*/
static int user_sqp();
static int wait_sqp();

/*
** clone support
*/
static int dofork_sqp();
static int dowaitpid_sqp();

/*
** stack manipulation and expression conversion
*/
static char *fgw_getstring();
static char *fgw_getvar();
static void fgw_freetssstack();
static int fgw_exprtype();
static int fgw_optype();
static int fgw_compare();
static void fgw_2int();
static int fgw_2decimal();
static void fgw_2double();
static void fgw_2string();
static int fgw_qualifier();
static int inaddsub_sqp();
static int inadd();
static int insub();
static void dtadd_sqp();
static void dtaddinv_sqp();
static void dtsub_sqp();
static void dtsubinv_sqp();
static int fgw_cvvar();
static int fgw_evalhash();
static void fgw_setint();
static void fgw_setdouble();

/*
** parser
*/
static void yyerror();
static int yylex();
%}

%union {
char		*var;		/* variable names */
tokenlist_t	*fntok;		/* function descriptors */
int 		(*func)();	/* function pointers */
instruction_t	*node;		/* instruction generation */
instruction_t	instr;		/* intermediate instructions */
exprstack_t	stack;		/* expression result */
char 		*tstart;	/* token start in source - for sql hacks */
fgw_fdesc	*fd;		/* output statements */
}

%type <fd>	output append
%type <stack>	user as con src
%type <var>	fselect fsel1 cursor
%type <tstart>  dstcl1 dstcl2
%type <stack>	retlist
%type <stack>	fnproc breaks ftype fspec done
%type <stack>	flist
%type <node>	ovarcl
%type <instr>	ovarcl1 ivarcl dvarcl
%type <stack>	ivarcl1
%type <instr>	rangecl
%type <stack>	t_elist
%type <stack>	t_elst1
%type <stack>	incl nullcl unitcl unitcls unitcle fractcl
%type <instr>	qualcl
%type <instr>	typecl
%type <stack>	castql
%type <stack>	betweencl mrexcl lrexcl

%token <tstart>	END INSERT SELECT EXECUTE CALL INTO USING FORMAT
%token <stack>	CNST
%token <var>	VAR
%token <fntok>	FNCT FNDP FNDN /* need to differentiate between datetime
				  functions with & without args */
%token <fntok> PFIXFNCT

/* these are used to force different parsing modes, and ensure
   that all tokens have been shifted before executing commands */
%nonassoc XPRTOK VARTOK VASTOK LASTOK

%nonassoc BEGIN IMMEDIATE COMPOUND S_END
%nonassoc QUIT
%nonassoc FOR FOREACH WHILE CLONE PARENT WAIT IF ELIF ELSE FI THEN DONE C_END
%nonassoc CONTINUE BREAK EXIT
%nonassoc DISPLAY LET DISPOSE INVOKE LOAD UNLOAD WHENEVER
%nonassoc PIPE APPEND OUTPUT WRITE INPUT READ WIDTH
%nonassoc SELECT INSERT DELETE UPDATE EXECUTE CREATE END PREPARE FREE
%nonassoc CONNECT DISCONNECT SET CONNECTION AS USER SOURCE
%nonassoc CURSOR WITH HOLD
%nonassoc SQLTOK PROCEDURE FUNCTION
%nonassoc ERROR LOG STOP DEFAULT PLAIN HTML RETURNING
%nonassoc IN AGGREGATE INTO USING FORMAT PATTERN FROM TO BY DELIMITER
%nonassoc BRIEF VERTICAL FULL DELIMITED BINARY HEADERS
%nonassoc TEMP SCRATCH EXTERNAL
%nonassoc COLUMN PICTURE CASE WHEN IS NULLVALUE
%nonassoc BETWEEN MATCHES LIKE ESCAPE
%nonassoc TYPEINT TYPEFLOAT TYPEDEC TYPEMONEY TYPEDTIME TYPEINTVL TYPEDATE
%nonassoc TYPESTRING TYPEBYTE
%nonassoc YEAR MONTH DAY HOUR MINUTE SECOND FRACTION

%right ASSIGN
%right PFIXFNCT
%left OR
%left AND
%nonassoc '=' EQ NEQ '<' LEQ '>' GEQ
%right NOT
%left DPIPE
%left '-' '+'
%left '*' '/'
%nonassoc CAST
%left NEG PLUS
%left UNITS
%right '$'

/*
** Grammar
*/

%% 
target:   XPRTOK t_aexp	{
/*
** reposition lex pointer to first unparsed char
*/
			    if (yychar==0)
				pstate->ibufp--;
			    else if (yychar>0)
				pstate->ibufp=pstate->tokstart;
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			    YYACCEPT;
			}
	| VARTOK ovarcl	{
/*
** reposition lex pointer to first unparsed char
*/
			    if (yychar==0)
				pstate->ibufp--;
			    else if (yychar>0)
				pstate->ibufp=pstate->tokstart;
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			    YYACCEPT;
			}
	| VASTOK assign1	{
/*
** reposition lex pointer to first unparsed char
*/
			    if (yychar==0)
				pstate->ibufp--;
			    else if (yychar>0)
				pstate->ibufp=pstate->tokstart;
			    YYACCEPT;
			}
	| { pstate->parseroptions|=LASTHACK; } stmt
;
/*
** pay attention to the kludges in yylex! we essentially look ahead 2 tokens
** to substantially simplify actions on a whole host of END, SET and
** EXECUTE statements
*/
stmt:     S_END COMPOUND LASTOK {
			    if (!pstate->control.count)
				FAILSYN;
			    switch (((controlstack_t *)
					fgw_stackpeek(&pstate->control))->state)
			    {
			      case S_COMPOUND:
			      case S_DISCOMP:
				break;
			      default:
				FAILSYN;
			    }
			} newstcl tmpcon LASTOK	{
			    controlstack_t *c;

			    if ((c=((controlstack_t *)
				fgw_stackpeek(&pstate->control)))->state)
			    {
				ssp->sqlend=c->text_end;
				ssp->sqlsv=*ssp->sqlend;
				*ssp->sqlend='\0';
				sql_run(c->text_start, ssp->stmt,
					pstate->touch);
				sql_freestatement(ssp->stmt);
				status=ssp->stmt->ca->sqlcode;
				ssp->stmt=NULL;
				if (status!=RC_NROWS)
				    if (pstate->error_cont)
					status=0;
				    else
					FAILCHECK
			    }
			    fgw_stackdrop(&pstate->control, 1);
			}
	| S_END IMMEDIATE LASTOK	{
			    if (!pstate->control.count)
				FAILSYN;
			    switch (((controlstack_t *)
					fgw_stackpeek(&pstate->control))->state)
			    {
			      case S_DISIMM:
			      case S_IMMEDIATE:
				break;
			      default:
				FAILSYN;
			    }
			    fgw_stackdrop(&pstate->control, 1);
			}
	| BEGIN IMMEDIATE lastok	{
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    if (pstate->control.count)
				switch (((controlstack_t *)
				    fgw_stackpeek(&pstate->control))->state)
				{
				  case S_ACTIVE:
				    c.state=S_IMMEDIATE;
				    break;
				  case S_IMMEDIATE:
				  case S_DISIMM:
				  case S_COMPOUND:
				  case S_DISCOMP:
				  case S_INPROC:
				  case S_DISPROC:
				    FAILSYN;
				    break;
				  default:
				    c.state=S_DISIMM;
				}
			    else
				c.state=S_IMMEDIATE;
			    fgw_stackpush(&pstate->control, &c);
			}
	| BEGIN COMPOUND lastok	{
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    if (pstate->control.count)
				switch (((controlstack_t *)
				    fgw_stackpeek(&pstate->control))->state)
				{
				  case S_ACTIVE:
				    c.state=S_COMPOUND;
				    break;
				  case S_IMMEDIATE:
				  case S_DISIMM:
				  case S_COMPOUND:
				  case S_DISCOMP:
				  case S_INPROC:
				  case S_DISPROC:
				    FAILSYN;
				    break;
				  default:
				    c.state=S_DISCOMP;
				}
			    else
				c.state=S_COMPOUND;
			    fgw_stackpush(&pstate->control, &c);
			}
	| LASTOK
	| {
	    int s;
	    controlstack_t *c;

	    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
	    s=pstate->control.count? c->state: S_ACTIVE;
	    switch (s)
	    {
	      case S_IMMEDIATE:
		if (!(ssp->stmt=sql_newstatement(pstate)))
		    FAIL(RC_NOMEM)
		sql_setstmtcon(ssp->stmt, sql_getconnection(),
			       NULL, pstate);
		status=ssp->stmt->ca->sqlcode;
		FAILCHECK
		sql_run(ssp->sqlstart, ssp->stmt,
			pstate->touch);
		sql_freestatement(ssp->stmt);
		status=ssp->stmt->ca->sqlcode;
		ssp->stmt=NULL;
		if (status!=RC_NROWS)
		    if (pstate->error_cont)
			status=0;
		    else
			FAILCHECK

		/* fallthrough */
	      case S_DISIMM:
	      case S_DISCOMP:
		YYACCEPT;
		break;
	      case S_COMPOUND:
		if (!c->text_start)
		    c->text_start=ssp->sqlstart;
		c->text_end=ssp->sqlend;
	    }
	  } stmt1
;
stmt1:	  QUIT LASTOK	{
			    if (pstate->quit)
				pstate->ca.sqlcode=status=RC_QUIT;
			    else
				FAILSYN;
			}
	| END fnproc	{
			    if (!pstate->control.count)
				FAILSYN;
			    if (((controlstack_t *)
				fgw_stackpeek(&pstate->control))->stmt_type!=
				$2.type)
				FAILSYN;
			} newstcl tmpcon LASTOK	{
			    controlstack_t *c;

			    if ((c=((controlstack_t *)
				fgw_stackpeek(&pstate->control)))->state)
			    {
				sql_run(c->text_start, ssp->stmt,
					pstate->touch);
				sql_freestatement(ssp->stmt);
				status=ssp->stmt->ca->sqlcode;
				ssp->stmt=NULL;
				if (status!=RC_NROWS)
				    if (pstate->error_cont)
					status=0;
				    else
					FAILCHECK
			    }
			    fgw_stackdrop(&pstate->control, 1);
			}
	| CREATE fnproc	{
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    c.stmt_type=$2.type;
			    if (pstate->control.count)
				switch (((controlstack_t *)
				    fgw_stackpeek(&pstate->control))->state)
				{
				  case S_ACTIVE:
				    c.state=S_INPROC;
				    break;
				  case S_INPROC:
				  case S_DISPROC:
				    FAILSYN;
				    break;
				  default:
				    c.state=S_DISPROC;
				}
			    else
				c.state=S_INPROC;
			    c.text_start=$<tstart>1;
			    fgw_stackpush(&pstate->control, &c);
			    YYACCEPT;
			}
	| {
	    int s;

	    s=pstate->control.count? ((controlstack_t *)
		fgw_stackpeek(&pstate->control))->state: S_ACTIVE;
	    switch (s)
	    {
	      case S_INPROC:
	      case S_DISPROC:
		YYACCEPT;
	    }
	  } stmt2
;
fnproc:	  FUNCTION	{ $$.type=FUNCTION; }
	| PROCEDURE	{ $$.type=PROCEDURE; }
;
/*
** control statements: terminators
*/
stmt2:	  {
/*
** if we don't have to do anything, we don't parse, just accept
*/
	    if (pstate->control.count &&
		((controlstack_t *) fgw_stackpeek(&pstate->control))->state<
							S_ACTIVE)
	    {
		controlstack_t c;

		byfill(&c, sizeof(c), 0);
		c.stmt_type=yychar;
		c.state=S_DISABLED;
		fgw_stackpush(&pstate->control, &c);
		YYACCEPT;
	    }
	  } ctrl
	| done LASTOK	{
			    controlstack_t *c;
			    exprstack_t *e, *v;
			    hst_t iv, pv, rv;
			    int pid;

			    if (!pstate->control.count)
				FAILSYN
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    if ($1.type!=DONE && $1.type!=c->stmt_type)
				FAILSYN
			    switch(c->stmt_type)
			    {
			      case FOR:
				if (c->state!=S_DISABLED &&
				    c->element<c->forcount)
				{
				    status=sqt_execute(&c->destvar, NULL);
				    FAILCHECK;
				    v=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				    c->element++;
				    e=(exprstack_t *)
					fgw_stackpeek(&pstate->exprlist)-
					    c->forcount+c->element;
				    xpr_setvar(pstate->vars, e, v->val.identifier);
				    c->state=S_ACTIVE;
				    pstate->phase1=c->phase1;
				}
				else
				{
				    if (c->forcount)
				    {
					e=(exprstack_t *)
					    fgw_stackpeek(&pstate->exprlist)-
						c->element;
					while (c->element--)
					    fgw_freetssstack(++e);
					fgw_stackdrop(&pstate->exprlist,
							c->forcount);
				    }
				    fgw_stackdrop(&pstate->control, 1);
				}
				break;
			      case FOREACH:
				if (c->state!=S_DISABLED)
				{
				    if (c->stmt->fmt_type!=FMT_NULL &&
					pstate->curr_fd!=c->curr_fd)
				    {
					closeoutput_sql();
					sql_openfile(pstate->txtvar, c->curr_fd);
					pstate->curr_fd=c->curr_fd;
				    }
				    c->state=S_ACTIVE;
				    sql_dorows(c->stmt, pstate->txtvar, 0);
				    if (status==SQLNOTFOUND)
				    {
					if (c->stmt->fmt_type!=FMT_NULL)
					    pstate->style=c->style;
					status=0;
					c->state=S_DISABLED;
				    }
				    else if (!risnull(CINTTYPE, (char *) &status))
					if (pstate->error_cont)
					    status=0;
					else
					    FAILCHECK
				}
				if (c->state==S_DISABLED)
				{
				    if (c->stmt)
					if (c->stmt->st_entry.signature &
					      SS_INTERNAL)
					    sql_closestatement(c->stmt);
					else
					    sql_freestatement(c->stmt);
				    if (c->curr_fd &&
					c->curr_fd!=(fgw_fdesc *) -1)
				    c->curr_fd->fd_refcount--;
				    fgw_stackdrop(&pstate->control, 1);
				}
				else
				    pstate->phase1=c->phase1;
				break;
			      case WHILE:
				if (c->state!=S_DISABLED)
				{
				    c->nextphase1=pstate->phase1;
				    pstate->phase1=c->phase1;
				    c->state=S_WHILE;
				}
				else
				    fgw_stackdrop(&pstate->control, 1);
				break;
			      case CLONE:
				if (c->flags & CS_ISCHILD)
			        {
				    pstate->ca.sqlcode=status=RC_EXIT;
				    fgw_stackdrop(&pstate->control, 1);
				}
				else if (c->state!=S_DISABLED &&
					 c->element<c->forcount)
				{
				    int pid;

				    status=sqt_execute(&c->destvar, NULL);
				    FAILCHECK;
				    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				    iv=e->val.identifier;
				    c->element++;
				    fgw_hstidxadd(pstate->vars, iv, CINTTYPE,
					  0, (char *) &c->element);
				    status=sqt_execute(&c->clone, NULL);
				    FAILCHECK;
				    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				    pv=e->val.identifier;
				    pid=dofork_sqp(&pstate->exprlist);
				    fgw_hstidxadd(pstate->vars, pv, CINTTYPE,
					  0, (char *) &pid);
				    pstate->phase1=c->phase1;
			    	    c->flags|=pid? 0: CS_ISCHILD;
				    c->state=pid? S_DISPAR: S_ACTIVE;
				}
				else
				    fgw_stackdrop(&pstate->control, 1);
				break;
			      case WAIT:
				if (c->state!=S_DISABLED &&
				    c->element<c->forcount)
				{
				    status=sqt_execute(&c->destvar, NULL);
				    FAILCHECK;
				    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				    rv=e->val.identifier;
				    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				    pv=e->val.identifier;
				    c->element++;
				    e=(exprstack_t *)
					fgw_stackpeek(&pstate->exprlist)-
					    c->forcount+c->element;
				    xpr_setvar(pstate->vars, e, pv);
				    pid=xpr_toint(e, NULL);
				    childstatus=0;
				    pid=dowaitpid_sqp(pid);
				    fgw_hstidxadd(pstate->vars, rv, CINTTYPE,
					  0, (char *) &childstatus);
				    c->state=S_ACTIVE;
				    pstate->phase1=c->phase1;
				}
				else
				{
				    if (c->forcount)
				    {
					e=(exprstack_t *)
					    fgw_stackpeek(&pstate->exprlist)-
						c->element;
					while (c->element--)
					    fgw_freetssstack(++e);
					fgw_stackdrop(&pstate->exprlist,
							c->forcount);
				    }
				    fgw_stackdrop(&pstate->control, 1);
				}
				break;
			      default:
				FAILSYN;
			    }
			}
	| elif		{
			    controlstack_t *c;

			    if (!pstate->control.count)
				FAILSYN;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    if (c->stmt_type!=IF)
				FAILSYN;
			    if (c->state!=S_IF)
			    {
				c->state=S_DISABLED;
				YYACCEPT;
			    }
			} allexp then lastok {
			    controlstack_t *c;
			    exprstack_t *s;
			    int r, n;
 
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    r=xpr_toboolean(s, &n);
			    fgw_freetssstack(s);
			    if (n || !r)
				c->state=S_IF;
			    else
				c->state=S_ACTIVE;
			}
	| ELSE lastok	{
			    controlstack_t *c;

			    if (!pstate->control.count)
				FAILSYN;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    if (c->stmt_type!=IF)
				FAILSYN;
			    if (c->state==S_IF)
				c->state=S_ACTIVE;
			    else
				c->state=S_DISABLED;
			}
	| endif LASTOK	{
			    controlstack_t *c;

			    if (!pstate->control.count)
				FAILSYN;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    if (c->stmt_type!=IF)
				FAILSYN;
			    fgw_stackdrop(&pstate->control, 1);
			}
	| PARENT lastok {
			    controlstack_t *c;

			    if (!pstate->control.count)
				FAILSYN;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    if (c->stmt_type!=CLONE)
				FAILSYN
			    else if (c->flags & CS_ISCHILD)
			    {
				if (c->state==CS_ISCHILD)
				    FAILSYN
				c->state=S_DISCLD;
			    }
			    else if (c->state==S_DISPAR)
				c->state=S_ACTIVE;
			    else if (c->state==S_ACTIVE)
				FAILSYN
			}
	| { 
	    if (pstate->control.count &&
		((controlstack_t *) fgw_stackpeek(&pstate->control))->state!=
		  S_ACTIVE)
		YYACCEPT;
	  } plain

;
done:	  DONE		{ $$.type=DONE }
	| C_END FOR	{ $$.type=FOR }
	| C_END FOREACH	{ $$.type=FOREACH }
	| C_END WHILE	{ $$.type=WHILE }
	| C_END CLONE	{ $$.type=CLONE }
	| C_END WAIT	{ $$.type=WAIT }
;
elif:	  ELIF
	| ELSE IF
;
endif:	  FI
	| C_END IF
;
/*
** control statements: openers
*/
ctrl:	  FOR ovarcl	{
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    sqt_swappcode(&pstate->pcode, &c.destvar);
			    c.stmt_type=FOR;
			    fgw_stackpush(&pstate->control, &c);
			    pstate->parseroptions|=SAFECOPYHACK;
			} IN elist lastok 	{
			    controlstack_t *c;
			    exprstack_t *e, *v;

			    pstate->parseroptions&=~SAFECOPYHACK;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    status=sqt_execute(&c->destvar, NULL);
			    FAILCHECK;
			    v=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    e=xpr_arglist(&pstate->exprlist, &c->forcount);
			    c->element=1;
			    c->state=S_ACTIVE;
			    c->phase1=pstate->phase1;
			    xpr_setvar(pstate->vars, e, v->val.identifier);
			}
	| FOREACH fselect aggcl into format LASTOK {
			    int r=0;
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    c.stmt_type=FOREACH;
			    c.state=S_ACTIVE;
			    c.phase1=pstate->phase1;
			    if (ssp->stmt->fmt_type!=FMT_NULL)
			    {
				c.style=pstate->style;
				pstate->style=pstate->newstyle;
				c.curr_fd=pstate->curr_fd;
				if (pstate->curr_fd &&
				    pstate->curr_fd!=(fgw_fdesc *) -1)
				    pstate->curr_fd->fd_refcount++;
			    }
			    if ($2)
			    {
				sql_setcursor(ssp->stmt, $2);
				FAILCHECK
				fgw_tssfree(&pstate->lexhead, $2);
			    }
			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    if (ssp->stmt->curstate==ST_UNINITIALIZED)
			    {
			        sql_prepare(ssp->stmt, ssp->sqlstart);
				r=ssp->stmt->ca->sqlcode;
			    }
			    if (!r)
			    {
				if (ssp->stmt->curstate!=ST_DECLARED)
				    status=RC_NDECL;
				else
				{
				    ssp->stmt->refcnt++;
				    sql_dorows(ssp->stmt, pstate->txtvar, 0);
				}
				if (status==SQLNOTFOUND)
				{
				    status=0;
				    c.state=S_DISABLED;
				}
			    }
			    if (!status)
				status=r;
			    if (status!=RC_NROWS)
				if (pstate->error_cont)
				    status=0;
				else
				    FAILCHECK
			    c.stmt=ssp->stmt;
			    fgw_stackpush(&pstate->control, &c);
/* avoid yyerror freeing a statement already in the control stack */
			    ssp->stmt=NULL;
			}
	| WHILE allexp lastok	{
			    controlstack_t c, *oc;
			    exprstack_t *s;
			    int r, n;

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    r=xpr_toboolean(s, &n);
			    fgw_freetssstack(s);
			    if (pstate->control.count)
			    {
			        oc=(controlstack_t *)
					fgw_stackpeek(&pstate->control);
				if (oc->state==S_WHILE)
				{
				    if (n || !r)
					if (pstate->states & PS_INSIDEEXPANSION)
					    oc->state=S_DISABLED;
					else
					{
					    pstate->phase1=oc->nextphase1;
					    fgw_stackdrop(&pstate->control, 1);
					}
				    else
					oc->state=S_ACTIVE;
				    goto done_while;
				}
			    }
			    byfill(&c, sizeof(c), 0);
			    c.stmt_type=WHILE;
			    if (n || !r)
				c.state=S_DISABLED;
			    else
				c.state=S_ACTIVE;
			    c.phase1=pstate->prevphase1;
			    fgw_stackpush(&pstate->control, &c);
done_while:		    ;			/* keeps gcc happy */
			}
	| CLONE exp INTO {
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    sqt_swappcode(&pstate->pcode, &c.destvar);
			    c.stmt_type=CLONE;
			    fgw_stackpush(&pstate->control, &c);
			} ovarcl ',' {
			    controlstack_t *c;

			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    sqt_swappcode(&pstate->pcode, &c->destvar);

			}ovarcl lastok {
			    controlstack_t *c;
			    exprstack_t *e;
			    hst_t iv, pv;
			    int pid;

			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    sqt_swappcode(&pstate->pcode, &c->clone);
			    status=sqt_execute(&c->destvar, NULL);
			    FAILCHECK;
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    iv=e->val.identifier;
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    c->forcount=xpr_toint(e, &nullind);
			    if (c->forcount<1 || c->forcount>128 || nullind)
				FAIL(RC_ERANG)
			    c->element=1;
			    c->phase1=pstate->phase1;
			    fgw_hstidxadd(pstate->vars, iv, CINTTYPE, 0,
					  (char *) &c->element);
			    status=sqt_execute(&c->clone, NULL);
			    FAILCHECK;
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    pv=e->val.identifier;
			    pid=dofork_sqp(&pstate->exprlist);
			    fgw_hstidxadd(pstate->vars, pv, CINTTYPE, 0,
					  (char *) &pid);
			    c->flags|=pid? 0: CS_ISCHILD;
			    c->state=pid? S_DISPAR: S_ACTIVE;
			}
	| WAIT FOR	{
			    pstate->parseroptions|=SAFECOPYHACK;
			} elist {
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    sqt_swappcode(&pstate->pcode, &c.destvar);
			    c.stmt_type=WAIT;
			    fgw_stackpush(&pstate->control, &c);
			    pstate->parseroptions&=~SAFECOPYHACK;
			} INTO ovarcl ',' ovarcl lastok	{
			    controlstack_t *c;
			    exprstack_t *e;
			    hst_t pv, rv;
			    int pid;

			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    sqt_swappcode(&pstate->pcode, &c->destvar);
			    status=sqt_execute(&c->destvar, NULL);
			    FAILCHECK;
			    c->element=1;
			    c->state=S_ACTIVE;
			    c->phase1=pstate->phase1;
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    rv=e->val.identifier;
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    pv=e->val.identifier;
			    e=xpr_arglist(&pstate->exprlist, &c->forcount);
			    xpr_setvar(pstate->vars, e, pv);
			    pid=xpr_toint(e, NULL);
			    childstatus=0;
			    pid=dowaitpid_sqp(pid);
			    fgw_hstidxadd(pstate->vars, rv, CINTTYPE,
				  0, (char *) &childstatus);
			}
	| IF allexp then lastok	{
			    controlstack_t c;
			    exprstack_t *s;
			    int r, n;

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    r=xpr_toboolean(s, &n);
			    fgw_freetssstack(s);
			    byfill(&c, sizeof(c), 0);
			    c.stmt_type=IF;
			    if (n || !r)
				c.state=S_IF;
			    else
				c.state=S_ACTIVE;
			    fgw_stackpush(&pstate->control, &c);
			}
;
then:	  /* empty */
	| THEN
;
lastok:	  /* empty */
/*	| */ LASTOK
;
fselect:  newstcl fsel1	{ $$=$2; }
	| EXECUTE SQLTOK newstcl using tmpcon 	{
			    ssp->sqlstart=$<tstart>1;
			    $$=NULL;
			}
	| CALL newstcl using tmpcon 	{
			    ssp->sqlstart=$<tstart>1;
			    $$=NULL;
			}
  	| EXECUTE exp using	{
			    int s;
			    exprstack_t *e;

			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    s=xpr_toint(e, NULL);
			    if (!(ssp->stmt=fgw_findstmt(s,
					pstate->signature | SS_INTERNAL)))
				FAIL(RC_INSID)
			    $$=NULL;
			}
; 	 
fsel1:	  cursor SELECT using tmpcon {
			    ssp->sqlstart=$<tstart>2;
			    $$=$1;
			}
	| input1 pattern { $$=NULL; }
;
cursor:	  VAR CURSOR whold FOR	{ $$=$1; }
	| whold		{ $$=NULL; }
;
whold:	  WITH HOLD	{ ssp->stmt->options|=SO_WITHHOLD; }
	| /* empty */
;

/*
** simple statements
*/
plain:	  breaks	{
			    controlstack_t *c;
			    int i;

			    i=pstate->control.count;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    while (i && c->stmt_type==IF)
			    {
				i--;
				c->state=S_DISABLED;
				c--;
			    }
			    if (!i)
				FAILSYN;
			    if ($1.type==BREAK)
				c->state=S_DISABLED;
			    else
				c->state=S_CONTINUE;
			}
	| INVOKE funcl retcl LASTOK	{
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_assign2;
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			}
	| DISPOSE dvarcl LASTOK {
			    exprstack_t *m;
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    fgw_move(i, &$2, sizeof(instruction_t));
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			    m=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    if (m->val.identifier)
			    {
				fgw_hstidxdrop(pstate->vars, m->val.identifier,
						-1);
				FAILCHECK
			    }
			}
	| assign
	| display
	| output	{
/*
** if it is a pipe, see if we can write to it, or child has gone away
*/
			    if (!status && $<fd>1 &&
				$<fd>1!=(fgw_fdesc *) -1 && $<fd>1->fd_pid)
			    {
/*
** give the child shell the time to exec the correct image
** FIXME - older SYSV might not know about usleep
*/
			        (void) usleep(100000);
			        fgw_fdwrite($<fd>1, "", 0);
			        if (status)
				{
				    pstate->oserr.sqlcode=status;
				    childstatus=fgw_fdclose($<fd>1);
				}
			    }
			    if (!status)
			    {
				closeoutput_sql();
				sql_openfile(pstate->txtvar, $<fd>1);
				pstate->curr_fd=$<fd>1;
				pstate->style=F_NONE;
/*
** we sign file descriptors (bar the default one) so that we don't interfere
** with anybody else and viceversa
*/
				if ($<fd>1!=pstate->def_fd &&
				    !$<fd>1->fd_entry.signature)
				    $<fd>1->fd_entry.signature=pstate->signature;
			    }
			    else
			    {
				pstate->oserr.sqlcode=status;
				status=0;
			    }
			}
	| OUTPUT FORMAT outfmt LASTOK
	| OUTPUT WIDTH exp LASTOK {
			    exprstack_t *s;
			    int r, n;

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    r=xpr_toint(s, &n);
			    fgw_freetssstack(s);
			    if (r>=MINWIDTH && r<=MAXWIDTH)
				pstate->width=r;
			}
	| input destcl	{
			    if (status!=RC_NROWS)
				if (pstate->error_cont)
				    status=0;
				else
				    FAILCHECK
			    sql_freestatement(ssp->stmt);
			    ssp->stmt=NULL;
			}
	| ERROR LOG TO exp LASTOK {
			    exprstack_t *s;
			    char *c;

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    c=xpr_tostring(s, &pstate->errorlog, NULL);

			    /* no need to zero terminate */
			    if (c!=(char *) &pstate->errorlog)
				strncpy((char *) &pstate->errorlog, c,
					sizeof(pstate->errorlog));
			    fgw_freetssstack(s);
			}
	| connect
        | sql
	| WHENEVER ERROR errcl LASTOK
	| LOAD FROM exp del	{
			    exprstack_t f, d;

			    d=*(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    f=*(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    fgw_2string(&f, &d);
/* FIXME: implemented only if using 4gl */
/* FIXME: using 4gl internals */
#if I4GLVER>730
			    ibm_efm_loadInFormMode(sholder1, sholder2,
				pstate->tokstart);
			    status=sqlca.sqlcode;
#elif defined(I4GLVER)
			    _ffload(sholder1, sholder2, pstate->tokstart);
			    status=sqlca.sqlcode;
#else
			    status=RC_NIMPL;
#endif
			    fgw_freetssstack(&f);
			    fgw_freetssstack(&d);
			    FAILCHECK
			    status=RC_NROWS;
			    YYACCEPT;
			}
	| UNLOAD TO exp del	{
			    exprstack_t *f, *d;

			    d=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    f=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    fgw_2string(f, d);
/* FIXME: implemented only if using 4gl */
/* FIXME: using 4gl internals */
#if I4GLVER>730
			    ibm_efm_unloadInFormMode(sholder1, sholder2,
				pstate->tokstart, 0, (struct sqlvar_struct *)0);
			    status=sqlca.sqlcode;
#elif defined(I4GLVER)
			    _ffunload(sholder1, sholder2, pstate->tokstart,
				      0, (struct sqlvar_struct *)0);
			    status=sqlca.sqlcode;
#else
			    status=RC_NIMPL;
#endif
			    fgw_freetssstack(f);
			    fgw_freetssstack(d);
			    FAILCHECK
			    status=RC_NROWS;
			    YYACCEPT;
			}
	| EXIT exitcl LASTOK	{ pstate->ca.sqlcode=status=RC_EXIT; }
	| /* empty */
;
breaks:	  BREAK LASTOK		{ $$.type=BREAK; }
	| CONTINUE LASTOK	{ $$.type=CONTINUE; }
;
output:	  APPEND TO append LASTOK {
			    $$=$3;
			}
	| OUTPUT TO exp	LASTOK {
			    exprstack_t *s;
			    char cbuf[STRINGCONVSIZE];

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    $<fd>$=fgw_fileopen(xpr_tostring(s, &cbuf, NULL), "w");
			    status=errno;
			    fgw_freetssstack(s);
			}
	| PIPE TO exp LASTOK 	{
			    exprstack_t *s;
			    char cbuf[STRINGCONVSIZE];

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    $<fd>$=fgw_pipeopen(xpr_tostring(s, &cbuf, NULL), "w");
			    status=errno;
			    fgw_freetssstack(s);
			}
	| WRITE TO exp LASTOK 	{
			    exprstack_t *s;

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    $<fd>$=fgw_findfd(xpr_toint(s, NULL),
						pstate->signature | SS_INTERNAL);
			}
;
input:	  input1 newstcl pattern {	/* avoid s/r conflict with PIPE TO */
			    ssp->stmt->ca=&pstate->oserr;
			}
;
/*
** altough we could open our stream here, we don't and instead do it
** in ld{d|p}_prepare, so as to wait to see that the whole statement is
** syntactically sound, hence the weird arrangement
** we normally pass a stream descriptor. -1 & 0 have a special meaning
*/
input1:	  INPUT FROM input2	{
			    exprstack_t f;

			    byfill(&f, sizeof(f), 0);
			    fgw_stackpush(&pstate->exprlist, &f);
			}
 	| PIPE FROM input2	{
			    exprstack_t f;

			    byfill(&f, sizeof(f), 0);
			    f.type=-1;
			    fgw_stackpush(&pstate->exprlist, &f);
			}
	| READ FROM exp	{
			    exprstack_t *e, f;

			    byfill(&f, sizeof(f), 0);
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    f.type=xpr_toint(e, NULL);
			    fgw_stackpush(&pstate->exprlist, &f);
			}
;
input2:	 exp		{
			    exprstack_t *e;

			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    switch (e->type)
			    {
			      case CSTRINGTYPE:

/* FIXME: this is most definitely a dirty hack */
				if (!(e->flags & NOTONTSS))
				{
				    fgw_tssdetach(&pstate->exphead,
						  e->val.string);
				    fgw_tssattach(&pstate->lexhead,
						  e->val.string);
				}
				e->flags=NOTONTSS;
				ssp->sqlstart=e->val.string;
				break;
			      default:
				ssp->sqlstart=fgw_tssmalloc(&pstate->lexhead,
							    STRINGCONVSIZE);
 				ssp->sqlstart=xpr_tostring(e, ssp->sqlstart,
							   NULL);
			    }
			    fgw_freetssstack(e);
			}
;
append:	  DEFAULT	{ $<fd>$=pstate->def_fd; }
	| exp		{
			    exprstack_t *s;
			    char cbuf[STRINGCONVSIZE];

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    $<fd>$=fgw_fileopen(xpr_tostring(s, &cbuf, NULL), "a");
			    status=errno;
			    fgw_freetssstack(s);
			}
;
outfmt:	  PLAIN		{
			    if (pstate->style!=F_NONE)
				FAIL(RC_NOFMT)
			    pstate->html=0;
			}
	| HTML		{ pstate->html=1; }
;
errcl:	  CONTINUE	{ pstate->error_cont=1; }
	| STOP		{ pstate->error_cont=0; }
;
retcl:	 /* empty */	{
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_emptylist;
			    i->constant.count=0;
			}
	| RETURNING retlist	{
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_listcount;
			    i->constant.count=$2.count;
			}
;
retlist:  retlist ',' ovarcl	{
			    $$.count=$1.count+1;
			}
	| ovarcl	{
			    $$.count=1;
			}
;
del:	  DELIMITER exp
	| /* empty */	{
			    exprstack_t s;

			    byfill(&s, sizeof(s), 0);
			    s.type=CSTRINGTYPE;
			    s.flags=NOTONTSS;
			    if (!(s.val.string=getenv("DBDELIMITER")))
				s.val.string="|";
			    fgw_stackpush(&pstate->exprlist, &s);
			}
;
exitcl:	  /* empty */
	| allexp	{
			    if (is_child)
			    {
				exprstack_t *e;
				int r, n;

				e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				r=xpr_toint(e, &n);
				fgw_freetssstack(e);
				if (n || r<0 || r>127)
				    FAIL(RC_ERANG)
				is_child+=r;
			    }
			    else
				FAILSYN;
			}
;
display:  DISPLAY newstcl {
			    sql_setwidth(ssp->stmt, pstate->width);
	  		} elist format LASTOK	{
			    exprstack_t *s, *e;
			    int c, i;

			    s=xpr_arglist(&pstate->exprlist, &c);
			    sql_display(ssp->stmt, pstate->txtvar, s, c);
			    for (i=c, e=s; i; i--, e++)
			        fgw_freetssstack(e);
			    sql_freestatement(ssp->stmt);
			    fgw_stackdrop(&pstate->exprlist, c);
			    ssp->stmt=NULL;
			}
;
assign:	  LET assign1 LASTOK {
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			}
;
assign1:  ovarcl1 	{
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    fgw_move(i, &$1, sizeof(instruction_t));
			} '=' t_aexp %prec ASSIGN {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_assign;
			}
	| ovarcl1	{
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    fgw_move(i, &$1, sizeof(instruction_t));
			} rangecl '=' t_aexp %prec ASSIGN {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_assign;
			    i->flags=$3.flags;
			}
;
connect:  conn1 {
		    if (!risnull(CINTTYPE, (char *) &status))
			if (pstate->error_cont)
			    status=0;
			else
			    FAILCHECK
		    YYACCEPT;
		}
;
conn1:	  CONNECT TO exp src as user {
			    char *host, hostb[STRINGCONVSIZE];
			    char *as=NULL, asb[STRINGCONVSIZE];
			    char *src=NULL, srcb[STRINGCONVSIZE];
			    exprstack_t *s1, *s2=NULL, *s3=NULL,
					*s4=NULL, *s5=NULL;

			    if ($6.type)
			    {
			        s5=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			        s4=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			        fgw_2string(s4, s5);
			    }
			    else
			    {
				sholder1=NULL;
				sholder2=NULL;
			    }
			    if ($5.type)
			    {
			        s3=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				as=xpr_tostring(s3, &asb, NULL);
			    }
			    if ($4.type)
			    {
			        s2=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				src=xpr_tostring(s2, &srcb, NULL);
			    }
			    s1=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    host=xpr_tostring(s1, &hostb, NULL);
			    sql_connect(pstate, host, src, as,
					sholder1, sholder2, pstate->tokstart);
			    status=pstate->ca.sqlcode;
			    if (s4)
			    {
				fgw_freetssstack(s5);
				fgw_freetssstack(s4);
			    }
			    if (s3)
				fgw_freetssstack(s3);
			    if (s2)
				fgw_freetssstack(s2);
			    fgw_freetssstack(s1);
			}
	| SET CONNECTION con LASTOK {
			    char *h=NULL, hb[STRINGCONVSIZE], *s=NULL;
			    exprstack_t *e=NULL;

			    if ($3.type!=DEFAULT)
			        e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    if ($3.type==SOURCE)
			        s=xpr_tostring(e, &hb, NULL);
			    else if (!$3.type)
			        h=xpr_tostring(e, &hb, NULL);
			    sql_setconnection(pstate, h, s);
			    status=pstate->ca.sqlcode;
			    if (e)
				fgw_freetssstack(e);
			}
	| DISCONNECT con LASTOK {
			    char *h=NULL, hb[STRINGCONVSIZE], *s=NULL;
			    exprstack_t *e=NULL;

			    if ($2.type!=DEFAULT)
			        e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    if ($2.type==SOURCE)
			        s=xpr_tostring(e, &hb, NULL);
			    else if (!$2.type)
			        h=xpr_tostring(e, &hb, NULL);
			    sql_disconnect(pstate, h, s);
			    status=pstate->ca.sqlcode;
			    if (e)
				fgw_freetssstack(e);
			}
;
as:	  /* empty */	{ $$.type=0; }
	| AS exp	{ $$.type=AS; }
;
user:	  /* empty */	{ $$.type=0; }
	| USER exp USING exp { $$.type=USER; }
;
con:	  DEFAULT src	{
			    if (!$2.type)
				$$.type=DEFAULT;
			    else
				$$=$2;
			}
	| exp		{ $$.type=0; }
;
src:	 /* empty */	{ $$.type=0; }
	| SOURCE VAR	{
			    exprstack_t e;

			    byfill(&e, sizeof(e), 0);
			    fgw_tssdetach(&pstate->lexhead, $2);
			    fgw_tssattach(&pstate->exphead, $2);
			    e.type=CSTRINGTYPE;
			    e.val.string=$2;
			    fgw_stackpush(&pstate->exprlist, &e);
			    $$.type=SOURCE;
			}
;
/*
** what we don't understand from the first token, we just pass to the engine
*/
sql:	  sql1		{
			    if (status!=RC_NROWS)
				if (pstate->error_cont)
				    status=0;
				else
				    FAILCHECK
			    sql_freestatement(ssp->stmt);
			    ssp->stmt=NULL;
			}
	| PREPARE ovarcl {
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			 } FROM psql newstcl using tmpcon
					     aggcl into format1 LASTOK {
			    exprstack_t *v;

			    v=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    if (!ssp->stmt->fmt_type)
				ssp->stmt->options|=(SO_CLRFMT|SO_NOFMT);
			    if (!ssp->stmt->usingvars.pcodehead)
				ssp->stmt->options|=SO_CLRVAR;
			    if (!ssp->stmt->intovars.pcodehead)
				ssp->stmt->options|=SO_CLRDST;
			    if (!ssp->stmt->aggregates.pcodehead)
				ssp->stmt->options|=SO_CLRAGG;
			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    sql_prepare(ssp->stmt, ssp->sqlstart);
			    if (!(status=ssp->stmt->ca->sqlcode))
			    {
				if (ssp->stmt->curstate==ST_EXECUTABLE &&
				    (!(ssp->stmt->options & SO_CLRFMT) ||
				     !(ssp->stmt->options & SO_CLRAGG) ||
				     !(ssp->stmt->options & SO_CLRDST)))
				{
				    sql_freestatement(ssp->stmt);
				    FAIL(RC_NDECL)
				}
				else
				{
				    ssp->stmt->st_entry.signature=
					pstate->signature | SS_INTERNAL;
				    fgw_hstidxadd(pstate->vars,
					v->val.identifier, CINTTYPE, 0,
					(char *) &ssp->stmt->st_entry.int_id);
				    ssp->stmt=NULL;
/*
** provide some feedback that the prepare was successfull
*/
				    status=RC_NROWS;
				}
			    }
			    else
			    {
				sql_freestatement(ssp->stmt);
				if (pstate->error_cont)
				    status=0;
				else
				    FAILSYN
			     }
			}

	| EXECUTE exp	{
			    int s;
			    exprstack_t *e;

			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    s=xpr_toint(e, NULL);
			    if (!(ssp->stmt=fgw_findstmt(s,
					pstate->signature | SS_INTERNAL)))
				FAIL(RC_INSID)
			} using destcl {
			    if (status!=RC_NROWS)
				if (pstate->error_cont && status!=RC_NDECL)
				    status=0;
				else
				    FAILCHECK
			    sql_closestatement(ssp->stmt);
			}
	| FREE exp LASTOK	{
			    fgw_stmttype *st;
			    int s;
			    exprstack_t *e;

			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    s=xpr_toint(e, NULL);
			    if (!(st=fgw_findstmt(s,
					pstate->signature | SS_INTERNAL)))
				FAIL(RC_INSID)
			    if (st->refcnt)
				FAIL(RC_USSTM)
			    sql_freestatement(st);
			}

;
psql:	  SELECT	{ ssp->sqlstart=$<tstart>1; }
	| EXECUTE SQLTOK	{ ssp->sqlstart=$<tstart>1; }
	| CALL 		{ ssp->sqlstart=$<tstart>1; }
	| dml		{}
	| SQLTOK	{ ssp->sqlstart=$<tstart>1; }
;
sql1:	   select destcl
	 | sql2 tmpcon LASTOK	{
			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    sql_run(ssp->sqlstart, ssp->stmt, pstate->touch);
			    status=ssp->stmt->ca->sqlcode;
			}
;
/* ditto */
select:	  SELECT newstcl using tmpcon	{}
	| EXECUTE SQLTOK newstcl using tmpcon	{}
	| CALL newstcl using tmpcon	{}
;
destcl:	  aggcl dstcl;
/*
** be warned: actions require that format follows into
*/
dstcl:	  into format LASTOK 	{
			    int r=0;

			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    if (ssp->stmt->curstate==ST_UNINITIALIZED)
			    {
			        sql_prepare(ssp->stmt, ssp->sqlstart);
				r=ssp->stmt->ca->sqlcode;
			    }
			    if (ssp->stmt->curstate==ST_EXECUTABLE)
			    {
				if (!ssp->stmt->intovars.pcodehead &&
				    !ssp->stmt->fmt_type)
				{
				    sql_run("", ssp->stmt, pstate->touch);
				    status=ssp->stmt->ca->sqlcode;
				}
				else
				    status=RC_NDECL;
			    }
			    else if (!r)
			    {
				sql_dorows(ssp->stmt, pstate->txtvar, 1);
				status=ssp->stmt->ca->sqlcode;
			    }
			    if (!status)
				status=r;
			    else if (status==SQLNOTFOUND)
				status=0;
			}
	 | dstcl1 LASTOK	{
			    int r=0;

			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    if (stmtstack[0].stmt->curstate==ST_UNINITIALIZED)
			    {
				sql_prepare(stmtstack[0].stmt,
					stmtstack[0].sqlstart);
				r=stmtstack[0].stmt->ca->sqlcode;
			    }
			    if (!r)
			    {
				if (stmtstack[0].stmt->curstate!=ST_DECLARED)
				    FAIL(RC_NISTR)
				if (stmtstack[1].stmt->curstate==ST_UNINITIALIZED)
				{
				     sql_prepare(stmtstack[1].stmt,
						stmtstack[1].sqlstart);
				     r=stmtstack[1].stmt->ca->sqlcode;
				}
				if (!r)
				{
/*
** only an insert with values clause or execute procedure, both with
** placeholders will do!
*/
				    if (!pstate->phcount ||
					(pstate->parseroptions & VALUESHACK) ||
					stmtstack[1].stmt->curstate!=ST_EXECUTABLE)
					FAIL(RC_NOSTR)
				    if (stmtstack[1].stmt->usingvars.pcodehead)
					FAIL(RC_SPPHD)
				    if (sqsl_asktouch(pstate->touch))
					sql_move(stmtstack[0].stmt,
						 stmtstack[1].stmt);
				    r=pstate->ca.sqlcode;
				    if (ssp->stmt->st_entry.signature &
					  SS_INTERNAL)
					sql_closestatement(ssp->stmt);
				    else
					sql_freestatement(ssp->stmt);
				}
			    }
			    (ssp--)->stmt=NULL;
			    status=r;
			}
;
dstcl1:   dstcl2	{
		 	    if ($<tstart>1<ssp->sqlend)
				ssp->sqlend=$<tstart>1-1;
			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    ssp++;
			    pstate->phcount=0;
			    if (!(ssp->stmt=sql_newstatement(pstate)))
				FAIL(RC_NOMEM)
			    ssp->sqlstart=$<tstart>1;
			    ssp->stmt->options|=SO_INSCURS;
			} tmpcon
	| EXECUTE exp	{
			    int s;
			    exprstack_t *e;

			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    s=xpr_toint(e, NULL);
		 	    if ($<tstart>1<ssp->sqlend)
				ssp->sqlend=$<tstart>1-1;
			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    ssp++;
			    if (!(ssp->stmt=fgw_findstmt(s,
					pstate->signature | SS_INTERNAL)))
				FAIL(RC_INSID)
			}
;
dstcl2:	  INSERT	{ $$=$1; }
	| EXECUTE SQLTOK { $$=$1; }
	| CALL		{ $$=$1; }
;
sql2:	  dml newstcl using	{}
	| SELECT SQLTOK newstcl using	{}
	| SQLTOK newstcl	{}
;
dml:	  INSERT	{ ssp->sqlstart=$<tstart>1; }
	| UPDATE	{ ssp->sqlstart=$<tstart>1; }
	| DELETE	{ ssp->sqlstart=$<tstart>1; }
;
newstcl:		{
			    if (!(ssp->stmt=sql_newstatement(pstate)))
				FAIL(RC_NOMEM)
			}
;
into:	  /* empty */
	| INTO  {
			    if (ssp->stmt->intovars.curbuf)
				FAIL(RC_SPDST)
			    sqt_swappcode(&pstate->pcode, &ssp->stmt->intovars);
			    pstate->parseroptions|=RESVARHACK;
	  } retlist	{
                            instruction_t *i;

			    pstate->parseroptions&=~RESVARHACK;
			    sqt_swappcode(&pstate->pcode, &ssp->stmt->intovars);
			    if ($<tstart>1<ssp->sqlend)
				ssp->sqlend=$<tstart>1;
                            i=sqt_newinstr(pstate);
                            FAILCHECK
                            i->func=sqt_listcount;
                            i->constant.count=$3.count;
			}
;
tmpcon:	  /* empty */	{
			    sql_setstmtcon(ssp->stmt, sql_getconnection(),
					   NULL, pstate);
			    status=ssp->stmt->ca->sqlcode;
			    FAILCHECK
			}
	| CONNECTION con	{
			    char *h=NULL, hb[STRINGCONVSIZE], *s=NULL;
			    exprstack_t *e=NULL;

			    if ($<tstart>1<ssp->sqlend)
				ssp->sqlend=$<tstart>1;
			    if ($2.type!=DEFAULT)
			        e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    if ($2.type==SOURCE)
			        s=xpr_tostring(e, &hb, NULL);
			    else if (!$2.type)
			        h=xpr_tostring(e, &hb, NULL);
			    sql_setstmtcon(ssp->stmt, h, s, pstate);
			    status=ssp->stmt->ca->sqlcode;
			    FAILCHECK
			    if (e)
				fgw_freetssstack(e);
			}
;
using:	  /* empty */
	| USING {
			    if (ssp->stmt->usingvars.pcodehead)
				FAIL(RC_SPPHD)
			    sqt_swappcode(&pstate->pcode,
					  &ssp->stmt->usingvars);
	  } t_elist	{
			    instruction_t *i;

			    sqt_swappcode(&pstate->pcode,
					  &ssp->stmt->usingvars);
			    if ($<tstart>1<ssp->sqlend)
				ssp->sqlend=$<tstart>1;
			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_listcount;
			    i->constant.count=$3.count;
			    i->constant.flags=$3.flags;
			}
;
aggcl:	  /* empty */
	| AGGREGATE {
			    if (ssp->stmt->aggregates.pcodehead)
				FAIL(RC_SPPHD)
			    sqt_swappcode(&pstate->pcode,
					  &ssp->stmt->aggregates);
			    pstate->parseroptions|=AGGREGATEHACK;
	  } agglst	{
			    pstate->parseroptions&=~AGGREGATEHACK;
			    sqt_swappcode(&pstate->pcode,
					  &ssp->stmt->aggregates);
			    if ($<tstart>1<ssp->sqlend)
				ssp->sqlend=$<tstart>1;
			}
;
agglst:	  agglst ',' aggasn
	| aggasn
;
aggasn:	  '(' t_bexp ')' aggas1
	| WHEN t_bexp THEN aggas1
	| assign1
;
aggas1:	  BREAK		{
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_aggrbreak;
			}
	| CONTINUE	{
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_aggrcont;
			}
	| 		{
			    instruction_t *i;
		   	    parsestack_t p;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_whenbool;
			    p.type=AGGREGATE;
			    p.instr=i;
			    fgw_stackpush(&pstate->parsestack, &p);
			} assign1 {
			    instruction_t *e;
			    parsestack_t *p;

			    p=(parsestack_t *) fgw_stackpop(&pstate->parsestack);
			    p->instr->skip_to=sqt_setjump(pstate);
			}
;
format:	  format1 format2
;
format2:		{
			    char *pre_table="", *post_table="";

			    if (!ssp->stmt->fmt_type)
			    {
				if (ssp->stmt->curstate!=ST_EXECUTABLE ||
				    !(ssp->stmt->options & SO_NOFMT))
/*
** turn off output if INTO clause and no explicit FORMAT clause
*/
				    ssp->stmt->fmt_type=(
					ssp->stmt->intovars.pcodehead?
					FMT_NULL:
/*
** default format is BRIEF
*/
					(pstate->html? FMT_FULL: FMT_BRIEF));
			    }
			    else if (pstate->html)
				switch (ssp->stmt->fmt_type)
				{
				  case FMT_BRIEF:
				    ssp->stmt->fmt_type==FMT_FULL;
				    break;
				}
			    ssp->stmt->width=pstate->width;
			    if (ssp->stmt->fmt_type!=FMT_NULL)
			    {
				pstate->states|=PS_DONEDISPLAY;
/*
** set html strings here
*/
				if (pstate->html)
				{
				    if (pstate->style!=F_TABLE)
				    {
					pre_table=H_PRETABLE;
					post_table=H_POSTTABLE;
				    }
/*
** no tags within a <PRE> block
*/
				    if (pstate->style!=F_PRE)
				    {
/*
** vertical format
*/
					if (ssp->stmt->fmt_type==FMT_VERTICAL)
					{
					    ssp->stmt->pretable="";
					    ssp->stmt->posttable="";
					    ssp->stmt->prerow=pre_table;
					    ssp->stmt->postrow=post_table;
					    ssp->stmt->preheader=H_VERTHEADER;
					    ssp->stmt->postheader=H_VERTPOSTHEA;
					    ssp->stmt->prefield=H_VERTFIELD;
					    ssp->stmt->postfield=H_VERTPOSTFIELD;
					    sql_countfields(ssp->stmt,
						(strlen(pre_table)==0),
						strlen(post_table));
					}
/*
** full format and explicit fields
*/
					else if (ssp->stmt->fmt_type==FMT_FULL &&
					         (ssp->stmt->options & SO_TABULAR))
					{
					    ssp->stmt->pretable=pre_table;
					    ssp->stmt->posttable=post_table;
					    ssp->stmt->prerow="<TR>\n";
					    ssp->stmt->postrow="</TR>\n";
					    ssp->stmt->preheader=H_FULLHEADER;
					    ssp->stmt->postheader=H_FULLPOSTHEA;
					    ssp->stmt->prefield=H_FULLFIELD;
					    ssp->stmt->postfield=H_FULLPOSTFIELD;
					    sql_countfields(ssp->stmt, 1,
						strlen(pre_table));
					    pstate->newstyle=F_TABLE;
					}
/*
** full or delimited format and inside a table already
*/
					else if (pstate->style==F_TABLE)
					{
					    char *s;

					    fgw_tssmalloc(&ssp->stmt->htmlhead, 32);
					    sprintf(s, H_FULLTABLE,
						sql_fieldcount());
					    ssp->stmt->pretable=s;
					    ssp->stmt->posttable=H_FULLPOSTTABLE;
					    ssp->stmt->prerow="";
					    ssp->stmt->postrow="";
					    ssp->stmt->preheader="";
					    ssp->stmt->postheader="";
					    ssp->stmt->prefield="";
					    ssp->stmt->postfield="";
					    pstate->newstyle=F_PRE;
					}
/*
** full format and no explicit fields, delimited
*/
					else
					{
					    ssp->stmt->pretable="<PRE>\n";
					    ssp->stmt->posttable="</PRE>\n";
					    ssp->stmt->prerow="";
					    ssp->stmt->postrow="";
					    ssp->stmt->preheader="";
					    ssp->stmt->postheader="";
					    ssp->stmt->prefield="";
					    ssp->stmt->postfield="";
					    sql_countfields(ssp->stmt, 0, 1);
					    pstate->newstyle=F_PRE;
					}
				    }
				}
			    }
			}
;
format1:  /* empty */	{ ssp->stmt->options|=SO_TABULAR; }
	| FORMAT 	{
			    if (ssp->stmt->fmt_type)
				FAIL(RC_SPFMT)
	  } ftype	{
			    char cbuf[STRINGCONVSIZE];

			    if ($<tstart>1<ssp->sqlend)
				ssp->sqlend=$<tstart>1;
			    ssp->stmt->width=pstate->width;
/* need to set format string after headers */
			    if (xpr_isnull(&($3)))
				ssp->stmt->options|=SO_TABULAR;
			    else
				sql_setformat(ssp->stmt, xpr_tostring(&($3),
								&cbuf, NULL));
			    fgw_freetssstack(&($3));
			}
;
ftype:	  BRIEF		{
			    xpr_setnull(&($$), CINTTYPE);
			    ssp->stmt->fmt_type=FMT_BRIEF;
			}
	| VERTICAL fspec headers	{
			    $$=$2;
			    ssp->stmt->fmt_type=FMT_VERTICAL;
			}
	| FULL fspec headers	{
			    $$=$2;
			    ssp->stmt->fmt_type=FMT_FULL;
			}
	| DELIMITED fspec fdel	{
			    char bd[STRINGCONVSIZE], be[STRINGCONVSIZE];
			    int nd, ne;
			    exprstack_t *ed, *ee;

			    $$=$2;
			    ssp->stmt->fmt_type=FMT_DELIMITED;
			    ee=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    ed=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    ssp->stmt->del[0]=*xpr_tostring(ed, &bd, &nd);
			    ssp->stmt->esc[0]=*xpr_tostring(ee, &be, &ne);
			    if (nd || ne || !ssp->stmt->del[0] ||
				!ssp->stmt->esc[0])
				FAIL(RC_BADDE)
			    fgw_freetssstack(ed);
			    fgw_freetssstack(ee);
			}
	| BINARY	{
			    FAIL(RC_NIMPL)
			}
;
fspec:	  /* empty */	{ xpr_setnull(&($$), CINTTYPE); }
	| exp		{
			    $$=*(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			}
;
headers:  /* empty */
	| HEADERS hlist
;
hlist:	  hlist ',' exp	{
			    exprstack_t *s;
			    char cbuf[STRINGCONVSIZE];

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    sql_setheader(ssp->stmt, xpr_tostring(s, &cbuf,
								  NULL));
			    fgw_freetssstack(s);
			}
	| exp		{
			    exprstack_t *s;
			    char cbuf[STRINGCONVSIZE];

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    sql_setheader(ssp->stmt, xpr_tostring(s, &cbuf,
								  NULL));
			    fgw_freetssstack(s);
			}
;
fdel:	  fdel1 delesc
;
fdel1:	  /* empty */	{
			    exprstack_t s;

			    byfill(&s, sizeof(s), 0);
			    s.type=CSTRINGTYPE;
			    s.flags|=NOTONTSS;
			    if (!(s.val.string=getenv("DBDELIMITER")))
				s.val.string="|";
			    fgw_stackpush(&pstate->exprlist, &s);
			}
	| BY exp
;
delesc:   /* empty */	{
			    exprstack_t s;

			    byfill(&s, sizeof(s), 0);
			    s.type=CSTRINGTYPE;
			    s.flags|=NOTONTSS;
			    s.val.string="\\";
			    fgw_stackpush(&pstate->exprlist, &s);
			}
	| ESCAPE exp
;
pattern:  PATTERN pat1
;
pat1:	  exp		{
			    FAIL(RC_NIMPL)
			}
	| DELIMITED fspec fdel	{
			    char *d, *e,
				 bd[STRINGCONVSIZE], be[STRINGCONVSIZE];
			    int nd, ne;
			    exprstack_t *ed, *ee, *et;

			    ee=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    ed=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
/*
** optional pattern specs should be here in the stack, after the stream type,
** but have been popped prior to the delimiter/escape being pushed
** (code reuse, you see...)
*/
			    if (!xpr_isnull(&($2)))
				FAIL(RC_NIMPL)
			    et=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    d=xpr_tostring(ed, &bd, &nd);
			    e=xpr_tostring(ee, &be, &ne);
			    if (nd || ne || !*d || !*e)
				FAIL(RC_BADDE)
			    status=ldd_newstatement(ssp->stmt, d, e, et->type);
			    fgw_freetssstack(ed);
			    fgw_freetssstack(ee);
			}
	| BINARY	{
			    FAIL(RC_NIMPL)
			}
;
/*
** handy rules that fire expression parse trees on the fly
*/
allexp:	  boolexp
	| exp
;
elist:	  t_elist	{
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_listcount;
			    i->constant.count=$1.count;
			    i->constant.flags=$1.flags;
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			}
;
exp:	  t_exp		{
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			}
;
boolexp:  t_bexp	{
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			}
;
/*
** had a single exp rule, but the BETWEEN and ESCAPE clauses would result
** in 40 s/r & 7 r/r conflicts. This grammar is less powerful, but cleaner
*/
t_aexp:	  t_bexp
	| t_exp
;
/*
** WARNING: see fgw_cvvar if you want to do assignments inside t_exp!
*/
t_exp:	  CNST			{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_constant;
				    fgw_move(&i->constant, &$1,
						sizeof(exprstack_t));
				    if ($1.type==CSTRINGTYPE)
				    {
					fgw_tssdetach(&pstate->lexhead,
						      $1.val.string);
					fgw_tssattach(&pstate->pcode.parsehead,
						      $1.val.string);
				    }
				}
	| NULLVALUE		{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_constant;
				    xpr_setnull(&i->constant, CINTTYPE);
				}
	| ivarcl		{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    $1.func=sqt_variable;
				    if (pstate->parseroptions & SAFECOPYHACK)
					$1.flags|=RT_SAFECOPY;
				    fgw_move(i, &$1, sizeof(instruction_t));
				}

/* FIXME: index, replace, pads & substrings use byte (as opposed to char)
   starts & ends/lengths. they should be ok as far as GLS goes, but this 
   needs to be checked */
	| ivarcl rangecl	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    $1.func=sqt_variable;
				    $1.flags=$2.flags;
				    if (pstate->parseroptions & SAFECOPYHACK)
					$1.flags|=RT_SAFECOPY;
				    fgw_move(i, &$1, sizeof(instruction_t));
				}
	| funcl			{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_checkfunc;
				}
	| t_exp PFIXFNCT	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_listcount;
				    i->constant.count=1;
				    i=sqt_newinstr(pstate);
				    i->func=$2->func;
				}
	| CASE {
		   parsestack_t p;

		   p.type=CASE;
		   fgw_stackpush(&pstate->parsestack, &p);
	       } casecl END	{
				    parsestack_t *p;
				    instruction_t *e;

				    e=sqt_setjump(pstate);
				    for (;;)
				    {
					p=(parsestack_t *) fgw_stackpop(
							&pstate->parsestack);
					if (p->type==CASE)
					    break;
				        else if (p->type==THEN)
					    p->instr->skip_to=e;
				    }
				}
	| t_exp DPIPE t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_dpipe;
				}
	| t_exp PICTURE t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_picture;
				}
	| t_exp '+' t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_add;
				}
	| t_exp '-' t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_sub;
				}
	| t_exp '*' t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_mul;
				}
	| t_exp '/' t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_div;
				}
	| t_exp UNITS { pstate->parseroptions|=FUNCHACK; } unitcle {
				    instruction_t *i;

				    pstate->parseroptions&=~FUNCHACK;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_units;
				    i->constant.type=CINTTYPE;
				    i->constant.val.intvalue=TU_IENCODE(5,
						$4.type, $4.type);
				}
	| t_exp CAST { pstate->parseroptions|=FUNCHACK; } typecl {
				    instruction_t *i;

				    pstate->parseroptions&=~FUNCHACK;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=$4.func;
				    i->constant.type=$4.constant.type;
				    i->constant.val.intvalue=
					$4.constant.val.intvalue;
				}
	| '-' t_exp  %prec NEG	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_minus;
				}
	| '+' t_exp  %prec PLUS	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_plus;
				}
	| '(' t_exp ')'
	| t_exp1		{
				    instruction_t *i;

				    if (!(pstate->parseroptions & AGGREGATEHACK))
					FAILSYN
				    i=sqt_newinstr(pstate);
				    i->func=sqt_column;
				}
;
t_exp1:	  '$' t_exp
	| COLUMN '(' t_exp ')'
;
/*
** WARNING: see fgw_cvvar if you want to do assignments inside t_bexp!
*/
t_bexp:  t_exp incl 	{
			    parsestack_t p;

			    p.type=IN;
			    fgw_stackpush(&pstate->parsestack, &p);
			}'(' inlist ')'	{
				    parsestack_t *p;
				    instruction_t *e;

				    e=sqt_setjump(pstate);
				    p=(parsestack_t *)
					fgw_stackpop(&pstate->parsestack);
				    p->instr->func=($2.type==IN)?
							sqt_inend: sqt_niend;
				    for (;;)
				    {
					p=(parsestack_t *)
					    fgw_stackpop(&pstate->parsestack);
					if (p->type==IN)
					    break;
				        else if (p->type==~IN)
					{
					    p->instr->func=($2.type==IN)?
							   sqt_in: sqt_ni;
					    p->instr->skip_to=e;
					}
				    }
				}
	| t_exp betweencl t_exp AND t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_between;
				    i->constant.type=CINTTYPE;
				    i->constant.val.intvalue=$2.val.intvalue;
				}
	| t_exp mrexcl t_exp escape {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_matches;
				    i->constant.type=CINTTYPE;
				    i->constant.val.intvalue=$2.val.intvalue;
				}
	| t_exp lrexcl t_exp escape {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_like;
				    i->constant.type=CINTTYPE;
				    i->constant.val.intvalue=$2.val.intvalue;
				}
	| t_aexp OR t_aexp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_or;
				}
	| t_aexp AND t_aexp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_and;
				}
	| NOT t_aexp		{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_not;
				}
	| t_exp IS nullcl	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_isnull;
				    i->constant.type=CINTTYPE;
				    i->constant.val.intvalue=$3.val.intvalue;
				}
	| t_exp eqcl t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_eq;
				}
	| t_exp NEQ t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_ne;
				}
	| t_exp LEQ t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_le;
				}
	| t_exp '<' t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_lt;
				}
	| t_exp GEQ t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_ge;
				}
	| t_exp '>' t_exp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_gt;
				}
	| '(' t_bexp ')'
;
typecl:	  TYPEINT		{
				    $$.func=sqt_tointeger;
				}
	| TYPEFLOAT		{
				    $$.func=sqt_todouble;
				}
	| TYPEDEC		{
				    $$.func=sqt_todecimal;
				    $$.constant.type=CDECIMALTYPE;
				}
	| TYPEMONEY		{
				    $$.func=sqt_todecimal;
				    $$.constant.type=CMONEYTYPE;
				}
	| TYPEDATE		{
				    $$.func=sqt_todate;
				}
	| TYPEDTIME castql	{
				    $$.func=sqt_todatetime;
				    $$.constant.type=CINTTYPE;
				    $$.constant.val.intvalue=$2.val.intvalue;
				}
	| TYPEINTVL castql	{
				    $$.func=sqt_tointerval;
				    $$.constant.type=CINTTYPE;
				    $$.constant.val.intvalue=$2.val.intvalue;
				}
	| TYPESTRING		{
				    $$.func=sqt_tostring;
				}
	| TYPEBYTE		{
				    $$.func=sqt_tobyte;
				}
;
ovarcl:	  ovarcl1		{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    fgw_move(i, &$1, sizeof(instruction_t));
				}
;
ovarcl1:  VAR ivarcl1		{
				    fgw_hstentry *e;
				    int d;

				    $$.func=sqt_identifier;
				    $$.flags|=$2.type;
				    $$.constant.type=FGWIDTYPE;
				    $$.constant.count=$2.count;
				    $$.constant.flags=$2.flags;
				    if ($2.count)
				    {
					if (e=fgw_hstget(pstate->vars, 0,
							 $1, &d))
					{
					    if (e->type!=T_HASH) 
						FAIL(RC_INSCL)
					    $$.constant.val.identifier=e->magic;
				    	}
					else if (status)
					    FAIL(status)
					else
					{
					    $$.constant.val.identifier=
						fgw_hstaddnode(pstate->vars, 0,
							       $1, 8);
					    FAILCHECK
					}
				    }
				    else if (e=fgw_hstreserve(pstate->vars, 0,
							      $1, 32))
				    {
					if (e->type==T_HASH)
					     FAIL(RC_INHST)
					$$.constant.val.identifier=e->magic;
				    }
				    else
					FAILCHECK
				    fgw_tssfree(&pstate->lexhead, $1);
				    $$.flags=RT_RESVAR;
				}
;
ivarcl:	  VAR ivarcl1		{
				    fgw_hstentry *e;
				    int d;

				    $$.func=sqt_identifier;
				    $$.flags|=$2.type;
				    $$.constant.type=FGWIDTYPE;
				    $$.constant.count=$2.count;
				    $$.constant.flags=$2.flags;
				    if ($2.count)
				    {
					if (e=fgw_hstget(pstate->vars, 0,
							 $1, &d))
					{
					    if (e->type!=T_HASH) 
						FAIL(RC_INSCL)
					    $$.constant.val.identifier=e->magic;
				    	}
					else if (status)
					    FAIL(status)
					else
					{
					    $$.constant.val.identifier=
						fgw_hstaddnode(pstate->vars, 0,
							   $1, 8);
					    FAILCHECK
					}
				    }
				    else if (e=fgw_hstreserve(pstate->vars, 0,
					     $1, (pstate->parseroptions &
						  RESVARHACK)?  32: 0))
				    {
					if (e->type==T_HASH)
					     FAIL(RC_INHST)
					$$.constant.val.identifier=e->magic;
				    }
				    else  if (pstate->parseroptions & RESVARHACK)
					FAIL(status)
				    else
					$$.constant.val.identifier=0;
				    fgw_tssfree(&pstate->lexhead, $1);
				}
;
dvarcl:	  VAR ivarcl1		{
				    fgw_hstentry *e;
				    int d;

				    $$.func=sqt_identifier;
				    $$.flags|=($2.type||RT_HASHVAR);
				    $$.constant.type=FGWIDTYPE;
				    $$.constant.count=$2.count;
				    $$.constant.flags=$2.flags;
				    if ($2.count)
				    {
					if (e=fgw_hstget(pstate->vars, 0,
							 $1, &d))
					{
					    if (e->type!=T_HASH) 
						FAIL(RC_INSCL)
					    $$.constant.val.identifier=e->magic;
				    	}
					else if (status)
					    FAIL(status)
					else
					{
					    $$.constant.val.identifier=
						fgw_hstaddnode(pstate->vars, 0,
							   $1, 8);
					    FAILCHECK
					}
				    }
				    else if (e=fgw_hstreserve(pstate->vars, 0,
					     $1, (pstate->parseroptions &
						  RESVARHACK)?  32: 0))
					$$.constant.val.identifier=e->magic;
				    else  if (pstate->parseroptions & RESVARHACK)
					FAIL(status)
				    else
					$$.constant.val.identifier=0;
				    fgw_tssfree(&pstate->lexhead, $1);
				}
;
ivarcl1:  /* empty */		{
				    $$.type=0;
				    $$.count=0;
				}
	| '(' t_elist ')'	{
				    $$.type=RT_HASHASH;
				    $$.count=$2.count;
				    $$.flags=$2.flags;
				}
;
/*
** rats: connect requires special case for user - way too complicated to
** use an approach similar to FUNCHACK
*/
funcl:	  USER			{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_emptylist;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=user_sqp;
				}
/*
** and WAIT!
*/
	| WAIT			{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_emptylist;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=wait_sqp;
				}
	| FNCT flist		{
				    instruction_t *i;

				    if ($2.count!=$1->parms && $1->parms>=0)
					FAIL(RC_WACNT)
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=$1->func;
				}
	| VAR ':' VAR flist	{
				    instruction_t *i;
				    int (*func)();

				    if (!(func=sql_getobject(pstate, $1, $3)))
					 FAIL(pstate->ca.sqlcode)
				    fgw_tssfree(&pstate->lexhead, $1);
				    fgw_tssfree(&pstate->lexhead, $3);
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=func;
				}
	| FNDN { pstate->parseroptions|=FUNCHACK; } qualcl {
				    pstate->parseroptions&=~FUNCHACK;
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_listcount;
				    i->constant.count=1;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=$3.func;
				    i->constant.type=$3.constant.type;
				    i->constant.val=$3.constant.val;
				}
/*
** change to
**
	| FNDP '(' { pstate->parseroptions|=DTHACK } CNST ')'
	  { pstate->parseroptions|=FUNCHACK; } qualcl	{
**
** for true datetime/interval syntax
*/
	| FNDP '(' t_elist ')' { pstate->parseroptions|=FUNCHACK; } qualcl {
				    exprstack_t *s;

				    instruction_t *i;

				    pstate->parseroptions&=~FUNCHACK;
				    if ($3.count!=$1->parms && $1->parms>=0)
					FAIL(RC_WACNT)
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_listcount;
				    i->constant.count=$3.count+1;
				    i->constant.flags|=$3.flags;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=$6.func;
				    i->constant.type=$6.constant.type;
				    i->constant.val=$6.constant.val;
				}
;
flist:	  /* empty */		{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_emptylist;
				    $$.count=0;
				}
	| '(' t_elist ')'		{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_listcount;
				    i->constant.count=$2.count;
				    i->constant.flags=$2.flags;
				    $$.count=$2.count;
				    $$.flags=$2.flags;
				}
;
rangecl:  '[' t_exp ']'		{
				    $$.flags=RT_HASSUB1;
				}
	| '[' t_exp ',' t_exp ']'	{
				    $$.flags=RT_HASSUB2;
				}
;
qualcl:	/* empty */		{
				    $$.func=sqt_constant;
				    $$.constant.type=CINTTYPE;
				    $$.constant.val.intvalue=-1;
				}
	| unitcls TO unitcle	{
				    if ($1.type>$3.type)
					FAIL(RC_IQUAL)
				    $$.func=sqt_constant;
				    $$.constant.type=CINTTYPE;
				    $$.constant.val.intvalue=TU_DTENCODE($1.type,
								     $3.type);
				}
;
castql:	  /* empty */		{
				    $$.type=CINTTYPE;
				    $$.val.intvalue=-1;
				}
	| unitcls TO unitcle	{
				    if ($1.type>$3.type)
					FAIL(RC_IQUAL)
				    $$.type=CINTTYPE;
				    $$.val.intvalue=TU_DTENCODE($1.type,
								$3.type);
				}
;
unitcls:  unitcl		{
				    $$=$1;
				}
	| FRACTION		{
				    $$.type=TU_F1;
				}
;
unitcle:  unitcl		{
				    $$=$1;
				}
	| FRACTION fractcl	{
				    $$=$2;
				}
;
fractcl:  /* empty */		{
				    $$.type=TU_F5;
				}
	| '(' CNST ')'		{
				    if ($2.type!=CINTTYPE)
					FAILSYN;
				    switch($2.val.intvalue)
				    {
				      case 1:
					$$.type=TU_F1;
					break;
				      case 2:
					$$.type=TU_F2;
					break;
				      case 3:
					$$.type=TU_F3;
					break;
				      case 4:
					$$.type=TU_F4;
					break;
				      case 5:
					$$.type=TU_F5;
					break;
				      default:
					FAILSYN;
				    }
				}
;
unitcl:	  YEAR			{
				    $$.type=TU_YEAR;
				}
	| MONTH			{
				    $$.type=TU_MONTH;
				}
	| DAY			{
				    $$.type=TU_DAY;
				}
	| HOUR			{
				    $$.type=TU_HOUR;
				}
	| MINUTE		{
				    $$.type=TU_MINUTE;
				}
	| SECOND		{
				    $$.type=TU_SECOND;
				}
;
casecl:	  t_exp olcase lelse
	| obcase elsecl
;
olcase:	  olcase lcase
	| lcase
;
obcase:	  obcase bcase
	| bcase
;
lcase:	  WHEN t_exp	{
			    instruction_t *i;
			    parsestack_t p;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_whenexpr;
			    p.type=WHEN;
			    p.instr=i;
			    fgw_stackpush(&pstate->parsestack, &p);
			} THEN t_exp 	{
				    instruction_t *i;
				    parsestack_t p, *pp;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_jump;
				    pp=(parsestack_t *)
					   fgw_stackpop(&pstate->parsestack);
				    pp->instr->skip_to=sqt_setjump(pstate);
				    p.type=THEN;
				    p.instr=i;
				    fgw_stackpush(&pstate->parsestack, &p);
				}
;
lelse:	  			{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_elseexpr;
				} elsecl
;
bcase:	  WHEN t_aexp	{
			    instruction_t *i;
			    parsestack_t p;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_whenbool;
			    p.type=WHEN;
			    p.instr=i;
			    fgw_stackpush(&pstate->parsestack, &p);
			} THEN t_exp 	{
				    instruction_t *i;
				    parsestack_t p, *pp;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_jump;
				    pp=(parsestack_t *)
					    fgw_stackpop(&pstate->parsestack);
				    pp->instr->skip_to=sqt_setjump(pstate);
				    p.type=THEN;
				    p.instr=i;
				    fgw_stackpush(&pstate->parsestack, &p);
				}
;
elsecl:	  ELSE t_exp
	| /* empty */		{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_constant;
				    xpr_setnull(&i->constant, CINTTYPE);
				}
;
nullcl:	  NULLVALUE		{
				    $$.type=NULLVALUE;
				}
	| NOT NULLVALUE		{
				    $$.type=~NULLVALUE;
				}
;
eqcl:	  '='
	| EQ
;
t_elist:  t_elist ',' t_elst1 	{
				    $$.count=$1.count+1;
				    $$.count|=$1.flags;
				}
	| t_elst1		{
				    $$.count=1;
				    $$.flags|=$1.flags
				}
;
t_elst1:  t_aexp		{
				    $$.flags=0;
				}
	| dvarcl '.' '*'	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    fgw_move(i, &$1, sizeof(instruction_t));
				    i->func=sqt_dohashstar;
				    if (pstate->parseroptions & SAFECOPYHACK)
					 i->flags|=RT_SAFECOPY;
				    $$.flags=HASHONSTACK;
				}
	| dvarcl '.' '(' t_elist ')' {
				    FAIL(RC_NIMPL)
				}
	| t_aexp TO t_aexp	{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_to;
				    $$.flags=HASHONSTACK;
				}
;
incl:	  IN			{
				    $$.type=IN;
				}
	| NOT IN		{
				    $$.type=~IN;
				}
;
inlist:	  inlist ',' t_aexp 	{
				    parsestack_t p;
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    p.type=~IN;
				    p.instr=i;
				    fgw_stackpush(&pstate->parsestack, &p);
				}
	| t_aexp		{
				    parsestack_t p;
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    p.type=~IN;
				    p.instr=i;
				    fgw_stackpush(&pstate->parsestack, &p);
				}
;
betweencl:  BETWEEN		{
				    $$.type=BETWEEN;
				}
 	| NOT BETWEEN		{
				    $$.type=~BETWEEN;
				}
;
mrexcl:	  MATCHES		{
				    $$.type=MATCHES;
				}
 	| NOT MATCHES		{
				    $$.type=~MATCHES;
				}
;
lrexcl:	  LIKE			{
				    $$.type=LIKE;
				}
 	| NOT LIKE		{
				    $$.type=~LIKE;
				}
;
escape:	  ESCAPE t_exp
	| /* empty */		{
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_constant;
				    i->constant.type=CSTRINGTYPE;
				    i->constant.flags|=NOTONTSS;
				    i->constant.val.string="\\";
				}

;
%%

/*
** csqpc interface
*/
static void init_sqp();

/*
** the parser
*/
int sql_parser(state)
parserstate_t *state;
{
    int r;
    parserstate_t *save_pstate;

    save_pstate=pstate;
    pstate=state;
    if (pstate->parseroptions)
	pstate->parseroptions|=EXPRHACK;
    else
  	pstate->parseroptions=STMTHACK;
    pstate->ibufp=pstate->o_query+pstate->phase1.stmt_start;
    pstate->ibufe=pstate->ibufp+strlen(pstate->ibufp);
    pstate->prevtoken=-1;
 
/* FIXME non reentrant */
    stmtcnt=1;
    memset(&stmtstack, 0, sizeof(stmtstack));
    stmtstack[0].sqlstart=pstate->ibufp;
    stmtstack[0].sqlend=pstate->ibufe;
    stmtstack[1].sqlend=pstate->ibufe;
    ssp=(stmtstack_t *) &stmtstack;
/* */

    pstate->instrp=NULL;
    pstate->phcount=0;
    init_sqp();
    status=0;
    yyparse();
/*
** stored procedures and outer layers require buffer untouched
** restore whatever damage we have done
*/
    if (stmtstack[0].sqlsv)
	*stmtstack[0].sqlend=stmtstack[0].sqlsv;
    if (stmtstack[1].sqlsv)
	*stmtstack[1].sqlend=stmtstack[1].sqlsv;
/*
** free string resources
*/
    fgw_tssdrop(&(pstate->lexhead));
    sqt_emptypcode(pstate);
    pstate=save_pstate;
/*
** status clear defensively not to affect 4gl code
*/
    r=status;
    status=0;
    return r;
}

/*
** instantiates internal parser resources
*/
sql_parserinit(state)
parserstate_t *state;
{
    fgw_stackinit(&state->parsestack, sizeof(parsestack_t));
}

/*
** frees internal parser resources
*/
sql_parserfree(state)
parserstate_t *state;
{
    fgw_tssdrop(&state->lexhead);
    fgw_stackfree(&state->parsestack, NULL);
}

/*
** returns delimident flag
*/
fgw_delimident()
{
    return delimident;
}

/*
** returns child flag / return code
*/
fgw_ischild()
{
    return is_child;
}

/*
** sets fork status (output/append/pipe)
*/
fgw_setfork(ec, cs)
int ec, cs;
{
    pstate->oserr.sqlcode=ec;
    childstatus=cs;
}

/*
** statement related ops
**
** closes existing output stream
*/
closeoutput_sql()
{
    if (pstate->curr_fd &&
	pstate->curr_fd!=(fgw_fdesc *) -1)
    {
	sql_flush(pstate->txtvar, 1);
	if (pstate->curr_fd!=pstate->def_fd &&
	    !pstate->curr_fd->fd_refcount &&
	    !(pstate->curr_fd->fd_entry.signature & SS_INTERNAL))
	{
	    childstatus=fgw_fdclose(pstate->curr_fd);
	    pstate->oserr.sqlcode=status;
	}
    }
}

/*
** function API
**
** returns first element in list, element count
*/
exprstack_t *xpr_arglist(s, c)
fgw_stacktype *s;
int *c;
{
    exprstack_t *i;

    if (i=(exprstack_t *) fgw_stackpeek(s))
    {
	if (c)
	    *c=i->count;
	if (i->type==-1)
	    return NULL;
	else
	    return i-i->count+1;
    }
/*
** there should always be an empty arg list marker, but you never know
*/
    else
    {
	if (c)
	     *c=0;
	return NULL;
    }
}

/*
** drops args list
*/
void xpr_noresult(s)
fgw_stacktype *s;
{
    exprstack_t *i;
    int c, c1;

    i=(exprstack_t *) fgw_stackpeek(s);
    if ((c=i->count) && (i->type!=EMPTYMARKER))
	for (c1=c; c1; c1--, i--)
	    fgw_freetssstack(i);
    if (c>1)
	fgw_stackdrop(s, c-1);
    i=(exprstack_t *) fgw_stackpeek(s);
    i->type=EMPTYMARKER;
    i->count=0;
}

/*
** drops args list, pushes return value (can be called repeatedly)
*/
void xpr_pushresult(s, o)
fgw_stacktype *s;
exprstack_t *o;
{
    exprstack_t *i;
    int c, c1;
 
    i=(exprstack_t *) fgw_stackpeek(s);
    o->count=1;
    o->flags|=RETSTACK;
    if (i->type==EMPTYMARKER)
	fgw_stackdrop(s, 1);
    else if ((c=i->count) && !(i->flags & RETSTACK))
    {
	for (c1=c; c1; c1--, i--)
	    fgw_freetssstack(i);
	fgw_stackdrop(s, c);
    }
    else
	o->count=c+1;
    fgw_stackpush(s, o);
}

/*
** expression stack memory allocation
*/
char *xpr_malloc(s, d)
int s, d;
{
    if (d==FGW_STMTDURATION)
	return fgw_tssmalloc(&pstate->lexhead, s);
    else
	return fgw_tssmalloc(&pstate->exphead, s);
}

#define TAPEBLOCK	64

/*
** instruction generation & execution
**
** allocate new node
*/
instruction_t *sqt_newinstr(state)
parserstate_t *state;
{
    instruction_t *next, *last;
    
    if (state->pcode.parsecnt>1)
	next=state->pcode.curbuf+TAPEBLOCK-((state->pcode.parsecnt)--);
    else
    {
	if (!(next=(instruction_t *) fgw_tssmalloc(&state->pcode.pcodehead,
					   TAPEBLOCK*sizeof(instruction_t))))
	    return NULL;
	if (state->pcode.curbuf)
	{
	    last=state->pcode.curbuf+TAPEBLOCK-((state->pcode.parsecnt)--);
	    memset(last, 0 , sizeof(instruction_t));
	    last->func=sqt_jump;
	    last->skip_to=next;
	}
	state->pcode.curbuf=next;
	state->pcode.parsecnt=TAPEBLOCK-1;
	if (!pstate->pcode.entry)
	    pstate->pcode.entry=next;
    }
    memset(next, 0 , sizeof(instruction_t));
    return next;
}

/*
** returns last pcode entry as a jump address
*/
instruction_t *sqt_setjump(state)
parserstate_t *state;
{
    if (state->pcode.parsecnt>0)
	return state->pcode.curbuf+TAPEBLOCK-((state->pcode.parsecnt));
    else
	return NULL;
}

/*
** leave one empty pcode block
*/
void sqt_emptypcode(state)
parserstate_t *state;
{
    fgw_tsstype *next;

    if (state->pcode.pcodehead)
    {
	if (next=state->pcode.pcodehead->next)	/* being naughty here.... */
	    fgw_tssdrop(&next);
	state->pcode.curbuf=(instruction_t *) &(state->pcode.pcodehead->string);
	state->pcode.pcodehead->next=NULL;
	state->pcode.parsecnt=TAPEBLOCK;
	state->pcode.entry=state->pcode.curbuf;
	fgw_tssdrop(&state->pcode.parsehead);
    }
}

/*
** frees pcode blocks
*/
void sqt_droppcode(pcode)
pcode_t *pcode;
{
    if (pcode && pcode->pcodehead)
    {
	fgw_tssdrop(&pcode->parsehead);
	fgw_tssdrop(&pcode->pcodehead);
	byfill(pcode, 0, sizeof(pcode_t));
    }
}

/*
** swaps two pcodes
*/
void sqt_swappcode(s1, s2)
pcode_t *s1;
pcode_t *s2;
{
    pcode_t d;

    fgw_move(&d, s1, sizeof(d));
    fgw_move(s1, s2, sizeof(d));
    fgw_move(s2, &d, sizeof(d));
}

/*
** execute pcode
**
** FIXME: here's a whole collections of hacks (pcode, stack, exphead, stmt)
*/
int sqt_execute(pcode, stmt)
pcode_t *pcode;
fgw_stmttype *stmt;
{
    int rc;
    fgw_stacktype *stack;
    instruction_t *last, *saveinstrp=pstate->instrp;
    fgw_tsstype *saveexphead=pstate->exphead;

    if (stmt)
    {
	stack=&stmt->stack;
	pstate->exphead=stmt->usinghead;
	curstmt=stmt;
    }
    else
    {
	stack=&pstate->exprlist;
	curstmt=NULL;
    }
    if (pcode)
    {
	pstate->instrp=pcode->entry;
	last=pcode->curbuf+TAPEBLOCK-pcode->parsecnt;
    }
    else
    {
	if (!pstate->instrp)
	     pstate->instrp=pstate->pcode.entry;
	last=pstate->pcode.curbuf+TAPEBLOCK-pstate->pcode.parsecnt;
    }
    while (pstate->instrp!=last)
    {
	if (rc=pstate->instrp->func(stack))
	    return rc;
	pstate->instrp++;
    }
    if (pcode)
	pstate->instrp=saveinstrp;
    if (stmt)
	pstate->exphead=saveexphead;
    return 0;
}

/*
** operators et similia
**
** unconditional jump
*/
int sqt_jump(s)
fgw_stacktype *s;
{
    pstate->instrp=(pstate->instrp->skip_to)-1;
    return 0;
}

/*
** aggregate boolean tests: break clause
*/
int sqt_aggrbreak(s)
fgw_stacktype *s;
{
    exprstack_t *e;
    int t;

    e=(exprstack_t *) fgw_stackpop(s);
    t=xpr_toboolean(e, &nullind);
    fgw_freetssstack(e);
    if  (nullind || !t)
	return 0;
    return SQLNOTFOUND;
}

/*
** aggregate boolean tests: continue clause
*/
int sqt_aggrcont(s)
fgw_stacktype *s;
{
    exprstack_t *e;
    int t;

    e=(exprstack_t *) fgw_stackpop(s);
    t=xpr_toboolean(e, &nullind);
    fgw_freetssstack(e);
    if  (nullind || !t)
	return 0;
    return RC_CONTINUE;
}

/*
** aggregate clause: push nth column
*/
int sqt_column(s)
fgw_stacktype *s;
{
    exprstack_t *e, o;
    int f;

/*
** shouldn't happen, but just in case
*/
    if (!curstmt)
	return RC_PSNTX;
    e=(exprstack_t *) fgw_stackpop(s);
    e->count=0;				/* just to be sure */
    f=xpr_toint(e, &nullind);
    if (nullind || f<1 || !(e=sql_nexttoken(f-1, curstmt)))
    {
	xpr_setnull(&o, CINTTYPE);
	xpr_pushresult(s, &o);
	return 0;
    }
    fgw_move(&o, e, sizeof(o));
    switch (e->type)
    {
      case CDECIMALTYPE:
      case CMONEYTYPE:
      case CDTIMETYPE:
      case CINVTYPE:
      case CSTRINGTYPE:
	o.flags|=NOTONTSS;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** push constant
*/
int sqt_constant(s)
fgw_stacktype *s;
{
    fgw_stackpush(s, &(pstate->instrp->constant));
    if (pstate->instrp->constant.type==CSTRINGTYPE)
    {
	exprstack_t *e;

	e=(exprstack_t *) fgw_stackpeek(s);
	e->flags|=NOTONTSS;
    }
    return 0;
}

/*
** push variable contents
*/
int sqt_variable(s)
fgw_stacktype *s;
{
    exprstack_t *e, *t, *x, v, vs;
    int rs=-1, re, n1, n2;
    int l;
    int rc;
    hst_t hid;
    char *c, sbuf[STRINGCONVSIZE];

    if (pstate->instrp->flags & RT_HASSUB1)
    {
	t=(exprstack_t *) fgw_stackpop(s);
	re=xpr_toint(t, &n1);
	if (re<=0 || re>0x7fff || n1)
	    return RC_ISUBS;
	re--;
	rs=re;
    }
    else if (pstate->instrp->flags & RT_HASSUB2)
    {
	t=(exprstack_t *) fgw_stackpop(s);
	re=xpr_toint(t, &n1);
	t=(exprstack_t *) fgw_stackpop(s);
	rs=xpr_toint(t, &n2);
	if (re<=0 || rs<=0 || rs>re || re>0x7fff || n1 || n2)
	    return RC_ISUBS;
	rs--;
	re--;
    }
    if (!pstate->instrp->constant.count)
	hid=pstate->instrp->constant.val.identifier;
    else if (rc=fgw_evalhash(s, &hid))
	return rc;

    byfill(&v, sizeof(v), 0);
    if (rc=fgw_cvvar(&v, hid, (pstate->instrp->flags & RT_SAFECOPY)))
	return rc;
    if (rs<0)
    {
	fgw_stackpush(s, &v);
	return 0;
    }
    c=xpr_tostring(&v, &sbuf, &n1);
    vs.type=CSTRINGTYPE;
    if (!(vs.val.string=fgw_smalloc(l=re-rs+1)))
	return(RC_NOMEM);
    if (rs>stleng(c) || n1)
	xpr_setnull(&vs, CSTRINGTYPE);
    else
    {
	bycopy(c+rs, vs.val.string, l);
	*(vs.val.string+l)='\0';
    }
    fgw_stackpush(s, &vs);
    return 0;
}

/*
** push hash contents
*/
int sqt_dohashstar(s)
fgw_stacktype *s;
{
    exprstack_t o, *v;
    fgw_hstentry *e, *h;
    fgw_hstnode *n;
    hst_t eid, hid;
    int l, rc;

    if (!pstate->instrp->constant.count)
	hid=pstate->instrp->constant.val.identifier;
    else if (rc=fgw_evalhash(s, &hid))
	return rc;

/*
** nullify if symbol undefined
** FIXME return error instead?
*/
    if (!hid || !(h=fgw_hstidxget(pstate->vars, hid)))
    {
	xpr_setnull(&o, CINTTYPE);
	o.count=1;
	fgw_stackpush(s, &o);
	return 0;
    }
    else if (h->type!=T_HASH)
	return RC_INSCL;
/*
** FIXME should this be in chstc.c?
** FIXME there should never be a hash with no elements, but just in case?
*/
    o.count=1;
    n=(fgw_hstnode *) &h->entry;
    for (l=0; l<n->buckets; l++)
    {
	if (!(eid=n->bucket[l]))
	    continue;
	while (eid)
	{
	    e=fgw_hashentry(pstate->vars, eid);
	    if (e->type==T_HASH)
		return RC_INHSH;
	    if (rc=fgw_cvvar(&o, eid, (pstate->instrp->flags & RT_SAFECOPY)))
		return rc;
	    fgw_stackpush(s, &o);
	    o.count++;
	    eid=e->next;
	}
    }
    return rc;
}

/*
** TO list clause
*/
int sqt_to(s)
fgw_stacktype *s;
{
    exprstack_t *f, *t, r;
    int fi, ti, fn, tn, d;

    t=(exprstack_t *) fgw_stackpop(s);
    f=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    fi=xpr_toint(f, &fn);
    ti=xpr_toint(t, &tn);
    fgw_freetssstack(f);
    fgw_freetssstack(t);
    if (fn || tn)
    {
        xpr_setnull(&r, CINTTYPE);
	fgw_stackpush(s, &r);
    }
    else
    {
	d=(f<t)? 1: -1;
	r.type=CINTTYPE;
	r.count=1;
	r.val.intvalue=fi;
	for (;;)
	{
	    fgw_stackpush(s, &r);
	    if (r.val.intvalue==ti)
		break;
	    r.val.intvalue+=d;
	    r.count++;
	}
    }
    return 0;
}

/*
** evaluate identifier
*/
int sqt_identifier(s)
fgw_stacktype *s;
{
    exprstack_t r= { FGWIDTYPE };
    int rc=0;

    rc=fgw_evalhash(s, &r.val.identifier);
    r.count=0;
    fgw_stackpush(s, &r);
    return rc;
}

/*
** empty argument list marker
*/
int sqt_emptylist(s)
fgw_stacktype *s;
{
    exprstack_t e={ EMPTYMARKER, 0, 0, 0 };

    fgw_stackpush(s, &e);
    return 0;
}

/*
** set list length
*/
int sqt_listcount(s)
fgw_stacktype *s;
{
    exprstack_t *o, *e;
    int i, c;

    o=(exprstack_t *) fgw_stackpeek(s);
    c=pstate->instrp->constant.count;
/*
** keep track of expanded hashes on list
*/
    if (pstate->instrp->constant.flags & HASHONSTACK)
	for (i=c, e=o; i; i--, e--)
	    if (e->count)
	    {
		c+=e->count-1;
		e-=(e->count-1);
	    }
    o->count=c;
    return 0;
}

/*
** check return list from function
*/
int sqt_checkfunc(s)
fgw_stacktype *s;
{
    exprstack_t *o;

    o=(exprstack_t *) fgw_stackpeek(s);

    if (!(o->flags & RETSTACK) || o->count!=1)
	return RC_WRCNT;
    o->count=0;
    o->flags&=!RETSTACK;
    return 0;
}

/*
** assignment
*/
int sqt_assign(s)
fgw_stacktype *s;
{
    exprstack_t cv, *t, *e, *sub;
    int rs=-1, re, n1, n2;
    int vl, el, ol, sp;
    int rc;
    char *tb, *eb, ebuf[STRINGCONVSIZE];
    char *v, vbuf[STRINGCONVSIZE];

    e=(exprstack_t *) fgw_stackpop(s);
    if (pstate->instrp->flags & RT_HASSUB1)
    {
	t=(exprstack_t *) fgw_stackpop(s);
	re=xpr_toint(t, &n1);
	if (re<=0 || re>0x7fff || n1)
	    return RC_ISUBS;
	re--;
	rs=re;
    }
    else if (pstate->instrp->flags & RT_HASSUB2)
    {
	t=(exprstack_t *) fgw_stackpop(s);
	re=xpr_toint(t, &n1);
	t=(exprstack_t *) fgw_stackpop(s);
	rs=xpr_toint(t, &n2);
	if (re<=0 || rs<=0 || rs>re || re>0x7fff || n1 || n2)
	    return RC_ISUBS;
	rs--;
	re--;
    }
    t=(exprstack_t *) fgw_stackpop(s);
    if (rs<0)
    {
	if (t->type!=FGWIDTYPE)
	    return RC_INHST;
	xpr_setvar(pstate->vars, e, t->val.identifier);
	fgw_freetssstack(e);
	return 0;
    }
    if (t->type!=FGWIDTYPE)
	return RC_INHST;

/* FIXME: this could be optimized */
    if (rc=fgw_cvvar(&cv, t->val.identifier, 0))
	return rc;
    v=xpr_tostring(&cv, &vbuf, &n1);
    vl=stleng(v);
    if (!(tb=fgw_smalloc(ol=rs-re+1)))
	return RC_NOMEM;
    stcopy(v, tb);
    eb=xpr_tostring(e, &ebuf, &n2);
    if ((el=stleng(eb))>ol)
	el=ol;
    bycopy(eb, tb+rs, el);
/*
** fill with spaces as appropriate
*/
    if (rs>vl)
	byfill(tb+vl, rs-vl, ' ');
    if ((sp=rs+el)<=re)
	byfill(tb+sp, re-sp+1, ' ');
/*
** zero terminate if appropriate
*/
    if (re>=vl)
        *(tb+re+1)='\0';
    fgw_hstidxadd(pstate->vars, t->val.identifier, CSTRINGTYPE, 0, tb);
    fgw_sfree(tb);
    fgw_freetssstack(e);
    return 0;
}

/*
** multiple assignment
** (INVOKE - complain if source and target haven't equal count)
*/
int sqt_assign2(s)
fgw_stacktype *s;
{
    exprstack_t *t, *e;
    int i, tc, ec;

    t=(exprstack_t *) fgw_stackpeek(s);
    tc=t->count;
    if (tc)
	e=t-tc;
    else
	e=t-1;
    ec=e->count;
    if (ec==tc)
    {
	for (i=ec; i; i--, e--, t--)
	{
	    xpr_setvar(pstate->vars, e, t->val.identifier);
	    fgw_freetssstack(e);
	}
	fgw_stackdrop(s, tc? tc: 1);
	fgw_stackdrop(s, ec? ec: 1);
	return 0;
    }
    else
    {
	for (i=ec; i; i--, e--);
	    fgw_freetssstack(e);
	fgw_stackdrop(s, tc? tc: 1);
	fgw_stackdrop(s, ec? ec: 1);
	return RC_WRCNT;
    }
}

/*
** multiple assignment
** (INTO - assign as much as possible, no complaints)
*/
int sqt_assign3(s)
fgw_stacktype *s;
{
    exprstack_t *t, *e, *ef;
    int i, tc, ec;

    t=(exprstack_t *) fgw_stackpeek(s);
    tc=t->count;
    if (tc)
	e=t-tc;
    else
	e=t-1;
    ec=e->count;
    if (ec>1)
	e=e-ec+1;
    if (tc>1)
	t=t-tc+1;
    ef=e;
    for (i=0; i<ec && i<tc; i++, e++, t++);
	xpr_setvar(pstate->vars, e, t->val.identifier);
    for (i=ec; i; i--, ef++)
	fgw_freetssstack(ef);
    fgw_stackdrop(s, tc? tc: 1);
    fgw_stackdrop(s, ec? ec: 1);
    return 0;
}

/*
** when operator (boolean expression)
*/
int sqt_whenbool(s)
fgw_stacktype *s;
{
    exprstack_t *e;
    int t;

    e=(exprstack_t *) fgw_stackpop(s);
    t=xpr_toboolean(e, &nullind);
    fgw_freetssstack(e);
    if  (nullind || !t)
	return sqt_jump(s);
    return 0;
}

/*
** when operator (expression comparison)
*/
int sqt_whenexpr(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2;

    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpeek(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_freetssstack(o2);
    if  (nullind || t)
	return sqt_jump(s);
    fgw_freetssstack(o1);
    fgw_stackdrop(s, 1);
    return 0;
}

/*
** else operator (expression comparison): cleanup expression from stack
*/
int sqt_elseexpr(s)
fgw_stacktype *s;
{
    exprstack_t *e;

    e=(exprstack_t *) fgw_stackpop(s);
    fgw_freetssstack(e);
    return 0;
}

/*
** concatenation
*/
int sqt_dpipe(s)
fgw_stacktype *s;
{
    exprstack_t *o1, *o2, r;
    int rc=0, l;

    byfill(&r, sizeof(r), 0);
    xpr_setnull(&r, CINTTYPE);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    fgw_2string(o1, o2);
    r.val.string=(char *) fgw_smalloc((l=strlen(sholder1)+strlen(sholder2)));
    if (!(r.val.string))
    	rc=RC_NOMEM;
    else
    {
	r.type=CSTRINGTYPE;
	r.length=
	stcopy(sholder1, r.val.string);
	stcat(sholder2, r.val.string);
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** picture
*/
int sqt_picture(s)
fgw_stacktype *s;
{
    char *f;
    int n, rc=0;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    r.type=CSTRINGTYPE;
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    if (!(f=fgw_smalloc(64)))
    {
	xpr_setnull(&r, CSTRINGTYPE);
	rc=RC_NOMEM;
    }
    else if (o2->type==CSTRINGTYPE)
    {
	r.val.string=xpr_tofmtstring(o1, f, 64, o2->val.string, &n);
	rc=status;
    }
    else
	r.val.string=xpr_tostring(o2, f, &n);
    if (n)
	xpr_setnull(&r, CSTRINGTYPE);
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** addition
*/
int sqt_add(s)
fgw_stacktype *s;
{
    exprstack_t *l, *r;
    exprstack_t *o1, *o2, d;
    intrvl_t in1, in2;
    int rc=0;

    byfill(&d, sizeof(d), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    switch(d.type=fgw_optype(o1, o2, &l, &r))
    {
      case CDTIMETYPE:
	dtaddinv_sqp(l, r, &d);
	break;
      case CDATETYPE:
	if (xpr_isnull(l)||xpr_isnull(r))
	    xpr_setnull(&d, CDATETYPE);
	else switch (r->type)
	{
	  case CINTTYPE:
	  case CDOUBLETYPE:
	    d.type=CDATETYPE;
	    d.val.intvalue=l->val.intvalue+xpr_toint(r, NULL);
	    break;
	  default:
	    dtaddinv_sqp(l, r, &d);
	}
	break;
      case CINVTYPE:
	if (inaddsub_sqp(o1, o2, &in1, &in2, &d) &&
	    (rc=inadd(&in1, &in2, d.val.interval)))
	    xpr_setnull(&d, CINVTYPE);
	break;
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (fgw_2decimal(o1, o2, &d) &&
	    (rc=decadd(dholder1, dholder2, d.val.decimal)))
	    xpr_setnull(&r, d.type);
	break;
      case CDOUBLETYPE:
      case CSTRINGTYPE:
	fgw_2double(o1, o2);
	fgw_setdouble(&d, fholder1+fholder2);
	break;
      case CINTTYPE:
	fgw_2int(o1, o2);
	fgw_setint(&d, iholder1+iholder2);
	break;
      default:
	xpr_setnull(&d, CINTTYPE);
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &d);
    return rc;
}

/*
** subtraction
*/
int sqt_sub(s)
fgw_stacktype *s;
{
    int d, rc=0;
    intrvl_t in1, in2;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    if (o1->type==CDTIMETYPE)
    {
	if (o2->type==CINVTYPE)
	    dtsubinv_sqp(o1, o2, &r);
	else
	    dtsub_sqp(o1, o2, &r);
    }
    else if (o1->type==CDATETYPE)
    {
	if (xpr_isnull(o1)||xpr_isnull(o2))
	    xpr_setnull(&r, CDATETYPE);
	else switch (o2->type)
	{
	  case CINTTYPE:
	  case CDOUBLETYPE:
	    r.type=CDATETYPE;
	    r.val.intvalue=o1->val.intvalue-xpr_toint(o2, NULL);
	    break;
	  case CINVTYPE:
	    dtsubinv_sqp(o1, o2, &r);
	    break;
	  case CDTIMETYPE:
	    dtsub_sqp(o1, o2, &r);
	    break;
	  default:
	    d=xpr_todate(o2, NULL);
	    r.type=CINTTYPE;
	    r.val.intvalue=o1->val.intvalue-d;
	}
    }
    else if (o1->type==CINVTYPE)
    {
	if (inaddsub_sqp(o1, o2, &in1, &in2, &r) &&
	    (rc=insub(&in1, &in2, r.val.interval)))
	    xpr_setnull(&r, CINVTYPE);
    }
    else switch (r.type=fgw_exprtype(o1->type, o2->type))
    {
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (fgw_2decimal(o1, o2, &r) &&
	    (rc=decsub(dholder1, dholder2, r.val.decimal)))
	    xpr_setnull(&r, r.type);
	break;
      case CSTRINGTYPE:
      case CDOUBLETYPE:
	fgw_2double(o1, o2);
	fgw_setdouble(&r, fholder1-fholder2);
	break;
      case CINTTYPE:
	fgw_2int(o1, o2);
	fgw_setint(&r, iholder1-iholder2);
	break;
      default:
	xpr_setnull(&r, CINTTYPE);
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** multiplication
*/
int sqt_mul(s)
fgw_stacktype *s;
{
    exprstack_t *l, r;
    exprstack_t *o1, *o2, d;
    intrvl_t *ip1, in1;
    int n1, n2, rc=0;
    double f;

    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    byfill(&d, sizeof(d), 0);
    switch (d.type=fgw_optype(o1, o2, &l, &r))
    {
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (fgw_2decimal(o1, o2, &d) &&
	    (rc=decmul(dholder1, dholder2, d.val.decimal)))
	    xpr_setnull(&d, d.type);
	break;
      case CDOUBLETYPE:
      case CSTRINGTYPE:
	fgw_2double(o1, o2);
	fgw_setdouble(&d, fholder1*fholder2);
	break;
      case CINTTYPE:
	fgw_2int(o1, o2);
	fgw_setint(&d, iholder1*iholder2);
	break;
      case CINVTYPE:
	ip1=xpr_toinv(l, &in1, -1, &n1);
	f=xpr_todouble(r, &n2);
	if (!(d.val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
	{
	    xpr_setnull(&d, CINVTYPE);
	    rc=RC_NOMEM;
	}
	else
	{
	    if (n1||n2)
		xpr_setnull(&d, CINVTYPE);
	    rc=invmuldbl(ip1, f, d.val.interval);
	}
	break;
      default:
	xpr_setnull(&d, CINTTYPE);
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &d);
    return rc;
}

/*
** division
*/
int sqt_div(s)
fgw_stacktype *s;
{
    exprstack_t *o1, *o2, r;
    int rc=0;

    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (o1->type==CINVTYPE)
    {
	int n1, n2;
	intrvl_t *ip1, *ip2, in2;
	double f;

	if (o2->type==CINTTYPE || o2->type==CDOUBLETYPE)
	{
	    ip1=xpr_toinv(o1, &in2, -1, &n1);
	    f=xpr_todouble(o2, &n2);
	    r.type=CINVTYPE;
	    if (!(r.val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
	    {
		xpr_setnull(&r, CINVTYPE);
		rc=RC_NOMEM;
	    }
	    else
	    {
		r.val.interval->in_qual=ip1->in_qual;
		if (n1||n2 || (rc=invdivdbl(ip1, f, r.val.interval)))
		    xpr_setnull(&r, CINVTYPE);
	    }
	}
	else
	{
	    ip1=xpr_toinv(o1, &in2, -1, &n1);
	    ip2=xpr_toinv(o2, &in2, -1, &n2);
	    r.type=CDOUBLETYPE;
	    if (n1||n2 || (rc=invdivinv(ip1, ip2, &(r.val.real))))
		xpr_setnull(&r, CDOUBLETYPE);
	}
    }
    else switch (r.type=fgw_exprtype(o1->type, o2->type))
    {
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (fgw_2decimal(o1, o2, &r) &&
	    (rc=decdiv(dholder1, dholder2, r.val.decimal)))
	    xpr_setnull(&r, r.type);
	break;
      case CSTRINGTYPE:
      case CDOUBLETYPE:
	fgw_2double(o1, o2);
/*
** avoid problems with null or 0 divisors...
*/
	if (nullind)
	    xpr_setnull(&r, CDOUBLETYPE);
	else if (fholder2==0)
	    rc=RC_DZERO;
	else
	    fgw_setdouble(&r, fholder1/fholder2);
	break;
      case CINTTYPE:
	fgw_2int(o1, o2);
	if (nullind)
	    xpr_setnull(&r, CINTTYPE);
	else if (iholder2==0)
	    rc=RC_DZERO;
	else
	    fgw_setint(&r, iholder1/iholder2);
	break;
      default:
	xpr_setnull(&r, CINTTYPE);
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** units
*/
int sqt_units(s)
fgw_stacktype *s;
{
    exprstack_t i, *o, r;
    int n, rc=0;

    byfill(&r, sizeof(r), 0);
    xpr_setnull(&r, CINVTYPE);
    o=(exprstack_t *) fgw_stackpop(s);
/*
**  we complicate things a bit to have units behave as in the engine
**  rather than an interval shorthand
*/
    i.type=CINTTYPE;
    i.val.intvalue=xpr_toint(o, NULL);
    r.type=CINVTYPE;
    if (!(r.val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
    {
	xpr_setnull(&r, CINVTYPE);
	rc=RC_NOMEM;
    }
    else
    {
	xpr_toinv(&i, r.val.interval, pstate->instrp->constant.val.intvalue,
		  &n);
	if (n)
	    xpr_setnull(&r, CINVTYPE);
    }
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** casts: integer
*/
int sqt_tointeger(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CINTTYPE);
    else
	r.val.intvalue=xpr_toint(o, NULL);
    r.type=CINTTYPE;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** casts: double
*/
int sqt_todouble(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CDOUBLETYPE);
    else
	r.val.real=xpr_todouble(o, NULL);
    r.type=CDOUBLETYPE;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** casts: decimal, money
*/
int sqt_todecimal(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;
    char *b;
    int rc=0;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, pstate->instrp->constant.type);
    else if (!(b=fgw_smalloc(sizeof(dec_t))))
	rc=RC_NOMEM;
    else
	r.val.decimal=xpr_todecimal(o, b, NULL);
    r.type=pstate->instrp->constant.type;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** casts: date
*/
int sqt_todate(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CDATETYPE);
    else
	r.val.intvalue=xpr_todate(o, NULL);
    r.type=CDATETYPE;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** casts: datetime
*/
int sqt_todatetime(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;
    char *b;
    int rc=0;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CDTIMETYPE);
    else if (!(b=fgw_smalloc(sizeof(dtime_t))))
	rc=RC_NOMEM;
    else
	r.val.datetime=xpr_todtime(o, b, pstate->instrp->constant.val.intvalue,
				   NULL);
    r.type=CDTIMETYPE;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** casts: interval
*/
int sqt_tointerval(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;
    char *b;
    int rc=0;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CINVTYPE);
    else if (!(b=fgw_smalloc(sizeof(intrvl_t))))
	rc=RC_NOMEM;
    else
	r.val.interval=xpr_toinv(o, b, pstate->instrp->constant.val.intvalue,
				 NULL);
    r.type=CINVTYPE;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** casts: string
*/
int sqt_tostring(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;
    char *b;
    int rc=0;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CSTRINGTYPE);
    else if (o->type==CSTRINGTYPE)
    {
	r.type=o->type;
	r.val.string=o->val.string;
	o->val.string=NULL;
    }
    else
    {
	r.type=CSTRINGTYPE;
	if (!(b=fgw_smalloc(STRINGCONVSIZE)))
	    rc=RC_NOMEM;
	else
	    r.val.string=xpr_tostring(o, b, NULL);
    }
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** casts: byte
*/
int sqt_tobyte(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;
    int rc=0;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CLOCATORTYPE);
    else
	rc=RC_NIMPL;		/* FIXME */
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** unary plus
*/
int sqt_plus(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;

    byfill(&r, sizeof(r), 0);
    o=(exprstack_t *) fgw_stackpop(s);
    if (xpr_isnull(o))
	r=*o;
    else
	switch (o->type)
 	{
 	  case CSTRINGTYPE:
	    fgw_setdouble(&r, xpr_todouble(o, &nullind));
	    break;
 	  case CDECIMALTYPE:
 	  case CMONEYTYPE:
 	  case CDOUBLETYPE:
	  case CINTTYPE:
	  case CINVTYPE:
	    r=*o;
	    break;
/* FIXME datetime */
	  default:
	    xpr_setnull(&r, CINTTYPE);
	}
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** unary minus
*/
int sqt_minus(s)
fgw_stacktype *s;
{
    int rc=0;
    dec_t dec1;
    exprstack_t *o, r;

    byfill(&r, sizeof(r), 0);
    o=(exprstack_t *) fgw_stackpop(s);
    if (xpr_isnull(o))
	r=*o;
    else
	switch (o->type)
 	{
 	  case CSTRINGTYPE:
	    fgw_setdouble(&r, -xpr_todouble(o, &nullind));
	    break;
	  case CDECIMALTYPE:
	  case CMONEYTYPE:
	    rc=deccvlong(-1, &dec1);
	    r.type=o->type;
	    if (!(r.val.decimal=(dec_t *) fgw_smalloc(sizeof(dec_t))))
		rc=RC_NOMEM;
	    else
		decmul(o->val.decimal, &dec1, r.val.decimal);
	    break;
 	  case CDOUBLETYPE:
	    r.type=o->type;
	    r.val.real=-o->val.real;
	    break;
	  case CINTTYPE:
	    r.type=o->type;
	    r.val.intvalue=-o->val.intvalue;
	    break;
	  case CINVTYPE:
	    r.type=o->type;
	    if (!(r.val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
		rc=RC_NOMEM;
	    else
		invmuldbl(o->val.interval, -1.0, r.val.interval);
	    break;

/* FIXME: date, datetime */
	  default:
	    xpr_setnull(&r, r.type);
	}
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** in: member comparison
*/
int sqt_in(s)
fgw_stacktype *s;
{
    exprstack_t *m, *e, r;
    int t;

    byfill(&r, sizeof(r), 0);
    m=(exprstack_t *) fgw_stackpop(s);
    e=(exprstack_t *) fgw_stackpeek(s);
    if (xpr_isnull(e))
	xpr_setnull(&r, CINTTYPE);
    else
    {
	t=fgw_compare(e->type, e, m);
	if (!nullind && !t)
	{
	    r.type=CINTTYPE;
	    r.val.intvalue=1;
	}
	else 
	{
	    fgw_freetssstack(m);
	    return 0;
	}
    }
    fgw_freetssstack(m);
    fgw_freetssstack(e);
    fgw_stackdrop(s, 1);
    fgw_stackpush(s, &r);
    return sqt_jump(s);
}

/*
** in: last member comparison - test & cleanup
*/
int sqt_inend(s)
fgw_stacktype *s;
{
    exprstack_t *m, *e, r;
    int t;

    byfill(&r, sizeof(r), 0);
    m=(exprstack_t *) fgw_stackpop(s);
    e=(exprstack_t *) fgw_stackpop(s);
    if (xpr_isnull(e))
	xpr_setnull(&r, CINTTYPE);
    else
    {
	r.type=CINTTYPE;
	r.val.intvalue=0;

	t=fgw_compare(e->type, e, m);
	if (!nullind && !t)
	    r.val.intvalue=1;
    }
    fgw_freetssstack(m);
    fgw_freetssstack(e);
    fgw_stackpush(&pstate->exprlist, &r);
    return 0;
}

/*
** not in: member comparison
*/
int sqt_ni(s)
fgw_stacktype *s;
{
    exprstack_t *m, *e, r;
    int t;

    byfill(&r, sizeof(r), 0);
    m=(exprstack_t *) fgw_stackpop(s);
    e=(exprstack_t *) fgw_stackpeek(s);
    if (xpr_isnull(e))
	xpr_setnull(&r, CINTTYPE);
    else
    {
	t=fgw_compare(e->type, e, m);
/*
** a null in a NOT IN clause will yield NULL
** (NOT exp IN & exp NOT IN are semantically different. is this right?)
*/
	if (nullind)
	    xpr_setnull(&r, CINTTYPE);
	else if (!t)
	{
	    r.type=CINTTYPE;
	    r.val.intvalue=0;
	}
	else
	{
	    fgw_freetssstack(m);
	    return 0;
	}
    }
    fgw_freetssstack(m);
    fgw_freetssstack(e);
    fgw_stackdrop(s, 1);
    fgw_stackpush(s, &r);
    return sqt_jump(s);
}

/*
** not in: last member comparison - test & cleanup
*/
int sqt_niend(s)
fgw_stacktype *s;
{
    exprstack_t *m, *e, r;
    int t;

    byfill(&r, sizeof(r), 0);
    m=(exprstack_t *) fgw_stackpop(s);
    e=(exprstack_t *) fgw_stackpop(s);
    if (xpr_isnull(e))
	xpr_setnull(&r, CINTTYPE);
    else
    {
	r.type=CINTTYPE;
	r.val.intvalue=1;

	t=fgw_compare(e->type, e, m);
/*
** a null in a NOT IN clause will yield NULL
** (NOT exp IN & exp NOT IN are semantically different. is this right?)
*/
	if (nullind)
	    xpr_setnull(&r, CINTTYPE);
	else if (!t)
	    r.val.intvalue=0;
    }
    fgw_freetssstack(m);
    fgw_freetssstack(e);
    fgw_stackpush(&pstate->exprlist, &r);
    return 0;
}

/*
** between
*/
int sqt_between(s)
fgw_stacktype *s;
{
    int rl, rh;
    exprstack_t *e, *el, *eh, r;

    byfill(&r, sizeof(r), 0);
    eh=(exprstack_t *) fgw_stackpop(s);
    el=(exprstack_t *) fgw_stackpop(s);
    e=(exprstack_t *) fgw_stackpop(s);
    if (xpr_isnull(e))
	xpr_setnull(&r, CINTTYPE);
    else
    {
/*
** el needs to be smaller than eh, but that's ok the engine
** behaves the same way
*/
	rl=fgw_compare(e->type, e, el);
	if (nullind)
	    xpr_setnull(&r, CINTTYPE);
	else
	{
	    rh=fgw_compare(e->type, e, eh);
	    if (nullind)
		xpr_setnull(&r, CINTTYPE);
	    else if (pstate->instrp->constant.type==BETWEEN)
		fgw_setint(&r, rl>=0 && rh<=0);
	    else
		fgw_setint(&r, rl<0 || rh>0);
	}
    }
    fgw_freetssstack(e);
    fgw_freetssstack(el);
    fgw_freetssstack(eh);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** matches
*/
int sqt_matches(s)
fgw_stacktype *s;
{
    int t, rc=0;
    char *e, esc[STRINGCONVSIZE];
    exprstack_t *o1, *o2, *o3, r;

    byfill(&r, sizeof(r), 0);
    o3=(exprstack_t *) fgw_stackpop(s);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);

    fgw_2string(o1, o2);
    if (nullind)
	xpr_setnull(&r, CINTTYPE);
    else
    {
#ifdef I4GLVER	/* FIXME: implemented only if using 4gl */
	retquote(sholder1);
	retquote(sholder2);
 	e=xpr_tostring(o3, &esc, NULL);
/* FIXME: should I be testing for a null escape here? */
/* FIXME: using 4gl internals */
	_domatches((char) *e);
	popint(&t);
	if (pstate->instrp->constant.type==MATCHES)
	    fgw_setint(&r, t);
	else
	    fgw_setint(&r, !t);
#else
	xpr_setnull(&r, CINTTYPE);
	rc=RC_NIMPL;
#endif
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_freetssstack(o3);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** like
*/
int sqt_like(s)
fgw_stacktype *s;
{
    int t, rc=0;
    char *e, esc[STRINGCONVSIZE];
    exprstack_t *o1, *o2, *o3, r;

    byfill(&r, sizeof(r), 0);
    o3=(exprstack_t *) fgw_stackpop(s);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    fgw_2string(o1, o2);
    if (nullind)
	xpr_setnull(&r, CINTTYPE);
    else
    {
#ifdef I4GLVER	/* FIXME: implemented only if using 4gl */
	retquote(sholder1);
	retquote(sholder1);
	retquote(sholder2);
 	e=xpr_tostring(o3, &esc, NULL);
/* FIXME: should I be testing for a null escape here? */
/* FIXME: using 4gl internals */
	_dolike((char) *e);
	popint(&t);
	if (pstate->instrp->constant.type==LIKE)
	    fgw_setint(&r, t);
	else
	    fgw_setint(&r, !t);
#else
	xpr_setnull(&r, CINTTYPE);
	rc=RC_NIMPL;
#endif
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_freetssstack(o3);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** or
*/
int sqt_or(s)
fgw_stacktype *s;
{
    int b1, b2, n1, n2, t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    b1=xpr_toboolean(o1, &n1);
    b2=xpr_toboolean(o2, &n2);
    t=b1 || b2;
    nullind=(n1 && n2) || ((n1 || n2) && !(b1 || b2));
    fgw_setint(&r, t);
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** and
*/
int sqt_and(s)
fgw_stacktype *s;
{
    int b1, b2, n1, n2;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    b1=xpr_toboolean(o1, &n1);
    b2=xpr_toboolean(03, &n2);
    nullind=n1||n2;
    fgw_setint(&r, b1 && b2);
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** not
*/
int sqt_not(s)
fgw_stacktype *s;
{
    int b;
    exprstack_t *o, r;

    byfill(&r, sizeof(r), 0);
    o=(exprstack_t *) fgw_stackpop(s);
    b=xpr_toboolean(o, &nullind);
    fgw_setint(&r, !b);
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** is [not] null
*/
int sqt_isnull(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o, r;

    byfill(&r, sizeof(r), 0);
    o=(exprstack_t *) fgw_stackpop(s);
    nullind=0;
    t=xpr_isnull(o);
    if (pstate->instrp->constant.type==NULLVALUE)
	fgw_setint(&r, t);
    else
	fgw_setint(&r, !t);
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** equal
*/
int sqt_eq(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, !t);
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** not equal
*/
int sqt_ne(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, (t!=0));
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** greater
*/
int sqt_gt(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, (t>0));
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** greater or equal
*/
int sqt_ge(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, (t>=0));
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** less than
*/
int sqt_lt(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, (t<0));
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** less than or equal
*/
int sqt_le(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, (t<=0));
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** known functions
**
** ascii
*/
static int ascii_sqp(s)
fgw_stacktype *s;
{
    int c, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
/* FIXME: not GLS aware */
    if (!(o.val.string=fgw_smalloc(1)))
	 return RC_NOMEM;
    else
    {
	o.type=CSTRINGTYPE;
	c=xpr_toint(i, &n);
	if (n)
	   xpr_setnull(&o, CSTRINGTYPE);
	else if (c<1 || c>255)
	   return RC_BFINV;
	else
	{
	    *o.val.string=(char) c;
	    *(o.val.string+1)='\0';
	}
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** clipped
*/
static int clipped_sqp(s)
fgw_stacktype *s;
{
    int n, l;
    exprstack_t *i, o;
    char *c, cbuf[STRINGCONVSIZE], *p;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    if (n)
	l=0;
    else if (l=stleng(c))
    {
	p=c+l-1;
	while (*p--==' ')
	    l--;
    }
    if (!(o.val.string=fgw_smalloc(l)))
	return RC_NOMEM;
    else
    {
	o.type=CSTRINGTYPE;
	if (n)
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	{
	    if (l)
		bycopy(c, o.val.string, l);
	    *(o.val.string+l)='\0';
	}
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** does actual padding
*/
static dopadding_sqp(cnt, ist, ost)
int cnt;
char *ist, *ost;
{
    int l;

    l=stleng(ist);
    while (cnt>0)
    {
	bycopy(ist, ost, cnt);
	cnt-=l;
	ost+=l;
    }
}

/*
** spaces
*/
static int spaces_sqp(s)
fgw_stacktype *s;
{
    int sp, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    sp=xpr_toint(i, &n);
    if (n)
	sp=1;
    if (sp<=0)
	return RC_BFINV;
    else if (!(o.val.string=(char *) fgw_smalloc(sp)))
	return RC_NOMEM;
    if (n)
	xpr_setnull(&o, CSTRINGTYPE);
    else
    {
	o.type=CSTRINGTYPE;
	dopadding_sqp(sp, " ", o.val.string);
	*(o.val.string+sp)='\0';
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sleep
*/
static int sleep_sqp(s)
fgw_stacktype *s;
{
    int t, n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    i=xpr_arglist(s, NULL);
    t=xpr_toint(i, &n);
    byfill(&o, sizeof(o), 0);
    o.type=CINTTYPE;
    if (n || t<1 || t>1000)
	xpr_setnull(&o, CINTTYPE);
    else
	o.val.intvalue=sleep(t);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** exec
*/
static int exec_sqp(s)
fgw_stacktype *s;
{
    int n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    else
    {
	c=xpr_tostring(i, &cbuf, &n);
/*
** a bit too overprotective, but only childs can exec
*/
	if (is_child)
	{
	    fgw_zapfd(0);
	    sql_zapstmt(0);
	    execl("/bin/sh", "sh", "-c", c, NULL);
	    pstate->oserr.sqlcode=errno;
	}
	else
	    return RC_CNUHR;
	o.type=CINTTYPE;
	o.val.intvalue=-1;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** fork
*/
static int dofork_sqp(s)
fgw_stacktype *s;
{
    int pid;

    pid=(int) fork();
/*
** parent branch
*/
    if (pid)
	pstate->oserr.sqlcode=errno;
/*
** child branch
*/
    else
    {
/*
** children do not have a default output and don't mess with the parent
** current output
*/
	pstate->def_fd=(fgw_fdesc *) -1;
	pstate->curr_fd=pstate->def_fd;
	sql_openfile(pstate->txtvar, pstate->def_fd);
	sql_flush(pstate->txtvar, 1);
	pstate->forkbase=pstate->control.count;
	fgw_zapfd(0);
	sql_zapstmt(-1);
	is_child=0x100;
    }
    return pid;
}

static int fork_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    if (!pstate->touch || risnull(CINTTYPE, (char *) &pstate->touch))
	return RC_NOFRK;
    o.type=CINTTYPE;
    o.val.intvalue=dofork_sqp(s);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** fopen
*/
static int fopen_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;
    fgw_fdesc *fd_p;

    byfill(&o, sizeof(o), 0);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    i=xpr_arglist(s, NULL);
    fgw_2string(i, i+1);
    if (fd_p=fgw_fileopen(sholder1, sholder2))
    {
	fd_p->fd_entry.signature=pstate->signature | SS_INTERNAL;
	o.type=CINTTYPE;
	o.val.intvalue=fd_p->fd_entry.int_id;
    }
    else
    {
	xpr_setnull(&o, CINTTYPE);
	pstate->oserr.sqlcode=errno;
	status=0;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** popen
*/
static int popen_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;
    fgw_fdesc *fd_p;

    byfill(&o, sizeof(o), 0);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    i=xpr_arglist(s, NULL);
    fgw_2string(i, i+1);
    if (fd_p=fgw_pipeopen(sholder1, sholder2))
    {
	fd_p->fd_entry.signature=pstate->signature | SS_INTERNAL;
	o.type=CINTTYPE;
	o.val.intvalue=fd_p->fd_entry.int_id;
    }
    else
    {
	xpr_setnull(&o, CINTTYPE);
	pstate->oserr.sqlcode=errno;
	status=0;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sclose
*/
static int sclose_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;
    fgw_fdesc *fd_p;

    byfill(&o, sizeof(o), 0);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    i=xpr_arglist(s, NULL);
    if (fd_p=fgw_findfd(xpr_toint(i, NULL), pstate->signature | SS_INTERNAL))
	childstatus=fgw_fdclose(fd_p);
    o.type=CINTTYPE;
    o.val.intvalue=status? -1: 0;
    pstate->oserr.sqlcode=status;
    status=0;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** getenv
*/
static int getenv_sqp(s)
fgw_stacktype *s;
{
    int n, l;
    char *e, ebuf[STRINGCONVSIZE], *v;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    l=0;
    i=xpr_arglist(s, NULL);
    e=xpr_tostring(i, &ebuf, &n);
    if (!n && (v=getenv(e)))
	l=stleng(v);
    if (!(o.val.string=fgw_smalloc(l)))
	return RC_NOMEM;
    else
    {
	o.type=CSTRINGTYPE;
	if (n)
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	{
	    if (l)
		bycopy(v, o.val.string, l);
	    *(o.val.string+l)='\0';
	}
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** wait
*/
static int wait_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    o.type=CINTTYPE;
    do
    {
        o.val.intvalue=wait(&childstatus);
    } while (o.val.intvalue==-1 && errno==EINTR);
    if (o.val.intvalue==-1)
        pstate->oserr.sqlcode=errno;
    else
        childstatus=childstatus>>8;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** waitpid
*/
static int dowaitpid_sqp(p)
int p;
{
    int r;

/* FIXME handle NULLs */
    do
    {
	r=waitpid(p, &childstatus, WUNTRACED);
    } while (r==-1 && errno==EINTR);
    if (r==-1)
        pstate->oserr.sqlcode=errno;
    else
        childstatus=childstatus>>8;
    return r;
}

static int waitpid_sqp(s)
fgw_stacktype *s;
{
    int pid, n1;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    else
    {
	pid=xpr_toint(i, &n1);
	o.type=CINTTYPE;
	o.val.intvalue=dowaitpid_sqp(pid);
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** index
*/
static int index_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    fgw_2string(i, i+1);
    if (nullind)
	xpr_setnull(&o, CINTTYPE);
    else
    {
	o.type=CINTTYPE;
	o.val.intvalue=fgw_pos(sholder1, sholder2);
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** pad
*/
static int pad_sqp(s)
fgw_stacktype *s;
{
    int sp, n1, n2;
    char *ps, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    ps=xpr_tostring(i++, &cbuf, &n2);
    sp=xpr_toint(i, &n1);
    if (n1||n2)
	sp=1;
    else if (sp<=0)
	return RC_BFINV;
    else if (!(o.val.string=(char *) fgw_smalloc(sp)))
	return RC_NOMEM;
    if (n1||n2)
	xpr_setnull(&o, CSTRINGTYPE);
    else
    {
	o.type=CSTRINGTYPE;
	dopadding_sqp(sp, ps, o.val.string);
	*(o.val.string+sp)='\0';
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** random
*/
static int random_sqp(s)
fgw_stacktype *s;
{
    int newseed, top, p, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, &p);
    o.type=CINTTYPE;
    switch (p)
    {
      case 2:
	newseed=xpr_toint(i+1, &n);
	if (n)
	    return RC_BFINV;	
	else
	    srand48(newseed);
      case 1:
	top=xpr_toint(i, &n);
	if (n)
	    xpr_setnull(&o, CINTTYPE);
	else
	    o.val.intvalue=lrand48() % top;
	break;
      default:
	return RC_WACNT;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** current
*/
static int current_sqp(s)
fgw_stacktype *s;
{
    int q;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    if ((q=i->val.intvalue)<0)
	q=TU_DTENCODE(TU_YEAR, TU_SECOND);
    o.type=CDTIMETYPE;
    if (!(o.val.datetime=(dtime_t *) fgw_smalloc(sizeof(dtime_t))))
	return RC_NOMEM;
    else
    {
	o.val.datetime->dt_qual=q;
	dtcurrent(o.val.datetime);
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** today
*/
static int today_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CDATETYPE;
    rtoday(&o.val.intvalue);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** user
*/
static int user_sqp(s)
fgw_stacktype *s;
{
    struct passwd *p;
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CSTRINGTYPE;
    if (p=getpwuid(getuid()))
    {
	if (o.val.string=fgw_smalloc(strlen(p->pw_name)))
	    stcopy(p->pw_name, o.val.string);
	else
	    return RC_NOMEM;
    }
    else
    {
	if (o.val.string=fgw_smalloc(1))
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	    return RC_NOMEM;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** decode
*/
static int decode_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, *w, o;
    int p, c;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, &p);
    xpr_setnull(&o, CINTTYPE);
    w=i+1;
    c=p-1;
    while (c)
    {
	int r;

	if (c>1)
	{
	    r=fgw_compare(i->type, i, w);
	    w++;
	    c--;
	    if (r)
	    {
		w++;
		c--;
		continue;
	    }
	}
	o=*w;
	fgw_setint(w, 0);		/* hack: avoid freeing strings */
	break;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** nvl
*/
static int nvl_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    if (xpr_isnull(i))
        i++;
    o=*i;
    fgw_setint(i, 0);		/* hack: avoid freeing strings */
    xpr_pushresult(s, &o);
    return 0;
}

/*
** abs
*/
static int abs_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=fabs(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** mod
*/
static int mod_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    fgw_2int(i, i+1);
    o.type=CINTTYPE;
    if (nullind)
	xpr_setnull(&o, CINTTYPE);
    else if (iholder2==0)
	return RC_BFINV;
    else
	o.val.intvalue=iholder1-(iholder1/iholder2)*iholder2;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** pow
*/
static int pow_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    fgw_2double(i, i+1);
    o.type=CDOUBLETYPE;
    if (nullind)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=pow(fholder1, fholder2);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** root
*/
static int root_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    fgw_2double(i, i+1);
    o.type=CDOUBLETYPE;
    if (nullind)
	xpr_setnull(&o, CDOUBLETYPE);
    else if (fholder2==0.0)
	return RC_BFINV;
    else
	o.val.real=pow(fholder1, 1.0/fholder2);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** does actual rounding
*/
static int fgw_round(s, r)
fgw_stacktype *s;
double r;
{
    double f;
    int k, n1, n2, p;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
/*
** check args & convert
*/
    i=xpr_arglist(s, &p);
    f=xpr_todouble(i, &n1);
    if (p>2)
	return RC_WACNT;
    else
    {
	if (p==2)
	    k=xpr_toint(i+1, &n2);
	else
	{
	    k=0;
	    n2=0;
	}
	o.type=CDOUBLETYPE;
	if (n1||n2)
	    xpr_setnull(&o, CDOUBLETYPE);
	else
	{
	    double d;

	    d=pow(10.0, -k);
	    if (f>0.0)
		o.val.real=floor((f/d)+r)*d;
	    else
		o.val.real=floor((f/d)-r)*d;
	}
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** round
*/
static int round_sqp(s)
fgw_stacktype *s;
{
    return fgw_round(s, 0.5);
}

/*
** sqrt
*/
static int sqrt_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=sqrt(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** trunc
*/
static int trunc_sqp(s)
fgw_stacktype *s;
{
    return fgw_round(s, 0.0);
}

/*
** dbinfo
*/
static int dbinfo_sqp(s)
fgw_stacktype *s;
{
    int n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
/* FIXME: don't check for GLS overruns */
    rdownshift(c);
    o.type=CINTTYPE;
    if (n)
	return RC_IDBIF;
    else if (!strcmp(c, "sqlca.sqlerrd1"))
	o.val.intvalue=pstate->ca.sqlerrd1;
    else if (!strcmp(c, "sqlca.sqlerrd2"))
	o.val.intvalue=pstate->ca.sqlerrd2;
    else if (!strcmp(c, "sqlca.sqlcode"))
	o.val.intvalue=SQ_TOSQLCODE(pstate->ca.sqlcode);
    else if (!strcmp(c, "errno"))
	o.val.intvalue=pstate->oserr.sqlcode;
    else if (!strcmp(c, "$?"))
	o.val.intvalue=childstatus;
    else
	return RC_IDBIF;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sqlcode
*/
static int sqlcode_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CINTTYPE;
    o.val.intvalue=SQ_TOSQLCODE(pstate->ca.sqlcode);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sqlerrd1
*/
static int sqlerrd1_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CINTTYPE;
    o.val.intvalue=pstate->ca.sqlerrd1;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sqlerrd2
*/
static int sqlerrd2_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CINTTYPE;
    o.val.intvalue=pstate->ca.sqlerrd2;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** errno
*/
static int errno_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CINTTYPE;
    o.val.intvalue=pstate->oserr.sqlcode;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** exp
*/
static int exp_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=exp(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** log10
*/
static int log10_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else if (f<=0.0)
	return RC_BFINV;
    else
	o.val.real=log10(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** logn
*/
static int logn_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else if (f<=0.0)
	return RC_BFINV;
    else
	o.val.real=log(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** hex
*/
static int hex_sqp(s)
fgw_stacktype *s;
{
    int k, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    if (!(o.val.string=fgw_smalloc(11)))
	return RC_NOMEM;
    else
    {
	k=xpr_toint(i, &n);
	o.type=CSTRINGTYPE;
	if (n)
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	    sprintf(o.val.string, "0x%x", k);
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** char_length
*/
static int charlength_sqp(s)
fgw_stacktype *s;
{
    char *c, cbuf[STRINGCONVSIZE];
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    o.type=CINTTYPE;
    if (n)
	o.val.intvalue=0;
    else
	o.val.intvalue=stleng(c);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** length
*/
static int length_sqp(s)
fgw_stacktype *s;
{
    char *c, *p, cbuf[STRINGCONVSIZE];
    int l, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    o.type=CINTTYPE;
    if (n || !(l=stleng(c)))
	o.val.intvalue=0;
    else
    {
	p=c+l-1;
	while (l && *p--==' ')
	    l--;
	o.val.intvalue=l;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** datetime
*/
static int datetime_sqp(s)
fgw_stacktype *s;
{
    int n1, n2, q, pc, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, &pc);
    pc--;
    if ((q=(i+pc)->val.intvalue)<0)
	q=TU_DTENCODE(TU_YEAR, TU_SECOND);
    o.type=CDTIMETYPE;
    if (!(o.val.datetime=(dtime_t *) fgw_smalloc(sizeof(dtime_t))))
	return RC_NOMEM;
#ifdef HAS_DTFMT
    if (pc==2)
    {
	o.val.datetime->dt_qual=q;
	fgw_2string(i, i+1);
	r=dtcvfmtasc(sholder1, sholder2, o.val.datetime);
    }
    else if (pc>2)
	return RC_WACNT;
    else
#endif
    {
	(void) xpr_todtime(i, o.val.datetime, q, &n1);
	if (n1)
	    xpr_setnull(&o, CDTIMETYPE);
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** interval
*/
static int interval_sqp(s)
fgw_stacktype *s;
{
    int n1, n2, q, pc, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, &pc);
    pc--;
    if ((q=(i+pc)->val.intvalue)<0)
	q=TU_IENCODE(5, TU_DAY, TU_F5);
    else
	q=TU_IENCODE(5, TU_START(q), TU_END(q));
    o.type=CINVTYPE;
    if (!(o.val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
	return RC_NOMEM;
#ifdef HAS_DTFMT
    if (pc==2)
    {
	o.val.interval->in_qual=q;
	fgw_2string(i, i+1);
	r=incvfmtasc(sholder1, sholder2, o.val.interval);
    }
    else if (pc>2)
	return RC_WACNT;
    else
#endif
    {
	(void) xpr_toinv(i, o.val.interval, q, &n1);
	if (n1)
	    xpr_setnull(&o, CINVTYPE);
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** date
*/
static int date_sqp(s)
fgw_stacktype *s;
{
    int n1, n2, p, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, &p);
    o.type=CDATETYPE;
    switch(p)
    {
      case 1:
	o.val.intvalue=xpr_todate(i, &n1);
	if (n1)
	    xpr_setnull(&o, CDATETYPE);
	break;
      case 2:
	fgw_2string(i, i+1);
	r=rdefmtdate(&o.val.intvalue, sholder2, sholder1);
	break;
      default:
	return RC_WACNT;
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** day
*/
static int day_sqp(s)
fgw_stacktype *s;
{
    short mdy[3];
    int d, n, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    d=xpr_todate(i, &n);
    if (n)
	xpr_setnull(&o, CINTTYPE);
    else
    {
	o.type=CINTTYPE;
	r=rjulmdy(d, mdy);
	o.val.intvalue=mdy[1];
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** month
*/
static int month_sqp(s)
fgw_stacktype *s;
{
    short mdy[3];
    int d, n, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    d=xpr_todate(i, &n);
    if (n)
	xpr_setnull(&o, CINTTYPE);
    else
    {
	o.type=CINTTYPE;
	r=rjulmdy(d, mdy);
	o.val.intvalue=mdy[0];
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** year
*/
static int year_sqp(s)
fgw_stacktype *s;
{
    short mdy[3];
    int d, n, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    d=xpr_todate(i, &n);
    if (n)
	xpr_setnull(&o, CINTTYPE);
    else
    {
	o.type=CINTTYPE;
	r=rjulmdy(d, mdy);
	o.val.intvalue=mdy[2];
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** weekday
*/
static int weekday_sqp(s)
fgw_stacktype *s;
{
    int d, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    d=xpr_todate(i, &n);
    if (n)
	xpr_setnull(&o, CINTTYPE);
    else
    {
	o.type=CINTTYPE;
	o.val.intvalue=rdayofweek(d);
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** mdy
*/
static int mdy_sqp(s)
fgw_stacktype *s;
{
    short mdy[3];
    int c, d, n, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    for (c=0; c<3; c++, i++)
    {
	d=xpr_toint(i, &n);
	if (n)
	{
	    xpr_setnull(&o, CDATETYPE);
	    break;
	}
	mdy[c]=d;
    }
    o.type=CDATETYPE;
    r=rmdyjul(mdy, &o.val.intvalue);
    xpr_pushresult(s, &o);
    return r;
}

/*
** cos
*/
static int cos_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=cos(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sin
*/
static int sin_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=sin(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** tan
*/
static int tan_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=tan(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** acos
*/
static int acos_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
/* if not in [-1..1] will return nan on most systems */
	o.val.real=acos(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** asin
*/
static int asin_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else

/* if not in [-1..1] will return nan on most systems */
	o.val.real=asin(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** atan
*/
static int atan_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=atan(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** atan2
*/
static int atan2_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    fgw_2double(i, i+1);
    o.type=CDOUBLETYPE;
    if (nullind)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=atan2(fholder1, fholder2);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** substr
*/
static int substr_sqp(s)
fgw_stacktype *s;
{
    int l, n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    o.type=CSTRINGTYPE;
    c=xpr_tostring(i, &cbuf, &n);
    fgw_2int(i+1, i+2);
    if (n||nullind)
    {
	if (!(o.val.string=fgw_smalloc(0)))
	    return RC_NOMEM;
	xpr_setnull(&o, CSTRINGTYPE);
	goto end;
    }
/*
** can't have a negative length
*/
    if (iholder2<1)
	return RC_BFINV;
/*
**  if start is negative, we count from the tail
*/
    l=stleng(c);
    if (iholder1<0)
	iholder1=l+iholder1;
    else if (iholder1)
	iholder1--;
/*
** can't have a negative start
*/
    if (iholder1<0)
	return RC_BFINV;
/*
** and avoid stupid segvs
*/
    if (iholder1+iholder2>l)
	iholder2=l-iholder1;
    if (!(o.val.string=fgw_smalloc(iholder2+1)))
	return RC_NOMEM;
    if (iholder1>l)
	*o.val.string='\0';
    else
    {
	bycopy(c+iholder1, o.val.string, iholder2);
	*(o.val.string+iholder2)='\0';
    }
end:
    xpr_pushresult(s, &o);
    return 0;
}

/*
** replace
*/
static int replace_sqp(s)
fgw_stacktype *s;
{
    int pc, n, ni, idx, st, l, fl, tl, ol, il;
    exprstack_t *p;
    char *ob;
    char *sb, sbuf[STRINGCONVSIZE];
    char *fb, fbuf[STRINGCONVSIZE];
    char *tb, tbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
/*
** sort out parms:
*/
    i=xpr_arglist(s, &pc);
    if (pc<2 || pc>5)
	return RC_WACNT;
/*
** original string
*/
    sb=xpr_tostring(i, &sbuf, &n);
    if (n)
	ol=0;
    else
	ol=stleng(sb);
/*
** from string
*/
    fb=xpr_tostring(i+1, &fbuf, &ni);
    if (ni)
	fl=0;
    else
	fl=stleng(fb);
    n|=ni;
/*
** optional to string
*/
    if (pc>2)
    {
	tb=xpr_tostring(i+2, &tbuf, &ni);
	if (ni)
	    tl=0;
	else
	    tl=stleng(tb);
/*	n|=ni; */	/* we allow removal of substrings */
    }
    else
    {
	tb=(char *) &tbuf;
	*tb='\0';
	tl=0;
    }
/*
** optional start
*/
    if (pc>3)
    {
	st=xpr_toint(i+3, &ni);
	n|=ni;
	if (st<0)
	   st=ol+st;
	else if (st)
	    st--;
    }
    else
	st=0;
/*
** optional length
*/
    if (pc>4)
    {
	il=xpr_toint(i+4, &ni);
	n|=ni;
    }
    else
	il=ol;
/*
** allocate memory
*/
    o.type=CSTRINGTYPE;
    if (!(o.val.string=fgw_smalloc(ol)))
	return RC_NOMEM;
/*
** & return null if any parm null
*/
    if (n)
	xpr_setnull(&o, CSTRINGTYPE);
/*
** wrong parms
*/
    else if (il<1 || st<0)
	return RC_BFINV;
/*
** empty from string, nothing to change
*/
    else if (!*fb)
	stcopy(sb, o.val.string);
    else
    {
	l=0;
	ob=o.val.string;
	if (st)
	{
	    bycopy(sb, ob, st);
	    sb+=st;
	    ob+=st;
	    il-=st;
	}
/*
** scan input string
*/
	for (;;)
	{
/*
** search next instance of 'from' text
*/
	    if (!(idx=fgw_pos(sb, fb)) || (idx--)>il)
	    {
/*
** not there or beyond limit
*/
		stcopy(sb, ob);
		goto end;
	    }
	    if (l+il+tl-fl>ol)
/*
** output buffer doesn't fit, resize
*/
	    	if (ob=fgw_smalloc(l+il+tl-fl))
		{
		    bycopy(o.val.string, ob, l);
		    fgw_sfree(o.val.string);
		    o.val.string=ob;
		    ob+=l;
		}
		else
		    return RC_NOMEM;
/*
** copy and adjust pointers
*/
	    if (idx)
		bycopy(sb, ob, idx);
	    ob+=idx;
	    if (tl)
		bycopy(tb, ob, tl);
	    l+=tl+idx;
	    ob+=tl;
	    sb+=idx+fl;
	    il-=(idx+fl);
	}
    }
end:
    xpr_pushresult(s, &o);
    return 0;
}

/*
** common bit of lpad & rpad
*/
static int dorlpad_sqp(s, o, c, cbuf, p, pbuf, l , il, pc)
fgw_stacktype *s;
exprstack_t *o;
char **c, *cbuf, **p, *pbuf;
int *l, *il, *pc;
{
    exprstack_t *i;
    int n1, n2, n3;

    byfill(o, sizeof(exprstack_t), 0);
    i=xpr_arglist(s, pc);
    if (*pc!=2 && *pc!=3)
	return RC_WACNT;
    else
    {
	o->type=CSTRINGTYPE;
	*c=xpr_tostring(i, cbuf, &n1);
	*l=xpr_toint(i+1, &n2);
	if (*pc==3)
	    *p=xpr_tostring(i+2, pbuf, &n3);
	else
	{
	    *p=" ";
	    n3=0;
	}
	if (n2)
	   *l=1;
	if (!(o->val.string=fgw_smalloc(*l)))
	    return RC_NOMEM;
	else if (n1 || n2 || n3)
	    xpr_setnull(&o, CSTRINGTYPE);
	else if (*l<=(*il=stleng(*c)))
	{
	    bycopy(*c, o->val.string, *l);
	    *(o->val.string+*l)='\0';
	}
    }
    return 0;
}

/*
** lpad
*/
static int lpad_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;
    char *c, cbuf[STRINGCONVSIZE], *p, pbuf[STRINGCONVSIZE];
    int l, il, pc, r;

    byfill(&o, sizeof(o), 0);
    r=dorlpad_sqp(s, &o, &c, &cbuf, &p, &pbuf, &l , &il, &pc);
    if (l>il && !r)
    {
	dopadding_sqp(l-il, p, o.val.string);
	bycopy(c, o.val.string+l-il, il);
	*(o.val.string+l)='\0';
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** rpad
*/
static int rpad_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;
    char *c, cbuf[STRINGCONVSIZE], *p, pbuf[STRINGCONVSIZE];
    int l, il, pc, r;

    r=dorlpad_sqp(s, &o, &c, &cbuf, &p, &pbuf, &l , &il, &pc);
    if (l>il && !r)
    {
	bycopy(c, o.val.string, il);
	dopadding_sqp(l-il, p, o.val.string+il);
	*(o.val.string+l)='\0';
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** upper
*/
static int upper_sqp(s)
fgw_stacktype *s;
{
    int n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    if (o.val.string=fgw_smalloc(strlen(c)*2))
    {
	o.type=CSTRINGTYPE;
	if (n)
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	{
	    stcopy(c, o.val.string);
	    rupshift(o.val.string);
	}
    }
    else
	return RC_NOMEM;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** lower
*/
static int lower_sqp(s)
fgw_stacktype *s;
{
    int n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    if (o.val.string=fgw_smalloc(strlen(c)*2))
    {
	o.type=CSTRINGTYPE;
	if (n)
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	{
	    stcopy(c, o.val.string);
	    rdownshift(o.val.string);
	}
    }
    else
	return RC_NOMEM;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** initcap
*/
static int initcap_sqp(s)
fgw_stacktype *s;
{
    char *c, *ip, *op, cbuf[STRINGCONVSIZE];
    int notaletter, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    if (n)
	o.val.intvalue=0;
    else if (!(o.val.string=fgw_smalloc(stleng(c))))
	return RC_NOMEM;
    else
    {
	o.type=CSTRINGTYPE;
	ip=c;
	op=o.val.string;
	notaletter=1;
/* FIXME: not GLS aware */
	for (;;)
	    if (*ip>='a' && *ip<='z' && notaletter)
	    {
		*op++=toupper(*ip++);
		notaletter=0;
	    }
	    else
	    {
		notaletter=(*ip<'A' || (*ip>'Z' && *ip<'a') || *ip>'z');
		if (!(*op++=*ip++))
		    break;
	    }
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** scanner & parser hacks
**
** reserved words list
*/
static tokenlist_t tokenlist[]=
{
    "quit", NULL, QUIT, 0, 0, NULL,

    "for", NULL, FOR, 0, 0, NULL,
    "foreach", NULL, FOREACH, 0, 0, NULL,
    "while", NULL, WHILE, 0, 0, NULL,
    "clone", NULL, CLONE, 0, 0, NULL,
    "parent", NULL, PARENT, 0, 0, NULL,
    "if", NULL, IF, 0, 0, NULL,
    "elif", NULL, ELIF, 0, 0, NULL,
    "else", NULL, ELSE, 0, 0, NULL,
    "then", NULL, THEN, 0, 0, NULL,
    "fi", NULL, FI, 0, 0, NULL,
    "done", NULL, DONE, 0, 0, NULL,
    "continue", NULL, CONTINUE, 0, 0, NULL,
    "break", NULL, BREAK, 0, 0, NULL,
    "exit", NULL, EXIT, 0, 0, NULL,

    "display", NULL, DISPLAY, 0, 0, NULL,
    "let", NULL, LET, 0, 0, NULL,
    "dispose", NULL, DISPOSE, 0, 0, NULL,
    "invoke", NULL, INVOKE, 0, 0, NULL,

    "pipe", NULL, PIPE, 0, 0, NULL,
    "append", NULL, APPEND, 0, 0, NULL,
    "output", NULL, OUTPUT, 0, 0, NULL,
    "write", NULL, WRITE, 0, 0, NULL,
    "read", NULL, READ, 0, 0, NULL,
    "input", NULL, INPUT, 0, 0, NULL,

    "whenever", NULL, WHENEVER, 0, 0, NULL,
    "load", NULL, LOAD, 0, 0, NULL,
    "unload", NULL, UNLOAD, 0, 0, NULL,
    "select", NULL, SELECT, 0, 0, NULL,
    "insert", NULL, INSERT, 0, 0, NULL,
    "delete", NULL, DELETE, 0, 0, NULL,
    "update", NULL, UPDATE, 0, 0, NULL,
    "execute", NULL, EXECUTE, 0, 0, NULL,
    "call", NULL, CALL, 0, 0, NULL,
    "create", NULL, CREATE, 0, 0, NULL,
    "end", NULL, END, 0, 0, NULL,
    "prepare", NULL, PREPARE, 0, 0, NULL,
    "free", NULL, FREE, 0, 0, NULL,

    "connect", NULL, CONNECT, 0, 0, NULL,
    "disconnect", NULL, DISCONNECT, 0, 0, NULL,
    "set", NULL, SET, 0, 0, NULL,
    "connection", NULL, CONNECTION, 0, 0, NULL,

    "begin", NULL, BEGIN, 0, 0, NULL,
    "immediate", NULL, IMMEDIATE, 0, 0, NULL,
    "compound", NULL, COMPOUND, 0, 0, NULL,

    "error", NULL, ERROR, 0, 0, NULL,
    "log", NULL, LOG, 0, 0, NULL,
    "stop", NULL, STOP, 0, 0, NULL,
    "procedure", NULL, PROCEDURE, 0, 0, NULL,
    "function", NULL, FUNCTION, 0, 0, NULL,
    "cursor", NULL, CURSOR, 0, 0, NULL,
    "with", NULL, WITH, 0, 0, NULL,
    "hold", NULL, HOLD, 0, 0, NULL,
    "as", NULL, AS, 0, 0, NULL,
    "source", NULL, SOURCE, 0, 0, NULL,
    "default", NULL, DEFAULT, 0, 0, NULL,

    "plain", NULL, PLAIN, 0, 0, NULL,
    "html", NULL, HTML, 0, 0, NULL,
    "width", NULL, WIDTH, 0, 0, NULL,

    "returning", NULL, RETURNING, 0, 0, NULL,

    "in", NULL, IN, 0, 0, NULL,
    "aggregate", NULL, AGGREGATE, 0, 0, NULL,
    "into", NULL, INTO, 0, 0, NULL,
    "using", NULL, USING, 0, 0, NULL,
    "format", NULL, FORMAT, 0, 0, NULL,
    "brief", NULL, BRIEF, 0, 0, NULL,
    "vertical", NULL, VERTICAL, 0, 0, NULL,
    "full", NULL, FULL, 0, 0, NULL,
    "delimited", NULL, DELIMITED, 0, 0, NULL,
    "binary", NULL, BINARY, 0, 0, NULL,
    "headers", NULL, HEADERS, 0, 0, NULL,
    "pattern", NULL, PATTERN, 0, 0, NULL,
    "from", NULL, FROM, 0, 0, NULL,
    "to", NULL, TO, 0, 0, NULL,
    "by", NULL, BY, 0, 0, NULL,
    "delimiter", NULL, DELIMITER, 0, 0, NULL,

    "temp", NULL, TEMP, 0, 0, NULL,
    "scratch", NULL, SCRATCH, 0, 0, NULL,
    "external", NULL, EXTERNAL, 0, 0, NULL,

    "integer", NULL, TYPEINT, 0, 0, NULL,
    "int", NULL, TYPEINT, 0, 0, NULL,
    "float", NULL, TYPEFLOAT, 0, 0, NULL,
    "decimal", NULL, TYPEDEC, 0, 0, NULL,
    "dec", NULL, TYPEDEC, 0, 0, NULL,
    "money", NULL, TYPEMONEY, 0, 0, NULL,
    "string", NULL, TYPESTRING, 0, 0, NULL,
    "byte", NULL, TYPEBYTE, 0, 0, NULL,

    "and", NULL, AND, 0, 0, NULL,
    "or", NULL, OR, 0, 0, NULL,
    "not", NULL, NOT, 0, 0, NULL,
    "is", NULL, IS, 0, 0, NULL,
    "case", NULL, CASE, 0, 0, NULL,
    "when", NULL, WHEN, 0, 0, NULL,
    "then", NULL, THEN, 0, 0, NULL,
    "null", NULL, NULLVALUE, 0, 0, NULL,
    "between", NULL, BETWEEN, 0, 0, NULL,
    "matches", NULL, MATCHES, 0, 0, NULL,
    "like", NULL, LIKE, 0, 0, NULL,
    "escape", NULL, ESCAPE, 0, 0, NULL,
    "units", NULL, UNITS, 0, 0, NULL,
    "hour", NULL, HOUR, 0, 0, NULL,
    "minute", NULL, MINUTE, 0, 0, NULL,
    "second", NULL, SECOND, 0, 0, NULL,
    "fraction", NULL, FRACTION, 0, 0, NULL,

    "column", NULL, COLUMN, 0, 0, NULL,

    "ascii", ascii_sqp, FNCT, 0, 1, NULL,
    "clipped", clipped_sqp, PFIXFNCT, 0, 1, NULL,
    "spaces", spaces_sqp, PFIXFNCT, 0, 1, NULL,
    "picture", NULL, PICTURE, 0, 0, NULL,

    "sleep", sleep_sqp, FNCT, 0, 1, NULL,
    "exec", exec_sqp, FNCT, 0, 1, NULL,
    "fork", fork_sqp, FNCT, 0, 0, NULL,
/*    "wait", wait_sqp, FNCT, 0, 0, NULL, */
    "wait", NULL, WAIT, 0, 0, NULL,
    "waitpid", waitpid_sqp, FNCT, 0, 1, NULL,
    "fopen", fopen_sqp, FNCT, 0, 2, NULL,
    "popen", popen_sqp, FNCT, 0, 2, NULL,
    "sclose", sclose_sqp, FNCT, 0, 1, NULL,
    "getenv", getenv_sqp, FNCT, 0, 1, NULL,

    "index", index_sqp, FNCT, 0, 2, NULL,
    "pad", pad_sqp, FNCT, 0, 2, NULL,
    "random", random_sqp, FNCT, 0, -1, NULL,

    "current", current_sqp, FNDN, 0, 0, NULL,
    "today", today_sqp, FNCT, 0, 0, NULL,
    "user", NULL, USER, 0, 0, NULL,		/* damn connect statement */
/*    "user", user_sqp, FCNT, 0, 0, NULL, */

/* dbservername */
/* sitename */

    "decode", decode_sqp, FNCT, 0, -1, NULL,
    "nvl", nvl_sqp, FNCT, 0, 2, NULL,

    "abs", abs_sqp, FNCT, 0, 1, NULL,
    "mod", mod_sqp, FNCT, 0, 2, NULL,
    "pow", pow_sqp, FNCT, 0, 2, NULL,
    "root", root_sqp, FNCT, 0, 2, NULL,
    "round", round_sqp, FNCT, 0, -1, NULL,
    "sqrt", sqrt_sqp, FNCT, 0, 1, NULL,
    "trunc", trunc_sqp, FNCT, 0, -1, NULL,

    "dbinfo", dbinfo_sqp, FNCT, 0, 1, NULL,
    "sqlcode", sqlcode_sqp, FNCT, 0, 0, NULL,
    "sqlerrd1", sqlerrd1_sqp, FNCT, 0, 0, NULL,
    "sqlerrd2", sqlerrd2_sqp, FNCT, 0, 0, NULL,
    "errno", errno_sqp, FNCT, 0, 0, NULL,

    "exp", exp_sqp, FNCT, 0, 1, NULL,
    "log10", log10_sqp, FNCT, 0, 1, NULL,
    "logn", logn_sqp, FNCT, 0, 1, NULL,
    "hex", hex_sqp, FNCT, 0, 1, NULL,

    "char_length", charlength_sqp, FNCT, 0, 1, NULL,
    "character_length", charlength_sqp, FNCT, 0, 1, NULL,
    "length", length_sqp, FNCT, 0, 1, NULL,
/* octet_length e */

#ifdef HAS_DTFMT
    "datetime", datetime_sqp, FNDP, TYPEDTIME, -1, NULL,
    "interval", interval_sqp, FNDP, TYPEINTVL, -1, NULL,
#else
    "datetime", datetime_sqp, FNDP, TYPEDTIME, 1, NULL,
    "interval", interval_sqp, FNDP, TYPEINTVL, 1, NULL,
#endif
    "date", date_sqp, FNCT, TYPEDATE, -1, NULL,
    "day", day_sqp, FNCT, DAY, 1, NULL,
    "month", month_sqp, FNCT, MONTH, 1, NULL,
    "year", year_sqp, FNCT, YEAR, 1, NULL,
    "weekday", weekday_sqp, FNCT, 0, 1, NULL,
    "mdy", mdy_sqp, FNCT, 0, 3, NULL,
/* extend e / f to l */
/* to_char e /fmt */
/* to_date e /fmt */

    "cos", cos_sqp, FNCT, 0, 1, NULL,
    "sin", sin_sqp, FNCT, 0, 1, NULL,
    "tan", tan_sqp, FNCT, 0, 1, NULL,
    "acos", acos_sqp, FNCT, 0, 1, NULL,
    "asin", asin_sqp, FNCT, 0, 1, NULL,
    "atan", atan_sqp, FNCT, 0, 1, NULL,
    "atan2", atan2_sqp, FNCT, 0, 2, NULL,

/* trim leading/trailing/both e from e */
/* substring e from start for length */
    "substr", substr_sqp, FNCT, 0, 3, NULL,
    "replace", replace_sqp, FNCT, 0, -1, NULL,
    "lpad", lpad_sqp, FNCT, 0, -1, NULL,
    "rpad", rpad_sqp, FNCT, 0, -1, NULL,

    "lower", lower_sqp, FNCT, 0, 1, NULL,
    "upper", upper_sqp, FNCT, 0, 1, NULL,
    "initcap", initcap_sqp, FNCT, 0, 1, NULL
};

/*
** error handler
*/
static void yyerror(s)
char *s;
{
    int i;

/*
** set error if not alread set
*/
    if (!status)
	status=RC_PSNTX;
/*
** free resources
*/
    for (i=0; i<STMTSTACKSZ; i++)
	if (stmtstack[i].stmt)
	{
	    if (stmtstack[i].stmt->st_entry.signature & SS_INTERNAL)
		sql_closestatement(stmtstack[i].stmt);
	    else
		sql_freestatement(stmtstack[i].stmt);
	    stmtstack[i].stmt=NULL;
	}
}

/*
** scanner
*/
static int scanner_sql()
{
    char c;
    int r;
    tokenlist_t *t;

/* if we ever want to revert to true datetime/interval constant syntax,
   here's the place to

    if (pstate->parseroptions & DTHACK)
    {
	pstate->parseroptions&=~DTHACK;
	while (c=*pstate->ibufp++!=')')
...etc
    }
    else
*/
    while (c=*pstate->ibufp++)
    {
/*
** skip spaces, tabs & newlines
*/
	if (c==' ' || c=='\t' || c=='\n')
	    continue;
	pstate->tokstart=pstate->ibufp-1;
/*
** looks like an hex number
*/
	if (c=='0' && (*pstate->ibufp=='x' ||
		       *pstate->ibufp=='X'))
	{
	    yylval.stack.type=CINTTYPE;
	    yylval.stack.val.intvalue=strtol(pstate->tokstart,
					     &(pstate->ibufp), 16);
	    return CNST;
	}
/*
** integer or float
*/
	else if (c>='0' && c<='9')
	{
	    yylval.stack.val.intvalue=strtol(pstate->tokstart,
					     &(pstate->ibufp), 10);
	    if (*pstate->ibufp=='.')
	    {
		yylval.stack.type=CDOUBLETYPE;
		yylval.stack.val.real=yylval.stack.val.intvalue+
					strtod(pstate->ibufp,
					       &(pstate->ibufp));
	    }
	    else
		yylval.stack.type=CINTTYPE;
	    return CNST;
	}
/*
** variable, function or keyword
*/
	else if ((c>='A' && c<='Z') || (c>='a' &&c<='z'))
	{
	    if (!(yylval.var=fgw_getvar(&(pstate->lexhead), pstate->tokstart,
					&(pstate->ibufp))))
/*
** no memory, so stop scanning & parsing, issue an error
*/
	    {
		status=RC_NOMEM;
		return 0;
	    }
	    t=&tokenlist[fgw_hash(yylval.var, NUMTOKENS)];
	    while (t)
	    {
		if (stcmpr(t->name, yylval.var))
		    t=t->next;
		else
		{
		    fgw_tssfree(&pstate->lexhead, yylval.var);
		    if (t->alttype && (pstate->parseroptions & FUNCHACK))
		    {
			yylval.tstart=pstate->tokstart;
			return t->alttype;
		    }
		    else if (t->func)
		    {
			yylval.fntok=t;
			return t->type;
		    }
		    else
		    {
			yylval.tstart=pstate->tokstart;
			return t->type;
		    }
		}
	    }
	    return VAR;
	}
/*
** delimited identifiers
*/
	else if (c=='\"' && delimident)
	{
	    if (yylval.var=fgw_getstring(&(pstate->lexhead), pstate->tokstart,
					 &(pstate->ibufp)))
		return VAR;
	    else
		return 0;
	}
/*
** strings
*/
	else if (c=='\'' || c=='\"')
	{
	    yylval.stack.type=CSTRINGTYPE;
	    if (yylval.stack.val.string=fgw_getstring(&(pstate->lexhead),
						      pstate->tokstart,
						      &(pstate->ibufp)))
		return CNST;
	    else
		return 0;
	}
/*
** operators
*/
	else if (c=='<' && *pstate->ibufp=='>')
	{
	    pstate->ibufp++;
	    return NEQ;
	}
	else if ((r=GEQ, c=='>') || (r=LEQ, c=='<') ||
		 (r=EQ, c=='=') || (r=NEQ, c=='!'))
	{
	    if (*pstate->ibufp=='=')
	    {
		pstate->ibufp++;
	    	return r;
	    }
	}
	else if (c=='|' && *pstate->ibufp=='|')
	{
	    pstate->ibufp++;
	    return DPIPE;
	}
	else if (c==':' && *pstate->ibufp==':')
	{
	    pstate->ibufp++;
	    return CAST;
	}
/*
** comments
*/
	else if (c=='{')
	{
	    while (*pstate->ibufp && *pstate->ibufp!='}')
		pstate->ibufp++;
	    if (!*pstate->ibufp)
	    {
		status=RC_BADCMT;
		return 0;
	    }
	    else
		pstate->ibufp++;
	    continue;
	}
	else if (c=='-' && *pstate->ibufp=='-')
	{
	    pstate->ibufp++;
	    while (*pstate->ibufp && *pstate->ibufp!='\n')
		pstate->ibufp++;
	    if (!*pstate->ibufp)
	    {
		status=RC_BADCMT;
		return 0;
	    }
	    else
		pstate->ibufp++;
	    continue;
	}
/*
** everything else
*/
	return c;
    }
    pstate->tokstart=pstate->ibufp-1;
    return 0;
}

/*
** parser hacks
*/
static int yylex()
{
    static YYSTYPE svlval;
    YYSTYPE swlval;
    int t;

    if (pstate->prevtoken>=0)
    {
	t=pstate->prevtoken;
	pstate->prevtoken=-1;
	yylval=svlval;
	return t;
    }
    else if (pstate->parseroptions & EXPRHACK)
    {
	pstate->parseroptions&=~EXPRHACK;
	if (pstate->parseroptions & EXPRONLY)
	    return XPRTOK;
	else if (pstate->parseroptions & VARONLY)
	    return VARTOK;
	else
	    return VASTOK;
    }
    else if (pstate->parseroptions & (DMLHACK | SELECTHACK | SQLHACK))
    {
	for(;;)
	{
	    t=scanner_sql();
	    switch (t)
	    {
/*
** we could actually postpone cleaning up those to when lexhead is dropped
** we do it here to avoid allocating needlessly memory
** FIXME: we could get scanner_sql to avoid allocating memory in the first place
*/
	      case VAR:
/*
** we try to capture the VALUES clause of an INSERT statement for the benefit
** of the redirection clause
*/
		if ((pstate->parseroptions & VALUESHACK) &&
		    !strcmp(yylval.var, "values"))
		    pstate->parseroptions&=~VALUESHACK;
		fgw_tssfree(&pstate->lexhead, yylval.var);
		break;
	      case CNST:
		if (yylval.stack.type==CSTRINGTYPE)
		    fgw_tssfree(&pstate->lexhead, yylval.stack.val.string);
		break;
	      case '?':
		pstate->phcount++;
		break;
	      case INTO:
		if (!(pstate->parseroptions & SELECTHACK))
		    break;
		swlval=yylval;
		t=scanner_sql();
		if (t==VAR)
		{
		    pstate->parseroptions&=~(DMLHACK | SELECTHACK);
		    pstate->prevtoken=t;
		    svlval=yylval;
		    yylval=swlval;
		    return INTO;
		}
		if (t==CNST && yylval.stack.type==CSTRINGTYPE)
		    fgw_tssfree(&pstate->lexhead, yylval.stack.val.string);
		break;
	      case INSERT:
	      case EXECUTE:
	      case CALL:
		if (!(pstate->parseroptions & SELECTHACK))
		    break;
		pstate->parseroptions=(pstate->parseroptions | STMTHACK) &
			~SELECTHACK;
		goto redirhack;
	      case AGGREGATE:
	      case FORMAT:
		if (!(pstate->parseroptions & SELECTHACK))
		    break;
	      case USING:
		pstate->parseroptions&=~(DMLHACK | SELECTHACK);
		return t;
	      case 0:
		if (pstate->parseroptions & LASTHACK)
		{
		    pstate->prevtoken=t;
		    t=LASTOK;
		}
	      case CONNECTION:
		pstate->parseroptions&=~(DMLHACK | SELECTHACK | SQLHACK);
		return t;
	    }
	}
    }
    t=scanner_sql();
redirhack:
    if (pstate->parseroptions & (STMTHACK | FOREACHHACK))
    {
	swlval=yylval;
	switch (t)
	{
/*
** differentiate between EXECUTE FUNCTION/PROCEDURE & EXECUTE
*/
	  case EXECUTE:
	    pstate->prevtoken=scanner_sql();
	    if (pstate->prevtoken==FUNCTION || pstate->prevtoken==PROCEDURE)
	    {
		pstate->prevtoken=SQLTOK;
		pstate->parseroptions|=SELECTHACK;
	    }
	    else
		svlval=yylval;
	    pstate->parseroptions&=~(STMTHACK|FOREACHHACK);
	    break;
	}
	yylval=swlval;
    }
    if (pstate->parseroptions & STMTHACK)
    {
	swlval=yylval;
	switch (t)
	{
	  case VAR:
	    t=SQLTOK;
	    break;
/*
** avoid one R/R conflict between create proc and create something else
** VAR or CNST removed from tss at stmt end
*/
	  case CREATE:
	    pstate->prevtoken=scanner_sql();
	    if (pstate->prevtoken!=FUNCTION && pstate->prevtoken!=PROCEDURE)
	    {
		t=SQLTOK;
		pstate->prevtoken=-1;
	    }
	    break;
/*
** same for set connection & set something else
*/
	  case SET:
	    pstate->prevtoken=scanner_sql();
	    if (pstate->prevtoken!=CONNECTION)
	    {
		t=SQLTOK;
		pstate->prevtoken=-1;
	    }
	    break;
/*
** same for begin immediate/compound & begin work
*/
	  case BEGIN:
	    pstate->prevtoken=scanner_sql();
	    if (pstate->prevtoken!=IMMEDIATE && pstate->prevtoken!=COMPOUND)
	    {
		t=SQLTOK;
		pstate->prevtoken=-1;
	    }
	    break;
/*
** avoid shift reduce conflicts for END IMMEDIATE & COMPOUND vs
** END PROCEDURE & FUNCTION vs END IF & FOR & FOREACH & WHILE (keeps grammar
** simpler)
*/
	  case END:
	    switch (pstate->prevtoken=scanner_sql())
	    {
	      case IMMEDIATE:
	      case COMPOUND:
		t=S_END;
		break;
	      case IF:
	      case FOR:
	      case FOREACH:
	      case WHILE:
	      case CLONE:
	      case WAIT:
		t=C_END;
		break;
	    }
	    break;
	}
	yylval=swlval;
	pstate->parseroptions&=~STMTHACK;
    }
    switch (t)
    {
      case INSERT:
	pstate->parseroptions|=VALUESHACK;
      case DELETE:
      case UPDATE:
	pstate->parseroptions|=DMLHACK;
	break;
      case SELECT:
	pstate->parseroptions|=SELECTHACK;
	break;
      case SQLTOK:
	pstate->parseroptions|=SQLHACK;
	break;
      case FOREACH:
	pstate->parseroptions|=FOREACHHACK;
	break;
      case PREPARE:
	pstate->parseroptions|=PREPAREHACK;
	break;
      case FROM:
	if (pstate->parseroptions & PREPAREHACK)
	    pstate->parseroptions|=STMTHACK;
	pstate->parseroptions&=~PREPAREHACK;
	break;
      case 0:
	if (pstate->parseroptions & LASTHACK)
	{
	    pstate->prevtoken=t;
	    t=LASTOK;
	}
    }
    return t;
}

/*
** initiliazes module
*/
static void init_sqp()
{
    tokenlist_t src[NUMTOKENS], temp[NUMTOKENS], *t;
    int i, b, f;
    char *c;
    long h;

    if (delimident>=0)
	return;
    delimident=(getenv("DELIMIDENT")!=NULL);
    srand48(time(NULL));
/*
** initialize token lists
*/
    for (i=0; i<NUMTOKENS; i++)
	src[i]=tokenlist[i];
    byfill(&tokenlist, sizeof(tokenlist), 0);
    byfill(&temp, sizeof(temp), 0);
    b=0;
    for (i=0; i<NUMTOKENS; i++)
    {
/*
** hash name, determine bucket
*/
	h=fgw_hash(src[i].name, NUMTOKENS);
/*
** oops, bucket already in use
*/
	if (tokenlist[h].name)
	{
	    temp[b]=src[i];
	    temp[b++].next=&tokenlist[h];
	}
	else
	    tokenlist[h]=src[i];
    }
/*
** insert remaining tokens
*/
   f=0;
   for (i=0; i<b; i++)
   {
/*
** scan bucket chain
*/
	t=temp[i].next;
	while (t->next)
	    t=t->next;
/*
** find next free entry
*/
	while (tokenlist[f].name)
	    f++;
	tokenlist[f]=temp[i];
	tokenlist[f].next=NULL;
	t->next=&tokenlist[f];
    }
}

/*
** scans input buffer for variable name
*/
char *fgw_getvar(hd, s, n, t)
fgw_tsstype **hd;
char *s, **n;
tokenlist_t **t;
{
    char *v, *c;

    *n=s+1;
    while ((**n>='a' && **n<='z') ||
	   (**n>='A' && **n<='Z') ||
	   (**n>='0' && **n<='9') ||
	   (**n=='_'))
	(*n)++;
    if (v=(char *) fgw_tssmalloc(hd, (int) ((*n)-s)))
    {
	c=v;
	while (s<*n)
	   *c++=tolower(*s++);
	*c='\0';
    }
    return v;
}

/*
** scans input buffer for string
*/
char *fgw_getstring(h, s, n)
fgw_tsstype **h;
char *s, **n;
{
    char d, *sbuf=NULL;
    int sz=0, newsz;

    d=*s++;
    *n=s;
    for(;;)
    {
/*
** scan till end of quote
*/
	while ((**n) && (**n!=d))
	    (*n)++;
/*
** none found, bail out
*/
	if (!(**n))
	{
	    status=RC_BADQT;
	    goto bad_exit;
	}
/*
** allocate new memory
*/
	newsz=(int) ((*n)-s);
	if (!(sbuf=(char *) fgw_tssrealloc(h, sbuf, sz+newsz)))
	{
	    status=RC_NOMEM;
	    goto bad_exit;
	}
/*
** copy string & adjust sizes
*/
	if (newsz)
	    bycopy(s, sbuf+sz, newsz);
	sz+=newsz;
	*(sbuf+sz)='\0';
/*
** single quote: we're thru
*/
	if (*++(*n)!=d)
	    return sbuf;
/*
** if it was two quotes instead, will have to start again
*/
	else
	    s=(*n)++;
    }
bad_exit:
    if (sbuf)
	fgw_tssfree(h, sbuf);
    return NULL;
}

/*
** expression related stuff
**
** determines overall expression type
*/
static int fgw_exprtype(t1, t2)
int t1, t2;
{
    if (t1==CDTIMETYPE || t2==CDTIMETYPE)
	return CDTIMETYPE;
    if (t1==CDATETYPE || t2==CDATETYPE)
	return CDATETYPE;
    if (t1==CINVTYPE || t2==CINVTYPE)
	return CINVTYPE;
    if (t1==CMONEYTYPE || t2==CMONEYTYPE)
	return CMONEYTYPE;
    if (t1==CDECIMALTYPE || t2==CDECIMALTYPE)
	return CDECIMALTYPE;
    if (t1==CDOUBLETYPE || t2==CDOUBLETYPE)
	return CDOUBLETYPE;
    if (t1==CINTTYPE || t2==CINTTYPE)
	return CINTTYPE;
    return CSTRINGTYPE;
}

/*
** determines overall expression type for arithmetic operators
*/
static int fgw_optype(s1, s2, sl, sr)
exprstack_t *s1, *s2, **sl, **sr;
{
    int t;

    if ((t=fgw_exprtype(s1->type, s2->type))==s1->type)
    {
	*sl=s1;
	*sr=s2;
    }
    else
    {
	*sl=s2;
	*sr=s1;
    }
    return t;
}

/*
** compares r1 & r2 converting to type t first
*/
static int fgw_compare(t, r1, r2)
int t;
exprstack_t *r1, *r2;
{
    int r, q;
    dtime_t dt1, dt2, dt3, dt4, *dp1, *dp2;
    intrvl_t in1, in2, in3, in4, *ip1, *ip2;
    dec_t *decp1, *decp2, dec1, dec2;
    int d1, d2;
    int n1, n2;

    switch (t)
    {
      case CDATETYPE:
	d1=xpr_todate(r1, &n1);
	d2=xpr_todate(r2, &n2);
	if (nullind=n1||n2)
	    r=0;
	else
	    r=(d1-d2);
	break;
      case CINTTYPE:
	fgw_2int(r1, r2);
	r=(iholder1-iholder2);
	break;
      case CDECIMALTYPE:
      case CMONEYTYPE:
	decp1=xpr_todecimal(r1, &dec1);
	decp2=xpr_todecimal(r2, &dec2);
	if (nullind=n1||n2)
	    r=0;
	else
	    r=deccmp(decp1, decp2);
	break;
      case CDOUBLETYPE:
	fgw_2double(r1, r2);
	r=(fholder1>fholder2? 1: (fholder1<fholder2? -1: 0));
	break;
      case CSTRINGTYPE:
	fgw_2string(r1, r2);
	r=stcmpr(sholder1, sholder2);
	break;
      case CDTIMETYPE:
	dp1=xpr_todtime(r1, &dt1, -1, &n1);
	dp2=xpr_todtime(r2, &dt2, -1, &n2);
	if (nullind=n1||n2)
	    r=0;
	else
	{
	    q=fgw_qualifier(dp1->dt_qual, dp2->dt_qual, 0);
	    dt3.dt_qual=q;
	    status=dtextend(dp1, &dt3);
	    dt4.dt_qual=q;
	    status=dtextend(dp2, &dt4);
	    r=deccmp(&dt3.dt_dec, &dt4.dt_dec);
	}
	break;
      case CINVTYPE:
	ip1=xpr_toinv(r1, &in1, -1, &n1);
	ip2=xpr_toinv(r2, &in2, -1, &n2);
	if (nullind=n1||n2)
	    r=0;
	else
	{
	    q=fgw_qualifier(ip1->in_qual, ip2->in_qual, 1);
/*
** check correct qualifier range
*/
	    if (TU_START(q)<TU_DAY && TU_END(q)>=TU_DAY)
		return RC_IDTIV;
	    else
	    {
		in3.in_qual=q;
		(void) invextend(ip1, &in3);
		in4.in_qual=q;
		(void) invextend(ip2, &in4);
		r=deccmp(&in3.in_dec, &in4.in_dec);
	    }
	}
    }
    return r;
}

/*
** converts stack entries to ints
*/
static void fgw_2int(r1, r2)
exprstack_t *r1, *r2;
{
    int n1, n2;

    iholder1=xpr_toint(r1, &n1);
    iholder2=xpr_toint(r2, &n2);
    nullind=n1||n2;
}

static dec_t decbuf1, decbuf2;

/*
** converts stack entries to decimals
*/
static int fgw_2decimal(r1, r2, rr)
exprstack_t *r1, *r2, *rr;
{
    int n1, n2;

    if (!(rr->val.decimal=(dec_t *) fgw_smalloc(sizeof(dec_t))))
    {
	status=RC_NOMEM;
	return 0;
    }
    dholder1=xpr_todecimal(r1, &decbuf1, &n1);
    dholder2=xpr_todecimal(r2, &decbuf2, &n2);
    if (nullind=n1||n2)
    {
	xpr_setnull(rr, CDECIMALTYPE);
	return 0;
    }
    return 1;
}

/*
** converts stack entries to floats
*/
static void fgw_2double(r1, r2)
exprstack_t *r1, *r2;
{
    int n1, n2;

    fholder1=xpr_todouble(r1, &n1);
    fholder2=xpr_todouble(r2, &n2);
    nullind=n1||n2;
}

static char sbuf1[STRINGCONVSIZE], sbuf2[STRINGCONVSIZE];
/*
** converts stack entries to strings
*/
static void fgw_2string(r1, r2)
exprstack_t *r1, *r2;
{
    int n1, n2;

    sholder1=xpr_tostring(r1, &sbuf1, &n1);
    sholder2=xpr_tostring(r2, &sbuf2, &n2);
    nullind=n1||n2;
}

/*
**  determines largest qualifier for 2 intervals or datetimes
*/
static int fgw_qualifier(q1, q2, i)
int q1, q2, i;
{
    int s1, s2, s, l1, l2, e;

    e=TU_END(q1);
    if (e<TU_END(q2))
	e=TU_END(q2);
    s1=TU_START(q1);
    s2=TU_START(q2);
    if (s1>s2)
	s=s2;
    else
	s=s1;
/*
**  for intervals we need to work out the length as well
*/
    if (i)
    {
	l1=TU_FLEN(q1);
	l2=TU_FLEN(q2);
	if (s1==s2 && l2>l1)
	    l1=l2;
	return TU_IENCODE(l1+1, s, e);
    }
    else
	return TU_DTENCODE(s, e);
}

#ifdef NEED_DTINVS
/*
**  need our homegrown invextend
*/
static int invextend(ii, oi)
intrvl_t *ii, *oi;
{
    int q;

    q=oi->in_qual;
/* FIXME: using 4gl internals */
    pushinv(ii);
    popinv(oi, q);
    return status;
}

/*
**  need our homegrown dtaddinv
*/
static int dtaddinv(id, ii, od)
dtime_t *id;
intrvl_t *ii;
dtime_t *od;
{
    int q;

    q=id->dt_qual;
/* FIXME: using 4gl internals */
    pushdtime(id);
    pushinv(ii);
    _doadd();
    popdtime(od, q);
    return status;
}

/*
**  need our homegrown dtsub
*/
static int dtsub(id, id2, oi)
dtime_t *id, *id2;
intrvl_t *oi;
{
    int q;

    q=oi->in_qual;
/* FIXME: using 4gl internals */
    pushdtime(id);
    pushdtime(id2);
    _dosub();
    popinv(oi, q);
    return status;
}

/*
**  need our homegrown dtsubinv
*/
static int dtsubinv(id, ii, od)
dtime_t *id;
intrvl_t *ii;
dtime_t *od;
{
    int q;

    q=id->dt_qual;
/* FIXME: using 4gl internals */
    pushdtime(id);
    pushinv(ii);
    _dosub();
    popdtime(od, q);
    return status;
}

/*
**  need our homegrown invmuldbl
*/
static int invmuldbl(ii, f, oi)
intrvl_t *ii;
double f;
intrvl_t *oi;
{
    int q;

    q=ii->in_qual;
/* FIXME: using 4gl internals */
    pushinv(ii);
    pushdub(&f);
    _domult();
    popinv(oi, q);
    return status;
}

/*
**  need our homegrown invdivdbl
*/
static int invdivdbl(ii, f, oi)
intrvl_t *ii;
double f;
intrvl_t *oi;
{
    int q;

    q=ii->in_qual;
/* FIXME: using 4gl internals */
    pushinv(ii);
    pushdub(&f);
    _dodiv();
    popinv(oi, q);
    return status;
}

/*
**  need our homegrown invdivinv
*/
static int invdivinv(ii, ii2, of)
intrvl_t *ii, *ii2;
double *of;
{
/* FIXME: using 4gl internals */
/* FIXME: apparently always yields null with 4.x */
    pushinv(ii);
    pushinv(ii2);
    _dodiv();
    popdub(of);
    return status;
}
#endif

/*
**  need our homegrown inadd
*/
static int inadd(ii, ii2, oi)
intrvl_t *ii, *ii2;
intrvl_t *oi;
{
#ifdef I4GLVER
    int q;

    q=oi->in_qual;
    pushinv(ii);
    pushinv(ii2);
    _doadd();
    popinv(oi, q);
#else
    dtime_t d1, d2, d3;

    d2.dt_qual=TU_DTENCODE(TU_YEAR, TU_YEAR);
    (void) dtcvasc("0", &d2);
    d1.dt_qual=TU_DTENCODE(TU_YEAR, TU_END(oi->in_qual));
    (void) dtextend(&d2, &d1);
    status=dtaddinv(&d1, ii, &d2);
    status=dtaddinv(&d2, ii2, &d3);
    status=dtsub(&d3, &d1, oi);
#endif
    return status;
}

/*
**  need our homegrown insub
*/
static int insub(ii, ii2, oi)
intrvl_t *ii, *ii2;
intrvl_t *oi;
{
#ifdef I4GLVER
    int q;

    q=oi->in_qual;
    pushinv(ii);
    pushinv(ii2);
    _dosub();
    popinv(oi, q);
#else
    dtime_t d1, d2, d3;

    d2.dt_qual=TU_DTENCODE(TU_YEAR, TU_YEAR);
    (void) dtcvasc("0", &d2);
    d1.dt_qual=TU_DTENCODE(TU_YEAR, TU_END(oi->in_qual));
    (void) dtextend(&d2, &d1);
    status=dtaddinv(&d1, ii, &d2);
    status=dtsubinv(&d2, ii2, &d3);
    status=dtsub(&d3, &d1, oi);
#endif
    return status;
}

/*
** does datetime interval addition
*/
static void dtaddinv_sqp(r1, r2, rs)
exprstack_t *r1, *r2, *rs;
{
    int n1, n2;
    dtime_t *dp1, dt1, dte;
    intrvl_t *ip1, in1;

    dp1=xpr_todtime(r1, &dt1, -1, &n1);
    ip1=xpr_toinv(r2, &in1, -1, &n2);
/*
**  need to extend the resulting datetime
*/
    dte.dt_qual=fgw_qualifier(dp1->dt_qual, ip1->in_qual, 0);
    status=dtextend(dp1, &dte);
    if (!(rs->val.datetime=(dtime_t *)
	fgw_smalloc(sizeof(dtime_t))))
	status=RC_NOMEM;
    else
    {
	rs->type=CDTIMETYPE;
	if (n1||n2)
	    xpr_setnull(rs, CDTIMETYPE);
	else
	    status=dtaddinv(&dte, ip1, rs->val.datetime);
    }
}

/*
** does datetime interval subtraction
*/
static void dtsubinv_sqp(r1, r2, rs)
exprstack_t *r1, *r2, *rs;
{
    int n1, n2;
    dtime_t *dp1, dt1, dte;
    intrvl_t *ip1, in1;

    dp1=xpr_todtime(r1, &dt1, -1, &n1);
    ip1=xpr_toinv(r2, &in1, -1, &n2);
/*
**  need to extend the resulting datetime
*/
    dte.dt_qual=fgw_qualifier(dp1->dt_qual, ip1->in_qual, 0);
    status=dtextend(dp1, &dte);
    if (!(rs->val.datetime=(dtime_t *)
	fgw_smalloc(sizeof(dtime_t))))
	status=RC_NOMEM;
    else
    {
	rs->type=CDTIMETYPE;
	if (n1||n2)
	    xpr_setnull(rs, CDTIMETYPE);
	else
	    status=dtsubinv(&dte, ip1, rs->val.datetime);
    }
}

/*
** does datetime datetime subtraction
*/
static void dtsub_sqp(r1, r2, rs)
exprstack_t *r1, *r2, *rs;
{
    int n1, n2;
    dtime_t *dp1, *dp2, dt1, dt2;

    dp1=xpr_todtime(r1, &dt1, -1, &n1);
    dp2=xpr_todtime(r2, &dt2, -1, &n2);
    if (!(rs->val.interval=(intrvl_t *)
	fgw_smalloc(sizeof(intrvl_t))))
	status=RC_NOMEM;
    else
    {
	rs->type=CINVTYPE;
/*
**  need to initialize the resulting interval qualifier
**  FIXME: as there's no way in the syntax to specify the class, we will use
**  day to ...
*/
	rs->val.interval->in_qual=fgw_qualifier(dp1->dt_qual, dp2->dt_qual, 0);
	if (TU_START(rs->val.interval->in_qual)<TU_DAY)
	    rs->val.interval->in_qual=TU_IENCODE(5, TU_DAY,
					TU_END(rs->val.interval->in_qual));
	if (n1||n2)
	    xpr_setnull(rs, CINVTYPE);
	else
	    status=dtsub(dp1, dp2, rs->val.interval);
    }
}

/*
**  prepares for interval addition/subtraction
*/
static int inaddsub_sqp(i1, i2, oi1, oi2, or)
exprstack_t *i1, *i2;
intrvl_t *oi1, *oi2;
exprstack_t *or;
{
    int n1, n2, q;
    intrvl_t *ip1, *ip2, in1, in2;

    ip1=xpr_toinv(i1, &in1, -1, &n1);
    ip2=xpr_toinv(i2, &in2, -1, &n2);
    or->type=CINVTYPE;
    if (!(or->val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
    {
	status=RC_NOMEM;
	return 0;
    }
    if (n1||n2)
    {
	xpr_setnull(or, CINVTYPE);
	return 0;
    }
    else
    {
	oi1->in_qual=fgw_qualifier(ip1->in_qual, ip2->in_qual, 1);
	oi2->in_qual=oi1->in_qual;
	or->val.interval->in_qual=oi1->in_qual;
	if (status=invextend(ip1, oi1))
	   return 0;
	status=invextend(ip2, oi2);
	return !status;
    }
}

/*
**  generates stack entry from var
**
**  WARNING: set sc for expressions that will last across statements,
**  eg FOR or WAIT FOR loops, or for assignments done inside the
**  expression parser: hashes do reoptimize, and in such cases a safe
**  copy (as opposed to just copying the pointer) will avoid nasty crashes
*/
static int fgw_cvvar(s, v, sc)
exprstack_t *s;
hst_t v;
int sc;
{
    fgw_hstentry *e;
    int rc;

/*
** nullify if symbol undefined
*/
    if (!v || !(e=fgw_hstidxget(pstate->vars, v)))
    {
	xpr_setnull(s, CINTTYPE);
	return 0;
    }
    else switch (s->type=e->type)
    {
      case CSTRINGTYPE:
	if (sc)
	{
	    int l=strlen((char *) &(e->entry))+1;

	    s->val.string=fgw_smalloc(l);
	    fgw_move(s->val.string, (char *) &(e->entry), l);
	}
	else
	{
	    s->flags|=NOTONTSS;
	    s->val.string=(char *) &(e->entry);
	}
	break;
      case CDTIMETYPE:
      case CINVTYPE:
	if (sc)
	{
	    s->val.datetime=(dtime_t *) fgw_smalloc(sizeof(dtime_t));
	    fgw_move((char *) s->val.datetime, (char *) &(e->entry),
		    sizeof(dtime_t));
	}
	else
	    s->flags|=NOTONTSS;
	    s->val.datetime=(dtime_t *) &(e->entry);
	{
	}
	break;
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (sc)
	{
	    s->val.decimal=(dec_t *) fgw_smalloc(sizeof(dec_t));
	    fgw_move((char *) s->val.decimal, (char *) &(e->entry),
		    sizeof(dec_t));
	}
	else
	{
	    s->flags|=NOTONTSS;
	    s->val.decimal=(dec_t *) &(e->entry);
	}
	break;
      case CDOUBLETYPE:
	s->val.real=*(double *) &(e->entry);
	break;
/*
** byte we don't know how to handle, hence we set to null
** FIXME: disparity with csqoc
*/
      case FGWBYTETYPE:
	xpr_setnull(s, FGWBYTETYPE);
	break;
      case T_HASH:
	return RC_INHST;
      default:
	s->val.intvalue=*(int *) &(e->entry);
    }
    s->length=e->len;
    return 0;
}

/*
** evaluates hash expressions and returns hst pointing to target variable
*/
static int fgw_evalhash(s, hid)
fgw_stacktype *s;
hst_t *hid;
{
    fgw_hstentry *e;
    exprstack_t *t, *x;
    int c, d, i;
    int rc=0;
    int sz=(pstate->instrp->flags & RT_RESVAR)? 32: 0;
    hst_t m=0;
    char *n, buff[STRINGCONVSIZE];


    if (!(*hid=pstate->instrp->constant.val.identifier))
    {
	if (pstate->instrp->flags & RT_RESVAR)
	    rc=RC_NOVAR;
	goto exit;
    }
    if (!(e=fgw_hstidxget(pstate->vars,
			  pstate->instrp->constant.val.identifier)))
    {
	rc=RC_NOVAR;
	goto exit;
    }
    if (c=pstate->instrp->constant.count)
    {
/*
** keep track of expanded hashes on list
*/
	if (pstate->instrp->constant.flags & HASHONSTACK)
	    for (i=c, t=(exprstack_t *) fgw_stackpeek(s); i; i--, t--)
		if (t->count)
		{
		    c+=t->count-1;
		    t-=(t->count-1);
		}
	t=((exprstack_t *) fgw_stackpeek(s))-c+1;
	for (i=1, x=t; ; i++, x++)
	{
	    if (e->type!=T_HASH)
	    {
		rc=RC_INSCL;
		goto exit;
	    }

/* FIXME I should we be handling NULL or empty strings specially? */
	    n=xpr_tostring(x, &buff, NULL);
	    m=e->magic;
	    if (i==c)
		break;
	    if (!(e=fgw_hstget(pstate->vars, m, n, &d)))
	        if (sz)
		{
		    if (!(m=fgw_hstaddnode(pstate->vars, m, n, 8)))
		    {
			rc=status;
			goto exit;
		    }
		    else
			e=fgw_hstidxget(pstate->vars, m);
		}
		else
		    break;
	}
	for (i=c, x=t; i; i--, x++)
	    fgw_freetssstack(x);
	if (e=fgw_hstreserve(pstate->vars, m, n, sz))
	{
	    if (e->type==T_HASH &&
		!(pstate->instrp->flags & RT_HASHVAR))
	    {
		rc=RC_INHST;
		goto exit;
	    }
	    else
		*hid=e->magic;
	}
	else if (pstate->parseroptions & RT_RESVAR)
	{
	    rc=status;
	    goto exit;
	}
	else
	    *hid=0;
	fgw_stackdrop(s, pstate->instrp->constant.count);
	return 0;
    }
    else if (e->type==T_HASH && !(pstate->instrp->flags & RT_HASHVAR))
	rc=RC_INHST;
    else
	return 0;

exit:
    if (pstate->instrp->constant.count)
	fgw_stackdrop(s, pstate->instrp->constant.count);
    *hid=0;
    return rc;
}

/*
** assigns int value to stack entry
*/
static void fgw_setint(r, v)
exprstack_t *r;
int v;
{
    
    r->type=CINTTYPE;
    if (nullind)
	xpr_setnull(r, CINTTYPE);
    else
    {
	r->val.intvalue=v;
	r->length=0;
    }
}

/*
** assigns double value to stack entry
*/
static void fgw_setdouble(r, v)
exprstack_t *r;
double v;
{
    
    r->type=CDOUBLETYPE;
    if (nullind)
	xpr_setnull(r, CDOUBLETYPE);
    else
    {
	r->val.real=v;
	r->length=0;
    }
}

/*
** frees temporary memory on stack
*/
static void fgw_freetssstack(r1)
exprstack_t *r1;
{
    switch(r1->type)
    {
      case CSTRINGTYPE:
      case CINVTYPE:
      case CDTIMETYPE:
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (r1->val.string && !(r1->flags & NOTONTSS))
	    fgw_tssfree(&pstate->exphead, r1->val.string);
    }
}
