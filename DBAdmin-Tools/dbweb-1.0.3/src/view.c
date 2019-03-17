#include "view.h"

#include "token.h"
#include "select.h"
#include "table.h"
#include "identifier.h"
#include "datatype.h"
#include "tabinfo.h"

int	create_view()
{
	tok_pos_t	pos, pos2;
	int			dummy;
	token_t		*tmp;

	pos=get_token_pos();

	if	(	!token_phrase("CREATE", TOK_SQL_WORD) )
	{
		return(0);
	}

	tmp=curr_token;

	if	(	token_phrase("VIEW", TOK_SQL_WORD)
		&&	tablename(1)
		)
	{
		add_table(tmp, curr_token);

		pos2=get_token_pos();

		if	(	(	token_phrase("OF TYPE", TOK_SQL_WORD)
				&&	namedrow_dtype()
				)
			||	(	tokencmp("(") == 0
				&&	identifier_list()
				&&	tokencmp(")") == 0
				)
			)
		{
			/* nothing */
		}
		else
		{
			restore_token_pos(pos2);
		}

		if	( 	token_phrase("AS", TOK_SQL_WORD)
			&&	select_statement() )
		{
			dummy=token_phrase("WITH CHECK OPTION", TOK_SQL_WORD);

			return(1);
		}
	}

	restore_token_pos(pos);
	return(0);
}
