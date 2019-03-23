/*
Program Id: dbstruct

Program Description: this program will generate a "C" struct for a
                     specified database or a set of tables. 

Author: Art S. Kagel from schema.ec 
	originally taken from Rick Friedman's dbschema_cc for Sybase

Date: May of 1992  

Version: 1.0

Comments:    

Revisions:

Usage:    dbstruct [-F] [-h hostname] -d databasename [-t tablename] [filename]

RCS Header
----------
$Header: /home/kagel/utils/RCS/dbstruct.ec,v 1.3 1996/08/06 18:39:52 kagel Exp $

RCS Log
-------
$Log: dbstruct.ec,v $
# Revision 1.3  1996/08/06  18:39:52  kagel
# Added -B flag to represent DATETIME and INTERVAL as Bloomberg Datetime.
#
# Revision 1.3  1996/08/06  18:39:52  kagel
# Added -B flag to represent DATETIME and INTERVAL as Bloomberg Datetime.
#
# Revision 1.2  1995/05/04  15:07:53  kagel
# Added ESQL and FORTRAN support I think?!?!?!
#
# Revision 1.1  1994/09/02  15:16:09  kagel
# Initial revision
#
# Revision 1.6  1993/07/29  19:51:52  kagel
# Added RCS headers.
#
# Revision 1.5  1993/05/11  12:31:50  kagel
# *** empty log message ***
#
# Revision 1.5  1993/05/11  12:31:50  kagel
# *** empty log message ***
#
# Revision 1.4  1993/05/10  14:10:59  kagel
# *** empty log message ***
#
# Revision 1.3  1993/05/05  13:45:51  kagel
# *** empty log message ***
#
# Revision 1.2  1993/05/04  20:09:37  kagel
# Fixed definition of datetime range type FRACTION was "FRACT".
#
# Revision 1.1  1993/05/04  17:39:19  kagel
# Initial revision
#
Revision 1.2  93/01/17  09:52:50  ask
Missed a change to the extent size warning.

Revision 1.1  93/01/17  09:47:26  ask
Initial revision


*/
#include <stdio.h>
#include <sys/types.h>
#if defined(__sysv__) || defined(i386)
#include <string.h>
#else
#include <strings.h>
#endif

EXEC SQL INCLUDE sqlca;
EXEC SQL INCLUDE sqltypes;
EXEC SQL INCLUDE datetime;

static char rcs_header[] = "$Header: /home/kagel/utils/RCS/dbstruct.ec,v 1.3 1996/08/06 18:39:52 kagel Exp $";

struct sqlca_s sqlca;

EXEC SQL BEGIN DECLARE SECTION;

struct { 
    char tabname[19];
    long tabid;
    long partnum, fextsize, nextsize;
    char locklevel[2];
    long npused;
    char tabtype[2];
    int nrows;
} systables, prev;

struct {
    long tabid;
    char colname[19];
    short colno;
    short coltype;
    short collength;
    int colmin;
    int colmax;
} syscolumns;

struct {
    char idxname[19];
    long tabid;
    char idxtype[2], clustered[2];
    short part[16];
} sysindexes;

struct {
    long constrid;
    char constrname[19];
    long tabid;
    char constrtype[2],
         idxname[19];
} sysconstraints;

int isconstraint;

struct {
    short dbsid;
    char dbsname[19];
} sys_dbspaces[32];

struct {
    char servername[19], dbname[19], tabname[19];
} syssyntable;

struct {
    char viewtext[65];
} sysviews;

char databasename[19], host[19], statement[2048], connection[41];
char database[38], tablename[19], dbspace[57];

EXEC SQL END DECLARE SECTION;

extern int optind;
extern char *optarg;

char *a_space, *strchr();
char dtparts[7][10] = { "YEAR",
			"MONTH",
			"DAY",
			"HOUR",
			"MINUTE",
			"SECOND",
			"FRACTION" };
static char columns[1024][19];

#define TBSFACT 16777216L
#define FALSE (0)
#define TRUE (!FALSE)

void usage( char *program );
void ucase( char *target, char *source );

main(int argc, char *argv[])
{
    static pass_no = 1;
    int i, j, c, errflag=0, dflag=0, tflag=0, hflag=0, allows_nulls;
    long colwidth, pt1, pt2, fr1, fr2;
    FILE *outfile = stdout;
    char filename[1025], part1[10], part2[10], upname[19];
    static char tempstr[1024];
    int FORTRAN = 0, ESQL = 0, VCHAR = 1, BBDATE = 0;

    prev.tabname[0] = (char)0;
    strcpy( tablename, "*" );
    host[0] = (char)0;

    while ((c = getopt(argc, argv, "d:t:h:FefB")) != EOF){
        switch(c) {
	  case 'F':
	    FORTRAN = 1;
	    break;
	  case 'B':
	    BBDATE = 1;
	    break;
	  case 'e':
	    ESQL = 1;
	    break;
	  case 'f':
	    VCHAR = 0;
	    break;
	  case 'd':
	    if (dflag)
		errflag++;
	    else{
		dflag++;
		strncpy(databasename, optarg, 18);
		databasename[18] = (char)0;
	    }
	    break;
	  case 't':
	    if (tflag)
		errflag++;
	    else{
		tflag++;
		strncpy(tablename, optarg, 18);
		tablename[18] = (char)0;
	    }
	    break;
	  case 'h':
	    if (hflag)
		errflag++;
	    else{
		hflag++;
		strncpy(host, optarg, 18);
		host[18] = (char)0;
	    }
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

    if (errflag || dflag == 0){
	usage( argv[0] );
        exit (1);
    }
    if(strcmp(databasename,"")==0 || ( tflag == 1 && strcmp(tablename,"")==0)){
	usage( argv[0] );
        exit (1);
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

    /* Select for tables and columns. */
    strcpy( statement, "SELECT a.tabname, a.tabid, a.partnum, " );
    strcat( statement, "a.fextsize, a.nextsize" );
    strcat( statement, ", a.locklevel, b.colname, b.colno, b.coltype" );
    strcat( statement, ", b.collength, a.npused, a.tabtype " );
    strcat( statement, ", colmin, colmax, nrows " );
    strcat( statement, "FROM systables a, outer syscolumns b " );
    strcat( statement, "WHERE a.tabid = b.tabid " );
    if (!tflag)
	strcat( statement, "AND a.tabid >= 100 " );
    strcat( statement, "AND a.tabname MATCHES ? " );
    strcat( statement, "ORDER BY a.tabid, b.colno; " );

    EXEC SQL
	PREPARE stmt1 FROM :statement;
    if (sqlca.sqlcode) {
	fprintf( stderr,
		"Cannot PREPARE select statement for table data, error: %d.\n",
		sqlca.sqlcode );
	fprintf( stderr, "Error at character %d.\nStatement is:\n",
		sqlca.sqlerrd[4] );
	fprintf( stderr, statement );
	rexit(2);
    }

    EXEC SQL
	DECLARE a1 CURSOR FOR stmt1;
    if (sqlca.sqlcode ) {
        fprintf( stderr,
		"Cannot declare a1 cursor; Error = %d\n", sqlca.sqlcode );
        rexit(1);
    }

    EXEC SQL
	OPEN a1 USING :tablename;
    if (sqlca.sqlcode == SQLNOTFOUND) {
	fprintf( stderr, "No table matching \"%s\".\n", tablename );
	rexit(3);
    } else if ( sqlca.sqlcode ) {
        fprintf( stderr,"Cannot open a1 cursor; Error = %d\n", sqlca.sqlcode );
        rexit(1);
    }
    if (BBDATE)
	if (FORTRAN)
	    fprintf( outfile,  "      INCLUDE '/bbinc/Finclude/blpdates.inc'\n" );
	else
	    fprintf( outfile,  "#include \"/bbinc/Cinclude/blpdates.h\"\n" );

    i = 0;
    if (ESQL)
	fprintf( outfile, "EXEC SQL BEGIN DECLARE SECTION;\n" );
    for(;;) {
        EXEC SQL
        fetch a1 into
            :systables.tabname,
	    :systables.tabid,
	    :systables.partnum,
	    :systables.fextsize,
	    :systables.nextsize,
	    :systables.locklevel,
            :syscolumns.colname,
            :syscolumns.colno,
            :syscolumns.coltype,
            :syscolumns.collength,
	    :systables.npused,
	    :systables.tabtype,
	    :syscolumns.colmin,
	    :syscolumns.colmax,
	    :systables.nrows;
        if (sqlca.sqlcode && sqlca.sqlcode != SQLNOTFOUND ) {
	    fprintf( stderr,
		    "Error fetching a1 cursor;Error=%d\n",
		    sqlca.sqlcode);
	    rexit(1);
        } else {
	    if ((a_space=strchr( systables.tabname, ' ')) != 0)
		a_space[0] = '\0';
	    if ((sqlca.sqlcode && sqlca.sqlcode == SQLNOTFOUND)
		|| strcmp( prev.tabname, systables.tabname ) != 0)
	    {
		ucase( upname, systables.tabname );
		if (!pass_no) {
		    if (prev.tabtype[0] == 'T') {
			if (FORTRAN) {
			    fprintf( outfile,
				    "      end structure\n" );
			    fprintf( outfile,
				    "      record/%s_t/ %s\n",
				    prev.tabname,
				    prev.tabname );
			    fprintf( outfile,
				    "      common/%s_c/ %s\n",
				    prev.tabname,
				    prev.tabname );
			} else
			    fprintf( outfile,
				    "} %s_t;\n",
				    prev.tabname );
		    }
		} else
		    pass_no = 0;
		i = 0;
		if (sqlca.sqlcode && sqlca.sqlcode == SQLNOTFOUND)
		    break;
		if (systables.tabtype[0] == 'T') {
		    if (FORTRAN)
			fprintf( outfile,
				"\n      structure/%s_t/\n",
				upname );
		    else
			fprintf( outfile,
				"\ntypedef struct %s_S {\n",
				upname );
		}
	    }
	}
	
	if (systables.tabtype[0] != 'T') {
	    memcpy( &prev, &systables, sizeof prev );
	    continue;
        }
	strtok( syscolumns.colname, " " );
        syscolumns.coltype &= SQLTYPE;
        if ( syscolumns.coltype == SQLCHAR )
	    if (FORTRAN)
		fprintf( outfile, "         character*%d %s\n",
			syscolumns.collength,
			syscolumns.colname );
	    else if (ESQL)
		if (VCHAR)
		    fprintf( outfile, "\tstring %s[%d];\n",
			    syscolumns.colname,
			    syscolumns.collength + 1);
		else
		    fprintf( outfile, "\tfixchar %s[%d];\n",
			    syscolumns.colname,
			    syscolumns.collength );
	    else
		fprintf( outfile, "\tchar %s[%d];\n",
			syscolumns.colname,
			syscolumns.collength );
        else if ( syscolumns.coltype == SQLSMINT )
	    if (FORTRAN)
		fprintf( outfile,
			"         integer*2 %s\n",
			syscolumns.colname );
	    else
		fprintf( outfile, "\tshort %s;\n", syscolumns.colname );
        else if ( syscolumns.coltype == SQLINT )
	    if (FORTRAN)
		fprintf( outfile,
			"         integer*4 %s\n",
			syscolumns.colname );
	    else
		fprintf( outfile, "\tlong %s;\n", syscolumns.colname );
        else if ( syscolumns.coltype == SQLFLOAT)
	    if (FORTRAN)
		fprintf( outfile,
			"         real*8 %s\n",
			syscolumns.colname );
	    else
		fprintf( outfile, "\tdouble %s;\n", syscolumns.colname );
        else if ( syscolumns.coltype == SQLSMFLOAT)
	    if (FORTRAN)
		fprintf( outfile,
			"         real*4 %s\n",
			syscolumns.colname );
	    else
		fprintf( outfile, "\tfloat %s;\n", syscolumns.colname );
	else if ( syscolumns.coltype == SQLDECIMAL)
	    if (FORTRAN)
		fprintf( outfile,
			"C        record/dec_t/ %s !NOT SUPPORTED YET\n",
			syscolumns.colname );
	    else
		fprintf( outfile, "\tdec_t %s;\n", syscolumns.colname );
        else if ( syscolumns.coltype == SQLSERIAL) {
	    if (FORTRAN)
		fprintf( outfile,
			"         integer*4 %s;  ! SERIAL\n",
			syscolumns.colname );
	    else
		fprintf( outfile,
			"\tlong %s;  /* SERIAL */\n",
			syscolumns.colname );
        } else if ( syscolumns.coltype == SQLDATE)
	    if (FORTRAN)
		fprintf( outfile,
			"         integer*4 %s  ! INFORMIX DATE\n",
			syscolumns.colname );

	    else
		fprintf( outfile, "\ttime_t %s;  /* DATE */\n", syscolumns.colname );
        else if ( syscolumns.coltype == SQLMONEY)
	    if (FORTRAN)
		fprintf( outfile,
			"C        record/dec_t/ %s   ! MONEY - NOT YET SUPPORTED\n",
			syscolumns.colname );
	    else
		fprintf( outfile,
			"\tdec_t %s;  /* MONEY */\n",
			syscolumns.colname );
        else if ( syscolumns.coltype == SQLDTIME) {
	    if (BBDATE)
		if (FORTRAN)
		    fprintf( outfile,
			    "         record/BB_DateTime_t/ %s  "
			    "! BLOOMBERG DATETIME\n",
			    syscolumns.colname );
		else
		    fprintf( outfile,
			    "\tBB_DateTime_t %s;  /* BLOOMBERG DATETIME */\n",
			    syscolumns.colname );
	    else
		if (FORTRAN)
		    fprintf( outfile,
			    "C        record/dtime_t/ %s  "
			    "! DATETIME - NOT YET SUPPORTED\n",
			    syscolumns.colname );
		else
		    fprintf( outfile,
			    "\tdtime_t %s;  /* DATETIME */\n",
			    syscolumns.colname );
        } else if ( syscolumns.coltype == SQLINTERVAL) {
	    if (BBDATE)
		if (FORTRAN)
		    fprintf( outfile,
			    "C        record/BB_DateTime_t/ %s   "
			    "! INTERVAL - NOT YET SUPPORTED\n",
			    syscolumns.colname );
		else
		    fprintf( outfile,
			    "\tintrvl_t %s;  /* INTERVAL */\n",
			    syscolumns.colname );
	    else
		if (FORTRAN)
		    fprintf( outfile,
			    "C        record/intrvl_t/ %s   "
			    "! INTERVAL - NOT YET SUPPORTED\n",
			    syscolumns.colname );
		else
		    fprintf( outfile,
			    "\tintrvl_t %s;  /* INTERVAL */\n",
			    syscolumns.colname );
	} else if ( syscolumns.coltype == SQLVCHAR)
	    if (FORTRAN)
		fprintf( outfile,
			"         character*%d %s\n",
			syscolumns.collength % 256,
			syscolumns.colname );
	    else
		if (ESQL)
		    fprintf( outfile,
			    "\tstring %s[%d];\n",
			    syscolumns.colname,
			    (syscolumns.collength % 256) + 1 );
		else
		    fprintf( outfile,
			    "\tchar %s[%d];\n",
			    syscolumns.colname,
			    (syscolumns.collength % 256) + 1 );
	else if ( syscolumns.coltype == SQLBYTES
		 || syscolumns.coltype == SQLTEXT)
	{
	    if (FORTRAN)
		fprintf( outfile,
			"C        BLOB Fields no supported by dbstruct.\n" );
	    else
		fprintf( outfile,
			"\tloc_t %s;\n",
			syscolumns.colname );
        } else
	    if (FORTRAN)
		fprintf( outfile, "C        UNKNOWN TYPE(%d) for COLUMN (%s) */\n",
			syscolumns.coltype, syscolumns.colname );
	    else
		fprintf( outfile, "/* UNKNOWN TYPE(%d) for COLUMN (%s) */\n",
			syscolumns.coltype, syscolumns.colname );
	memcpy( &prev, &systables, sizeof prev );
    }
    if (ESQL)
	fprintf( outfile, "EXEC SQL END DECLARE SECTION;\n" );
}

rexit(int stat)
{

    if (stat ) {
        EXEC SQL
        close a1;
        if (sqlca.sqlcode) {
            fprintf( stderr,
		    "cannot close a1 cursor;Error=%d\n",
		    sqlca.sqlcode);
        }
    }
    EXEC SQL
	CLOSE DATABASE;
    EXEC SQL
	DISCONNECT ALL;
    exit(stat);
}

void usage( char *program )
{
    fprintf(stderr,
	    "Usage:\t%s [-F] [-h host] -d database [-t table] [-e [-f]] [-B] [filename]\n",
	    program );
    fprintf( stderr,
	    "\t-B - Represent DATETIME and INTERVAL columns as Bloomberg Datetime.\n" );
    fprintf( stderr,
	    "\t-F - generate FORTRAN STRUCTURES rather than \"C\".\n" );
    fprintf( stderr,
	    "\t-e - generate ESQL-C style include file.\n" );
    fprintf( stderr,
	    "\t-f - generate 'fixchar' type for strings in ESQL headers rather than\n\t    'string' type.\n" );
    fprintf( stderr, "\tHost defaults to current host.\n" );
    fprintf( stderr,
	    "\tTable may contain valid \"matches\" clause wildcards.\n" );
    fprintf( stderr,
	    "\tTable defaults to all user tables %s\n\n",
	    "(excluding system catalog tables.)" );
}

void ucase( char *target, char *source )
{
    while (*source)
	*target++ = toupper( *source++ );
    *target = (char)0;
}
