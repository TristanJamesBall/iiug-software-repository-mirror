#ifndef DROP_H
	#define DROP_H

	int	drop(void);
	
	int	drop_cast(void);
	int	drop_database(void);
	int	drop_udr(void);
	int	drop_index(void);
	int	drop_opclass(void);
	int	drop_role(void);
	int	drop_rowtype(void);
	int	drop_synonym(void);
	int	drop_table(void);	/* or view */
	int	drop_trigger(void);
	int	drop_type(void);
#endif
