/*
@(#)File:            $RCSfile: isextract.ec,v $
@(#)Version:         $Revision: 1.3 $
@(#)Last changed:    $Date: 2000/05/30 19:06:44 $
@(#)Purpose:         Extract data from C-ISAM file
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 2000
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

/* -- Include Files */

#include <assert.h>
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "esqlc.h"
#include "emalloc.h"
#include "filter.h"
#include "getopt.h"
#include "stderr.h"
#include "range.h"
#include "stldint.h"
#include "decsci.h"

/* -- Constant Definitions */

#define MAX_CISAM_RECLEN	32768	/* 32511 + 1 strictly; this is safe */

/* -- Macro Definitions */

#define DIM(x)	(sizeof(x)/sizeof(*(x)))

#define CONST_CAST(type, value)	((type)(value))

/* -- Type Definitions */

typedef void (*Converter)(const char *data, size_t size, FILE *out);

struct Type
{
	const char *name;
	size_t	size;
	Converter	conv;
};
typedef struct Type Type;

struct Column
{
	size_t		start;
	size_t		size;
	Converter	conv;
};
typedef struct Column Column;

/* -- Declarations */

static void conv_uint1(const char *data, size_t size, FILE *out);
static void conv_uint2(const char *data, size_t size, FILE *out);
static void conv_uint4(const char *data, size_t size, FILE *out);
static void conv_sint1(const char *data, size_t size, FILE *out);
static void conv_sint2(const char *data, size_t size, FILE *out);
static void conv_sint4(const char *data, size_t size, FILE *out);
static void conv_date(const char *data, size_t size, FILE *out);
static void conv_char(const char *data, size_t size, FILE *out);
static void conv_float(const char *data, size_t size, FILE *out);
static void conv_double(const char *data, size_t size, FILE *out);
static void conv_decimal(const char *data, size_t size, FILE *out);

#ifndef NO_EIGHTBYTE_INTEGERS
static void conv_uint8(const char *data, size_t size, FILE *out);
static void conv_sint8(const char *data, size_t size, FILE *out);
#endif /* NO_EIGHTBYTE_INTEGERS */


static Type *lookup(const char *str);
static void isextract(FILE *fp, char *fn);
static void add_type(char *tstr);
static void parse_file(const char *fname);

static int   dflag = 0;
static int   vflag = 0;
static char  delim  = '|';
static char  escape = '\\';
static int	 reclen;
static const char *datefmt = "yyyy-mm-dd";

static const char optlist[] = "i:f:o:t:D:E:A:l:dvV";
static const char usestr[] =
"-l reclen [-i file][-o file][-f file | -t type=lo[-hi] ...][-D delim][-E escape][-A datefmt][-dvV]";

static size_t	ncols = 0;
static Column	*cols = 0;

static Type types[] =
{
	{   "char",     0,              conv_char       },
	{   "date",     4,              conv_date       },
	{   "decimal",  0,              conv_decimal    },
	{   "double",   sizeof(double), conv_double     },
	{   "float",    sizeof(float),  conv_float      },
	{   "int1",     1,              conv_sint1      },
	{   "int2",     2,              conv_sint2      },
	{   "int4",     4,              conv_sint4      },
#ifndef NO_EIGHTBYTE_INTEGERS
	{   "int8",     8,              conv_sint8      },
#endif /* NO_EIGHTBYTE_INTEGERS */
	{   "uint1",    1,              conv_uint1      },
	{   "uint2",    2,              conv_uint2      },
	{   "uint4",    4,              conv_uint4      },
#ifndef NO_EIGHTBYTE_INTEGERS
	{   "uint8",    8,              conv_uint8      },
#endif /* NO_EIGHTBYTE_INTEGERS */
};

#ifndef lint
static const char rcs[] = "@(#)$Id: isextract.ec,v 1.3 2000/05/30 19:06:44 jleffler Exp $";
#endif

/*
** Command line:
** -i file          C-ISAM (data) file
** -f file          Field Layout File
** -o file          Output file (default stdout)
** -t type=lo[-hi]  Field type (mutually exclusive -f)
** -D delim         Field delimiter (default ${DBDELIMITER:-'|'})
** -E escape        Escape character (default ${DBESCAPE:-'\'})
** -A datefmt       Output format for date strings
** -l reclen        C-ISAM record length (excluding '\0' and '\n' delimiters)
** -d               Include deleted records
** -v               Verbose mode
** -V               Print version and exit
**
**  Types: char, int2, int4, int1, uint1, uint2, unit4, date,
**         double, float, decimal.
**  The 'lo' indicates the start column, starting at 0; 'hi' indicates the last
**  column for char fields (for other types it is implied).
**  The decimal type needs qualifiers, details to be resolved.
**  No initial support for DATETIME or INTERVAL; can be added later.
**
**  The -t item can be repeated as often as required to complete the description
**  of the C-ISAM file.  There is no requirement that every character in the data
**  is extracted.  The data file record length is verified empirically.
**
**  The field layout file contains information such as:
**  # comment
**  length  37
**  char    10-20
**  float   0
**  int1    4
**  char    8-9
**  delim   |
**  delim   '\t'
**  escape  '\\'
*/

int main(int argc, char **argv)
{
	int opt;
	char *ofile = 0;
	char *ifile = 0;
	int   tflag = 0;
	int   fflag = 0;
	char *env;

	setarg0(argv[0]);

	if ((env = getenv("DBDELIMITER")) != 0)
		delim = *env;
	if ((env = getenv("DBESCAPE")) != 0)
		escape = *env;

	while ((opt = GETOPT(argc, argv, optlist)) != EOF)
	{
		switch (opt)
		{
		case 'V':
			version("ISEXTRACT", "@(#)$Revision: 1.3 $ ($Date: 2000/05/30 19:06:44 $)");
			break;
		case 'd':
			dflag = 1;
			break;
		case 'v':
			vflag = 1;
			break;
		case 't':
			if (fflag)
				error("cannot use both -f and -t");
			add_type(optarg);
			tflag = 1;
			break;
		case 'i':
			ifile = optarg;
			break;
		case 'o':
			ofile = optarg;
			break;
		case 'f':
			if (tflag)
				error("cannot use both -f and -t");
			parse_file(optarg);
			fflag = 1;
			break;
		case 'D':
			delim = *optarg;
			break;
		case 'E':
			escape = *optarg;
			break;
		case 'A':
			datefmt = optarg;
			break;
		case 'l':
			reclen = atoi(optarg);
			break;
		default:
			usage(usestr);
			break;
		}
	}

	if (reclen <= 0)
		error("must specify positive record length");

	if (ncols == 0)
		error("must specify one or more columns");

	if (ofile != 0)
	{
		if (freopen(ofile, "w", stdout) == 0)
			err_syserr("unable to open file %s for writing\n", ofile);
	}

	if (ifile != 0)
	{
		char *args[3];
		if (optind != argc)
			error("cannot use both input file (-i) and extra file arguments");
		args[0] = CONST_CAST(char *, getarg0());
		args[1] = ifile;
		args[2] = 0;
		filter(2, args, 1, isextract);
	}
	else
		filter(argc, argv, optind, isextract);

	return(0);
}

/* Skip over alphanumeric word */
static char   *skipalphanum(char *s)
{
	while (isalnum((unsigned char)*s) || *s == '_')
		s++;
	return(s);
}

/* Skip over (non-blank) word */
static char   *skipword(char *s)
{
	while (*s != '\0' && !isspace((unsigned char)*s))
		s++;
	return(s);
}

/* Skip over blanks */
static char   *skipblanks(char *s)
{
	while (isspace((unsigned char)*s))
		s++;
	return(s);
}

/* Compare two Types by name - for bsearch */
static int type_compare(const void *v1, const void *v2)
{
	const Type *t1 = v1;
	const Type *t2 = v2;
	return(strcmp(t1->name, t2->name));
}

/* Lookup name in types table */
static Type *lookup(const char *name)
{
	Type seek;
	seek.name = name;
	return(bsearch(&seek, types, DIM(types), sizeof(Type), type_compare));
}

/* Parse string and place description in col */
static void parse_string(char *tstr, Column *col)
{
	char *t_beg = skipblanks(tstr);
	char *t_end = skipalphanum(t_beg);
	char *i_beg;
	char *i_end;
	Type *type;
	long lo;
	long hi;

	/**
	** Deal with the command line variant: type=lo-hi
	** Also with the command file variant: type lo-hi
	*/
	i_beg = skipblanks(t_end);
	if (*i_beg == '=')
		i_beg = skipblanks(i_beg + 1);
	i_end = skipword(i_beg);

	*t_end = '\0';
	*i_end = '\0';

	if ((type = lookup(t_beg)) == 0)
		err_error("unknown type (%s) specified\n", t_beg);
	else
	{
		if (parse_range(i_beg, &lo, &hi) == 0)
			err_error("invalid range (%s)\n", i_beg);
		if (vflag)
			fprintf(stderr, "Type: %s, Range: %s\n", t_beg, i_beg);
		col->conv = type->conv;
		col->start = lo;
		if (type->size == 0)
			col->size = hi - lo + 1;
		else
			col->size = type->size;
	}
}

static void add_type(char *tstr)
{
	Column *col;

	cols = REALLOC(cols, ++ncols * sizeof(Column));
	col = &cols[ncols-1];
	parse_string(tstr, col);
}

static void parse_file(const char *fname)
{
	FILE *fp;
	char buffer[MAX_CISAM_RECLEN];

	if ((fp = fopen(fname, "r")) == 0)
		err_syserr("unable to open file %s for reading\n", fname);
	while (fgets(buffer, sizeof(buffer), fp) != 0)
	{
		char *end = strchr(buffer, '#');
		if (end == buffer)
			continue;	/* Whole line is a comment */
		if (end)
			*end = '\0';	/* Strip trailing comment */
		if (strspn(buffer, " \t\f\v\n") < strlen(buffer))
		{
			/* Should check for delim, escape, length here! */
			add_type(buffer);
		}
	}
	fclose(fp);
}

static void isextract(FILE *fp, char *fn)
{
	char buffer[MAX_CISAM_RECLEN];
	size_t i;
	char pad;

	while (fread(buffer, sizeof(char), reclen + 1, fp) == reclen + 1)
	{
		if (buffer[reclen] != '\0' && buffer[reclen] != '\n')
			error2(fn, ": corrupt data file (invalid record terminator)");
		if (buffer[reclen] == '\0' && dflag == 0)
		{
			/* Skip deleted records */
			continue;
		}
		pad = '\0';
		for (i = 0; i < ncols; i++)
		{
			if (pad)
				putchar(pad);
			(*cols[i].conv)(buffer + cols[i].start, cols[i].size, stdout);
			pad = delim;
		}
		putchar('\n');
	}
}

static void conv_uint1(const char *data, size_t size, FILE *out)
{
	Uint1 u1 = ld_uint1(data);
	fprintf(out, "%u", u1);
}

static void conv_uint2(const char *data, size_t size, FILE *out)
{
	Uint2 u2 = ld_uint2(data);
	fprintf(out, "%u", u2);
}

static void conv_uint4(const char *data, size_t size, FILE *out)
{
	Uint4 u4 = ld_uint4(data);
	fprintf(out, "%lu", u4);
}

#ifndef NO_EIGHTBYTE_INTEGERS
static void conv_uint8(const char *data, size_t size, FILE *out)
{
	Uint8 u8 = ld_uint8(data);
	fprintf(out, "%llu", u8);
}
#endif /* NO_EIGHTBYTE_INTEGERS */

static void conv_sint1(const char *data, size_t size, FILE *out)
{
	Sint1 s1 = ld_sint1(data);
	fprintf(out, "%d", s1);
}

static void conv_sint2(const char *data, size_t size, FILE *out)
{
	Sint2 s2 = ld_sint2(data);
	if (s2 != IX_SINT2_NULL)
		fprintf(out, "%d", s2);
}

static void conv_sint4(const char *data, size_t size, FILE *out)
{
	Sint4 s4 = ld_sint4(data);
	if (s4 != IX_SINT4_NULL)
		fprintf(out, "%ld", s4);
}

#ifndef NO_EIGHTBYTE_INTEGERS
static void conv_sint8(const char *data, size_t size, FILE *out)
{
	Sint8 s8 = ld_sint8(data);
	if (s8 != IX_SINT8_NULL)
		fprintf(out, "%lld", s8);
}
#endif /* NO_EIGHTBYTE_INTEGERS */

static void conv_date(const char *data, size_t size, FILE *out)
{
	Sint4 s4 = ld_sint4(data);
	char buffer[200];
	if (s4 != IX_SINT4_NULL)
	{
		rfmtdate(s4, CONST_CAST(char *, datefmt), buffer);
		fprintf(out, "%s", buffer);
	}
}

/*
** Print one field, escaping embedded delimiters, escapes and newlines.
*/
static void     outtext(FILE *fp, const char *str, int len)
{
    const char     *s = str;
    const char     *e = str + len;
    char            c;

    while (s < e)
    {
        c = *s++;
        if ((c == delim || c == escape || c == '\n'))
            putc(escape, fp);
        putc(c, fp);
    }
}

static void conv_char(const char *data, size_t size, FILE *out)
{
	char buffer[MAX_CISAM_RECLEN];	/* More than we're likely to need */
	ld_char(data, size, buffer);
	outtext(out, buffer, strlen(buffer));
}

static void conv_float(const char *data, size_t size, FILE *out)
{
	short s;
	float f = ld_float_null(data, &s);
	if (s == 0)	/* Not NULL */
		fprintf(out, "%g", f);
}

static void conv_double(const char *data, size_t size, FILE *out)
{
	short s;
	double d = ld_double_null(data, &s);
	if (s == 0)	/* Not NULL */
		fprintf(out, "%g", d);
}

static void conv_decimal(const char *data, size_t size, FILE *out)
{
	Decimal d;
	char buffer[40];	/* 32 digits, sign, point, exponent (E, sign, 3 digits) */

	assert(size >=2 && size <= 17);
	ld_decimal(data, size, &d);
	if (d.dec_pos != DECPOSNULL)
	{
		if (d.dec_exp < -16 || d.dec_exp > +16)
			strcpy(buffer, decsci(&d, d.dec_ndgts * 2, 0));
		else
			dectoasc(&d, buffer, sizeof(buffer), -1);
		ld_char(buffer, sizeof(buffer), buffer);
		fprintf(out, "%s", buffer);
	}
}

