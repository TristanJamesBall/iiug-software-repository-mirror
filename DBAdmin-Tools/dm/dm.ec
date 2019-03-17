/*-----------------------------------------------------------------------------
Module: dm.ec
Author: David Coburn
Date:   07 September 1997
Comments:
	This program is designed to make some of the disk administration 
	chores for Informix OnLine a bit easier, especially those dealing 
	with disk sizing and space allocation.  Some of the summary 
	information is designed for regular reports to forewarn of possible
	sizing problems (running out of space, etc.).  Others provide more
	detailed look on a chunk by chunk basis of disk information.

Contents:
	dm.ec - Main program
	dm.h  - Header for main program

Warnings:
	Tested with Informix OnLine 7.22 only.  Compiles fine and runs on HPUX
	10.20.  Has been tested with other compilers, but I don't have access
	to an ANSI compiler, so if you use that sort of thing you're on your
	own. 

Comments:
	Please send comments and problems to coburn@scn.org.  

Copyright:
	Copyright 1997, David Coburn.  Permission is granted to use this
	however you really want, short of selling it.  Or using it in a book
	about how NOT to write code.

---------------------------------------------------------------------------- */
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <string.h>
#include <sys/utsname.h>

EXEC SQL include dm.h;

int main();
void setopts();
char *center();
char *get_time();
void disk_free();
void disk_map();
void disk_free_header();
void usage();
void sql_errors();

EXEC SQL BEGIN DECLARE SECTION;
	char query_str [ MAXQUERY ];
EXEC SQL END DECLARE SECTION;

int
main( argc, argv)
int argc;
char *argv[];
{
	int arg_val, c;

	EXEC SQL WHENEVER SQLERROR call sql_errors;
	setopts(argc,argv);
	if ( help )
	{
		usage(argv[0]);
	}
	else
	{
		stmt_str = "Establishing connection.";
		EXEC SQL connect to "sysmaster";
		if ( maponly )
			disk_map();
		else
			disk_free();
	}
	return ( 0 );
}

void 
disk_map()
{
	EXEC SQL BEGIN DECLARE SECTION;
		struct s_sysdbspaces dbspaces;
		struct s_syschunks chunks;
	EXEC SQL END DECLARE SECTION;
	char last_space[21];

	memset(last_space,0, sizeof(last_space));

	stmt_str = "Preparing disk map queries.";
	sprintf(query_str,"select %s %s %s %s from syschunks order by %s",
        "chknum, dbsnum, nxchknum, chksize, offset, nfree,",
        "is_offline, is_recovering, is_blobchunk, is_inconsistent,",
        "flags, fname, mfname, moffset, mis_offline, mis_recovering,",
        "mflags",
		"fname, offset");
	EXEC SQL prepare chunk_query2 from $query_str;

	sprintf(query_str,"select %s %s %s from sysdbspaces where dbsnum = ?",
		"dbsnum, name, owner, fchunk, nchunks,",
		"is_mirrored, is_blobspace, is_temp,",
		"flags");
	EXEC SQL prepare space_query2 from $query_str;

	stmt_str = "Declaring cursors for disk map queries.";
	EXEC SQL declare chunk_curs2 cursor for chunk_query2;
	EXEC SQL declare space_curs2 cursor for space_query2;

	stmt_str = "Opening outer disk map query.";
	EXEC SQL open chunk_curs2;

	if ( namert )
		printf("%3s %3s %-20s %8s %8s %8s %s\n", "Chk","Dbs",
			"  Name","Start","End","Free", "Space Name");
	else
		printf("%-20s %3s %3s %-20s %8s %8s %8s\n", "Space Name","Chk","Dbs",
			"  Name","Start","End","Free");
		
	for ( ;; )
	{
		stmt_str = "Fetching outer disk map query.";
		EXEC SQL fetch chunk_curs2 into :chunks;
		if ( strncmp(SQLSTATE,"00",2) ) break;
		stmt_str = "Opening inner disk map cursor.";
		EXEC SQL open space_curs2 using :chunks.dbsnum;
		stmt_str = "Fetching inner disk map cursor.";
		EXEC SQL fetch space_curs2 into :dbspaces;
		if ( strncmp(SQLSTATE,"00",2) ) 
		{
			printf("Error reading dbspace info for chunk %d.\n",chunks.dbsnum);
		}
		else
			if ( strncmp ( chunks.fname, last_space, sizeof ( chunks.fname ) ) )
			{
				if ( namert )
					printf("\n%3d %3d %20s %8d %8d %8d %s\n", 
						chunks.chknum, chunks.dbsnum,
						dbspaces.name, chunks.offset, 
						chunks.chksize + chunks.offset - 1, 
						chunks.nfree, chunks.fname);
				else
					printf("\n%20s %3d %3d %20s %8d %8d %8d\n", 
						chunks.fname, chunks.chknum, chunks.dbsnum,
						dbspaces.name, chunks.offset, 
						chunks.chksize + chunks.offset - 1, chunks.nfree);
				sprintf(last_space, "%s", chunks.fname );
			}
			else
			{
				if ( namert )
					printf("%3d %3d %20s %8d %8d %8d\n", 
						chunks.chknum, chunks.dbsnum, dbspaces.name, 
						chunks.offset, chunks.chksize + chunks.offset - 1, 
						chunks.nfree);
				else
					printf("%20s %3d %3d %20s %8d %8d %8d\n", " ", 
						chunks.chknum, chunks.dbsnum, dbspaces.name, 
						chunks.offset, chunks.chksize + chunks.offset - 1, 
						chunks.nfree);
			}
		}
}

void
disk_free()
{
	short new_space=0;
	int   num_spaces = 0;
	long  num_pages, pages_free;
	float pct_used;

	EXEC SQL BEGIN DECLARE SECTION;
		struct s_sysdbspaces dbspaces;
		struct s_syschunks chunks;
	EXEC SQL END DECLARE SECTION;

	disk_free_header();

	stmt_str = "Preparing first disk free query.";
	sprintf(query_str,"select %s %s %s from sysdbspaces ", 
		"dbsnum, name, owner, fchunk, nchunks,",
		"is_mirrored, is_blobspace, is_temp,",
		"flags");
	EXEC SQL prepare space_query from $query_str;
	stmt_str = "Preparing second disk free query.";
	sprintf(query_str,"select %s %s %s %s from %s where %s order by %s",
        "chknum, dbsnum, nxchknum, chksize, offset, nfree,",
        "is_offline, is_recovering, is_blobchunk, is_inconsistent,",
        "flags, fname, mfname, moffset, mis_offline, mis_recovering,",
        "mflags",
		"syschunks",
		"dbsnum = ?",
		"chknum"
		);

	EXEC SQL prepare chunk_query from $query_str;
	
	stmt_str = "Declaring cursors for disk free queries.";
	EXEC SQL declare space_curs cursor for space_query;
	EXEC SQL declare chunk_curs cursor for chunk_query;

	stmt_str = "Opening outer cursor for disk free queries.";
	EXEC SQL open space_curs;

	for ( ;; )
	{
		stmt_str = "Fetching inner disk free data.";
		EXEC SQL fetch space_curs into :dbspaces.dbsnum, :dbspaces.name,
			:dbspaces.owner, :dbspaces.fchunk, :dbspaces.nchunks,
        	:dbspaces.is_mirrored, :dbspaces.is_blobspace, :dbspaces.is_temp,
        	:dbspaces.flags;

		if ( strncmp(SQLSTATE,"00",2) ) break;
		num_spaces++;
		new_space = 1;
		if ( summary == TRUE )
		{
			if ( num_spaces == 1 ) 
				printf("  ID Space Name                    Size     Free\n");
		}
		else
			printf("  ID Space Name       Chunk   Offset     Size     ");
			printf("Free Device\n");
		printf("%4d %s", dbspaces.dbsnum, dbspaces.name);
		num_pages = 0;
		pages_free = 0;

		stmt_str = "Opening chunk cursor";
		EXEC SQL open chunk_curs using :dbspaces.dbsnum;
		for ( ;; )
		{
			stmt_str = "Fetching chunk cursor.";
			EXEC SQL fetch chunk_curs into :chunks;
			if ( strncmp(SQLSTATE,"00",2) ) break;
			num_pages += chunks.chksize;
			pages_free += chunks.nfree;
			if ( summary == FALSE )
			{ 
				if ( new_space == 0 ) 
				{
					printf("%27d %8d %8d %8d %s\n", chunks.chknum, 
						chunks.offset, chunks.chksize, 
						chunks.nfree, chunks.fname);
				}
				else
				{
					new_space = 0;
					printf("%4d %8d %8d %8d %s\n", 
						chunks.chknum, chunks.offset, chunks.chksize, 
						chunks.nfree, chunks.fname);
				}
			}
		}
		if ( summary == TRUE )
		{
			pct_used = (float) (num_pages-pages_free)*100/num_pages;
			printf("%15ld %8ld (%5.2f%%)",num_pages,pages_free,pct_used);
			if ( pct_used >= FLAG_PCT ) printf("***\n");
			else printf("\n");
		}
		else 
		{
			printf("Total: %38ld %8ld\n\n",num_pages,pages_free);
		}
		EXEC SQL close chunk_curs;
	}
}

char *
get_time ( )
{
	struct tm *time_struct;
	time_t curr_time;
	static char time_line[MAXLINE+1];

	curr_time = time( &curr_time );
	if ( curr_time == -1 )
	{
		return (char *) "Error reading time.\n" ;
	}
	else
	{
		time_struct = localtime ( &curr_time );
		if ( clockval == 12 )
			time_fmt = "%A %d-%b-%Y @ %I:%M:%S %p";
		strftime ( time_line, MAXLINE, time_fmt, time_struct );
		return time_line;
	}
}

void
disk_free_header()
{
	char  print_line[MAXLINE+1];
	char  *toprint;
	struct utsname name;
	
	toprint = center("D I S K   U T I L I Z A T I O N   R E P O R T");
	printf("%s\n\n",toprint);
	toprint = center( get_time ( ) );
	printf("%s\n\n",toprint);

	uname ( &name );
	sprintf(print_line,"        SERVER = %s", name.nodename);
	printf("%s\n",print_line);
	sprintf(print_line,"      ONCONFIG = %s", getenv("ONCONFIG"));
	printf("%s\n",print_line);
	sprintf(print_line,"INFORMIXSERVER = %s", getenv("INFORMIXSERVER"));
	printf("%s\n",print_line);
	sprintf(print_line,"   INFORMIXDIR = %s", getenv("INFORMIXDIR"));
	printf("%s\n",print_line);
	printf("\n");
}

char *
center ( text_string )
char *text_string;
{
	static char fmt_str[MAXLINE+1];
	int i;

	for ( i = 0; i < MAXLINE; i++ ) fmt_str[i] = ' ';
	fmt_str[MAXLINE+1] = '0';

	i = ( int ) ( ( MAXLINE-strlen ( text_string ) ) / 2 );
	for ( ; *text_string != '\0'; text_string++,i++ )
		fmt_str[i] = *text_string;
	fmt_str[i] = 0;
	return fmt_str;
}

void
setopts(argc, argv)
int argc;
char *argv[];
{
	int c;
	int errflg=0;

	extern char *optarg;
	extern int optind, optopt;

	if ( argc < 2 ) 
	{
		usage(argv[0]);
		exit ( 3 );
	}

	while ((c = getopt(argc,argv, "hsdmMt:T:")) != -1 )
		switch(c) 
		{
		case 'h':
			help = TRUE;
			break;
		case 's':
			summary = TRUE;
			break;
		case 'd':
			summary = FALSE;
			break;
		case 'm':
			maponly = TRUE;
			namert = FALSE;
			break;
		case 'M':
			maponly = TRUE;
			namert = TRUE;
			break;
		case 't':
			clockval = atoi ( optarg );
			if ( clockval != 12 && clockval != 24 )
			{
				fprintf(stderr,"Argument -t reqires an argument of either ");
				fprintf(stderr,"12 or 24.  (Default is 24.)\n");
				clockval = 12;
			}
			break;
		case 'T':
			time_fmt = optarg;
			break;
		case ':':
			fprintf(stderr,"Option -%c requires an argument\n",
				optopt);
			errflg++;
			break;
		case '?':
			fprintf(stderr,"Unrecognized option: -%c\n",optopt);
			errflg++;
		}

	if ( errflg )
	{
		usage(argv[0]);
		exit (2);
	}
}

void
usage(progname)
char *progname;
{
	short i;

	if ( progname == NULL ) progname = "dm";
	for ( i=0; helpdoc[i] != 0; i++ ) printf(helpdoc[i],progname);
}

void
sql_errors()
{
	EXEC SQL BEGIN DECLARE SECTION;
		int exception_count;
		int i;
		char sqlstate[6];
		char msg_txt[255];
	EXEC SQL END DECLARE SECTION;

	EXEC SQL WHENEVER ERROR goto errm_error;
	EXEC SQL get diagnostics :exception_count = NUMBER;

	fprintf(stderr,"\nERROR PROCESSING SQL: %s\n", stmt_str);
	for ( i = 1; i <= exception_count; i++ )
	{
		EXEC SQL get diagnostics exception :i
			:sqlstate = RETURNED_SQLSTATE,
			:msg_txt = MESSAGE_TEXT;

		fprintf(stderr,"\nItem %2d:\t%s %s\n",i,sqlstate,msg_txt);
	}
	fprintf(stderr,"\n");
	EXEC SQL WHENEVER SQLERROR call sql_errors;
	exit (4);
errm_error:
	fprintf(stderr,"Error processing error: terminating program.\n");
	exit (5);
}
