#ifndef DBUTIL_H
	#define DBUTIL_H

	void paramadd(short id);
	void logmode(short flags, char *logstr);
	void dbsflags(short flags, char *logstr);
	void chkflags(short flags, char *logstr);
	char *stripowner(char *dest, char *src);
	void sptouscore(char *totrim, int entlen);
#endif
