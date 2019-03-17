#include "opaque.h"

#include "table.h"
#include "tabinfo.h"
#include "token.h"
#include "literal.h"
#include "datatype.h"

int	create_opaquetype()
{
	tok_pos_t	pos;
	token_t		*tmp;

	pos=get_token_pos();

	if	(	!token_phrase("CREATE", TOK_SQL_WORD) )
	{
		return(0);
	}

	tmp=curr_token;

	if	(	token_phrase("OPAQUE TYPE", TOK_SQL_WORD)
		&&	namedrow_dtype()
		)
	{
		add_rowtype(tmp, curr_token);
	}
	else
	{
		restore_token_pos(pos);
		return(0);
	}

	if	(	tokencmp("(") == 0
		&&	token_phrase("INTERNALLENGTH =", TOK_SQL_WORD)
		&&	(	lit_integer()
			||	token_phrase("VARIABLE", TOK_SQL_WORD)
			)
		)
	{
		for	(;;)
		{
			if	( tokencmp(",") != 0 ) break;

			opaque_type_modifier();
		}

		if	( tokencmp(")") == 0 )
		{
			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

void opaque_type_modifier()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	(	token_phrase("MAXLEN =", TOK_SQL_WORD)
				||	token_phrase("ALIGNMENT =", TOK_SQL_WORD)
				)
			&&	lit_integer()
			)
		||	token_phrase("CANNOTHASH", TOK_SQL_WORD)
		||	token_phrase("PASSEDBYVALUE", TOK_SQL_WORD)
		)
	{
		return;
	}

	restore_token_pos(pos);
}
