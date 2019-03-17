/*
@(#)File:           $RCSfile: rdslink.c,v $
@(#)Version:        $Revision: 3.14 $
@(#)Last changed:   $Date: 2010/02/28 17:18:59 $
@(#)Purpose:        Linker for I4GL-RDS
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-93,1997,1999,2002,2006-07,2010
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

/* -- Include Files */

#ifdef lint
#ifndef DEBUG
#define DEBUG
#endif /* DEBUG */
#endif /* lint */

#define MAIN_PROGRAM
#define USE_JLSS_GETOPT

#include "config.h"

#include <limits.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <ar.h>

#include "archive.h"
#include "bitmap.h"
#include "debug.h"
#include "emalloc.h"
#include "getopt.h"
#include "rdslib.h"
#include "rdsscan.h"
#include "stderr.h"
#include "jlss.h"

/* -- Constant Definitions */

#ifndef MAXUSRLIBDIRS
#define MAXUSRLIBDIRS   20
#endif /* MAXUSRLIBDIRS */

#ifndef RDS_COMPILER
#define RDS_COMPILER "fglpc"
#endif

#define MAXUSRLIBS  (MAXUSRLIBDIRS*4)

/* -- Type Definitions */

typedef struct stat Stat;

/* -- Declarations */

static char    *rds_compiler = RDS_COMPILER;
static char     tmpfilename[PATH_MAX];
static long     rdslib_size = 0;/* Offset added to seeks in RDS_FILE */
static FILE    *tfp;            /* File pointer for temporary file */

static char     deflibdir[PATH_MAX];
static const char *usrlibdir[MAXUSRLIBDIRS];
static int      n_usrlibdir = 0;

/* Eric Wilde <ewilde@bsmdevelopment.com>  2006-11-15 */
static char     *multilibs[MAXUSRLIBS];
static int       n_multilibs = 0;
static int       wantmulti = FALSE;

static const char usestr[] = "[-o output] [-L libdir][-cdMrRV][-D #] [file ...] [-l lib]";

static void  addtolibdirlist(const char *s);
static void  doscanfile(char *fname);
static void  doscanlib(char *s);
static void  initliblist(void);
static void  inittmpfile(void);
static void  rdslib(char *archive);
static void  rewrite(char *fn1, char *fn2);
static void  cleanup(void);
static void  rdscompile(char *fname);

extern const char *dirname(const char *s);

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_rdslink_c[] = "@(#)$Id: rdslink.c,v 3.14 2010/02/28 17:18:59 jleffler Exp $";
#endif /* lint */

int main(int argc, char **argv)
{
    int             opt;
    char           *outfilename = RDS_DEFOUTFILE;
    int             prudef = FALSE;
    int             donefile = 0;

    err_setarg0(argv[0]);
    initliblist();
    dfl_signals();
    inittmpfile();
    opterr = 0;

    /**
    ** Process argument list.
    ** Using RETURN_IN_ORDER feature of GNU GETOPT(3).
    ** Option arguments can be mixed with plain arguments, and will
    ** be returned in the order specified on the command line.
    ** GETOPT(3) identifies plain arguments with the return code '\0'.
    */
    while ((opt = GETOPT(argc, argv, "-cC:o:l:dD:L:MrRV")) != EOF)
    {
        switch (opt)
        {
        case 'C':
            rds_compiler = optarg;
            break;
        case 'c':
            prudef = TRUE;
            break;
        case 'd':
            db_setdebug(2);
            break;
        case 'D':
            db_setdebug(atoi(optarg));
            break;
        case 'L':
            addtolibdirlist(optarg);
            break;
        case 'M':
            wantmulti = TRUE;
            break;
        case 'o':
            outfilename = optarg;
            break;
        case 'l':
            doscanlib(optarg);
            donefile++;
            break;
        case 'r':
            show_resolution = 1;
            break;
        case 'R':
            show_resolution = 2;
            break;
        case '\0':
            /* Plain file (or absolute name for library) */
            doscanfile(optarg);
            donefile++;
            break;
        case 'V':
            err_version("RDSLINK", &"@(#)2010.02 " STR_SYSTEM[4]);
            break;
        default:
            err_usage(usestr);
            break;
        }
    }

    if (donefile == 0)
        err_usage(usestr);

    /* Process the multi-pass libraries, if any */
    if (n_multilibs > 0)
    {
        int i;
        int n_defs;       /* Number of undefined symbols */
        int o_defs = 0;   /* Previous number of undefined symbols */
        wantmulti = FALSE;

        /* While the number of defined symbols changes, keep resolving */
        while ((n_defs = count_defs()) > o_defs)
        {
            TRACE((2, "rescan libraries: definitions %d\n", n_defs));
            o_defs = n_defs;
            for (i = 0; i < n_multilibs; i++)
                rdslib(multilibs[i]);
        }

        /* Free up the library names */
        for (i = 0; i < n_multilibs; i++)
        {
            FREE(multilibs[i]);
            multilibs[i] = 0;
        }
    }

    /* Write fully-linked file to output file */
    /* Links if possible, otherwise copies */
    rewrite(tmpfilename, outfilename);

    if (prudef == TRUE)
        print_undefs();

    return(0);
}

/*
**  Process named library file
*/
static void rdslib(char *archive)
{
    FILE           *fp;
    long            ar_size;
    Archive         header;
    Stat            sb;

    db_print(1, "Processing archive %s\n", archive);
    (void) db_newindent();

    if ((fp = ar_open(archive)) == NIL(FILE *))
    {
        if (ar_errno == -1)
            err_error2("cannot open file", archive);
        else
            err_error2(archive, "is not an archive");
    }

    if (fstat(fileno(fp), &sb) != 0)
        err_error2("failed to stat archive", archive);

    if (ar_find(fp, RDS_FILE, &header) <= 0)
    {
        err_report(ERR_ERR, ERR_STAT,
             "archive %s does not contain an %s file\n", archive, RDS_FILE);
    }

    /* Check whether library modified since RDSLIB last used on it */
    if (sb.st_mtime > header.ar_date + RDS_TIMEGAP)
    {
        err_report(ERR_ERR, ERR_STAT,
                   "%s file in archive %s is out of date -- use %s\n",
                   RDS_FILE, archive, RDS_LIB);
    }

    /*
    ** If the user wants multiple passes through the libraries
    ** until all symbols are resolved, save its name.
    */
    if ((wantmulti == TRUE) && (n_multilibs < (MAXUSRLIBS)))
    {
        multilibs[n_multilibs] = NOSTRICT(char *, MALLOC(strlen(archive) + 1));
        strcpy(multilibs[n_multilibs++], archive);
    }

    rdslib_size = AR_ROUND(header.ar_size) + AR_HEADERSIZE;

    ar_size = header.ar_size;
    scanfile(fp, archive, ar_member(&header), ar_size, 0L, tfp);

    (void) ar_close(fp);

    (void) db_oldindent();
    db_print(1, "Finished archive %s\n", archive);
}

/*
** Process __.RDSLIB XDEFS section
** -- n:    Number of XDEFS in this block
** -- b:    XDEF data
** -- save: XDEF string list
** -- fp:   Input file (must be an archive)
**
**  loc_xdefs() returns a number of seek definitions, each of which
**  will satisfy at least one undefined external reference.  The list
**  is usually not unique -- the same seek offset may occur several
**  times but all occurrences will be adjacent in the list.
*/
void block_0x22(int n, char *b, char *save, const char *archive, FILE *fp)
{
    int         i;
    int         n_seeks;
    long        pseek;          /* Previous seek */
    long        aseek;          /* Actual seek */
    long        ar_size;
    Archive     header;

    while ((n_seeks = loc_xdefs(n, b, save)) > 0)
    {
        pseek = -1;
        for (i = 0; i < n_seeks; i++)
        {
            if (seeklist[i].seek != pseek)
            {
                aseek = seeklist[i].seek + rdslib_size;
                TRACE((6, "Logical offset = 0x%08X, Physical offset = 0x%08X\n",
                       seeklist[i].seek, aseek));
                (void)ar_next(fp, aseek, &header);
                ar_size = header.ar_size;
                scanfile(fp, archive, ar_member(&header), ar_size, aseek, tfp);

                if (show_resolution == 1)
                {
                    /* Just show the first one */
                    printf("%s(%s) defines %s%s referenced by %s\n",
                           rds_basename(archive), ar_member(&header),
                           seeklist[i].name, seeklist[i].tail, seeklist[i].file);
                }
            }

            if (show_resolution > 1)
            {
                /* Show all of them */
                printf("%s(%s) defines %s%s referenced by %s\n",
                       rds_basename(archive), ar_member(&header),
                       seeklist[i].name, seeklist[i].tail, seeklist[i].file);
            }

            pseek = seeklist[i].seek;
        }
    }
}

/*
**  By default, RDSLINK only looks for libraries in ${INFORMIXDIR}/lib
*/
static void initliblist(void)
{
    char           *ixd;

    if ((ixd = getenv("INFORMIXDIR")) == NIL(char *))
        ixd = "/usr/informix";
    sprintf(deflibdir, "%s/lib", ixd);
}

/*
**  Cleanup routines
**  cleanup() is called by the code in stderr.c before the program exits
**  NB: cleanup() is registered with atexit()
*/
static void     cleanup(void)
{
    (void) unlink(tmpfilename);
}

/*
**  Signal handler
*/
static SIGTYPE sig_catcher(int i)
{
    err_report(ERR_ERR, ERR_STAT, "terminated by signal %d\n", i);
    /* NOTREACHED */
}

/*
** Create empty intermediate file for output
*/
static void     inittmpfile(void)
{
    char           *dbtemp;
    int             tfd;

    dbtemp = getenv("DBTEMP");
    if (dbtemp == NIL(char *))
        dbtemp = getenv("TMPDIR");
    if (dbtemp == NIL(char *))
        dbtemp = "/tmp";

    sprintf(tmpfilename, "%s/rld.XXXXXX", dbtemp);
    tfd = mkstemp(tmpfilename);
    set_signals(sig_catcher);
    atexit(cleanup);
    if ((tfp = fdopen(tfd, "w+")) == NIL(FILE *))
        err_error2("failed to create temporary file", tmpfilename);
}

/*
** Copy intermediate file over final output file.
** -- fn1: Temporary file name
** -- fn2: Output file name
*/
static void     rewrite(char *fn1, char *fn2)
{
    FILE           *fp;
    char            buffer[BUFSIZ];
    long            n;

    TRACE((3, "Creating output file %s\n", fn2));

    /* Ignore signals from here on */
    set_signals(SIG_IGN);

    if ((fp = fopen(fn2, "w")) == NIL(FILE *))
        err_error2("cannot open output file", fn2);
    if (fseek(tfp, 0L, 0) != 0)
        err_error1("cannot rescan temporary file");
    while ((n = fread(buffer, sizeof(char), sizeof(buffer), tfp)) > 0)
    {
        if (fwrite(buffer, (unsigned)n, 1, fp) != 1)
        {
            err_error2("failed while writing file", fn2);
        }
    }
    if (fclose(fp) != 0)
        err_error2("failed while writing file", fn2);
    TRACE((3, "Output file complete\n"));
    (void) fclose(tfp);
    (void) unlink(fn1);
}

/*
** Add directory to list of user-defined library directories
*/
static void addtolibdirlist(const char *s)
{
    if (n_usrlibdir >= MAXUSRLIBDIRS)
        err_error1("too many user-defined library directories -- sorry!");
    usrlibdir[n_usrlibdir++] = s;
}

/*
** Scan file (but is it a library or a .4go file?)
*/
static void     doscanfile(char *fname)
{
    char           *dot;
    FILE           *fp;
    Stat            sb;
    char            nname[PATH_MAX];

    if ((dot = strrchr(fname, '.')) == NIL(char *))
        err_error2("unrecognised file type", fname);
    if (strcmp(dot, ".4go") == 0)
    {
        /* Plain .4go file */
        if ((fp = fopen(fname, "r")) == NIL(FILE *))
            err_error2("failed to open file", fname);
        if (fstat(fileno(fp), &sb) != 0)
            err_error2("failed to stat file", fname);
        scanfile(fp, NIL(char *), fname, sb.st_size, 0L, tfp);
        (void) fclose(fp);
    }
    else if (strcmp(dot, RDS_LIBEXT) == 0)
    {
        /* RDSLIB archive -- I hope */
        rdslib(fname);
    }
    else if (strcmp(dot, ".4gl") == 0)
    {
        /* An I4GL source file.  Damn! */
        rdscompile(fname);
        *dot = '\0';
        vstrcpy(nname, 2, fname, ".4go");
        doscanfile(nname);  /* Recursion */
    }
    else
        err_error2("unrecognised file type", fname);
}

/*
**  Scan a library specified by -lxx
**  Library name is really xyz/libxx.4ga
*/
static void     doscanlib(char *s)
{
    char            basename[NAME_MAX + 1];
    char            pathname[PATH_MAX];
    int             i;
    int             status;

    if (strlen(s) > NAME_MAX - (sizeof("lib.4ga") - 1))
        err_report(ERR_ERR, ERR_STAT,
                   "library name lib%s.4ga is too long\n", s);
    sprintf(basename, "lib%s.4ga", s);

    status = FALSE;
    for (i = 0; i < n_usrlibdir; i++)
    {
        (void) vstrcpy(pathname, 3, usrlibdir[i], "/", basename);
        if (access(pathname, R_OK) == 0)
        {
            status = TRUE;
            break;
        }
    }

    if (status == FALSE)
    {
        (void) vstrcpy(pathname, 3, deflibdir, "/", basename);
        if (access(pathname, R_OK) == 0)
            status = TRUE;
    }

    if (status == FALSE)
        err_report(ERR_ERR, ERR_STAT,
                   "cannot locate library lib%s.4ga\n", s);
    rdslib(pathname);
}

static void rdscompile(char *fname)
{
    char    cmd[3*PATH_MAX];

    sprintf(cmd, "%s -p %s %s\n", rds_compiler, dirname(fname), fname);
    if (system(cmd) != 0)
        err_error2("failed to compile", fname);
}
