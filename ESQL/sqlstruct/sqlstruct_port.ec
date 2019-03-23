/*
Program Id: sqlstructure

Program Description: this program will generate a "C" struct for a
                     specified SQL statement. 

Author: Art S. Kagel from original myschema.ec 

Date: May of 1992  

Version: 1.0

Comments:    

Revisions:

Usage:    sqlstructure -n structname [-F sqlfile] [-h host] [-f|-c|-m|-s] [-?] -d database [filename]

RCS Header
----------
$Header: /home/kagel/utils/RCS/sqlstruct_port.ec,v 1.4 2002/12/26 20:05:11 kagel Exp $

RCS Log
-------
$Log: sqlstruct_port.ec,v $
Revision 1.4  2002/12/26 20:05:11  kagel
Removed a header reference.

Revision 1.3  2002/12/26 20:03:41  kagel
Added more types.

Revision 1.2  2002/12/26 18:30:53  kagel
Updated revision with latest features.
new datatypes support and bug fix for longer SQL.

Revision 1.2  2002/12/26 18:23:48  kagel
Tweeking usage and version.

Revision 1.1  2001/06/15 17:58:47  kagel
Cloned from Bloomberg specific version.

# Revision 1.2  1995/05/04  15:07:53  kagel
# Added ESQL and FORTRAN support I think?!?!?!
#
# Revision 1.1  1994/09/02  15:16:09  kagel
# Initial revision
# Cloned from dbstruct.ec
#

*/
#include <stdlib.h>
#include <stdio.h>
#include <sys/types.h>
#if defined(__sysv__) || defined(i386)
#include <string.h>
#else
#include <strings.h>
#endif
#include <errno.h>

EXEC SQL INCLUDE sqlca;
EXEC SQL INCLUDE sqlda;
EXEC SQL INCLUDE sqltypes;
EXEC SQL INCLUDE sqlstype;
EXEC SQL INCLUDE decimal;
EXEC SQL INCLUDE datetime;
EXEC SQL INCLUDE varchar;
EXEC SQL INCLUDE locator;
EXEC SQL INCLUDE blob;
EXEC SQL INCLUDE int8;

static char rcs_header[] = "$Header: /home/kagel/utils/RCS/sqlstruct_port.ec,v 1.4 2002/12/26 20:05:11 kagel Exp $";
static char VersionString[] = "$Revision: 1.4 $";
extern struct sqlca_s sqlca;

EXEC SQL BEGIN DECLARE SECTION;

typedef struct QDATA_RETN_S {
        string appid[10];
        string progid[10];
        short col_seq;
        short sqltype;
        short ret_len;
        dtime_t timestamp;  /* DATETIME */
} qdata_retn_t;

qdata_retn_t *conversions;
long nconverts, cnvrt;

char databasename[19], host[19], statement[2048], connection[41];
char database[38], tablename[19], dbspace[57];
string appid[10], progid[10];
string stmtline[76], chartype[20];
char *sqlstr = (char *)NULL;
char strname[1025] = "";
short seq;
long incr = 1;

EXEC SQL END DECLARE SECTION;

#define TBSFACT 16777216L
#define FALSE (0)
#define TRUE (!FALSE)
#define SQLINCR 2048

typedef enum { pt_sql, pt_file, pt_stdin } prompt_type;

void usage( char *program );
void rexit( int );

int main(int argc, char *argv[])
{
    int i, j, c, errflag=0, dflag=0, tflag=0, hflag=0, eflag=0, allows_nulls;
    FILE *outfile = stdout, *infile = stdin;
    char filename[1025];
    static char sqlfilename[1025];
    prompt_type prompt;
    char *nl, *end, line[1025];
    long sqllen = 0, sqlmax = 0;
    int newline;
    ifx_sqlda_t *dastruct;
    ifx_sqlvar_t *col;

    strcpy( chartype, "none" );
    strcpy( tablename, "*" );
    host[0] = (char)0;
    prompt = pt_sql;

    while ((c = getopt(argc, argv, "Vd:h:fcmseF:n:?")) != EOF){
        switch(c) {
	case 'V':
	    fprintf( stderr,
		     "\n%s: %s\n"
		     "\tCopyright 2000-2003 by Art S. Kagel\n"
		     "\tLicense for private usage (including use by "
		     "commercial enterprise\n"
		     "\tfor its own needs) is granted.  Commercial and "
		     "exploitation rights\n"
		     "\tare reserved.\n\n",
		     argv[0],
		     strtok( VersionString, "$" ) );
	    exit(0);
	    break;
	case 'n':
	    strncpy( strname, optarg, 1025 );
	    break;
	case 'c':
	    strcpy( chartype, "char" );
	    incr = 1;
	    break;
	case 'f':
	    strcpy( chartype, "fixchar" );
	    incr = 0;
	    break;
	case 's':
	    strcpy( chartype, "string" );
	    incr = 1;
	    break;
	case 'd':
	    if (dflag)
		errflag++;
	    else {
		dflag++;
		strncpy(databasename, optarg, 18);
		databasename[18] = (char)0;
	    }
	    break;
	case 'h':
	    if (hflag)
		errflag++;
	    else {
		hflag++;
		strncpy(host, optarg, 18);
		host[18] = (char)0;
	    }
	    break;
	case 'e':
	    eflag = !eflag;
	    break;
	case 'F':
	    /* Use file containing SQL text. */
	    if (prompt != pt_sql) {
		fprintf( stderr, "Only one -F option permitted!\n" );
		errflag++;
	    }
	    prompt = pt_file;
	    strncpy( sqlfilename, optarg, 1025 );
	    if (strcmp( sqlfilename, "-" ) == 0)
		prompt = pt_stdin;
	    break;
	  case '?':
	  default:
	    errflag++;
	    break;
        }
    }

    if (optind < argc) {
	strcpy( filename, argv[optind] );
	outfile = fopen( filename, "w" );
	if (!outfile) {
	    fprintf( stderr, "Cannot open output: %s.\n", filename );
	    exit(3);
	}
    }

    if (errflag){
	usage( argv[0] );
        exit (1);
    }

    if (dflag == 0) {
	fprintf( stderr, "Database is required.\n" );
	usage( argv[0] );
        exit (1);
    }

    if (strcmp(databasename,"")==0)
    {
	fprintf( stderr, "Database is required.\n" );
	usage( argv[0] );
        exit (1);
    }

    if (strlen(strname) <= 0) {
	fprintf( stderr, "Structure name (-n<name>) required!\n" );
	usage( argv[0] );
	exit(1);
    }

    strcpy( connection, databasename );
    if (hflag) {
	strcat( connection, "@" );
	strcat( connection, host );
	EXEC SQL
	    CONNECT TO :connection;
    } else {
	EXEC SQL DATABASE :connection;
    }
    if ( sqlca.sqlcode )
    {
        fprintf( stderr,
		"Cannot access host (%s) & database (%s); error=%d\n",
		host,
		databasename,
		sqlca.sqlcode );
        rexit(1);
    }

    if (prompt == pt_file) {
	infile = fopen( sqlfilename, "r" );
    } else if (prompt == pt_stdin)
	infile = stdin;
	
    end = (char *)0;
    newline = 0;
    sqlmax = SQLINCR;
    sqlstr = (char *)malloc( sqlmax );
    if (!sqlstr) {
	fprintf( stderr,
		 "Error allocating SQL string.  Errno = %d.\n",
		 errno );
	exit(1);
    }
    sqlstr[0] = (char)0;
    sqllen = 0;
    if (prompt != pt_file)
	fprintf( stderr, "> " );
    while (fgets( line, 1025, infile )) {
	newline = ((nl = strchr( line, '\n' )) != (char *)0);
	if (newline)
	    *nl = (char)0;
	if ((end = strchr( line, ';' )) != (char *)0)
	    *end = (char)0;
	sqllen += strlen(line);
	if (sqllen+2 >= sqlmax) {
	    while (sqllen >= sqlmax)
		sqlmax += SQLINCR;
	    errno = 0;
	    sqlstr = (char *)realloc( sqlstr, sqlmax );
	    if (!sqlstr || errno) {
		fprintf( stderr,
			 "Error expanding SQL string.  Errno = %d.\n",
			 errno );
		exit(1);
	    }
	}
	strcat( sqlstr, line );
	if (newline) {
	    strcat( sqlstr, " " );
	    sqllen++;
	}

	if (end)
	    break;
	newline = 0;
	if (prompt != pt_file)
	    fprintf( stderr, "> " );
    }
    strcat( sqlstr, ";\n" );
	
    if (ferror( infile )) {
	fprintf( stderr, "Error reading SQL.  Errno=%d.\n", errno );
	exit(1);
    }

    if (strcmp( chartype, "none" ) == 0)
	if (eflag)
	    strcpy( chartype, "string" );
	else
	    strcpy( chartype, "char" );

    EXEC SQL
	PREPARE stmt1 FROM :sqlstr;
    if (sqlca.sqlcode) {
	fprintf( stderr,
		"Cannot PREPARE statement, error: %d.\n",
		sqlca.sqlcode );
	fprintf( stderr, "Error at character %d.\nStatement is:\n",
		sqlca.sqlerrd[4] );
	fprintf( stderr, "%s\n", sqlstr );
	rexit(2);
    }

    EXEC SQL DESCRIBE stmt1 INTO dastruct;
    if (sqlca.sqlcode < 0) {
	fprintf( stderr,
		"Cannot DESCRIBE statement, error: %d.\n",
		sqlca.sqlcode );
	fprintf( stderr, sqlstr );
	rexit(2);
    }

    if (sqlca.sqlcode != (SQ_SELECT - SQ_SELECT)
	&& sqlca.sqlcode != SQ_SELINTO
	&& sqlca.sqlcode != SQ_EXECPROC)
    {
	fprintf( stderr,
		 "Statement does not return data! Type=%d.\n",
		 sqlca.sqlcode );
	fprintf( stderr, "%s\n", sqlstr );
	rexit(1);
    } else if (sqlca.sqlcode == SQ_EXECPROC && dastruct->sqld <= 0) {
	fprintf( stderr, "Stored procedure does not return data!\n" );
	fprintf( stderr, "%s\n", sqlstr );
	rexit(1);
    }

    i = 0;
    if (eflag)
	fprintf( outfile, "\nEXEC SQL BEGIN DECLARE SECTION;\n" );
    fprintf( outfile, "\ntypedef struct %s_s {\n", strname );
    cnvrt = 0;
    for (col = dastruct->sqlvar, i = 0; i < dastruct->sqld; col++, i++) {
	if (cnvrt < nconverts && (i+1) >= conversions[cnvrt].col_seq) {
	    while (cnvrt < nconverts && (i+1) > conversions[cnvrt].col_seq)
		cnvrt++;
	    if (cnvrt < nconverts && (i+1) == conversions[cnvrt].col_seq) {
		col->sqltype = conversions[cnvrt].sqltype;
		col->sqllen  = conversions[cnvrt].ret_len;
		cnvrt++;
	    }
	}
	switch (MASKNONULL(col->sqltype)) {
	case SQLSMINT:
	case CSHORTTYPE:
	    fprintf( outfile, "    short %s;\n", col->sqlname );
	    break;
	case SQLSMFLOAT:
	case CFLOATTYPE:
	    fprintf( outfile, "    float %s;\n", col->sqlname );
	    break;
	case SQLFLOAT:
	case CDOUBLETYPE:
	    fprintf( outfile, "    double %s;\n", col->sqlname );
	    break;
	case SQLDECIMAL:
	case SQLMONEY:
	case CMONEYTYPE:
	case CDECIMALTYPE:
	    if (strcmp(col->sqlname, "(count)" ) == 0)
		fprintf( outfile, "    long count;\n" );
	    else
		fprintf( outfile, "    dec_t %s;\n", col->sqlname );
	    break;
	case SQLINT:
	case SQLSERIAL:
	case SQLDATE:
	case CLONGTYPE:
	case CINTTYPE:
	    fprintf( outfile, "    long %s;\n", col->sqlname );
	    break;
	case SQLCHAR:
	case SQLNCHAR:
	case CCHARTYPE:
	case CSTRINGTYPE:
	case CFIXCHARTYPE:
	    fprintf( outfile,
		     "    %s %s[%d];\n",
		     chartype,
		     col->sqlname,
		     col->sqllen + incr );
	    break;
	case SQLVCHAR:
	case SQLNVCHAR:
	    fprintf( outfile,
		     "    %s %s[%d];\n",
		     chartype,
		     col->sqlname,
		     VCMAX(col->sqllen) + incr );
	    break;
	case CINVTYPE:
	case SQLINTERVAL:
	    fprintf( outfile,
		     "    intrvl_t %s;\n",
		     col->sqlname );
	    break;
	case SQLDTIME:
	case CDTIMETYPE:
	    fprintf( outfile,
		     "    dtime_t %s;\n",
		     col->sqlname );
	    break;
#if defined (SQLINT8)
	case SQLSERIAL8:
	case SQLINT8:
	case CINT8TYPE:
	    fprintf( outfile,
		     "    int8 %s;\n",
		     col->sqlname );
	    break;
	case SQLBOOL:
	case CBOOLTYPE:
	    fprintf( outfile,
		     "    boolean %s;\n",
		     col->sqlname );
	    break;
#endif
	default:
	    fprintf( outfile,
		     "   <Unknown type #%d, len=%d> %s;\n",
		     col->sqltype,
		     col->sqllen,
		     col->sqlname );
	}
    }
    fprintf( outfile, "} %s_t, *%s_pt;\n\n", strname, strname );
    if (eflag)
	fprintf( outfile, "EXEC SQL END DECLARE SECTION;\n\n" );
    fclose( outfile );
    rexit(0);
}

void rexit(int stat)
{
    EXEC SQL
	CLOSE DATABASE;
    EXEC SQL
	DISCONNECT ALL;
    exit(stat);
}

void usage( char *program )
{
    fprintf( stderr, "Usage:\n" );
    fprintf( stderr, "\t%s -[V|?]\n", program );
    fprintf( stderr,
	     "\t%s -n structname -d database [-F sqlfile] [-h host] [-e] "
	     "\n\t\t[-<f|c|s>] [filename]\n",
	     program );
    fprintf( stderr,
	     "\t-n - Name of output structure.  Required.\n" );
    fprintf( stderr,
	     "\t-F - Read SQL statement from sqlfile "
	     "(-F- implies read from stdin.\n" );
    fprintf( stderr,
	     "\t-e - generate ESQL style structs including DECLARE's.\n" );
    fprintf( stderr,
	     "\t-f - generate 'fixchar' type for strings in ESQL headers "
	     "rather than\n\t    'string' type.  (Space padded no NULL "
	     "terminator.)\n" );
    fprintf( stderr,
	     "\t-c - generate 'char' type for strings in ESQL headers."
	     "\n\t     (Space padded with NULL terminator.)\n" );
    fprintf( stderr,
	     "\t-s - generate 'string' type for strings in ESQL headers ."
	     "\n\t     (NULL terminated with trailing spaces stripped for CHAR "
	     "and all \n\t      but explicit trailing spaces stripped for VARCHAR "
	     "columns.)\n" );
    fprintf( stderr,
	     "\t-h - Connect to host.  Host defaults to current host.\n" );
    fprintf( stderr,
	     "\t-d - Connect to database.\n" );
    fprintf( stderr,
	     "\t-? - Print this usage.\n\n" );
    fprintf( stderr,
	     "\t-V - Print Version and copyright information only.\n\n" );
    fprintf( stderr,
	     "Note that only statements that return data are supported.\n\n" );
    fprintf( stderr,
	     "The default datatype for CHAR and VARCHAR type fields is 'string' when -e is"
	     "\nspecified, 'char' otherwise.\n\n" );
}
