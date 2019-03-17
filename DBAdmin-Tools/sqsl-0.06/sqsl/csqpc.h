/*
	CSQPC.h  -  SQSL interpreter definitions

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

#ifndef CSQPC_H
#include <datetime.h>
#include <decimal.h>
#include "ccmpc.h"
#include "ccmnc.h"
#include "cfioc.h"
#include "csqsc.h"
#include "csqxc.h"

#define FNAMESIZE	256

typedef struct phase1state
{
    int input_char;
    int prev_input_char;
    int stmt_start;
    int next_stmt_start;
    int output_buffer_len;
} phase1state_t;

typedef struct controlstack
{
    int stmt_type;
    int state;
    int flags;
    fgw_stmttype *stmt;
    int style;
    fgw_fdesc *curr_fd;
    char *text_start;
    char *text_end;
    pcode_t destvar;
    pcode_t clone;
    int element;
    int forcount;
    phase1state_t phase1;
    phase1state_t nextphase1;
} controlstack_t;

/*
** control stack states
** assumption is that states where expansions are allowed are positive
*/
#define S_WHILE		 5
#define	S_IMMEDIATE	 4
#define S_COMPOUND	 3
#define S_INPROC	 2
#define S_ACTIVE	 1
#define S_DISABLED	 0
#define S_DISPROC	-2
#define S_DISCOMP	-3
#define S_DISIMM	-4
#define S_CONTINUE	-5
#define S_IF		-6
#define S_DISCLD	-7
#define S_DISPAR	-8

/*
** control stack styles
*/
#define F_NONE		0
#define F_PRE		1
#define F_TABLE		2

/*
** control stack flags
*/
#define CS_ISCHILD	1

typedef struct parsestack
{
    int type;
    instruction_t *instr;
} parsestack_t;

typedef struct parserstate
{
    phase1state_t phase1;	/* outer layer */
    phase1state_t prevphase1;
    char *i_query;
    char *o_query;
    int i_size;
    int o_size;

    char *ibufp;		/* scanner & parser buffers */
    char *ibufe;
    char *tokstart;
    int prevtoken;		/* we look ahead 2 */

    int states;			/* various transient states */
    int parseroptions;		/* used for the parser hacks */
    fgw_tsstype *lexhead;	/* scanner temporary storage space */
    fgw_tsstype *exphead;	/* per expression temporary storage space */

    fgw_stacktype parsestack;	/* parser jump stack */
    pcode_t pcode;		/* pcode generation storage */
    instruction_t *instrp;	/* current instruction pointer */

    int forkbase;		/* control statement start for children */
    fgw_stacktype control;	/* control stetement stack */
    fgw_stacktype exprlist;	/* expression stack */
    
    loc_t *vars;		/* storage space */
    int signature;

    ca_t ca;			/* sql */
    ca_t oserr;			/* os - can't use errno */
    int	phcount;		/* placeholder count */

    char errorlog[FNAMESIZE];	/* location of error log if any */
    fgw_fdesc *def_fd;		/* pointer to default stream:	NULL to blob
								-1 ignore */
    int width;
    int isbatch;
    int touch;
    int verbose;
    int html;
    int error_cont;
    int quit;

    int style;
    int newstyle;
    fgw_fdesc *curr_fd;		/* same meaning as def_fd */
    loc_t *txtvar;
} parserstate_t;

/*
** parser options
*/
#define EXPRONLY		0x10000000	/* evaluate and expression */
#define VARONLY			0x20000000	/* ... a target variable */
#define VASONLY			0x40000000	/* ... an assignment */

/*
** parser states
*/
#define PS_INSIDEEXPANSION	    0x0001
#define PS_DONEDISPLAY		    0x0002

/*
** script flags
*/
#define K_verbose	    	    0x0001
#define K_html		    	    0x0002
#define K_errorcont	    	    0x0004
#define K_dml		    	    0x0008
#define K_noconf	 	    0x0010
#define K_preserve	 	    0x0020
#define K_connection	 	    0x0040
#define K_quit		 	    0x0080
#define K_isbatch		    0x0100

extern int sql_parser();
extern sql_parseinit();
extern sql_parsefree();

extern int sqt_execute();
extern void sqt_droppcode();

#define CSQPC_H
#endif
