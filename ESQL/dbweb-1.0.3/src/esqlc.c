#include "esqlc.h"

#include "token.h"
#include "identifier.h"

#include <stdlib.h> /* need NULL */

int	esqlc_var()
{

	tok_pos_t	pos;

	pos=get_token_pos();

	if	( tokencmp("$") == 0 )
		set_curr_token("$", TOK_VARIABLE);
	else
		if	( tokencmp(":") == 0 )
			set_curr_token(":", TOK_VARIABLE);
		else
			return(0);

	if	( identifier() )
	{
		set_curr_token((char*) NULL, TOK_VARIABLE);
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
