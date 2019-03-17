#include "insert.h"

#include "token.h"
#include "table.h"
#include "identifier.h"
#include "expression.h"
#include "routine.h"
#include "select.h"
#include "spl.h"
#include "literal.h"

int	insert()
{
	tok_pos_t	pos, tmp;

	pos=get_token_pos();

	if	( !token_phrase("INSERT", TOK_SQL_WORD) ) return(0);

	tmp=get_token_pos();

	if	(	token_phrase("AT", TOK_SQL_WORD)
		&&	( lit_integer() || identifier() )
		)
	{
		/* okay */
	}
	else
	{
		restore_token_pos(tmp);
	}

	if	(	token_phrase("INTO", TOK_SQL_WORD)
		&&	collection_derived_table()
/*		&&	( identifier_list() || 1 ) */
		&&	( ins_values() || ins_select() )
		)
	{
		return(1);
	}

	restore_token_pos(tmp);

	if	(	token_phrase("INTO", TOK_SQL_WORD)
		&&	tablename(1)
		)
	{
		if	(	token_phrase("(", TOK_SQL_WORD)
			&&	identifier_list()
			&&	token_phrase(")", TOK_SQL_WORD)
			)
		{
			/* nothing */
		}

		if	(	ins_values()
			||	ins_select()
			||	ins_execute()
			)
		{
			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	ins_values()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("VALUES (", TOK_SQL_WORD)
		&&	expression_list()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	ins_execute()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("EXECUTE PROCEDURE", TOK_SQL_WORD)
			||	token_phrase("EXECUTE FUNCTION", TOK_SQL_WORD)
			)
		&&	user_routine(1)
		&&	token_phrase("(", TOK_SQL_WORD)
		&&	( udr_arg_list() || 1 )
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	ins_select()
{
	return(select_stmt());
}
