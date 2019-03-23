#include "trigger.h"

#include "token.h"
#include "condition.h"
#include "identifier.h"
#include "table.h"
#include "insert.h"
#include "update.h"
#include "delete.h"
#include "routine.h"

int	triggered_action()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	if	(	token_phrase("WHEN (", TOK_SQL_WORD)
		&&	condition()
		&&	token_phrase(")", TOK_SQL_WORD)
		)
	{
		/* okay */
	}
	else
	{
		restore_token_pos(pos);
	}

	if	( token_phrase("(", TOK_SQL_WORD) )
	{
		e=1;

		for (;;)
		{
			if	(	insert()
				||	delete()
				||	update()
				||	execute_procedure()
				)
			{
				e=0;
			}
			else
			{
				e=1;
				break;
			}

			if	( !token_phrase(",", TOK_SQL_WORD) ) break;
		}

		if	(e)
		{
			restore_token_pos(pos);
			return(0);
		}

		if	( token_phrase(")", TOK_SQL_WORD) ) return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	triggered_action_list()
{
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();
	e=1;

	for (;;)
	{
		if	( triggered_action() )
		{
			e=0;
		}
		else
		{
			e=1;
			break;
		}

		if	( !token_phrase(",", TOK_SQL_WORD) ) break;
	}

	if	(e)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

int	action_clause()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("BEFORE", TOK_SQL_WORD)
		&&	triggered_action_list()
		&&	(	(	token_phrase("FOR EACH ROW", TOK_SQL_WORD)
				&&	triggered_action_list()
				)
			||	1
			)
		&&	(	(	token_phrase("AFTER", TOK_SQL_WORD)
				&&	triggered_action_list()
				)
			||	1
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	token_phrase("FOR EACH ROW", TOK_SQL_WORD)
		&&	triggered_action_list()
		&&	(	(	token_phrase("AFTER", TOK_SQL_WORD)
				&&	triggered_action_list()
				)
			||	1
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);

	if	(	token_phrase("AFTER", TOK_SQL_WORD)
		&&	triggered_action_list()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	action_clause_referencing()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	token_phrase("BEFORE", TOK_SQL_WORD)
		&&	triggered_action_list()
		)
	{
		/* okay */
	}
	else
	{
		restore_token_pos(pos);
	}

	if	(	token_phrase("FOR EACH ROW", TOK_SQL_WORD)
		&&	triggered_action_list()
		)
	{
		/* okay */
	}
	else
	{
		restore_token_pos(pos);
		return(0);
	}

	pos=get_token_pos();

	if	(	token_phrase("AFTER", TOK_SQL_WORD)
		&&	triggered_action_list()
		)
	{
		/* okay */
	}
	else
	{
		restore_token_pos(pos);
	}

	return(1);
}

int	ins_referencing()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("REFERENCING NEW AS", TOK_SQL_WORD)
			||	token_phrase("REFERENCING NEW", TOK_SQL_WORD)
		)
		&&	identifier()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	del_referencing()
{
	tok_pos_t	pos;

	pos=get_token_pos();

	if	(	(	token_phrase("REFERENCING OLD AS", TOK_SQL_WORD)
			||	token_phrase("REFERENCING OLD", TOK_SQL_WORD)
		)
		&&	identifier()
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int upd_referencing()
{
	tok_pos_t	pos;
	int			f;

	pos=get_token_pos();
	f=0;

	for	(;;)
	{
		if	(	ins_referencing()
			||	del_referencing()
			)
		{
			f=1;
			continue;
		}

		break;
	}

	if	(!f)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

void	trigger_object_mode()
{
	if	(	token_phrase("ENABLED", TOK_SQL_WORD)
		||	token_phrase("DISABLED", TOK_SQL_WORD)
		)
	{
		/* nothing */
	}
}

int	create_trigger()
{
	tok_pos_t	pos, tmp;

	pos=get_token_pos();

	if	(	token_phrase("CREATE TRIGGER", TOK_SQL_WORD)
		&&	trigger_name()
		)
	{
		/* okay */
	}
	else
	{
		restore_token_pos(pos);
		return(0);
	}

	tmp=get_token_pos();

	if	(	token_phrase("INSERT ON", TOK_SQL_WORD)
		&&	tablename(1)
		&&	(	(	ins_referencing()
				&&	action_clause_referencing()
				)
			||	action_clause()
			)
		)
	{
		return(1);
	}

	restore_token_pos(tmp);

	if	(	token_phrase("DELETE ON", TOK_SQL_WORD)
		&&	tablename(1)
		&&	(	(	del_referencing()
				&&	action_clause_referencing()
				)
			||	action_clause()
			)
		)
	{
		return(1);
	}

	restore_token_pos(tmp);

	if	(	(	(	token_phrase("UPDATE OF ", TOK_SQL_WORD)
				&&	identifier_list()
				)
			||	token_phrase("UPDATE", TOK_SQL_WORD)
			)
		&&	token_phrase("ON", TOK_SQL_WORD)
		&&	tablename(1)
		&&	(	(	upd_referencing()
				&&	action_clause_referencing()
				)
			||	action_clause()
			)
		)
	{
		return(1);
	}

	restore_token_pos(pos);
	return(0);
}

int	trigger_name()
{
	return(tablename(0));
}
