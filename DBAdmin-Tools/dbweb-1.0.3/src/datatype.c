#include "datatype.h"

#include "token.h"
#include "literal.h"
#include "identifier.h"
#include "owner.h"
#include "tabinfo.h"
#include "table.h"

#include <stdlib.h>
#include <stdio.h>
#include <assert.h>

#ifndef NULL
	#define NULL 0
#endif

int	datatype()
{
	if	(	builtin_datatype()
		||	complex_datatype() )
			return(1);

	return(0);
}

int	builtin_datatype()
{
	set_token_type(TOK_SQL_DATATYPE);

	if	(	char_datatype()
		||	num_datatype()
		||	blob_datatype()
		||	time_datatype() )
	{
		clear_token_type();
		return(1);
	}

	clear_token_type();

	if	( token_phrase("BOOLEAN", TOK_SQL_DATATYPE) )
	{
		return(1);
	}

	return(0);
}

int	char_datatype()
{
	tok_pos_t	pos;
	static char		*char_list[]
				={"CHARACTER VARYING", \
					"CHAR","CHARACTER","NCHAR", \
					"VARCHAR","NVARCHAR","LVARCHAR"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(char_list)/sizeof(char*);

	f=0;
	for	(i=0;i<n;i++)
	{
		if	( token_phrase(char_list[i], TOK_SQL_DATATYPE) )
		{
			f=1;
			break;
		}
	}

	if	(!f) return(0);

	if	(	tokencmp("(") == 0
		&&	lit_integer() )
	{
		if	(	tokencmp(",") == 0 )
		{
			if	( !lit_integer() )
			{
				restore_token_pos(pos);
				return(0);
			}
		}

		if	( tokencmp(")") == 0 )
			return(1);
	}

	return(1);
}

int	num_datatype()
{
	tok_pos_t	pos;
	static char		*num_list[]
					={"DECIMAL","DEC","NUMERIC","MONEY",
						"FLOAT", "DOUBLE PRECISION", "SMALLFLOAT", "REAL",
						"INTEGER","INT","SMALLINT","INT8","SERIAL","SERIAL8"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(num_list)/sizeof(char*);

	f=0;
	for	(i=0;i<n;i++)
	{
		if	( token_phrase(num_list[i], TOK_SQL_DATATYPE) )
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

	if	(	tokencmp("(") == 0
		&&	lit_integer() )
	{
		if	(	tokencmp(",") == 0
			&&	lit_integer() )
		{ /* fine */ }

		if	( tokencmp(")") != 0 )
		{
			restore_token_pos(pos);
			return(0);
		}
	}

	return(1);
}

int	blob_datatype()
{
	tok_pos_t	pos;
	static char		*blob_list[]={"TEXT", "BYTE", "CLOB", "BLOB"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(blob_list)/sizeof(char*);

	f=0;
	for	(i=0;i<n;i++)
	{
		if	( token_phrase(blob_list[i], TOK_SQL_DATATYPE) )
		{
			f=1;
			break;
		}
	}

	if	(!f) return(0);

	f=0;

	if	(	token_phrase("IN", TOK_SQL_WORD)
		&&	(	token_phrase("TABLE", TOK_SQL_WORD)
			||	lit_string()
			||	identifier()
			)
		)
	{
		f=1;
	}

	if	(f) return(1);

	restore_token_pos(pos);
	return(0);
}

int	time_datatype()
{
	tok_pos_t	pos;

	if	( token_phrase("DATE", TOK_SQL_DATATYPE) )
	{
		return(1);
	}

	pos=get_token_pos();

	if	( token_phrase("DATETIME", TOK_SQL_DATATYPE) )
	{
		if	( dtime_qual() )
				return(1);
		else
		{
			restore_token_pos(pos);
			return(0);
		}
	}

	if	( token_phrase("INTERVAL", TOK_SQL_DATATYPE) )
	{
		if	( interval_qual() )
				return(1);
		else
		{
			restore_token_pos(pos);
			return(0);
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	dtime_qual()
{
	tok_pos_t	pos;
	static char		*qual_list[]={"YEAR","MONTH","DAY","HOUR","MINUTE","SECOND","FRACTION"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(qual_list)/sizeof(char*);

	f=0;
	for	(i=0;i<n;i++)
	{
		if	( token_phrase(qual_list[i], TOK_SQL_DATATYPE) )
		{
			f=1;
			break;
		}
	}

	if	(!f)
		return(0);

	if	( !token_phrase("TO", TOK_SQL_DATATYPE) )
	{
		restore_token_pos(pos);
		return(0);
	}

	f=0;
	for	(i=0;i<n;i++)
	{
		if	( token_phrase(qual_list[i], TOK_SQL_DATATYPE) )
		{
			f=1;

			if	( strcmp(qual_list[i], "FRACTION") == 0 )
			{
				if	(	tokencmp("(") == 0 
					&&	lit_integer()
					&&	tokencmp(")") == 0 )
				{ /* fine */ }
				else
					f=0;
			}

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

int	interval_qual()
{
	tok_pos_t	pos;
	static char		*qual_list[]={"YEAR","MONTH","DAY","HOUR","MINUTE","SECOND","FRACTION"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(qual_list)/sizeof(char*);

	f=0;
	for	(i=0;i<n;i++)
	{
		if	( token_phrase(qual_list[i], TOK_SQL_WORD) )	/* ??? */
		{
			f=0;

			if	(	tokencmp("(") == 0 )
			{
				if	(	lit_integer()
					&&	tokencmp(")") == 0 )
				{ /* fine */ }
				else
					f=0;
			}

			break;
		}
	}

	if	(!f)
	{
		restore_token_pos(pos);
		return(0);
	}

	if	( !token_phrase("TO", TOK_SQL_WORD) )
	{
		restore_token_pos(pos);
		return(0);
	}

	f=0;
	for	(i=0;i<n;i++)
	{
		if	( token_phrase(qual_list[i], TOK_SQL_WORD) )
		{
			f=1;

			if	(	tokencmp("(") == 0 )
			{
				if	(	lit_integer()
					&&	tokencmp(")") == 0 )
				{ /* fine */ }
				else
					f=0;
			}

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

int	complex_datatype()
{
	if	(	unnamedrow_dtype()
		||	collection_dtype()
		||	namedrow_dtype() /* also: distinct/opaque */
		)
	{
			return(1);
	}
	
	return(0);
}

int	unnamedrow_dtype()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	if	( !token_phrase("ROW", TOK_SQL_DATATYPE) ) return(0);

	e=1;

	if	( tokencmp("(") == 0 )
	{
		e=0;

		for	(;;)
		{
			if	(	identifier()
				&&	datatype() )
			{
				if	( tokencmp(",") == 0 ) continue;

				break;
			}
			else
			{
				e=1;
				break;
			}
		}

		if	( !e &&	tokencmp(")") != 0 ) e=1;
	}

	if	(e)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	collection_dtype()
{
	tok_pos_t	pos;
	static char		*collections[]={"SET", "MULTISET", "LIST"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(collections)/sizeof(char*);

	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(collections[i], TOK_SQL_DATATYPE) )
		{
			f=1;
			break;
		}
	}

	if	(	f
		&&	token_phrase("(", TOK_SQL_DATATYPE)
		&&	datatype()
		&&	token_phrase("NOT NULL )", TOK_SQL_DATATYPE)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	dtime_unit()
{
	tok_pos_t	pos;
	static char		*dtime_list[]={"YEAR","MONTH","DAY","HOUR","MINUTE","SECOND","FRACTION"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(dtime_list)/sizeof(char*);

	f=0;
	for	(i=0;i<n;i++)
	{
		if	( token_phrase(dtime_list[i], TOK_SQL_WORD) )
		{
			f=0;
			break;
		}
	}

	if	(!f)
		return(0);

	return(1);
}

int	dtype_list()	/* can be null */
{
	for	(;;)
	{
		if	( datatype() )
		{
			if	( tokencmp(",") == 0 ) continue;
		}

		break;
	}

	return(1);
}

int	namedrow_dtype()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	owner_tabname()
		||	tabname()
		)
	{
		if	( known_rowtype(get_tabname()) )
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
						"x",
						get_tabname(),
						""
						);
		}

		return(1);
	}

	return(0);
}
