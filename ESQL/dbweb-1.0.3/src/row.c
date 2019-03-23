#include "row.h"

#include "table.h"
#include "tabinfo.h"
#include "token.h"
#include "datatype.h"

int	create_rowtype()
{
	tok_pos_t	pos;
	token_t		*tmp;

	pos=get_token_pos();

	if	(	!token_phrase("CREATE", TOK_SQL_WORD) )
	{
		return(0);
	}

	tmp=curr_token;

	if	(	token_phrase("ROW TYPE", TOK_SQL_WORD)
		&&	namedrow_dtype()
		)
	{
		add_rowtype(tmp, curr_token);
	}
	else
	{
		restore_token_pos(pos);
		return(0);
	}

	if	(	tokencmp("(") == 0
		&&	col_def_list()
		&&	tokencmp(")") == 0
		)
	{
		if	(	token_phrase("UNDER", TOK_SQL_WORD)
			&&	namedrow_dtype()
			)
		{}

		return(1);
	}

	restore_token_pos(pos);
	return(0);
}
