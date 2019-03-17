#include "directives.h"

#include "token.h"
#include "literal.h"
#include "identifier.h"
#include "table.h"
#include "index.h"
#include "select.h"
#include "alias_info.h"
#include <string.h>

int	optimizer_directive()
{
	tok_pos_t	pos;
	token_t		*token;
	int			single_line;

	pos=get_token_pos();
	token=get_token();

	single_line=0;

	if	(	strcmp(token->token, "--") == 0
		||	strcmp(token->token, "{") == 0
		||	strcmp(token->token, "/*") == 0
		)
	{
		set_curr_token((char*) NULL, TOK_OPT_DIRECTIVE);

		if	( !token_phrase("+", TOK_OPT_DIRECTIVE) )
		{
			restore_token_pos(pos);
			return(0);
		}

		if	( strcmp(token->token, "--") == 0 ) single_line=1;

		for	(;;)
		{
			if	(	token_phrase("EXPLAIN", TOK_OPT_DIRECTIVE)
				||	opt_join_order()
				||	opt_access_method()
				||	opt_join_method()
				||	opt_goal()
				)
			{
				opt_comment(single_line);
			}
			else
			{
				restore_token_pos(pos);
				return(0);
			}

			if	( !token_phrase(",", TOK_OPT_DIRECTIVE) ) break;
		}

		if	(	strcmp(token->token, "--") == 0 )
		{
			token=get_token();

			if	( token->w == 0 )
			{
				rewind_token();
				return(1);
			}

			restore_token_pos(pos);
			return(0);
		}

		if	(	token_phrase("}", TOK_OPT_DIRECTIVE)
			||	token_phrase("*/", TOK_OPT_DIRECTIVE)
			)
		{
			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	opt_join_order()
{
	if	( token_phrase("ORDERED", TOK_OPT_DIRECTIVE) )
	{
		return(1);
	}

	return(0);
}

int	opt_access_method()
{
	tok_pos_t	pos;
	int			sel, seq;

	pos=get_token_pos();

	if	(	token_phrase("INDEX (", TOK_OPT_DIRECTIVE)
		||	token_phrase("AVOID_INDEX (", TOK_OPT_DIRECTIVE)
		)
	{
		sel=get_select_id();
		seq=find_table_or_alias(sel);

		if	( seq >= 0 )
		{
			curr_token->href=get_idx_href(sel, seq);

			for (;;)
			{
				if	( !indexname(1) ) break;
				if	( !token_phrase(",", TOK_OPT_DIRECTIVE) ) break;
			}

			if	( token_phrase(")", TOK_OPT_DIRECTIVE) )
			{
				return(1);
			}
		}
	}

	restore_token_pos(pos);

	if	(	token_phrase("FULL (", TOK_OPT_DIRECTIVE)
		||	token_phrase("AVOID_FULL (", TOK_OPT_DIRECTIVE)
		)
	{
		sel=get_select_id();
		seq=find_table_or_alias(sel);

		if	( seq >= 0 )
		{
			curr_token->href=get_col_href(sel, seq);

			if	( token_phrase(")", TOK_OPT_DIRECTIVE) )
			{
				return(1);
			}
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	opt_join_method()
{
	tok_pos_t	pos;
	int			sel, seq;

	pos=get_token_pos();

	if	(	token_phrase("USE NL (", TOK_OPT_DIRECTIVE)
		||	token_phrase("AVOID NL (", TOK_OPT_DIRECTIVE)
		||	token_phrase("USE HASH (", TOK_OPT_DIRECTIVE)
		||	token_phrase("AVOID HASH (", TOK_OPT_DIRECTIVE)
		)
	{
		sel=get_select_id();
		seq=find_table_or_alias(sel);

		if	( seq >= 0 )
		{
			curr_token->href=get_col_href(sel, seq);

			if	(	token_phrase("/ BUILD", TOK_OPT_DIRECTIVE)
				||	token_phrase("/ PROBE", TOK_OPT_DIRECTIVE)
				)
			{
				/* nothing */
			}

			for (;;)
			{
				if	( !token_phrase(",", TOK_OPT_DIRECTIVE) ) break;

				seq=find_table_or_alias(sel);

				if	( seq >= 0 )
				{
					curr_token->href=get_col_href(sel, seq);

					if	(	token_phrase("/ BUILD", TOK_OPT_DIRECTIVE)
						||	token_phrase("/ PROBE", TOK_OPT_DIRECTIVE)
						)
					{
						/* nothing */
					}
				}
			}

			if	( token_phrase(")", TOK_OPT_DIRECTIVE) )
			{
				return(1);
			}
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	opt_goal()
{
	if	(	token_phrase("ALL_ROWS", TOK_OPT_DIRECTIVE)
		||	token_phrase("FIRST_ROWS", TOK_OPT_DIRECTIVE)
		)
	{
		return(1);
	}

	return(0);
}

void opt_comment(int single_line)
{
	token_t	*token;

	for (;;)                        
	{                               
		token=get_token();          

		if	(	strcmp(token->token, ",") == 0
			||	( single_line && token->w == 0 )
			)
		{
			rewind_token();
			break;
		}

		token->t=TOK_OPT_COMMENT;       
	}                               
}
