#include "literal.h"

#include "token.h"
#include "datatype.h"
#include "identifier.h"

#include <ctype.h>

#ifndef NULL
	#define	NULL	0
#endif

int	lit_integer()
{
	tok_pos_t	pos;
	token_t		*token;
	register int i;
	int			l;
	int			x;

	pos=get_token_pos();
	token=get_token_comments();

	l=strlen(token->token);

	x=1;

	for (i=0;i<l;i++)
	{
		if	( !isdigit((int) token->token[i]) )
		{
			x=0;
			break;
		}
	}

	if	( !x )
	{
		restore_token_pos(pos);
		return(0);
	}

	set_curr_token((char*) NULL, TOK_LIT_NUMBER);
	return(1);
}

int	lit_string()
{
	tok_pos_t	pos;
	token_t	*token;

	pos=get_token_pos();

	if	( token_phrase("\"", TOK_LIT_STRING) )
	{
		set_token_type(TOK_LIT_STRING);

		for (;;)
		{
			token=get_token();

			if	( strcmp(token->token, "\"") == 0 ) break;
		}

		set_token_type(TOK_UNKNOWN);
		return(1);
	}

	if	( token_phrase("'", TOK_LIT_STRING) )
	{
		set_token_type(TOK_LIT_STRING);

		for (;;)
		{
			token=get_token();

			if	( strcmp(token->token, "'") == 0 ) break;
		}

		set_token_type(TOK_UNKNOWN);
		return(1);
	}

	set_token_type(TOK_UNKNOWN);
	restore_token_pos(pos);
	return(0);
}

int	lit_datetime()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("DATETIME", TOK_SQL_WORD)
		&&	numeric_date()
		&&	dtime_qual()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	lit_interval()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("INTERVAL", TOK_SQL_WORD)
		&&	numeric_date()
		&&	interval_qual()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	numeric_date()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	e=1;

	if	( tokencmp("(") == 0 )
	{
		e=0;

		for	(;;)
		{
			if	(	lit_integer()
				||	tokencmp("-") == 0
				||	tokencmp(":") == 0
				||	tokencmp(".") == 0 )
			{
				set_curr_token((char*) NULL, TOK_NUMERIC_DATE);
				continue;
			}

			if	( tokencmp(")") == 0 ) break;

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

/* tokens are split on [+-.] ... */
int	lit_number()
{
	tok_pos_t	pos;
	token_t		*token;
	register int i;
	int			l;
	char		c;
	int			e, f;
	int			n;

	pos=get_token_pos();
	token=get_token_comments();

	e=0;
	f=0;
	n=0;

	for	(;;)
	{
		if	(	strcmp(token->token, "+") == 0
			||	strcmp(token->token, "-") == 0
			||	strcmp(token->token, ".") == 0 )
		{
			set_curr_token((char*) NULL, TOK_LIT_NUMBER);
			token=get_token();	/* not get_token_comments */
			continue;
		}

		l=strlen(token->token);

		e=0;

		for	(i=0;i<l;i++)
		{
			c=token->token[i];

			if	( c!='e' && c!='E' && !isdigit((int) c) )
			{
				e=1;
				break;
			}

			if	( isdigit(c) )	n=1;

			f=1;
		}

		if	(e) break;

		set_curr_token((char*) NULL, TOK_LIT_NUMBER);

		token=get_token();

		if	(	token->ws != 0		/* no preceding white-space */
			||	token->w == 0 )		/* can't be first on line */
				break;
	}

	if	( !n) f=0;

	if	(f)
		rewind_token();
	else
		restore_token_pos(pos);

	return(f);
}
