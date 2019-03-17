#ifndef DIRECTIVES_H
	#define DIRECTIVES_H

	int	optimizer_directive(void);

	int	opt_join_order(void);
	int	opt_access_method(void);
	int	opt_join_method(void);
	int	opt_goal(void);

	void opt_comment(int single_line);
#endif
