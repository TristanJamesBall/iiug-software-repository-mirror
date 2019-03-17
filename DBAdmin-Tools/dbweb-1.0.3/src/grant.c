#include "grant.h"

#include "token.h"
#include "table.h"
#include "identifier.h"
#include "datatype.h"
#include "routine.h"

int	revoke()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("REVOKE", TOK_SQL_WORD)
		&&	(	database_privilege()
			||	udr_privilege()
			||	table_privilege()
			||	lang_privilege()
			||	type_privilege()
			||	role_privilege()
			)
		&&	token_phrase("FROM", TOK_SQL_WORD)
		&&	user_list()	/* could be a role - can't tell */
		)
	{
		if	(	token_phrase("CASCADE", TOK_SQL_WORD)
			||	token_phrase("RESTRICT", TOK_SQL_WORD) )
		{}

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	grant()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("GRANT", TOK_SQL_WORD)
		&&	(	database_privilege()
			||	udr_privilege()
			||	table_privilege()
			||	lang_privilege()
			||	type_privilege()
			||	role_privilege()
			)
		&&	token_phrase("TO", TOK_SQL_WORD)
		&&	user_list()	/* could be a role - can't tell */
		)
	{
		if	(	token_phrase("WITH GRANT OPTION", TOK_SQL_WORD) )
		{}

		if	(	token_phrase("AS", TOK_SQL_WORD)
			&&	( quoted_identifier() || identifier() )
			)
		{}

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	database_privilege()
{
	tok_pos_t	pos;
	char		*plist[]={"CONNECT", "RESOURCE", "DBA"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(plist)/sizeof(char*);

	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(plist[i], TOK_SQL_WORD) )
		{
			f=1;
			break;
		}
	}

	if	(!f)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	table_privilege()
{
	tok_pos_t	pos;
	char		*plist[]={"ALL PRIVILEGES", "ALL", \
						"INSERT", "DELETE", "SELECT", "UPDATE", \
						"INDEX", "ALTER", "REFERENCES", "UNDER"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(plist)/sizeof(char*);

	f=0;

	for	(;;)
	{
		for	(i=0;i<n;i++)
		{
			if	( token_phrase(plist[i], TOK_SQL_WORD) )
			{
				f=1;
				break;
			}
		}

		if	(!f) break;

		if	( tokencmp(",") != 0 ) break;
	}

	if	(!f)
	{
		restore_token_pos(pos);
		return(0);
	}

	if	(	token_phrase("ON", TOK_SQL_WORD)
		&&	!token_phrase("TYPE", TOK_UNKNOWN) /* re: type_privilege() */
		&&	tablename(1) )
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	user_list()
{
	tok_pos_t	pos;
	int			f;

	if	( token_phrase("PUBLIC", TOK_SQL_WORD) )
	{
		return(1);
	}

	pos=get_token_pos();

	f=0;

	for	(;;)
	{
		if	( quoted_identifier() || identifier() ) f=1;

		if	( tokencmp(",") == 0 ) continue;

		break;
	}

	if	(!f)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	type_privilege()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("USAGE ON TYPE", TOK_SQL_WORD)
			||	token_phrase("UNDER ON TYPE", TOK_SQL_WORD)
			)
		&&	namedrow_dtype() /* covers distinct and opaque */
		)
	{
		return(1);
	}
	
	restore_token_pos(pos);
	return(0);
}

int	udr_privilege()
{
	tok_pos_t	pos, tmp;

	pos=get_token_pos();

	if	( !token_phrase("EXECUTE ON", TOK_SQL_WORD) )
	{
		return(0);
	}

	tmp=get_token_pos();

	if	(	(	token_phrase("PROCEDURE", TOK_SQL_WORD)
			||	token_phrase("FUNCTION", TOK_SQL_WORD)
			||	token_phrase("ROUTINE", TOK_SQL_WORD)
			)
		&&	udr_prototype()
		)
	{
		return(1);
	}

	restore_token_pos(tmp);

	if	(	(	token_phrase("SPECIFIC PROCEDURE", TOK_SQL_WORD)
			||	token_phrase("SPECIFIC FUNCTION", TOK_SQL_WORD)
			||	token_phrase("SPECIFIC ROUTINE", TOK_SQL_WORD)
			||	1
			)
		&&	user_routine(0)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	lang_privilege()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("USAGE ON LANGUAGE C", TOK_SQL_WORD)
		||	token_phrase("USAGE ON LANGUAGE JAVA", TOK_SQL_WORD)
		||	token_phrase("USAGE ON LANGUAGE SPL", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	role_privilege()
{
	if	( quoted_identifier() ||identifier() )
	{
		return(1);
	}

	return(0);
}
