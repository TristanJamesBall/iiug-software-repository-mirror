/*
@(#)File:           $RCSfile: pcode.c,v $
@(#)Version:        $Revision: 3.2 $
@(#)Last changed:   $Date: 2010/09/05 00:18:33 $
@(#)Purpose:        Description of Data Blocks within P-Code Object Files
@(#)Author:         J Leffler
@(#)Copyright:      (C) JLSS 2010
@(#)Product:        RDSLIB Version 2010.02 (2010-09-04)
*/

/* Derived from rdsblock.c version 3.15 */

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

#define MAXBLOCK    0x22        /* Maximum observed block in file */

#define SEE_VERSION -1          /* Version dependent size */

#define DIM(x)      (sizeof(x)/sizeof(*(x)))

/* -- Declarations */

static int set_pcode_ver = 0;  /* Pcode version set in control blocks */

/*
 * NOTE: Some block types are marked as version dependent and are set by
 * version_dependent_sizes()
 */
static Block rds_block_lo[] =
{
    {   0x00,   B_UNKNOWN,          0,  0   },
    {   0x01,   B_PROCESS,          2,  0   },
    {   0x02,   B_COUNT|B_PROCESS,  6,  1   },
    {   0x03,   B_COUNT|B_PROCESS,  0,  SEE_VERSION },
    {   0x04,   B_NEUTRAL,          4,  0   },
    {   0x05,   B_VERSION,          0,  1   },
    {   0x06,   B_COUNT|B_PROCESS,  6,  1   },
    {   0x07,   B_COUNT,            0,  1   },
    {   0x08,   B_COUNT|B_SAVE,     0,  1   },
    {   0x09,   B_COUNT,            0,  SEE_VERSION },
    {   0x0A,   B_NEUTRAL,          4,  0   },
    {   0x0B,   B_COUNT,            0,  4   },
    {   0x0C,   B_COUNT,            0,  8   },
    {   0x0D,   B_COUNT,            0,  2   },
    {   0x0E,   B_COUNT,            0,  2   },
    {   0x0F,   B_COUNT,            0,  10  },

    {   0x10,   B_COUNT,            0,  6   },
    {   0x11,   B_COUNT,            0,  12  },
    {   0x12,   B_COUNT,            0,  4   },
    {   0x13,   B_NEUTRAL,          40, 0   },
    {   0x14,   B_NEUTRAL,          12, 0   },
    {   0x15,   B_COUNT,            0,  12  },
    {   0x16,   B_COUNT,            0,  2   },
    {   0x17,   B_COUNT,            0,  6   },
    {   0x18,   B_COUNT,            0,  1   },
    {   0x19,   B_COUNT|B_PROCESS,  0,  SEE_VERSION },
    {   0x1A,   B_COUNT|B_PROCESS,  0,  4   },
    {   0x1B,   B_COUNT,            0,  6   },

    /* These opcodes never seen in I4GL-RDS P-code version 6 */
    {   0x1C,   B_UNKNOWN,          0,  0   },
    {   0x1D,   B_UNKNOWN,          0,  0   },
    {   0x1E,   B_UNKNOWN,          0,  0   },
    {   0x1F,   B_UNKNOWN,          0,  0   },

    /* These opcodes only occur in __.RDSLIB files (RDSLIB/RDSLINK) */
    {   0x20,   B_PROCESS,          4,  0   },
    {   0x21,   B_COUNT4|B_SAVE,    0,  1   },
    {   0x22,   B_COUNT4|B_PROCESS, 0,  13  },

    /* This is just for convenience editing this file */
    {   0xFF,   B_UNKNOWN,          0,  0   }

};

#define MIN_HI_BLOCK 0x93
#define MAX_HI_BLOCK 0xB6
static Block rds_block_hi[] =
{
    /* These opcodes never seen in I4GL-RDS code (P-code version 6) */
    /* These opcodes available in I4GL-RDS P-code version 7 */
    {   0x93,   B_NEUTRAL,          4,  0   },
    {   0x94,   B_UNKNOWN,          0,  0   },
    {   0x95,   B_UNKNOWN,          0,  0   },
    {   0x96,   B_UNKNOWN,          0,  0   },
    {   0x97,   B_UNKNOWN,          0,  0   },
    {   0x98,   B_UNKNOWN,          0,  0   },
    {   0x99,   B_UNKNOWN,          0,  0   },
    {   0x9A,   B_UNKNOWN,          0,  0   },
    {   0x9B,   B_UNKNOWN,          0,  0   },
    /* Structure of 0x9C is: 2 byte multiplier: A; 2 byte multiplier: B */
    /* size = 2 * A * B + 4 bytes data (including 2 counts)             */
    {   0x9C,   B_SPECIAL,          0,  2   },
    {   0x9D,   B_NEUTRAL,          4,  0   },

    /* These opcodes are possible in I4GL-RDS P-code version 8 */
    {   0x9E,   B_UNKNOWN,          0,  0   },
    {   0x9F,   B_UNKNOWN,          0,  0   },
    {   0xA0,   B_UNKNOWN,          0,  0   },
    {   0xA1,   B_UNKNOWN,          0,  0   },
    {   0xA2,   B_UNKNOWN,          0,  0   },
    {   0xA3,   B_UNKNOWN,          0,  0   },
    {   0xA4,   B_UNKNOWN,          0,  0   },
    {   0xA5,   B_UNKNOWN,          0,  0   },
    {   0xA6,   B_UNKNOWN,          0,  0   },
    {   0xA7,   B_UNKNOWN,          0,  0   },
    {   0xA8,   B_UNKNOWN,          0,  0   },
    {   0xA9,   B_UNKNOWN,          0,  0   },
    {   0xAA,   B_UNKNOWN,          0,  0   },
    {   0xAB,   B_UNKNOWN,          0,  0   },
    {   0xAC,   B_COUNT,            0,  6   },
    {   0xAD,   B_COUNT,            0,  6   },
    {   0xAE,   B_UNKNOWN,          0,  0   },
    {   0xAF,   B_UNKNOWN,          0,  0   },
    {   0xB0,   B_UNKNOWN,          0,  0   },
    {   0xB1,   B_UNKNOWN,          0,  0   },
    {   0xB2,   B_COUNT,            0,  2   },
    {   0xB3,   B_UNKNOWN,          0,  0   },
    {   0xB4,   B_UNKNOWN,          0,  0   },
    {   0xB5,   B_UNKNOWN,          0,  0   },
    {   0xB6,   B_UNKNOWN,          0,  0   },

    /* This is just for convenience editing this file */
    {   0xFF,   B_UNKNOWN,          0,  0   }

};

static const int pcode_ver[] =
{
    RDS_PCODE6,
    RDS_PCODE7,
    RDS_PCODE8,
    RDS_PCODE10,
    RDS_PCODE12,
    RDS_PCODE414,
    RDS_PCODE602,
    RDS_PCODE720,
    RDS_PCODE730,
    RDS_PCODE732,
};

#ifndef lint
/* Prevent over-aggressive optimizers from eliminating ID string */
const char jlss_id_pcode_c[] = "@(#)$Id: pcode.c,v 3.2 2010/09/05 00:18:33 jleffler Exp $";
#endif /* lint */

int valid_pcode_version(PcodeVer pcode)
{
    size_t  i;

    for (i = 0; i != DIM(pcode_ver); i++)
    {
        if (pcode == pcode_ver[i])
            return(TRUE);
    }
    return(FALSE);
}

const Block *rds_block(OpCode opcode)
{
    const Block *block = 0;

    /* Validate the opcode number */
    if (opcode >= MIN_HI_BLOCK)
    {
        int n = opcode - MIN_HI_BLOCK;
        if (opcode <= MAX_HI_BLOCK && (rds_block_hi[n].b_flag & B_UNKNOWN) == 0)
            block = &rds_block_hi[n];
    }
    else
    {
        if (opcode != 0 && opcode <= MAXBLOCK && (rds_block_lo[opcode].b_flag & B_UNKNOWN) == 0)
            block = &rds_block_lo[opcode];
    }
    return(block);
}

/*
**  Set the sizes which are dependent on version
**  Some of the sizes changed from 720 onwards.
**  NB: Checked internal error to pass invalid pcode version.
*/
void set_version_dependent_sizes(PcodeVer pc_ver)
{
    if (pc_ver == set_pcode_ver && pc_ver != 0)
        return;
    if (!valid_pcode_version(pc_ver))
        err_internal("set_version_dependent_sizes", "Invalid pcode version 0x%02X received\n", pc_ver);
    if (pc_ver >= RDS_PCODE732)
    {
        rds_block_lo[OP_0x03].b_multiplier = 20;
        rds_block_lo[OP_0x05].b_flag = B_COUNT4|B_SAVE;
        rds_block_lo[OP_0x09].b_multiplier = 20;
        rds_block_lo[OP_0x19].b_multiplier = 4;
    }
    else if (pc_ver >= RDS_PCODE720 || pc_ver == RDS_PCODE12)
    {
        rds_block_lo[OP_0x03].b_multiplier = 18;
        rds_block_lo[OP_0x05].b_flag = B_COUNT4|B_SAVE;
        rds_block_lo[OP_0x09].b_multiplier = 18;
        rds_block_lo[OP_0x19].b_multiplier = 4;
    }
    else
    {
        rds_block_lo[OP_0x03].b_multiplier = 16;
        rds_block_lo[OP_0x05].b_flag = B_COUNT|B_SAVE;
        rds_block_lo[OP_0x09].b_multiplier = 16;
        rds_block_lo[OP_0x19].b_multiplier = 2;
    }
    set_pcode_ver = pc_ver;
}

