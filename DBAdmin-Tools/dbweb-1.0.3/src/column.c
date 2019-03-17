#include "column.h"

#include "identifier.h"
#include "token.h"
#include "table.h"
#include "expression.h"
#include "literal.h"
#include "alias.h"

int selectlist_clause()
{
	int		dummy;

	if	( expression() )
	{
		dummy=as_display_label();
		return(1);
	}

	return(0);
}

/* for order/group by */
int	col_or_pos()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	lit_integer()
			||	simple_col()
			)
		&&	(	token_phrase("DESC", TOK_SQL_WORD)
			||	token_phrase("ASC", TOK_SQL_WORD)
			||	1
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	simple_col()
{
	if	(	token_phrase("ROWID", TOK_SQL_WORD)
		||	column_expression()
		)
	{
		return(1);
	}

	return(0);
}

int	table_column()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( db_owner_tabname()
		&& tokencmp(".") == 0
		&& identifier() )
	{
		substring();
		return(1);
	}

	restore_token_pos(pos);

	if	( db_tabname()
		&& tokencmp(".") == 0
		&& identifier() )
	{
		substring();
		return(1);
	}

	restore_token_pos(pos);

	if	( owner_tabname()
		&& tokencmp(".") == 0
		&& identifier() )
	{
		substring();
		return(1);
	}

	restore_token_pos(pos);

	if	( tabname()
		&& tokencmp(".") == 0
		&& identifier() )
	{
		substring();
		return(1);
	}

	restore_token_pos(pos);

	if	( identifier() )
	{
		substring();

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	table_x(const char *x)
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	db_owner_tabname()
		&&	tokencmp(".") == 0
		&&	token_phrase(x, TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	db_tabname()
		&&	tokencmp(".") == 0
		&&	token_phrase(x, TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	owner_tabname()
		&&	tokencmp(".") == 0
		&&	token_phrase(x, TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	tabname()
		&&	tokencmp(".") == 0
		&&	token_phrase(x, TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);

	if	( token_phrase(x, TOK_SQL_WORD) )
	{
		return(1);
	}

	restore_token_pos(pos);

	return(0);
}

int	table_rowid()
{
	return(table_x("ROWID"));
}

int	table_star()
{
	return(table_x("*"));
}

int	table_row_field() { return(0); }	/* !!! TODO !!! */

void	substring()
{
	tok_pos_t	pos;
	int			ok;

	pos=get_token_pos();
	ok=0;

	if	(	token_phrase("[", TOK_SQL_WORD)
		&&	lit_integer()
		)
	{
		if	(	tokencmp(",") == 0
			&&	lit_integer()
			)
		{
			/* nothing */
		}

		if	( token_phrase("]", TOK_SQL_WORD) )
		{
			ok=1;
		}
	}

	if	(!ok) restore_token_pos(pos);
}
