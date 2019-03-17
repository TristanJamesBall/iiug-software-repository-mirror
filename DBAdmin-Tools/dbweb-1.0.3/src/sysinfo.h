#ifndef SYSINFO_H
	#define SYSINFO_H

	int	table_exists(const char *tabname);
	int	get_supertable(const char *tabname, char *parent);
	int	get_oftype(const char *tabname, char *rowname);
#endif
