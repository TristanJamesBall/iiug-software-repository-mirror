Subject: File 1, C interface to StrandWare
To: uunet!rmy.emory.edu!walt@uunet.uu.net (Walt Hultgren)
Date: Thu, 29 Feb 1996 14:29:03 -0500 (EST)
From: Michael Kuhn <rhlab!mkuhn@uunet.uu.net>

/* barCode4gl.c                                                       -*- C -*-
**   Interface from Informix 4gl to the StrandWare Bar Code Library
**
**
** Program     :    Bar Code Interface
** File        :    Bar Code 4gl Interface
** Manual Refs : S:194-198 in the Informix-4gl Supplement for Version 4.10
**
** Written   :    Bradley M. Kuhn        Computer Systems Development, Inc.
**   By                                  5916 Glenoak Ave.
**                                       Baltimore, MD 21214-2009
**                                       410-254-7060
**
** Contact   :   Michael J. Kuhn   mkuhn@rhlab.com 
**                                 csd@clark.net
**      
**
** Requires  :   Bar Code Library Source Code
**               StrandWare
**               P.O. Box 634
**               Eau Claire, WI. 54702
**               1-800-552-2331
**
** RCS        :
** $Source:  $
** $Revision:  $
** $Date: 1995/05/08 13:48:45 $
**
** $Log: barCode4gl.c $
/*
  Informix 4gl Calls

  call BarCode_Size(args) returning lng             How Much Space?

  call BarCode_Create(args) returning lng, str      create barcode

  call BarCode_BarWidthCount(arg)                   # barcodes on line

  call BarCode_Dots(arg)                            size of bar code elements

  call BarCode_Landscape(args)                      specify mode for LaserJet  

  call BarCode_cmLPI(arg)                           specify LPI setting

  call BarCode_cmCPI(arg)                           specify CPI setting

  call BarCode_cmRATIO(arg)                         Code 3of9 & Code I2of5

  call BarCode_cmCHECKSUM() returning chksum_ONE    computed check sum value

  call BarCode_cmCHECKSUM2() returning chksum_TWO   computed check sum value

  call BarCode_cm128TYPE(arg)                       specify Code 128 subset

  call BarCode_cmMODE128() returning c128Mode       last Code 128 subset value

  call BarCode_cmUPCEMODE(arg)                      UPC-E bar code mode

  call BarCode_cmNULLCHAR(arg)                      set char's to NULL

  define
    BarReturnString char(1000),  # printer control commands
    BarReturnLength integer,     # ^ the declared length of this string

    BarType       integer,     # number that identifies the bar code 
    BarToMake     char(7),     # generate bar code for this text
    TextToPrint   char(10),    # printed under bar code (Optional)
    PrinterType   integer,     # number that identifies the printer
    LeftMarOffset integer,     # #char to indent (0 relative addr. on laser)
    BarHeight     integer,     # bar code heigth in 1/10 inches
    CheckSum      integer,     # 1 - enable 0 - disable where applicable
    NbrPasses     integer,     # overstrike print passes (ignored for laser)
    BarLength     integer      # >0 size of string to send to printer
                               # <0 errors
                               # -1 BarType not between 1 and 14
                               # -2 length of BarToMake =0 or >30
                               # -3 TextToPrint >30
                               # -4 PrinterType > then # defined printers
                               # -5 LeftMarOffset > 250
                               # -6 BarHeight >20 (2") or <1
                               # -7 CheckSum >2
                               # -8 NbrPasses not between 1 and 5
                               # -9 Bar code generation error
                               #
                               # -100 Buffer Overflow (4gl Error)

   let BarToMake   = "0123456"
   let TextToPrint = "Num0123456"
   let BarType = 8                # Code 128 
   let PrinterType = 4            # laser jet 300dpi
   let LeftMarOffset = 0          # 0 margin
   let BarHeight = 4              # .4 inches
   let CheckSum = 0               # no checksum
   let NbrPasses = 0              # 0 for laser

  let BarReturnLength = 1000      # tell routine how much space we have
  call BarCode_Create(BarReturnLength,
                      BarType,
                      BarToMake,
                      TextToPrint,
                      PrinterType,
                      LeftMarOffset,
                      BarHeight,
                      CheckSum,
                      NbrPasses) returning BarLength, BarReturnString

  call BarCode_Size(BarReturnLength,
                    BarType,
                    BarToMake,
                    TextToPrint,
                    PrinterType,
                    LeftMarOffset,
                    BarHeight,
                    CheckSum,
                    NbrPasses) returning BarLength

    Return to 4gl how much space is required for barcode. Generally,
    you only need to do this when first designing program.

  call BarCode_BarWidthCount(arg)
       Defines the number of bar codes to print on each line for
       multiple width bar codes. Valid range is 1 to 6.
       Default is 1.
  
       No argument returns the current value.
         let foo = BarCode_BarWidthCount()

  call BarCode_Dots(arg)
       Defines the dot width for each vertical bar or space (element)
       of the bar code. Valid range is 1 to 6.
       Default is 2.
                Normally 1 = high density
                         2 = medium density
                         3 = low density

       No argument returns the current value.
         let foo = BarCode_Dots()

  call BarCode_Landscape(args)
       Raster image must be configured differently in landscape mode.
       Boolean.      0 - default
                     1 - landscape mode on HP LaserJet

       No argument returns the current value.
         let foo = BarCode_Landscape()

  call BarCode_cmLPI(arg)
       Defines the number of lines per inch printer is using. Vertical
       spacing of bar code is adjusted to match the lpi value. 
       Valid range is 0 to 20. 
       Default is 6 lpi.  Zero(0) does no adjustment.

       No argument returns the current value.
         let foo = BarCode_cmLPI()

  call BarCode_cmCPI(arg)
       Defines the characters per inch printer is using. This is used
       to center any printed text underneath the bar codes. It is also
       used to properly position the bar codes and text in landscape
       mode of the HP LaserJet.
       Valid range is 2 to 20.
       Default is 10 cpi.

       No argument returns the current value.
         let foo = BarCode_cmCPI()

  call BarCode_cmRATIO(arg)
       Defines the the wide to narrow ratio for Code 39 and Interleave 2of5.
       Available ratios are  1 = 2 to 1
                             2 = 2.5 to 1
                             3 = 3 to 1
       Default is 3.

       No argument returns the current value.
         let foo = BarCode_cmRATIO()

  call BarCode_cmCHECKSUM() returning checksum_ONE
  define
    checksum_ONE char(10)
       Returns the first checksum value that was calculated for
       the bar code just generated with the last call.
       If there was no checksum the value is 0.
       
  call BarCode_cmCHECKSUM2() returning checksum_TWO
  define
    checksum_TWO char(10)
       Returns the second checksum value that was calculated for
       the bar code just generated with the last call.
       If there was no checksum the value is 0.
       
       
  call BarCode_cm128TYPE(arg)
       Used to force the character subset mode that is used when
       generating Code 128 bar codes.  0 - Automatic subset switching
                                       1 - Subset A (upper case/ctrl char)
       Default is 0.                   2 - Subset B (upper/lower case char)
                                       3 - Subset C (double density numbers)

       No argument returns the current value.
         let foo = BarCode_cm128TYPE()

  call BarCode_cmMODE128() returning c128Mode 
  define
    c128Mode integer
       
       Returns the value of the starting subset mode for the last
       Code 128 that was generated. Set to 1, 2, 3 as described in 
       BarCode_cm128TYPE.
       
  call BarCode_cmUPCEMODE(arg)
       Determines the method of printing UPC-E bar codes.
                    0 - 11 characters entered to print the 6 digit bar code
                    1 - 6 digit input string using a System of "0"
                    2 - 6 digit input string using a System of "1"

       No argument returns the current value.
         let foo = BarCode_cmUPCEMODE()

  call BarCode_cmNULLCHAR(arg)
  define
    arg char(1)     

       When set to a value other than 0, every occurance of that 
       character in the string to bar code will be replaced with the
       NULL character. Printed text is not affected.

       No argument returns the current value.
         let foo = BarCode_cmNULLCHAR()
*/

/*
        PRINTER TYPES                              BARCODE TYPES
   (0)  PostScript                            (1)  UPC-A
   (1)  Epson - 9 pin                         (2)  UPC-E
   (2)  IBM Proprinter - 9 pin                (3)  EAN/JAN-13 
   (3)  HP Laserjet - 150 dpi                 (4)  EAN/JAN-8
   (4)  HP Laserjet - 300 dpi                 (5)  3 of 9
   (5)  Epson 24 pin mode                     (6)  Extended 3 of 9
   (6)  Toshiba                               (7)  Interleaved 2 of 5
   (7)  Okidata Microline                     (8)  Code 128
   (8)  IBM Proprinter - 24 pin               (9)  Codabar
   (9)  Old HP Laserjet - 150 dpi             (10) Zip+4 Postnet
   (10) Old HP Laserjet - 300 dpi             (11) MSI Plessi
   (11) HP Deskjet - 150 dpi                  (12) Code 93
   (12) HP Deskjet - 300 dpi                  (13) Extended Code 93
   (13) HP Paintjet 180 dpi                   (14) UCC-128
                                              (15) HIBC
*/

#include <stdio.h>
#include <sys/types.h>

#define BARCODE_LEN 30+1        /* add one for 4gl */
#define BARCODE_OUTPUT_MAX 2048+1 

static char rcsid[] =  "$Id: barCode4gl.c 0.9 1995/05/08 13:48:45 mkuhn Exp $";
/*****************************************************************************
** CheckMalloc -- this function simply checks to make sure that malloc
**                does not return a NULL pointer.
**  PRECONDITIONS:  None
**  POSTCONDTIONS: a memory block of size, mem_size will be returned.
*/
static void *
CheckMalloc(mem_size)
    size_t mem_size;
{
    void *ptr;

    ptr = (void *) malloc(mem_size);

    if (ptr == NULL) {
        fprintf(stderr,
                "CheckMalloc(): No more memory available...Aborting...\n");
        exit(-1);
    }
    else {
        memset(ptr, 0, mem_size);   /* clear the memory to a known value */
        return ptr;
    }
}
/*****************************************************************************
** CheckFree --  this function simply checks to make sure that the pointer
**                is not NULL before freeing it.
**  PRECONDITIONS:  None
**  POSTCONDTIONS:  the memory pointed to by ptr will be freed if not NULL.
*/
static void
CheckFree(ptr)
    void *ptr;
{
    if (ptr != NULL) free(ptr);
    return;
}
/*****************************************************************************
** strtrim --  trim blanks from end of string
**
*/
static void
strtrim(ptr)
  char *ptr;
{
  int  len;

  len = strlen(ptr);
  ptr = ptr + len -1;
  while (len > 1 && *ptr == ' ') {*ptr = '\0'; len--; ptr--;}
  return;
}
/*****************************************************************************/
/* BarCode_Create  -- 4gl interface to the bar_code library function
**   This function takes the parameters to be passed to bar_code as
**   well as the maximum length that the caller can handle.
**   Manual Refs.: p. 20 in Bar Code Library User's manual from StrandWare
*/
int
barcode_create(numArgs)
    int numArgs;
{
    /* popped parameters */
    int  barCodeMaxLen;          /* maximum length of bar code string */
    int  barCodeType;            /* number that identifies the bar code type */
    char barCodeString[BARCODE_LEN];  /* the string to turn into a barcode */
    char barCodeText[BARCODE_LEN];    /* text to appear under barcode */
    int  barCodePrinterType;          /* number that identifies the printer */
    int  barCodeLeftOffset;     /* left margin offset in characters  */
    int  barCodeHeight;         /* height of bar code in 1/10 inches */
    int  barCodeChecksum;       /* enable(1)/disable(0)  bar code checksum */
    int  barCodeNumOfPasses;    /* overstrike print passes (non laser) */

    /* pushed(returned) parameters */
    char * barCodeOutput;     /* pointer to the output string */
    int barCodeLen;          /* the actual length of the barcode
                              ** if barCodeLen < 0 it is an error.
                              ** -1   : barCodeType not in [1-14]
                              ** -2   : length of barCodeString =0 or > 30 
                              ** -3   : barCodeText > 30
                              ** -4   : barCodePrinterType invalid
                              ** -5   : barCodeLeftOffset > 250
                              ** -6   : barCodeHeight > 20 or < 1
                              ** -7   : barCodeChecksum > 2
                              ** -8   : barCodeNumOfPasses < 1 or > 5
                              ** -100 : barCodeLen wanted to be > barCodeMaxLen
                              ** -101 : 4gl string is too big.
                              **        (NOTE: -100's are our own convention)
                              */
    FILE *fp;
    static char barCodeOutputArray[BARCODE_OUTPUT_MAX];
    /* switched to a static variable instead of mallocing because of 
    ** pushquote() bug (V 4.10.UE2) */

    /* clear so that previous stuff doesn't interfere w/ barcode routines */
    memset(barCodeOutputArray, 0, BARCODE_OUTPUT_MAX);

    if (numArgs != 9) {
        fprintf(stderr,
             "invalid number(%d) of args to BarCode4gl...aborting\n", numArgs);
        exit(-5);
    }
    popint(&barCodeNumOfPasses);
    popint(&barCodeChecksum);
    popint(&barCodeHeight);
    popint(&barCodeLeftOffset);
    popint(&barCodePrinterType);

    popvchar(barCodeText, BARCODE_LEN - 1);
    strtrim(barCodeText);              /* get rid of trailing spaces */
    
    popvchar(barCodeString, BARCODE_LEN - 1);
    strtrim(barCodeString);            /* get rid of trailing spaces */

    popint(&barCodeType);
    popint(&barCodeMaxLen);

    barCodeLen = barsize(barCodeType, barCodeString, barCodeText, 
                         barCodePrinterType, barCodeLeftOffset, barCodeHeight,
                         barCodeChecksum, barCodeNumOfPasses);

    /* check to see if requested is too big */
    if (barCodeMaxLen > BARCODE_OUTPUT_MAX - 1)
      barCodeLen = -101;
      
    /* check to see if we will overflow the 4gl return var. */
    if (barCodeLen > barCodeMaxLen)
        barCodeLen = -100;

    if (barCodeLen <= 0) {
      barCodeOutput = (char *) CheckMalloc(sizeof(char));
      *barCodeOutput = '\0';
      barCodeMaxLen = 0;
    }
    else {
/*        barCodeOutput = (char *) CheckMalloc((barCodeLen + 2) * sizeof(char)); */
        barCodeOutput = barCodeOutputArray;

        barCodeLen = bar_code(barCodeOutput, barCodeType, barCodeString,
                              barCodeText, barCodePrinterType,
                              barCodeLeftOffset, barCodeHeight,
                              barCodeChecksum, barCodeNumOfPasses);

        barCodeMaxLen = barCodeLen;

        if (barCodeLen <= 0) {
            *barCodeOutput = '\0';
            barCodeMaxLen = 0;
        }
    }

    pushint(barCodeMaxLen);
    /* pushvchar() doesn't work -- we think because of NULL bytes in 
    ** the barCodeOuput */
    /* pushvchar(barCodeOutput, barCodeMaxLen); */
    pushquote(barCodeOutput, barCodeMaxLen);

/*    CheckFree(barCodeOutput); */
    return 2;
}
/*****************************************************************************/
/* BarCode_Size    -- 4gl interface to the bar_code library function
**   This function takes the parameters to be passed to bar_code as
**   well as the maximum length that the caller can handle.
**   Manual Refs.: p. 20 in Bar Code Library User's manual from StrandWare
*/
int
barcode_size(numArgs)
    int numArgs;
{
    /* popped parameters */
    int  barCodeType;            /* number that identifies the bar code type */
    char barCodeString[BARCODE_LEN];  /* the string to turn into a barcode */
    char barCodeText[BARCODE_LEN];    /* text to appear under barcode */
    int  barCodePrinterType;          /* number that identifies the printer */
    int  barCodeLeftOffset;     /* left margin offset in characters  */
    int  barCodeHeight;         /* height of bar code in 1/10 inches */
    int  barCodeChecksum;       /* enable(1)/disable(0)  bar code checksum */
    int  barCodeNumOfPasses;    /* overstrike print passes (non laser) */
    
    /* pushed(returned) parameters */
    char * barCodeOutput;     /* pointer to the output string */
    int barCodeLen;          /* the actual length of the barcode
                              ** if barCodeLen < 0 it is an error.
                              ** -1   : barCodeType not in [1-14]
                              ** -2   : length of barCodeString =0 or > 30 
                              ** -3   : barCodeText > 30
                              ** -4   : barCodePrinterType invalid
                              ** -5   : barCodeLeftOffset > 250
                              ** -6   : barCodeHeight > 20 or < 1
                              ** -7   : barCodeChecksum > 2
                              ** -8   : barCodeNumOfPasses < 1 or > 5
                              ** -100 : barCodeLen wanted to be > barCodeMaxLen
                              **        (NOTE: -100 is our own convention)
                              */
    if (numArgs != 8) {
        fprintf(stderr,
             "invalid number(%d) of args to BarCode4gl...aborting\n", numArgs);
        exit(-5);
    }
    popint(&barCodeNumOfPasses);
    popint(&barCodeChecksum);
    popint(&barCodeHeight);
    popint(&barCodeLeftOffset);
    popint(&barCodePrinterType);

    popvchar(barCodeText, BARCODE_LEN - 1);
    strtrim(barCodeText);              /* get rid of trailing spaces */
    
    popvchar(barCodeString, BARCODE_LEN - 1);
    strtrim(barCodeString);            /* get rid of trailing spaces */

    popint(&barCodeType);

    barCodeLen = barsize(barCodeType, barCodeString, barCodeText, 
                         barCodePrinterType, barCodeLeftOffset, barCodeHeight,
                         barCodeChecksum, barCodeNumOfPasses);

    pushint(barCodeLen);

    return 2;
}
/*****************************************************************************/
/* The following functions are access/setting functions for some of the
** parameters of the barcode library.
** These are described in The Bar Code Library User's Manual on pp. 21-23.
*/
int
barcode_barwidthcount(numArgs)
    int numArgs;
{
    extern int BAR_WIDTH_COUNT;
    int newVal = 0;

    if (numArgs == 1) {
        popint(&newVal);
        if ( (newVal >= 1) && (newVal <= 6) )
          BAR_WIDTH_COUNT = newVal;
        else
          BAR_WIDTH_COUNT = 1;
    }
    retint(BAR_WIDTH_COUNT);
    return 1;
}
/*****************************************************************************/
int
barcode_dots(numArgs)
    int numArgs;
{
    extern int DOTS;
    int newVal;

    if (numArgs == 1) {
        popint(&newVal);
        if ( (newVal >= 1) && (newVal <= 6) )
          DOTS = newVal;
        else 
          DOTS = 2;
    }
    retint(DOTS);
    return 1;
}
/*****************************************************************************/
int
barcode_landscape(numArgs)
    int numArgs;
{
    extern int LANDSCAPE;
    int newVal;

    if (numArgs == 1) {
        popint(&newVal);
        LANDSCAPE = newVal;
    }
    retint(LANDSCAPE);
    return 1;
}
/*****************************************************************************/
int
barcode_cmlpi(numArgs)
    int numArgs;
{
    extern int CM_LPI;
    int newVal;

    if (numArgs == 1) {
        popint(&newVal);
        if ( (newVal >= 0) && (newVal <= 20) )
          CM_LPI = newVal;
        else
          CM_LPI = 6;
    }
    retint(CM_LPI);
    return 1;
}
/*****************************************************************************/
int
barcode_cmcpi(numArgs)
    int numArgs;
{
    extern int CM_CPI;
    int newVal;

    if (numArgs == 1) {
        popint(&newVal);
        if ( (newVal >= 2) && (newVal <= 20) )
          CM_CPI = newVal;
        else 
          CM_CPI = 10;
    }
    retint(CM_CPI);
    return 1;
}
/*****************************************************************************/
int
barcode_cmratio(numArgs)
    int numArgs;
{
    extern int CM_RATIO;
    int newVal;

    if (numArgs == 1) {
        popint(&newVal);
        if ( (newVal <= 3) && (newVal >= 1) )
          CM_RATIO = newVal;
        else
          CM_RATIO = 3;
    }
    retint(CM_RATIO);
    return 1;
}
/*****************************************************************************/
/* CM_TXTLINE left out because it was C specific.  Could not do in 4gl.
*/
/*****************************************************************************/
int
barcode_cmchecksum(numArgs)
    int numArgs;
{
    extern char CM_CHECKSUM;

    pushquote(&CM_CHECKSUM, 1);
    return 1;
}
/*****************************************************************************/
int
barcode_cmchecksum2(numArgs)
    int numArgs;
{
    extern char CM_CHECKSUM2;

    pushquote(&CM_CHECKSUM2, 1);
    return 1;
}
/*****************************************************************************/
int
barcode_cm128type(numArgs)
    int numArgs;
{
    extern int CM_128TYPE;
    int newVal;

    if (numArgs == 1) {
        popint(&newVal);
        if ( (newVal >= 0) && (newVal <= 3) )
          CM_128TYPE = newVal;
        else
          CM_128TYPE = 0;
    }
    retint(CM_128TYPE);
    return 1;
}
/*****************************************************************************/
int
barcode_cmmode128(numArgs)
    int numArgs;
{
    extern int CM_MODE128;

    retint(CM_MODE128);
    return 1;
}
/*****************************************************************************/
int
barcode_cmupcemode(numArgs)
    int numArgs;
{
    extern int CM_UPCE_MODE;
    int newVal;

    if (numArgs == 1) {
        popint(&newVal);
        CM_UPCE_MODE = newVal;
    }
    retint(CM_UPCE_MODE);
    return 1;
}
/*****************************************************************************/
int
barcode_cmnullchar(numArgs)
    int numArgs;
{
    extern unsigned char CM_NULLCHAR;
    char newVal[2];

    if (numArgs == 1) {
        popquote(newVal, 1);
        CM_NULLCHAR = newVal[0];
    }
    pushquote(&CM_NULLCHAR, 1);
    return 1;
}
