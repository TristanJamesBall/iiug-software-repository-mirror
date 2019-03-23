#include "token.h"

#ifndef SELECT_H
	#define SELECT_H

	int select_statement(void);

	int	select_stmt(void);
	int	select_clause(void);
	int	into_varlist(void);
	int where_clause(void);
	int having_clause(void);
	int	into_temp(void);
	int get_select_id(void);
	int union_clause(void);

	void	clear_select_token(void);
#endif
