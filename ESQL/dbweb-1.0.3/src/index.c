#include "index.h"

#include "table.h"
#include "owner.h"
#include "identifier.h"
#include "routine.h"
#include "literal.h"
#include "tabinfo.h"
#include "token.h"

int	create_index()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("CREATE UNIQUE CLUSTER INDEX", TOK_SQL_WORD)
			||	token_phrase("CREATE DISTINCT CLUSTER INDEX", TOK_SQL_WORD)
			||	token_phrase("CREATE UNIQUE INDEX", TOK_SQL_WORD)
			||	token_phrase("CREATE DISTINCT INDEX", TOK_SQL_WORD)
			||	token_phrase("CREATE INDEX", TOK_SQL_WORD)
			)
		&&	indexname(1)
		&&	token_phrase("ON", TOK_SQL_WORD)
		&&	tablename(1)
		&&	index_key_spec()
		)
	{
		access_method();
		fill_factor();
		storage_options();
		index_modes();

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}


int	owner_idxname()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	reset_dbweb_info();

	if	( owner()
		&& tokencmp(".") == 0
		&& tabname() )
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int idxname()
{
	reset_dbweb_info();

	if	( tabname() )
	{
		set_tabname(curr_token->token);
		return(1);
	}

	return(0);
}

int	indexname(int set_href)
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	owner_idxname()
		||	idxname() )
	{
		if	(set_href)
		{
			set_curr_href(
						get_dbweb_id(),
						get_dbserver(),
						get_dbname(),
						"s",
						get_tabname(),	/* the index name */
						"Show index columns"
						);
		}

		return(1);
	}

	return(0);
}

int	index_key_spec()
{
	tok_pos_t	pos;
	int			f;

	pos=get_token_pos();

	if	( tokencmp("(") != 0 )
	{
		return(0);
	}

	f=0;

	for (;;)
	{
		if	(	(	routine(1)
				&&	tokencmp("(") == 0
				&&	identifier_list()
				&&	tokencmp(")") == 0
				)
			||	identifier()
			)
		{
			f=1;

			op_class();
			direction();
		}

		if	( tokencmp(",") == 0 ) continue;

		break;
	}

	if	( !f || tokencmp(")") != 0 )
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

void op_class()
{
	int		dummy;

	dummy=identifier();
}

void direction()
{
	if	(	token_phrase("ASC", TOK_SQL_WORD)
		||	token_phrase("DESC", TOK_SQL_WORD)
		)
	{}
}

void fill_factor()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("FILLFACTOR", TOK_SQL_WORD)
		&&	lit_integer()
		)
	{}
	else
		restore_token_pos(pos);
}

void	index_modes()
{
	if	(	token_phrase("DISABLED", TOK_SQL_WORD)
		||	token_phrase("ENABLED", TOK_SQL_WORD)
		||	token_phrase("FILTERING WITHOUT ERROR", TOK_SQL_WORD)
		||	token_phrase("FILTERING WITH ERROR", TOK_SQL_WORD)
		||	token_phrase("FILTERING", TOK_SQL_WORD)
		)
	{}
}

int	alter_index()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("ALTER INDEX", TOK_SQL_WORD)
		&&	indexname(1)
		&&	(	token_phrase("TO NOT CLUSTER", TOK_SQL_WORD)
			||	token_phrase("TO CLUSTER", TOK_SQL_WORD)
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
