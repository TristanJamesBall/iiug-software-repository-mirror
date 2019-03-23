#ifndef ROUTINE_H
	#define ROUTINE_H

	/* strict == 1 - insist on trailing "(" */

	int	user_routine(int strict);
	int udr_prototype(void);

	int	db_owner_routine(int strict);
	int	db_routine(int strict);
	int	owner_routine(int strict);
	int routine(int strict);

	int	create_procedure(void);
	int execute_procedure(void);

	int	alter_udr(void);
	int	udr_alter_with(void);
	int	udr_with_list(void);
#endif

