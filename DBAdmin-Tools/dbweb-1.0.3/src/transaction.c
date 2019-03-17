#include "transaction.h"

#include "token.h"

int	begin_work()
{
	if	(	token_phrase("BEGIN WORK", TOK_SQL_WORD)
		||	token_phrase("BEGIN", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	return(0);
}

int	commit_work()
{
	if	(	token_phrase("COMMIT WORK", TOK_SQL_WORD)
		||	token_phrase("COMMIT", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	return(0);
}

int	rollback_work()
{
	if	(	token_phrase("ROLLBACK WORK", TOK_SQL_WORD)
		||	token_phrase("ROLLBACK", TOK_SQL_WORD)
		)
	{
		return(1);
	}

	return(0);
}
