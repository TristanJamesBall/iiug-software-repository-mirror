/*
@(#)File:           $RCSfile: rdsscan.h,v $
@(#)Version:        $Revision: 3.5 $
@(#)Last changed:   $Date: 2010/08/31 18:19:47 $
@(#)Purpose:        Definition for RDS `.4go' files
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 1990-92,1997,1999,2006
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

#ifndef RDSSCAN_H
#define RDSSCAN_H

/* -- Constant Definitions */

#define B_NEUTRAL   0x00        /* Nothing special about block */
#define B_COUNT     0x01        /* Block contains 2-byte count */
#define B_SAVE      0x02        /* Block should be saved for future use */
#define B_PROCESS   0x04        /* Block needs special processing */
#define B_UNKNOWN   0x08        /* Block has not been observed before */
#define B_COUNT4    0x10        /* Block contains 4-byte count */
#define B_SPECIAL   0x20        /* Block needs special treatment */
#define B_VERSION   0x40        /* Version dependent flags */

/* -- Type Definitions */

typedef struct block Block;

struct  block
{
    int     b_id;           /* Block ID number -- redundant but reassuring */
    int     b_flag;         /* Combination of flags above */
    int     b_constant;     /* Constant number of bytes in block */
    int     b_multiplier;   /* Multiplier for count */
};

typedef unsigned short PcodeVer;
typedef unsigned char  OpCode;

/* -- Declarations */

/* Something of a relic */
extern int rds_pcode;

/* From pcode.c */
extern void         set_version_dependent_sizes(PcodeVer pc_ver);
extern const Block *rds_block(OpCode opcode);
extern int          valid_pcode_version(PcodeVer pcode);

#endif  /* RDSSCAN_H */
