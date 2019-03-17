#include "strutil.h"

#include <ctype.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <sys/types.h>

/*
	trimname:  trims a database entity back to it's proper length, but
	cos you can weird characters in V9 then we need to allow for this.
	This is not done currently.  Any non printable charactor or whitespace
	marks the end of the entity
*/
void trimname(char *totrim, int entlen)
{
	int   i=0;

	#ifdef DEBUG
		fprintf(stdout, "IN: trimname totrim:%s enlen:%d\n", totrim, entlen);
	#endif
 
	while((isprint((int)totrim[i]))&&(i<entlen)&&(!isspace((int)totrim[i])))
		i++;
	totrim[i]='\0';

	#ifdef DEBUG
		fprintf(stdout, "OUT: trimname totrim:%s<end> i:%d\n", totrim, i);
	#endif
}

/*
	nametrim:  trims a database entity back to it's proper length, but
	cos you can weird characters in V9 then we need to allow for this.
	This is not done currently.  Any non printable charactor or whitespace
	marks the end of the entity, trims from the end of the string
*/
void nametrim(char *totrim, int entlen)
{
	int   i=entlen;

	#ifdef DEBUG
		fprintf(stdout, "IN: nametrim totrim:%s enlen:%d\n", totrim, entlen);
	#endif
 
	while((i>-1)&&(!isspace((int)totrim[i])))
		i--;
	totrim[i]='\0';

	#ifdef DEBUG
		fprintf(stdout, "OUT: nametrim totrim:%s<end> i:%d\n", totrim, i);
	#endif
}

void strtoupper(char *str)           
{                                    
	short i=0;                       

	#ifdef DEBUG
		fprintf(stdout, "IN: strtoupper  str:%s\n",str);
	#endif

	for(i=0;i<strlen(str);i++)       
		str[i]=toupper(str[i]);      
}                                    

void strtolower(char *str)           
{                                    
	short i=0;                       

	#ifdef DEBUG
		fprintf(stdout, "IN: strtoupper  str:%s\n",str);
	#endif

	for(i=0;i<strlen(str);i++)       
		str[i]=tolower(str[i]);      
}                                    

char	*downshift(const char *src)
{
	char	*newstr;

	newstr=strdup(src);
	strtolower(newstr);

	return(newstr);
}

char	*upshift(const char *src)
{
	char	*newstr;

	newstr=strdup(src);
	strtoupper(newstr);

	return(newstr);
}
