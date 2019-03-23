#include "sql.h"

#include "token.h"
#include "select.h"
#include "view.h"
#include "grant.h"
#include "table.h"
#include "row.h"
#include "opaque.h"
#include "index.h"
#include "insert.h"
#include "update.h"
#include "delete.h"
#include "cast.h"
#include "routine.h"
#include "set.h"
#include "drop.h"
#include "trigger.h"
#include "transaction.h"
#include "updstats.h"
#include "fragment.h"

#include <assert.h>

int	sql()
{
	clear_select_token();

	if	(	create_procedure()
		||	create_trigger()
		||	create_view()
		||	revoke()
		||	grant()
		||	set()
		||	create_table()
		||	create_index()
		||	create_rowtype()
		||	create_opaquetype()
		||	create_cast()
		||	drop()
		||	execute_procedure()
		||	alter_udr()
		||	insert()
		||	update()
		||	delete()
		||	select_statement()
		||	drop_table()
		||	rename_table()
		||	rename_column()
		||	alter_table()
		||	alter_index()
		||	alter_fragment()
		||	upd_statistics()
		||	begin_work()
		||	commit_work()
		||	rollback_work()
		)
	{
		return(1);
	}

	return(0);
}
