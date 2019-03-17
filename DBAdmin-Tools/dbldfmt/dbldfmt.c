/*
@(#)File:            $RCSfile: dbldfmt.c,v $
@(#)Version:         $Revision: 3.13 $
@(#)Last changed:    $Date: 1998/07/10 18:25:02 $
@(#)Purpose:         Convert fixed-length records to delimited variable-length
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1991,1993,1995-97
*/

/*TABSTOP=4*/

#define MAIN_PROGRAM

/*
** This code uses strptime() defined in X/Open Portability Guide Version 4.
** The function should be declared in time.h .  Note that defining
** _XOPEN_VERSION as 4 means that va_list is defined in <stdio.h> on
** Solaris 2.6, but ANSI and POSIX do not require this.  Hence, it is not
** possible to get a clean compile with both strptime() defined and no
** problems with va_list, unless we go for the back-door approaches of
** either defining NO_SYSTEM_DECLARATION_OF_STRPTIME or __EXTENSIONS__.
*/

#ifndef _XOPEN_SOURCE
#define _XOPEN_SOURCE	1
#endif
#ifndef _XOPEN_VERSION
#define _XOPEN_VERSION	4
#endif /* _XOPEN_VERSION */

#include <assert.h>
#include <ctype.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "emalloc.h"
#include "filter.h"
#include "getopt.h"
#include "range.h"
#include "stderr.h"

#ifdef NO_SYSTEM_DECLARATION_OF_STRPTIME
extern char *strptime(const char *buffer, const char *format, struct tm *output);
#endif	/* NO_SYSTEM_DECLARATION_OF_STRPTIME */


#define	NIL(x)		((x)0)

/*
** Beware -- the return value from getsubopt using gen_subopts[] relies on
** F_CONST = 0, F_DECPT = 1, F_LRANGE = 2, F_RANGE = 3, F_URANGE = 4.
** Also note that the initializer list for an enum type cannot have a
** trailing comma in ANSI C (ISO/IEC 9899-1990 section 6.5.2.2).
*/
enum FieldType
{
	F_UNDEFINED = -1,
	F_CONST = 0,
	F_DECPT = 1,
	F_LRANGE = 2,
	F_RANGE = 3,
	F_URANGE = 4,
	F_TIME = 5
};
typedef enum FieldType FieldType;

/*
** If this structure grows any bigger, it should be converted to
** a discriminated union, with f_type as the discriminator, and a
** collection of small sub-structures for the different types.
*/
struct SubField
{
	char           *f_const;	/* F_CONST */
	long            f_lo;		/* F_*RANGE, F_DECPT, F_TIME */
	long            f_hi;		/* F_*RANGE, F_DECPT, F_TIME */
	long            f_dp;		/* F_DECPT */
	char           *f_input;	/* F_TIME */
	char           *f_output;	/* F_TIME */
	int             f_type;		/* Discriminator */
};
typedef struct SubField SubField;

struct Field
{
	size_t          f_nparts;
	SubField       *f_part;
};
typedef struct Field Field;

typedef unsigned char Uchar;

/* -- Declarations */

static size_t   ibuflen;
static char    *ibuffer;
static char    *obuffer;
static char    *delim;
static char    *point;
static Field   *flist;
static size_t   nfl;
static long     linelength;

/* ANSI string concatenation -- wonderful! */
static const char usestr[] =
{
	"[-V] -l length [-D delim] [-P decpt] \\\n"
	"\t[-d lo-hi[.dp] | -r lo-hi[,...] | -c const] | \\\n"
	"\t -f [c=const,r=lo-hi,d=lo-hi.dp,l=lo-hi,u=lo-hi,...]] \\\n"
	"\t -t [r=lo-hi,i='in format',o='out format',...]] \\\n"
	"\t... [file ...]"
};

/*
** Although I'd like to use type const char *const gen_subopt[],
** the prototype for getsubopt(3) prevents this.
*/
static char *const gen_subopt[] =
{
	"c",
	"d",
	"l",
	"r",
	"u",
	0
};

static char *const time_subopt[] =
{
	"i",
	"o",
	"r",
	0
};

/* strftime() and strptime() manage to agree on this format */
/* Note that handling fractional seconds is not supported */
static const char * const def_time_fmt = "%Y-%m-%d %H:%M:%S";

#ifndef lint
static const char rcs[] = "@(#)$Id: dbldfmt.c,v 3.13 1998/07/10 18:25:02 jleffler Exp $";
#endif

/* Add an extra subfield */
static SubField *addsubfield(Field *fld)
{
	size_t          nbytes;
	SubField       *new_sf;

	assert(fld != NIL(Field *));
	if (fld->f_nparts != 0)
	{
		assert(fld->f_part != NIL(SubField *));
		fld->f_nparts++;
		nbytes = fld->f_nparts * sizeof(SubField);
		fld->f_part = (SubField *)REALLOC(fld->f_part, nbytes);
	}
	else
	{
		fld->f_nparts = 1;
		fld->f_part = (SubField *)MALLOC(sizeof(SubField));
	}
	new_sf = &fld->f_part[fld->f_nparts - 1];
	/* Initialize new subfield to all invalid values */
	new_sf->f_const = (char *)0;
	new_sf->f_dp = -1;
	new_sf->f_hi = -1;
	new_sf->f_input = (char *)0;
	new_sf->f_lo = -1;
	new_sf->f_output = (char *)0;
	new_sf->f_type = F_UNDEFINED;
	return(new_sf);
}

/* isoctal is a name reserved by <ctype.h>; undefine any macro version */
#undef isoctal
static int isoctal(Uchar c)
{
	if (!isdigit(c) || c == '8' || c == '9')
		return 0;
	return 1;
}

/* Copy string from start to finish, processing escapes */
static char    *setstr(const char *start, const char *finish)
{
	char           *result;
	int             len;
	const char     *src;
	char           *dst;
	const char     *end;

	assert(finish >= start);
	len = finish - start;
	result = (char *)MALLOC(len + 1);
	dst = result;
	src = start;
	end = start + len;
	while (src < end)
	{
		if (*src != '\\')
			*dst++ = *src++;
		else if (*++src == '\0')
		{
			FREE(result);
			error2("backslash must be followed by a character:", start);
		}
		else if (!isoctal(*src))
			*dst++ = *src++;
		else
		{
			int             c;

			c = 0;
			while (isoctal(*src))
				c = (8 * c) + *src++ - '0';
			if (c > UCHAR_MAX)
			{
				FREE(result);
				err_report(ERR_ERR, ERR_STAT, "octal value too big \\%o\n", c);
			}
			*dst++ = c;
		}
	}
	*dst = '\0';
	return(result);
}

/* Parse a datetime/interval (-t) field */
static void     datetime_field(Field *fld, char *arg)
{
	char           *np;
	char           *str;
	SubField       *f;
	long			subopt;

	f = addsubfield(fld);
	for (str = arg; *str != '\0'; arg = str)
	{
		subopt = getsubopt(&str, time_subopt, &np);
		if (np == (char *)0 || *np == '\0')
			error2("no argument for sub-option:", time_subopt[subopt]);

		switch (subopt)
		{
		case 0:		/* 'i' for input format */
			if (f->f_input != (const char *)0)
				error2("cannot specify 2 input formats in field:", arg);
			f->f_input = setstr(np, np + strlen(np));
			break;

		case 1:		/* 'o' for output format */
			if (f->f_output != (const char *)0)
				error2("cannot specify 2 output formats in field:", arg);
			f->f_output = setstr(np, np + strlen(np));
			break;

		case 2:		/* 'r' for range of columns */
			{
			long lo;
			long hi;
			char *endp;
			endp = parse_range(np, &lo, &hi);
			if (endp == (char *)0)
				error2("non-numeric range subfield in field:", arg);
			else if (*endp == '.')
				error2("cannot specify decimal point in datetime field:", arg);
			if (*endp != '\0')
				error2("invalid character in range suboption:", arg);
			f->f_lo = lo;
			f->f_hi = hi;
			if (f->f_lo <= 0)
				f->f_lo = 1;
			}
			break;

		default:
			error2("invalid suboption in argument:", arg);
			break;
		}
	}

	if (f->f_lo == -1 || f->f_hi == -1)
		error2("must specify range suboption in datetime field:", arg);
	if (f->f_input == (const char *)0)
		f->f_input = setstr(def_time_fmt, def_time_fmt + strlen(def_time_fmt));
	if (f->f_output == (const char *)0)
		f->f_output = setstr(def_time_fmt, def_time_fmt + strlen(def_time_fmt));
	if (strchr(f->f_input, '%') == NIL(char *))
		error2("no conversion specifier '%' in input format:", f->f_input);
	if (strchr(f->f_output, '%') == NIL(char *))
		error2("no conversion specifier '%' in output format:", f->f_output);
	f->f_type = F_TIME;
}

/* Parse a general (-f) field */
/*
** Semantics of a general field
** 1.  A general field consists of 1 or more subfields.
** 2.  Each sub-field can be a constant string, a range, or a decimal
**     field.
** 3.  A constant sub-field consists of the suboption 'c=' followed by
**     a string up to a comma or the end of the argument.  The string
**     may contain octal escape sequences (including \054 for comma).
**     The output data consists of the characters in the string after
**     the escapes have been translated.
** 4.  A range sub-field consists of one of the suboptions 'r=', 'l=' or
**     'u=' and one of the following, where n1 and n2 are sequences of
**     digits:
**          n1-n2  (n1 <= n2)
**          n1     (n1 == n2)
**          -n2    (n1 == 1)
**          n1-    (n2 == linelength)
**     The output data consists of columns n1..n2 in the input lines.
**     If the suboption is 'l=', the output is converted to lower case.
**     If the suboption is 'u=', the output is converted to upper case.
** 5.  A decimal sub-field consists of the suboption 'd=' followed by a
**     range sub-field followed by a '.' and another number, n3.  The
**     output data consists of the the same data as would be produced by
**     the range, except that a decimal point '.' will be placed n3
**     characters before the end of the string.  This is logically
**     equivalent to an implied decimal point with n3 decimal places, but
**     there is no validation that the data is actually all digits.
*/
static void     general_field(Field *fld, char *arg)
{
	char           *np;
	char           *str;
	SubField       *f;
	long			subopt;

	for (str = arg; *str != '\0'; arg = str)
	{
		subopt = getsubopt(&str, gen_subopt, &np);
		if (np == (char *)0 || *np == '\0')
			error2("no argument for sub-option:", gen_subopt[subopt]);

		switch (subopt)
		{
		case F_CONST:
			f = addsubfield(fld);
			f->f_const = setstr(np, np + strlen(np));
			f->f_type = F_CONST;
			break;

		case F_DECPT:
			{
			long lo;
			long hi;
			long dp = -1;
			char *endp;
			endp = parse_range(np, &lo, &hi);
			if (endp == np)
				error2("non-numeric range in decimal subfield:", arg);
			if (endp == (char *)0)
				error2("invalid decimal subfield in field:", arg);
			else if (*endp == '.')
			{
				char *mark;
				dp = strtol(endp + 1, &mark, 10);
				if (mark == endp + 1)
					error2("non-numeric data after decimal point:", endp + 1);
				if (*mark != '\0')
					error2("extra data after decimal suboption:", arg);
				if (dp > (hi - lo + 1))
					error2("too many decimal places in range:", arg);
				endp = mark;
			}
			else if (*endp != '\0')
				error2("invalid character in decimal suboption:", arg);
			f = addsubfield(fld);
			f->f_type = F_RANGE;
			f->f_dp = dp;
			f->f_lo = lo;
			f->f_hi = hi;
			if (f->f_lo <= 0)
				f->f_lo = 1;
			}
			break;

		case F_LRANGE:
		case F_RANGE:
		case F_URANGE:
			{
			long lo;
			long hi;
			char *endp;
			endp = parse_range(np, &lo, &hi);
			if (endp == (char *)0)
				error2("invalid range subfield in field:", arg);
			else if (*endp == '.')
				error2("use -d for implicit decimal fields:", arg);
			if (*endp != '\0')
				error2("invalid character in range suboption:", arg);
			f = addsubfield(fld);
			f->f_type = subopt;
			f->f_dp = -1;
			f->f_lo = lo;
			f->f_hi = hi;
			if (f->f_lo <= 0)
				f->f_lo = 1;
			}
			break;

		default:
			error2("invalid suboption in argument:", arg);
			break;
		}
	}
}

/* Parse a range (-r) field */
/* Semantics of range field:
** 1. First element is a range of columns.
** 2. This may be separated from the next range by a comma (meaning no
**    special separator) or some other character string not containing
**    any digits or hyphens '-'.
** 3. There may be an arbitrary number of ranges followed by separators.
**
** NB: This is not as general as the previous version -- for the fully
**     general field, use the -f option.
*/
static void     range_field(Field *fld, char *arg)
{
	char           *np;
	char           *dp;
	char           *fs;			/* Field separator */
	SubField       *f;
	long			lo;
	long			hi;

	dp = arg;
	while (*dp != '\0' && (np = parse_range(dp, &lo, &hi)) != NIL(char *))
	{
		f = addsubfield(fld);
		f->f_lo = lo;
		f->f_hi = hi;
		f->f_type = F_RANGE;
		if (f->f_lo <= 0)
			f->f_lo = 1;
		dp = np;
		if (*dp == ',')
			dp++;
		else if (*dp != '\0' && !isdigit((Uchar)(*dp)))
		{
			assert(!isdigit((Uchar)(*dp)));
			f = addsubfield(fld);
			fs = dp;
			/* Non-quoted within-field separator */
			while (*fs != '\0' && !isdigit((Uchar)(*fs)) && *fs != '-')
				fs++;
			f->f_const = setstr(dp, fs);
			f->f_type = F_CONST;
			dp = fs;
		}
	}
	if (dp == arg)
		error2("non-numeric range specifier:", arg);
}

/* Parse a decimal (-d) field */
static void     decimal_field(Field *fld, char *arg)
{
	SubField       *f;
	char           *dp;

	f = addsubfield(fld);
	f->f_type = F_RANGE;
	f->f_dp = -1;
	if ((dp = parse_range(arg, &f->f_lo, &f->f_hi)) == NIL(char *))
		error2("non-numeric decimal specifier:", arg);
	if (f->f_lo <= 0)
		f->f_lo = 1;
	assert(f->f_hi >= f->f_lo);
	if (*dp == '.')
	{
		char *mark;
		f->f_dp = strtol(dp + 1, &mark, 10);
		if (mark == dp + 1)
			error2("non-numeric data after decimal point:", dp + 1);
		if (f->f_dp > (f->f_hi - f->f_lo + 1))
			error2("too many decimal places in range:", arg);
		dp = mark;
	}
	if (*dp != '\0')
		error2("extra data after decimal field specifier:", arg);
}

/* 'Parse' a constant (-c) field */
static void     const_field(Field *fld, char *arg)
{
	SubField       *f;

	f = addsubfield(fld);
	f->f_const = setstr(arg, arg + strlen(arg));
	f->f_type = F_CONST;
}

/* Compute the length of the output format for a datetime field */
static size_t dtlen(const char *format)
{
	size_t max = 4 * strlen(format);
	char *buffer = (char *)MALLOC(max);
	time_t now = time((time_t *)0);
	size_t len = strftime(buffer, max, format, localtime(&now)) + 1;
	FREE(buffer);
	return(len);
}

/* Compute length of output line */
/* dlen = length of delimiter, plen = length of decimal point */
static size_t   outlength(size_t dlen, size_t plen)
{
	size_t          tlen;
	size_t          i;
	size_t          j;
	SubField       *f;

	tlen = 0;
	for (i = 0; i < nfl; i++)
	{
		for (j = 0; j < flist[i].f_nparts; j++)
		{
			f = &flist[i].f_part[j];
			if (f->f_hi <= 0 && (f->f_type == F_RANGE ||
				f->f_type == F_LRANGE || f->f_type == F_URANGE))
				f->f_hi = linelength;
			switch (f->f_type)
			{
			case F_CONST:
				tlen += strlen(f->f_const) + dlen;
				break;
			case F_LRANGE:
			case F_RANGE:
			case F_URANGE:
				if (f->f_hi > linelength)
					error("range longer than line length");
				tlen += f->f_hi - f->f_lo + 1 + dlen;
				if (f->f_dp > 0)
					tlen += plen;
				break;
			case F_TIME:
				tlen += dtlen(f->f_output) + dlen;
				break;
			default:
				error("bug -- field type out of control");
				break;
			}
		}
	}
	tlen += 2;					/* For '\n' and '\0' */
	return(tlen);
}

/* Free resources for one field */
static void     free_field(Field *fld)
{
	size_t          i;
	SubField       *sf;

	assert(fld != NIL(Field *));
	assert(fld->f_nparts == 0 || fld->f_part != NIL(SubField *));
	for (i = 0; i < fld->f_nparts; i++)
	{
		sf = &fld->f_part[i];
		assert((sf->f_type != F_CONST) || (sf->f_const != NIL(char *)));
		assert((sf->f_type != F_TIME) || (sf->f_input != NIL(char *)));
		assert((sf->f_type != F_TIME) || (sf->f_output != NIL(char *)));
		FREE(sf->f_const);
		FREE(sf->f_input);
		FREE(sf->f_output);
	}
	FREE(fld->f_part);
}

/* Release allocated memory resources */
static void     free_memory(void)
{
	size_t          i;

	FREE(obuffer);
	FREE(ibuffer);
	for (i = 0; i < nfl; i++)
		free_field(&flist[i]);
	FREE(flist);
}

/* Return 1 is string is all blanks, else 0 */
#undef isblankstr	/* Name is reserved by <ctype.h> */
static int isblankstr(char *str)
{
	char c;
	while ((c = *str++) != '\0')
	{
		if (!isspace((Uchar)c))
			return 0;
	}
	return 1;
}

/* Convert string to time using ifmt, and reconvert time to string using ofmt */
static char *tmconvert(char *str, const char *ifmt, const char *ofmt)
{
	char buffer[BUFSIZ];
	struct tm t;
	char *end;
	size_t len;

	end = strptime(str, ifmt, &t);
	if (end == NULL || !isblankstr(end))
		err_report(ERR_ERR, ERR_STAT, "field value <<%s>> cannot be"
		" converted to time using format <<%s>>\n", str, ifmt);
	len = strftime(buffer, sizeof(buffer), ofmt, &t);
	if (len == 0)
		err_report(ERR_ERR, ERR_STAT, "field value <<%s>> cannot be"
		" reformatted using format <<%s>>\n", str, ofmt);
	return(setstr(buffer, buffer + strlen(buffer)));
}

/* Process one input file */
static void     dbldfmt(FILE *fp, char *fn)
{
	size_t          i;
	size_t          j;
	register char  *src;
	register char  *dst;
	register char  *end;
	Field          *fld;
	SubField       *f;

	while (fgets(ibuffer, ibuflen, fp) != NIL(char *))
	{
		if (strlen(ibuffer) != linelength + 1)
			{
			fclose(fp);
			error2("variable or incorrect length records in file:", fn);
			}
		dst = obuffer;
		for (i = 0; i < nfl; i++)
		{
			fld = &flist[i];
			for (j = 0; j < fld->f_nparts; j++)
			{
				f = &fld->f_part[j];
				switch (f->f_type)
				{
				case F_CONST:
					src = f->f_const;
					while (*src)
						*dst++ = *src++;
					break;
				case F_LRANGE:
				case F_RANGE:
				case F_URANGE:
					assert(f->f_lo > 0);
					src = &ibuffer[f->f_lo - 1];
					if (f->f_dp > 0)
					{
						/* Deal with implicit decimal point */
						end = &ibuffer[f->f_hi - f->f_dp - 1];
						while (src <= end)
							*dst++ = *src++;
						src = point;
						while (*src)
							*dst++ = *src++;
						src = end + 1;
					}
					end = &ibuffer[f->f_hi - 1];
					switch (f->f_type)
					{
					case F_LRANGE:
						while (src <= end)
							*dst++ = tolower(*src++);
						break;
					case F_RANGE:
						while (src <= end)
							*dst++ = *src++;
						break;
					case F_URANGE:
						while (src <= end)
							*dst++ = toupper(*src++);
						break;
					}
					break;
				case F_TIME:
					{
					char *ival;
					char *oval;
					ival = setstr(&ibuffer[f->f_lo - 1], &ibuffer[f->f_hi]);
					oval = tmconvert(ival, f->f_input, f->f_output);
					src = oval;
					while  (*src != '\0')
						*dst++ = *src++;
					FREE(ival);
					FREE(oval);
					}
					break;
				default:
					error("bug -- field type out of control");
					break;
				}
			}
			src = delim;
			while (*src)
				*dst++ = *src++;
		}
		*dst = '\0';
		puts(obuffer);
	}
}

int             main(int argc, char **argv)
{
	size_t          obuflen;
	int             opt;
	char           *dp;

	setarg0(argv[0]);
	if (atexit(free_memory) != 0)
		error("atexit() failed");

	linelength = 0;
	point = ".";
	if ((delim = getenv("DBDELIMITER")) == NIL(char *))
		delim = "|";

	/* Allocate too many Field structures */
	flist = (Field *)CALLOC(argc, sizeof(Field));
	nfl = 0;

	while ((opt = GETOPT(argc, argv, "D:P:Vl:c:d:f:r:t:")) != EOF)
	{
		switch (opt)
		{
		case 'D':
			delim = optarg;
			break;

		case 'P':
			point = optarg;
			break;

		case 'l':
			linelength = strtol(optarg, &dp, 0);
			if (dp == optarg)
				error2("non-numeric value for length specifier:", optarg);
			if (*dp != '\0')
				error2("extra data after length specifier:", dp);
			if (linelength <= 0)
				error2("line length should be positive number:", optarg);
			break;

		case 'c':
			const_field(&flist[nfl++], optarg);
			break;

		case 'd':
			decimal_field(&flist[nfl++], optarg);
			break;

		case 'f':
			general_field(&flist[nfl++], optarg);
			break;

		case 'r':
			range_field(&flist[nfl++], optarg);
			break;

		case 't':
			datetime_field(&flist[nfl++], optarg);
			break;

		case 'V':
			version("DBLDFMT", "$Revision: 3.13 $ ($Date: 1998/07/10 18:25:02 $)");
			break;

		default:
			usage(usestr);
			break;
		}
	}

	if (nfl == 0)
	{
		remark("no fields specified");
		usage(usestr);
	}

	if (linelength <= 0)
		error("line length not specified (-l length)");

	/* Make sure there's enough space for long and short lines to show up */
	ibuflen = linelength + 6;
	ibuffer = (char *)MALLOC(ibuflen);
	obuflen = outlength(strlen(delim), strlen(point));
	obuffer = (char *)MALLOC(obuflen);

	filter(argc, argv, optind, dbldfmt);

	return(0);
}
