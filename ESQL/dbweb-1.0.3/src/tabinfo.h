#ifndef TABINFO_H
	#define TABINFO_H

	#include "token.h"
	
	void	reset_dbweb_info(void);

	void	set_dbweb_id(int id);
	int		get_dbweb_id(void);

	void	set_default_server(const char *dbserver);
	void	set_default_database(const char *dbname);
	char	*get_default_dbserver(void);
	char	*get_default_dbname(void);

	void	set_collection_derived(void);
	int		is_collection_derived(void);

	void	set_dbserver(const char *dbserver);
	void	set_dbname(const char *dbname);
	void	set_owner(const char *owner);
	void	set_tabname(const char *tabname);
	void	set_alias(const char *alias);
	char	*get_dbserver(void);
	char	*get_dbname(void);
	char	*get_owner(void);
	char	*get_tabname(void);
	char	*get_alias(void);

	char	*get_tab_phrase(void);

	void	add_table(token_t *target, token_t *source);
	int		known_table(char *tabname);

	void	add_rowtype(token_t *target, token_t *source);
	int		known_rowtype(char *rowname);

	void	add_udr(token_t *target, token_t *source);
	int		known_udr(char *udrname);

	void	free_tabinfo(void);
#endif
