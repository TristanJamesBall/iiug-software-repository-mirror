/*
@(#)File:           $RCSfile: rdssplit.c,v $
@(#)Version:        $Revision: 3.3 $
@(#)Last changed:   $Date: 2010/09/05 01:41:56 $
@(#)Purpose:        Split a `.4gi` into separate `.4go' files
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 2010
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/

/* -- Include Files */

#define MAIN_PROGRAM
#define USE_JLSS_GETOPT

#include "config.h"

#include <time.h>
#include <assert.h>
#include <limits.h>
#include <stdio.h>
#include <string.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <ar.h>
#include <unistd.h>

#include "archive.h"
#include "debug.h"
#include "emalloc.h"
#include "rdslib.h"
#include "rdsscan.h"
#include "stderr.h"
#include "getopt.h"
#include "filter.h"
#include "jlss.h"   /* mkpath() */
#include "imageprt.h"
#include "bitmap.h"

/* -- Type Definitions */

typedef struct stat Stat;

/* -- Declarations */

static const char usestr[] = "[-hV][-D #] [-d directory] [-p prefix] file [...]";
static const char hlpstr[] =
    "  -D #          Set debug level to number\n"
    "  -V            Print version information and exit\n"
    "  -d directory  Extract files into named directory\n"
    "  -h            Print this help message and exit\n"
    "  -p prefix     Add prefix to extracted file names\n"
    ;

static int  rdssplit(FILE *fp, const char *name);
static void splitfile(FILE *fp, const char *name, size_t size);

static const char wr_error[] = "error writing to temporary file";
static const char eof_error[] = "premature EOF on file";

static char *directory = ".";
static char *prefix    = "";
static int   dirlen    = 0;
static int   pfxlen    = 0;

static int ver_pcode = 0;      /* Pcode version first found */
static int cur_pcode = 0;      /* Pcode version of last file header */

static int  block_0x01(char *b, const char *name);

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_rdssplit_c[] = "@(#)$Id: rdssplit.c,v 3.3 2010/09/05 01:41:56 jleffler Exp $";
#endif /* lint */

int main(int argc, char **argv)
{
    int             opt;

    err_setarg0(argv[0]);
    opterr = 0;

    while ((opt = GETOPT(argc, argv, "hd:D:p:V")) != EOF)
    {
        switch (opt)
        {
        case 'd':
            directory = optarg;
            break;
        case 'D':
            db_setdebug(atoi(optarg));
            break;
        case 'h':
            err_help(usestr, hlpstr);
            break;
        case 'p':
            prefix = optarg;
            break;
        case 'V':
            err_version("RDSSPLIT", &"@(#)2010.02 " STR_SYSTEM[4]);
            break;
        default:
            err_usage(usestr);
            break;
        }
    }

    if (optind >= argc)
        err_usage(usestr);

    if (mkpath(directory, 0755) != 0)
        err_syserr("Failed to create directory %s\n", directory);

    dirlen = strlen(directory);
    pfxlen = strlen(prefix);

    filter_stdout(argc, argv, optind, rdssplit);
    return (0);
}

/*
**  Process each file in turn
*/
static int rdssplit(FILE *fp, const char *name)
{
    Stat            s;
    char           *dot;

    db_print(1, "Scanning: %s\n", name);
    if ((dot = strrchr(name, '.')) != NIL(char *) &&strcmp(dot, RDS_LIBEXT) == 0)
        err_error("Use rdslib to extract files from a library such as %s\n", name);
    else if (fstat(fileno(fp), &s) != 0)
        err_error("failed to stat file %s\n", name);
    splitfile(fp, name, s.st_size);
    db_print(1, "Finished: %s\n", name);
    return(0);
}

/*
** Read the specified number of bytes
*/
static void read_bytes(FILE *fp, const char *name, char *buffer, size_t nbytes)
{
    int    c;
    char  *s = buffer;
    char  *e = buffer + nbytes;

    while (s < e)
    {
        if ((c = getc(fp)) == EOF)
            err_error("%s %s\n", eof_error, name);
        *s++ = (char)c;
    }
}

/*
**  Read the count data and return the count value.
*/
static long readcount(FILE *ifp, const char *name, int i, FILE *ofp)
{
    char   b[4];

    assert(i == 2 || i == 4);
    read_bytes(ifp, name, b, i);

    if (ofp != NIL(FILE *))
    {
        if (fwrite(b, (size_t) i, 1, ofp) != 1)
            err_error1(wr_error);
    }

    if (i == 2)
        return(ldint(b));
    else
        return(ldlong(b));
}

static int block_size(FILE *ifp, const char *name, const Block *block, long *io_offset, FILE *ofp)
{
    int n;
    int size;

    if (block->b_flag & B_COUNT)
    {
        n = readcount(ifp, name, 2, ofp);
        *io_offset += 2;
    }
    else if (block->b_flag & B_COUNT4)
    {
        n = readcount(ifp, name, 4, ofp);
        *io_offset += 4;
    }
    else if (block->b_flag & B_SPECIAL)
    {
        int n1 = readcount(ifp, name, 2, ofp);
        int n2 = readcount(ifp, name, 2, ofp);
        n = n1 * n2;
        *io_offset += 4;
    }
    else
        n = 0;
    size = n * block->b_multiplier + block->b_constant;
    return(size);
}

/*
**  Allocate space for block and copy block into space.
*/
static void copy_block(FILE *ifp, const char *name, unsigned blksiz, FILE *ofp)
{
    char data[32768];

    assert(blksiz < sizeof(data));
    if (fread(data, sizeof(char), blksiz, ifp) != blksiz)
        err_error("%s %s\n", eof_error, name);

    if (fwrite(data, blksiz, 1, ofp) != 1)
        err_error1(wr_error);
}

/*
**  Read up to 64 characters from the named file and dump them
**  on stderr, then terminate.
*/
static void dump_block_and_exit(FILE *fp, int code, const char *name, long offset)
{
    char            buffer[64];
    long            i;

    err_remark("unknown opcode 0x%02X in file %s\n", code, name);
    buffer[0] = (char)code;
    i = fread(&buffer[1], sizeof(char), sizeof(buffer) - 1, fp);
    image_print(stderr, offset, buffer, i + 1);
    err_error("terminating\n");
}

/* Close output file */
static void efclose(FILE **fp, char **fname)
{
    if (*fp != 0)
    {
        if (fclose(*fp))
            err_syserr("closing output file %s\n", *fname);
        *fp = 0;
    }
    if (*fname != 0)
    {
        free(*fname);
        *fname = 0;
    }
}

/*
** Scan file for interesting opcodes.
** -- fp:     Input file to scan
** -- name:   Name of file to scan
** -- length: Length of file to scan
*/
static void splitfile(FILE *ifp, const char *name, size_t length)
{
    int             c = 0;
    unsigned        blksiz;
    long            io_offset;
    const Block    *block;
    char           *ofile = 0;
    char            pc_data[2];
    FILE           *ofp = 0;

    io_offset = 0;
    while (io_offset < length && (c = getc(ifp)) != EOF)
    {
        TRACE((7, "Got block 0x%02X\n", c));
        if (io_offset == 0 && c != OP_0x01)
        {
            /* It isn't a P-code file, so ignore it. */
            err_remark("%s is not a p-code file\n", name);
            return;
        }
        /* Copy data to output */
        if (c != OP_0x01 && ofp != NIL(FILE *))
        {
            if (fputc(c, ofp) != c)
                err_error1(wr_error);
        }

        /* Validate the block number */
        if ((block = rds_block(c)) == 0)
            dump_block_and_exit(ifp, c, name, io_offset);

        io_offset++;
        blksiz = block_size(ifp, name, block, &io_offset, ofp);

        TRACE((7, "Block 0x%02X size %4d (0x%04X) flags 0x%02X\n", c, blksiz, blksiz, block->b_flag));
        if (c == OP_0x01)
        {
            assert(blksiz == 2);
            /* Close previous output file */
            efclose(&ofp, &ofile);
            /* Read two bytes (blksiz) */
            read_bytes(ifp, name, pc_data, sizeof(pc_data));
            /* Validate pcode version etc */
            block_0x01(pc_data, name);
        }
        else if (c == OP_0x02)
        {
            /* Read file name (blksiz bytes) */
            /* NB: two nulls at end (plus 4 byte date - not counted) */
            /* Suffix is .4gl - need to map to .4go */
            char *raw_blk = MALLOC(blksiz);
            char  blk_len[2];
            char  opcode1[1] = { OP_0x01 };
            char  opcode2[1] = { OP_0x02 };
            char *last_ell;
            assert(blksiz > 0);
            read_bytes(ifp, name, raw_blk, blksiz);
            ofile = MALLOC(blksiz + dirlen + pfxlen + 2);
            sprintf(ofile, "%s/%s%s", directory, prefix, raw_blk);
            if ((last_ell = strrchr(ofile + dirlen + pfxlen + 1, 'l')) != 0)
                *last_ell = 'o';
            /* Open "$directory/$prefix$name" */
            ofp = efopen(ofile, "wb");
            /* Write p-code and filename information */
            stint(blksiz - block->b_constant, blk_len);
            if (fwrite(opcode1, sizeof(opcode1), 1, ofp) != 1 ||
                fwrite(pc_data, sizeof(pc_data), 1, ofp) != 1 ||
                fwrite(opcode2, sizeof(opcode2), 1, ofp) != 1 ||
                fwrite(blk_len, sizeof(blk_len), 1, ofp) != 1 ||
                fwrite(raw_blk, blksiz,          1, ofp) != 1)
                err_syserr("error writing to %s\n", ofile);
            FREE(raw_blk);
        }
        else
            copy_block(ifp, name, blksiz, ofp);
        io_offset += blksiz;
    }

    /* Close output file */
    efclose(&ofp, &ofile);

    if (c == EOF)
        err_error("%s %s\n", eof_error, name);
}

/*
**  RDS P-code version.
**  This code handles many P-code Versions
** -- b:    P-code version data
** -- name: File name
*/
static int block_0x01(char *b, const char *name)
{
    cur_pcode = ldint(b);

    if (!valid_pcode_version(cur_pcode))
    {
        err_remark("Unknown P-code version 0x%02X%02X (%d) in file %s\n",
                (unsigned char)b[0], (unsigned char)b[1], cur_pcode, name);
        return(-1);
    }
    if (ver_pcode == 0)
        ver_pcode = cur_pcode;
    else if (ver_pcode != cur_pcode)
        err_remark("%s -- %d previously, now %d in file %s\n",
                "Warning: mixed P-code versions", ver_pcode, cur_pcode, name);
    set_version_dependent_sizes(cur_pcode);
    return(0);
}

