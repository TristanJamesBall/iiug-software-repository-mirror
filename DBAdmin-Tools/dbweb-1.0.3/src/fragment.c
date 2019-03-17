#include "fragment.h"

#include "token.h"
#include "table.h"
#include "index.h"
#include "dbspace.h"
#include "condition.h"
#include "expression.h"

int	alter_fragment()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("ALTER FRAGMENT ON TABLE", TOK_SQL_WORD)
			&&	tablename(1)
			)
		||	(	token_phrase("ALTER FRAGMENT ON INDEX", TOK_SQL_WORD)
			&&	indexname(1)
			)
		)
	{
		if	(	attach_fragment()
			||	detach_fragment()
			||	init_fragment()
			||	add_fragment()
			||	drop_fragment()
			||	modify_fragment()
			)
		{
			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	attach_fragment()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	if	( !token_phrase("ATTACH", TOK_SQL_WORD) ) return(0);

	e=0;

	for	(;;)
	{
		if	( !tablename(1) )
		{
			e=1;
			break;
		}

		if	( token_phrase("AS REMAINDER", TOK_SQL_WORD) ) break;

		if	(	token_phrase("AS", TOK_SQL_WORD)
			&&	( condition() || expression() )
			&&	(	(	(	token_phrase("BEFORE", TOK_SQL_WORD)
						||	token_phrase("AFTER", TOK_SQL_WORD)
						)
						&&	dbspace()
					)
				||	1
				)
			)
		{
			/* okay */
		}

		if	( !token_phrase(",", TOK_SQL_WORD) ) break;
	}

	if	(e)
	{
		restore_token_pos(pos);
		return(0);
	}
	else
	{
		return(1);
	}
}

int	detach_fragment()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("DETACH", TOK_SQL_WORD)
		&&	dbspace()
		&&	tablename(1)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	init_fragment()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("INIT", TOK_SQL_WORD)
		&&	( token_phrase("WITH ROWIDS", TOK_SQL_WORD) || 1 )
		&&	(	fragment_by()
			||	( token_phrase("IN", TOK_SQL_WORD) && dbspace() )
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	add_fragment()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("ADD", TOK_SQL_WORD)
		&&	(	(	token_phrase("REMAINDER IN", TOK_SQL_WORD)
				&&	dbspace()
				)
			||	(	( condition() || expression() )
				&&	token_phrase("IN", TOK_SQL_WORD)
				&&	dbspace()
				&&	(	(	(	token_phrase("BEFORE", TOK_SQL_WORD)
							||	token_phrase("AFTER", TOK_SQL_WORD)
							)
						&&	dbspace()
						)
					||	1
					)
				)
			||	dbspace()
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_fragment()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("DROP", TOK_SQL_WORD)
		&&	dbspace()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	modify_fragment()
{
	tok_pos_t	pos;
	int		e;

	pos=get_token_pos();

	if	( !token_phrase("MODIFY", TOK_SQL_WORD) ) return(0);

	e=0;

	for (;;)
	{
		if	(	dbspace()
			&&	token_phrase("TO", TOK_SQL_WORD)
			&&	(	(	token_phrase("REMAINDER IN", TOK_SQL_WORD)
					&&	dbspace()
					)
				||	(	( condition() || expression() )
					&&	token_phrase("IN", TOK_SQL_WORD)
					&&	dbspace()
					)
				)
			)
		{
			/* okay */
		}
		else
		{
			e=1;
			break;
		}

		if	( !token_phrase(",", TOK_SQL_WORD) ) break;
	}

	if	(e)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	fragment_by()
{
	tok_pos_t	pos, tmp;

	pos=get_token_pos();

	if	( !token_phrase("FRAGMENT BY", TOK_SQL_WORD) )
	{
		return(0);
	}

	tmp=get_token_pos();

	if	(	token_phrase("ROUND ROBIN IN", TOK_SQL_WORD)
		&&	dbspace_list()
		)
	{
		return(1);
	}

	restore_token_pos(tmp);
	
	if	(	token_phrase("EXPRESSION", TOK_SQL_WORD)
		&&	expr_in_dbspace_list()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
