/*
@(#)File:           $RCSfile: rdsblock.c,v $
@(#)Version:        $Revision: 3.16 $
@(#)Last changed:   $Date: 2010/08/31 18:17:54 $
@(#)Purpose:        Block definitions in I4GL-RDS `.4go' files
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-92,1997,1999,2003,2006-07,2010
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/*TABSTOP=4*/
/*LINTLIBRARY*/

/* -- Include Files */

#include <stdio.h>
#include <string.h>
#include <time.h>
#include "config.h"
#include "rdsscan.h"
#include "rdslib.h"
#include "emalloc.h"
#include "debug.h"
#include "bitmap.h"
#include "stderr.h"
#include "jlss.h"
#include "imageprt.h"

/* -- Macro definitions */

#define MIN(x,y)    (((x)<(y))?(x):(y))
#define DIM(x)      (sizeof(x)/sizeof(*(x)))

/* -- Declarations */

int show_pcode_version = 0;
int show_resolution = 0;
int show_all_blocks = 0;

int rds_pcode = 0;              /* Pcode version first found */
static int  cur_pcode = 0;      /* Pcode version of last file header */

/*
** Actual structure of Block 0x9C is:
** 2 byte multiplier: A.
** 2 byte multiplier: B.
** 2 * A * B bytes data.
*/

static FILE *tfp;           /* Output file for RDSLINK */
static char  wr_error[] = "error writing to temporary file";
static char  eof_error[] = "premature EOF on file";
static long  ar_offset;
static long  ar_size;

static int  do_special (FILE *fp, const char *name, const Block *bp);
static int  block_0x01(char *b, const char *name);
static void block_0x02(int n, char *b, const char *name);
static void block_0x03(int n, char *b, char *save, char *verbose_file);
static void block_0x06(char *b);
static void block_0x19(int n, char *b);
static void block_0x1A(int n, char *b, char *save, char *verbose_file);
static void block_0x20(char *b, const char *name);
static int  proc_block(int c, int n, char *b, char *save, const char *archive,
                       const char *name, FILE *fp, char *verbose_file);

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_rdsblock_c[] = "@(#)$Id: rdsblock.c,v 3.16 2010/08/31 18:17:54 jleffler Exp $";
#endif /* lint */

/* Return basename of file specified by path */
/* Assumes no extreme cases (such as "/", "", etc) */
const char *rds_basename(const char *path)
{
    const char *base = strrchr(path, '/');

    if (base == 0)
        base = path;
    else
        base++;

    return(base);
}

static void stop2(const char *s1, const char *s2)
{
    err_report(ERR_ABT, ERR_STAT, "%s %s\n", (s1), (s2));
}

/*
**  Read the count data and return the count value.
*/
static long readcount(FILE *fp, const char *name, int i)
{
    char   b[4];
    int    c;
    char  *s = b;
    char  *e = b + i;

    while (s < e)
    {
        if ((c = getc(fp)) == EOF)
            stop2(eof_error, name);
        *s++ = (char)c;
    }

    if (tfp != NIL(FILE *))
    {
        if (fwrite(b, (unsigned) i, 1, tfp) != 1)
            err_error1(wr_error);
    }

    if (i == 2)
        return (ldint(b));
    else if (i == 4)
        return (ldlong(b));
    else
        err_error1("unknown length (not 2 nor 4) in readcount");
    /* NOTREACHED */
    return 0;
}

/*
**  Allocate space for block and copy block into space.
*/
static char *save_block(FILE *fp, const char *name, unsigned t)
{
    char           *b;

    b = NOSTRICT(char *, MALLOC(t));
    if (fread(b, sizeof(char), t, fp) != t)
        stop2(eof_error, name);

    if (tfp != NIL(FILE *))
    {
        if (fwrite(b, t, 1, tfp) != 1)
            err_error1(wr_error);
    }

    return (b);
}

/*
**  Skip over block of data
*/
static void skip_block(FILE *fp, const char *name, unsigned t)
{
    char            buffer[BUFSIZ];
    unsigned        n;

    while (t != 0)
    {
        n = MIN(t, sizeof(buffer));
        if (fread(buffer, n, 1, fp) != 1)
            stop2(eof_error, name);
        if (tfp != NIL(FILE *))
        {
            if (fwrite(buffer, n, 1, tfp) != 1)
                err_error1(wr_error);
        }
        t -= n;
    }
}

/*
**  Read up to 64 characters from the named file and dump them
**  on stderr, then terminate.
*/
static void     dump_block(FILE *fp, int code, const char *name, long offset)
{
    char            buffer[64];
    long            i;

    if (show_all_blocks)
        putchar('\n');
    err_remark("unknown opcode 0x%02X in file %s\n", code, name);
    buffer[0] = (char)code;
    i = fread(&buffer[1], sizeof(char), sizeof(buffer) - 1, fp);
    image_print(stderr, offset, buffer, i + 1);
    err_error1("terminating");
}

/*
** Scan file for interesting opcodes.
** -- fp:     Input file to scan
** -- name:   Name of file to scan
** -- length: Length of file to scan
** -- offset: Offset of file (if in archive)
** -- ofp:    Output file -- maybe null
*/
void scanfile(FILE *fp, const char *archive, const char *name, long length, long offset, FILE *ofp)
{
    int             c = 0;
    int             n;
    unsigned        t;
    long            io_offset;
    char           *b = 0;
    char           *save;
    char           *verbose_file = 0;
    const Block    *block;

    ar_offset = offset;
    ar_size = length;
    /* * Do not copy RDS_FILE to output -- it gets FGLGO and FGLDB upset */
    if (strcmp(name, RDS_FILE) == 0)
        tfp = NIL(FILE *);
    else
        tfp = ofp;

    if (show_all_blocks)
        printf("Scanning: %s (length %ld)\n", name, length);
    else
        db_print(1, "Scanning: %s (length %ld)\n", name, length);
    (void) db_newindent();

    if (show_pcode_version || show_resolution)
    {
        char logical_file[200];

        if (archive)
            sprintf(logical_file, "%s(%s)", rds_basename(archive), name);
        else
            sprintf(logical_file, "%s", name);

        if (show_pcode_version)
            printf("%s:\n", logical_file);

        if (show_resolution)
        {
            /* Need to preserve this name for tracing resolution */
            verbose_file = NOSTRICT(char *, MALLOC(strlen(logical_file)));
            strcpy(verbose_file, logical_file);
        }
    }

    io_offset = 0;
    save = NIL(char *);
    while (io_offset < length && (c = getc(fp)) != EOF)
    {
        if (show_all_blocks)
            printf("Block 0x%02X (offset 0x%04lX)", c, (unsigned long)io_offset);
        TRACE((7, "Got block 0x%02X\n", c));
        if (io_offset == 0 && c != OP_0x01)
        {
            /* * It isn't a P-code file, so ignore it. */
            if (show_all_blocks)
                printf(" -- %s is not a P-code file (ignored)!\n", name);
            TRACE((1, "%s is not a P-code file!\n", name));
            break;
        }
        /* Copy data to output for rdslink */
        if (tfp != NIL(FILE *))
        {
            if (fputc(c, tfp) != c)
                err_error1(wr_error);
        }

        /* Validate the block number */
        if ((block = rds_block(c)) == 0)
            dump_block(fp, c, name, io_offset);

        io_offset++;
        if (block->b_flag & B_COUNT)
        {
            n = readcount(fp, name, 2);
            io_offset += 2;
        }
        else if (block->b_flag & B_COUNT4)
        {
            n = readcount(fp, name, 4);
            io_offset += 4;
        }
        else
            n = 0;
        t = n * block->b_multiplier + block->b_constant;
        if (show_all_blocks)
            printf("; size %4d (0x%04X); flags 0x%02X\n", t, t, block->b_flag);
        TRACE((7, "block size = %d\n", t));
        if (block->b_flag & (B_SAVE | B_PROCESS))
            b = save_block(fp, name, t);
        else if (block->b_flag & B_SPECIAL)
            t = do_special(fp, name, block);
        else
        {
            TRACE((4, "Skipping block 0x%02X (size %ld)\n", c, t));
            skip_block(fp, name, t);
        }
        io_offset += t;
        if (block->b_flag & B_SAVE)
        {
            if (save != NIL(char *))
                FREE(save);
            save = b;
            TRACE((4, "Saving block 0x%02X (size %ld)\n", c, t));
        }
        else if (block->b_flag & B_PROCESS)
        {
            int rc;
            TRACE((4, "Processing block 0x%02X (size %ld)\n", c, t));
            (void) db_newindent();
            rc = proc_block(c, n, b, save, archive, name, fp, verbose_file);
            (void) db_oldindent();
            FREE(b);
            if (rc != 0)
                break;
        }
    }
    if (c == EOF)
        stop2(eof_error, name);

    if (save != NIL(char *))
        FREE(save);
    (void) db_oldindent();
    db_print(1, "Finished: %s\n", name);
}

/*
** Read a special block.  The only special block at the moment is 0x9C under
** P-code version 8 and upwards.
*/
static int do_special(FILE *fp, const char *name, const Block *bp)
{
    int             n1;
    int             n2;
    unsigned        t = 0;

    switch (bp->b_id)
    {
    case 0x9C:
        n1 = readcount(fp, name, 2);
        n2 = readcount(fp, name, 2);
        t = 2 * n1 * n2 + 4;
        TRACE((4, "Skipping block 0x%02X (size %ld)\n", bp->b_id, t));
        skip_block(fp, name, t - 4);
        break;
    default:
        err_error1("internal error -- unexpected block ID in do_special()");
        break;
    }
    return(t);
}

/*
**  Is variable an interesting global?
*/
static int      is_interesting(char *s)
{
    /* Interesting global variables. NB: the p-code file     */
    /* says that status, int_flag, quit_flag and sqlca are   */
    /* defined in every file.  This is patent balderdash;    */
    /* they are not defined in any file accessible to FGLPC, */
    /* but they are defined internally to the interpreters   */
    /* FGLGO and FGLDB.  Oh well, even here, Informix employ */
    /* people to mess up an otherwise clean implementation.  */
    return (strcmp(s, "status") != 0 && strcmp(s, "int_flag") != 0 &&
            strcmp(s, "quit_flag") != 0 && strcmp(s, "sqlca") != 0);
}

/*
** Control code for processing a block marked B_PROCESS
** -- c:    Block code
** -- n:    Number of items in block
** -- b:    Block data
** -- save: Saved data (if any)
** -- name: Input file name
** -- fp:   Input file -- for RDSLINK only
*/
static int proc_block(int c, int n, char *b, char *save, const char *archive,
                      const char *name, FILE *fp, char *verbose_file)
{
    int rc = 0;
    switch (c)
    {
    case OP_0x01:
        /* P-code version */
        rc = block_0x01(b, name);
        break;
    case OP_0x02:
        /* File header */
        block_0x02(n, b, name);
        break;
    case OP_0x03:
        /* Global variables -- definitions */
        block_0x03(n, b, save, verbose_file);
        break;
    case OP_0x06:
        /* Function -- definition */
        block_0x06(b);
        break;
    case OP_0x19:
        /* Global variables -- references */
        block_0x19(n, b);
        break;
    case OP_0x1A:
        /* Function -- references */
        block_0x1A(n, b, save, verbose_file);
        break;
    case OP_0x20:
        /* RDSLIB magic number */
        block_0x20(b, name);
        break;
    case OP_0x22:
        /* RDSLIB XDEFS block */
        block_0x22(n, b, save, archive, fp);
        break;
    default:
        err_abort("invalid block code in proc_block");
        break;
    }
    return(rc);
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
    if (rds_pcode == 0)
        rds_pcode = cur_pcode;
    else if (rds_pcode != cur_pcode)
        err_remark("%s -- %d previously, now %d in file %s\n",
                "Warning: mixed P-code versions", rds_pcode, cur_pcode, name);
    set_version_dependent_sizes(cur_pcode);
    bm_reset();
    return(0);
}

/*
**  File header.
*/
static void     block_0x02(int n, char *b, const char *name)
{
    long            i;

    i = ldlong(&b[n]);
    db_print(4, "File header: %-14s %s", b, ctime(&i));

    if (show_pcode_version)
        printf("\t%s %d\n", b, cur_pcode);

}

/*
**  Global variables -- definitions
*/
static void     block_0x03(int n, char *b, char *save, char *verbose_file)
{
    int             i;
    int             offset;
    int             size;
    char            flag;
    char           *s;

    /* NB: although the p-code file says                     */
    /* that status, int_flag, quit_flag and sqlca are        */
    /* defined in every file.  This is patent balderdash;    */
    /* they are not defined in any file accessible to FGLPC, */
    /* but they are defined internally to the interpreters   */
    /* FGLGO and FGLDB.  Oh well, even here, Informix employ */
    /* people to mess up an otherwise clean implementation.  */

    s = b;
    for (i = 0; i < n; i += size)
    {
        if (cur_pcode >= RDS_PCODE732)
        {
            offset = ldlong(&s[0]);
            size = ldint(&s[18]);
            flag = s[10];
        }
        else if (cur_pcode >= RDS_PCODE720 || cur_pcode == RDS_PCODE12)
        {
            offset = ldlong(&s[0]);
            size = ldint(&s[16]);
            flag = s[8];
        }
        else
        {
            offset = ldint(&s[0]);
            size = ldint(&s[14]);
            flag = s[6];
        }
        if ((flag & 0x20) == 0)
        {
            if (is_interesting(&save[offset]))
            {
                /* It's an interesting global definition */
                db_print(2, "GDEF %5d: %s\n", offset, &save[offset]);
                sym_put(&save[offset], RDS_GDEF, ar_offset, ar_size, NIL(char *));
            }
            else
                db_print(2, "IGNORE %5d: %s\n", offset, &save[offset]);
        }
        else
            TRACE((3, "GDEF %5d: %s -- module variable\n", offset, &save[offset]));
        s += rds_block(OP_0x03)->b_multiplier * size;
    }

    /* Now deal with global references */
    bm_restart();
    while ((offset = bm_nxtbit()) >= 0)
    {
        if (is_interesting(&save[offset]))
        {
            /* It's an interesting global reference */
            db_print(3, "GREF %5d: %s\n", offset, &save[offset]);
            sym_put(&save[offset], RDS_GREF, 0L, 0L, verbose_file);
        }
        else
            db_print(2, "IGNORE %5d: %s\n", offset, &save[offset]);
    }
}

/*
**  Function definition block
*/
static void     block_0x06(char *b)
{
    db_print(2, "XDEF %5s: %s\n", "", b);
    sym_put(b, RDS_FDEF, ar_offset, ar_size, NIL(char *));
}

/*
** Global variable references -- unnamed as yet
** -- n: Number of GREFS
** -- b: GREF data
*/
static void     block_0x19(int n, char *b)
{
    long            offset;
    int             i;
    char           *s;

    s = b;
    for (i = 0; i < n; i++)
    {
        offset = ldint(s);
        if (offset < 0x8000)
            bm_setbit((int) offset);
        s += rds_block(OP_0x19)->b_multiplier;
    }
}

/*
** Record names of functions called in symbol table
** -- n:    Number of external references
** -- b:    XREF data
** -- save: XREF string list
*/
static void     block_0x1A(int n, char *b, char *save, char *verbose_file)
{
    int             i;
    int             offset;
    int             type;
    char           *s;

    s = b;
    for (i = 0; i < n; i++)
    {
        offset = ldint(&s[0]);
        type = ldint(&s[2]);
        switch (type)
        {
        case 0x4010:
            db_print(3, "XREF %5d: report %s\n", offset, &save[offset]);
            sym_put(&save[offset], RDS_FREF, 0L, 0L, verbose_file);
            break;
        case 0x4003:
            db_print(3, "XREF %5d: function %s\n", offset, &save[offset]);
            sym_put(&save[offset], RDS_FREF, 0L, 0L, verbose_file);
            break;
        default:
            TRACE((4, "XREF %5d: %s (0x%04X)\n", offset, &save[offset], type));
        }
        s += rds_block(OP_0x1A)->b_multiplier;
    }
}

/*
** Verify __.RDSLIB Magic Number
** -- b:    Magic number data
** -- name: File name
*/
static void     block_0x20(char *b, const char *name)
{
    if (ldlong(b) != RDS_MAGIC)
    {
        err_report(ERR_ERR, ERR_STAT,
                   "Invalid %s magic number 0x%02X%02X in file %s\n",
                   RDS_FILE, b[0], b[1], name);
    }
}
