#ifndef COLUMN_H
	#define COLUMN_H

	int selectlist_clause(void);

	int simple_col(void);

	int	table_column(void);
	int	table_rowid(void);
	int	table_star(void);
	int	table_row_field(void); /* always 0 */

	int	col_or_pos(void);

	void substring(void);
	int	table_x(const char *x);
#endif
