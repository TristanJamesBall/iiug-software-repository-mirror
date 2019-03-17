#include "cast.h"

#include "token.h"
#include "datatype.h"
#include "literal.h"
#include "routine.h"

void	cast_expression2()	/* column::type */
{
	for	(;;)
	{
		if	( !cast_datatype() ) break;
	}
}

int	cast_datatype()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( tokencmp("::") == 0 )
	{
		set_curr_token("::", TOK_SQL_WORD);

		if	( datatype() )
		{
			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	create_cast()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("CREATE IMPLICIT CAST", TOK_SQL_WORD)
			||	token_phrase("CREATE EXPLICIT CAST", TOK_SQL_WORD)
			||	token_phrase("CREATE CAST", TOK_SQL_WORD)
			)
		&&	tokencmp("(") == 0
		&&	datatype()
		&&	token_phrase("AS", TOK_SQL_WORD)
		&&	datatype()
		&&	(	(	token_phrase("WITH", TOK_SQL_WORD)
				&&	user_routine(0)
				)
			||	1
			)
		&&	tokencmp(")") == 0
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
