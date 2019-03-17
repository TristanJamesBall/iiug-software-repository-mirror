#include "dbweb.h"

#include <ctype.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <sys/types.h>

static const char   VER_DBUTIL_C[] ="@(#)C-Code dbutil.c 1.9@(#)";
static char *paramdef[]={   
	"id",                   
	"conn",                 
	"dbname",               
	"enttype",              
	"entname",              
};                          
																				
void paramadd(short id)
{
	#ifdef DEBUG
		fprintf(stdout, "IN: paramad  id:%d\n",id);
	#endif

	if (!(params[id]=(cmdline *)malloc(sizeof(cmdline))))
	{
		html_error("[memory] params structure");
		exit(DBW_ERR_MEMALLOC);
	}

	strcpy(params[id]->name,paramdef[id]);
	params[id]->value[0]='\0';
}

void logmode(short flags, char *logstr)           
{                                    
	#ifdef DEBUG
		fprintf(stdout, "IN: logmode  flags:%d logstr:%s\n",flags,logstr);
	#endif

	strcpy(logstr,"Logging ");
	if(flags==0)
		strcat(logstr,"None ");
	if(flags & 1)
		strcat(logstr,"Unbuffered  ");
	if(flags & 2)
		strcat(logstr,"Buffered ");
	if(flags & 4)
		strcat(logstr,"ANSI-compliant ");
	if(flags & 8)
		strcat(logstr,"Read-Only ");
	if(flags & 16)
		strcat(logstr,"NLS ");

}                                    

void dbsflags(short flags, char *logstr)           
{
	if(flags&1)
		strcat(logstr,"No Mirror");
	if(flags&2)
		strcat(logstr,"Mirrored");
	if(flags&4)
		strcat(logstr,"Mirroring Disabled");
	if(flags&8)
		strcat(logstr,"Newly Mirrored");
	if(flags&16)
		strcat(logstr,"Blobspace");
	if(flags&32)
		strcat(logstr,"Removable");
	if(flags&64)
		strcat(logstr,"Optical");
	if(flags&128)
		strcat(logstr,"Dropped Blobspace");
	if(flags&256)
		strcat(logstr,"Optical Stageblob");
	if(flags&512)
		strcat(logstr,"Being Recovered");
	if(flags&1024)
		strcat(logstr,"Physically Recovered");

}
void chkflags(short flags, char *logstr)           
{
	if(flags&16)
		strcat(logstr,"Mirror Chunk");
	if(flags&32)
		strcat(logstr,"Off-line");
	if(flags&64)
		strcat(logstr,"On-line");
	if(flags&128)
		strcat(logstr,"Recovery Mode");
	if(flags&256)
		strcat(logstr,"Recently Mirrored");
	if(flags&512)
		strcat(logstr,"Blobspace");
	if(flags&1024)
		strcat(logstr,"Being Dropped");
	if(flags&2048)
		strcat(logstr,"Optical StageBlob");
	if(flags&4096)
		strcat(logstr,"Inconsistent");
	if(flags&16384)
		strcat(logstr,"Temporary Log Space");
	if(flags&32768)
		strcat(logstr,"Added during roll forward");

}

char *stripowner(char *dest, char *src)
{
    char *t=dest;
	char *f=src;
	char *T;
	char tmpstr[1024];
    int squote=0;
	int dquote=0;

	tmpstr[0]='\0';

	T=tmpstr;
	if(dest!=src)
	    t+=strlen(dest);
	while(*f)
	{
	    switch (*f)
		{
	    	case '"':
				if(!squote)
		    		dquote++;
				*T=*f;
				T++;
				break;
	    	case '\'':
				if (!dquote)
		    		squote++;
				*T=*f;
				T++;
				break;
	    	case '.':
				if((squote == 2)||(dquote == 2))
				{
		    		T=tmpstr;
		    		squote=0;
					dquote=0;
				}
				else if(squote||dquote)
				{
		    		*T=*f;
		    		T++;
				}
				else
				{
		    		if(t!=f)
						*t=*f;
		    		t++;
				}
				break;
	    	default:
				if((dquote==2)||(squote==2))
				{
		    		if(T>tmpstr)
					{
						*T='\0';
						strcpy(t,tmpstr);
						t+=strlen(tmpstr);
						T=tmpstr;
		    		}
		    		squote=0;
					dquote=0;
				}else if(dquote==1||squote==1)
				{
		    		*T=*f;
		    		T++;
				} 
				else 
				{
		    		if(t!=f)
						*t=*f;
		    		t++;
				}
				break;
    	}
    	f++;
	}
	if(T>tmpstr)
	{
    	*T=(char)0;
    	strcpy(t,tmpstr);
	} 
	else
    	*t=(char)0;
    return dest;
}


/*
*/
void sptouscore(char *totrim, int entlen)
{
	int   i=0;

	#ifdef DEBUG
		fprintf(stdout, "IN: sptouscore:%s enlen:%d\n", totrim, entlen);
	#endif
 
	for(i=0;i<strlen(totrim);i++)
	{
		if(totrim[i]==' ')
			totrim[i]='_';
	}

	#ifdef DEBUG
		fprintf(stdout, "OUT: sptouscore totrim:%s<end> i:%d\n", totrim, i);
	#endif
}
