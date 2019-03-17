/*
@(#)File:           $RCSfile: rdslib.c,v $
@(#)Version:        $Revision: 3.15 $
@(#)Last changed:   $Date: 2010/02/28 17:18:45 $
@(#)Purpose:        Library tool for I4GL-RDS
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
#include <string.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <ar.h>
#include <unistd.h>
#include <time.h>

#include "archive.h"
#include "bitmap.h"
#include "debug.h"
#include "emalloc.h"
#include "rdslib.h"
#include "rdsscan.h"
#include "stderr.h"
#include "getopt.h"
#include "jlss.h"

/* Otherwise utimbuf is in sys/types.h, which is already included */
#ifdef UTIMBUF_IN_UTIME_H
#include <utime.h>
#endif /* UTIMBUF_IN_UTIME_H */

#ifdef NO_UTIMBUF
#include "utime.h"
#endif /* NO_UTIMBUF */

/* -- Type definitions */

typedef struct utimbuf Utime;
typedef struct stat Stat;

/* -- Declarations */

static void rdslib(char *archive);
static void mkrdslib(char *archive, int e_rdslib, int f_rdslib, char *firstname);
static SIGTYPE sig_catcher(int);
static void set_utime(const char *file1, const char *file2);
static void db_rdslib(char *archive);

static const char usestr[] = "[-duxV][-D #] libfile.4ga [...]";
static const char rdsfile[] = RDS_FILE;
static const char wr_error[] = "error writing to file";
static int        listflag = 0;

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_rdslib_c[] = "@(#)$Id: rdslib.c,v 3.15 2010/02/28 17:18:45 jleffler Exp $";
#endif /* lint */

int main(int argc, char **argv)
{
    int             opt;
    int             i;
    char           *dot;

    err_setarg0(argv[0]);
    opterr = 0;

    while ((opt = GETOPT(argc, argv, "duxVD:")) != EOF)
    {
        switch (opt)
        {
        case 'u':
            listflag |= RDS_XREF | RDS_XDEF;
            break;
        case 'x':
            listflag |= RDS_XDEF;
            break;
        case 'd':
            db_setdebug(2);
            break;
        case 'D':
            db_setdebug(atoi(optarg));
            break;
        case 'V':
            err_version("RDSLIB", &"@(#)2010.02 " STR_SYSTEM[4]);
            break;
        default:
            err_usage(usestr);
            break;
        }
    }

    if (optind >= argc)
        err_usage(usestr);

    for (i = optind; i < argc; i++)
    {
        if ((dot = strrchr(argv[i], '.')) == NIL(char *) ||
            strcmp(dot, RDS_LIBEXT) != 0)
            err_error2("unrecognised extension for file", argv[i]);
        else
            rdslib(argv[i]);
    }

    return (0);
}

static void rdslib(char *archive)
{
    FILE           *fp;
    Archive         header;
    long            io_offset;
    int             e_rdslib;
    int             f_rdslib;
    char            firstname[PATH_MAX + 1];
    long            rdsfile_size;
    long            ar_offset;
    long            ar_size;

    db_print(1, "Processing archive %s\n", archive);
    (void) db_newindent();

    sym_zap();                  /* Clear existing symbol table (if any) */

    if ((fp = ar_open(archive)) == NIL(FILE *))
    {
        if (ar_errno == -1)
            err_error2("cannot open file", archive);
        else
            err_error2(archive, "is not an archive");
    }

    e_rdslib = FALSE;
    f_rdslib = FALSE;
    rdsfile_size = 0;
    firstname[0] = '\0';

    for (io_offset = ar_set(fp);
         (io_offset = ar_next(fp, io_offset, &header)) > 0;
         io_offset += AR_ROUND(header.ar_size))
    {
        if (strcmp(ar_member(&header), RDS_FILE) == 0)
        {
            db_print(1, "Skipping file %s\n", ar_member(&header));
            /**
            **  Studiously ignore __.RDSLIB
            **  In particular, do not include it's size or header in the
            **  offsets of the files in the archive.
            **  However, do note that __.RDSLIB is in archive, and whether
            **  it is the first file in the archive.
            */
            e_rdslib = TRUE;
            if (firstname[0] == '\0')
                f_rdslib = TRUE;
            rdsfile_size = AR_ROUND(header.ar_size) + AR_HEADERSIZE;
        }
        else
        {
            /* Trace handled in scanfile() */
            ar_size = header.ar_size;
            ar_offset = io_offset - rdsfile_size;
            scanfile(fp, archive, ar_member(&header), ar_size, ar_offset, NIL(FILE *));
            if (firstname[0] == '\0')
                (void) strcpy(firstname, ar_member(&header));
        }
    }

    (void) ar_close(fp);

    /* Library scanned -- now handle building "__.RDSLIB" */
    mkrdslib(archive, e_rdslib, f_rdslib, firstname);

    if (listflag != 0)
        db_rdslib(archive);

    (void) db_oldindent();
    db_print(1, "Finished archive %s\n", archive);
}

/*
**  Structure of __.RDSLIB file.
**
**  The __.RDSLIB file (formal name #define'd by RDS_FILE) has four
**  sections:
**  P-code:     0x01 + 2-byte P-code version (currently 0x0006)
**  Filename:   0x02 + 2-byte count + ( 1 * count) + 6 bytes data
**  Header:     0x20 + 4-bytes magic number
**  Strings:    0x21 + 4-byte count + ( 1 * count) + 0 bytes data
**  XDEFS:      0x22 + 4-byte count + (13 * count) + 0 bytes data
**
**  The magic number is #define'd by RDS_MAGIC
**
**  The Strings are null terminated and probably in sorted order.
**
**  The XDEFS data is ordered so that the names are in in ASCII order).
**  Each entry consists of:
**      4-bytes offset into string list
**      4-bytes offset into library archive
**      4-bytes length within library archive
**      1-byte  flag indicating RDS_FDEF or RDS_GDEF
**
**  The only sticky problem is keeping a track of the offsets in the
**  library archive, given that there may or may not be an existing
**  __.RDSLIB file, and if there is one, it may well be the wrong size.
**  This means that when the archive is being scanned, the first file in
**  the archive (other than __.RDSLIB) should be noted.  A flag needs to
**  be set to indicate whether __.RDSLIB exists, and another to indicate
**  if it is not the first file in the archive.  Additionally, when the
**  __.RDSLIB file is skipped, arrangements must be made to subtract the
**  size of the __.RDSLIB file (plus its archive header) from subsequent
**  offsets.  The RDSLINK process will then have to add the size of the
**  real __.RDSLIB file (and its header) onto the offsets specified in the
**  XDEFS section.
**
**  The final steps in creating the RDSLIB'd archive are:
**      1.  If existing __.RDSLIB file is not first file in archive, run:
**              ar d library __.RDSLIB
**          There is then no existing __.RDSLIB file in the archive.
**          This archive was in an incorrect format -- the RDSLIB/RDSLINK
**          system does not leave the archive in this state.
**      2.  If there is an existing __.RDSLIB file, run:
**              ar r library __.RDSLIB
**      3.  If there is no existing __.RDSLIB file, run:
**              ar rb file1 library __.RDSLIB
*/

static char    *flags(int flag)
{
    static char     f[4];

    if (RDS_BOTH(flag))
        f[0] = 'X';             /* Both variable and function */
    else if (RDS_TYPE(flag) == RDS_FUNC)
        f[0] = 'F';             /* Function */
    else
        f[0] = 'V';             /* Variable */
    if (RDS_REFN(flag))
        f[1] = 'R';
    else
        f[1] = '-';
    if (RDS_DEFN(flag))
        f[2] = 'D';
    else
        f[2] = '-';
    f[3] = '\0';

    return (f);
}

/* Print details of symbols found in archive */
static void     db_rdslib(char *archive)
{
    char           *name;
    int             flag;
    long            offset;
    long            size;
    char           *file;

    printf("Symbols defined in archive: %s\n", archive);
    printf("%10s  %10s  %-5s  %s\n", "Offset", "Size", "Flags", "Name");
    sym_set();
    while (sym_nxt(&name, &flag, &offset, &size, &file) != 0)
    {
        if ((flag & listflag) != 0)
            printf("0x%08lX  %10ld  %-5s  %s %s\n", offset, size, flags(flag),
                    name, file);
    }
}

/*
** Convert archive into RDSLIB archive
** -- archive:   Name of archive
** -- e_rdslib:  __.RDSLIB exists in archive
** -- f_rdslib:  __.RDSLIB is first file in archive
** -- firstname: Name of first file other than __.RDSLIB
*/
static void mkrdslib(char *archive, int e_rdslib, int f_rdslib, char *firstname)
{
    char           *name;
    int             flag;
    long            offset;
    long            size;
    char           *file;
    FILE           *fp;
    long            n_xdefs = 0;
    long            s_offset = 0;
    long            s_length = 0;
    unsigned int    u;
    char            opcode;
    char            l_array[IX_SINT4_SIZE];
    char            s_array[IX_SINT2_SIZE];
    char            command[PATH_MAX];

    /* Calculate number of XDEFS and total string length */
    sym_set();
    while (sym_nxt(&name, &flag, &offset, &size, &file) != 0)
    {
        if (RDS_DEFN(flag))
        {
            n_xdefs++;
            s_length += strlen(name) + 1;
        }
    }

    if (n_xdefs == 0)
    {
        /* No p-code in the archive file */
        /* Remove __.RDSLIB if it exists? */
        err_remark("No p-code definitions in archive %s\n", archive);
        return;
    }

    dfl_signals();              /* Record default signals */
    set_signals(sig_catcher);   /* Cleanup and exit */
    if ((fp = fopen(rdsfile, "w")) == NIL(FILE *))
        err_error2("failed to create file", rdsfile);

    /* Write __.RDSLIB Header */
    /* Write P-Code version record OP_0x01 */
    opcode = OP_0x01;
    if (fwrite(&opcode, sizeof(opcode), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    stint(rds_pcode, s_array);
    if (fwrite(s_array, sizeof(s_array), 1, fp) != 1)
        err_error2(wr_error, rdsfile);

    /* Write file name record OP_0x02 */
    /* Faithfully mimic buglet in FGLPC which inserts extra null after name */
    opcode = OP_0x02;
    if (fwrite(&opcode, sizeof(opcode), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    stint(sizeof(rdsfile) + 1, s_array);
    if (fwrite(s_array, sizeof(s_array), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    if (fwrite(rdsfile, sizeof(rdsfile), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    opcode = '\0';
    if (fwrite(&opcode, sizeof(opcode), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    stlong((long) time(NIL(time_t *)), l_array);
    if (fwrite(l_array, sizeof(l_array), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    stint(0, s_array);
    if (fwrite(s_array, sizeof(s_array), 1, fp) != 1)
        err_error2(wr_error, rdsfile);

    /* Write RDSLIB Magic number record OP_0x20 */
    opcode = OP_0x20;
    if (fwrite(&opcode, sizeof(opcode), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    stlong(RDS_MAGIC, l_array);
    if (fwrite(l_array, sizeof(l_array), 1, fp) != 1)
        err_error2(wr_error, rdsfile);

    /* Write __.RDSLIB String List */
    opcode = OP_0x21;
    if (fwrite(&opcode, sizeof(opcode), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    stlong(s_length, l_array);
    if (fwrite(l_array, sizeof(l_array), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    sym_set();
    while (sym_nxt(&name, &flag, &offset, &size, &file) != 0)
    {
        if (RDS_DEFN(flag))
        {
            u = strlen(name) + 1;
            if (fwrite(name, u, 1, fp) != 1)
                err_error2(wr_error, rdsfile);
        }
    }

    /* Write __.RDSLIB XDEF List */
    opcode = OP_0x22;
    if (fwrite(&opcode, sizeof(opcode), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    stlong(n_xdefs, l_array);
    if (fwrite(l_array, sizeof(l_array), 1, fp) != 1)
        err_error2(wr_error, rdsfile);
    sym_set();
    while (sym_nxt(&name, &flag, &offset, &size, &file) != 0)
    {
        if (RDS_DEFN(flag))
        {
            stlong(s_offset, l_array);
            if (fwrite(l_array, sizeof(l_array), 1, fp) != 1)
                err_error2(wr_error, rdsfile);
            stlong((long) (offset - AR_HEADERSIZE), l_array);
            if (fwrite(l_array, sizeof(l_array), 1, fp) != 1)
                err_error2(wr_error, rdsfile);
            stlong(size, l_array);
            if (fwrite(l_array, sizeof(l_array), 1, fp) != 1)
                err_error2(wr_error, rdsfile);
            opcode = (char) flag;
            if (fwrite(&opcode, sizeof(opcode), 1, fp) != 1)
                err_error2(wr_error, rdsfile);
            s_offset += strlen(name) + 1;
        }
    }

    if (fclose(fp) != 0)
        err_error2(wr_error, rdsfile);

    /* Insert __.RDSLIB into library */
    set_signals(SIG_IGN);       /* Ignore signals while running AR */
    if (e_rdslib && !f_rdslib)
    {
        /* Delete __.RDSLIB if not first file in library */
        sprintf(command, "%s d %s %s", AR_CMD, archive, rdsfile);
        if (system(command) != 0)
            err_report(ERR_ERR, ERR_STAT,
                       "failed to delete file %s in %s\n", rdsfile, archive);
        e_rdslib = FALSE;
    }
    if (e_rdslib)
    {
        /* Update existing __.RDSLIB */
        sprintf(command, "%s r %s %s", AR_CMD, archive, rdsfile);
        if (system(command) != 0)
            err_report(ERR_ERR, ERR_STAT,
                       "failed to update file %s in %s\n", rdsfile, archive);
    }
    else
    {
        /* Insert new __.RDSLIB at front of archive */
        sprintf(command, "%s rb %s %s %s", AR_CMD, firstname, archive,
                rdsfile);
        if (system(command) != 0)
            err_report(ERR_ERR, ERR_STAT,
                       "failed to insert file %s in %s\n", rdsfile, archive);
    }
    set_utime(archive, rdsfile);
    (void) unlink(rdsfile);
    set_signals(SIG_DFL);       /* Restore default signal handling */
}

/*
**  Signal handler
*/
static SIGTYPE sig_catcher(int i)
{
    TRACE((1, "Caught signal %d\n", i));
    (void) unlink(rdsfile);
    exit(1);
    /* NOTREACHED */
}

/*
**  Set modification time of file1 to modification time of file2
*/
static void     set_utime(const char *file1, const char *file2)
{
    Stat            s1;
    Stat            s2;
    Utime           ut;

    if (stat(file1, &s1) < 0)
        err_error2("failed to stat file", file1);

    if (stat(file2, &s2) < 0)
        err_error2("failed to stat file", file2);

    ut.actime = s1.st_atime;
    ut.modtime = s2.st_mtime;

    /*
    ** utime() will fail if not owner or superuser; however, we did
    ** our best and RDSLINK may be able to accommodate the problem.
    */
    (void) utime(file1, &ut);
}

/*
** Process __.RDSLIB XDEFS section
** -- n:    Number of XDEFS in this block
** -- b:    XDEF data
** -- save: XDEF string list
** -- fp:   Input file (used in RDSLINK)
** Erroneous operation for RDSLIB.
*/
/*ARGSUSED*/
void            block_0x22(int n, char *b, char *save, const char *archive, FILE *fp)
{
    err_abort("Internal error");
}
