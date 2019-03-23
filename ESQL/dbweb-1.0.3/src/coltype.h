/*
	Module: @(#)Include coltype.h 1.1@(#)

	Extended Datatype header file

*/

#ifndef COLTYPE_INCL
#define COLTYPE_INCL

typedef struct
{
	char	colname[129];		/* syscolumns.colname */
	short	coltype;			/* syscolumns.coltype */
	short	collength;			/* syscolumns.collength */
	int		extended_id;		/* syscolumns.extended_id */
	char	xtd_name[129];		/* sysxtdtypes.name */
} col_data_t;

typedef struct
{
	char	datatype[8192];
	short	allow_nulls;
	char	defaults[257];
} col_info_t;

char	*colinfo_to_string(const col_info_t*);

void	dump_colinfo(const col_info_t*);
void	dump_coldata(const col_data_t*);

col_data_t	*new_col_data(void);
col_info_t	*new_col_info(void);
void		null_col_info(col_info_t*);
void		null_col_data(col_data_t*);

int		get_col_info(const col_data_t*, col_info_t*);

void	xyzzy(int tabid, int colno, char *colname, char *datatype, char *nulls);

/* -- private ---------------------------------------------------------- */

void	decode_decimal(const short, const short, char*);
void	decode_varchar(const short, const short, char*);
void	decode_datetime(const short, const short, char *);

void	get_dt_qual(const char, const char, char*);

void	decode_row_unnamed(const int, char*);
void	decode_set(const int, char*);
void	decode_multiset(const int, char*);
void	decode_list(const int, char*);
void	decode_opaque_fix(const char*, const int, char*);
void	decode_opaque_var(const char*, const int, char*);

void	decode_opaque(const char*, const int, char*);
void	decode_collection(const char*, const int, char*);

#endif
