#include "routine.h"

#include "tabinfo.h"
#include "token.h"
#include "identifier.h"
#include "expression.h"
#include "database.h"
#include "owner.h"
#include "datatype.h"
#include "spl.h"
#include "select.h"

#include <stdio.h>
#include <stdlib.h>
#include <assert.h>

token_t	*udr_name_token;

int	db_owner_routine(int strict)
{
	tok_pos_t	pos;

	pos=get_token_pos();

	reset_dbweb_info();

	if	( databasename()
		&& tokencmp(":") == 0
		&& owner()
		&& tokencmp(".") == 0
		&& routine(strict) )
	{
		return(1);
	}

	restore_token_pos(pos);

	return(0);
}

int	db_routine(int strict)
{
	tok_pos_t	pos;

	pos=get_token_pos();

	reset_dbweb_info();

	if	( databasename()
		&& tokencmp(":") == 0
		&& routine(strict) )
	{
		return(1);
	}

	restore_token_pos(pos);
		
	return(0);
}

int	owner_routine(int strict)
{
	tok_pos_t	pos;

	pos=get_token_pos();

	reset_dbweb_info();

	if	( owner()
		&& tokencmp(".") == 0
		&& routine(strict) )
	{
		return(1);
	}

	restore_token_pos(pos);
		
	return(0);
}

int routine(int strict)
{
	tok_pos_t	pos, tmp;

	pos=get_token_pos();

	if	( identifier() )
	{
		set_tabname(curr_token->token);
		udr_name_token=curr_token;
		tmp=get_token_pos();

		if	( known_udr(curr_token->token) )
		{
			curr_token->href=(char*) malloc(sizeof(char) * 512);
			assert(curr_token->href != (char*) NULL);
			sprintf(curr_token->href,
					"<a href=\"#udr_%s\">%s</a>",
					get_tabname(),
					get_tabname()
					);
		}
		else
		{
			set_curr_href(
							get_dbweb_id(),
							get_dbserver(),
							get_dbname(),
							"p",
							get_tabname(),
							"Show UDR"
						);
		}

		if	( strict )
		{
			if	( tokencasecmp("(") == 0 )
			{
				restore_token_pos(tmp);
				return(1);
			}
		}
		else
		{
			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	user_routine(int strict)
{
	if	( db_owner_routine(strict)
		|| db_routine(strict)
		|| owner_routine(strict)
		|| routine(strict) )
	{
		return(1);
	}

	return(0);
}

int	udr_prototype()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( user_routine(1) )
	{
		if	(	tokencmp("(") == 0
			&&	dtype_list()
			&&	tokencmp(")") == 0 )
		{
			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	create_procedure()
{
	tok_pos_t	pos, pos2;
	token_t		*tmp, *tmp2;

	pos=get_token_pos();

	if	( !token_phrase("CREATE", TOK_SPL_WORD) )
	{
		return(0);
	}

	tmp=curr_token;

	if	(	(	token_phrase("DBA PROCEDURE", TOK_SPL_WORD)
			||	token_phrase("DBA FUNCTION", TOK_SPL_WORD)
			||	token_phrase("PROCEDURE", TOK_SPL_WORD)
			||	token_phrase("FUNCTION", TOK_SPL_WORD)
			)
		&&	user_routine(1)
		)
	{
		tmp2=udr_name_token;
	}
	else
	{
		restore_token_pos(pos);
		return(0);
	}

	if	(	tokencmp("(") == 0
		&&	spl_param_list()
		&&	tokencmp(")") == 0
		)
	{
		if	( spl_returning() )
		{
			/* nothing */
		}

		if	( spl_specific_name() )
		{
			tmp2=curr_token;	/* set #name to the specific-name */
		}

		add_udr(tmp, tmp2);
	}
	else
	{
		restore_token_pos(pos);
		return(0);
	}

	if	( token_phrase(";", TOK_SPL_WORD) ) { /*nothing*/ }

	pos2=get_token_pos();

	if	(	token_phrase("WITH (", TOK_SPL_WORD)
		&&	spl_modifier_list()
		&&	token_phrase(")", TOK_SPL_WORD)
		)
	{ /* nothing */ }
	else
	{
		restore_token_pos(pos2);
	}

	if	(	ext_routine_ref()
		||	spl_statement_block()
		)
	{
		/* nothing */
	}
	else
	{
		restore_token_pos(pos);
		return(0);
	}

	if	(	token_phrase("END PROCEDURE", TOK_SPL_WORD)
		||	token_phrase("END FUNCTION", TOK_SPL_WORD)
		)
	{
		spl_document();
	}

	return(1);
}

int	execute_procedure()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("EXECUTE PROCEDURE", TOK_SPL_WORD)
			||	token_phrase("EXECUTE FUNCTION", TOK_SPL_WORD)
			)
		&&	(	function_expression()
			||	identifier()
			)
		&&	(	into_varlist()
			||	1
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	alter_udr()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	(	(	token_phrase("ALTER SPECIFIC ROUTINE", TOK_SQL_WORD)
					||	token_phrase("ALTER SPECIFIC FUNCTION", TOK_SQL_WORD)
					||	token_phrase("ALTER SPECIFIC PROCEDURE", TOK_SQL_WORD)
					)
				&&	spl_specific_name()
				)
			||	(	(	token_phrase("ALTER ROUTINE", TOK_SQL_WORD)
					||	token_phrase("ALTER FUNCTION", TOK_SQL_WORD)
					||	token_phrase("ALTER PROCEDURE", TOK_SQL_WORD)
					)
				&&	udr_prototype()
				)
			)
		&&	token_phrase("WITH (", TOK_SQL_WORD)
		&&	udr_with_list()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	udr_alter_with()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("MODIFY EXTERNAL NAME =", TOK_SQL_WORD)
			&&	so_filename()
			)
		||	(	(	token_phrase("ADD", TOK_SQL_WORD)
				||	token_phrase("MODIFY", TOK_SQL_WORD)
				)
			&&	spl_modifier()
			)
		||	(	token_phrase("DROP", TOK_SQL_WORD)
			&&	spl_modifier_drop()
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	udr_with_list()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	if	( !udr_alter_with() ) return(0);

	e=0;
	for (;;)
	{
		if	( !token_phrase(",", TOK_SQL_WORD) ) break;

		if	( !udr_alter_with() )
		{
			e=1;
			break;
		}
	}

	if	(e)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}


