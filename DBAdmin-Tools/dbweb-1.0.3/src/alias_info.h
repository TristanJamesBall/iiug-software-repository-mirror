#ifndef ALIAS_INFO_H

#define ALIAS_INFO_H

typedef struct
{
	char		*dbserver;	/* can be null */
	char		*dbname;	/* can be null */
	char		*owner;		/* can be null, not used anyway */
	char		*tabname;	/* null for collection-derived */
	char		*alias;		
	char		*phrase;
	char		*col_href;	/* columns: ...enttype=c... */
	char		*idx_href;	/* indices:...enttype=i... */
	char		*con_href;	/* constraints: ...enttype=r... */
} table_t;

typedef struct
{
	int			select_id;	/* ??? need this ??? */
	int			depth;		/* sub-selects know about the higher level tables */
	int			ntabs;		/* 1 based */
	table_t		**table_list;
} select_t;

select_t	**select_list;

void build_select_list(void);
void build_table_list(int id, int depth);
table_t	*add_table_alias(void);

int		find_table_or_alias(int sel);

char	*get_col_href(int sel, int seq);
char	*get_idx_href(int sel, int seq);
char	*get_con_href(int sel, int seq);

#endif

