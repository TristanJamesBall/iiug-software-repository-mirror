#include "set.h"

#include "token.h"
#include "identifier.h"
#include "expression.h"
#include "literal.h"

int	set()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( !token_phrase("SET", TOK_SQL_WORD) )
	{
		return(0);
	}

	if	(	set_autofree()
		||	set_connection()
		||	set_dataskip()
		||	set_debug_file()
		||	set_deferred_prepare()
		||	set_descriptor()
		||	set_explain()
		||	set_isolation()
		||	set_lock_mode()
		||	set_log()
		||	set_optimization()
		||	set_pdq_priority()
		||	set_role()
		||	set_session_authority()
		||	set_transaction()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	set_autofree()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( !token_phrase("AUTOFREE", TOK_SQL_WORD) ) return(0);

	if	(	token_phrase("ENABLED", TOK_SQL_WORD)
		||	token_phrase("DISABLED", TOK_SQL_WORD)
		)
	{
		if	(	token_phrase("FOR", TOK_SQL_WORD)
			&&	identifier()
			)
		{
			/* nothing */
		}

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	set_connection()
{
	return(0);
}

int	set_dataskip()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("DATASKIP", TOK_SQL_WORD)
		&&	(	token_phrase("OFF", TOK_SQL_WORD)
			||	token_phrase("DEFAULT", TOK_SQL_WORD)
			||	(	token_phrase("ON", TOK_SQL_WORD)
				&&	( identifier_list || 1 )
				)
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	set_debug_file()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("DEBUG FILE TO", TOK_SQL_WORD)
		&&	(	lit_string()
			||	expression()
			||	identifier()
			)
		&&	( token_phrase("WITH APPEND", TOK_SQL_WORD) || 1 )
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	set_deferred_prepare()
{
	if	( !token_phrase("DEFERRED PREPARE", TOK_SQL_WORD) ) return(0);

	if	(	token_phrase("ENABLED", TOK_SQL_WORD)
		||	token_phrase("DISABLED", TOK_SQL_WORD)
		)
	{
		/* nothing */
	}

	return(1);
}

int	set_descriptor()
{
	return(0);
}

int	set_explain()
{
	if	(	token_phrase("EXPLAIN ON", TOK_SQL_WORD)
		||	token_phrase("EXPLAIN OFF", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	return(0);
}

int	set_isolation()
{
	if	( !token_phrase("ISOLATION", TOK_SQL_WORD) ) return(0);

	if	(	( token_phrase("TO", TOK_SQL_WORD) || 1 )
			&&	(	token_phrase("DIRTY READ", TOK_SQL_WORD)
				||	token_phrase("COMMITED READ", TOK_SQL_WORD)
				||	token_phrase("REPEATABLE READ", TOK_SQL_WORD)
				||	token_phrase("CURSOR STABILITY", TOK_SQL_WORD)
			)
			&&	( token_phrase("RETAIN UPDATE LOCKS", TOK_SQL_WORD) || 1 )
		)
	{}

	return(1);
}

int	set_lock_mode()
{
	if	( !token_phrase("LOCK MODE TO", TOK_SQL_WORD) ) return(0);

	if	(	token_phrase("NOT WAIT", TOK_SQL_WORD)
		||	(	token_phrase("WAIT", TOK_SQL_WORD)
			&&	( lit_integer() || 1 )
			)
		)
	{}

	return(1);
}

int	set_log()
{
	if	(	token_phrase("BUFFERED LOG", TOK_SQL_WORD)
		||	token_phrase("LOG", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	return(0);
}

int	set_optimization()
{
	if	(	token_phrase("OPTIMIZATION HIGH", TOK_SQL_WORD)
		||	token_phrase("OPTIMIZATION LOW", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	return(0);
}

int	set_pdq_priority()
{
	if	(	token_phrase("PDQ PRIORITY", TOK_SQL_WORD)
		&&	(	lit_integer()
			||	token_phrase("DEFAULT", TOK_SQL_WORD)
			||	token_phrase("LOW", TOK_SQL_WORD)
			||	token_phrase("HIGH", TOK_SQL_WORD)
			||	token_phrase("OFF", TOK_SQL_WORD)
			)
		)
	{
		return(1);
	}
	return(0);
}

int	set_role()
{
	if	(	token_phrase("ROLE", TOK_SQL_WORD)
		&&	(	identifier()
			||	token_phrase("NULL", TOK_SQL_WORD)
			||	token_phrase("NONE", TOK_SQL_WORD)
			)
		)
	{
		return(1);
	}

	return(0);
}

int	set_session_authority()
{
	if	(	token_phrase("SESSION AUTHORITY TO", TOK_SQL_WORD)
		&&	quoted_identifier()
		)
	{
		return(1);
	}

	return(0);
}

int	set_transaction()
{
	return(0);
}

