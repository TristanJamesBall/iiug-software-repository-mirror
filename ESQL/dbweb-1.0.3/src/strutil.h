#ifndef STRUTIL_H
	#define STRUTIL_H

	void trimname(char *totrim, int entlen);
	void nametrim(char *totrim, int entlen);
	void strtoupper(char *str);
	void strtolower(char *str);

	char	*downshift(const char *src);
	char	*upshift(const char *src);
#endif
