#include "delete.h"

#include "token.h"
#include "table.h"
#include "condition.h"

int	delete()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("DELETE FROM", TOK_SQL_WORD)
		&&	tablename(1)
		&&	token_phrase("WHERE", TOK_SQL_WORD)
		&&	condition()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
