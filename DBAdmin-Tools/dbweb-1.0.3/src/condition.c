#include "condition.h"

#include "token.h"
#include "expression.h"
#include "literal.h"
#include "identifier.h"
#include "select.h"

#ifndef NULL
	#define NULL 0
#endif

int	rel_op()
{
	if	( tokencmp("=") == 0
		||	tokencmp("==") == 0
		||	tokencmp("<>") == 0
		||	tokencmp("!=") == 0
		||	tokencmp(">") == 0
		||	tokencmp(">=") == 0
		||	tokencmp("<") == 0
		||	tokencmp("<=") == 0 )
	{
		set_curr_token((char*) NULL, TOK_SQL_OP);
		return(1);
	}

	return(0);
}

int	condition()
{
	tok_pos_t	pos;
	int			r;

	for (;;)
	{
		pos=get_token_pos();

		if ( token_phrase("NOT", TOK_SQL_WORD) ) { /* nothing */ }

		if	(	comparison_cond()
			||	subquery_cond()
			)
		{
			if	(	token_phrase("AND", TOK_SQL_WORD)
				||	token_phrase("OR", TOK_SQL_WORD)
				)
			{
				continue;
			}

			r=1;
			break;
		}
		
		r=0;
		break;
	}

	if	(!r) restore_token_pos(pos);

	return(r);
}

int	comparison_cond()
{
	tok_pos_t	pos;
	int			f;

	pos=get_token_pos();

	if	(	expression()
		&&	rel_op()
		&&	expression() )
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	expression()
		&&	(	token_phrase("NOT BETWEEN", TOK_SQL_WORD)
			||	token_phrase("BETWEEN", TOK_SQL_WORD) )
		&&	expression()
		&&	token_phrase("AND", TOK_SQL_WORD)
		&&	expression() )
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	expression()
		&&	(	token_phrase("NOT IN (", TOK_SQL_WORD)
			||	token_phrase("IN (", TOK_SQL_WORD)
			)
		)
	{
		f=0;

		for	(;;)
		{
			if	(	lit_number()
				||	lit_datetime()
				||	lit_interval()
				||	lit_string()
				||	constant_expression() )
			{
				f=1;
				if	( token_phrase(",", TOK_SQL_WORD) ) continue;
			}

			break;
		}

		if	( f && token_phrase(")", TOK_SQL_WORD) )
		{
			return(1);
		}
	}

	restore_token_pos(pos);

	if	(	expression()
		&&	(	token_phrase("NOT IN", TOK_SQL_WORD)
			||	token_phrase("IN", TOK_SQL_WORD) )
		&&	expression()
		)
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	column_expression()
		&&	(	token_phrase("IS NOT NULL", TOK_SQL_WORD)
			||	token_phrase("IS NULL", TOK_SQL_WORD)
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	expression()
		&&	(	token_phrase("NOT LIKE", TOK_SQL_WORD)
			||	token_phrase("NOT MATCHES", TOK_SQL_WORD)
			||	token_phrase("LIKE", TOK_SQL_WORD)
			||	token_phrase("MATCHES", TOK_SQL_WORD)
			)
		&&	expression()
		)
	{
		if	(	token_phrase("ESCAPE", TOK_SQL_WORD)
			&&	lit_string() )
		{}

		return(1);
	}

	restore_token_pos(pos);

	if	(	token_phrase("(", TOK_SQL_WORD)
		&&	condition()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	subquery_cond()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(
				(	token_phrase("NOT EXISTS", TOK_SQL_WORD)
				||	token_phrase("EXISTS", TOK_SQL_WORD)
				)
			||	(	expression()
				&&	rel_op()
				&&	(	token_phrase("NOT IN", TOK_SQL_WORD)
					||	token_phrase("IN", TOK_SQL_WORD)
					||	token_phrase("ALL", TOK_SQL_WORD)
					||	token_phrase("ANY", TOK_SQL_WORD)
					||	token_phrase("SOME", TOK_SQL_WORD)
					)
				)
			)
		&&	token_phrase("(", TOK_SQL_WORD)
		&&	select_statement()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
