/* ------------------------------------------------------------------------- 
 * File       : 4tags.c
 * Author     : Lars Johansson (lajo@q8.dk)
 * Date       : 16/12/94
 * Purpose    : Creates tags for Informix 4gl file(s)
 *
 * Notice:
 * Permission to use, copy, modify, and distribute this software and
 * its documentation for any purpose is hereby granted without fee, provided
 * that the above copyright notices and this permission notice appear in
 * all copies of the software and related documentation.
 * 
 * THE SOFTWARE IS PROVIDED "AS-IS" AND WITHOUT WARRANTY OF ANY KIND,
 * EXPRESS, IMPLIED OR OTHERWISE, INCLUDING WITHOUT LIMITATION, ANY
 * WARRANTY OF MERCHANTABILITY OR FITNESS FOR A PARTICULAR PURPOSE.
 *
 * IN NO EVENT SHALL LARS JOHANSSON BE LIABLE FOR ANY SPECIAL, INCIDENTAL,
 * INDIRECT OR CONSEQUENTIAL DAMAGES OF ANY KIND, OR ANY DAMAGES WHATSOEVER
 * RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER OR NOT ADVISED OF THE
 * POSSIBILITY OF DAMAGE, AND ON ANY THEORY OF LIABILITY, ARISING OUT OF OR
 * IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
 * 
 * ------------------------------------------------------------------------- */
static char Copyright[] = "Copyright (c) 1994,1995 Lars Johansson";
static char sccs[] = "@(#)4tags.c	3.7 96/10/08 11:59:36";
#include <stdio.h>
#include <signal.h>
#include <search.h>

char *mem_error = "Sorry, no more memory";

int 		verbose;
int 		append;
int 		update;


int SaveTag1(void *Save );
int WriteTags(char *tmpname, char *mode);
int TagSort(const void *p1, const void *p2);
void ToUpperStr( char * InBuffer);
void rm_trail( char *str);

static		int 	Count=0;		
static		int 	Line=0;
static		long 	TotalLines=0;
static		int 	Debug=0;
static		long 	Compares=0;
static 		int 	Complain=1;
static		int		backward=0;
static		FILE	*OutFile;
static		void	*Tree_Head;

main( int argc, char **argv)
{

	FILE 		*fp, *outfp;
	char		tmpname[1024];
	char		omode[10];
	int			files=0;
	extern char	*optarg;
	extern int	optind;
	int			c;

	if ( argc < 2)
	{
		printhelp();
		exit(1);
	}
	append=1;
	strcpy(tmpname, "tags");
	strcpy(omode, "w");

	/* Get some options */
	while ((c =  getopt (argc, argv, "bo:qv?")) != -1 )
	{
		switch (c)
		{
			case 'o':
				strcpy(tmpname, optarg);
				break;
			case 'q': Complain=0; break;
			case 'v': verbose=1; break;
			case 'b': backward=1; break;
			case '?':
			default:
				printhelp();
				exit(1);

		}
	}

	/* 
	 * Rest of argv must be files - loop thru 'em 
	 */
	argc--;	
	for(; optind <= argc; optind++)
	{
		if ( (fp = fopen(argv[optind], "r")) != NULL)
		{
			MakeTag(fp, argv[optind]);
			fclose(fp);
			files++;
		}
		TotalLines+=Line;
		Line=0;
	}
	if (files)
	{
		WriteTags(tmpname, omode);
	}
	else
		if ( verbose )
			printf("No files processed\n");
	
	if ( verbose )
	{
		printf("%d Files Processed\n", files);
		printf("%d Lines Process\n", TotalLines);
		printf("%d Compares\n", Compares);
	}
}

/*
 * Make tags from the file 
 */
MakeTag(FILE *infile, char *filename)
{
	register char	*ip;	/* pointer to InBuffer */
	register char	*op;	/* Pointer to OutBuffer */
	register char	*sp;	/* Point to first char after 'FUNCTION'/'REPORT'*/
	register char	*tp;	/* pointer to Tag */
	char			InBuffer[2048];
	char			OutBuffer[2048];
	char			WorkBuffer[2024];
	int				Comment=0;
	char			Tag[100];
	int				rc;



	if ( verbose )
	{
		printf("%s %d\r", filename, 0);
		fflush(stdout);
	}

	while ( fgets(InBuffer, 2048, infile) && !feof(infile) )
	{
		ip=InBuffer;
		op=OutBuffer;
		Line++;

		if ( verbose  && !(Line % 100 ) )
		{
				printf("%s %d\r", filename, Line);
				fflush(stdout);
		}

		if ( Comment==3)
		{
			/* We have seen an unclosed '{'
			 * now search for '}'
			 */
			while (*ip )
			{
				/* We can skip white spaces */
				if ( *ip == ' ' || *ip == '\t')
				{
					ip++;
					continue;
				}
				if ( *ip == '}' )
				{
					/* Multi line comment ends here */
					Comment=0;
					break;
				}
				*ip++;

			}
			if ( Comment == 3 )
				continue;
		}
		else
			Comment=0;

		/* 
		 * If line does not start with [whitespace][fFtT]
		 * Then we don't make any further process on it
		 */
		while ( *ip )
		{
			if ( *ip == 'r' || *ip == 'R' || *ip == 'f' || *ip == 'F' )
				break;
			if ( (*ip >= 'A' && *ip <= 'z') || 
					*ip == '#' || 
					*ip == '\n' || 
					*ip == '"'  ||
					*ip == '-'  
				)
			{
				Comment++;
				break;
			}
			if ( *ip == '{' )
			{
				/* Lets check if this comment ends on this line */
				while (*ip )
				{
					if ( *ip == '}' )
					{
						/* Comments ends here */
						/* We need to fall through to the actual
						 * processing, because the might be a
						 * Function declaration after this comment */
						Comment=4;
						break;
					}
					*ip++;
				}
				if ( !Comment )
				{
					/* Comment span more lines */
					Comment = 3;
					break;
				}
			}
			*ip++;
		}
		if ( Comment == 4 || Comment == 0 )
			Comment=0;
		else
			continue;

		strcpy(WorkBuffer, InBuffer);
		ToUpperStr(WorkBuffer);

		ip = (WorkBuffer + (ip - InBuffer));

		if (strncmp(ip, "FUNCTION", 8)==0 || strncmp(ip, "REPORT", 6) ==0 )
		{
			/* 
			 * It's a FUNCTION or a REPORT
			 */
			if ( *ip == 'F')
			{
				ip+=8;
				/* Check if this really looks like a function/report decl. */
				if ( *ip != ' ' && *ip != '\t')
					continue;
			}
			else
			{
				ip+=6;
				tp=ip;
				/* Check if this really looks like a function/report decl. */
				if ( *ip != ' ' && *ip != '\t')
					continue;
				/* Check if not "REPORT TO" */
				op=Tag;
				while(*ip==' ' || *ip =='\t')
					++ip;
				while(*ip!=' ' && *ip !='\t')
				{
					/* If end of line breakout */
					if (*ip == '\n')
					{
						op=Tag;
						*op=0;
						break;
					}
					*op++ = *ip++;
				}
				*op=0;
				ToUpperStr(Tag);
				if (strcmp(Tag, "TO") == 0)
					continue;
				ip=tp;
			}



			sp = (InBuffer + (ip - WorkBuffer));
			ip=InBuffer;

			op=OutBuffer;
			tp = Tag;
			/* Skip white spaces */
			while (*sp == ' ' || *sp == '\t')
				sp++;

			while (*ip)
			{
				if ( *ip == '(')
				{
					*op++=*ip++;
					break;
				}
				else if (*sp == '(')
					*tp++=0;
				
				*op++=*ip++;
				*tp++=*sp++;
			}
			*op=0;
			*tp=0;
			rm_trail(Tag);
			sprintf(WorkBuffer, "%s\t%s %c^%s%c\n" 
					, Tag
					, filename
					, backward ? '?' : '/'
					, OutBuffer
					, backward ? '?' : '/'
					);
					
			rc= SaveTag1(WorkBuffer);
			if (rc && Complain )
			{
				printf("Duplicate tag: %s In file %s line %d\n",
					Tag, filename, Line);
			}
			if ( rc == 0 )
				Count++;

		}
	}
	if ( verbose )
	{
		printf("%s %d\n", filename, Line);
		fflush(stdout);
	}
}


/* 
 * toupper a string as the functionname says
 */
void ToUpperStr( char * InBuffer)
{
	register char *p = InBuffer;

	while (*p)
		*p++ = toupper(*p);
}

/*
 * Save A char strings in the array ONLY IF NOT ALREADY THERE !!
 * 
 */
int SaveTag1(void *Save )
{
	void	*rc;
	char	*p = (char*) malloc(strlen(Save)+2);
	char	*q;
	if ( p== NULL)
	{
		perror(mem_error);
		exit(99);
	}
	strcpy(p, Save);
	q = (char*)tfind(p, &Tree_Head, TagSort);
	if ( q == NULL )
	{
		strcpy(p, Save);
		rc = (void *)tsearch(p, &Tree_Head, TagSort);
		return(0);
	}
	else
		free(p);
	return(1);
}

/*
 * Sort function for qsort
 */
int TagSort(const void *p1, const void *p2)
{
	register  const char *c1, *c2;
	c1=p1;
	c2=p2;

	Compares++;
	while ( *c1 == *c2 && *c1 != '\t' && *c2 != '\t')
	{
		*c1++;
		*c2++;
	}
	if ( *c1 == '\t' && *c2 != '\t')
		return(-1);
	else if (*c2 == '\t' && *c1 != '\t')
		return(1);
	else if (*c1 != *c2)
	{
		if ( *c1 > *c2)
			return(1);
		else
			return(-1);
	}
	else
		return(0);
}

void TreeWalk( void *node, VISIT order, int level) 
{
	if ( order == postorder || order == leaf )
		fprintf(OutFile, "%s", *((char **)node));
}

/*
 * Writes all record saved in the tree
 */
int WriteTags(char *tmpname, char *mode)
{
	char				Buffer[2048];

	if (append )
	{
		if ((OutFile = fopen(tmpname, "r")) != NULL)
		{
			if (verbose) printf("Appending\n");
			while(fgets(Buffer, sizeof(Buffer)-1, OutFile))
			{
				SaveTag1(Buffer);
			}
			fclose(OutFile);
		}
		else
			if ( verbose )
				fprintf(stderr,
					"Cannot open %s for reading - continuing anyway\n"
					,tmpname);
	}
	unlink(tmpname);
	if ((OutFile = fopen(tmpname, mode)) == NULL)
	{
		perror("Cannot open tagfile");
		exit(1);
	}

	twalk(Tree_Head, TreeWalk);

	if (verbose )
		printf("%d Tags created\n", Count);
	fflush(OutFile);
	fclose(OutFile);
}

int printhelp()
{

	printf("4gltags - (Ver. 3.7) %s\n", Copyright);
	printf("Usage :4gltags [options] file(s)\n");
	printf("\toptions:\n");
	printf("\t -v verbose mode (show what's going on)\n");
	printf("\t -o FILE output to file instead of tags\n");
	printf("\t -b use backward search (default=forward)\n");
	printf("\t -q be quiet about duplicated tags\n");
}

void rm_trail( char *str)
{
	register char *p1=str;

	while(*p1 != '\0') p1++;
	p1--;
	while(*p1 == ' ')
		*p1-- = '\0';
}

