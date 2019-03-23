#include "updstats.h"

#include "token.h"
#include "routine.h"
#include "table.h"
#include "literal.h"
#include "identifier.h"

int	upd_statistics()
{
	if	( !token_phrase("UPDATE STATISTICS", TOK_SQL_WORD) ) return(0);

	if	(	token_phrase("FOR SPECIFIC", TOK_SQL_WORD)
		&&	user_routine(0)
		)
	{
		return(1);
	}

	if	(	(	token_phrase("FOR PROCEDURE", TOK_SQL_WORD)
			||	token_phrase("FOR FUNCTION", TOK_SQL_WORD)
			||	token_phrase("FOR ROUTINE", TOK_SQL_WORD)
			)
		&&	(	udr_prototype()
			||	user_routine(0)
			)
		)
	{
		return(1);
	}

	if	(	token_phrase("LOW", TOK_SQL_WORD)
		||	token_phrase("MEDIUM", TOK_SQL_WORD)
		||	token_phrase("HIGH", TOK_SQL_WORD)
		)
	{
		/* okay */
	}

	if	(	token_phrase("FOR TABLE", TOK_SQL_WORD)
		&&	tablename(1)
		&&	(	(	token_phrase("(", TOK_SQL_WORD)
				&&	identifier_list()
				&&	token_phrase(")", TOK_SQL_WORD)
				)
			||	1
			)
		)
	{
		/* okay */
	}

	if	( token_phrase("DROP DISTRIBUTIONS", TOK_SQL_WORD) )
	{
		/* must've be LOW ... */
		return(1);
	}

	if	(	token_phrase("RESOLUTION", TOK_SQL_WORD)
		&&	lit_number()
		&&	( lit_number() || 1 )
		)
	{
		/* okay */
	}

	if	( token_phrase("DISTRIBUTIONS ONLY", TOK_SQL_WORD) )
	{
		/* okay */
	}

	return(1);
}
