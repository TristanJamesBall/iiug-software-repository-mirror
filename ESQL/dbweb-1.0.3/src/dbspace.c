#include "dbspace.h"

#include "identifier.h"
#include "tabinfo.h"
#include "token.h"
#include "condition.h"

int	dbspace()
{
	reset_dbweb_info();

	if	(	identifier() )
	{
		set_curr_href(
					get_dbweb_id(),
					get_dbserver(),
					get_dbname(),
					"C",
					curr_token->token,
					"Show DBSpace Detail"
				);
		
		return(1);
	}

	return(0);
}

int	dbspace_list()
{
	tok_pos_t	pos;
	int		f;

	pos=get_token_pos();
	f=0;

	for	(;;)
	{
		if	( dbspace() ) f=1;
		if	( tokencmp(",") != 0 ) break;
	}

	if	(!f)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	expr_in_dbspace_list()
{
	tok_pos_t	pos;
	int		f;

	pos=get_token_pos();
	f=0;

	for	(;;)
	{
		if	(	(	token_phrase("REMAINDER", TOK_SQL_WORD)
				||	condition()
				)
			&&	token_phrase("IN", TOK_SQL_WORD)
			&&	dbspace()
		) f=1;

		if	( tokencmp(",") != 0 ) break;
	}

	if	(!f)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}
