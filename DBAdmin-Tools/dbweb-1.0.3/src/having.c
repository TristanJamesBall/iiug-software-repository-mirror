#include "having.h"

#include "token.h"
#include "condition.h"

int	having_clause()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("HAVING", TOK_SQL_WORD)
		&&	condition()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
