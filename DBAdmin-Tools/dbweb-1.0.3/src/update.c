#include "update.h"

#include "token.h"
#include "table.h"
#include "identifier.h"
#include "condition.h"
#include "expression.h"
#include "directives.h"

int	update()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("UPDATE", TOK_SQL_WORD)
		&&	collection_derived_table()
		&&	set_clause()
		&&	(	where_current()
			||	1
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	token_phrase("UPDATE", TOK_SQL_WORD)
		&&	( optimizer_directive() || 1 )
		&&	tablename(1)
		&&	set_clause()
		&&	(	where_current()
			||	where_condition()
			||	1
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	where_current()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("WHERE CURRENT OF", TOK_SQL_WORD)
		&&	identifier()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	where_condition()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("WHERE", TOK_SQL_WORD)
		&&	condition()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	set_clause()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("SET", TOK_SQL_WORD)
		&&	(	single_col_set()
			||	multi_col_set()
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	single_col_set()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	if	(	identifier()
		&&	token_phrase("=", TOK_SQL_WORD)
		&&	expression()
		)
	{
		/* okay */
	}
	else
	{
		restore_token_pos(pos);
		return(0);
	}

	e=0;

	for	(;;)
	{
		if	( !token_phrase(",", TOK_SQL_WORD) ) break;

		if	(	identifier()
			&&	token_phrase("=", TOK_SQL_WORD)
			&&	expression()
			)
		{
			/* okay */
		}
		else
		{
			e=1;
			break;
		}
	}

	if	(e)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	multi_col_set()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("*", TOK_SQL_WORD)
			||	(	token_phrase("(", TOK_SQL_WORD)
				&&	identifier_list()
				&&	token_phrase(")", TOK_SQL_WORD)
				)
			)
		&&	token_phrase("= (", TOK_SQL_WORD)
		&&	expression_list()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
