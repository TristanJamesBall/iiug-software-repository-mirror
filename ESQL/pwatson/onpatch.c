/*
 *
 *    This program is the property of Oninit LLC. 
 *
 *    This version of the code is distributed under the 
 *    GNU General Public Licence version 3, and is only 
 *    distributed under that version General Public Licence 
 *    to this code. 
 *    
 *    The master versions of the GPL at the GNU web sites:
 *    
 *    http://www.gnu.org/licenses/gpl.html
 *
 *    Copyright (c) 2010 by Oninit LLC
*/

#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <time.h>
#include <string.h>
#include <ctype.h>
#include <unistd.h>

#define	BYTE	        unsigned char
#define	DWORD	        unsigned long
#define ULONG	        unsigned long
#define	USHORT	        unsigned short
#define	WORD	        unsigned short

#define HIST_FILE       "onpatch_history"

#define	PATCH_BYTE		0x01
#define	PATCH_WORD		0x02
#define	PATCH_DWORD		0x04
#define	PATCH_STRING	0x08
#define	PATCH_STRINGN	0x10
#define	BYTE_SWAP		0x20
#define	UNDONE			0x40
#define	UNDO			0x80

#define	PATCH_STRINGS	(PATCH_STRING|PATCH_STRINGN)
#define	PATCH_MASK		(PATCH_BYTE|PATCH_WORD|PATCH_DWORD|PATCH_STRINGS)
#define RMNULL(x)       x[strlen(x)-1]='\0'

typedef struct history_t history_t;
struct history_t
{
	char       *file;
	ULONG       offset;
	USHORT      type;
	DWORD       data;
	DWORD       prev_data;
	USHORT      string_len;
	char       *string_data;
	char       *prev_string_data;
	time_t      ts;
};

void apply_patch(int fh,history_t *data);
void archive(history_t *entity);
void swap_word(WORD *p);
void swap_dword(DWORD *p);
void byebye(void);
void char_dump(char *src,int len,char *dst);
void char_dump_hex(char *src,int len,char *dst);
void char_hex_read(char *src,int len,char *dst);
void fail2open(void);
void flush_history(void);
void patchit(void);
void show_history(int cnt, char *file);
void tidy(void);
void undo(void);
void usage(char *pname);

int patch_byte  (int fh, ULONG offset, BYTE   data, BYTE  *prev);
int patch_word  (int fh, ULONG offset, WORD   data, WORD  *prev);
int patch_dword (int fh, ULONG offset, DWORD  data, DWORD *prev);
int patch_string(int fh, ULONG offset, char  *data, char *prev, USHORT len);
int init(void);

static const char  VER_ONPATCH_C[] ="onpatch.c 1.1";
int             histcnt;
char            hfile[256];
history_t       current;
history_t       history[256];

int main(int argc,char **argv)
{
	int			n;
	int         tn;
	char		ts[2048];

	if(argc<2)
		usage(argv[0]);

	memset(&current,0,sizeof(current));
	n=1;
	if(strcmp(argv[n],"-B")==0)
	{
		current.type|=BYTE_SWAP;
		n++;
	}

	if(strcmp(argv[n],"-b")==0)
	{
		current.type|=PATCH_BYTE;
		n++;
	}
	else if(strcmp(argv[n],"-w")==0)
	{
		current.type|=PATCH_WORD;
		n++;
	}
	else if(strcmp(argv[n],"-W")==0)
	{
		current.type|=PATCH_DWORD;
		n++;
	}
	else if(strcmp(argv[n],"-s")==0)
	{
		current.type|=PATCH_STRING;
		n++;
	}
	else if(strcmp(argv[n],"-S")==0)
	{
		current.type|=PATCH_STRINGN;
		n++;
	}
	else if(strcmp(argv[n],"-u")==0)
	{
		current.type|=UNDO;
		n++;
	}
	else if(strcmp(argv[n],"-l")==0)
	{
		n++;
		if(n>=argc)
		{
			init();
			show_history(256,NULL);
			tidy();
			return 0;
		}
		else if(n+1>=argc)
		{
			init();
			tn=atoi(argv[n]);
			sprintf(ts,"%d",tn);
			if(strcmp(ts,argv[n])==0)
				show_history(tn,NULL);
			else
				show_history(256,argv[n]);
			tidy();
			return 0;
		}
		else if(n+2>=argc)
		{
			init();
			tn=atoi(argv[n]);
			sprintf(ts,"%d",tn);
			if(strcmp(ts,argv[n])==0)
				show_history(tn,argv[n+1]);
			else
				show_history(atoi(argv[n+1]),argv[n]);
			tidy();
			return 0;
		}
	}
	else
		usage(argv[0]);

	if (n>=argc)
		usage(argv[0]);

	/* 
	*  Data 
	*/
	if((current.type&PATCH_STRINGS))
	{
		current.string_len=strlen(argv[n])+((current.type&PATCH_STRINGN)!=0);
		current.string_data=malloc(current.string_len*2);
		if(!current.string_data)
		{
			fprintf(stderr,"Memory allocation error.\n");
			return -1;
		}
		char_dump_hex(argv[n],current.string_len,current.string_data);
		current.prev_string_data = malloc(current.string_len*21);
		if(!current.prev_string_data)
		{
			fprintf(stderr,"Memory allocation error.\n");
			if (current.string_data) free(current.string_data);
			return -1;
		}
		memset(current.prev_string_data,0,sizeof(current.string_len*2));
		n++;
	}
	else
	{
		current.data=strtoul(argv[n],NULL,0);
		n++;
	}

	if(n>=argc)
	{
		if(current.string_data) 
			free(current.string_data);
		if(current.prev_string_data) 
			free(current.prev_string_data);
		usage(argv[0]);
	}

	if(!(current.type&UNDO))
	{
		current.offset = strtoul(argv[n],NULL,0);
		n++;
	}

	if(n>=argc||n+1!=argc)
	{
		if (current.string_data) 
			free(current.string_data);
		if (current.prev_string_data) 
			free(current.prev_string_data);
		usage(argv[0]);
	}

	current.file = malloc(strlen(argv[n])+1);
	if(!current.file)
	{
		if(current.string_data) 
			free(current.string_data);
		if(current.prev_string_data) 
			free(current.prev_string_data);
		fprintf(stderr,"Memory allocation error.\n");
		return -1;
	}
	strcpy(current.file,argv[n]);

	time(&current.ts);

	/* 
		Well it all looks good so lets chance fixing the problem
	*/

	init();
	if(current.type&UNDO)
		undo();
	else
		patchit();
	archive(&current);
	
	flush_history();
	tidy();
	return 0;
}

void char_dump(char *src,int len,char *dst)
{
	char		buf[2];
	int 		i;

	buf[1]='\0';
	for(i=0;i<len;i++)
	{
		if(isprint(src[i]))
		{
			buf[0]=src[i];
			strcat(dst,buf);
		}
		else
			strcat(dst,".");
	}
}

void char_dump_hex(char *src,int len,char *dst)
{
	char		buf[3];
	int 		i;

	for(i=0;i<len;i++)
	{
		sprintf(buf,"%02x",src[i]);
		strcat(dst,buf);
	}
	dst[len*2]='\0';
}

void char_hex_read(char *src,int len,char *dst)
{
	char		buf[5];
	char		ch;
	int 		i;

	for(i=0;i<len;i++)
	{
		strncpy(buf,&src[i*2],2);
		buf[2]='\0';
		ch=(char)strtoul(buf,NULL,16);
		dst[i] = ch;
	}
	dst[len]='\0';
}

int init()
{
	FILE          *fp;
	history_t     *hist;
	char           buf[2048];
	char          *home;
	char          *fphist;

	histcnt = 0;

	/*
		Work out where we are going to store things and make sure we can
	*/
	fphist=getenv("FILE_PATCH_HISTORY");
	if(fphist)
		strcpy(hfile,fphist);
	else
	{
		home=getenv("HOME");
		if(home)
			sprintf(hfile,"%s/%s",home,HIST_FILE);
		else
			sprintf(hfile,"%s",HIST_FILE);
	}

	if((fp=fopen(hfile,"w+"))==NULL)
	{
		fprintf(stderr,"Failed to open history file.\n");
		return -1;
	}
	printf("History will be written to %s\n",hfile);

	hist=&history[0];
	while(fgets(buf,2048,fp)&&histcnt<256)
	{
		RMNULL(buf);
		hist->file = malloc(strlen(buf)+1);
		if(!hist->file) 
			break;
		strcpy(hist->file,buf);
		if (!fgets(buf,2048,fp))
		{
			free(hist->file);
			break;
		}
		RMNULL(buf);
		hist->offset=strtoul(buf,NULL,16);
		if(!fgets(buf,2048,fp))
		{
			free(hist->file);
			break;
		}
		RMNULL(buf);
		hist->type=(unsigned int)strtoul(buf,NULL,16);
		if(!fgets(buf,2048,fp))
		{
			free(hist->file);
			break;
		}
		RMNULL(buf);
		hist->string_len = (unsigned int)strtoul(buf,NULL,16);
		if (!fgets(buf,2048,fp))
		{
			free(hist->file);
			break;
		}
		RMNULL(buf);
		if((hist->type&PATCH_STRINGS))
		{
			hist->data = 0L;
			hist->prev_data = 0L;
			hist->string_data = malloc(hist->string_len*2);
			if (!hist->string_data)
			{
				free(hist->file);
				break;
			}
			strncpy(hist->string_data,buf,hist->string_len*2);
			if (!fgets(buf,2048,fp))
			{
				if (hist->string_data) free(hist->string_data);
				free(hist->file);
				break;
			}
			RMNULL(buf);
			hist->prev_string_data = malloc(hist->string_len*2);
			if (!hist->prev_string_data)
			{
				if (hist->string_data) free(hist->string_data);
				free(hist->file);
				break;
			}
			strncpy(hist->prev_string_data,buf,hist->string_len*2);
		}
		else
		{
			hist->data = strtoul(buf,NULL,16);
			if (!fgets(buf,2048,fp))
			{
				free(hist->file);
				break;
			}
			RMNULL(buf);
			hist->prev_data = strtoul(buf,NULL,16);
			hist->string_data = NULL;
			hist->prev_string_data = NULL;
		}
		if (!fgets(buf,2048,fp))
		{
			free(hist->file);
			if (hist->string_data) free(hist->string_data);
			break;
		}
		RMNULL(buf);
		hist->ts = strtoul(buf,NULL,16);
		hist++;
		histcnt++;
	}
	fclose(fp);

	return 0;
}

void tidy()
{
	int			i;

	for (i=0;i<histcnt;i++)
	{
		if(history[i].file) 
			free(history[i].file);
		if(history[i].string_data) 
			free(history[i].string_data);
		if(history[i].prev_string_data) 
			free(history[i].prev_string_data);
	}
	histcnt = 0;
}

void flush_history()
{
	FILE  *fp;
	int     i;

	if((fp=fopen(hfile,"w+"))==NULL)
		fprintf(stderr,"Failed to open history file.\n");
	else
	{
		for(i=0;i<histcnt;i++)
		{
			if(history[i].string_data)
				fprintf(fp,"%s\n%08lx\n%02x\n%04x\n%s\n%s\n%08lx\n",
					history[i].file,
					history[i].offset,
					history[i].type,
					history[i].string_len,
					history[i].string_data,
					history[i].prev_string_data,
					history[i].ts);
			else
				fprintf(fp,"%s\n%08lx\n%02x\n%04x\n%08lx\n%08lx\n%08lx\n",
					history[i].file,
					history[i].offset,
					history[i].type,
					history[i].string_len,
					history[i].data,
					history[i].prev_data,
					history[i].ts);
		}
		fflush(fp);
		fclose(fp);
	}
}

void archive(history_t *entity)
{
	int			i;

	if(histcnt==256)
	{
		if(history[255].file) 
			free(history[255].file);
		if(history[255].string_data) 
			free(history[255].string_data);
		if(history[255].prev_string_data) 
			free(history[255].prev_string_data);
		histcnt--;
	}

	for(i=histcnt;i>0;i--)
		history[i]=history[i-1];

	history[0]=*entity;
	histcnt++;
}

void show_history(int cnt, char *file)
{
	history_t     *hist;
	int            i;
	int            n;
	char           buf[2048];
	char           line[2048];
	char           lndata[2048];
	char           lnprevdata[2048];
	struct tm     *now;
	struct tm     *tm;

	printf("History: [%s]\n-------\n",hfile);
	hist=&history[0];
	n=0;
	now=localtime(&hist->ts);
	printf("%02d/%02d/%02d\n\n",now->tm_mday,now->tm_mon+1,now->tm_year);

	for(i=0;n<cnt&&i<histcnt;i++)
	{
		if(file&&strcmp(file,hist->file)!=0)
		{
			hist++;
			continue;
		}
		tm=localtime(&hist->ts);
		if(tm->tm_mday!=now->tm_mday||tm->tm_mon!=now->tm_mon||tm->tm_year!=now->tm_year)
		{
			now=tm;
			printf("\n%02d/%02d/%02d\n\n",now->tm_mday,now->tm_mon+1,now->tm_year);
		}
		if(tm->tm_hour==0&&tm->tm_min==0&&tm->tm_sec==0)
			printf("[undo]       ");
		else
			printf("%3d> %02d:%02d:%02d",i,tm->tm_hour,tm->tm_min,tm->tm_sec);

		if((hist->type&UNDONE))
			strcpy(line,"* ");
		else
			strcpy(line,"  ");

		strcat(line,hist->file);
		if (strlen(line)>40)
		{
			strcpy(line+3,line+strlen(line)-37);
			line[0]=line[1]=line[2]='.';
		}
		sprintf(lndata,", offset=0x%08lx",hist->offset);
		strcat(line,lndata);
		printf("%s\n",line);
		strcpy(line,"              flags: ----");
		if((hist->type&UNDO))
			line[21]='U';
		else if((hist->type&UNDONE))
			line[21]='u';

		if((hist->type&PATCH_MASK))
		{
			if((hist->type&BYTE_SWAP))
				line[22]='B';
				
			switch((hist->type&PATCH_MASK))
			{
				case PATCH_BYTE:
					line[24]='b';
					sprintf(lndata,"data=0x%02lx",hist->data);
					sprintf(lnprevdata,"prev=0x%02lx",hist->prev_data);
					break;
				case PATCH_WORD:
					line[24]='w';
					sprintf(lndata,"data=0x%04lx",hist->data);
					sprintf(lnprevdata,"prev=0x%04lx",hist->prev_data);
					break;
				case PATCH_DWORD:
					line[23]='d';
					line[24]='w';
					sprintf(lndata,"data=0x%08lx",hist->data);
					sprintf(lnprevdata,"prev=0x%08lx",hist->prev_data);
					break;
				case PATCH_STRING:
					line[24]='s';
					strcpy(lndata,"data=");
					char_hex_read(hist->string_data,hist->string_len,buf);
					char_dump(buf,hist->string_len,lndata+5);
					strcpy(lnprevdata,"prev=");
					char_hex_read(hist->prev_string_data,hist->string_len,buf);
					char_dump(buf,hist->string_len,lnprevdata+5);
					break;
				case PATCH_STRINGN:
					line[23]='s';
					line[24]='n';
					strcpy(lndata,"data=");
					char_hex_read(hist->string_data,hist->string_len,buf);
					char_dump(buf,hist->string_len,lndata+5);
					strcpy(lnprevdata,"prev=");
					char_hex_read(hist->prev_string_data,hist->string_len,buf);
					char_dump(buf,hist->string_len,lnprevdata+5);
					break;
				default:
					strcpy(lndata,"data=???");
					strcpy(lnprevdata,"prev=???");
					break;
			}

			while (strlen(line)<27) 
				strcat(line," ");
			if (strlen(lndata)>20)
			{
				lndata[17]='\0';
				strcat(lndata,"...");
			}

			while (strlen(lndata)<22) 
				strcat(lndata," ");
			if (strlen(lnprevdata)>20)
			{
				lnprevdata[17]='\0';
				strcat(lnprevdata,"...");
			}
			while (strlen(lnprevdata)<22) 
				strcat(lnprevdata," ");
			printf("%s %s%s\n",line,lndata,lnprevdata);
		}
		else
			printf("%s\n",line);

		hist++;
		n++;
	}
	printf("\n\n");
}

/*
	Just swap tthe word around
*/
void swap_word(WORD *p)
{
	BYTE      *bp;
	BYTE       tb;

	if(!p) 
		return;

	bp=(BYTE *)p;
	tb=bp[0];
	bp[0]=bp[1];
	bp[1]=tb;
}

/*
	Just swap the word around but this time its a double
*/
void swap_dword(DWORD *p)
{
	BYTE      *bp;
	BYTE       tb;

	if (!p) return;

	bp=(BYTE *)p;
	tb=bp[0];
	bp[0]=bp[3];
	bp[3]=tb;
	tb=bp[1];
	bp[1]=bp[2];
	bp[2]=tb;
}

int patch_byte(int fh,ULONG offset,BYTE data,BYTE *prev)
{
	if(!prev)
		return -1;

	if(lseek(fh,offset,SEEK_SET)<0) 
		return -1;
	if(read(fh,prev,sizeof(data))!=sizeof(data)) 
		return -1;
	if(lseek(fh,offset,SEEK_SET)<0) 
		return -1;
	if(write(fh,&data,sizeof(data))!=sizeof(data)) 
		return -1;

	return 0;
}

int patch_word(int fh,ULONG offset,WORD data,WORD *prev)
{
	if(!prev)
		return -1;

	if(lseek(fh,offset,SEEK_SET)<0) 
		return -1;
	if(read(fh,prev,sizeof(data))!=sizeof(data)) 
		return -1;
	if(lseek(fh,offset,SEEK_SET)<0) 
		return -1;
	if(write(fh,&data,sizeof(data))!=sizeof(data)) 
		return -1;

	return 0;
}

int patch_dword(int fh,ULONG offset,DWORD data,DWORD *prev)
{
	if(!prev) 
		return -1;

	if(lseek(fh,offset,SEEK_SET)<0) 
		return -1;
	if(read(fh,prev,sizeof(data))!=sizeof(data)) 
		return -1;
	if(lseek(fh,offset,SEEK_SET)<0) 
		return -1;
	if(write(fh,&data,sizeof(data))!=sizeof(data)) 
		return -1;

	return 0;
}

int patch_string(int fh,ULONG offset,char * data,char *prev, USHORT len)
{
	char		buf[2048];
	char		bufp[2048];

	if(!data||!prev) 
		return -1;

	char_hex_read(data,len,buf);

	if (lseek(fh,offset,SEEK_SET)<0) 
		return -1;
	if (read(fh,bufp,len)!=len) 
		return -1;
	if (lseek(fh,offset,SEEK_SET)<0) 
		return -1;
	if (write(fh,buf,len)!=len) 
		return -1;

	char_dump_hex(bufp,len,prev);

	return 0;
}

void apply_patch(int fh,history_t *data)
{
	if (!data) 
		return;

	if((data->type&BYTE_SWAP))
	{
		switch((data->type&0x1f))
		{
			case PATCH_WORD:
				swap_word(((WORD *)&data->data)+1);
				break;
			case PATCH_DWORD:
				swap_dword(&data->data);
				break;
			default:
				printf("Warning: Cannot byte-swap specified type.\n");
				break;
		}
	}
	if((data->type&PATCH_STRINGS)&&(patch_string(fh,data->offset, data->string_data, data->prev_string_data, data->string_len)!=0))
		byebye();
	else if((data->type&PATCH_BYTE)&&(patch_byte(fh,data->offset,data->data, ((BYTE *)&data->prev_data)+3)!=0))
		byebye();
	else if((data->type&PATCH_WORD)&&(patch_word(fh,data->offset,data->data, ((WORD *)&data->prev_data)+1)!=0))
		byebye();
	else if((data->type&PATCH_DWORD)&&(patch_dword(fh,data->offset,data->data,&data->prev_data)!=0))
		byebye();
	else
	{
		fprintf(stderr,"ERROR: unknown data type for patch.\n");
		exit(-2);
	}

	if ((data->type&BYTE_SWAP))
	{
		switch ((data->type&0x1f))
		{
			case PATCH_WORD:
				swap_word(((WORD *)&data->prev_data)+1);
				break;
			case PATCH_DWORD:
				swap_dword(&data->prev_data);
				break;
			default:
				break;
		}
	}
}

void byebye()
{
	printf("Patch attempt failed. Aborting...\n");
	exit(-2);
}

void fail2open()
{
	fprintf(stderr,"Unable to open file [%s].\n",current.file);
	exit(-2);
}

void patchit()
{
	int		fh;

	if((fh=open(current.file,O_RDWR))==-1)
		fail2open();

	apply_patch(fh,&current);

	close(fh);
}

void undo()
{
	int         i;
	int         n;
	history_t   entity;
	DWORD       t;
	char       *tp;
	int         fh;

	if((fh=open(current.file,O_RDWR))==-1)
		fail2open();

	if(current.data>0)
	{
		n=0;
		for(i=0;i<histcnt;i++)
		{
			if (!(history[i].type&(UNDO|UNDONE))&&
				strcmp(history[i].file,current.file)==0)
			{
				entity=history[i];
				t=entity.data;
				entity.data=entity.prev_data;
				entity.prev_data=t;
				tp=entity.string_data;
				entity.string_data=entity.prev_string_data;
				entity.prev_string_data=tp;
				apply_patch(fh,&entity);
				history[i].type|=UNDONE;
				entity.type|=UNDO;
				entity.ts=0;
				archive(&entity);
				n++;
				i++;
			}
			if (n>=current.data)
				break;
		}
	}
	close(fh);
}

void usage(char *pname)
{
	printf("Usage: %s [-B] [-b|-w|-W|-s|-S|-u|-l] <data> [<offset>] <file>\n", pname);
	printf("\t-B  byte-swap word & double word values\n");
	printf("\t-b  patch a byte\n");
	printf("\t-w  patch a word\n");
	printf("\t-W  patch a double word\n");
	printf("\t-l  list history\n");
	printf("\t\tOptional: <data> <file>\n");
	printf("\t\t<data> = number of entries\n");
	printf("\t\t<file> = list entries for this file\n");
	printf("\t-s  patch a string exclude null terminator\n");
	printf("\t-S  patch a string include null terminator\n");
	printf("\t\tMandatory: <data> <offset> <file>\n");
	printf("\t\t<data> = data byte(s) to write\n");
	printf("\t\t<offset> = point in file to patch\n");
	printf("\t\t<file> = filename to patch\n");
	printf("\t-u  undo patch\n");
	printf("\t\tMandatory: <data>, <file>\n");
	printf("\t\t<data> = number of entries to undo\n");
	printf("\t\t<file> = filename to undo patch for\n");
	printf("\t[%s] %s %s\n",VER_ONPATCH_C,__DATE__,__TIME__);
	exit(2);

}

