#include "owner.h"

#include "token.h"
#include "tabinfo.h"
#include "identifier.h"

int	owner()
{
	if	( quoted_identifier() || identifier() )
	{
		set_owner(curr_token->token);
		return(1);
	}

	return(0);
}
