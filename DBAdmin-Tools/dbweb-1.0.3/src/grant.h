#ifndef GRANT_H
	#define GRANT_H

	int	database_privilege(void);
	int	table_privilege(void);
	int type_privilege(void);
	int udr_privilege(void);
	int	lang_privilege(void);
	int	role_privilege(void);

	int	user_list(void);

	int revoke(void);
	int grant(void);
#endif
