#include "for_ro_upd.h"

#include "token.h"
#include "identifier.h"

#include <stdlib.h>	/* need NULL */

int	for_readonly()
{
	return(token_phrase("FOR READ ONLY", TOK_SQL_WORD));
}

int for_update()
{
	tok_pos_t	pos;

	if	( token_phrase("FOR UPDATE", TOK_SQL_WORD) )
	{
		pos=get_token_pos();

		if	( tokencasecmp("OF") == 0 )
		{
			set_curr_token("OF", TOK_SQL_WORD);

			if	( !identifier_list() )
			{
				restore_token_pos(pos);
				return(0);
			}
		}
	}
	else
		return(0);

	return(1);
}
