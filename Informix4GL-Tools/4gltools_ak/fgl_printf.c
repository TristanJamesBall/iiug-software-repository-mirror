/* fgl_printf.c - Functions to implement printf, fprintf, sprintf and related 
   functions in 4GL.
*/
/*
   RCS Header:
   -----------
   $Header: /bbsrc/BLP/fgl_printf.c,v 1.8 2002/01/04 17:21:19 kagel Exp $

   RCS Log:
   --------
   $Log: fgl_printf.c,v $
   Revision 1.8  2002/01/04 17:21:19  kagel
   Fixed fgl_snprintf.

   Revision 1.7  2002/01/04 16:10:03  kagel
   Added fgl_snprintf interface and added snprintf support to arts_printf()./

   Revision 1.6  2002/01/04 14:40:13  kagel
   Fixed problem with too many fgl_open requests.

   Revision 1.5  2002/01/04 14:08:43  kagel
   Incorporated Andrew Hamm's compression of the three functions into one.
   Kept my function names for the C accessible functions, file pointer array,
   and local file handle (fileno clashes with a library function).

   Revision 1.4  2002/01/02 22:01:53  kagel
   Added new functions and fixed some quirks in existing ones.

   Revision 1.3  2001/12/27 17:29:46  kagel
   Added space for null character to allocations and popstring() calls.
   Strings were being truncated by one character.

   Revision 1.1  2001/12/24 18:30:08  kagel
   Initial revision

   Revision 1.2  2001/12/24 18:30:08  kagel
   Fixes.


*/

static const char RCSHeader[] = "@(#)$Header: /bbsrc/BLP/fgl_printf.c,v 1.8 2002/01/04 17:21:19 kagel Exp $";
static const char RCSWhat[] = "$What: <@(#) fgl_printf.c,v	 1.8 > $ $Date: 2002/01/04 17:21:19 $";
static const char RCSCompile[] = "@(#)$cc: " __FILE__ " " __DATE__ " " __TIME__ " $";

#include <stdlib.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>

#include <tools/sqlca.h>
#include <tools/sqltypes.h>
#include <tools/value.h>

/* 4GL stack var externs */
extern value_t *fgl_stack, *fgl_stkptr;

/* Internal variables for this module. */
#define _MAXFILES_ 32
static FILE *__fgl_files__[_MAXFILES_];
static int __fgl_nfiles__ = 0;

typedef enum Scanning_e {Initial, InFmt, EndFmt} Scanning_t;
typedef enum Method_e {dummy, MethodSN, MethodS, MethodF, MethodP} Method_t;

static _fgl_init_files()
{
    if (__fgl_files__[0] == (FILE *)NULL || __fgl_nfiles__ == 0) {
	__fgl_files__[0] = stdin;
	__fgl_files__[1] = stdout;
	__fgl_files__[2] = stderr;
	__fgl_nfiles__ = 3;
    }
}

/* Published as a "C" callable to share file handles between C and 4GL.  Only
   requires that the file has been opened in 4GL.  
   */
FILE *get_fglfhandle( int __fileno__ )
{
    _fgl_init_files();
    
    if (__fileno__ >= __fgl_nfiles__)
	return (FILE *)NULL;
    else if (__fileno__ < 0)
	return (FILE *)NULL;
    else
	return __fgl_files__[__fileno__];
}

static int __fgl_assign_fhandle( FILE *ptr )
{
    int __fileno__;

    _fgl_init_files();

    if (ptr == (FILE *)NULL)
	return -1;

    for (__fileno__=0; __fileno__ < __fgl_nfiles__; __fileno__++)
	if (__fgl_files__[__fileno__] == (FILE *)NULL)
	    break;
    if (__fileno__ == _MAXFILES_) /* No handles left unused. */
	return -2;

    if (__fileno__ == __fgl_nfiles__)
	__fgl_nfiles__++;

    __fgl_files__[__fileno__] = ptr;

    return __fileno__;
}

/* Published as a "C" callable to share file handles between C and 4GL.  Sets a
   file stream that has been previously opened in "C" to be usable in 4GL.
   */
long set_fglfhandle( FILE *ptr )
{
    return __fgl_assign_fhandle( ptr );
}

/* 4GL callable version of fopen.  Use returned filenum in fgl_fflush (),
   fgl_fprintf(), and fgl_close() */
/*
  CALL: fgl_fopen( path, flags ) returning filenum
  */

int fgl_fopen( int nargs )
{
    int __fileno__;
    char filepath[1025];
    char flags[10];
    FILE *ptr;

    popstring( flags, 10 );
    popstring( filepath, 1025 );

    ptr = fopen( filepath, flags );
    if (ptr == (FILE *)NULL)
	__fileno__ = -1;
    else
	__fileno__ = __fgl_assign_fhandle( ptr );

    retlong( __fileno__ );

    return 1;
}

/* Close and disable a file/handle. */
int fgl_fclose( int nargs )
{
    int __fileno__;
    FILE *fp;
    long ret;

    popint( &__fileno__ );

    fp = get_fglfhandle( __fileno__ );
    if (fp == (FILE *)NULL)
	ret = -1;
    else
	ret = fclose( fp );
    __fgl_files__[__fileno__] = (FILE *)NULL;

    retlong( ret );

    return 1;
}

/* 4GL calleable version of fflush. */
/* CALL: fgl_fflush( filenum ) */

int fgl_fflush( int nargs )
{
    int __fileno__;
    FILE *fp;

    popint( &__fileno__ );

    fp = get_fglfhandle( __fileno__ );
    if (fp != (FILE *)NULL)
	fflush( fp );

    return 0;
}


static value_t *get_args(int n)
{
    value_t *pv = fgl_stkptr;
    value_t *args = (value_t *) malloc( sizeof (value_t) * n );
    char str[1025];

    /* Peek at args. */
    while (--n >= 0) {
	memcpy( &args[n], --pv, sizeof (value_t) );

	switch (args[n].v_type) {
	case SQLCHAR:
	    args[n].v_charp = (char *)malloc( args[n].v_len + 1 );
	    popstring( args[n].v_charp, args[n].v_len + 1 );
	    break;

	case SQLSMINT:
	case SQLINT:
	    poplong( &args[n].v_long );
	    args[n].v_type = SQLINT;
	    break;

	case SQLSMFLOAT:
	case SQLFLOAT:
	case SQLDECIMAL:
	    popdub( &args[n].v_double );
	    args[n].v_type = SQLFLOAT;
	    break;

	default:
	    popquote(str, sizeof(str));
	    break;
	}
    }

    return args;
}   /* get_args */


static void free_args(value_t *args, int n)
{
    while (--n >= 0)
	if (args[n].v_type == SQLCHAR)
	    free((void *) args[n].v_charp);

    free((void *) args);
}   /* free_args */



static int art_printf( Method_t method, int nargs )
{
    static char indxstr[] = "cCpsSdfgGiuxXoeEn";

    value_t *args;
    int n, ix, __fileno__, ret, result;
    char format[1024], fmt[1025], *fr, *to;
    Scanning_t state;
    char outtemp[1025], *outstring;
    int outsize, left;
    char *ftn_name;
    FILE *outfile;

    args = get_args(nargs);
    popstring( format, sizeof(format) );

    switch (method)
    {
    case MethodSN:
	ftn_name = "fgl_snprintf";
	popint( &outsize );
	left = outsize + 1;
	outstring = malloc( left + 1 ); /* Just to be safe. */
	break;

    case MethodS:
	ftn_name = "fgl_sprintf";
	outsize = 1025;
	outstring = malloc(outsize);
	break;

    case MethodF:
	ftn_name = "fgl_fprintf";
	popint( &__fileno__ );
	outfile = get_fglfhandle( __fileno__ );
	break;

    case MethodP:
	ftn_name = "fgl_printf";
	outfile = stdout;
	break;

    default:
	retint( -1 );

	return 1;
    }

    /* OK, now I've got the args and the stack is properly popped.
     * Now's the time to set up and call the ?printf function.
     * Hmmmmmm, how to do that ....
     * OK, a partial scan of the format string to identify the spec 
     * for each argument ONLY.  Then ?printf each separately!
     */

    ret = 0;
    fr = format;
    memset( fmt, 0, sizeof fmt );
    for (ix=0; ix < nargs; ix++) {
	/* ?printf each argument from 4GL. */
	state = Initial;
	to = fmt;
	result = 0;

	/* Copy to end of next format specifier taking any leading text. */
	do {
	    switch (state) {
	    case Initial:
		if (*fr != '%')
		    *to++ = *fr;
		else if (*(fr + 1) == '%') {
		    /* Don't get confused by escaped percents! */
		    /* NOT supporting redundant escapes like %q! */
		    *to++ = '%';
		    *to++ = '%';
		    fr++;
		} else {
		    state = InFmt;
		    *to++ = '%';
		}
		break;

	    case InFmt:
		*to++ = *fr;
		if (strchr( indxstr, *fr ) != (char *)NULL)
		    state = EndFmt;
		break;

	    case EndFmt:
	    default:
		fprintf( stderr,
			 "%s: State machine error (%d)!\n",
			 ftn_name, state );
		break;
	    }
	} while (*++fr != (char)0 && state != EndFmt);
	*to = (char)0;

	if (strlen( fmt ) > 0) {
	    switch (args[ix].v_type)
	    {
	    case SQLCHAR:
		if (method == MethodS)
		    result = sprintf( outtemp, fmt, args[ix].v_charp );
		else if (method == MethodSN) {
		    outtemp[0] = (char)0;
		    result = snprintf( outtemp, left, fmt, args[ix].v_charp );
		    if (result < 0) {
			result = strlen( outtemp );
		    }
		} else
		    result = fprintf( outfile, fmt, args[ix].v_charp );
		break;

	    case SQLINT:
		if (method == MethodS)
		    result = sprintf( outtemp, fmt, args[ix].v_long );
		else if (method == MethodSN) {
		    outtemp[0] = (char)0;
		    result = snprintf( outtemp, left, fmt, args[ix].v_long );
		    if (result < 0) {
			result = strlen( outtemp );
		    }
		} else
		    result = fprintf( outfile, fmt, args[ix].v_long );
		break;

	    case SQLFLOAT:
		if (method == MethodS)
		    result = sprintf( outtemp, fmt, args[ix].v_double );
		else if (method == MethodSN) {
		    outtemp[0] = (char)0;
		    result = snprintf( outtemp, left, fmt, args[ix].v_double );
		    if (result < 0) {
			result = strlen( outtemp );
		    }
		} else
		    result = fprintf( outfile, fmt, args[ix].v_double );
		break;

	    default:
		result = -1;
		fprintf( stderr,
			 "%s: Type mapping error (%d)! \n",
			 ftn_name, args[ix].v_type );
		break;
	    }

	    if (result >= 0) {
		if (method == MethodS) {
		    if (outsize < ret + 1) {
			int grow = strlen(outtemp) + 1;
			if (grow < 1025)
			    grow = 1025;
			outsize += grow;
			outstring = realloc( outstring, outsize );
		    }
		    strcat( outstring, outtemp );
		} else if (method == MethodSN) {
		    strncat( outstring, outtemp, (left > 1 ? left : 0) );
		    if (result > left)
			result = left;
		    left -= result;
		    if (ret >= outsize || left <= 0) {
			left = 0;
			ret += result;
			break;
		    }
		}
		ret += result;
	    }
	}
    }

    if (*fr != (char)0) {
	result = 0;
	if (method == MethodS)
	    result = sprintf( outtemp, fr );
	else if (method == MethodSN && left > 0) {
	    outtemp[0] = (char)0;
	    result = snprintf( outtemp, left, fr );
	    if (result < 0) {
		result = strlen( outtemp );
	    }
	} else
	    result = fprintf( outfile, fr );

	if (result >= 0) {
	    if (method == MethodS) {
		if (outsize < ret + 1) {
		    int grow = strlen( outtemp ) + 1;

		    if (grow < 1025)
			grow = 1025;
		    outsize += grow;
		    outstring = realloc( outstring, outsize );
		}

		strcat( outstring, outtemp );
	    } else if (method == MethodSN) {
		strncat( outstring, outtemp, (left > 1 ? left : 0) );
		if (result > left)
		    result = left;
		left -= result;
		if (ret >= outsize || left <= 0) {
		    left = 0;
		}
	    }
	    ret += result;
	}
    }

    free_args(args, nargs);

    if (method == MethodS || method == MethodSN) {
        retquote(outstring);
        retlong(ret);
        free(outstring);
        return 2;
    } else {
	retlong(ret);
	return 1;
    }
}   /* art_printf */



/* 4GL callable version of sprintf.  Returns outstring and nchars. */
/* CALL: fgl_sprintf( fmt, ... ) returning outstring, nchars */
int fgl_sprintf( int nargs )
{
    return art_printf(MethodS, nargs - 1);
}   /* fgl_sprintf */


/* 4GL callable version of snprintf.  Returns outstring and nchars. */
/* CALL: fgl_snprintf( maxchars, fmt, ... ) returning outstring, nchars */
int fgl_snprintf( int nargs )
{
    return art_printf(MethodSN, nargs - 2);
}   /* fgl_snprintf */


/* 4GL callable version of fprintf. */
/* CALL: fg_fprintf( fileno, fmt, ... ) returning nchars */
int fgl_fprintf( int nargs )
{
    return art_printf(MethodF, nargs - 2);
}   /* fgl_fprintf */


/* 4GL callable version of printf. */
/* CALL: fgl_printf( fmt, ... ) returning nchars */
int fgl_printf( int nargs )
{
    return art_printf(MethodP, nargs - 1);
}   /* fgl_printf */

