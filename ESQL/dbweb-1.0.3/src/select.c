#include "select.h"

#include "token.h"
#include "directives.h"
#include "column.h"	/* selectlist_clause() */
#include "from.h"
#include "where.h"
#include "having.h"
#include "order.h"
#include "for_ro_upd.h"
#include "esqlc.h"
#include "identifier.h"
#include "literal.h"
#include "tabinfo.h"

#include <assert.h>

#ifndef NULL
	#define NULL	0
#endif

token_t	*select_token = (token_t*) NULL;	/* need to save for "select ... into temp" */

int		select_id=-1;

int	get_select_id()
{
	return(select_id);
}

int select_statement()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( !select_stmt() )
	{
		restore_token_pos(pos);

		return(0);
	}

	for (;;)
	{
		if	( !union_clause() )
		{
			return(1);
		} else {
			if	( !select_stmt() )
			{
				restore_token_pos(pos);
				return(0);
			}
		}
	}

	/* not reached */

	assert(0);
}

int	select_stmt()
{
	tok_pos_t	pos;
	int			dummy;

	pos=get_token_pos();

	if	( token_phrase("SELECT", TOK_SQL_WORD ) )
	{
		select_id++;
		if	( select_token == (token_t*) NULL ) select_token=curr_token;

		dummy=optimizer_directive();

		if	( !select_clause() )
		{
			restore_token_pos(pos);
			return(0);
		}

		dummy=into_varlist();

		if	( !from_clause() )
		{
			restore_token_pos(pos);
			return(0);
		}

		dummy=where_clause();

		if	( group_by() )
		{
			dummy=having_clause();
		}

		dummy=order_by();
	
		if	( !for_readonly() ) dummy=for_update();

		dummy=into_temp();

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	select_clause()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("FIRST", TOK_SQL_WORD)
			||	token_phrase("MIDDLE", TOK_XPS_WORD)
			)
		&&	lit_integer()
		)
	{
		/* nothing */
	}
	
	if	(	token_phrase("ALL", TOK_SQL_WORD)
		||	token_phrase("DISTINCT", TOK_SQL_WORD)
		||	token_phrase("UNIQUE", TOK_SQL_WORD)
		)
	{
		/* nothing */
	}

	if	( !selectlist_clause() )
	{
		restore_token_pos(pos);
		return(0);
	}

	pos=get_token_pos();

	for	(;;)
	{
		if	( tokencmp(",") !=0 ) break;

		if	( !selectlist_clause() )
		{
			restore_token_pos(pos);
			return(0);
		}

		pos=get_token_pos();
	}

	return(1);
}

int	into_varlist()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( tokencasecmp("INTO") != 0 ) return(0);

	set_curr_token("INTO", TOK_SQL_WORD);

	if	( !esqlc_var() && !identifier() )
	{
		restore_token_pos(pos);
		return(0);
	}

	for (;;)
	{
		pos=get_token_pos();

		if	( tokencmp(",") != 0 ) break;

		if	( !esqlc_var() && !identifier() ) break;

		set_curr_token((char*) NULL, TOK_VARIABLE);
	}

	restore_token_pos(pos);
	return(1);
}

int	into_temp()
{
	tok_pos_t	pos;
	int			dummy;

	pos=get_token_pos();

	if	( !token_phrase("INTO TEMP", TOK_SQL_WORD) ) return(0);

	if	( !identifier() )
	{
		restore_token_pos(pos);
		return(0);
	}

	assert(select_token != (token_t*) NULL);
	assert(curr_token != (token_t*) NULL);

	add_table(select_token, curr_token);

	dummy=token_phrase("WITH NO LOG", TOK_SQL_WORD);

	return(1);
}

int	union_clause()
{
	if	(	token_phrase("UNION ALL", TOK_SQL_WORD)
		||	token_phrase("UNION", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	return(0);
}

void	clear_select_token()
{
	select_token=(token_t*) NULL;
}
