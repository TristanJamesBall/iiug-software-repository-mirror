#ifndef INDEX_H
	#define INDEX_H

	int	create_index(void);
	int	alter_index(void);

	int	indexname(int set_href);

	int	index_key_spec(void);
	void op_class(void);
	void direction(void);
	void fill_factor(void);
	void index_modes(void);

	int	owner_idxname(void);
	int idxname(void);
#endif
