#include "identifier.h"

#include "token.h"
#include "literal.h"
#include "cast.h"

#include <ctype.h>
#include <string.h>
#include <assert.h>

int	identifier()
{
	tok_pos_t		pos;
	token_t			*token;
	int				l;
	register int	i;
	char			c;

	pos=get_token_pos();

	token=get_token_comments();

	if	( token==(token_t*) NULL ) return(0);

	l=strlen(token->token);

	c=token->token[0];

	if	( isalpha((int) c) || c=='_' )
	{
		for	(i=1;i<l;i++)
		{
			c=token->token[i];

			if	( isalpha((int) c) || isdigit((int) c) || c=='_' ) continue;

			restore_token_pos(pos);
			return(0);
		}
				
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	quoted_identifier()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	set_token_type(TOK_LIT_STRING);

	if	(	token_phrase("\"", TOK_LIT_STRING)
		&&	identifier()
		&&	token_phrase("\"", TOK_LIT_STRING)
		)
	{
		set_token_type(TOK_UNKNOWN);
		return(1);
	}

	restore_token_pos(pos);

	if	(	token_phrase("'", TOK_LIT_STRING)
		&&	identifier()
		&&	token_phrase("'", TOK_LIT_STRING)
		)
	{
		set_token_type(TOK_UNKNOWN);
		return(1);
	}

	set_token_type(TOK_UNKNOWN);
	restore_token_pos(pos);
	return(0);
}

int	identifier_list()
{
	tok_pos_t	pos;
	int			e;

	if	( !identifier() ) return(0);

	for (;;)
	{
		e=0;
		pos=get_token_pos();

		if	( tokencmp(",") != 0 ) break;

		if	( !identifier() )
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

int	arg_list()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( tokencmp("(") == 0 )
	{
		for	(;;)
		{
			if	( lit_string()
				|| lit_number()
				|| identifier() )
			{
				cast_expression2();
				if	( tokencmp(",") == 0 ) continue;
			}
		
			break;
		}

		if	( tokencmp(")") == 0 ) return(1);
	}

	return(0);
}

