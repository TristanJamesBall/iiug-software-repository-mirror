/*-----------------------------------------------------------------------------
Module: dm.h
Author: David Coburn
Date:   07 September 1997
Comments:
	Header file to use with dm.ec.  See that one for details.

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
EXEC SQL BEGIN DECLARE SECTION;

	typedef struct s_sysdbspaces {
		short dbsnum;			/* smallint */
		char  name[19];			/* char(18) */
		char  owner[9];			/* char(8)  */
		short fchunk;			/* smallint */
		short nchunks;			/* smallint */
		int   is_mirrored;		/* integer  */
		int   is_blobspace;		/* integer  */
		int   is_temp;			/* integer  */
		short flags;			/* smallint */
	} dbspaceinfo;

	typedef struct s_syschunks {
		short chknum;			/* smallint */
		short dbsnum;			/* smallint */
		short nxchknum;			/* smallint */
		int   chksize;			/* integer  */
		int   offset;			/* integer  */
		int   nfree;			/* integer  */
		int   is_offline;		/* integer  */
		int   is_recovering;	/* integer  */
		int   is_blobchunk;		/* integer  */
		int   is_inconsistent;	/* integer  */
		short flags;			/* smallint */
		string fname[129];		/* char(128 */
		char  mfname[129];		/* char(128 */
		int   moffset;			/* integer  */
		int   mis_offline;		/* integer  */
		int   mis_recovering;	/* integer  */
		short mflags;			/* smallint */
	} chunkinfo;

EXEC SQL END DECLARE SECTION;

char *helpdoc[] = {
	"Usage:\n",
	"\t%s [-h | -s | -d | -m | -M | -t {12|24} | -T]\n",
	"\n",
	"Where:\r",
	"\t-h\tprint this help file;\n",
	"\t-s\tprint summary data only (suitable for cron report);\n",
	"\t-d\tdetail report;\n",
	"\t-m\tdisk layout mappings\n",
	"\t-M\tdisk layout mappings (Physical name on right)\n",
	"\t-t\ttime format; valid values are 12 and 24\n",
	"\t-T\ttime format; requires string argument as follows\n",
	"\n",
	"Time formats for the -T option follow arguments for strftime(3c).  See\n",
	"your man pages for details.  Some common arguments are:\n\n",
	"  %%a  Abbreviated weekday name     %%I  Hour as a number [01,12]\n",
	"  %%A  Full weekday name            %%m  Month as a number [01,12]\n",
	"  %%b  Abbreviated month name       %%M  Minute as a number [00,59]\n",
	"  %%B  Full month name              %%p  Local AM or PM\n",
	"  %%C  The century number [00,99]   %%T  The time (%%H:%%M:%%S)\n",
	"  %%d  Numeric day of month [01,31] %%Y  4 digit year (e.g., 1997)\n",
	"  %%e  Numeric day of month [1,31]  %%C  2 digit year (e.g., 97)\n",
	"  %%H  Hour as a number [00,23]     %%Z  Time zone name\n",
	0
};

#ifndef TRUE
#define TRUE  (1)
#define FALSE (0)
#endif

#define MAXLINE 80
#define MAXQUERY 2048
#define FLAG_PCT 80

short summary  = TRUE;
short maponly  = FALSE;
short help     = FALSE;
short clockval = 24;
short namert   = FALSE;

char *stmt_str;
char *time_fmt = "%A %d-%b-%Y @ %H:%M:%S";
