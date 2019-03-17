#include "expression.h"

#include "token.h"
#include "datatype.h"
#include "cast.h"
#include "column.h"
#include "literal.h"
#include "esqlc.h"
#include "alias.h"
#include "collection.h"
#include "identifier.h"
#include "routine.h"
#include "select.h"

#include <string.h>

int	expression()
{
	tok_pos_t	pos;
	static char	*concat_list[]={"+","-","*","/","||"};
	int			n, i;
	int			e;
	int			f;

	e=0;

	if	(	tokencmp("*") == 0 )
			return(1);

	if	(	tokencmp("+") == 0
		||	tokencmp("-") == 0 )
	{ /* fine, ignore it */ }

	if	(	token_phrase("ROWID", TOK_SQL_WORD) )
	{
		cast_expression2();
		return(1);
	}

	pos=get_token_pos();

	/*
	if	(	cast_expression()
		||	constant_expression()
		||	aggregate_expression()
		||	constructor_expression()
		||	function_expression()
		||	column_expression()
	*/

	if	(	cast_expression()
		||	aggregate_expression()
		||	constructor_expression()
		||	function_expression()
		||	column_expression()
		||	constant_expression()
		||	slv()
		||	esqlc_var()
		||	(	token_phrase("(", TOK_SQL_WORD)
			&&	(	expression()
				||	select_statement()
				)
			&&	token_phrase(")", TOK_SQL_WORD)
			)
		)
	{
		cast_expression2();

		e=1;

		n=sizeof(concat_list)/sizeof(char*);

		f=0;
		for	(i=0;i<n;i++)
		{
			if	( token_phrase(concat_list[i], TOK_SQL_WORD) )
			{
				f=1;
				break;
			}
		}

		if	(f) e=expression();
	}

	if	(!e)
		restore_token_pos(pos);

	return(e);
}

int	expression_list()
{
	tok_pos_t	pos;
	int			r;

	pos=get_token_pos();
	r=1;

	if	( !expression() ) return(0);

	for (;;)
	{
		if	( tokencmp(",") != 0 ) break;

		if	( !expression() )
		{
			r=0;
			break;
		}
	}

	if	( !r ) restore_token_pos(pos);

	return(r);
}

int	cast_expression() /* cast(...) */
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("CAST (", TOK_SQL_WORD)
		&&	expression()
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

int	column_expression()
{
	if	(	table_rowid()
		||	table_star()
		||	table_row_field()
		||	table_column()
		)
	{
		return(1);
	}

	return(0);
}

int	constant_expression()
{
	tok_pos_t	pos;
	static char	*key_words[]={"USER", "SITENAME", "DBSERVERNAME", "TODAY", "CURRENT", "NULL"};	/* NULL for spl DEFINE GLOBAL ... DEFAULT NULL */
	int			i,n;
	int			f;
	int			dummy;

	if	(	lit_string()
		||	lit_number()
		||	lit_datetime()
		||	lit_interval()
		||	derived_collection()
		)
	{
		if	(	token_phrase("UNITS", TOK_SQL_WORD)
			&&	dtime_unit()
			)
		{
			/* nothing */
		}

		return(1);
	}

	pos=get_token_pos();

	n=sizeof(key_words)/sizeof(char*);

	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(key_words[i], TOK_SQL_WORD) )
		{
			f=1;

			if	( strcmp(key_words[i], "CURRENT") == 0 )
				dummy=dtime_qual();

			break;
		}
	}

	if	(f) return(1);

	restore_token_pos(pos);
	return(0);
}

int	constructor_expression()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	if	( !token_phrase("ROW", TOK_SQL_WORD) ) return(0);

	e=1;

	if	( tokencmp("(") == 0 )
	{
		e=0;

		for	(;;)
		{
			if	( !expression() )
			{
				e=1;
				break;
			}

			if	( tokencmp(",") == 0 ) continue;

			break;
		}

		if	( !e && tokencmp(")") != 0 ) e=1;
	}

	if	( e )
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	aggregate_expression()
{
	tok_pos_t	pos, tmp;
	static char	*aggr_list[]={"COUNT", "AVG", "MAX", "MIN", "SUM", "RANGE", "STDEV", "VARIANCE"};
	static char	*qual_list[]={"ALL", "DISTINCT", "UNIQUE"};
	int			n, i;
	int			f;

	pos=get_token_pos();

	n=sizeof(aggr_list)/sizeof(char*);

	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(aggr_list[i], TOK_SQL_WORD) )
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

	if	( tokencmp("(") != 0 )
	{
		restore_token_pos(pos);
		return(0);
	}

	n=sizeof(qual_list)/sizeof(char*);

	tmp=get_token_pos();

	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(qual_list[i], TOK_SQL_WORD) )
		{
			f=1;
			break;
		}
	}
		
	if	(!f) restore_token_pos(tmp);

	if	( !expression() )
	{
		restore_token_pos(pos);
		return(0);
	}

	if	( tokencmp(")") != 0 )
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	function_expression()
{
	if	(	algebraic_fn()
		||	dbinfo_fn()
		||	misc_fn()	/* builtins that take a single <expression> */
		||	length_fn()
		||	so_fn()
		||	blob_fn()
		||	time_fn()
		||	trim_fn()
		||	substring_fn()
		||	substr_fn()
		||	replace_fn()
		||	pad_fn()
		||	newline_fn()
		||	userdef_fn()
		)
				return(1);

	return(0);
}

int	algebraic_fn()
{
	tok_pos_t	pos;
	static char	*fn_list[]={"ABS", "MOD", "POW", "ROOT", "ROUND", "SQRT", "TRUNC"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(fn_list)/sizeof(char*);

	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(fn_list[i], TOK_SQL_WORD) )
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

	if	( tokencmp("(") != 0 )
	{
		restore_token_pos(pos);
		return(0);
	}

	if	( !expression() )
	{
		restore_token_pos(pos);
		return(0);
	}

	if	( tokencmp(",") == 0 )
	{
		if	( !expression() )
		{
			restore_token_pos(pos);
			return(0);
		}
	}

	if	( tokencmp(")") != 0 )
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	dbinfo_fn()
{
	tok_pos_t	pos;

	if	(	token_phrase("DBINFO ( ' sqlca . sqlerrd1 ' )", TOK_SQL_WORD)
		||	token_phrase("DBINFO ( ' sqlca . sqlerrd2 ' )", TOK_SQL_WORD)
		||	token_phrase("DBINFO ( ' sessionid ' )", TOK_SQL_WORD)
		||	token_phrase("DBINFO ( ' dbhostname ' )", TOK_SQL_WORD)
		||	token_phrase("DBINFO ( ' UTC_CURRENT ' )", TOK_SQL_WORD)
		||	token_phrase("DBINFO ( ' serial8 ' )", TOK_SQL_WORD) )
				return(1);

	pos=get_token_pos();

	if	(	(	token_phrase("DBINFO ( ' dbspace ' ,", TOK_SQL_WORD)
			||	token_phrase("DBINFO ( ' version ' ,", TOK_SQL_WORD)
			||	token_phrase("DBINFO ( ' UTC_TO_DATETIME ' ,", TOK_SQL_WORD)
			)
		&&	(	lit_number()
			||	expression()
			)
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	misc_fn()	/* all these take a single <expression> */
{
	tok_pos_t	pos;
	static char	*fn_list[]={"CARDINALITY", \
							"EXP", "LOGN", "LOG10", \
							"HEX", \
							"DATE", "DAY", "MONTH", "YEAR", "WEEKDAY", \
							"COS", "SIN", "TAN", "ACOS", "ASIN", "ATAN", \
							"UPPER", "LOWER", "INITCAP"};

	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(fn_list)/sizeof(char*);
	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(fn_list[i], TOK_SQL_WORD) )
		{
			f=1;
			break;
		}
	}

	if	(!f) return(0);

	if	(	tokencmp("(") == 0
		&&	expression()
		&&	tokencmp(")") == 0 )
				return(1);

	restore_token_pos(pos);
	return(0);
}

int	length_fn()
{
	tok_pos_t	pos;
	static char	*fn_list[]={"LENGTH", \
							"CHAR_LENGTH", \
							"CHARACTER_LENGTH", \
							"OCTET_LENGTH"};

	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(fn_list)/sizeof(char*);
	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(fn_list[i], TOK_SQL_WORD) )
		{
			f=1;
			break;
		}
	}

	if	(!f) return(0);

	if	(	tokencmp("(") == 0
		&&	( expression() || table_column() )
		&&	tokencmp(")") == 0 )
				return(1);

	restore_token_pos(pos);
	return(0);
}

int	so_fn()
{
	tok_pos_t	pos;
	static char	*fn_list[]={"IFX_RELOAD_MODULE", "IFX_REPLACE_MODULE"};

	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(fn_list)/sizeof(char*);
	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(fn_list[i], TOK_SQL_WORD) )
		{
			f=1;
			break;
		}
	}

	if	(!f) return(0);

	if	(	tokencmp("(") == 0
		&&	lit_string()
		&&	tokencmp(",") == 0
		&&	lit_string() )
	{
		if	(	!i							/* ifx_reload_module */
			||	(	i						/* ifx_replace_module */
					&&	tokencmp(",") == 0
					&&	lit_string()
				)
			)
		{
			if	( tokencmp(")") == 0 ) return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	blob_fn()
{
	tok_pos_t	pos;
	static char	*fn_list[]={"FILETOBLOB", "FILETOCLOB", \
								"LOCTOFILE", "LOCTOCOPY"};
	int			i, n;
	int			f;

	pos=get_token_pos();

	n=sizeof(fn_list)/sizeof(char*);
	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(fn_list[i], TOK_SQL_WORD) )
		{
			f=1;
			break;
		}
	}

	if	(!f) return(0);

	if	(	tokencmp("(") != 0 )
	{
		restore_token_pos(pos);
		return(0);
	}

	if	( i==0 || i==1 )				/*  filetoblob, filetoclob */
	{
		if	(	lit_string()
			&&	tokencmp(",") == 0
			&&	lit_string()
			&&	(	(	tokencmp(",") == 0 
					&&	identifier()
					&&	tokencmp(",") == 0
					&&	identifier()
					&&	tokencmp(")") == 0
					)
				||	tokencmp(")") == 0
				)
			)
				return(1);
	}

	if	( i==2 )					/* loctofile */
	{
		if	(	identifier()
			&&	tokencmp(",") == 0
			&&	lit_string()
			&&	tokencmp(",") == 0
			&&	lit_string()
			&&	tokencmp(")") == 0
			)
				return(1);
	}

	if	( i==3 )					/* loctocopy */
	{
		if	(	identifier()
			&&	tokencmp(",") == 0
			&&	identifier()
			&&	tokencmp(",") == 0
			&&	identifier()
			&&	tokencmp(")") == 0
			)
				return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	time_fn()
{
	tok_pos_t	pos, tmp;

	pos=get_token_pos();

	if	( token_phrase("EXTEND", TOK_SQL_WORD) )
	{
		tmp=get_token_pos();

		if	(	tokencmp("(") == 0
			&&	expression()
			&&	tokencmp(")") == 0 )
				return(1);

		restore_token_pos(tmp);
		
		if	(	tokencmp("(") == 0
			&&	expression()
			&&	tokencmp(",") == 0
			&&	dtime_qual()
			&&	tokencmp(")") == 0 )
					return(1);
	}

	restore_token_pos(pos);

	if	(	(	token_phrase("MDY (", TOK_SQL_WORD)
			||	token_phrase("TO_CHAR (", TOK_SQL_WORD)
			||	token_phrase("TO_DATE (", TOK_SQL_WORD)
			)
		&&	expression_list()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	trim_fn()
{
	tok_pos_t	pos, tmp;
	static char	*trim_list[]={"LEADING", "TRAILING", "BOTH"};
	int			i, n;
	int			f, dummy;

	pos=get_token_pos();

	if	( !token_phrase("TRIM (", TOK_SQL_WORD) ) return(0);

	n=sizeof(trim_list)/sizeof(char*);
	f=0;

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(trim_list[i], TOK_SQL_WORD) )
		{
			f=1;
			break;
		}
	}

	if	(f)
	{
		dummy=lit_string();

		if	( !token_phrase("FROM", TOK_SQL_WORD) )
		{
			restore_token_pos(pos);
			return(0);
		}
	}
	else
	{
		tmp=get_token_pos();

		if	(	lit_string()
			&&	token_phrase("FROM", TOK_SQL_WORD)
			)
		{ /* nothing */ }
		else
			restore_token_pos(tmp);
	}

	if	(	expression()			/* manual says "quoted-string" ! */
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	substring_fn()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("SUBSTRING (", TOK_SQL_WORD)
		&&	expression()
		&&	token_phrase("FROM", TOK_SQL_WORD)
		&&	lit_integer()
		&&	(	(	token_phrase("FOR", TOK_SQL_WORD)
				&&	lit_integer()
				)
			||	1
			)
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	substr_fn()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("SUBSTR (", TOK_SQL_WORD)
		&&	expression()
		&&	token_phrase(",", TOK_SQL_WORD)
		&&	lit_integer()
		&&	(	token_phrase(")", TOK_SQL_WORD)
			||	(	token_phrase(",", TOK_SQL_WORD)
				&&	lit_integer()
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

int	replace_fn()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("REPLACE (", TOK_SQL_WORD)
		&&	expression_list()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	pad_fn()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("LPAD (", TOK_SQL_WORD)
			||	token_phrase("RPAD (", TOK_SQL_WORD)
			)
		&&	expression()
		&&	token_phrase(",", TOK_SQL_WORD)
		&&	lit_integer()
		&&	(	token_phrase(")", TOK_SQL_WORD)
			||	(	token_phrase(",", TOK_SQL_WORD)
				&&	expression()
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

int	newline_fn()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("IFX_ALLOW_NEWLINE (", TOK_SQL_WORD)
		&&	lit_string()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	userdef_fn()
{
	tok_pos_t	pos, tmp;
	int			e;
	token_t		*token;

	pos=get_token_pos();

	if	(	user_routine(1)
		&&	tokencmp("(") == 0 )
	{
		for	(;;)
		{
			tmp=get_token_pos();

			if	( identifier() )
			{
				token=get_token();

				if	( strcmp("#", token->token) == 0 )
				{
					/* must be an slv ... */
					restore_token_pos(tmp);
					break;
				}

				if	( strcmp("=", token->token) == 0 )
					set_curr_token("=", TOK_SQL_WORD);
				else
					restore_token_pos(tmp);
			}

			e=expression();

			if	(!e)
			{
				restore_token_pos(tmp);
				break;
			}

			if	( tokencmp(",") != 0 ) break;
		}

		if	( tokencmp(")") == 0 )
			return(1);
		
		if	( identifier() )
		{
			token=get_token();

			if	(	strcmp("#", token->token) == 0 )
			{
				set_curr_token("#", TOK_SQL_WORD);

				if	( datatype() && tokencmp(")") == 0 )
						return(1);
			}
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	slv()
{
	return(identifier());
}
