#ifndef EXPRESSION_H
	#define EXPRESSION_H

	int	expression(void);
	int	expression_list(void);	/* expression *[, expression] */

	int	cast_expression(void);
	int column_expression(void);
	int constant_expression(void);
	int constructor_expression(void);
	int function_expression(void);
	int aggregate_expression(void);

	void cast_expression2(void);
	int	cast_datatype(void);

	int	algebraic_fn(void);
	int dbinfo_fn(void);
	int	misc_fn(void);
	int	length_fn(void);
	int	so_fn(void);
	int	blob_fn(void);
	int	time_fn(void);
	int	trim_fn(void);
	int substring_fn(void);
	int substr_fn(void);
	int	replace_fn(void);
	int	pad_fn(void);
	int newline_fn(void);

	int	userdef_fn(void);

	int	slv(void);
#endif
