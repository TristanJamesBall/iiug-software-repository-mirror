#include "sysinfo.h"

#include "sqlca.h"

#include <string.h>
#include <stdlib.h>

int	exists_curs_=0;

int	table_exists(const char *tabname)
{
EXEC SQL BEGIN DECLARE SECTION;
	char	*table_name;
	int		i;
EXEC SQL END DECLARE SECTION;

	if	( !exists_curs_ )
	{
		EXEC SQL
			PREPARE exists_sql
			FROM "SELECT COUNT(*) FROM systables WHERE tabname = ?";
			
		EXEC SQL
			DECLARE exists_curs
			CURSOR FOR exists_sql;

		exists_curs_=1;
	}

	table_name=strdup(tabname);

	EXEC SQL OPEN exists_curs USING :table_name;
		EXEC SQL FETCH exists_curs INTO :i;
	EXEC SQL CLOSE exists_curs;

	free(table_name);

	return(i);
}

int	get_supertable(const char *tabname, char *parent)	/* returns parent tabid, or 0 */
{
EXEC SQL BEGIN DECLARE SECTION;
	char	table_name[129];
	int		parent_id;
	char	supertable[129];
EXEC SQL END DECLARE SECTION;

	if	( !table_exists("sysinherits") ) return(0);

	strcpy(table_name, tabname);

	EXEC SQL
		SELECT	p.tabid, p.tabname
		INTO	:parent_id, :supertable
		FROM	systables c, sysinherits h, systables p
		WHERE	c.tabname = :table_name
		AND		c.tabid = h.child
		AND		h.parent = p.tabid
		AND		h.class = "T";

	if	( sqlca.sqlcode != 0 ) parent_id=0;
	else
		strcpy(parent, supertable);

	return(parent_id);
}

int	get_oftype(const char *tabname, char *rowname)
												/* returns extended_id, or 0 */
{
EXEC SQL BEGIN DECLARE SECTION;
	char	table_name[129];
	int		extended_id;
	char	name[129];
EXEC SQL END DECLARE SECTION;

	if	( !table_exists("sysxtdtypes") ) return(0);

	strcpy(table_name, tabname);

	EXEC SQL
		SELECT	x.extended_id, x.name
		INTO	:extended_id, :name
		FROM	systables t, sysxtdtypes x
		WHERE	t.tabname = :table_name
		AND		t.type_xid = x.extended_id;

	if	( sqlca.sqlcode != 0 ) extended_id=0;
	else
		strcpy(rowname, name);

	return(extended_id);
}
