#include "collection.h"

#include "token.h"
#include "select.h"
#include "identifier.h"
#include "literal.h"
#include "cast.h"

#include <string.h>

int	derived_collection()
{
	tok_pos_t	pos, tmp;
	token_t		*token;
	static char		*collections[]={"SET", "MULTISET", "LIST"};
	int			i;
	int			nc;
	int			f;

	pos=get_token_pos();

	nc=sizeof(collections)/sizeof(char*);

	f=0;

	for	(i=0; i<nc; i++)
	{
		if	( token_phrase(collections[i], TOK_SQL_WORD) )
		{
			f=1;
			break;
		}
	}

	if	(!f)
	{
		restore_token_pos(pos);
		return(0);
	}

	tmp=get_token_pos();

	if	(	token_phrase("(", TOK_SQL_WORD)
		&&	select_statement()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(tmp);

	token=get_token();	/* "{" is significant !!!
									don't use get_token_comments() */

	if	( strcmp(token->token, "{") != 0 )
	{
		restore_token_pos(pos);
		return(0);
	}

	set_curr_token((char*) NULL, TOK_COLLECTION);

	f=0;

	for	(;;)
	{
		pos=get_token_pos();

		if	( lit_row() || lit_number() || lit_string() || identifier() )
		{
			cast_expression2();

			f=1;
			if	( token_phrase(",", TOK_SQL_WORD) ) continue;
			else
				break;
		}
		else
			f=0;
			break;
	}

	token=get_token_comments();

	if	( strcmp(token->token, "}") == 0 )
	{
		set_curr_token("}", TOK_COLLECTION);
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	lit_row()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("ROW", TOK_SQL_WORD)
		&&	arg_list()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
