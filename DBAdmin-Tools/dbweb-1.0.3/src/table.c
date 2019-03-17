#include "table.h"

#include "tabinfo.h"
#include "token.h"
#include "identifier.h"
#include "esqlc.h"
#include "database.h"
#include "owner.h"
#include "alias.h"
#include "collection.h"
#include "datatype.h"
#include "expression.h"
#include "literal.h"
#include "routine.h"
#include "condition.h"
#include "dbspace.h"
#include "select.h"
#include "alias_info.h"
#include "fragment.h"

#include <stdlib.h>
#include <stdio.h>
#include <assert.h>

int	db_owner_tabname()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	reset_dbweb_info();

	if	( databasename()
		&& tokencmp(":") == 0
		&& owner()
		&& tokencmp(".") == 0
		&& tabname() )
	{
		return(1);
	}

	restore_token_pos(pos);

	return(0);
}

int	db_tabname()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	reset_dbweb_info();

	if	( databasename()
		&& tokencmp(":") == 0
		&& tabname() )
	{
		return(1);
	}

	restore_token_pos(pos);
		
	return(0);
}

int	owner_tabname()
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

int tabname()
{
	if	( identifier() )
	{
		set_tabname(curr_token->token);
		return(1);
	}

	return(0);
}

int	tablename_clause(int set_href)
{
	tok_pos_t	pos;
	int			dummy;

	pos=get_token_pos();

	if	( collection_derived_table() )
		return(1);

	if	( tokencasecmp("ONLY") == 0 )
	{
		set_curr_token("ONLY", TOK_SQL_WORD);

		if	( tokencmp("(") == 0
			&& tablename(set_href)
			&& tokencmp(")") == 0 )
		{
			dummy=as_alias();
			return(1);
		}
		else
		{
			restore_token_pos(pos);
			return(0);
		}
	}

	restore_token_pos(pos);

	if	( tokencasecmp("OUTER") == 0 )
	{
		set_curr_token("OUTER", TOK_SQL_WORD);

		if	( tokencmp("(") == 0
			&& tablename_list(set_href)
			&& tokencmp(")") == 0 )
				return(1);
	}

	restore_token_pos(pos);

	if	( tokencasecmp("OUTER") == 0 )
	{
		set_curr_token("OUTER", TOK_SQL_WORD);

		if	( tablename_list(set_href) )
				return(1);
	}

	restore_token_pos(pos);

	if	( tablename(set_href) )
	{
		dummy=as_alias();
		return(1);
	}

	return(0);
}

int	collection_derived_table()
{
	tok_pos_t	pos;
	int			dummy;

	pos=get_token_pos();

	if	( !token_phrase("TABLE", TOK_SQL_WORD) )
	{
		return(0);
	}

	reset_dbweb_info();
	set_collection_derived();

	if	( tokencmp("(") == 0 )
	{
		if	(	derived_collection()
			||	identifier()
		)
		/* was: esqlc_var() || derived_collection() ) */
		{
			if	( tokencmp(")") == 0 )
			{
				dummy=as_table_column();
				return(1);
			}
		}
	}

	restore_token_pos(pos);

	return(0);
}

int	tablename_list(int set_href)
{
	tok_pos_t	pos;
	int			r;

	pos=get_token_pos();

	if	( !tablename_clause(set_href) )
	{
		restore_token_pos(pos);
		return(0);
	}

	r=1;

	for (;;)
	{
		pos=get_token_pos();
		r=1;

		if	( tokencmp(",") != 0 ) break;

		if	( !tablename_clause(set_href) )
		{
			r=0;
			restore_token_pos(pos);
			break;
		}
	}

	return(r);
}

int	tablename(int set_href)
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( db_owner_tabname()
		|| db_tabname()
		|| owner_tabname()
		|| tabname() )
	{
		if	(set_href)
		{
			if	( known_table(get_tabname()) )
			{
				curr_token->href=(char*) malloc(sizeof(char) * 512);
				assert(curr_token->href != (char*) NULL);
				sprintf(curr_token->href,
						"<a href=\"#%s\">%s</a>",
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
							"c",
							get_tabname(),
							"Show table columns"
							);
			}
		}

		return(1);
	}

	return(0);
}

int	create_table()
{
	tok_pos_t	pos;
	token_t		*tmp;

	pos=get_token_pos();

	if	(	!token_phrase("CREATE", TOK_SQL_WORD) )
	{
		return(0);
	}

	tmp=curr_token;

	if	(	(	token_phrase("TEMP TABLE", TOK_SQL_WORD)
			&&	tablename(0)	/* don't try to drill down on temp tables ! */
			)
		||	(token_phrase("TABLE", TOK_SQL_WORD)
			&&	tablename(1)
			)
		)
	{
		add_table(tmp, curr_token);
	}
	else
	{
		restore_token_pos(pos);
		return(0);
	}

	if	(	token_phrase("OF TYPE", TOK_SQL_WORD)
		&&	datatype()
		)
	{
		if	(	token_phrase("(", TOK_SQL_WORD)
			&&	multi_col_constr()
			&&	token_phrase(")", TOK_SQL_WORD)
			)
		{}

		table_options();

		return(1);
	}
	else
	{
		if	(	tokencmp("(") == 0
			&&	col_def_list()
			&&	tokencmp(")") == 0
			)
		{
			table_options();

			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

void	table_options()
{
	int	dummy;
	
	dummy=token_phrase("WITH NO LOG", TOK_SQL_WORD);
	dummy=token_phrase("WITH CRCOLS", TOK_SQL_WORD);

	storage_options();
	lockmode_options();
	access_method();
}

void	access_method()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("USING", TOK_SQL_WORD)
		&&	( token_phrase("BTREE", TOK_SQL_WORD) || user_routine(0) )
		)
	{
		for	(;;)
		{
			if	(	tokencmp ("(") == 0
				&&	identifier_list()
				)
			{
				if	(	tokencmp("=") == 0
					&&	lit_string()
					)
				{}

				if	( tokencmp(")") != 0 )
				{
					restore_token_pos(pos);
					return;
				}
			}

			if	( tokencmp(",") != 0 ) break;
		}
	}
}

void	lockmode_options()
{
	if	(	token_phrase("LOCK MODE PAGE", TOK_SQL_WORD)
		||	token_phrase("LOCK MODE ROW", TOK_SQL_WORD)
		||	token_phrase("LOCK_MODE TABLE", TOK_SQL_WORD)
		)
	{}
}

void	storage_options()
{
	int	dummy;

	if	(	fragment_by()
		||	( token_phrase("IN", TOK_SQL_WORD) && dbspace() )
		)
	{}

	dummy=put_options();
	extent_options();
}

void extent_options()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("EXTENT SIZE", TOK_SQL_WORD)
		&&	lit_integer()
		)
	{
		pos=get_token_pos();
	}
	else
	{
		restore_token_pos(pos);
	}

	if	(	token_phrase("NEXT SIZE", TOK_SQL_WORD)
		&&	lit_integer()
		)
	{}
	else
	{
		restore_token_pos(pos);
	}
}

int put_options()
{
	tok_pos_t	pos;
	int			f;

	pos=get_token_pos();

	if	( !token_phrase("PUT", TOK_SQL_WORD) )
	{
		return(0);
	}

	f=0;

	for (;;)
	{
		if	(	identifier()
			&&	token_phrase("IN", TOK_SQL_WORD)
			&&	tokencmp("(") == 0
			&&	identifier_list()
			&&	tokencmp(")") == 0
			)
		{
			f=1;
		}

		if	( tokencmp("(") == 0 )
		{
			for	(;;)
			{
				if	(	token_phrase("NO KEEP ACCESS TIME", TOK_SQL_WORD)
					||	token_phrase("KEEP ACCESS TIME", TOK_SQL_WORD)
					||	token_phrase("HIGH INTEG", TOK_SQL_WORD)
					||	token_phrase("NO LOG", TOK_SQL_WORD)
					||	token_phrase("LOG", TOK_SQL_WORD)
					||	(	token_phrase("EXTENT SIZE", TOK_SQL_WORD)
						&&	lit_integer()
						)
					)
				{}

				if	( tokencmp(",") != 0 ) break;
			}

			if	( tokencmp(")") != 0 )
			{
				restore_token_pos(pos);
				return(0);
			}
		}

		if	( tokencmp(",") != 0 ) break;
	}

	if	(!f)
	{
		restore_token_pos(pos);
		return(0);
	}
	
	return(1);
}

int col_def_list()
{
	int	dummy;

	if	( !column_definition() )
	{
		return(0);
	}

	for	(;;)
	{
		if	( tokencmp(",") != 0 ) break;

		if	( multi_col_constr() ) break;

		dummy=column_definition();
	}

	return(1);
}

int	column_definition()
{
	tok_pos_t	pos;
	int			dummy;

	pos=get_token_pos();

	if	( identifier() && datatype() )
	{
		dummy=col_default();
		single_col_constr();

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	col_default()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( token_phrase("DEFAULT", TOK_SQL_WORD) && expression() )
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

void	single_col_constr()
{
	if	( token_phrase("NOT NULL", TOK_SQL_WORD) )
	{
		constraint_definition();	
	}

	for (;;)
	{
		if	(	token_phrase("UNIQUE", TOK_SQL_WORD)
			||	token_phrase("DISTINCT", TOK_SQL_WORD)
			||	token_phrase("PRIMARY KEY", TOK_SQL_WORD)
			||	references()
			||	check()
			)
		{
			constraint_definition();
			continue;
		}

		break;
	}
}

void	constraint_definition()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("CONSTRAINT", TOK_SQL_WORD)
		&&	tablename(0)	/* well, contraint-name */
		)
	{}
	else
		restore_token_pos(pos);

	if	(	token_phrase("DISABLED", TOK_SQL_WORD)
		||	token_phrase("ENABLED", TOK_SQL_WORD)
		||	token_phrase("FILTERING WITHOUT ERROR", TOK_SQL_WORD)
		||	token_phrase("FILTERING WITH ERROR", TOK_SQL_WORD)
		||	token_phrase("FILTERING", TOK_SQL_WORD)
		)
	{}
}

int	references()
{
	tok_pos_t	pos, tmp;
	int			dummy;

	pos=get_token_pos();

	if		(	token_phrase("REFERENCES", TOK_SQL_WORD)
			&&	tablename(1)
			)
	{
		tmp=get_token_pos();

		if	(	(	token_phrase("(", TOK_SQL_WORD)
				&&	identifier_list()
				&&	token_phrase(")", TOK_SQL_WORD)
				)
			||	1
			)
		{
			/* nothing */
		}

		dummy=token_phrase("ON DELETE CASCADE", TOK_SQL_WORD);

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	check()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("CHECK", TOK_SQL_WORD)
		&&	tokencmp("(") == 0
		&&	condition()
		&&	tokencmp(")") == 0
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	multi_col_constr()
{
	tok_pos_t	pos;
	int			f;

	f=0;

	for	(;;)
	{
		pos=get_token_pos();

		if	(	(	token_phrase("UNIQUE", TOK_SQL_WORD)
				||	token_phrase("DISTINCT", TOK_SQL_WORD)
				||	token_phrase("PRIMARY KEY", TOK_SQL_WORD)
				)
			&&	token_phrase("(", TOK_SQL_WORD)
			&&	identifier_list()
			&&	token_phrase(")", TOK_SQL_WORD)
			)
		{
			f=1;
			constraint_definition();

			if	( token_phrase(",", TOK_SQL_WORD) ) continue;
		}

		if	(	token_phrase("FOREIGN KEY", TOK_SQL_WORD)
			&&	token_phrase("(", TOK_SQL_WORD)
			&&	identifier_list()
			&&	token_phrase(")", TOK_SQL_WORD)
			&&	references()
			)
		{
			f=1;
			constraint_definition();

			if	( tokencmp(",") == 0 ) continue;
		}

		if	( check() )
		{
			f=1;
			constraint_definition();

			if	( tokencmp(",") == 0 ) continue;
		}

		break;
	}

	if	(!f)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	rename_table()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("RENAME TABLE", TOK_SQL_WORD)
		&&	tablename(1)
		&&	token_phrase("TO", TOK_SQL_WORD)
		&&	tablename(1)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	rename_column()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("RENAME COLUMN", TOK_SQL_WORD)
		&&	tablename(1)
		&&	token_phrase(".", TOK_SQL_WORD)
		&&	identifier()
		&&	token_phrase("TO", TOK_SQL_WORD)
		&&	identifier()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	alter_table()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("ALTER TABLE", TOK_SQL_WORD)
		&&	tablename(1)
		&&	(	basic_table_options()
			||	usage_type_options()
			||	typed_table_options()
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	basic_table_options()
{
	tok_pos_t	pos;
	int			e;

	if	(	token_phrase("ADD ROWIDS", TOK_SQL_WORD)
		||	token_phrase("DROP ROWIDS", TOK_SQL_WORD)
		||	token_phrase("ADD CRCOLS", TOK_SQL_WORD)
		||	token_phrase("DROP CRCOLS", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	e=1;
	pos=get_token_pos();

	for	(;;)
	{
		if	(	add_constraint()
			||	drop_constraint()
			||	alter_column()
			||	drop_column()
			||	(	token_phrase("MODIFY NEXT SIZE", TOK_SQL_WORD)
				&&	expression()
				)
			||	token_phrase("LOCK MODE ( PAGE )", TOK_SQL_WORD)
			||	token_phrase("LOCK MODE ( ROW )", TOK_SQL_WORD)
			||	token_phrase("LOCK MODE ( TABLE )", TOK_XPS_WORD)
			||	( token_phrase("ADD TYPE", TOK_SQL_WORD) && datatype() )
			||	put_options() /* x */
			)
		{
			e=0;
		}
		else
		{
			e=1;
			break;
		}

		if	( !token_phrase(",", TOK_SQL_WORD) ) break;
	}

	if	(e)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	drop_constraint()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("DROP CONSTRAINT", TOK_SQL_WORD)
		&&	(	tablename(0)
			||	(	token_phrase("(", TOK_SQL_WORD)
				&&	tablename_list(0)
				&&	token_phrase(")", TOK_SQL_WORD)
				)
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	add_constraint()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("ADD CONSTRAINT", TOK_SQL_WORD)
		&&	(	(	token_phrase("(", TOK_SQL_WORD)
				&&	multi_col_constr()
				&&	token_phrase(")", TOK_SQL_WORD)
				)
			||	multi_col_constr()
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int drop_column()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("DROP", TOK_SQL_WORD)
		&&	(	identifier()
			||	(	token_phrase("(", TOK_SQL_WORD)
				&&	identifier_list()
				&&	token_phrase(")", TOK_SQL_WORD)
				)
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int alter_column()		/* ADD | MODIFY */
{
	tok_pos_t	pos;
	int			add, e;

	pos=get_token_pos();

	add=-1;

	if	( token_phrase("ADD", TOK_SQL_WORD) ) add=1;
	if	( token_phrase("MODIFY", TOK_SQL_WORD) ) add=0;

	if	( add == -1 )
	{
		return(0);
	}

	if	(	column_definition()
		&&	(	(	add
				&&	token_phrase("BEFORE", TOK_SQL_WORD)
				&&	identifier()
				)
			||	1
			)
		)
	{
		return(1);
	}

	if	( token_phrase("(", TOK_SQL_WORD) )
	{
		e=0;

		for	(;;)
		{
			if	(	column_definition()
				&&	(	(	add
						&&	token_phrase("BEFORE", TOK_SQL_WORD)
						&&	identifier()
						)
					||	1
					)
				)
			{
				/* okay */
			}
			else
			{
				e=1;
				break;
			}

			if	( !token_phrase(",", TOK_SQL_WORD) ) break;
		}

		if	(	!e
			&&	token_phrase(")", TOK_SQL_WORD)
			)
		{
			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	usage_type_options()
{
	if	(	token_phrase("TYPE ( RAW )", TOK_XPS_WORD)
		||	token_phrase("TYPE ( STATIC )", TOK_XPS_WORD)
		||	token_phrase("TYPE ( OPERATIONAL )", TOK_XPS_WORD)
		||	token_phrase("TYPE ( STANDARD )", TOK_XPS_WORD)
		)
	{
		return(1);
	}

	return(0);
}

int	typed_table_options()
{
	tok_pos_t	pos;
	int			e;

	e=1;
	pos=get_token_pos();

	for	(;;)
	{
		if	(	token_phrase("DROP TYPE", TOK_SQL_WORD)
			||	add_constraint()
			||	drop_constraint()
			||	(	token_phrase("MODIFY NEXT SIZE", TOK_SQL_WORD)
				&&	expression()
				)
			||	token_phrase("LOCK MODE ( PAGE )", TOK_SQL_WORD)
			||	token_phrase("LOCK MODE ( ROW )", TOK_SQL_WORD)
			||	token_phrase("LOCK MODE ( TABLE )", TOK_XPS_WORD)
			)
		{
			e=0;
		}
		else
		{
			e=1;
			break;
		}

		if	( token_phrase(",", TOK_SQL_WORD) ) break;
	}

	if	(e)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}
