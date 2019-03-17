/*
@(#)File:            $RCSfile: rdslib.h,v $
@(#)Version:         $Revision: 3.15 $
@(#)Last changed:    $Date: 2010/02/28 17:19:51 $
@(#)Purpose:         Definitions for RDSLIB and RDSLINK
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1990-92,1997,1999,2002-03
@(#)Product:         RDSLIB Version 2010.02 (2010-09-04)
*/

#ifndef RDSLIB_H
#define RDSLIB_H

#include "stldint.h"

/* -- Constant Definitions */

#define RDS_GLOB    0x01    /* Variable   */
#define RDS_FUNC    0x02    /* Function   */
#define RDS_XDEF    0x04    /* Definition */
#define RDS_XREF    0x08    /* Reference  */

#define RDS_GREF    (RDS_GLOB|RDS_XREF) /* Global   reference */
#define RDS_GDEF    (RDS_GLOB|RDS_XDEF) /* Global   definition */
#define RDS_FREF    (RDS_FUNC|RDS_XREF) /* Function reference */
#define RDS_FDEF    (RDS_FUNC|RDS_XDEF) /* Function definition */

#ifndef AR_CMD
#define AR_CMD      "/bin/ar"
#endif /* AR_CMD */

#define RDS_LIBEXT      ".4ga"
#define RDS_MAGIC       0x2449B122
#define RDS_FILE        "__.RDSLIB"
#define RDS_DEFOUTFILE  "rdslink.4gi"
#define RDS_TIMEGAP     10      /* Between mod time of archive and __.RDSLIB */

/*
** P-code Versions:
**   6 -- RDS 1.10.03x
**   7 -- RDS 4.00
**   8 -- RDS 4.10 .. 4.12
**   8 -- RDS 4.13 (not compatible with earlier versions - bug)
**   9 -- NewEra (dammit)
**  10 -- RDS 6.00 .. 6.01
** 414 -- RDS 4.14 .. 4.20
** 602 -- RDS 6.02 .. 7.20.UD5 or so; also used later, but not compatible with earlier versions - bug)
** The following versions have the long (4-byte) string table sizes.
** 720 -- RDS 7.20.UEx
**  12 -- RDS 7.30.UC1A2 (probably never released to general public)
** 730 -- RDS 7.30.UC1 .. 7.31
** 732 -- RDS 7.32.uC1 (dynamic arrays)
*/

#define RDS_PCODE6      6
#define RDS_PCODE7      7
#define RDS_PCODE8      8
#define RDS_PCODE10     10
#define RDS_PCODE414    414
#define RDS_PCODE602    602
#define RDS_PCODE12     12  /* 7.30.UC1A2 */
#define RDS_PCODE720    720 /* 7.20.UE1 */
#define RDS_PCODE730    730 /* 7.30.UC1..7.31.UCx */
#define RDS_PCODE732    732 /* 7.30.UC1..7.31.UCx */

#define RDS_LIB         "RDSLIB"
#define RDS_LINK        "RDSLINK"

#define TRUE        1
#define FALSE       0

#define OP_0x01         0x01        /* RDS P-code version    block */
#define OP_0x02         0x02        /* Filename              block */
#define OP_0x03         0x03        /* Globals  definition   block */
#define OP_0x05         0x05        /* Globals string table  block */
#define OP_0x06         0x06        /* Function definition   block */
#define OP_0x09         0x09        /* Function string table block */
#define OP_0x19         0x19        /* Globals  references   block */
#define OP_0x1A         0x1A        /* Function references   block */
#define OP_0x20         0x20        /* __.RDSLIB Header      block */
#define OP_0x21         0x21        /* __.RDSLIB Strings     block */
#define OP_0x22         0x22        /* __.RDSLIB XDEFS       block */
#define OP_0x22_NAME    0           /* Offset to Name in   OP_0x22 */
#define OP_0x22_SEEK    4           /* Offset to Seek in   OP_0x22 */
#define OP_0x22_SIZE    8           /* Offset to Size in   OP_0x22 */
#define OP_0x22_TYPE    12          /* Offset to Type in   OP_0x22 */

#define global                      /* Defined here, accessible elsewhere */

/* -- Macro Definitions */

#define NIL(x)      ((x)0)

#define RDS_BOTH(x) (((x) & (RDS_GLOB|RDS_FUNC)) == (RDS_GLOB|RDS_FUNC))
#define RDS_TYPE(x) ((x) & (RDS_GLOB|RDS_FUNC))
#define RDS_DEFN(x) ((x) & (RDS_XDEF))
#define RDS_REFN(x) ((x) & (RDS_XREF))

/* -- Structure Definitions */

struct Seek
{
    long    seek;   /* Offset of file within archive */
    long    size;   /* Length of file within archive */
    char   *file;   /* File containing reference which this seek satisfies */
    char   *name;   /* Name of symbol which this seek satisfies */
    char   *tail;   /* Indicator tail for symbol e.g. () */
};

/* -- Type Definitions */

typedef SIGTYPE   (*Signal)(int);
typedef struct Seek Seek;

/* -- Declarations */

extern Seek *seeklist;
extern int   show_pcode_version;
extern int   show_resolution;
extern int   show_all_blocks;

extern const char *rds_basename(const char *path);
extern int   count_defs(void);
extern int   loc_xdefs(int n, char *b, char *s);
extern int   sym_cmp(char *n1, int t1, char *n2, int t2);
extern int   sym_nxt(char **name, int *flag, long *offset, long *size, char **file);
extern void  block_0x22(int n, char *b, char *save, const char *archive, FILE *fp);
extern void  dfl_signals(void);
extern void  print_undefs(void);
extern void  scanfile(FILE *fp, const char *archive, const char *name, long length, long offset, FILE *ofp);
extern void  set_signals(Signal flag);
extern void  sym_dump(const char *tag, FILE *fp);
extern void  sym_put(char *name, int flag, long offset, long size, char *file);
extern void  sym_set(void);
extern void  sym_zap(void);

#ifdef lint
#undef assert
#define assert(x)
#define NDEBUG
#endif /* lint */

#endif/* RDSLIB_H */
