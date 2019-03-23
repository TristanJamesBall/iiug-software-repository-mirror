#include "alias.h"

#include "token.h"
#include "identifier.h"
#include "tabinfo.h"

int as_alias()
{
	return(as_display_label());
}

int as_table_column()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	if	(	as_display_label()
		&&	tokencmp("(") == 0 )
	{
		e=0;

		for	(;;)
		{
			if	( !identifier() )
			{
				e=1;
				break;
			}

			if	( tokencmp(",") != 0 )
				break;
		}

		if	( !e )
			if	( tokencmp(")") != 0 ) e=1;
	}
	else
		e=1;

	if	(e)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int as_display_label()
{
	tok_pos_t	pos;
	static char		*reserved[]={"SELECT", "INTO", "FROM", "WHERE", \
								"ORDER", "GROUP", "RETURN", "LET", \
								"FOREACH", "WHILE", "IF", ")"};
						/* there are more ! */
	int			i,n;

	pos=get_token_pos();

	if	( tokencmp(",") == 0 )
	{
		restore_token_pos(pos);
		return(0);
	}

	if	(	token_phrase("AS", TOK_SQL_WORD)
		&&	identifier()
		)
	{
		set_alias(curr_token->token);
		return(1);
	}

	restore_token_pos(pos);

	n=sizeof(reserved)/sizeof(char*);

	for	(i=0;i<n;i++)
	{
		if	( tokencasecmp(reserved[i]) == 0 )
		{
			restore_token_pos(pos);
			return(0);
		}
	}

	if	( identifier() )
	{
		set_alias(curr_token->token);
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
