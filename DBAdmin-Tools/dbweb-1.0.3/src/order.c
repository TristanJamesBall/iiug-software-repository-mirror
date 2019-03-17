#include "order.h"

#include "token.h"
#include "column.h"
#include "index.h"

int	order_by()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("ORDER BY", TOK_SQL_WORD)
		&&	by_clause() )
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	group_by()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("GROUP BY", TOK_SQL_WORD)
		&&	by_clause() )
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int by_clause()
{
	tok_pos_t	pos;
	int			e;

	if	( !col_or_pos() ) return(0);

	for (;;)
	{
		direction();

		e=0;
		pos=get_token_pos();

		if	( tokencmp(",") != 0 ) break;

		if	( !col_or_pos() )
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
