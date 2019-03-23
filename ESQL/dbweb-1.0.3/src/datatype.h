#ifndef DATATYPE_H
	#define DATATYPE_H

	int	datatype(void);
	int dtype_list(void);

	int	builtin_datatype(void);
	int	complex_datatype(void);

	int	char_datatype(void);
	int	num_datatype(void);
	int	blob_datatype(void);
	int	time_datatype(void);

	int	dtime_qual(void);
	int	interval_qual(void);
	int	dtime_unit(void);

	int	namedrow_dtype(void);
	int	unnamedrow_dtype(void);
	int	collection_dtype(void);
#endif



