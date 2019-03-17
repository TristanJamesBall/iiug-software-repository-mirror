/*
 *   COMPONENT_NAME     : xlsfuncs.h
 *   AUTHOR             : WM Thum 
 *   DATE               : 26 Dec 2006
 *   DESCRIPTION        : Include file for xlsfuncs.ec
 *
 */

/*
 *      The common standard header files.
 */

#include <ctype.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>
#include <malloc.h>
#include <fglapi.h>
#include <fglsys.h>
#include <time.h>
#include <utime.h>
#include <decimal.h>
#include <datetime.h>
#include <pwd.h>
#include <unistd.h>
#include <fcntl.h>
/*#include <grp.h>*/
/*#include <signal.h>*/
#include <errno.h>
/*#include <fnmatch.h>
#include <limits.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <netdb.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/ipc.h>
#include <sys/sem.h>
#include <sys/shm.h>
#include <sys/msg.h>
#include <sys/mman.h>
#include <sys/resource.h>*/
#include <sys/wait.h>   /* Wait for Process Termination */
#include <fgllib.h>
#include <stropts.h>
//#include <thread.h>     /* Added on 20-Feb-2012 */
//#include <synch.h>      /* Added on 20-Feb-2012 */

/*
#ifdef V64
#include <dirent.h>
#else
#error "32 bit compilation not allowed - pls specify -DV64 switch for 64 bit compilation"
#include <sys/dir.h>
#endif
*/
#include <dirent.h>

#ifndef _SWAP_ENDIAN
#define _SWAP_ENDIAN

/******************************************************************************
  FUNCTION: SwapEndian
  PURPOSE: Swap the byte order of a structure
  EXAMPLE: float F=123.456;; SWAP_FLOAT(F);
******************************************************************************/

#define SWAP_SHORT(Var)  Var = *(short*)         SwapEndian((void*)&Var, sizeof(short))
#define SWAP_USHORT(Var) Var = *(unsigned short*)SwapEndian((void*)&Var, sizeof(short))
#define SWAP_LONG(Var)   Var = *(long*)          SwapEndian((void*)&Var, sizeof(long))
#define SWAP_ULONG(Var)  Var = *(unsigned long*) SwapEndian((void*)&Var, sizeof(long))
#define SWAP_FLOAT(Var)  Var = *(float*)         SwapEndian((void*)&Var, sizeof(float))
#define SWAP_DOUBLE(Var) Var = *(double*)        SwapEndian((void*)&Var, sizeof(double))
#define SWAP_INT(Var)    Var = *(int*)           SwapEndian((void*)&Var, sizeof(int))

extern void *SwapEndian(void* Addr, const int Nb);

#endif

/*
 ***********************************************************************
 ** EXCEL BIFF OPCODE AND LENGTH DEFINITION
 ******************************** (cut) ********************************
 */

#define XLS4W_OPCODE_EOF                  0x000A, 0x0000
#define XLS4W_OPCODE_CALCCOUNT            0x000C, 0x0002
#define XLS4W_OPCODE_CALCMODE             0x000D, 0x0002
#define XLS4W_OPCODE_PRECISION            0x000E, 0x0002
#define XLS4W_OPCODE_REFMODE              0x000F, 0x0002
#define XLS4W_OPCODE_DELTA                0x0010, 0x0008
#define XLS4W_OPCODE_ITERATION            0x0011, 0x0002
#define XLS4W_OPCODE_PROTECT              0x0012, 0x0002
#define XLS4W_OPCODE_PASSWORD             0x0013, 0x0002
#define XLS4W_OPCODE_HEADER               0x0014, 0x0000 + 0x0000
#define XLS4W_OPCODE_FOOTER               0x0015, 0x0000 + 0x0000
#define XLS4W_OPCODE_EXTERNCOUNT          0x0016, 
#define XLS4W_OPCODE_EXTERNSHEET          0x0017, 
#define XLS4W_OPCODE_WINDOWPROTECT        0x0019, 0x0002
#define XLS4W_OPCODE_VERTICALPAGEBREAKS   0x001A, 
#define XLS4W_OPCODE_HORIZONTALPAGEBREAKS 0x001B, 
#define XLS4W_OPCODE_NOTE                 0x001C, 0x0006 + 0x0000
#define XLS4W_OPCODE_SELECTION            0x001D, 0x000F
#define XLS4W_OPCODE_DATEMODE             0x0022, 0x0002
#define XLS4W_OPCODE_LEFTMARGIN           0x0026, 0x0008
#define XLS4W_OPCODE_RIGHTMARGIN          0x0027, 0x0008
#define XLS4W_OPCODE_TOPMARGIN            0x0028, 0x0008
#define XLS4W_OPCODE_BOTTOMMARGIN         0x0029, 0x0008
#define XLS4W_OPCODE_PRINTHEADERS         0x002A, 0x0002
#define XLS4W_OPCODE_PRINTGRIDLINES       0x002B, 0x0002
#define XLS4W_OPCODE_FILEPASS             0x002F, 
#define XLS4W_OPCODE_UNKNOWN0038          0x0038, 0x0004
#define XLS4W_OPCODE_UNKNOWN0039          0x0039, 0x0002
#define XLS4W_OPCODE_CONTINUE             0x003C, 
#define XLS4W_OPCODE_WINDOW1              0x003D, 0x000A
#define XLS4W_OPCODE_BACKUP               0x0040, 0x0002
#define XLS4W_OPCODE_PANE                 0x0041, 
#define XLS4W_OPCODE_CODEPAGE             0x0042, 0x0002
#define XLS4W_OPCODE_UNKNOWN0046          0x0046, 0x0002
#define XLS4W_OPCODE_UNKNOWN0047          0x0047, 0x0002
#define XLS4W_OPCODE_UNKNOWN0049          0x0049, 0x0002
#define XLS4W_OPCODE_UNKNOWN0048          0x0048, 0x0002
#define XLS4W_OPCODE_UNKNOWN004A          0x004A, 0x0002
#define XLS4W_OPCODE_UNKNOWN004B          0x004B, 0x0002
#define XLS4W_OPCODE_UNKNOWN004C          0x004C, 0x0002
#define XLS4W_OPCODE_UNKNOWN004E          0x004E, 0x0002
#define XLS4W_OPCODE_UNKNOWN004F          0x004F, 0x0002
#define XLS4W_OPCODE_DCONREF              0x0051, 
#define XLS4W_OPCODE_DEFCOLWIDTH          0x0055, 0x0002
#define XLS4W_OPCODE_BUILTINFMTCOUNT      0x0056, 0x0002
#define XLS4W_OPCODE_XCT                  0x0059, 
#define XLS4W_OPCODE_CRN                  0x005A, 
#define XLS4W_OPCODE_FILESHARING          0x005B, 
#define XLS4W_OPCODE_WRITEACCESS          0x005C, 0x0070
#define XLS4W_OPCODE_UNCALCED             0x005E, 0x0002
#define XLS4W_OPCODE_SAVERECALC           0x005F, 0x0002
#define XLS4W_OPCODE_OBJECTPROTECT        0x0063, 
#define XLS4W_OPCODE_COLINFO              0x007D, 0x000C
#define XLS4W_OPCODE_GUTS                 0x0080, 0x0008
#define XLS4W_OPCODE_WSBOOL               0x0081, 0x0002
#define XLS4W_OPCODE_GRIDSET              0x0082, 0x0002
#define XLS4W_OPCODE_HCENTER              0x0083, 0x0002
#define XLS4W_OPCODE_VCENTER              0x0084, 0x0002
#define XLS4W_OPCODE_BOUNDSHEET           0x0085, 0x0001 + 0x0000
#define XLS4W_OPCODE_WRITEPROT            0x0086, 
#define XLS4W_OPCODE_UNKNOWN008A          0x008A, 0x0002
#define XLS4W_OPCODE_UNKNOWN008B          0x008B, 0x0002
#define XLS4W_OPCODE_COUNTRY              0x008C, 0x0004
#define XLS4W_OPCODE_HIDEOBJ              0x008D, 0x0002
#define XLS4W_OPCODE_SHEETSOFFSET         0x008E, 0x0004
#define XLS4W_OPCODE_SHEETHDR             0x008F, 0x0005 + 0x0000
#define XLS4W_OPCODE_PALETTE              0x0092, 
#define XLS4W_OPCODE_STANDARDWIDTH        0x0099, 
#define XLS4W_OPCODE_SCL                  0x00A0, 
#define XLS4W_OPCODE_SETUP                0x00A1, 0x0022            /* BIFF 5-8 */
#define XLS4W_OPCODE_UNKNOWN00A8          0x00A8, 0x0002
#define XLS4W_OPCODE_GCW                  0x00AB, 0x0022
#define XLS4W_OPCODE_DIMENSIONS           0x0200, 0x000A
#define XLS4W_OPCODE_BLANK                0x0201, 0x0006
#define XLS4W_OPCODE_NUMBER               0x0203, 0x000E
#define XLS4W_OPCODE_LABEL                0x0204, 0x0008 + 0x0000
#define XLS4W_OPCODE_BOOLERR              0x0205, 0x0008
#define XLS4W_OPCODE_STRING               0x0207, 0x0002 + 0x0000
#define XLS4W_OPCODE_ROW                  0x0208, 
#define XLS4W_OPCODE_INDEX                0x020B, 0x0008 + 0x0000
#define XLS4W_OPCODE_ARRAY                0x0221, 
#define XLS4W_OPCODE_EXTERNNAME           0x0223, 
#define XLS4W_OPCODE_DEFAULTROWHEIGHT     0x0225, 0x0004
#define XLS4W_OPCODE_FONT                 0x0231, 0x0007 + 0x0000
#define XLS4W_OPCODE_TABLEOP              0x0236, 
#define XLS4W_OPCODE_WINDOW2              0x023E, 0x000A
#define XLS4W_OPCODE_RK                   0x027E, 0x000A
#define XLS4W_OPCODE_STYLE                0x0293, 0x0002 + 0x0000
#define XLS4W_OPCODE_FORMULA              0x0406, 0x0012 + 0x0000
#define XLS4W_OPCODE_BOF                  0x0409, 0x0006
#define XLS4W_OPCODE_FORMAT               0x041E, 0x0003 + 0x0000
#define XLS4W_OPCODE_XF                   0x0443, 0x000C

/****************************/
/*** Excel Formula tokens ***/
/****************************/

/* Control & Special tokens */
#define tExp                              0x01   /* Matrix formula or shared formula */
#define tTbl                              0x02   /* Multiple operation table */
#define tParen                            0x15   /* Parentheses */
#define tExtended                         0x18   /* Natural language reference (BIFF8) */
#define tAttr                             0x19   /* Special attribute */

#define tAttrVolatile                     0x01   /* Volatile function */
#define tAttrIftoken                      0x02   /* IF function control */
#define tAttrChoose                       0x04   /* CHOOSE function control */
#define tAttrSkip                         0x08   /* skip part of token array */
#define tAttrSum                          0x10   /* SUM function with one parameter */
#define tAttrAssign                       0x20   /* assignment style formula in macro sheet */
#define tAttrSpace                        0x40   /* spaces and carriage returns, BIFF3-8 */
#define tAttrSpaceVolatile                0x41   /* BIFF3-8 */

#define tSheet                            0x1A   /* Start of external sheet reference (BIFF2-4) */
#define tEndSheet                         0x1B   /* End of external sheet reference (BIFF2-4) */

/* Binary operator tokens */
#define tAdd                              0x03   /* Addition */
#define tSub                              0x04   /* Subtraction */
#define tMul                              0x05   /* Multiplication */
#define tDiv                              0x06   /* Division */
#define tPower                            0x07   /* Exponentiation */
#define tConcat                           0x08   /* Concatenation */
#define tLT                               0x09   /* Less than */
#define tLE                               0x0A   /* Less than or equal */
#define tEQ                               0x0B   /* Equal */
#define tGE                               0x0C   /* Greater than equal */
#define tGT                               0x0D   /* Greater than */
#define tNE                               0x0E   /* Not equal */
#define tIsect                            0x0F   /* Cell range intersection */
#define tList                             0x10   /* Cell range list */
#define tRange                            0x11   /* Cell range */

/* Unary operator tokens */
#define tUplus                            0x12   /* Unary plus */
#define tUminus                           0x13   /* Unary minus */
#define tPercent                          0x14   /* Percent sign */

/* Constant operand tokens */
#define tMissArg                          0x16   /* Missing argument */
#define tStr                              0x17   /* String constant */
#define tErr                              0x1C   /* Error constant */
#define tBool                             0x1D   /* Boolean constant */
#define tInt                              0x1E   /* Integer constant */
#define tNumber                           0x1F   /* Floating point constant */

/* Function operator tokens */
#define tFuncR                            0x21 + 0x00   /* Function with fixed number of arguments */
#define tFuncVarR                         0x22 + 0x00   /* Function or macro command with variable number of arguments */
#define tFuncCER                          0x38 + 0x00   /* Macro command with variable number of arguments (BIFF2-3) */

#define tFuncV                            0x21 + 0x20   /* Function with fixed number of arguments */
#define tFuncVarV                         0x22 + 0x20   /* Function or macro command with variable number of arguments */
#define tFuncCEV                          0x38 + 0x20   /* Macro command with variable number of arguments (BIFF2-3) */

#define tFuncA                            0x21 + 0x40   /* Function with fixed number of arguments */
#define tFuncVarA                         0x22 + 0x40   /* Function or macro command with variable number of arguments */
#define tFuncCEA                          0x38 + 0x40   /* Macro command with variable number of arguments (BIFF2-3) */

/********************************/
/*** Excel built-in functions ***/
/********************************* ENABLED  Function Name   Min Par  Max Par   Return Class ***/
#define tFuncCOUNT       0x00    /*   YES    COUNT               0       30        V         ***/
#define tFuncIF          0x01    /*   YES    IF                  2        3        R         ***/
#define tFuncISNA        0x02    /*   YES    ISNA                1        1        V         ***/
#define tFuncISERROR     0x03    /*   YES    ISERROR             1        1        V         ***/
#define tFuncSUM         0x04    /*   YES    SUM                 0       30        V         ***/
#define tFuncAVERAGE     0x05    /*   YES    AVERAGE             1       30        V         ***/
#define tFuncMIN         0x06    /*   YES    MIN                 1       30        V         ***/
#define tFuncMAX         0x07    /*   YES    MAX                 1       30        V         ***/
#define tFuncROW         0x08    /*   YES    ROW                 0        1        V         ***/
#define tFuncCOLUMN      0x09    /*   YES    COLUMN              0        1        V         ***/
#define tFuncNA          0x0A    /*   YES    NA                  0        0        V         ***/
#define tFuncNPV         0x0B    /*   YES    NPV                 2       30        V         ***/
#define tFuncSTDEV       0x0C    /*   YES    STDEV               1       30        V         ***/
#define tFuncDOLLAR      0x0D    /*   YES    DOLLAR              1        2        V         ***/
#define tFuncFIXED       0x0E    /*   YES    FIXED               2        2        V         ***/
#define tFuncSIN         0x0F    /*   YES    SIN                 1        1        V         ***/
#define tFuncCOS         0x10    /*   YES    COS                 1        1        V         ***/
#define tFuncTAN         0x11    /*   YES    TAN                 1        1        V         ***/
#define tFuncARCTAN      0x12    /*   YES    ARCTAN              1        1        V         ***/
#define tFuncPI          0x13    /*   YES    PI                  0        0        V         ***/
#define tFuncSQRT        0x14    /*   YES    SQRT                1        1        V         ***/
#define tFuncEXP         0x15    /*   YES    EXP                 1        1        V         ***/
#define tFuncLN          0x16    /*   YES    LN                  1        1        V         ***/
#define tFuncLOG10       0x17    /*   YES    LOG10               1        1        V         ***/
#define tFuncABS         0x18    /*   YES    ABS                 1        1        V         ***/
#define tFuncINT         0x19    /*   YES    INT                 1        1        V         ***/
#define tFuncSIGN        0x1A    /*   YES    SIGN                1        1        V         ***/
#define tFuncROUND       0x1B    /*   YES    ROUND               2        2        V         ***/
#define tFuncLOOKUP      0x1C    /*   YES    LOOKUP              2        3        V         ***/
#define tFuncINDEX       0x1D    /*          INDEX               2        4        R         ***/
#define tFuncREPT        0x1E    /*   YES    REPT                2        2        V         ***/
#define tFuncMID         0x1F    /*   YES    MID                 3        3        V         ***/
#define tFuncLEN         0x20    /*   YES    LEN                 1        1        V         ***/
#define tFuncVALUE       0x21    /*   YES    VALUE               1        1        V         ***/
#define tFuncTRUE        0x22    /*   YES    TRUE                0        0        V         ***/
#define tFuncFALSE       0x23    /*   YES    FALSE               0        0        V         ***/
#define tFuncAND         0x24    /*   YES    AND                 1       30        V         ***/
#define tFuncOR          0x25    /*   YES    OR                  1       30        V         ***/
#define tFuncNOT         0x26    /*   YES    NOT                 1        1        V         ***/
#define tFuncMOD         0x27    /*   YES    MOD                 2        2        V         ***/
#define tFuncDCOUNT      0x28    /*   YES    DCOUNT              3        3        V         ***/
#define tFuncDSUM        0x29    /*   YES    DSUM                3        3        V         ***/
#define tFuncDAVERAGE    0x2A    /*   YES    DAVERAGE            3        3        V         ***/
#define tFuncDMIN        0x2B    /*   YES    DMIN                3        3        V         ***/
#define tFuncDMAX        0x2C    /*   YES    DMAX                3        3        V         ***/
#define tFuncDSTDEV      0x2D    /*   YES    DSTDEV              3        3        V         ***/
#define tFuncVAR         0x2E    /*   YES    VAR                 1       30        V         ***/
#define tFuncDVAR        0x2F    /*   YES    DVAR                3        3        V         ***/
#define tFuncTEXT        0x30    /*   YES    TEXT                2        2        V         ***/
#define tFuncLINEST      0x31    /*          LINEST              1        2        A         ***/
#define tFuncTREND       0x32    /*          TREND               1        3        A         ***/
#define tFuncLOGEST      0x33    /*          LOGEST              1        2        A         ***/
#define tFuncGROWTH      0x34    /*          GROWTH              1        3        A         ***/
#define tFuncPV          0x38    /*   YES    PV                  3        5        V         ***/
#define tFuncFV          0x39    /*   YES    FV                  3        5        V         ***/
#define tFuncNPER        0x3A    /*   YES    NPER                3        5        V         ***/
#define tFuncPMT         0x3B    /*   YES    PMT                 3        5        V         ***/
#define tFuncRATE        0x3C    /*   YES    RATE                3        6        V         ***/
#define tFuncMIRR        0x3D    /*   YES    MIRR                3        3        V         ***/
#define tFuncIRR         0x3E    /*   YES    IRR                 1        2        V         ***/
#define tFuncRAND        0x3F    /*   YES    RAND                0        0        V         ***/
#define tFuncMATCH       0x40    /*   YES    MATCH               2        3        V         ***/
#define tFuncDATE        0x41    /*   YES    DATE                3        3        V         ***/
#define tFuncTIME        0x42    /*   YES    TIME                3        3        V         ***/
#define tFuncDAY         0x43    /*   YES    DAY                 1        1        V         ***/
#define tFuncMONTH       0x44    /*   YES    MONTH               1        1        V         ***/
#define tFuncYEAR        0x45    /*   YES    YEAR                1        1        V         ***/
#define tFuncWEEKDAY     0x46    /*   YES    WEEKDAY             1        1        V         ***/
#define tFuncHOUR        0x47    /*   YES    HOUR                1        1        V         ***/
#define tFuncMINUTE      0x48    /*   YES    MINUTE              1        1        V         ***/
#define tFuncSECOND      0x49    /*   YES    SECOND              1        1        V         ***/
#define tFuncNOW         0x4A    /*   YES    NOW                 0        0        V         ***/
#define tFuncAREAS       0x4B    /*   YES    AREAS               1        1        V         ***/
#define tFuncROWS        0x4C    /*   YES    ROWS                1        1        V         ***/
#define tFuncCOLUMNS     0x4D    /*   YES    COLUMNS             1        1        V         ***/
#define tFuncOFFSET      0x4E    /*   YES    OFFSET              3        5        R         ***/
#define tFuncSEARCH      0x52    /*   YES    SEARCH              2        3        V         ***/
#define tFuncTRANSPOSE   0x53    /*   YES    TRANSPOSE           1        1        A         ***/
#define tFuncTYPE        0x56    /*   YES    TYPE                1        1        V         ***/
#define tFuncATAN2       0x61    /*   YES    ATAN2               2        2        V         ***/
#define tFuncASIN        0x62    /*   YES    ASIN                1        1        V         ***/
#define tFuncACOS        0x63    /*   YES    ACOS                1        1        V         ***/
#define tFuncCHOOSE      0x64    /*          CHOOSE              2       30        R         ***/
#define tFuncHLOOKUP     0x65    /*          HLOOKUP             3        3        R         ***/
#define tFuncVLOOKUP     0x66    /*          VLOOKUP             3        3        R         ***/
#define tFuncISREF       0x69    /*          ISREF               1        1        R         ***/
#define tFuncLOG         0x6D    /*          LOG                 1        2        R         ***/
#define tFuncCHAR        0x6F    /*          CHAR                1        1        R         ***/
#define tFuncLOWER       0x70    /*          LOWER               1        1        R         ***/
#define tFuncUPPER       0x71    /*          UPPER               1        1        R         ***/
#define tFuncPROPER      0x72    /*          PROPER              1        1        R         ***/
#define tFuncLEFT        0x73    /*          LEFT                1        2        R         ***/
#define tFuncRIGHT       0x74    /*          RIGHT               1        2        R         ***/
#define tFuncEXACT       0x75    /*          EXACT               2        2        R         ***/
#define tFuncTRIM        0x76    /*          TRIM                1        1        R         ***/
#define tFuncREPLACE     0x77    /*          REPLACE             4        4        R         ***/
#define tFuncSUBSTITUTE  0x78    /*          SUBSTITUTE          3        4        R         ***/
#define tFuncCODE        0x79    /*          CODE                1        1        R         ***/
#define tFuncFIND        0x7C    /*   YES    FIND                2        3        V         ***/
#define tFuncCELL        0x7D    /*   YES    CELL                1        2        V         ***/
#define tFuncISERR       0x7E    /*   YES    ISERR               1        1        V         ***/
#define tFuncISTEXT      0x7F    /*   YES    ISTEXT              1        1        V         ***/
#define tFuncISNUMBER    0x80    /*   YES    ISNUMBER            1        1        V         ***/
#define tFuncISBLANK     0x81    /*   YES    ISBLANK             1        1        V         ***/
#define tFuncT           0x82    /*   YES    T                   1        1        V         ***/
#define tFuncN           0x83    /*   YES    N                   1        1        V         ***/
#define tFuncDATEVALUE   0x8C    /*   YES    DATEVALUE           1        1        V         ***/
#define tFuncTIMEVALUE   0x8D    /*   YES    TIMEVALUE           1        1        V         ***/
#define tFuncSLN         0x8E    /*   YES    SLN                 3        3        V         ***/
#define tFuncSYD         0x8F    /*   YES    SYD                 4        4        V         ***/
#define tFuncDDB         0x90    /*   YES    DDB                 4        5        V         ***/
#define tFuncINDIRECT    0x94    /*          INDIRECT            1        2        R         ***/
#define tFuncCLEAN       0xA2    /*   YES    CLEAN               1        1        V         ***/
#define tFuncMDETERM     0xA3    /*   YES    MDETERM             1        1        V         ***/
#define tFuncMINVERSE    0xA4    /*          MINVERSE            1        1        A         ***/
#define tFuncMMULT       0xA5    /*          MMULT               2        2        A         ***/
#define tFuncIPMT        0xA7    /*   YES    IPMT                4        6        V         ***/
#define tFuncPPMT        0xA8    /*   YES    PPMT                4        6        V         ***/
#define tFuncCOUNTA      0xA9    /*   YES    COUNTA              0       30        V         ***/
#define tFuncPRODUCT     0xB2    /*   YES    PRODUCT             0       30        V         ***/
#define tFuncFACT        0xB3    /*   YES    FACT                1        1        V         ***/
#define tFuncDPRODUCT    0xBA    /*   YES    DPRODUCT            3        3        V         ***/

#define XLSCHECKFUNC(x, y, p, q)  \
if (strcasecmp(token, x) == 0) \
{ \
	 if (p == q) \
	 	  element->data[0x00] = tFuncV; \
	 else \
      element->data[0x00] = tFuncVarV; \
   numtype = y; \
   SWAP_SHORT(numtype); \
   if (p == q) \
   { \
      copybyte(&element->data[0x01], &numtype); \
      element->length = 3; \
   } \
   else \
   { \
   	  element->data[0x01] = 0x00;      /* Will be updated during POP */ \
      copybyte(&element->data[0x02], &numtype); \
      element->length = 4; \
   } \
   return 0; \
}

/* Operand tokens */
#define tNameR                            0x23 + 0x00   /* Internal defined name */
#define tRefR                             0x24 + 0x00   /* 2D cell reference */
#define tAreaR                            0x25 + 0x00   /* 2D area reference */
#define tMemAreaR                         0x26 + 0x00   /* Constant reference subexpression */
#define tMemErrR                          0x27 + 0x00   /* Deleted constant reference subexpression */
#define tMemNoMemR                        0x28 + 0x00   /* Incomplete constant reference subexpression */
#define tMemFuncR                         0x29 + 0x00   /* Variable reference subexpression */
#define tRefErrR                          0x2A + 0x00   /* Deleted 2D cell reference */
#define tAreaErrR                         0x2B + 0x00   /* Deleted 2D area reference */
#define tRefNR                            0x2C + 0x00   /* Relative 2D cell reference */
#define tAreaNR                           0x2D + 0x00   /* Relative 2D area reference */
#define tMemAreaNR                        0x2E + 0x00   /* Relative constant reference subexpression */
#define tMemNoMemNR                       0x2F + 0x00   /* Incomplete relative constant reference subexpression */
#define tNameXR                           0x39 + 0x00   /* External name (BIFF5-8) */
#define tRef3dR                           0x3A + 0x00   /* 3D cell reference (BIFF5-8) */
#define tArea3dR                          0x3B + 0x00   /* 3D area reference (BIFF5-8) */
#define tRefErr3dR                        0x3C + 0x00   /* Deleted 3D cell reference (BIFF5-8) */
#define tAreaErr3dR                       0x3D + 0x00   /* Deleted 3D area reference (BIFF5-8) */

#define tNameV                            0x23 + 0x20   /* Internal defined name */
#define tRefV                             0x24 + 0x20   /* 2D cell reference */
#define tAreaV                            0x25 + 0x20   /* 2D area reference */
#define tMemAreaV                         0x26 + 0x20   /* Constant reference subexpression */
#define tMemErrV                          0x27 + 0x20   /* Deleted constant reference subexpression */
#define tMemNoMemV                        0x28 + 0x20   /* Incomplete constant reference subexpression */
#define tMemFuncV                         0x29 + 0x20   /* Variable reference subexpression */
#define tRefErrV                          0x2A + 0x20   /* Deleted 2D cell reference */
#define tAreaErrV                         0x2B + 0x20   /* Deleted 2D area reference */
#define tRefNV                            0x2C + 0x20   /* Relative 2D cell reference */
#define tAreaNV                           0x2D + 0x20   /* Relative 2D area reference */
#define tMemAreaNV                        0x2E + 0x20   /* Relative constant reference subexpression */
#define tMemNoMemNV                       0x2F + 0x20   /* Incomplete relative constant reference subexpression */
#define tNameXV                           0x39 + 0x20   /* External name (BIFF5-8) */
#define tRef3dV                           0x3A + 0x20   /* 3D cell reference (BIFF5-8) */
#define tArea3dV                          0x3B + 0x20   /* 3D area reference (BIFF5-8) */
#define tRefErr3dV                        0x3C + 0x20   /* Deleted 3D cell reference (BIFF5-8) */
#define tAreaErr3dV                       0x3D + 0x20   /* Deleted 3D area reference (BIFF5-8) */

#define tNameA                            0x23 + 0x40   /* Internal defined name */
#define tRefA                             0x24 + 0x40   /* 2D cell reference */
#define tAreaA                            0x25 + 0x40   /* 2D area reference */
#define tMemAreaA                         0x26 + 0x40   /* Constant reference subexpression */
#define tMemErrA                          0x27 + 0x40   /* Deleted constant reference subexpression */
#define tMemNoMemA                        0x28 + 0x40   /* Incomplete constant reference subexpression */
#define tMemFuncA                         0x29 + 0x40   /* Variable reference subexpression */
#define tRefErrA                          0x2A + 0x40   /* Deleted 2D cell reference */
#define tAreaErrA                         0x2B + 0x40   /* Deleted 2D area reference */
#define tRefNA                            0x2C + 0x40   /* Relative 2D cell reference */
#define tAreaNA                           0x2D + 0x40   /* Relative 2D area reference */
#define tMemAreaNA                        0x2E + 0x40   /* Relative constant reference subexpression */
#define tMemNoMemNA                       0x2F + 0x40   /* Incomplete relative constant reference subexpression */
#define tNameXA                           0x39 + 0x40   /* External name (BIFF5-8) */
#define tRef3dA                           0x3A + 0x40   /* 3D cell reference (BIFF5-8) */
#define tArea3dA                          0x3B + 0x40   /* 3D area reference (BIFF5-8) */
#define tRefErr3dA                        0x3C + 0x40   /* Deleted 3D cell reference (BIFF5-8) */
#define tAreaErr3dA                       0x3D + 0x40   /* Deleted 3D area reference (BIFF5-8) */

/*
 ***********************************************************************
 ** End of EXCEL BIFF DEFINITION
 ******************************** (cut) ********************************
 */
 
/*
 ***********************************************************************
 ** STACK operations
 ******************************** (cut) ********************************
 */
typedef struct {
	 int  length;
	 char data[256];
} stackElementT;

typedef struct {
   stackElementT *contents;
   int maxSize;
   int top;
} stackT;
/*
 ***********************************************************************
 ** End of STACK operations
 ******************************** (cut) ********************************
 */

