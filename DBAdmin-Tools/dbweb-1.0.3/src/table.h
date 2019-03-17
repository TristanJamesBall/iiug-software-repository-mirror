#ifndef TABLE_H
	#define TABLE_H

	int tablename(int set_href);
	int	tablename_clause(int set_href);
	int	tablename_list(int set_href);

	int	db_owner_tabname(void);
	int	db_tabname(void);
	int	owner_tabname(void);
	int tabname(void);
	int	collection_derived_table(void);

	int	create_table(void);
	int col_def_list(void);
	int	column_definition(void);
	int	col_default(void);
	void single_col_constr(void);
	int multi_col_constr(void);

	void table_options(void);
	void access_method(void);
	void lockmode_options(void);
	void storage_options(void);
	void extent_options(void);
	int put_options(void);

	void constraint_definition(void);
	int references(void);
	int check(void);

	int	drop_table(void);
	int rename_table(void);
	int rename_column(void);

	int	alter_table(void);
	int	basic_table_options(void);
	int usage_type_options(void);
	int typed_table_options(void);

	int	drop_constraint(void);
	int	add_constraint(void);
	int drop_column(void);
	int alter_column(void);		/* ADD | MODIFY */
#endif
