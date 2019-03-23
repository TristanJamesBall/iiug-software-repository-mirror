#include "from.h"

#include "token.h"
#include "table.h"

int	from_clause()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("FROM", TOK_SQL_WORD)
		&&	tablename_list(1)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
