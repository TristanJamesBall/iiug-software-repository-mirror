#include "database.h"

#include "token.h"
#include "tabinfo.h"
#include "identifier.h"
#include "esqlc.h"

int	databasename()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( esqlc_var() ) return(1);

	if	( identifier() )
	{
		set_dbname(curr_token->token);

		if	( tokencmp("@")==0 )
		{
			if	( identifier() )
			{
				set_dbserver(curr_token->token);

				return(1);
			}
		}
	}

	restore_token_pos(pos);

	if ( identifier() )
	{
		set_dbserver(get_default_dbserver());
		set_dbname(curr_token->token);

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
