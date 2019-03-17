/*
@(#)File:           $RCSfile: stderr.c,v $
@(#)Version:        $Revision: 9.15 $
@(#)Last changed:   $Date: 2010/08/29 17:55:55 $
@(#)Purpose:        Error reporting routines
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1988-91,1996-99,2001,2003,2005-10
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

/*
** Configuration (defined by software using stderr.c):
** USE_STDERR_SYSLOG   - include syslog functionality
** USE_STDERR_FILEDESC - include file descriptor functionality
*/

#ifdef JLSS_STDERR
#define USE_STDERR_FILEDESC
#define USE_STDERR_SYSLOG
#endif /* JLSS_STDERR */

#include "stderr.h"

#include <assert.h>
#include <ctype.h>
#include <errno.h>
#include <string.h>
#include <stdlib.h>
#include <stdarg.h>
#include <time.h>

#ifdef HAVE_UNISTD_H
#include <unistd.h>
#else
extern int getpid(void);
extern int write(int, const char *, size_t);
#endif /* HAVE_UNISTD_H */

enum { MAX_MSGLEN = 2048 };

/* Is syslog available and wanted? */
#if !defined(HAVE_SYSLOG_H) || !defined(HAVE_SYSLOG) || !defined(USE_STDERR_SYSLOG)
#undef USE_STDERR_SYSLOG
#undef HAVE_SYSLOG_H
#undef HAVE_SYSLOG
#endif /* syslog configuration */

typedef struct err_output err_output;
typedef void (*err_function)(err_output *out);
struct err_output
{
    err_function function;
    int          flags;
    int          estat;
    int          errnum;
    const char  *format;
    va_list      args;
    union
    {
        FILE    *fp;
        int      fd;
    }            handle;
};

/* Global format strings */
const char err_format1[] = "%s\n";
const char err_format2[] = "%s %s\n";

static const char def_format[] = "%Y-%m-%d %H:%M:%S";
static const char *tm_format = def_format;
static char arg0[ERR_MAXLEN_ARGV0+1] = "**undefined**";

/* Permitted default error flags */
enum { ERR_LOGOPTS = ERR_NOFLUSH | ERR_EXIT | ERR_ABORT | ERR_STAMP |
                     ERR_NOARG0  | ERR_PID  | ERR_ERRNO };
static int   err_flags = 0;     /* Default error flags (ERR_STAMP, ERR_PID, etc) */

/* Where do messages go?
** errlog - defined in stderrlog.c
** err_fd - defined in stderrfd.c
**
**  if   (defined USE_STDERR_SYSLOG && errlog != 0) ==> syslog
**  elif (err_fd >= 0)                              ==> file descriptor
**  else                                            ==> file pointer
*/
static FILE *errout =  0;

/*
** err_???_print() functions are named systematically, and are all static.
**
** err_[ev][crx][fno]_print():
** --   e   takes ellipsis argument
** --   v   takes va_list argument
** --   c   conditionally exits
** --   r   returns (no exit)
** --   x   exits (no return)
** --   f   takes file pointer
** --   n   no file pointer (use errout)
** --   o   use err_output structure
**
** NB: no-return and printf-like can only be attached to declarations, not definitions.
*/

static void err_vxn_print(int flags, int estat, const char *format, va_list args)
                NORETURN();
static void err_exn_print(int flags, int estat, const char *format, ...)
                NORETURN() PRINTFLIKE(3,4);
static void err_terminate(int flags, int estat) NORETURN();
static void (err_vxo_print)(err_output *out) NORETURN();

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_stderr_c[] = "@(#)$Id: stderr.c,v 9.15 2010/08/29 17:55:55 jleffler Exp $";
#endif /* lint */

/*
** Set default log options, returning old value.
** Setting ERR_EXIT and ERR_ABORT is permitted but not recommended.
*/
int err_setlogopts(int new_opts)
{
    int old_opts = err_flags;
    err_flags = new_opts & ERR_LOGOPTS;
    return(old_opts);
}

/* Return default log options */
int err_getlogopts(void)
{
    return(err_flags);
}

/* Change the definition of 'stderr', reporting on the old one too */
/* NB: using err_stderr((FILE *)0) simply reports the current 'stderr' */
FILE *(err_stderr)(FILE *newerr)
{
    FILE *old;

    if (errout == 0)
        errout = stderr;
    old = errout;
    if (newerr != 0)
        errout = newerr;
    return(old);
}

/* Return stored basename of command */
const char *(err_getarg0)(void)
{
    return(arg0);
}

/* Store basename of command, excluding trailing slashes */
void (err_setarg0)(const char *argv0)
{
    /* Ignore three pathological program names -- NULL, "/" and "" */
    if (argv0 != 0 && *argv0 != '\0' && (*argv0 != '/' || *(argv0 + 1) != '\0'))
    {
        const char *cp;
        size_t nbytes = sizeof(arg0) - 1;

        if ((cp = strrchr(argv0, '/')) == 0)
        {
            /* Basename of file only */
            cp = argv0;
        }
        else if (*(cp + 1) != '\0')
        {
            /* Regular pathname containing slashes but not trailing slashes */
            cp++;
        }
        else
        {
            /* Skip backwards over trailing slashes */
            const char *ep = cp;
            while (ep > argv0 && *ep == '/')
                ep--;
            /* Skip backwards over non-slashes */
            cp = ep;
            while (cp > argv0 && *cp != '/')
                cp--;
            assert(ep >= cp);
            cp++;
            nbytes = (size_t)(ep - cp) + 1;
            if (nbytes > sizeof(arg0) - 1)
                nbytes = sizeof(arg0) - 1;
        }
        strncpy(arg0, cp, nbytes);
        arg0[nbytes] = '\0';
    }
}

const char *(err_rcs_string)(const char *s2, char *buffer, size_t buflen)
{
    const char *src = s2;
    char *dst = buffer;
    char *end = buffer + buflen - 1;

    /*
    ** Bother RCS!  We've probably been given something like:
    ** "$Revision: 9.15 $ ($Date: 2010/08/29 17:55:55 $)"
    ** We only want to emit "7.5 (2001/08/11 06:25:48)".
    ** Skip the components between '$' and ': ', copy up to ' $',
    ** repeating as necessary.  And we have to test for overflow!
    ** Also work with the unexpanded forms of keywords ($Keyword$).
    ** Never needed this with SCCS!
    */
    while (*src != '\0' && dst < end)
    {
        while (*src != '\0' && *src != '$')
        {
            *dst++ = *src++;
            if (dst >= end)
                break;
        }
        if (*src == '$')
            src++;
        while (*src != '\0' && *src != ':' && *src != '$')
            src++;
        if (*src == '\0')
            break;
        if (*src == '$')
        {
            /* Unexpanded keyword '$Keyword$' notation */
            src++;
            continue;
        }
        if (*src == ':')
            src++;
        if (*src == ' ')
            src++;
        while (*src != '\0' && *src != '$')
        {
            /* Map / in 2009/02/15 to dash */
            /* Heuristic - maps slashes surrounded by digits to dashes */
            char c = *src++;
            if (c == '/' && isdigit(*src) && isdigit(*(src-2)))
                c = '-';
            *dst++ = c;
            if (dst >= end)
                break;
        }
        if (*src == '$')
        {
            if (*(dst-1) == ' ')
                dst--;
            src++;
        }
    }
    *dst = '\0';
    return(buffer);
}

/* Format a time string for now (using ISO8601 format) */
/* Allow for future settable time format with tm_format */
static char *err_time(char *buffer, size_t buflen)
{
    time_t  now;
    struct tm *tp;

    now = time((time_t *)0);
    tp = localtime(&now);
    strftime(buffer, buflen, tm_format, tp);
    return(buffer);
}

#if defined(USE_STDERR_SYSLOG) || defined(USE_STDERR_FILEDESC)
#include "stderrfmt.c"
#endif /* USE_STDERR_SYSLOG || USE_STDERR_FILEDESC */

#if defined(USE_STDERR_SYSLOG)
#include "stderrlog.c"
#endif /* USE_STDERR_SYSLOG */

#if defined(USE_STDERR_FILEDESC)
#include "stderrfd.c"
#endif /* USE_STDERR_FILEDESC */

/* err_out_stdio - report error via stdio */
static void (err_out_stdio)(err_output *out)
{
    FILE *fp = out->handle.fp;

    if ((out->flags & ERR_NOARG0) == 0)
        fprintf(fp, "%s: ", err_getarg0());
    if (out->flags & ERR_STAMP)
    {
        char timbuf[32];
        fprintf(fp, "%s - ", err_time(timbuf, sizeof(timbuf)));
    }
    if (out->flags & ERR_PID)
        fprintf(fp, "pid=%d: ", (int)getpid());
    vfprintf(fp, out->format, out->args);
    if (out->flags & ERR_ERRNO)
        fprintf(fp, "error (%d) %s\n", out->errnum, strerror(out->errnum));
    fflush(fp);
}

static void err_set_stdio(err_output *out)
{
    if (errout == 0)
        errout = stderr;
    out->function  = err_out_stdio;
    out->handle.fp = errout;
}

/* Set function and handle fields of err_output structure */
static void err_selector(err_output *out)
{
#if defined(USE_STDERR_SYSLOG)
    if (errlog)
    {
        out->function  = err_out_syslog;
        out->handle.fp = 0;
        return;
    }
#endif /* USE_STDERR_SYSLOG */
#if defined(USE_STDERR_FILEDESC)
    if (err_fd >= 0)
    {
        out->function  = err_out_fd;
        out->handle.fd = err_fd;
        return;
    }
#endif /* USE_STDERR_FILEDESC */
    err_set_stdio(out);
}

/* Most fundamental (and flexible) error message printing routine - always returns */
static void (err_vro_print)(err_output *out)
{
    out->errnum = errno;     /* Capture errno before it is damaged! */
    if ((out->flags & ERR_NOFLUSH) == 0)
        fflush(0);
    out->function(out);
}

/* Terminate program - abort or exit */
static void err_terminate(int flags, int estat)
{
    assert(flags & (ERR_ABORT|ERR_EXIT));
    if (flags & ERR_ABORT)
        abort();
    exit(estat);
}

/* Most fundamental (and flexible) error message printing routine - may return */
static void (err_vco_print)(err_output *out)
{
    err_vro_print(out);
    if (out->flags & (ERR_ABORT|ERR_EXIT))
        err_terminate(out->flags, out->estat);
}

/* Analog of err_vco_print() which guarantees 'no return' */
static void (err_vxo_print)(err_output *out)
{
    err_vro_print(out);
    err_terminate(out->flags, out->estat);
}

/*
** Use of va_copy() and va_end() is necessary on MacOS X in 64-bit
** compilation (but not 32-bit).  It should also work fine everywhere
** else.  NB: the C standard (ISO/IEC 9899:1999) says: Each invocation
** of the va_start and va_copy macros shall be matched by a
** corresponding invocation of the va_end macro in the same function.
*/

/* Print error message to current error output - no return */
static void (err_vxn_print)(int flags, int estat, const char *format, va_list args)
{
    err_output out = { .flags = flags, .estat = estat, .format = format };
    va_copy(out.args, args);
    err_selector(&out);
    err_vxo_print(&out);
    va_end(out.args);
}

/* Print error message to current error output - no return */
static void err_exn_print(int flags, int estat, const char *format, ...)
{
    va_list args;

    va_start(args, format);
    err_vxn_print(flags, estat, format, args);
    va_end(args);
}

/* Print error message to default output - always returns */
static void err_ern_print(int flags, const char *format, ...)
{
    err_output out = { .function = err_out_stdio, .flags = flags,
                       .format = format, .estat = EXIT_SUCCESS };
    va_start(out.args, format);
    err_selector(&out);
    err_vro_print(&out);
    va_end(out.args);
}

/* Print error message to nominated output - always returns */
static void err_erf_print(FILE *fp, int flags, const char *format, ...)
{
    err_output out = { .function = err_out_stdio, .flags = flags,
                       .handle.fp = fp, .format = format, .estat = EXIT_SUCCESS };
    va_start(out.args, format);
    err_vro_print(&out);
    va_end(out.args);
}

static void err_vrn_print(int flags, const char *format, va_list args)
{
    err_output out = { .flags = flags, .format = format, .estat = EXIT_SUCCESS };
    va_copy(out.args, args);
    err_set_stdio(&out);
    err_vro_print(&out);
    va_end(out.args);
}

/* External interfaces */

/* External interface to err_vcf_print() - may return */
void (err_logmsg)(FILE *fp, int flags, int estat, const char *format, ...)
{
    err_output out = { .function = err_out_stdio, .flags = flags, .format = format,
                       .estat = estat, .handle.fp = fp };
    va_start(out.args, format);
    err_vco_print(&out);
    va_end(out.args);
}

/* Print message using current error file */
void (err_print)(int flags, int estat, const char *format, va_list args)
{
    err_output out = { .flags = flags, .format = format, .estat = estat };
    va_copy(out.args, args);
    err_set_stdio(&out);
    err_vco_print(&out);
    va_end(out.args);
}

/* Report warning including message from errno */
void (err_sysrem)(const char *format, ...)
{
    va_list         args;

    va_start(args, format);
    err_vrn_print(ERR_SYSREM | err_getlogopts(), format, args);
    va_end(args);
}

/* Report error including message from errno */
void (err_syserr)(const char *format, ...)
{
    va_list         args;

    va_start(args, format);
    err_vxn_print(ERR_SYSERR | err_getlogopts(), ERR_STAT, format, args);
    va_end(args);
}

/* Report warning */
void (err_remark)(const char *format, ...)
{
    va_list         args;

    va_start(args, format);
    err_vrn_print(ERR_REM | err_getlogopts(), format, args);
    va_end(args);
}

/* Report error */
void (err_error)(const char *format, ...)
{
    va_list         args;

    va_start(args, format);
    err_vxn_print(ERR_ERR | err_getlogopts(), ERR_STAT, format, args);
    va_end(args);
}

/* Report message - sometimes exiting too */
void (err_report)(int flags, int estat, const char *format, ...)
{
    va_list         args;

    va_start(args, format);
    err_print(flags, estat, format, args);
    va_end(args);
}

/* Print usage message and exit with failure status */
void (err_usage)(const char *s1)
{
    err_exn_print(ERR_NOARG0|ERR_EXIT, EXIT_FAILURE, "Usage: %s %s\n", err_getarg0(), s1);
}

/* Report failure and generate core dump */
void (err_abort)(const char *format, ...)
{
    va_list         args;

    va_start(args, format);
    err_vxn_print(ERR_ABORT | err_getlogopts(), EXIT_FAILURE, format, args);
    va_end(args);
}

/* Report version information (no exit), removing embedded RCS keyword strings (but not values) */
void (err_printversion)(const char *program, const char *verinfo)
{
    char buffer[64];

    if (strchr(verinfo, '$'))
        verinfo = err_rcs_string(verinfo, buffer, sizeof(buffer));
    err_erf_print(stdout, ERR_DEFAULT, "%s Version %s\n", program, verinfo);
}

/* Report version information and exit, removing embedded RCS keyword strings (but not values) */
void (err_version)(const char *program, const char *verinfo)
{
    err_printversion(program, verinfo);
    exit(EXIT_SUCCESS);
}

/* Report an unrecoverable internal error and exit */
/* Abort if JLSS_INTERNAL_ERROR_ABORT set in environment */
void (err_internal)(const char *function, const char *format, ...)
{
    va_list args;
    int flags = ERR_EXIT;
    const char *ev = getenv("JLSS_INTERNAL_ERROR_ABORT");

    va_start(args, format);
    if (ev != 0 && *ev != '\0')
        flags = ERR_ABORT;  /* Generate core dump */
    err_ern_print(ERR_REM | err_getlogopts(),
                  "unrecoverable internal error in function %s():\n", function);
    err_vxn_print(flags | err_getlogopts(), EXIT_FAILURE, format, args);
    va_end(args);
}

#ifdef TEST

#error Use separate test program test.stderr.c

#endif /* TEST */
