#include "spl.h"

#include "token.h"
#include "expression.h"
#include "datatype.h"
#include "identifier.h"
#include "column.h"
#include "select.h"
#include "literal.h"
#include "sql.h"
#include "condition.h"
#include "routine.h"
#include "esqlc.h"

int	spl_statement_block()
{
	tok_pos_t	pos;

	for	(;;)
	{
		if	( !spl_define() ) break;
	}

	for (;;)
	{
		if	( !spl_on_exception() ) break;
	}

	pos=get_token_pos();

	if	(	token_phrase("BEGIN", TOK_SPL_WORD)
		&&	spl_statement_block()
		&&	token_phrase("END", TOK_SPL_WORD)
		)
	{
		return(1);
	}

	for (;;)
	{
		if	(	(	sql()
				&&	token_phrase(";", TOK_SPL_WORD)
				)
			||	spl_subset()
			)
		{
			continue;
		}

		break;
	}

	return(1);	/* SPL Statement Block can be empty */
}

int	spl_if_stat_list()
{
	tok_pos_t	pos;
	int			f;

	pos=get_token_pos();
	f=0;

	for (;;)
	{
		if	(	(	token_phrase("BEGIN", TOK_SPL_WORD)
				&&	spl_statement_block()
				&&	token_phrase("END", TOK_SPL_WORD)
				)
			||	( sql() && token_phrase(";", TOK_SPL_WORD) )
			||	spl_subset()
			)
		{
			f=1;
			continue;
		}

		break;
	}

	if	(!f) restore_token_pos(pos);

	return(1);	/* can be empty */
}

int	spl_return()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("RETURN", TOK_SPL_WORD)
		&&	(	(	expression_list()
				&&	(	token_phrase("WITH RESUME", TOK_SPL_WORD)
					||	1
					)
				)
				||	1
			)
		&&	token_phrase(";", TOK_SPL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_continue()
{
	if	(	token_phrase("CONTINUE FOREACH ;", TOK_SPL_WORD)
		||	token_phrase("CONTINUE WHILE ;", TOK_SPL_WORD)
		||	token_phrase("CONTINUE FOR ;", TOK_SPL_WORD)
		)
	{
		return(1);
	}

	return(0);
}

int	spl_exit()
{
	if	(	token_phrase("EXIT FOREACH ;", TOK_SPL_WORD)
		||	token_phrase("EXIT WHILE ;", TOK_SPL_WORD)
		||	token_phrase("EXIT FOR ;", TOK_SPL_WORD)
		)
	{
		return(1);
	}

	return(0);
}

int	spl_define()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("DEFINE GLOBAL", TOK_SPL_WORD)
		&&	identifier_list()
		)
	{
		if	(	token_phrase("REFERENCES BYTE DEFAULT NULL ;", TOK_SPL_WORD)
			||	token_phrase("REFERENCES TEXT DEFAULT NULL ;", TOK_SPL_WORD)
			||	(	datatype()
				&&	token_phrase("DEFAULT", TOK_SPL_WORD)
				&&	constant_expression()
				&&	token_phrase(";", TOK_SPL_WORD)
				)
			)
		{
			return(1);
		}
	}

	restore_token_pos(pos);

	if	(	token_phrase("DEFINE", TOK_SPL_WORD)
		&&	identifier_list()
		&&	(	token_phrase("REFERENCES BYTE ;", TOK_SPL_WORD)
			||	token_phrase("REFERENCES TEXT ;", TOK_SPL_WORD)
			||	token_phrase("COLLECTION ;", TOK_SPL_WORD)
			||	token_phrase("PROCEDURE ;", TOK_SPL_WORD)
			||	(	(	(	token_phrase("LIKE", TOK_SPL_WORD)
						&&	table_column()
						)
					||	datatype()
					)
				&&	token_phrase(";", TOK_SPL_WORD)
				)
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_call()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("CALL", TOK_SPL_WORD)
		&&	(	function_expression()
			||	identifier()
			)
		&&	(	(	token_phrase("RETURNING", TOK_SPL_WORD)
				&&	identifier_list()
				)
			||	1
			)
		&&	token_phrase(";", TOK_SPL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_if()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("IF", TOK_SPL_WORD)
		&&	condition()
		&&	token_phrase("THEN", TOK_SPL_WORD)
		&&	spl_if_stat_list()
		)
	{
		for	(;;)
		{
			if	(	token_phrase("ELIF", TOK_SPL_WORD)
				&&	condition()
				&&	token_phrase("THEN", TOK_SPL_WORD)
				&&	spl_if_stat_list()
				)
			{
				continue;
			}

			break;
		}

		if	(	token_phrase("ELSE", TOK_SPL_WORD)
			&&	spl_if_stat_list()
			)
		{ /*nothing */ }

		if	(	token_phrase("END IF", TOK_SPL_WORD)
			&&	( token_phrase(";", TOK_SPL_WORD) || 1 )
			)
		{
			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_for_a2z()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("=", TOK_SPL_WORD)
		&&	expression()
		&&	token_phrase("TO", TOK_SPL_WORD)
		&&	expression()
		)
	{
		if	(	token_phrase("STEP", TOK_SPL_WORD)
			&&	expression()
			)
		{ /* nothing */ }

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}


int	spl_for()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();
	e=1;

	if	(	token_phrase("FOR", TOK_SQL_WORD)
		&&	identifier()
		)
	{
		if	( spl_for_a2z() )
		{
			e=0;
		}
		else
		{
			if	( token_phrase("IN (", TOK_SPL_WORD) )
			{
				for	(;;)
				{
					if	(	spl_for_a2z() 
						||	expression_list()
						)
					{
						e=0;
						if	( token_phrase(",", TOK_SPL_WORD) ) continue;
					}

					break;
				}

				if	(	e
					||	!token_phrase(")", TOK_SPL_WORD) )
				{
					restore_token_pos(pos);
					return(0);
				}
			}
		}
	}

	if	( e )
	{
		restore_token_pos(pos);
		return(0);
	}

	if	(	spl_statement_block()
		&&	token_phrase("END FOR", TOK_SPL_WORD)
		&&	( token_phrase(";", TOK_SPL_WORD) || 1 )
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_let()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("LET", TOK_SPL_WORD)
		&&	identifier_list()
		&&	token_phrase("=", TOK_SPL_WORD)
		&&	(	(	token_phrase("(", TOK_SPL_WORD)
				&&	select_statement()
				&&	token_phrase(")", TOK_SPL_WORD)
				)
			||	expression_list()
			)
		&&	token_phrase(";", TOK_SPL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_subset()
{
	if	(	spl_call()
		||	spl_let()
		||	spl_continue()
		||	spl_raise_exception()
		||	spl_exit()
		||	spl_return()
		||	spl_for()
		||	spl_system()
		||	spl_foreach()
		||	spl_trace()
		||	spl_if()
		||	spl_while()
		)
	{
		return(1);
	}

	return(0);
}

int	spl_parameter()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	!token_phrase("CHARACTER VARYING", TOK_UNKNOWN) /* ouch! */
		&&	identifier()
		&&	spl_param_type()
		)
	{
		return(1);
	}

	/* no parameter name for ext udrs */
	restore_token_pos(pos);
	return(spl_param_type());
}

int	spl_param_list()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	if	( !spl_parameter() )
	{
		return(1);
	}

	e=0;

	for (;;)
	{
		if	( !token_phrase(",", TOK_SPL_WORD) ) break;

		if	(	token_phrase("OUT", TOK_SPL_WORD)
			&&	spl_parameter()
			)
		{
			break;
		}

		if	( !spl_parameter() )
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

int	spl_returning()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("RETURNING", TOK_SPL_WORD)
			||	token_phrase("RETURNS", TOK_SPL_WORD)
			)
		&&	(	dtype_list()
			||	token_phrase("REFERENCES BYTE", TOK_SPL_WORD)
			||	token_phrase("REFERENCES TEXT", TOK_SPL_WORD)
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_specific_name()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("SPECIFIC", TOK_SPL_WORD)
		&&	user_routine(0)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_modifier()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("HANDLESNULLS", TOK_SPL_WORD)
		||	token_phrase("CLASS = ' CPU VP '", TOK_SPL_WORD)
		||	( token_phrase("CLASS =", TOK_SPL_WORD) && lit_string() )
		||	token_phrase("NOT VARIANT", TOK_SPL_WORD)
		||	token_phrase("VARIANT", TOK_SPL_WORD)
		||	( token_phrase("STACK =", TOK_SPL_WORD) && lit_integer() )
		||	token_phrase("INTERNAL", TOK_SPL_WORD)
		||	token_phrase("ITERATOR", TOK_SPL_WORD)
		/* these add/modify ... */
		||	token_phrase("PARALLELIZABLE", TOK_SPL_WORD)
		||	( token_phrase("PERCALL_COST =", TOK_SPL_WORD) && lit_integer() )
		||	(	(	token_phrase("COSTFUNC =", TOK_SPL_WORD)
				||	token_phrase("SELFUNC =", TOK_SPL_WORD)
				||	token_phrase("NEGATOR =", TOK_SPL_WORD)
				)
			&&	identifier()
			)
		||	( token_phrase("SELCONST =", TOK_SPL_WORD) && lit_integer() )
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_modifier_drop()
{
	static char	*drop_list[]={"CLASS", "COSTFUNC", "HANDLESNULLS", \
								"INTERNAL", "INERATOR", "NEGATOR", \
								"PARALLELIZABLE", "PERCALL_COST", \
								"SELCONST", "SELFUNC", "STACK", \
								"NOT VARIANT", "VARIANT"};
	int			i, n;

	n=sizeof(drop_list)/sizeof(char*);

	for	(i=0;i<n;i++)
	{
		if	( token_phrase(drop_list[i], TOK_SPL_WORD) ) return(1);
	}

	return(0);
}

int	spl_modifier_list()
{
	tok_pos_t	pos;
	int			e;

	e=1;
	pos=get_token_pos();

	if	( spl_modifier() )
	{
		e=0;

		for (;;)
		{
			if	( tokencmp(",") != 0 ) break;

			if	( !spl_modifier() )
			{
				e=1;
				break;
			}
		}
	}

	if	( e )
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	spl_mod_drop_list()
{
	tok_pos_t	pos;
	int			e;

	e=1;
	pos=get_token_pos();

	if	( spl_modifier_drop() )
	{
		e=0;

		for (;;)
		{
			if	( tokencmp(",") != 0 ) break;

			if	( !spl_modifier_drop() )
			{
				e=1;
				break;
			}
		}
	}

	if	( e )
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int udr_argument()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	identifier()
		&&	token_phrase("=", TOK_SQL_WORD)
		)
	{
		/* nothing */
	}
	else
	{
		restore_token_pos(pos);
	}

	if	(	expression()	/* includes NULL */
		||	select_statement()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	udr_arg_list()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	if	( !udr_argument() ) return(0);

	e=0;

	for	(;;)
	{
		if	( !token_phrase(",", TOK_SQL_WORD) ) break;

		if	( !udr_argument() )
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

int	spl_foreach()
{
	tok_pos_t	pos, tmp;

	pos=get_token_pos();

	if	( !token_phrase("FOREACH", TOK_SPL_WORD) ) return(0);

	tmp=get_token_pos();

	if	(	identifier()	/* cursor */
		&&	( token_phrase("WITH HOLD", TOK_SPL_WORD) || 1 )
		&&	token_phrase("FOR", TOK_SPL_WORD)
		&&	select_statement()
		)
	{
		/* okay */
	}
	else
	{
		restore_token_pos(tmp);

		if	(	( token_phrase("WITH HOLD", TOK_SPL_WORD) || 1 )
			&&	select_statement()
			)
		{
			/* okay */
		}
		else
		{
			restore_token_pos(tmp);

			if	(	(	token_phrase("EXECUTE PROCEDURE", TOK_SQL_WORD)
					||	token_phrase("EXECUTE FUNCTION", TOK_SQL_WORD)
					)
				&&	user_routine(1)
				&&	token_phrase("(", TOK_SQL_WORD)
				&&	( udr_arg_list() || 1 )
				&&	token_phrase(")", TOK_SQL_WORD)
				&&	(	(	token_phrase("INTO", TOK_SPL_WORD)
						&&	identifier_list()
						)
					||	1
					)
				)
			{
				/* okay */
			}
			else
			{
				restore_token_pos(pos);
				return(0);
			}
		}
	}

	if	(	spl_statement_block()
		&&	token_phrase("END FOREACH", TOK_SPL_WORD)
		&&	( token_phrase(";", TOK_SPL_WORD) || 1 )
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_while()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("WHILE", TOK_SPL_WORD)
		&&	condition()
		&&	spl_statement_block()
		&&	token_phrase("END WHILE", TOK_SPL_WORD)
		&&	( token_phrase(";", TOK_SPL_WORD) || 1 )
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_system()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("SYSTEM", TOK_SPL_WORD)
		&&	(	identifier()
			||	expression()
			)
		&&	token_phrase(";", TOK_SPL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	ext_routine_ref()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("EXTERNAL NAME", TOK_SPL_WORD)
		&&	so_filename()
		&&	token_phrase("LANGUAGE", TOK_SPL_WORD)
		&&	(	token_phrase("C", TOK_SPL_WORD)
			||	token_phrase("JAVA", TOK_SPL_WORD)
			)
		&&	( token_phrase("PARAMETER STYLE INFORMIX", TOK_SPL_WORD) || 1 )
		&&	(	(	token_phrase("NOT VARIANT", TOK_SPL_WORD)
				||	token_phrase("VARIANT", TOK_SPL_WORD)
				||	1
				)
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	so_filename()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	c_so_file()
		||	java_so_file()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	c_so_file()
{
	if	(	lit_string()
		||	esqlc_var()
		)
	{
		return(1);
	}

	return(0);
}

int	java_so_file()
{
	return(lit_string());
}

int spl_param_type()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("LIKE", TOK_SPL_WORD)
			&&	table_column()
			)
		||	datatype()
		)
	{
		if	(	token_phrase("DEFAULT", TOK_SPL_WORD)
			&&	constant_expression()
			)
		{ /* nothing */ }

		return(1);
	}

	restore_token_pos(pos);

	if	(	token_phrase("REFERENCES BYTE DEFAULT NULL", TOK_SPL_WORD)
		||	token_phrase("REFERENCES TEXT DEFAULT NULL", TOK_SPL_WORD)
		||	token_phrase("REFERENCES BYTE", TOK_SPL_WORD)
		||	token_phrase("REFERENCES TEXT", TOK_SPL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_on_exception()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("ON EXCEPTION", TOK_SPL_WORD)
		&&	(	(	token_phrase("IN (", TOK_SPL_WORD)
				&&	expression_list()
				&&	token_phrase(")", TOK_SPL_WORD)
				)
			|| 	1
			)
		&&	(	(	token_phrase("SET", TOK_SPL_WORD)
				&&	identifier_list()
				)
			||	1
			)
		&&	spl_statement_block()
		&&	token_phrase("END EXCEPTION", TOK_SPL_WORD)
		&&	( token_phrase("WITH RESUME", TOK_SPL_WORD) || 1 )
		&&	( token_phrase(";", TOK_SPL_WORD) || 1 )
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_trace()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("TRACE ON", TOK_SPL_WORD)
			||	token_phrase("TRACE OFF", TOK_SPL_WORD)
			||	token_phrase("TRACE PROCEDURE", TOK_SPL_WORD)
			||	(	token_phrase("TRACE", TOK_SPL_WORD)
				&&	expression()
				)
			)
		&&	token_phrase(";", TOK_SPL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	spl_raise_exception()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("RAISE EXCEPTION", TOK_SPL_WORD)
		&&	expression_list()
		&&	token_phrase(";", TOK_SPL_WORD)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

void	spl_document()
{
	int		dummy;

	if	( !token_phrase("DOCUMENT", TOK_SPL_WORD) ) return;

	for	(;;)
	{
		dummy=lit_string();

		if	( tokencmp(",") != 0 ) break;
	}
}
