#include "drop.h"

#include "token.h"

#include "datatype.h"
#include "database.h"
#include "spl.h"
#include "routine.h"
#include "index.h"
#include "identifier.h"
#include "table.h"
#include "trigger.h"


int	drop()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	( !token_phrase("DROP", TOK_SQL_WORD) ) return(0);

	if	(	drop_cast()
		||	drop_database()
		||	drop_udr()
		||	drop_index()
		||	drop_opclass()
		||	drop_role()
		||	drop_rowtype()
		||	drop_synonym()
		||	drop_table()
		||	drop_trigger()
		||	drop_type()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_cast()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("CAST (", TOK_SQL_WORD)
		&&	datatype()
		&&	token_phrase("AS", TOK_SQL_WORD)
		&&	datatype()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_database()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("DATABASE", TOK_SQL_WORD)
		&&	databasename()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_udr()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("SPECIFIC ROUTINE", TOK_SQL_WORD)
			||	token_phrase("SPECIFIC FUNCTION", TOK_SQL_WORD)
			||	token_phrase("SPECIFIC PROCEDURE", TOK_SQL_WORD)
			)
		&&	spl_specific_name()
		)
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	(	token_phrase("ROUTINE", TOK_SQL_WORD)
			||	token_phrase("FUNCTION", TOK_SQL_WORD)
			||	token_phrase("PROCEDURE", TOK_SQL_WORD)
			)
		&&	udr_prototype()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_index()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("INDEX", TOK_SQL_WORD)
		&&	indexname(1)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_opclass()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("OPCLASS", TOK_SQL_WORD)
		&&	identifier()
		&&	token_phrase("RESTRICT", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_role()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("ROLE", TOK_SQL_WORD)
		&&	identifier()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_rowtype()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("ROW TYPE", TOK_SQL_WORD)
		&&	datatype()
		&&	token_phrase("RESTRICT", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_synonym()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("SYNONYM", TOK_SQL_WORD)
		&&	tablename(1)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_table()	/* or view */
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("TABLE", TOK_SQL_WORD)
			||	token_phrase("VIEW", TOK_SQL_WORD)
			)
		&&	tablename(1)
		&&	(	token_phrase("RESTRICT", TOK_SQL_WORD)
			||	token_phrase("CASCADE", TOK_SQL_WORD)
			||	1
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_trigger()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("TRIGGER", TOK_SQL_WORD)
		&&	trigger_name()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	drop_type()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("TYPE", TOK_SQL_WORD)
		&&	datatype()
		&&	token_phrase("RESTRICT", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
