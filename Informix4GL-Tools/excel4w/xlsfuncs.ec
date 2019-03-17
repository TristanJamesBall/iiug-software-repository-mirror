/*
 *   COMPONENT_NAME     : xlsfuncs.ec
 *   AUTHOR             : WM Thum < waimengthum@hotmail.com >
 *   DATE               : 26 Dec 2006
 *   DESCRIPTION        : Excel functions for Informix 4GL.
 *
 *   These functions were developed based on Microsoft Excel File Format documentation by Daniel Rentz
 *   which is available at http://sc.openoffice.org/excelfileformat.pdf.
 *
 *   This source code is provided as is, without any support.
 */

#include "xlsfuncs.h"

#ifdef V64
   extern int __xargc;
   extern char **__xargv;
#else
   extern int fgl_argc;
   extern char **fgl_avars;
#endif

/*********************************************
strip trailing spaces from string
***********************************************/

void clipped(str)
char *str;
{
   char *blank;

   blank = str + strlen(str) - 1;
   while (*blank == ' ')  {
      *blank-- = '\0';
   }
   return;
}

/***************************************************************************
*
*  Syntax  : StackIsEmpty(stackP)
*
*  Purpose : Check whether STACK is empty
*            Uses stackElementT struct and stackT struct
*
*  Return  : Nil
*
*  Author  : WM Thum
*
*  History : Created on 28th Dec 2006.
*
***************************************************************************/
int StackIsEmpty(stackT *stackP)
{
   return stackP->top < 0;
}

/***************************************************************************
*
*  Syntax  : StackIsFull(stackP)
*
*  Purpose : Check whether STACK is full
*            Uses stackElementT struct and stackT struct
*
*  Return  : Nil
*
*  Author  : WM Thum
*
*  History : Created on 28th Dec 2006.
*
***************************************************************************/
int StackIsFull(stackT *stackP)
{
  return stackP->top >= stackP->maxSize - 1;
}

/***************************************************************************
*
*  Syntax  : StackInit(stackP, maxSize)
*
*  Purpose : Initialize STACK for stack operations
*            Uses stackElementT struct and stackT struct
*
*  Return  : Nil
*
*  Author  : WM Thum
*
*  History : Created on 28th Dec 2006.
*
***************************************************************************/
void StackInit(stackT *stackP, int maxSize)
{
   stackElementT *newContents;

   /* Allocate a new array to hold the contents. */

   newContents = (stackElementT *)malloc(sizeof(stackElementT) * maxSize);

   if (newContents == NULL) {
      fprintf(stderr, "StackInit: Insufficient memory to initialize stack.\n");
      exit(1);
   }

   stackP->contents = newContents;
   stackP->maxSize = maxSize;
   stackP->top = -1;  /* I.e., empty */
}

/***************************************************************************
*
*  Syntax  : StackDestroy(stackP)
*
*  Purpose : Free memory used by STACK 
*            Uses stackElementT struct and stackT struct
*
*  Return  : Nil
*
*  Author  : WM Thum
*
*  History : Created on 28th Dec 2006.
*
***************************************************************************/
void StackDestroy(stackT *stackP)
{
   /* Get rid of array. */
   free(stackP->contents);

   stackP->contents = NULL;
   stackP->maxSize = 0;
   stackP->top = -1;  /* I.e., empty */
}

/***************************************************************************
*
*  Syntax  : StackPush(stackP, element)
*
*  Purpose : Push stack element into STACK 
*            Uses stackElementT struct and stackT struct
*
*  Return  : Nil
*
*  Author  : WM Thum
*
*  History : Created on 28th Dec 2006.
*
***************************************************************************/
void StackPush(stackT *stackP, stackElementT element)
{
   if (StackIsFull(stackP)) {
      fprintf(stderr, "StackPush: Can't push element on stack: stack is full.\n");
      exit(1);
   }

   /* Put information in array; update top. */

   stackP->contents[++stackP->top] = element;
}

/***************************************************************************
*
*  Syntax  : StackPop(stackP)
*
*  Purpose : Pop stack element from STACK 
*            Uses stackElementT struct and stackT struct
*
*  Return  : Nil
*
*  Author  : WM Thum
*
*  History : Created on 28th Dec 2006.
*
***************************************************************************/
stackElementT StackPop(stackT *stackP)
{
   if (StackIsEmpty(stackP)) {
      fprintf(stderr, "StackPop: Can't pop element from stack: stack is empty.\n");
      exit(1);
   }

   return stackP->contents[stackP->top--];
}

/******************************************************************************
  FUNCTION: SwapEndian
  PURPOSE: Swap the byte order of a structure
  EXAMPLE: float F=123.456;; SWAP_FLOAT(F);
******************************************************************************/

void *SwapEndian(void* Addr, const int Nb) {
   char Swapped[16];
   switch (Nb) {
      case 2: Swapped[0]=*((char*)Addr+1);
         Swapped[1]=*((char*)Addr  );
         break;
      case 4: Swapped[0]=*((char*)Addr+3);
         Swapped[1]=*((char*)Addr+2);
         Swapped[2]=*((char*)Addr+1);
         Swapped[3]=*((char*)Addr  );
         break;
      case 8: Swapped[0]=*((char*)Addr+7);
         Swapped[1]=*((char*)Addr+6);
         Swapped[2]=*((char*)Addr+5);
         Swapped[3]=*((char*)Addr+4);
         Swapped[4]=*((char*)Addr+3);
         Swapped[5]=*((char*)Addr+2);
         Swapped[6]=*((char*)Addr+1);
         Swapped[7]=*((char*)Addr  );
         break;
      case 16:Swapped[0]=*((char*)Addr+15);
         Swapped[1]=*((char*)Addr+14);
         Swapped[2]=*((char*)Addr+13);
         Swapped[3]=*((char*)Addr+12);
         Swapped[4]=*((char*)Addr+11);
         Swapped[5]=*((char*)Addr+10);
         Swapped[6]=*((char*)Addr+9);
         Swapped[7]=*((char*)Addr+8);
         Swapped[8]=*((char*)Addr+7);
         Swapped[9]=*((char*)Addr+6);
         Swapped[10]=*((char*)Addr+5);
         Swapped[11]=*((char*)Addr+4);
         Swapped[12]=*((char*)Addr+3);
         Swapped[13]=*((char*)Addr+2);
         Swapped[14]=*((char*)Addr+1);
         Swapped[15]=*((char*)Addr  );
         break;
   }
   return (void*)Swapped;
}

/***************************************************************************
*
*  Syntax  : BIFFRECORD(FILE *handle, short opcode, short length, char *data)
*            handle = a valid file stream previously opened for writing
*            opcode = EXCEL BIFF opcode
*            length = data length for the EXCEL BIFF opcode
*            data   = data string
*
*  Purpose : Writes EXCEL BIFF records to output stream
*
*  Return  : errcode
*            errcode    = 0 for success, else for failed
*
*  Author  : WM Thum
*
*  History : Created on 22th Dec 2006.
*
***************************************************************************/
int BIFFRECORD(FILE *handle, short opcode, short length, char *data)
{
   short swaplength;
   short errcode = 0;
   
   swaplength = length;
   SWAP_SHORT(opcode);
   SWAP_SHORT(swaplength);
   
   fwrite(&opcode, sizeof(opcode), 1, handle);
   if (ferror(handle)) errcode = 1;
    
   fwrite(&swaplength, sizeof(swaplength), 1, handle);
   if (ferror(handle)) errcode = 1;

   fwrite(data, length, 1, handle);
      
   if (ferror(handle)) errcode = 1;
   
   return errcode;
}

/***************************************************************************
*
*  Syntax  : getbiffdatalen(short opcode, short length)
*            opcode = EXCEL BIFF opcode
*            length = data length for the EXCEL BIFF opcode
*
*  Purpose : Return the data length
*
*  Return  : integer data length
*
*  Author  : WM Thum
*
*  History : Created on 24th Dec 2006.
*
***************************************************************************/
int getbiffdatalen(short opcode, short length)
{
   return ((int)sizeof(opcode) + (int)sizeof(length) + (int)length);
}

/***************************************************************************
*
*  Syntax  : assignvalue(data, value, length)
*            data   = string variable to populate ascii code from value
*            length = sizeof value
*
*  Purpose : Populate char string with ascii code from value
*
*  Return  : NIL
*
*  Author  : WM Thum
*
*  History : Created on 29th Dec 2006.
*
***************************************************************************/
void assignvalue(char *data, unsigned long value, int length)
{
   
   unsigned int c = 0;
   int i = 0;

   for (i = 0; i < length; i++)
   {
      c = ((value >> (i * 8)) & 0x000000FF);
      sprintf(&data[0x00 + i], "%c", c);
   }
   return;
}

/***************************************************************************
*
*  Syntax  : copybyte(longvalue, dblvalue)
*            longvalue = target long value to copy to
*            dblvalue  = source double value to copy from
*
*  Purpose : Copy double to long byte-by-byte
*
*  Return  : NIL
*
*  Author  : WM Thum
*
*  History : Created on 30th Dec 2006.
*
***************************************************************************/
void copybyte(void *longvalue, void *dblvalue)
{
unsigned char *ptrd;
unsigned char *ptrs;
short i;
   
   ptrd = longvalue;
   ptrs = dblvalue;
   for (i = 0; i < sizeof(dblvalue); i++)
   {
     ptrd[i] = ptrs[i];
     /*printf("copybyte %d - value = %d\n", i, ptrs[i]);*/
   }
}

/***************************************************************************
*
*  Syntax  : getbiffoccurs(FILE *handle, short opcode, int n, int ncount, int npos, int nopcode, int nreclen, int nfilesize)
*            handle    = the BIFF file stream to search for opcode
*            opcode    = the opcode to search for
*            n         = the nth occurence of opcode to search for
*                        (set to 0 to search for last occurence)
*            ncount    = actual nth occurence found. (could be less than or equal n)
*                        0 if not found
*            npos      = position of the nth occurence found (or last read record if ncount = 0)
*            nopcode   = opcode of the nth occurence found (or last read record if ncount = 0)
*            nreclen   = record length of the nth occurence found (or last read record if ncount = 0)
*            nfilesize = total file size 
*
*  Purpose : Search BIFF file stream for particular opcode record.
*            Result is populated in ncount and npos.
*
*  Return  : errcode
*            errcode    = 0 for success, else for failed
*
*  Author  : WM Thum
*
*  History : Created on 30th Dec 2006.
*
***************************************************************************/
int getbiffoccurs(FILE *handle, unsigned short opcode, unsigned short length, int n, int *ncount, int *npos, int *nopcode, int *nreclen, int *nfilesize)
{
int errcode = 1;
int wssize  = 0;
int nitems  = 0;
unsigned short rdopcode = 0;
unsigned short rdlength = 0;

   *ncount    = 0;
   *npos      = 0;
   *nopcode   = 0;
   *nreclen   = 0;
   *nfilesize = 0;
   
#ifdef DEBUG
   printf("<< Entering getbiffoccurs >>\n");
   printf("Seeking opcode = %d\n", opcode);
#endif

   fseek(handle, 0, SEEK_END);
   if (ferror(handle))
   {
      return errcode;
   }

   wssize = ftell(handle);
   *nfilesize = wssize;
   
   fseek(handle, 0, SEEK_SET);
   
   while (!feof(handle))
   {
      nitems = fread(&rdopcode, sizeof(rdopcode), 1, handle);
      nitems = fread(&rdlength, sizeof(rdlength), 1, handle);
      SWAP_SHORT(rdopcode);
      SWAP_SHORT(rdlength);

      nitems = ftell(handle);

      if (*ncount > 0)
      {
         if (rdopcode != opcode)
            break;
      }
      
      if (rdopcode == opcode)
      {
         *ncount = *ncount + 1;
      }
      
      *nopcode = rdopcode;
      *npos = nitems - sizeof(rdlength) - sizeof(rdopcode);
      *nreclen = rdlength;

#ifdef DEBUG
      /*printf("opcode, length, ncount, npos, nreclen, nfilesize = %d %d %d %d %d %d\n", rdopcode, rdlength, *ncount, *npos, *nreclen, *nfilesize);*/
#endif

      if ((nitems + rdlength >= wssize) || ( (n > 0) && (*ncount == n)))
         break;
      
      fseek(handle, rdlength, SEEK_CUR);
   }
   fseek(handle, 0, SEEK_END);

#ifdef DEBUG
   printf("<< Exiting getbiffoccurs >>\n\n");
#endif
   
   return 0;   
}

/***************************************************************************
*
*  Syntax  : getrowcol(token, row, col)
*
*  Purpose : Return token 
*
*  Return  : error status
*
*  Author  : WM Thum
*
*  History : Created on 28th Dec 2006.
*
***************************************************************************/
int getrowcol(char *token, short *row, short *arow, short *col, short *acol)
{
int  errcode = 1;
short i, j, k;
char crow[8];
char ccol[8];

#ifdef DEBUG
   printf("<< Entering getrowcol >>\n");
#endif

   memset(crow, 0, sizeof(crow));
   memset(ccol, 0, sizeof(ccol));
  
   if ((strncasecmp(token, "R", 1) == 0) || (strncasecmp(token, "$R", 2) == 0))
   {
      *row  = -1;
      *col  = -1;

      if (strncasecmp(token, "$R", 2) == 0)
      {
         /* Absolute */
         *arow = 0;
      }
      else
      {
         /* Relative */
         *arow = 1;
      }
      
      j = 0;
      for (i = 1; i < strlen(token); i++)
      {
         if ((*arow == 0) && (i == 1))
            i = 2;
            
         if ((isdigit(token[i])) && (j < sizeof(crow)))
            crow[j++] = token[i];
         else
            break;
      }
      
      if ((i != strlen(token) - 1) && ((strncasecmp(&token[i], "C", 1) == 0) || \
          (strncasecmp(&token[i], "$C", 2) == 0)))
      {
         if (strncasecmp(&token[i], "$C", 2) == 0)
         {
            /* Absolute */
            *acol = 0;
         }
         else
         {
            /* Relative */
            *acol = 1;
         }
         k = 0;
         /* continue to get column info */
         for (j = i + 1; j < strlen(token); j++)
         {
            if ((*acol == 0) && (j == i + 1))
                j = i + 2;

            if ((isdigit(token[j])) && (k < sizeof(ccol)))
               ccol[k++] = token[j];
            else
               break;
         }

         if (j == strlen(token))
         {
            *row = atoi(crow);
            if (!(((*row == 0) && (errno == EINVAL)) || (*row < 0) || (*row > 16384)))
            {
               *col = atoi(ccol);
               if (!(((*col == 0) && (errno == EINVAL)) || (*col < 0) || (*col > 256)))
               {
                  if ((*row >= 1) && (*row <= 16384) && (*col >= 1) && (*col <= 256))
                  {
                     /* Set to 1 based */
                     *row = *row - 1;
                     *col = *col - 1;
                     return 0;
                  }
                  else
                     return 1;
               }
            }
         }
      }
   }
   
#ifdef DEBUG
   printf("<< Exiting getrowcol >>\n\n");
#endif

   return errcode;
}

/***************************************************************************
*
*  Syntax  : gettoken(token, element)
*
*  Purpose : Return token 
*
*  Return  : error status
*
*  Author  : WM Thum
*
*  History : Created on 28th Dec 2006.
*
***************************************************************************/
int gettoken(char *token, stackElementT *element)
{
unsigned short  shortvalue;
char   fcell[10];
short  frow, fcol;
short  afrow, afcol;
char   tcell[10];
short  trow, tcol;
short  atrow, atcol;
short  numtype;
short  errcode = 0;
short  i, j, k;
int    intvalue;
double dblvalue;

#ifdef DEBUG
   printf("<< Entering gettoken >>\n");
#endif

   clipped(token);

   element->length = -1;
   memset(element->data, 0, sizeof(element->data));

   if (strcasecmp(token, "+") == 0)
   {
      element->data[0x00] = tAdd;
      element->length     = 1;
      return 0;
   }
   if (strcasecmp(token, "-") == 0)
   {
      element->data[0x00] = tSub;
      element->length     = 1;
      return 0;
   }
   if (strcasecmp(token, "*") == 0)
   {
      element->data[0x00] = tMul;
      element->length     = 1;
      return 0;
   }
   if (strcasecmp(token, "/") == 0)
   {
      element->data[0x00] = tDiv;
      element->length     = 1;
      return 0;
   }
   if (strcasecmp(token, "^") == 0)
   {
      element->data[0x00] = tPower;
      element->length     = 1;
      return 0;
   }
   if (strcasecmp(token, "&") == 0)
   {
      element->data[0x00] = tConcat;
      element->length     = 1;
      return 0;
   }
   if (strcasecmp(token, "<=") == 0)
   {
      element->data[0x00] = tLE;
      element->length     = 1;
      return 0;
   }
   if (strcasecmp(token, "<") == 0)
   {
      element->data[0x00] = tLT;
      element->length     = 1;
      return 0;
   }
   if (strcasecmp(token, "=") == 0)
   {
      element->data[0x00] = tEQ;
      element->length     = 1;
      return 0;
   }
   if (strcasecmp(token, ">") == 0)
   {
      element->data[0x00] = tGT;
      element->length     = 1;
      return 0;
   }
   if (strcasecmp(token, ">=") == 0)
   {
      element->data[0x00] = tGE;
      element->length     = 1;
      return 0;
   }
   
   if (strcasecmp(token, "<>") == 0)
   {
      element->data[0x00] = tNE;
      element->length     = 1;
      return 0;
   }

   if (strcasecmp(token, ",") == 0)
   {
      element->data[0x00] = ',';
      element->length     = 1;
      return 0;
   }

   if (strcasecmp(token, "(") == 0)
   {
      element->data[0x00] = '(';
      element->length     = 1;
      return 0;
   }

   if (strcasecmp(token, ")") == 0)
   {
      element->data[0x00] = tParen;
      element->length     = 1;
      return 0;
   }

   /**************************/
   /* Put all functions here */
   /**************************/

   XLSCHECKFUNC("COUNT(",       tFuncCOUNT,       0, 30)
   XLSCHECKFUNC("IF(",          tFuncIF,          2,  3)
   XLSCHECKFUNC("ISNA(",        tFuncISNA,        1,  1)
   XLSCHECKFUNC("ISERROR(",     tFuncISERROR,     1,  1)
   /* Exclude SUM as it can also be ATTR if contain only 1 argument */
   if (strcasecmp(token, "SUM(") == 0)
   {
      element->data[0x00] = tAttr;
      element->data[0x01] = tAttrSum;
      element->data[0x02] = 0x75;
      element->data[0x03] = 0xA2;
      element->length     = 4;
      return 0;
   }
   XLSCHECKFUNC("AVERAGE(",     tFuncAVERAGE,     1, 30)
   XLSCHECKFUNC("MIN(",         tFuncMIN,         1, 30)
   XLSCHECKFUNC("MAX(",         tFuncMAX,         1, 30)
   XLSCHECKFUNC("ROW(",         tFuncROW,         0,  1)
   XLSCHECKFUNC("COLUMN(",      tFuncCOLUMN,      0,  1)
   XLSCHECKFUNC("NPV(",         tFuncNPV,         2, 30)
   XLSCHECKFUNC("STDEV(",       tFuncSTDEV,       1, 30)
   XLSCHECKFUNC("DOLLAR(",      tFuncDOLLAR,      1,  2)
   XLSCHECKFUNC("FIXED(",       tFuncFIXED,       2,  2)
   XLSCHECKFUNC("SIN(",         tFuncSIN,         1,  1)
   XLSCHECKFUNC("COS(",         tFuncCOS,         1,  1)
   XLSCHECKFUNC("TAN(",         tFuncTAN,         1,  1)
   XLSCHECKFUNC("ARCTAN(",      tFuncARCTAN,      1,  1)
   XLSCHECKFUNC("SQRT(",        tFuncSQRT,        1,  1)
   XLSCHECKFUNC("EXP(",         tFuncEXP,         1,  1)
   XLSCHECKFUNC("LN(",          tFuncLN,          1,  1)
   XLSCHECKFUNC("LOG10(",       tFuncLOG10,       1,  1)
   XLSCHECKFUNC("ABS(",         tFuncABS,         1,  1)
   XLSCHECKFUNC("INT(",         tFuncINT,         1,  1)
   XLSCHECKFUNC("SIGN(",        tFuncSIGN,        1,  1)
   XLSCHECKFUNC("ROUND(",       tFuncROUND,       2,  2)
   XLSCHECKFUNC("LOOKUP(",      tFuncLOOKUP,      2,  3)
   /*XLSCHECKFUNC("INDEX(",       tFuncINDEX,       2,  4) => Need testing */
   XLSCHECKFUNC("REPT(",        tFuncREPT,        2,  2)
   XLSCHECKFUNC("MID(",         tFuncMID,         3,  3)
   XLSCHECKFUNC("LEN(",         tFuncLEN,         1,  1)
   XLSCHECKFUNC("VALUE(",       tFuncVALUE,       1,  1)
   XLSCHECKFUNC("AND(",         tFuncAND,         1, 30)
   XLSCHECKFUNC("OR(",          tFuncOR,          1, 30)
   XLSCHECKFUNC("NOT(",         tFuncNOT,         1,  1)
   XLSCHECKFUNC("MOD(",         tFuncMOD,         2,  2)
   XLSCHECKFUNC("DCOUNT(",      tFuncDCOUNT,      3,  3)
   XLSCHECKFUNC("DSUM(",        tFuncDSUM,        3,  3)
   XLSCHECKFUNC("DAVERAGE(",    tFuncDAVERAGE,    3,  3)
   XLSCHECKFUNC("DMIN(",        tFuncDMIN,        3,  3)
   XLSCHECKFUNC("DMAX(",        tFuncDMAX,        3,  3)
   XLSCHECKFUNC("DSTDEV(",      tFuncDSTDEV,      3,  3)
   XLSCHECKFUNC("VAR(",         tFuncVAR,         1, 30)
   XLSCHECKFUNC("DVAR(",        tFuncDVAR,        3,  3)
   XLSCHECKFUNC("TEXT(",        tFuncTEXT,        2,  2)
   /*XLSCHECKFUNC("LINEST(",      tFuncLINEST,      1,  2) ==> Need testing */
   /*XLSCHECKFUNC("TREND(",       tFuncTREND,       1,  3)*/
   /*XLSCHECKFUNC("LOGEST(",      tFuncLOGEST,      1,  2)*/
   /*XLSCHECKFUNC("GROWTH(",      tFuncGROWTH,      1,  3)*/
   XLSCHECKFUNC("PV(",          tFuncPV,          3,  5)
   XLSCHECKFUNC("FV(",          tFuncFV,          3,  5)
   XLSCHECKFUNC("NPER(",        tFuncNPER,        3,  5)
   XLSCHECKFUNC("PMT(",         tFuncPMT,         3,  5)
   XLSCHECKFUNC("RATE(",        tFuncRATE,        3,  6)
   XLSCHECKFUNC("MIRR(",        tFuncMIRR,        3,  3)
   XLSCHECKFUNC("IRR(",         tFuncIRR,         1,  2)
   XLSCHECKFUNC("MATCH(",       tFuncMATCH,       2,  3)
   XLSCHECKFUNC("DATE(",        tFuncDATE,        3,  3)
   XLSCHECKFUNC("TIME(",        tFuncTIME,        3,  3)
   XLSCHECKFUNC("DAY(",         tFuncDAY,         1,  1)
   XLSCHECKFUNC("MONTH(",       tFuncMONTH,       1,  1)
   XLSCHECKFUNC("YEAR(",        tFuncYEAR,        1,  1)
   XLSCHECKFUNC("WEEKDAY(",     tFuncWEEKDAY,     1,  1)
   XLSCHECKFUNC("HOUR(",        tFuncHOUR,        1,  1)
   XLSCHECKFUNC("MINUTE(",      tFuncMINUTE,      1,  1)
   XLSCHECKFUNC("SECOND(",      tFuncSECOND,      1,  1)
   XLSCHECKFUNC("AREAS(",       tFuncAREAS,       1,  1)
   XLSCHECKFUNC("ROWS(",        tFuncROWS,        1,  1)
   XLSCHECKFUNC("COLUMNS(",     tFuncCOLUMNS,     1,  1)
   XLSCHECKFUNC("OFFSET(",      tFuncOFFSET,      3,  5)
   XLSCHECKFUNC("SEARCH(",      tFuncSEARCH,      2,  3)
   XLSCHECKFUNC("TRANSPOSE(",   tFuncTRANSPOSE,   1,  1)
   XLSCHECKFUNC("TYPE(",        tFuncTYPE,        1,  1)
   XLSCHECKFUNC("ATAN2(",       tFuncATAN2,       2,  2)
   XLSCHECKFUNC("ASIN(",        tFuncASIN,        1,  1)
   XLSCHECKFUNC("ACOS(",        tFuncACOS,        1,  1)

   /*
   XLSCHECKFUNC("HLOOKUP(",     tFuncHLOOKUP,     3,  3)
   XLSCHECKFUNC("VLOOKUP(",     tFuncVLOOKUP,     3,  3)
   XLSCHECKFUNC("ISREF(",       tFuncISREF,       1,  1)
   XLSCHECKFUNC("LOG(",         tFuncLOG,         1,  2)
   XLSCHECKFUNC("CHAR(",        tFuncCHAR,        1,  1)
   XLSCHECKFUNC("LOWER(",       tFuncLOWER,       1,  1)
   XLSCHECKFUNC("UPPER(",       tFuncUPPER,       1,  1)
   XLSCHECKFUNC("PROPER(",      tFuncPROPER,      1,  1)
   XLSCHECKFUNC("LEFT(",        tFuncLEFT,        1,  2)
   XLSCHECKFUNC("RIGHT(",       tFuncRIGHT,       1,  2)
   XLSCHECKFUNC("EXACT(",       tFuncEXACT,       2,  2)
   XLSCHECKFUNC("TRIM(",        tFuncTRIM,        1,  1)
   XLSCHECKFUNC("REPLACE(",     tFuncREPLACE,     4,  4)
   XLSCHECKFUNC("SUBSTITUTE(",  tFuncSUBSTITUTE,  3,  4)
   XLSCHECKFUNC("CODE(",        tFuncCODE,        1,  1)
   */
   XLSCHECKFUNC("FIND(",        tFuncFIND,        1,  1)
   XLSCHECKFUNC("CELL(",        tFuncCELL,        1,  2)
   XLSCHECKFUNC("ISERR(",       tFuncISERR,       1,  1)
   XLSCHECKFUNC("ISTEXT(",      tFuncISTEXT,      1,  1)
   XLSCHECKFUNC("ISNUMBER(",    tFuncISNUMBER,    1,  1)
   XLSCHECKFUNC("ISBLANK(",     tFuncISBLANK,     1,  1)
   XLSCHECKFUNC("T(",           tFuncT,           1,  1)
   XLSCHECKFUNC("N(",           tFuncN,           1,  1)
   XLSCHECKFUNC("DATEVALUE(",   tFuncDATEVALUE,   1,  1)
   XLSCHECKFUNC("TIMEVALUE(",   tFuncTIMEVALUE,   1,  1)
   XLSCHECKFUNC("SLN(",         tFuncSLN,         3,  3)
   XLSCHECKFUNC("SYD(",         tFuncSYD,         4,  4)
   XLSCHECKFUNC("DDB(",         tFuncDDB,         4,  5)
   /*XLSCHECKFUNC("INDIRECT(",    tFuncINDIRECT,    1,  2)*/
   XLSCHECKFUNC("CLEAN(",       tFuncCLEAN,       1,  1)
   XLSCHECKFUNC("MDETERM(",     tFuncMDETERM,     1,  1)
   /*XLSCHECKFUNC("MINVERSE(",    tFuncMINVERSE,    1,  1)
   XLSCHECKFUNC("MMULT(",       tFuncMMULT,       2,  2)*/
   XLSCHECKFUNC("IPMT(",        tFuncIPMT,        4,  6)
   XLSCHECKFUNC("PPMT(",        tFuncPPMT,        4,  6)
   XLSCHECKFUNC("COUNTA(",      tFuncCOUNTA,      0, 30)
   XLSCHECKFUNC("PRODUCT(",     tFuncPRODUCT,     0, 30)
   XLSCHECKFUNC("FACT(",        tFuncFACT,        1,  1)
   XLSCHECKFUNC("DPRODUCT(",    tFuncDPRODUCT,    3,  3)


   /**************************/
   /* Put all constants here */
   /**************************/

   XLSCHECKFUNC("NA()",         tFuncNA,          0,  0)
   XLSCHECKFUNC("PI()",         tFuncPI,          0,  0)
   XLSCHECKFUNC("TRUE()",       tFuncTRUE,        0,  0)
   XLSCHECKFUNC("FALSE()",      tFuncFALSE,       0,  0)
   XLSCHECKFUNC("RAND()",       tFuncRAND,        0,  0)
   XLSCHECKFUNC("NOW()",        tFuncNOW,         0,  0)

   /* Check for string constant */
   i = strlen(token);
   if (i > 1)
   {
      if (((token[0x00] == 0x22 || token[0x00] == 0x27)) && \
          ((token[i - 1] == 0x22 || token[i - 1] == 0x27)))
      {
         element->data[0x00] = tStr;
         element->data[0x01] = i - 2;
         for (j = 1; j < strlen(token) - 1; j++)
         {
            element->data[0x01+j] = token[j];
         }
         element->length     = i;
         return 0;
      }
   }
  
   if (strcasecmp(token, "TRUE") == 0)
   {
      element->data[0x00] = tBool;
      element->data[0x01] = 0x01;
      element->length     = 2;
      return 0;
   }

   if (strcasecmp(token, "FALSE") == 0)
   {
      element->data[0x00] = tBool;
      element->data[0x01] = 0x00;
      element->length     = 2;
      return 0;
   }

   /* Check for reference cell or range */
   if ((strncasecmp(token, "R", 1) == 0) || (strncasecmp(token, "$R", 2) == 0))
   {
      j = 0; /* count how many occurence of ':' */
      k = 0; /* keep 1st position of ':' if found */
      for (i = 0; i < strlen(token); i++)
      {
          if (token[i] == ':')
          {
             k = i;
             j++;
          }
      }
      
      if (j == 0)
      {
          /*** Reference cell ***/
          /*
             0, 2 - Index to row or row offset with relative flags (see below)
             2, 1 - Index to column (0...255) or column offset (-128...127)
             
             Relative flags
             ================================================================
             0x3FFF -  Index to row (0...16383) or row offset (-8192...8191)
             0x4000 -  0 = Absolute column index; 1 = Relative column index, or column offset
             0x8000 -  0 = Absolute row index   ; 1 = Relative row index, or row offset
          */
          memset(&fcell, 0, sizeof(fcell));
          strcpy(fcell, &token[0]);
          errcode = getrowcol(fcell, &frow, &afrow, &fcol, &afcol);
          
          if (errcode == 0)
          {
             frow = (frow & 0x3FFF);
             if (afrow == 1)
                frow = frow | 0x8000;
             if (afcol == 1)
                frow = frow | 0x4000;
             fcol = (fcol & 0xFF);
             
             element->data[0x00] = tRefV;
             SWAP_SHORT(frow);
             copybyte(&element->data[0x01], &frow);
             element->data[0x03] = fcol;
             element->length = 0x04;
             return 0;             
          }

      }

      if (j == 1)
      {
          /* Range */
          /*
             0, 2 - Index to first row or offset of first row with relative flags (see below)
             2, 2 - Index to last row or offset of last row with relative flags (see below)
             4, 1 - Index to first column (0...255) or offset of first column (-128...127)
             5, 1 - Index to last column (0...255) or offset of last column (-128...127)
             
             Relative flags
             ================================================================
             0x3FFF -  Index to row (0...16383) or row offset (-8192...8191)
             0x4000 -  0 = Absolute column index; 1 = Relative column index, or column offset
             0x8000 -  0 = Absolute row index   ; 1 = Relative row index, or row offset
          */
          memset(&fcell, 0, sizeof(fcell));
          memset(&tcell, 0, sizeof(tcell));
          strncpy(fcell, &token[0], k);
          strncpy(tcell, &token[k + 1], strlen(token) - k);
          
          errcode = getrowcol(fcell, &frow, &afrow, &fcol, &afcol);
          errcode+= getrowcol(tcell, &trow, &atrow, &tcol, &atcol);

          if (errcode == 0)
          {
             frow = (frow & 0x3FFF);
             if (afrow == 1)
                frow = frow | 0x8000;
             if (afcol == 1)
                frow = frow | 0x4000;
             fcol = (fcol & 0xFF);
             
             trow = (trow & 0x3FFF);
             if (atrow == 1)
                trow = trow | 0x8000;
             if (atcol == 1)
                trow = trow | 0x4000;
             tcol = (tcol & 0xFF);

             /*
             if ((atrow == 0) && (atcol == 0))
                element->data[0x00] = tAreaV;
             else
                element->data[0x00] = tAreaR;
             */
             element->data[0x00] = tAreaR;
             SWAP_SHORT(frow);
             copybyte(&element->data[0x01], &frow);
             SWAP_SHORT(trow);
             copybyte(&element->data[0x03], &trow);
             element->data[0x05] = fcol;
             element->data[0x06] = tcol;
             element->length = 0x07;
             
             return 0;             
          }          

      }
   }
      
   /* Check for integer and number */
   numtype = 0;
   intvalue = atoi(token);
   if (((intvalue == 0) && (errno == EINVAL)) || (intvalue < 0) || (intvalue > 65535))
   {
      dblvalue = atof(token);
      if ((dblvalue == 0) && (errno == EINVAL))
      {
         /* Not a valid number, check for others */
         ;
      }
      else
      {
         numtype = 2;   /* Indicate double */
         element->data[0x00] = tNumber;
         SWAP_DOUBLE(dblvalue);
         copybyte(&element->data[0x01], &dblvalue);
         element->length = 0x01 + sizeof(dblvalue);
         return 0;
      }
   }
   else
   {
      numtype = 1;      /* Indicate INTEGER */
      shortvalue = intvalue;
      element->data[0x00] = tInt;
      SWAP_SHORT(shortvalue);
      copybyte(&element->data[0x01], &shortvalue);
      element->length = 0x01 + sizeof(shortvalue);
      return 0;
   }
      
#ifdef DEBUG
   printf("<< Exiting gettoken >>\n\n");
#endif

   return 1;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wbcreate(filename) returning errcode, wbhandle
*            filename = the EXCEL 4.0W WORKBOOK to create
*
*  Purpose : Create new EXCEL 4.0W WORKBOOK
*
*  Return  : errcode, wbhandle
*            errcode    = 0 for success, else for failed
*            wbhandle   = the handle to the WORKBOOK created, to be used
*                         for subsequent operations
*
*  Author  : WM Thum
*
*  History : Created on 22th Dec 2006.
*
***************************************************************************/
int fgl_xls4w_wbcreate(nargs)
int nargs;
{
   short  errcode = 0;
   char   filename[FILENAME_MAX];
   FILE   *handle;
   long   filehandle = 0;
   //unsigned long lhandle = 0;
   char   XLS4W_DATA[256];
   int    i, j;
   static char *null_st = "";  /* pointer to a null string, as opposed to */
   struct passwd *pwentry;     /* pointer to a passwd entry */
   struct biffvar
   {
      short length;
      char  string[256];
   };
   
   struct biffvar biffdata;
   
   if (nargs != 1)  {
      fprintf(stderr, "fgl_xls4w_wbcreate: wrong number of arguments\n");
      exit(1);
   }

   popquote(filename,sizeof(filename)-1);
   clipped(filename);

   if(!(handle = fopen(filename,"wb")))
   {
      errcode = -1;
      retshort(errcode);
      retlong(filehandle);
      return 2;
   }

   memset(XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c", 0x00, 0x04, 0x00, 0x01, 0xF3, 0x27);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_BOF, XLS4W_DATA);

   /*   Get passwd entry for real uid   */
   if ( ( pwentry = getpwuid ( getuid() ) ) == (struct passwd *)NULL )
   {
      pwentry->pw_name = null_st;
   }
   strcpy(biffdata.string, pwentry->pw_name);
   clipped(biffdata.string);
      
   if ( ( pwentry = getpwnam ( biffdata.string )) == (struct passwd *)NULL )
   {
      strcpy(biffdata.string,"");
   }
   else
   {
      strcpy(biffdata.string, pwentry->pw_gecos);
   }
   clipped(biffdata.string);
   biffdata.length = strlen(biffdata.string);

   if (biffdata.length > (0x70 - 0x01))
      biffdata.length = 0x70 - 0x01;

   /*
   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x0B, 0x57, 0x61, 0x69, 0x4D, 0x65, 0x6E, 0x67, 0x54, 0x68);
   sprintf(&XLS4W_DATA[0x0A], "%c%c%c%c%c%c%c%c%c%c", 0x75, 0x6D, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20);
   sprintf(&XLS4W_DATA[0x14], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20);
   sprintf(&XLS4W_DATA[0x1E], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20);
   sprintf(&XLS4W_DATA[0x28], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20);
   sprintf(&XLS4W_DATA[0x32], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20);
   sprintf(&XLS4W_DATA[0x3C], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20);
   sprintf(&XLS4W_DATA[0x46], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20);
   sprintf(&XLS4W_DATA[0x50], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20);
   sprintf(&XLS4W_DATA[0x5A], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20);
   sprintf(&XLS4W_DATA[0x64], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20);
   sprintf(&XLS4W_DATA[0x6E], "%c%c", 0x20, 0x20);
   */
   sprintf(&XLS4W_DATA[0x00], "%c", biffdata.length);
   for (i = 0; i < biffdata.length; i++)
      sprintf(&XLS4W_DATA[0x01 + i], "%c", biffdata.string[i]);
   for (i = 0; i < 0x70 - biffdata.length - 1; i++)
      sprintf(&XLS4W_DATA[0x01 + biffdata.length + i], "%c", 0x20);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_WRITEACCESS, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0xA8, 0x03);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_CODEPAGE, XLS4W_DATA);

   filehandle = (long)handle;
   //lhandle = handle;
   //printf("handle            = %ld\n", handle);
   //printf("filehandle before = %ld\n", filehandle);

#ifdef V64
   if (filehandle <= (-1*pow(2,31)-1))
      /*** OK, this is what we expect for 64 bit ***/
      filehandle = filehandle + pow(2,31) - 1;
   else
   {
      fprintf(stderr,"fgl_xls4w_wbcreate: range problem\n");
      exit(1);
   }
#endif
   //printf("filehandle after  = %ld\n", filehandle);
   //printf("lhandle           = %ld\n", lhandle);

   retshort(errcode);
   retlong(filehandle);
   return 2;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wsnew(worksheetname) returning errcode, wshandle
*            worksheetname = the new EXCEL 4.0W worksheet to create
*
*  Purpose : Create new EXCEL BIFF 4.0W worksheet
*
*  Return  : errcode, wbhandle
*            errcode    = 0 for success, else for failed
*            wshandle   = the handle to the worksheet created, to be used
*                         for subsequent operations
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 22th Dec 2006.
*
***************************************************************************/
int fgl_xls4w_wsnew(nargs)
int nargs;
{
   short  errcode = 0;
   char   worksheetname[32];   /* Max of 31 chars as supported by Excel 2000 */
   FILE   *handle;
   int    wsnamelen = 0;
   long   filehandle = 0;
   char   XLS4W_DATA[256];
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wsnew >>\n");
#endif

   if (nargs != 1)  {
      fprintf(stderr, "fgl_xls4w_wsnew: wrong number of arguments\n");
      exit(1);
   }

   popquote(worksheetname,sizeof(worksheetname)-1);
   clipped(worksheetname);

   if( (handle = tmpfile()) == NULL)
   /*if ((handle = fopen("work.tmp","wb+")) == NULL)*/
   {
      errcode = -1;
      retshort(errcode);
      retlong(filehandle);
      return 2;
   }
   
   wsnamelen = strlen(worksheetname);

#ifdef DEBUG
   printf("worksheetname=%s\n",worksheetname);
   printf("worksheetlen =%d\n",wsnamelen);
#endif

   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x04], "%c", wsnamelen);
   sprintf(&XLS4W_DATA[0x05], "%s", worksheetname);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_SHEETHDR + wsnamelen, XLS4W_DATA);

   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c", 0x00, 0x00, 0x10, 0x00, 0xF3, 0x27);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_BOF, XLS4W_DATA);
   
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_UNCALCED, XLS4W_DATA);
   
   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c", 0x7B, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x08], "%c%c%c%c", 0x81, 0x04, 0x00, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_INDEX + 0x04, XLS4W_DATA);

   /*** CODEPAGE settings ***/
   /*
   0x016F = ASCII
   0x01B5 = IBM PC CP-437 (US)
   0x02D0 = IBM PC CP-720 (OEM Arabic)
   0x02E1 = IBM PC CP-737 (Greek)
   0x0307 = IBM PC CP-775 (Baltic)
   0x0352 = IBM PC CP-850 (Latin I)
   0x0354 = IBM PC CP-852 (Latin II (Central European))
   0x0357 = IBM PC CP-855 (Cyrillic)
   0x0359 = IBM PC CP-857 (Turkish)
   0x035A = IBM PC CP-858 (Multilingual Latin I with Euro)
   0x035C = IBM PC CP-860 (Portuguese)
   0x035D = IBM PC CP-861 (Icelandic)
   0x035E = IBM PC CP-862 (Hebrew)
   0x035F = IBM PC CP-863 (Canadian (French))
   0x0360 = IBM PC CP-864 (Arabic)
   0x0361 = IBM PC CP-865 (Nordic)
   0x0362 = IBM PC CP-866 (Cyrillic (Russian))
   0x0365 = IBM PC CP-869 (Greek (Modern))
   0x036A = Windows CP-874 (Thai)
   0x03A4 = Windows CP-932 (Japanese Shift-JIS)
   0x03A8 = Windows CP-936 (Chinese Simplified GBK)
   0x03B5 = Windows CP-949 (Korean (Wansung))
   0x03B6 = Windows CP-950 (Chinese Traditional BIG5)
   0x04B0 = UTF-16 (BIFF8)
   0x04E2 = Windows CP-1250 (Latin II) (Central European)
   0x04E3 = Windows CP-1251 (Cyrillic)
   0x04E4 = Windows CP-1252 (Latin I) (BIFF4-BIFF7)
   0x04E5 = Windows CP-1253 (Greek)
   0x04E6 = Windows CP-1254 (Turkish)
   0x04E7 = Windows CP-1255 (Hebrew)
   0x04E8 = Windows CP-1256 (Arabic)
   0x04E9 = Windows CP-1257 (Baltic)
   0x04EA = Windows CP-1258 (Vietnamese)
   0x0551 = Windows CP-1361 (Korean (Johab))
   0x2710 = Apple Roman
   0x8000 = Apple Roman
   0x8001 = Windows CP-1252 (Latin I) (BIFF2-BIFF3)
   */
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0xA8, 0x03);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_CODEPAGE, XLS4W_DATA);

   /*** CALCMODE = 0x0001 = Automatic ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_CALCMODE, XLS4W_DATA);
   
   /*** CALCCOUNT = Maximum number of iterations allowed in circular reference = 0x0064 ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x64, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_CALCCOUNT, XLS4W_DATA);

   /*** REFMODE = Reference mode = 0x0001 = A1 mode ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_REFMODE, XLS4W_DATA);
   
   /*** ITERATION = OFF when calculating recursive formulas = 0x0000 ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_ITERATION, XLS4W_DATA);

   /*** Maximum change of the result to exit and iteration ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c", 0xFC, 0xA9, 0xF1, 0xD2, 0x4D, 0x62, 0x50, 0x3F);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_DELTA, XLS4W_DATA);

   /*** SAVERECALC = ON = Recalculate formulas before saving = 0x0001 ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_SAVERECALC, XLS4W_DATA);

   /*** Use REAL value or value displayed on the screen = USE REAL VALUE = 0x0001 ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_PRECISION, XLS4W_DATA);

   /*** DATEMODE = 0x0000 = Base date is 31-Dec-1899 ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_DATEMODE, XLS4W_DATA);

   filehandle = (long)handle;

#ifdef V64
   if (filehandle <= (-1*pow(2,31)-1))
      /*** OK, this is what we expect for 64 bit ***/
      filehandle = filehandle + pow(2,31) - 1;
   else
   {
      fprintf(stderr,"fgl_xls4w_wsnew: range problem\n");
      exit(1);
   }
#endif

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wsnew >>\n\n");
#endif

   retshort(errcode);
   retlong(filehandle);
   return 2;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wsfmtbeg(handle, printheaders, printgridlines, defaultrowheight, scaleorfit) returning errcode
*            handle           = WORKSHEET handle to format
*            printheaders     = indicate whether to print headers
*            printgridlines   = indicate whether to print gridlines
*            defaultrowheight = default height for all the rows
*            scaleorfit       = Scale (0) printout to % or fit (1) to # of pages
*
*  Purpose : Construct begin of formatting section for WORKSHEET
*
*  Return  : errcode
*            errcode    = 0 for success, else for failed
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 28th Dec 2006.
*
***************************************************************************/
int fgl_xls4w_wsfmtbeg(nargs)
int nargs;
{
   short  errcode = 0;
   FILE   *handle;
   int    wsnamelen = 0;
   int    fglhandle = 0;
   long   filehandle = 0;
   short  printheaders = 0;
   short  printgridlines = 0;
   short  defaultrowheight = 0;
   short  scaleorfit = 0;
   char   XLS4W_DATA[256];
   struct biffvar
   {
      short length;
      char  string[256];
   };
   
   struct biffvar biffdata;
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wsfmtbeg >>\n");
#endif

   if (nargs != 5)  {
      fprintf(stderr, "fgl_xls4w_wsfmtbeg: wrong number of arguments\n");
      exit(1);
   }

   popshort(&scaleorfit);
   popshort(&defaultrowheight);
   popshort(&printgridlines);
   popshort(&printheaders);
   
   popint(&fglhandle);
   filehandle = fglhandle;
#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif
   handle = (FILE *)filehandle;

   /*** Validate input ***/
   if (!(scaleorfit >= 0x0000 && scaleorfit <= 0x0001))
       scaleorfit = 0x0000;   /* Default to scale to % */
       
   if (!(defaultrowheight >= 0x0000 && defaultrowheight <= 0x0FFF))
       defaultrowheight = 0x00FF;
   
   if (!(printgridlines >= 0x0000 && printgridlines <= 0x0001))
       printgridlines = 0x0000;
       
   if (!(printheaders >= 0x0000 && printheaders <= 0x0001))
       printheaders = 0x0000;

   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   
   /*** PRINTHEADERS = 0x0000 = OFF; 0x0001 = ON ***/
   /*sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);*/
   SWAP_SHORT(printheaders);
   copybyte(&XLS4W_DATA[0x00], &printheaders);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_PRINTHEADERS, XLS4W_DATA);

   /*** PRINTGRIDLINES = 0x0000 = OFF; 0x0001 = ON ***/
   /*sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);*/
   SWAP_SHORT(printgridlines);
   copybyte(&XLS4W_DATA[0x00], &printgridlines);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_PRINTGRIDLINES, XLS4W_DATA);

   /*** GRIDSET = Print gridlines option changed = 0x0001 ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_GRIDSET, XLS4W_DATA);

   /*** GUTS = Layout of outline symbols ***/
   /*
      0, 2 = Width of the area to display row outlines (left of the sheet), in pixels
      2, 2 = Height of the area to display column outlines (above the sheet), in pixels
      4, 2 = Number of visible row outline levels (used row levels + 1; or 0 if not used)
      6, 2 = Number of visible column outline levels (used column levels + 1; or 0 if not used)
   */
   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_GUTS, XLS4W_DATA);

   /*** DEFAULT ROW HEIGHT ***/
   /*
      0, 2 = Option Flags
             0x0001 = Row height and default font height do not match
             0x0002 = Row is hidden
             0x0004 = Additional space above the row
             0x0008 = Additional space below the row
      2, 2 = Default height for unused rows, in twips = 1/20 of a point
   */
   /*sprintf(&XLS4W_DATA[0x00], "%c%c%c%c", 0x00, 0x00, 0xFF, 0x00);*/
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   SWAP_SHORT(defaultrowheight);
   copybyte(&XLS4W_DATA[0x02], &defaultrowheight);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_DEFAULTROWHEIGHT, XLS4W_DATA);

   /*** COUNTRY = USA = 0x0001 ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c", 0x01, 0x00, 0x01, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_COUNTRY, XLS4W_DATA);

   /*** HIDEOBJ =Specifies whether to show objects in workbook/worksheet ***/
   /*
      0, 2 = Viewing mode for objects
             0x0000 = Show all objects
             0x0001 = Show placeholders
             0x0002 = Do not show objects
   */
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_HIDEOBJ, XLS4W_DATA);

   /*** WSBOOL = Stores a 16-bit value with Boolean options for current worksheet ***/
   /*
      ON   0x0001 = 0 - Do not show automatic page breaks ; 1 - Show automatic page breaks
           0x0010 = 0 - Standard sheet ; 1 - Dialogue sheet (BIFF5-8)
           0x0020 = 0 - No automatic styles in outlines ; 1 - Apply automatic styles in outlines
      ON   0x0040 = 0 - Outline buttons above outline group ; 1 - Outline buttons below outline group
      ON   0x0080 = 0 - Outline buttons left of outline group ; 1 - Outline buttons right of outline group
           0x0100 = 0 - Scale printout in percent; 1 = Fit printout to number of pages 
           0x0200 = 0 - Save external linked values (BIFF3-4 only) ; 1 - Do not save external linked values
      ON   0x0400 = 0 - Do not show row outline symbols ; 1 - Show row outline symbols
           0x0800 = 0 - Do not show column outline symbols ; 1 - Show column outline symbols
           0x3000 = 00 - Arrange windows tiled 
                    01 - Arrange windows horizontal
                    10 - Arrange windows vertical
                    11 - Arrange windows cascaded
           0x4000 = 0 - Standard expression evaluation ; 1 - Alternative expression evaluation
           0x8000 = 0 - Standard formula entries ; 1 - Alternative formula entries
   */
   if (scaleorfit == 1)
      scaleorfit = (0x04C1 | 0x0100);
   else
      scaleorfit = 0x04C1;
   
   /*sprintf(&XLS4W_DATA[0x00], "%c%c", 0xC1, 0x04);*/
   SWAP_SHORT(scaleorfit);
   copybyte(&XLS4W_DATA[0x00], &scaleorfit);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_WSBOOL, XLS4W_DATA);

   /*** Add 5 FONT records ***/
   strcpy(biffdata.string, "Arial");
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c", 0xC8, 0x00, 0x00, 0x00, 0xFF, 0x7F);
   sprintf(&XLS4W_DATA[0x06], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x07], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FONT + biffdata.length, XLS4W_DATA);   /* Font 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FONT + biffdata.length, XLS4W_DATA);   /* Font 0x01 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FONT + biffdata.length, XLS4W_DATA);   /* Font 0x02 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FONT + biffdata.length, XLS4W_DATA);   /* Font 0x03 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FONT + biffdata.length, XLS4W_DATA);   /* Font 0x05 - Font 0x04 is skipped */

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wsfmtbeg >>\n\n");
#endif

   retshort(errcode);
   return 1;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wsaddfont(handle, fontheight, fontoption, fontcolor, fontname) returning errcode, fontindex
*            handle     = WORKSHEET handle to format
*            fontheight = Height of font
*            fontoption = BOLD/ITALIC/UNDERLINE/STRIKE-OUT
*            fontcolor  = Font color index
*            fontname   = Font name (existing font installed in client)
*
*  Purpose : Add new FONT definition to worksheet stream
*
*  Return  : errcode
*            errcode    = 0 for success, else for failed
*            fontindex  = index to the newly created font if success
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 01st Jan 2007.
*
***************************************************************************/
int fgl_xls4w_wsaddfont(nargs)
int nargs;
{
   short  errcode = 0;
   FILE   *handle;
   int    fglhandle = 0;
   long   filehandle = 0;
   short  fontheight = 0;
   short  fontoption = 0;
   short  fontcolor = 0;
   char   fontname[256];
   int    fontindex = -1;
   int    nfilepos = 0;
   int    nopcode = 0;
   int    nreclen = 0;
   int    nfilesize = 0;
   char   XLS4W_DATA[256];
   struct biffvar
   {
      short length;
      char  string[256];
   };
   
   struct biffvar biffdata;
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wsaddfont >>\n");
#endif

   if (nargs != 5)  {
      fprintf(stderr, "fgl_xls4w_wsaddfont: wrong number of arguments\n");
      exit(1);
   }

   popquote(fontname, sizeof(fontname));
   clipped(fontname);
   popshort(&fontcolor);
   popshort(&fontoption);
   popshort(&fontheight);
   
   popint(&fglhandle);
   filehandle = fglhandle;
#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif
   handle = (FILE *)filehandle;

   /*** Validate values ***/
   if (!((fontcolor >= 0x0000 && fontcolor <= 0x0019) || \
         (fontcolor == 0x0043) || \
         (fontcolor >= 0x004D && fontcolor <=0x0051)))
      fontcolor = 0x7FFF;   /* Default to system setting */

   if (!(fontoption >= 0x0000 && fontoption <= 0x000F))
      fontoption = 0x0000;  /* Default standard */

   if (!(fontheight >= 0x0000 && fontheight <= 0xFFFF))
      fontheight = 0x00C8;  /* Default height */

   /*** Check to ensure correct writing sequence ***/
   /*** FONT record must be continuous and before the PAGE SETTINGS BLOCK ***/
   errcode = getbiffoccurs(handle, XLS4W_OPCODE_FONT, 0, &fontindex, &nfilepos, &nopcode, &nreclen, &nfilesize);

   if (!( ((fontindex > 0) && (nopcode == 0x0231) && \
          (nfilepos + nreclen + 4 == nfilesize) )) )
   {
      /*** Sequence error - MUST be FONT record ***/
      errcode = 0xFF;
      retshort(errcode);
      retint(fontindex);
      return 2;
   }    
      
   errcode = 0;
   /*** FONT ***/
   /*
      0, 2 = Height of the font in twips (1/20 of a point)
      2, 2 = Option flags
             0x0001 - Characters are BOLD
             0x0002 - Characters are ITALIC
             0x0004 - Characters are UNDERLINED
             0x0008 - Characters are STRIKED OUT
      4, 2 = Colour index (0x0000 - 0x0007 is built-in)
             0x0000 - Black     (R=0x00 G=0x00 B=0x00)
             0x0001 - White     (R=0xFF G=0xFF B=0xFF)
             0x0002 - Red       (R=0xFF G=0x00 B=0x00)
             0x0003 - Green     (R=0x00 G=0xFF B=0x00)
             0x0004 - Blue      (R=0x00 G=0x00 B=0xFF)
             0x0005 - Yellow    (R=0xFF G=0xFF B=0x00)
             0x0006 - Magenta   (R=0xFF G=0x00 B=0xFF)
             0x0007 - Cyan      (R=0x00 G=0xFF B=0xFF)
             0x0008 - 1st user defined from PALETTE record (entry 0)
             ......
             0x0017 - Last user defined from PALETTE record (entry 15)
             0x0018 - System window text colour for border lines
             0x0019 - System window background colour for pattern background
             0x0043 - System face colour (dialogue background colour)
             0x004D - System window text colour for chart border lines
             0x004E - System window background colour for chart areas
             0x004F - Automatic colour for chart border lines 
             0x0050 - System tooltip background colour
             0x0051 - System tooltip text colour
             0x7FFF - System window text colour for fonts
      6, 1 = Font Length 
      7, x = Font Name
   */
   strcpy(biffdata.string, fontname);
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));

   SWAP_SHORT(fontheight);
   copybyte(&XLS4W_DATA[0x00], &fontheight);
   SWAP_SHORT(fontoption);
   copybyte(&XLS4W_DATA[0x02], &fontoption);
   SWAP_SHORT(fontcolor);
   copybyte(&XLS4W_DATA[0x04], &fontcolor);
   sprintf(&XLS4W_DATA[0x06], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x07], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FONT + biffdata.length, XLS4W_DATA);   /* Font 0x00 */

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wsaddfont >>\n\n");
#endif

   retshort(errcode);
   retint(fontindex);   /*** Index is zero based ***/
   return 2;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wspagesetting(args as follows) returning errcode
*            01  handle            = WORKSHEET handle to format
*            02  headerleft        = LEFT header string
*            03  headercenter      = CENTER header string
*            04  headerright       = RIGHT header string
*            05  footerleft        = LEFT footer string
*            06  footercenter      = CENTER footer string
*            07  footerright       = RIGHT footer string
*            08  hcenter           = Centred horizontally
*            09  vcenter           = Centred vertically
*            10  leftmargin        = LEFT margin
*            11  rightmargin       = RIGHT margin
*            12  topmargin         = TOP margin
*            13  bottommargin      = BOTTOM margin
*            14  papersize         = Paper Size (refer to code)
*            15  scalingfactor     = Scaling factor in percent
*            16  startpageno       = Start page number for printing
*            17  fitwidthtopageno  = Fit worksheet width to this number of pages (0 = use as many as needed)
*            18  fitheighttopageno = Fit worksheet height to this number of pages (0 = use as many as needed)
*            19  orientation       = Landscape (0) or Portrait (1)
*            20  printnotes        = Do not print cell notes (0) or Print cell notes (1)
*            21  pageno            = Automatic page number (0) or Use Start Pageno (1)
*            22  printerrors       = Print errors as displayed (0) or Do not print errors (1)
*            23  headermargin      = HEADER margin
*            24  footermargin      = FOOTER margin
*            25  noofcopiestoprint = No of copies to print
*
*  Purpose : Allow various settings to the Excel worksheet
*
*  Return  : errcode
*            errcode    = 0 for success, else for failed
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 02nd Jan 2007.
*
***************************************************************************/
int fgl_xls4w_wspagesetting(nargs)
int nargs;
{
   short  errcode = 0;
   FILE   *handle;
   int    fglhandle = 0;
   long   filehandle = 0;
   char   headerleft[256];
   char   headercenter[256];
   char   headerright[256];
   char   footerleft[256];
   char   footercenter[256];
   char   footerright[256];
   short  hcenter = 0;
   short  vcenter = 0;
   double leftmargin = 0;
   double rightmargin = 0;
   double topmargin = 0;
   double bottommargin = 0;
   short  papersize = 0;
   short  scalingfactor = 0;
   short  startpageno = 0;
   short  fitwidthtopageno = 0;
   short  fitheighttopageno = 0;
   short  orientation = 0;
   short  printnotes = 0;
   short  pageno = 0;
   short  printerrors = 0;
   double headermargin = 0;
   double footermargin = 0;
   short  noofcopiestoprint = 0;
   short  optionflags = 0;
   int    nfmtcount = 0;
   char   XLS4W_DATA[256];
   struct biffvar
   {
      short length;
      char  string[256];
   };
   
   struct biffvar biffdata;
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wspagesetting >>\n");
#endif

   if (nargs != 25)  {
      fprintf(stderr, "fgl_xls4w_wspagesetting: wrong number of arguments\n");
      exit(1);
   }

   popshort(&noofcopiestoprint);
   popdub(&footermargin);
   popdub(&headermargin);
   popshort(&printerrors);
   popshort(&pageno);
   popshort(&printnotes);
   popshort(&orientation);
   popshort(&fitheighttopageno);
   popshort(&fitwidthtopageno);
   popshort(&startpageno);
   popshort(&scalingfactor);
   popshort(&papersize);
   popdub(&bottommargin);
   popdub(&topmargin);
   popdub(&rightmargin);
   popdub(&leftmargin);
   popshort(&vcenter);
   popshort(&hcenter);
   popquote(footerright, sizeof(footerright));
   popquote(footercenter, sizeof(footercenter));
   popquote(footerleft, sizeof(footerleft));
   popquote(headerright, sizeof(headerright));
   popquote(headercenter, sizeof(headercenter));
   popquote(headerleft, sizeof(headerleft));

   clipped(footerright);
   clipped(footercenter);
   clipped(footerleft);
   clipped(headerright);
   clipped(headercenter);
   clipped(headerleft);
   
   popint(&fglhandle);
   filehandle = fglhandle;
#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif
   handle = (FILE *)filehandle;

   /*** Validate input values ***/
   if (!(noofcopiestoprint > 0))
      noofcopiestoprint = 1;
       
   if (!(footermargin >= 0))
      footermargin = 0.5;
      
   if (!(headermargin >= 0))
      headermargin = 0.5;
      
   if (!((printerrors >=0) && (printerrors <= 1)))
      printerrors = 0;  /* Default to print errors */
      
   if (!((pageno >= 0) && (pageno <= 1)))
      pageno = 0;
      
   if (!((printnotes >= 0) && (printnotes <= 1)))
      printnotes = 0;
   
   if (!((orientation >= 0) && (orientation <= 1)))
      orientation = 1;   /* Default to portrait */
      
   if (!((fitheighttopageno >= 0x0000) && (fitheighttopageno <= 0x0FFF)))
      fitheighttopageno = 0x0000;
      
   if (!((fitwidthtopageno >= 0x0000) && (fitwidthtopageno <= 0x0FFF)))
      fitwidthtopageno = 0x0000;
   
   if (!((startpageno > 0x0000) && (startpageno <= 0x0FFF)))
      startpageno = 0x0001;
      
   if (!((scalingfactor >= 10) && (scalingfactor <= 400)))
      scalingfactor = 100;
      
   if (!((papersize >= 0) && (papersize <= 90 )))
      papersize = 9;   /* Default to A4 */
      
   if (!((bottommargin >= 0) && (bottommargin <= 10)))
      bottommargin = 1;
      
   if (!((topmargin >= 0) && (topmargin <= 10)))
      topmargin = 1;
      
   if (!((rightmargin >= 0) && (rightmargin <= 10)))
      rightmargin = 0.75;

   if (!((leftmargin >= 0) && (leftmargin <= 10)))
      leftmargin = 0.75;

   if (!((vcenter >= 0) && (vcenter <= 1)))
      vcenter = 0;

   if (!((hcenter >= 0) && (hcenter <= 1)))
      hcenter = 0;

   /*** HEADER string ***/
   biffdata.length = 0;
   strcpy(biffdata.string, "");
   if (strlen(headerleft) > 0)
   {
      strcat(biffdata.string, "&L");
      if (strlen(headerleft) > 83)
         strncat(biffdata.string, headerleft, 83);
      else
         strcat(biffdata.string, headerleft);
   }   
   if (strlen(headercenter) > 0)
   {
      strcat(biffdata.string, "&C");
      if (strlen(headercenter) > 83)
         strncat(biffdata.string, headercenter, 83);
      else
         strcat(biffdata.string, headercenter);
   }   
   if (strlen(headerright) > 0)
   {
      strcat(biffdata.string, "&R");
      if (strlen(headerright) > 83)
         strncat(biffdata.string, headerright, 83);
      else
         strcat(biffdata.string, headerright);
   }   
   biffdata.length = strlen(biffdata.string);
      
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x01], "%s", biffdata.string);
   if (biffdata.length == 0)
      errcode+= BIFFRECORD(handle, XLS4W_OPCODE_HEADER, XLS4W_DATA);
   else
      errcode+= BIFFRECORD(handle, XLS4W_OPCODE_HEADER + biffdata.length + 1, XLS4W_DATA);

   /*** FOOTER string ***/
   biffdata.length = 0;
   strcpy(biffdata.string, "");
   if (strlen(footerleft) > 0)
   {
      strcat(biffdata.string, "&L");
      if (strlen(footerleft) > 83)
         strncat(biffdata.string, footerleft, 83);
      else
         strcat(biffdata.string, footerleft);
   }   
   if (strlen(footercenter) > 0)
   {
      strcat(biffdata.string, "&C");
      if (strlen(footercenter) > 83)
         strncat(biffdata.string, footercenter, 83);
      else
         strcat(biffdata.string, footercenter);
   }   
   if (strlen(footerright) > 0)
   {
      strcat(biffdata.string, "&R");
      if (strlen(footerright) > 83)
         strncat(biffdata.string, footerright, 83);
      else
         strcat(biffdata.string, footerright);
   }   
   biffdata.length = strlen(biffdata.string);

   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x01], "%s", biffdata.string);
   if (biffdata.length == 0)
      errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FOOTER, XLS4W_DATA);
   else
      errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FOOTER + biffdata.length + 1, XLS4W_DATA);

   /*** HCENTER - specifies whether sheet is centred horizontally when printed ***/
   /*
      0, 2 = 0x0000 = Print sheet left aligned
             0x0001 = Print sheet centred horizontally
   */
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   SWAP_SHORT(hcenter);
   copybyte(&XLS4W_DATA[0x00], &hcenter);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_HCENTER, XLS4W_DATA);

   /*** VCENTER - specifies whether sheet is centred vertically when printed ***/
   /*
      0, 2 = 0x0000 = Print sheet top aligned
             0x0001 = Print sheet centred vertically
   */
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   SWAP_SHORT(vcenter);
   copybyte(&XLS4W_DATA[0x00], &vcenter);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_VCENTER, XLS4W_DATA);

   /*** LEFTMARGIN in inches ***/
   /*sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xE8, 0x3F);*/
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   SWAP_DOUBLE(leftmargin);
   copybyte(&XLS4W_DATA[0x00], &leftmargin);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_LEFTMARGIN, XLS4W_DATA);

   /*** RIGHTMARGIN in inches ***/
   /*sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xE8, 0x3F);*/
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   SWAP_DOUBLE(rightmargin);
   copybyte(&XLS4W_DATA[0x00], &rightmargin);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_RIGHTMARGIN, XLS4W_DATA);

   /*** TOPMARGIN in inches ***/
   /*sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xF0, 0x3F);*/
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   SWAP_DOUBLE(topmargin);
   copybyte(&XLS4W_DATA[0x00], &topmargin);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_TOPMARGIN, XLS4W_DATA);

   /*** BOTTOMMARGIN in inches ***/
   /*sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xF0, 0x3F);*/
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   SWAP_DOUBLE(bottommargin);
   copybyte(&XLS4W_DATA[0x00], &bottommargin);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_BOTTOMMARGIN, XLS4W_DATA);

   /*** SETUP = Page settings block ***/
   /*
      00, 2 = Paper size
              0x0000 = Undefined
              0x0001 = Letter           (8.5" x 11")
              0x0002 = Letter small     (8.5" x 11")
              0x0003 = Tabloid          (11" x 17")
              0x0004 = Ledger           (17" x 11")
              0x0005 = Legal            (8.5" x 14")
              0x0006 = Statement        (5.5" x 8.5")
              0x0007 = Executive        (7.25" x 10.5")
              0x0008 = A3               (297mm x 420mm)
              0x0009 = A4               (210mm x 297mm)
              0x000A = A4 small         (210mm x 297mm)
              0x000B = A5               (148mm x 210mm)
              0x000C = B4 (JIS)         (257mm x 364mm)
              0x000D = B5 (JIS)         (182mm x 257mm)
              0x000E = Folio            (8.5" x 13")
              0x000F = Quarto           (215mm x 275mm)
              0x0010 = 10x14            (10" x 14")
              0x0011 = 11x17            (11" x 17")
      02, 2 = Scaling factor in percent
      04, 2 = Start page number
      06, 2 = Fit worksheet width to this number of pages (0=use as many as needed)
      08, 2 = Fit worksheet height to this number of pages (0=use as many as needed)
      10, 2 = Option Flags
              0x0001 = 0 - Print pages in columns; 1 - Print pages in rows
              0x0002 = 0 - Landscape             ; 1 - Portrait
              0x0004 = 1 - Paper size, scaling factor and paper orientation are not initialized
              0x0008 = 0 - Print coloured        ; 1 - Print black and white
              0x0010 = 0 - Default print quality ; 1 - Draft quality
              0x0020 = 0 - Do not print cell notes ; 1 - Print cell notes
              0x0040 = 0 - Paper orentation setting is valid ; 1 - Paper orientation setting not initialized
              0x0080 = 0 - Automatic page numbers ; 1 - Use start page number
              0x0200 = 0 - Print notes as displayed ; 1 - Print notes at end of sheet
              0x0C00
                 00 = Print errors as displayed
                 01 = Do not print errors
                 10 = Print errors as "-"
                 11 = Print errors as "#NA!"
      12, 2 = Print resolution in dpi
      14, 2 = vertical print resolution in dpi
      16, 8 = Header margin 
      24, 8 = Footer margin
      32, 2 = Number of copies to print
   */
   /*sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x10, 0x00, 0x10, 0x00, 0x10, 0x00, 0x10, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c%c%c%c%c%c%c%c%c", 0x40, 0x00, 0xB8, 0x70, 0x69, 0x00, 0x00, 0x00, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x14], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xE0, 0x3F, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x1E], "%c%c%c%c", 0xE0, 0x3F, 0x73, 0xB4);*/
   
   SWAP_SHORT(papersize);
   copybyte(&XLS4W_DATA[0x00], &papersize);
   SWAP_SHORT(scalingfactor);
   copybyte(&XLS4W_DATA[0x02], &scalingfactor);
   SWAP_SHORT(startpageno);
   copybyte(&XLS4W_DATA[0x04], &startpageno);
   SWAP_SHORT(fitwidthtopageno);
   copybyte(&XLS4W_DATA[0x06], &fitwidthtopageno);
   SWAP_SHORT(fitheighttopageno);
   copybyte(&XLS4W_DATA[0x08], &fitheighttopageno);

   optionflags = 0;
   if (orientation == 1)
      optionflags = optionflags | 0x0002;
   if (printnotes == 1)
      optionflags = optionflags | 0x0020;
   if (pageno == 1)
      optionflags = optionflags | 0x0080;
   if (printerrors == 1)  /* Do not print errors */
      optionflags = optionflags | 0x0400;

   SWAP_SHORT(optionflags);
   copybyte(&XLS4W_DATA[0x0A], &optionflags);
   SWAP_DOUBLE(headermargin);
   copybyte(&XLS4W_DATA[0x10], &headermargin);
   SWAP_DOUBLE(footermargin);
   copybyte(&XLS4W_DATA[0x18], &footermargin);
   SWAP_SHORT(noofcopiestoprint);
   copybyte(&XLS4W_DATA[0x1A], &noofcopiestoprint);
   
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_SETUP, XLS4W_DATA);

   /*** BACKUP = Create backup while saving by Excel = OFF = 0x0000 ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_BACKUP, XLS4W_DATA);

   nfmtcount = 0x001B;   /*** Point to following built-in FORMAT records ***/
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   /*SWAP_INT(nfmtcount);*/  /*** Currently fixed to 27, need to change if dynamic ***/
   /*sprintf(&XLS4W_DATA[0x00], "%s", &nfmtcount);*/
   /*assignvalue(&XLS4W_DATA[0x00], nfmtcount, sizeof(nfmtcount));*/
   SWAP_INT(nfmtcount);
   copybyte(&XLS4W_DATA[0x00], &nfmtcount);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_BUILTINFMTCOUNT, XLS4W_DATA);

   strcpy(biffdata.string, "General");   /* Built-in format 0x00 */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "0");   /* Built-in format 0x01 */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "0.00");   /* Built-in format 0x02 */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "#,##0");   /* Built-in format 0x03 */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "#,##0.00");   /* Built-in format 0x04 */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "#,##0_); (#,##0 )");   /* Built-in format 0x05 */
   biffdata.string[8]=0x5C;    /* '\' char */
   biffdata.string[15]=0x5C;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "#,##0_);[Red] (#,##0 )");   /* Built-in format 0x06 */
   biffdata.string[13]=0x5C;    /* '\' char */
   biffdata.string[20]=0x5C;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "#,##0.00_); (#,##0.00 )");   /* Built-in format 0x07 */
   biffdata.string[11]=0x5C;    /* '\' char */
   biffdata.string[21]=0x5C;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "#,##0.00_);[Red] (#,##0.00 )");   /* Built-in format 0x08 */
   biffdata.string[16]=0x5C;    /* '\' char */
   biffdata.string[26]=0x5C;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, " $ #,##0_); ( $ #,##0 )");   /* Built-in format 0x09 */
   biffdata.string[11]=0x5C;    /* '\' char */
   biffdata.string[21]=0x5C;
   biffdata.string[0]=0x22;     /* '"' char */
   biffdata.string[2]=0x22;
   biffdata.string[13]=0x22;
   biffdata.string[15]=0x22;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, " $ #,##0_);[Red] ( $ #,##0 )");   /* Built-in format 0x0A */
   biffdata.string[16]=0x5C;    /* '\' char */
   biffdata.string[26]=0x5C;
   biffdata.string[0]=0x22;
   biffdata.string[2]=0x22;
   biffdata.string[18]=0x22;
   biffdata.string[20]=0x22;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, " $ #,##0.00_); ( $ #,##0.00 )");   /* Built-in format 0x0B */
   biffdata.string[14]=0x5C;    /* '\' char */
   biffdata.string[27]=0x5C;
   biffdata.string[0]=0x22;
   biffdata.string[2]=0x22;
   biffdata.string[16]=0x22;
   biffdata.string[18]=0x22;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, " $ #,##0.00_);[Red] ( $ #,##0.00 )");   /* Built-in format 0x0C */
   biffdata.string[19]=0x5C;    /* '\' char */
   biffdata.string[32]=0x5C;
   biffdata.string[0]=0x22;
   biffdata.string[2]=0x22;
   biffdata.string[21]=0x22;
   biffdata.string[23]=0x22;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "0%");   /* Built-in format 0x0D */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "0.00%");   /* Built-in format 0x0E */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "0.00E+00");   /* Built-in format 0x0F */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "#  ? ?");   /* Built-in format 0x10 */
   biffdata.string[1]=0x5C;    /* '\' char */
   biffdata.string[4]=0x2F;    /* '/' char */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "#  ?? ??");   /* Built-in format 0x11 */
   biffdata.string[1]=0x5C;    /* '\' char */
   biffdata.string[5]=0x2F;    /* '/' char */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "m d yyyy");   /* Built-in format 0x12 */
   biffdata.string[1]=0x2F;    /* '/' char */
   biffdata.string[3]=0x2F;    /* '/' char */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "d -mmm -yy");   /* Built-in format 0x13 */
   biffdata.string[1]=0x5C;    /* '\' char */
   biffdata.string[6]=0x5C;    /* '\' char */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "d -mmm");   /* Built-in format 0x14 */
   biffdata.string[1]=0x5C;    /* '\' char */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "mmm -yy");   /* Built-in format 0x15 */
   biffdata.string[3]=0x5C;    /* '\' char */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "h:mm  AM/PM");   /* Built-in format 0x16 */
   biffdata.string[4]=0x5C;    /* '\' char */
   biffdata.string[8]=0x2F;    /* '/' char */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "h:mm:ss  AM/PM");   /* Built-in format 0x17 */
   biffdata.string[7]=0x5C;    /* '\' char */
   biffdata.string[11]=0x2F;    /* '/' char */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "h:mm");   /* Built-in format 0x18 */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "h:mm:ss");   /* Built-in format 0x19 */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "m d yyyy  h:mm");   /* Built-in format 0x1A */
   biffdata.string[8]=0x5C;    /* '\' char */
   biffdata.string[1]=0x2F;    /* '/' char */
   biffdata.string[3]=0x2F;    /* '/' char */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "##0.0E+0");   /* Built-in format 0x1B */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "mm:ss");   /* Built-in format 0x1C */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "@");   /* Built-in format 0x1D */
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "_( $ * #,##0_);_( $ *  (#,##0 );_( $ *  - _);_(@_)");   /* Built-in format 0x1E */
   biffdata.string[22]=0x5C;    /* '\' char */
   biffdata.string[29]=0x5C;    /* '\' char */
   biffdata.string[2]=0x22;
   biffdata.string[4]=0x22;
   biffdata.string[17]=0x22;
   biffdata.string[19]=0x22;
   biffdata.string[34]=0x22;
   biffdata.string[36]=0x22;
   biffdata.string[39]=0x22;
   biffdata.string[41]=0x22;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "_(* #,##0_);_(*  (#,##0 );_(*  - _);_(@_)");   /* Built-in format 0x1F */
   biffdata.string[16]=0x5C;    /* '\' char */
   biffdata.string[23]=0x5C;    /* '\' char */
   biffdata.string[30]=0x22;
   biffdata.string[32]=0x22;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "_( $ * #,##0.00_);_( $ *  (#,##0.00 );_( $ *  - ??_);_(@_)");   /* Built-in format 0x20 */
   biffdata.string[25]=0x5C;    /* '\' char */
   biffdata.string[35]=0x5C;    /* '\' char */
   biffdata.string[2]=0x22;
   biffdata.string[4]=0x22;
   biffdata.string[20]=0x22;
   biffdata.string[22]=0x22;
   biffdata.string[40]=0x22;
   biffdata.string[42]=0x22;
   biffdata.string[45]=0x22;
   biffdata.string[47]=0x22;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

   strcpy(biffdata.string, "_(* #,##0.00_);_(*  (#,##0.00 );_(*  - ??_);_(@_)");   /* Built-in format 0x21 */
   biffdata.string[19]=0x5C;    /* '\' char */
   biffdata.string[29]=0x5C;    /* '\' char */
   biffdata.string[36]=0x22;
   biffdata.string[38]=0x22;
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wspagesetting >>\n\n");
#endif

   retshort(errcode);
   return 1;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wsaddformat(handle, formatstring) returning errcode, formatindex
*            handle     = WORKSHEET handle to format
*            formatstring = format string (use Excel definition)
*
*  Purpose : Add new FORMAT definition to worksheet stream
*
*  Return  : errcode
*            errcode     = 0 for success, else for failed
*            formatindex = index to the newly created format if success
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 02nd Jan 2007.
*
***************************************************************************/
int fgl_xls4w_wsaddformat(nargs)
int nargs;
{
   short  errcode = 0;
   FILE   *handle;
   int    fglhandle = 0;
   long   filehandle = 0;
   char   formatstring[256];
   int    formatindex = -1;
   int    nfilepos = 0;
   int    nopcode = 0;
   int    nreclen = 0;
   int    nfilesize = 0;
   char   XLS4W_DATA[256];
   struct biffvar
   {
      short length;
      char  string[256];
   };
   
   struct biffvar biffdata;
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wsaddformat >>\n");
#endif

   if (nargs != 2)  {
      fprintf(stderr, "fgl_xls4w_wsaddformat: wrong number of arguments\n");
      exit(1);
   }

   popquote(formatstring, sizeof(formatstring));
   clipped(formatstring);
   
   popint(&fglhandle);
   filehandle = fglhandle;
#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif
   handle = (FILE *)filehandle;

   /*** Check to ensure correct writing sequence ***/
   /*** FORMAT record must be continuous ***/
   errcode = getbiffoccurs(handle, XLS4W_OPCODE_FORMAT, 0, &formatindex, &nfilepos, &nopcode, &nreclen, &nfilesize);

   if (!(((formatindex > 0) && (nopcode == 0x041E) && \
        (nfilepos + nreclen + 4 == nfilesize) )) )
   {
      /*** Sequence error - MUST be FORMAT record ***/
      errcode = 0xFF;
      retshort(errcode);
      retint(formatindex);
      return 2;
   }    
      
   errcode = 0;
   /*** FORMAT ***/
   /*
      0, 2 = Not used
      2, 1 = Format string length
      3, x = Format string
   */
   strcpy(biffdata.string, formatstring);
   biffdata.length = strlen(biffdata.string);
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x02], "%c", biffdata.length);
   sprintf(&XLS4W_DATA[0x03], "%s", biffdata.string);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMAT + biffdata.length, XLS4W_DATA);

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wsaddformat >>\n\n");
#endif

   retshort(errcode);
   retint(formatindex);   /*** Index is zero based ***/
   return 2;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wswindowprotect(handle, windowprotect) returning errcode
*            handle        = WORKSHEET handle to set protection
*            windowprotect = 0 (no protection) or 1 (protected)
*
*  Purpose : Set window protection record and default XF records
*
*  Return  : errcode
*            errcode    = 0 for success, else for failed
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 03rd Jan 2007.
*
***************************************************************************/
int fgl_xls4w_wswindowprotect(nargs)
int nargs;
{
   short  errcode = 0;
   FILE   *handle;
   int    fglhandle = 0;
   long   filehandle = 0;
   short  windowprotect = 0;
   int    formatindex = -1;
   int    nfilepos = 0;
   int    nopcode = 0;
   int    nreclen = 0;
   int    nfilesize = 0;
   char   XLS4W_DATA[256];
   struct biffvar
   {
      short length;
      char  string[256];
   };
   
   struct biffvar biffdata;
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wswindowprotect >>\n");
#endif

   if (nargs != 2)  {
      fprintf(stderr, "fgl_xls4w_wswindowprotect: wrong number of arguments\n");
      exit(1);
   }

   popshort(&windowprotect);

   popint(&fglhandle);
   filehandle = fglhandle;
#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif
   handle = (FILE *)filehandle;

   /*** Validate input values ***/
   if (!((windowprotect >= 0) && (windowprotect <= 1)))
      windowprotect = 0;
      
   /*** Check to ensure correct writing sequence ***/
   /*** MUST be FORMAT record to continue ***/
   errcode = getbiffoccurs(handle, XLS4W_OPCODE_FORMAT, 0, &formatindex, &nfilepos, &nopcode, &nreclen, &nfilesize);

   if (!(((formatindex > 0) && (nopcode == 0x041E))) )
   {
      /*** Sequence error - MUST be FORMAT record ***/
      errcode = 0xFF;
      retshort(errcode);
      return 1;
   }    
      
   errcode = 0;
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   /*sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);*/
   SWAP_SHORT(windowprotect);
   copybyte(&XLS4W_DATA[0x00], &windowprotect);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_WINDOWPROTECT, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0x00, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x00 - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x01, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x01 - Font 0x01, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x01, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x02 - Font 0x01, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x02, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x03 - Font 0x02, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x02, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x04 - Font 0x02, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x05 - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x06 - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x07 - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x08 - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x09 - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x0A - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x0B - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x0C - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x0D - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0xF5, 0xFF, 0x20, 0xF4, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x0E - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x01, 0x00, 0x20, 0x00, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x0F - Font 0x00, Format 0x00 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x05, 0x21, 0xF5, 0xFF, 0x20, 0xF8, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x10 - Font 0x05, Format 0x21 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x05, 0x1F, 0xF5, 0xFF, 0x20, 0xF8, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x11 - Font 0x05, Format 0x1F */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x05, 0x20, 0xF5, 0xFF, 0x20, 0xF8, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x12 - Font 0x05, Format 0x20 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x05, 0x1E, 0xF5, 0xFF, 0x20, 0xF8, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x13 - Font 0x05, Format 0x1E */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x05, 0x0D, 0xF5, 0xFF, 0x20, 0xF8, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x14 - Font 0x05, Format 0x0D */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x13, 0x01, 0x00, 0x20, 0x04, 0x00, 0xCE, 0x00, 0x00);
   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);   /* XF record 0x15 - Font 0x00, Format 0x13 */
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wswindowprotect >>\n\n");
#endif

   retshort(errcode);
   return 1;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wsaddxf(args as follows) returning errcode, xfindex
*            handle      = WORKSHEET handle to format
*            fontindex   = Index to FONT record
*            formatindex = Index to FORMAT record
*            xfprotection = cell protection attributes
*            xfalignment  = cell aligment attributes
*            xfusedattrib = cell used attributes
*            xfarea       = cell area attributes
*            xfborder     = cell border attributes
*
*  Purpose : Add new XF definition to worksheet stream
*
*  Return  : errcode
*            errcode     = 0 for success, else for failed
*            xfindex     = index to the newly created xf if success
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 03rd Jan 2007.
*
***************************************************************************/
int fgl_xls4w_wsaddxf(nargs)
int nargs;
{
   short  errcode = 0;
   FILE   *handle;
   int    fglhandle = 0;
   long   filehandle = 0;
   int    ffindex = -1;
   short  fontindex = -1;
   short  formatindex = -1;
   short  xfprotection = 0;
   short  xfalignment = 0;
   short  xfusedattrib = 0;
   short  xfarea = 0;
   double dblxfborder = 0;
   unsigned int  xfborder = 0;
   int    xfindex = -1;
   int    nfilepos = 0;
   int    nopcode = 0;
   int    nreclen = 0;
   int    nfilesize = 0;
   char   XLS4W_DATA[256];
   struct biffvar
   {
      short length;
      char  string[256];
   };
   
   struct biffvar biffdata;
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wsaddxf >>\n");
#endif

   if (nargs != 8)  {
      fprintf(stderr, "fgl_xls4w_wsaddxf: wrong number of arguments\n");
      exit(1);
   }

   popdub(&dblxfborder);
   popshort(&xfarea);
   popshort(&xfusedattrib);
   popshort(&xfalignment);
   popshort(&xfprotection);
   popshort(&formatindex);
   popshort(&fontindex);
   
   popint(&fglhandle);
   filehandle = fglhandle;
#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif
   handle = (FILE *)filehandle;

   /*** Validate input values ***/
   if (!((dblxfborder >= 0x00) && (dblxfborder <= 0xFFFFFFFF)))
      xfborder = 0xC0C0C0C0;
   else
   {
      xfborder = dblxfborder;
      /* If colour not specified, default to
         system default colour for borders */
      if (xfborder & 0xF8000000 == 0x0)
         xfborder = xfborder | 0xC0000000;
      if (xfborder & 0x00F80000 == 0x0)
         xfborder = xfborder | 0x00C00000;
      if (xfborder & 0x0000F800 == 0x0)
         xfborder = xfborder | 0x0000C000;
      if (xfborder & 0x000000F8 == 0x0)
         xfborder = xfborder | 0x000000C0;
   }

   if (!(xfarea >= 0x0000))
      xfarea = 0xCE00;
      
   if (!((xfusedattrib >= 0x00) && (xfusedattrib <= 0x3F)))
      xfusedattrib = 0x3F;
      
   if (!((xfalignment >= 0x00) && (xfalignment <= 0xFF)))
      xfalignment = 0x20;
      
   if (!((xfprotection >= 0x00) && (xfprotection <= 0x07)))
      xfprotection = 0x00;

   /*** Check to ensure correct writing sequence ***/
   /*** XF record must be continuous ***/
   errcode = getbiffoccurs(handle, XLS4W_OPCODE_XF, 0, &xfindex, &nfilepos, &nopcode, &nreclen, &nfilesize);

   if (!(((xfindex > 0) && (nopcode == 0x0443) && \
         (nfilepos + nreclen + 4 == nfilesize) )) )
   {
      /*** Sequence error - MUST be XF record ***/
      errcode = 0xFF;
      retshort(errcode);
      retint(xfindex);
      return 2;
   }    

   /*** Validate font index ***/
   errcode = getbiffoccurs(handle, XLS4W_OPCODE_FONT, 0, &ffindex, &nfilepos, &nopcode, &nreclen, &nfilesize);
   if (!((fontindex >= 0) && (fontindex < ffindex) && (fontindex < 0xFF)))
      fontindex = 0x00;     /* Built-in Arial font */

   if (fontindex >= 4)      /* Font index 4 is by BIFF definition skipped */
      fontindex++;   
      
   /*** Validate format index ***/
   errcode = getbiffoccurs(handle, XLS4W_OPCODE_FORMAT, 0, &ffindex, &nfilepos, &nopcode, &nreclen, &nfilesize);
   if (!((formatindex >= 0) && (formatindex < ffindex) && (formatindex < 0xFF)))
      formatindex = 0x00;   /* Built-in "General" format */       
   
   errcode = 0;
   /*** XF ***/
   /*
      0, 1 = Index to FONT record
      1, 1 = Index to FORMAT record
      2, 2 = XF_TYPE_PROT
             [Mask]
             0x0001 - Cell is locked
             0x0002 - Formula is hidden
             0x0004 - Style XF (Cell XF if not set)
             0xFFF0 - Index to parent style XF (always FFF in style XF)
      4, 1 = XF_HOR_ALIGN, XF_VERT_ALIGN, XF_ORIENTATION
             [Mask]
             0x00 - XF_HOR_ALIGN - General
             0x01 - XF_HOR_ALIGN - Left
             0x02 - XF_HOR_ALIGN - Centred
             0x03 - XF_HOR_ALIGN - Right
             0x04 - XF_HOR_ALIGN - Filled
             0x05 - XF_HOR_ALIGN - Justified (BIFF4-8X)
             0x06 - XF_HOR_ALIGN - Centred across selection (BIFF4-8X)
             0x07 - XF_HOR_ALIGN - Distributed (BIFF8X)
             0x08 - Text is wrapped at right border
             0x00 - XF_VERT_ALIGN - Top
             0x10 - XF_VERT_ALIGN - Centred
             0x20 - XF_VERT_ALIGN - Bottom
             0x30 - XF_VERT_ALIGN - Justified (BIFF5-8X)
             0x40 - XF_VERT_ALIGN - Distributed (BIFF8X)
             0x00 - XF_ORIENTATION - Not rotated
             0x40 - XF_ORIENTATION - Letters are stacked top-to-bottom, but not rotated
             0x80 - XF_ORIENTATION - Text is rotated 90 degress counterclockwise
             0xC0 - XF_ORIENTATION - Text is rotated 90 degress clockwise
      5, 1 = XF_USED_ATTRIB - Set bit = attributes in XF will be used, else parent XF used
             0x01 - XF_USED_ATTRIB - Flag for number format
             0x02 - XF_USED_ATTRIB - Flag for font
             0x04 - XF_USED_ATTRIB - Flag for horizontal and vertical alignment, text wrap, 
                                     indentation, orientation, rotation and text direction
             0x08 - XF_USED_ATTRIB - Flag for border lines
             0x10 - XF_USED_ATTRIB - Flag for background area style
             0x20 - XF_USED_ATTRIB - Flag for cell protection (cell locked and formula hidden)
      6, 2 = XF_AREA
             0x003F - XF_AREA - Fill pattern (see documentation)
             0x07C0 - Colour index for pattern colour
             0xF800 - Colour index for pattern background
      8, 4 = XF_BORDER
             0x00000007 - XF_BORDER - Top line style
             0x000000F8 - XF_BORDER - Colour index for top line colour
             0x00000700 - XF_BORDER - Left line style
             0x0000F800 - XF_BORDER - Colour index for left line colour
             0x00070000 - XF_BORDER - Bottom line style
             0x00F80000 - XF_BORDER - Colour index for bottom line colour
             0x07000000 - XF_BORDER - Right line style
             0xF8000000 - XF_BORDER - Colour index for right line colour 
             
             REFERENCE
             =========
             Line STYLE
             0x00 - No Line
             0x01 - Thin
             0x02 - Medium
             0x03 - Dashed
             0x04 - Dotted
             0x05 - Thick
             0x06 - Double
             0x07 - Hair
   */
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   sprintf(&XLS4W_DATA[0x00], "%c%c", fontindex, formatindex);
   
   /*xfprotection = (xfprotection | 0xFFF0);*/
   SWAP_SHORT(xfprotection);
   copybyte(&XLS4W_DATA[0x02], &xfprotection);
   
   xfalignment = (xfalignment & 0x00FF);
   sprintf(&XLS4W_DATA[0x04], "%c", xfalignment);

   xfusedattrib = (xfusedattrib & 0x003F);
   sprintf(&XLS4W_DATA[0x05], "%c", xfusedattrib);
   
   SWAP_SHORT(xfarea);
   copybyte(&XLS4W_DATA[0x06], &xfarea);
   
   SWAP_INT(xfborder);
   copybyte(&XLS4W_DATA[0x08], &xfborder);
   
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_XF, XLS4W_DATA);

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wsaddxf >>\n\n");
#endif

   retshort(errcode);
   retint(xfindex);   /*** Index is zero based ***/
   return 2;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wsdefcolwidth(handle, defcolwidth) returning errcode
*            handle      = WORKSHEET handle to format
*            defcolwidth = the default column width to be default width
*                          to apply to columns (unless specifically set
*                          otherwise using COLINFO record)
*
*  Purpose : Sets the default column width for the worksheet
*
*  Return  : errcode
*            errcode    = 0 for success, else for failed
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 10th Jan 2007.
*
***************************************************************************/
int fgl_xls4w_wsdefcolwidth(nargs)
int nargs;
{
   short  errcode = 0;
   short  defcolwidth = 0;
   FILE   *handle;
   int    fglhandle = 0;
   long   filehandle = 0;
   char   XLS4W_DATA[256];
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wsdefcolwidth >>\n");
#endif

   if (nargs != 2)  {
      fprintf(stderr, "fgl_xls4w_wsdefcolwidth: wrong number of arguments\n");
      exit(1);
   }

   popshort(&defcolwidth);
   
   popint(&fglhandle);
   filehandle = fglhandle;
#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif
   handle = (FILE *)filehandle;
   
   /*** Validate input values ***/
   if (!((defcolwidth > 0x00) && (defcolwidth <= 0x8F)))
      defcolwidth = 0x08;

   memset(XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   /*** Add built in STYLE records ***/
   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c", 0x10, 0x80, 0x03, 0xFF);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_STYLE + 0x0002, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c", 0x11, 0x80, 0x06, 0xFF);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_STYLE + 0x0002, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c", 0x12, 0x80, 0x04, 0xFF);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_STYLE + 0x0002, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c", 0x13, 0x80, 0x07, 0xFF);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_STYLE + 0x0002, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c", 0x00, 0x80, 0x00, 0xFF);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_STYLE + 0x0002, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c", 0x14, 0x80, 0x05, 0xFF);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_STYLE + 0x0002, XLS4W_DATA);

   /*sprintf(&XLS4W_DATA[0x00], "%c%c", 0x08, 0x00);*/
   SWAP_SHORT(defcolwidth);
   copybyte(&XLS4W_DATA[0x00], &defcolwidth);
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_DEFCOLWIDTH, XLS4W_DATA);

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wsdefcolwidth >>\n");
#endif

   retshort(errcode);
   return 1;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wsaddcolinfo(args as follows) returning errcode, xfindex
*            handle       = WORKSHEET handle to format
*            firstcol     = Index to the first column in the range
*            lastcol      = Index to the last column in the range
*            colwidth     = Width of the columns in 1/256 of the width of the 
*                           zero character, using default font (ARIAL in this case)
*            xfindex      = Index to XF for default formatting
*            hidden       = (0-1) for hidden 
*            outline      = (0-7) for column outline
*            collapse     = (0-1) for collapse
*
*  Purpose : Column info setting for worksheet stream
*
*  Return  : errcode
*            errcode     = 0 for success, else for failed
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 10th Jan 2007.
*
***************************************************************************/
int fgl_xls4w_wsaddcolinfo(nargs)
int nargs;
{
   short  errcode = 0;
   FILE   *handle;
   int    fglhandle = 0;
   long   filehandle = 0;
   short  firstcol = -1;
   short  lastcol = -1;
   short  colwidth = 0;
   short  optionflag = 0;
   short  xfindex = -1;
   short  hidden = 0;
   short  outline = 0;
   short  collapse = 0;
   int    ffindex = -1;
   int    nfilepos = 0;
   int    nopcode = 0;
   int    nreclen = 0;
   int    nfilesize = 0;
   char   XLS4W_DATA[256];
   struct biffvar
   {
      short length;
      char  string[256];
   };
   
   struct biffvar biffdata;
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wsaddcolinfo >>\n");
#endif

   if (nargs != 8)  {
      fprintf(stderr, "fgl_xls4w_wsaddcolinfo: wrong number of arguments\n");
      exit(1);
   }

   popshort(&collapse);
   popshort(&outline);
   popshort(&hidden);
   popshort(&xfindex);
   popshort(&colwidth);
   popshort(&lastcol);
   popshort(&firstcol);
   
   popint(&fglhandle);
   filehandle = fglhandle;
#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif
   handle = (FILE *)filehandle;

   /*** Validate input values ***/
   if (!((collapse >= 0) && (collapse <= 1)))
      collapse = 0;
   
   if (!((outline >= 0) && (outline <= 7)))
      outline = 0;

   if (!((hidden >= 0) && (hidden <= 1)))
      hidden = 0;

   if (!((colwidth >= 0x00) && (colwidth <= 0x8FFF)))
      colwidth = 0x08;
      
   if (!((firstcol >= 1) && (firstcol <= 256)))
   {
      retshort(1);
      return 1;
   }

   if (!((lastcol >= firstcol) && (lastcol <= 256)))
   {
      retshort(1);
      return 1;
   }

   /* Adjust for zero based */
   firstcol--;
   lastcol--;
   
   /*** Check to ensure correct writing sequence ***/
   /*** COLINFO record must be continuous ***/
   errcode = getbiffoccurs(handle, XLS4W_OPCODE_COLINFO, 0, &ffindex, &nfilepos, &nopcode, &nreclen, &nfilesize);

   if (!(((ffindex > 0) && (nopcode == 0x007D) && \
        (nfilepos + nreclen + 4 == nfilesize) ) || \
        ((ffindex == 0) && (nopcode == 0x0055)) ) )
   {
      /*** Sequence error - MUST be COLINFO record OR DEFCOLWIDTH record ***/
      errcode = 0xFF;
      retshort(errcode);
      return 1;
   }    

   /*** Validate XF index ***/
   errcode = getbiffoccurs(handle, XLS4W_OPCODE_XF, 0, &ffindex, &nfilepos, &nopcode, &nreclen, &nfilesize);
   if (!((xfindex >= 0) && (xfindex < ffindex) && (xfindex < 0xFF)))
      xfindex = 0x000F; /* General format */
      
   errcode = 0;
   /*** COLINFO ***/
   /*
      0, 2 = Index to first column
      2, 2 = Index to last column
      4, 2 = Column width
      6, 2 = Index to XF
      8, 2 = Option Flags
             0x0001 - Columns are hidden
             0x0700 - Outline level of the columns (0=no outline)
             0x1000 - Columns are collapsed
     10, 2 = Not used
             
             REFERENCE
             =========
             Line STYLE
             0x00 - No Line
             0x01 - Thin
             0x02 - Medium
             0x03 - Dashed
             0x04 - Dotted
             0x05 - Thick
             0x06 - Double
             0x07 - Hair
   */
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));

   SWAP_SHORT(firstcol);
   copybyte(&XLS4W_DATA[0x00], &firstcol);

   SWAP_SHORT(lastcol);
   copybyte(&XLS4W_DATA[0x02], &lastcol);

   SWAP_SHORT(colwidth);
   copybyte(&XLS4W_DATA[0x04], &colwidth);

   SWAP_SHORT(xfindex);
   copybyte(&XLS4W_DATA[0x06], &xfindex);

   optionflag = 0x00;
   optionflag = (optionflag | hidden);
   optionflag = (optionflag | (outline << 8));
   optionflag = (optionflag | (collapse << 12));
   SWAP_SHORT(optionflag);
   copybyte(&XLS4W_DATA[0x08], &optionflag);

   sprintf(&XLS4W_DATA[0x0A], "%c%c", 0x00, 0x00);
   
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_COLINFO, XLS4W_DATA);

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wsaddcolinfo >>\n\n");
#endif

   retshort(errcode);
   return 1;

}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wsfmtend(handle) returning errcode
*            handle     = WORKSHEET handle to format
*
*  Purpose : Construct end of formatting section for WORKSHEET
*
*  Return  : errcode
*            errcode    = 0 for success, else for failed
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 28th Dec 2006.
*
***************************************************************************/
int fgl_xls4w_wsfmtend(nargs)
int nargs;
{
   short  errcode = 0;
   FILE   *handle;
   int    fglhandle = 0;
   long   filehandle = 0;
   char   XLS4W_DATA[256];
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wsfmtend >>\n");
#endif

   if (nargs != 1)  {
      fprintf(stderr, "fgl_xls4w_wsfmtend: wrong number of arguments\n");
      exit(1);
   }

   popint(&fglhandle);
   filehandle = fglhandle;
#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif
   handle = (FILE *)filehandle;
   
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_DIMENSIONS, XLS4W_DATA);

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wsfmtend >>\n");
#endif

   retshort(errcode);
   return 1;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wswrite(handle, row, col, xfindex, fvalue, fvaluetype, value, valuetype) returning errcode
*            handle     = the file handle to the worksheet stream
*            row        = the row number (0 based)
*            col        = the col number (0 based)
*            xfindex    = the index to the XF format to apply to this cell
*            fvalue     = the result of the formula expression if valuetype = xlsFormula
*                         and value is formula expression
*            fvaluetype = the data type for formula result (0=INTEGER, 1=NUMBER, 2=STRING, 6=FORMULA)
*            value      = the actual value to populate to this cell
*            valuetype  = the data type for value (0=INTEGER, 1=NUMBER, 2=STRING, 6=FORMULA)
*
*  Purpose : Write cell value to worksheet stream
*
*  Return  : errcode
*            errcode    = 0 for success, else for failed
*
*  Author  : WM Thum
*
*  History : Created on 27th Dec 2006.
*
***************************************************************************/
int fgl_xls4w_wswrite(nargs)
int nargs;
{

#define xlsInteger  0 /* Obsolete - use encoded RK */
#define xlsNumber   1
#define xlsText     2
#define xlsDate     4
#define xlsBoolean  5
#define xlsFormula  6
#define xlsError    7

#define xlsError_NULL    0x00
#define xlsError_DIV0    0x07
#define xlsError_VALUE   0x0F
#define xlsError_REF     0x17
#define xlsError_NAME    0x1D
#define xlsError_NUM     0x24
#define xlsError_NA      0x2A

   short  errcode = 0;
   char   filename[FILENAME_MAX];
   FILE   *handle;
   int    fglhandle = 0;
   long   filehandle = 0;
   short  i, j, k;
   short  valuetype;
   int    intvalue = 0;
   long   longvalue = 0;
   float  flovalue = 0;
   double dblvalue = 0;
   double dblwork = 0;
   short  fvaluetype;
   double fdblvalue = 0;
   short  rkencode = 0;
   short  xfindex = -1;
   unsigned short  row = 0;
   unsigned short  col = 0;
   short  pos = 0;
   short  numbers = 0;
   struct biffvar
   {
      short length;
      char  string[256];
   };
   
   struct biffvar biffdata;
   struct biffvar fbiffdata;
   unsigned char *ptr;
   
   char *token;
   stackT stack;
   stackElementT element;
   stackElementT selement;

   char   XLS4W_DATA[256];
   char   XLS4W_TOKEN[256];
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wswrite >>\n");
#endif

   if (nargs != 8)  {
      fprintf(stderr, "fgl_xls4w_wswrite: wrong number of arguments\n");
      exit(1);
   }

   /* Get valuetype */
   popshort(&valuetype);
#ifdef DEBUG
   printf("valuetype = %d\n",valuetype);
#endif
   
   if (!((valuetype == xlsNumber) || (valuetype == xlsDate) || \
       (valuetype == xlsText) || (valuetype == xlsFormula) || \
       (valuetype == xlsBoolean) || (valuetype == xlsError)))
   {
      for (row=1;row<=nargs-1;row++)
         popquote(biffdata.string, sizeof(biffdata.string));
      retshort(1);
      return 1;
   }

   /* Get actual value */
   if ((valuetype == xlsNumber) || (valuetype == xlsDate))
   {
      popdub(&dblvalue);
   }
      
   if (valuetype == xlsBoolean)
   {
      popint(&intvalue);
      if (!((intvalue== 0) || (intvalue == 1)))
      {
         /* Invalid TRUE or FALSE given */
         for (row=1;row<=nargs-2;row++)
            popquote(biffdata.string, sizeof(biffdata.string));
         retshort(1);
         return 1;
      }
   }

   if (valuetype == xlsError)
   {
      popint(&intvalue);
      if (!((intvalue == xlsError_NULL) || (intvalue == xlsError_DIV0) || \
          (intvalue == xlsError_VALUE) || (intvalue == xlsError_REF) || \
          (intvalue == xlsError_NAME) || (intvalue == xlsError_NUM) || \
          (intvalue == xlsError_NA)))
      {
         /* Invalid ERROR CODE given */
         for (row=1;row<=nargs-2;row++)
            popquote(biffdata.string, sizeof(biffdata.string));
         retshort(1);
         return 1;
      }
   }
      
   if ((valuetype == xlsText) || (valuetype == xlsFormula))
   {
      /*** Stores STRING or FORMULA EXPRESSION ***/
      popquote(biffdata.string, sizeof(biffdata.string));
      clipped(biffdata.string);
   }  

   /* Get fvaluetype */
   popshort(&fvaluetype);
#ifdef DEBUG
   printf("fvaluetype = %d\n",fvaluetype);
#endif
   
   if (!((fvaluetype == xlsNumber) || \
       (fvaluetype == xlsText) || (fvaluetype == xlsDate) || \
       (fvaluetype = xlsBoolean) || (fvaluetype == xlsError)))
   {
      for (row=1;row<=nargs-3;row++)
         popquote(biffdata.string, sizeof(biffdata.string));
      /* Do not allow formula type */
      retshort(1);
      return 1;
   }
   /* Get formula value */
   if ((fvaluetype == xlsText))
   {
      popquote(fbiffdata.string, sizeof(fbiffdata.string));
      clipped(fbiffdata.string);
   }  
   else
      popdub(&fdblvalue);
      
   popshort(&xfindex);    /* Get XF index */
   popshort(&col);        /* Get column */
   popshort(&row);        /* Get row */
#ifdef DEBUG
   printf("row = %d, col = %d, xfindex = %d\n",row, col, xfindex);
#endif
   
   if ((row <= 0) || (col <= 0) || (row > 65535) || (col > 256))
   {
      /* Invalid cell reference */
      retshort(1);
      return 1;
   }

   /* Make the reference to be 1 based */
   row--;
   col--;
   
   /* Get worksheet handle */
   popint(&fglhandle);
   filehandle = fglhandle;
#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif
   handle = (FILE *)filehandle;
   
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   SWAP_SHORT(row);
   copybyte(&XLS4W_DATA[0x00], &row);

   SWAP_SHORT(col);
   copybyte(&XLS4W_DATA[0x02], &col);

   if (xfindex < 0)
   {
      /* If negative value specified, auto select */
      if (valuetype == xlsDate)
         xfindex = 0x0015; /* Date format dd-mmm-yy */
      else
         xfindex = 0x000F; /* General format */
   }
#ifdef DEBUG
   printf("xfindex after auto = %d\n",xfindex);
#endif

   SWAP_SHORT(xfindex);
   copybyte(&XLS4W_DATA[0x04], &xfindex);
   
   if (valuetype == xlsNumber)
   {
      copybyte(&longvalue, &dblvalue);

      rkencode = 0;
      if ((longvalue & 0x00000003FFFFFFFF) == 0x00)
      {
         rkencode = 1;
         intvalue = (longvalue >> 32);   /* RK encoded */
      }
      
      if (rkencode == 0)
      {
         dblwork = 100 * dblvalue;
         copybyte(&longvalue, &dblwork);
         if ((longvalue & 0x00000003FFFFFFFF) == 0x00)
         {
            rkencode = 1;
            intvalue = (longvalue >> 32) + 0x01;
         }
      }
      
      if (rkencode == 0)
      {
         dblwork = floor(dblvalue);
         if (dblvalue - dblwork == 0)
         {
            if ((dblwork >=0 && dblwork <= ((2^30) - 1)) || \
               (dblwork <=0 && dblwork >= -1*((2^29) - 1)))
            {
               rkencode = 1;
               intvalue = dblwork;
               intvalue = (intvalue << 2) + 0x02;
            }
         }
      }
         
      if (rkencode == 0)
      {  
         dblwork = floor(dblvalue * (double)100);
         if (((dblvalue * (double)100) - dblwork) == 0)
         {
            if ((dblwork >=0 && dblwork <= ((2^32) - 1)) || \
               (dblwork <=0 && dblwork >= -1*((2^31) - 1)))
            {
               rkencode = 1;
               intvalue = dblwork;
               intvalue = (intvalue << 2) + 0x03;
            }
         }
      }
      
      if (rkencode == 0)
      {
         SWAP_DOUBLE(dblvalue);
         copybyte(&XLS4W_DATA[0x06], &dblvalue);
         errcode+= BIFFRECORD(handle, XLS4W_OPCODE_NUMBER, XLS4W_DATA);
      }
      else
      {
         SWAP_INT(intvalue);
         copybyte(&XLS4W_DATA[0x06], &intvalue);
         errcode+= BIFFRECORD(handle, XLS4W_OPCODE_RK, XLS4W_DATA);
      }
   }
   
   if (valuetype == xlsDate)
   {
      intvalue = dblvalue + 1;
      intvalue = (intvalue << 2) | 0x02;
      /*** DATEMODE must be set to 0x0000 for base date 31-Dec-1899 = same as Informix ***/
      SWAP_INT(intvalue);
      copybyte(&XLS4W_DATA[0x06], &intvalue);
      errcode+= BIFFRECORD(handle, XLS4W_OPCODE_RK, XLS4W_DATA);
   }

   if (valuetype == xlsBoolean)
   {
      sprintf(&XLS4W_DATA[0x06], "%c", intvalue);
      sprintf(&XLS4W_DATA[0x07], "%c", 0);
      errcode+= BIFFRECORD(handle, XLS4W_OPCODE_BOOLERR, XLS4W_DATA);
   }

   if (valuetype == xlsError)
   {
      sprintf(&XLS4W_DATA[0x06], "%c", intvalue);
      sprintf(&XLS4W_DATA[0x07], "%c", 1);
      errcode+= BIFFRECORD(handle, XLS4W_OPCODE_BOOLERR, XLS4W_DATA);
   }

#ifdef DEBUG
   printf("After write integer\n");
#endif

   if (valuetype == xlsFormula)
   {
      /*** Populate result segment ***/
      if (fvaluetype == xlsText)
         sprintf(&XLS4W_DATA[0x06], "%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xFF, 0xFF);

      if (fvaluetype == xlsBoolean)
      {
         sprintf(&XLS4W_DATA[0x06], "%c%c", 0x01, 0x00);
         if (fdblvalue == 0)
            sprintf(&XLS4W_DATA[0x08], "%c", 0x00); 
         else
            sprintf(&XLS4W_DATA[0x08], "%c", 0x01);
         sprintf(&XLS4W_DATA[0x09], "%c%c%c%c%c", 0x00, 0x00, 0x00, 0xFF, 0xFF);
      }

      if (fvaluetype == xlsError)
      {
         sprintf(&XLS4W_DATA[0x06], "%c%c", 0x02, 0x00);
         if ((fdblvalue == xlsError_NULL) || (fdblvalue == xlsError_DIV0) || \
             (fdblvalue == xlsError_VALUE) || (fdblvalue == xlsError_REF) || \
             (fdblvalue == xlsError_NAME) || (fdblvalue == xlsError_NUM) || \
             (fdblvalue == xlsError_NA))
         {
            sprintf(&XLS4W_DATA[0x08], "%c", fdblvalue);
         }   
         else
         {
            retshort(1);
            return 1;
         }     
         sprintf(&XLS4W_DATA[0x09], "%c%c%c%c%c", 0x00, 0x00, 0x00, 0xFF, 0xFF);
      }

      if ((fvaluetype == xlsInteger) || (fvaluetype == xlsNumber) || \
          (fvaluetype == xlsDate))
      {
         SWAP_DOUBLE(fdblvalue);
         copybyte(&XLS4W_DATA[0x06], &fdblvalue);
      }
      
      /*** Populate recalculate option segment ***/
      sprintf(&XLS4W_DATA[0x0E], "%c%c", 0x00, 0x00);

      /*** Populate formula token segment ***/
      if (biffdata.string[0] != '=')
      {
         /* Formula expression MUST begin with "=" */
         retshort(1);
         return 1;
      }
    
      /* Init stack with max size of 64 elements for RPN expression processing */
      StackInit(&stack, 64);

      /* 
         biffdata.string = formula expression
         struct element  = store formula token
         struct stack    = stack operations
         XLS4W_DATA      = store actual token array as understood by Excel
      */    
      token = strtok(biffdata.string, " ");
      if (token == NULL)
      {
         retshort(1);
         return 1;
      }
      else
      {
         if (strcmp(token, "=") != 0)
         {
            retshort(1);
            return 1;
         }  
      }
      
      pos = -1;      /* Pointer to final string token position */
      numbers = 0;   /* Keeps count of how many constant or reference argument for the function */
      /*** Initialize token string ***/
      memset(&XLS4W_TOKEN, 0, sizeof(XLS4W_TOKEN));
      while ((token = strtok(NULL, " ")) != NULL)
      {
         /*  RPN rules
             ============================================================
             1. Variables are copied to the output 
             2. Left parentheses are always pushed onto the stack 
             3. When a right parenthesis is encountered, the symbol at 
                the top of the stack is popped off the stack and copied to 
                the output. Repeat until the symbol at the top of the 
                stack is a left parenthesis. When that occurs, both 
                parentheses are discarded. 
             4. Otherwise, if the symbol being scanned has a higher 
                precedence than the symbol at the top of the stack, 
                the symbol being scanned is pushed onto the stack and 
                the scan pointer is advanced. 
             5. If the precedence of the symbol being scanned is lower 
                than or equal to the precedence of the symbol at the top 
                of the stack, one element of the stack is popped to the 
                output; the scan pointer is not advanced. Instead, the 
                symbol being scanned will be compared with the new top 
                element on the stack. 
             6. When the terminating symbol is reached on the input scan, 
                the stack is popped to the output until the terminating 
                symbol is also reached on the stack. 
                Then the algorithm terminates. 
             7. If the top of the stack is a left parenthesis and the 
                terminating symbol is scanned, or a right parenthesis 
                is scanned when the terminating symbol is at the top 
                of the stack, the parentheses of the original expression 
                were unbalanced and an unrecoverable error has occurred.
                
                NOTE: Operator precedence
                =========================
                When expressions contain operators from more than one category, 
                arithmetic operators are evaluated first, comparison operators 
                are evaluated next, and logical operators are evaluated last. 
                Comparison operators all have equal precedence; that is, they 
                are evaluated in the left-to-right order in which they appear. 
                Arithmetic and logical operators are evaluated in the following 
                order of precedence
                
                Arithmetic                         Comparison                      Logical 
                --------------------------------------------------------------------------
                Exponentiation (^)                 Equality (=)                    Not 
                Negation (-)                       Inequality (<>)                 And 
                Multiplication and division (*, /) Less than (<)                   Or 
                Integer division (\)               Greater than (>)                Xor 
                Modulus arithmetic (Mod)           Less than or equal to (<=)      Eqv 
                Addition and subtraction (+, -)    Greater than or equal to (>=)   Imp 
                String concatenation (&)           Is                              & 

         */
         errcode+= gettoken(token, &element);

         if (element.length <= 0)
         {
            ; /* Error - errcode should return 1 as well */
         }
         else
         {
            switch (element.data[0x00])
            {
               case tInt:
               case tNumber:
               case tUplus:
               case tUminus:
               case tPercent:
               case tMissArg:
               case tStr:
               case tErr:
               case tBool:
               case tRefV:
               case tAreaV:
               case tAreaR:
                  /*numbers++;  Keeps track of how many arguments */
                  for (i = 0; i < element.length; i++)
                  {
                     pos++;
                     XLS4W_TOKEN[pos] = element.data[i];
                  }
                  break;

               case '(':
               case tEQ:
               case tLT:
               case tLE:
               case tGT:
               case tGE:
               case tNE:
                  StackPush(&stack, element); 
                  break;

               case ',':
                  numbers++;
                  while (!StackIsEmpty(&stack)) 
                  {
                     if ((stack.contents[stack.top].data[0x00] == tFuncVarV) || \
                         (stack.contents[stack.top].data[0x00] == tFuncV) || \
                         (stack.contents[stack.top].data[0x00] == tAttr))
                        break;
                     else
                     {
                        selement = StackPop(&stack);
                        for (i = 0; i < selement.length; i++)
                        {
                           pos++;
                           XLS4W_TOKEN[pos] = selement.data[i];
                        }
                     }
                  }
                  break;

               case tAttr:
               case tFuncVarV:
                  numbers = 1;
                  StackPush(&stack, element); 
                  break;

               case tFuncV:
                  if ((element.data[0x01] == tFuncNA) || \
                      (element.data[0x01] == tFuncPI) || \
                      (element.data[0x01] == tFuncTRUE) || \
                      (element.data[0x01] == tFuncFALSE) || \
                      (element.data[0x01] == tFuncRAND) || \
                      (element.data[0x01] == tFuncNOW))
                  {
                     /* Treat as constant */
                     for (i = 0; i < element.length; i++)
                     {
                        pos++;
                        XLS4W_TOKEN[pos] = element.data[i];
                     }
                  }
                  else
                  {
                     /* Treat as function */
                     StackPush(&stack, element); 
                  }
                  break;

               case tParen:
                  while (!StackIsEmpty(&stack)) 
                  {
                     selement = StackPop(&stack);
                  
                     if (selement.data[0x00] == '(')
                     {
                        /*** Found left parentheses, stop POP ***/
                        pos++;
                        XLS4W_TOKEN[pos] = tParen;
                        break;
                     }

                     if ((selement.data[0x00] == tAttr) && \
                         (selement.data[0x01] == tAttrSum))
                     {
                        if (numbers > 1)
                        {
                           /* Need to use tFuncVarV */
                           selement.data[0x00] = tFuncVarV;
                           selement.data[0x01] = (numbers & 0x7F);
                           selement.data[0x02] = tFuncSUM;
                           selement.data[0x03] = 0x00;
                           selement.length = 4;
                        }
                        /* Use tAttrSum */
                        for (i = 0; i < selement.length; i++)
                        {
                           pos++;
                           XLS4W_TOKEN[pos] = selement.data[i];
                        }
                        break;
                     }

                     if ((selement.data[0x00] == tFuncVarV))
                     {
                        selement.data[0x01] = (numbers & 0x7F);
                        for (i = 0; i < selement.length; i++)
                        {
                           pos++;
                           XLS4W_TOKEN[pos] = selement.data[i];
                        }
                        break;
                     }

                     for (i = 0; i < selement.length; i++)
                     {
                        pos++;
                        XLS4W_TOKEN[pos] = selement.data[i];
                     }
                  }
                  break;

               case tPower:
                  StackPush(&stack, element); 
                  break;

               case tMul:
               case tDiv:         
                  if (!StackIsEmpty(&stack))
                  {
                     if ((stack.contents[stack.top].data[0x00] == tPower) || \
                         (stack.contents[stack.top].data[0x00] == tMul) || \
                         (stack.contents[stack.top].data[0x00] == tDiv))
                     {
                        /* Current operand is lower or equal precedence, pop top of stack and push current to stack */ 
                        selement = StackPop(&stack);
                        for (i = 0; i < selement.length; i++)
                        {
                           pos++;
                           XLS4W_TOKEN[pos] = selement.data[i];
                        }
                        StackPush(&stack, element);
                     }
                     else
                     {
                        /* Current operand is higher precedence, push to stack */
                        StackPush(&stack, element);
                     }
                  }
                  else
                  {
                      StackPush(&stack, element);
                  } 
                  break;            

               case tAdd:
               case tSub:
                  if (!StackIsEmpty(&stack))
                  {
                     if ((stack.contents[stack.top].data[0x00] == tPower) || \
                         (stack.contents[stack.top].data[0x00] == tMul) || \
                         (stack.contents[stack.top].data[0x00] == tDiv) || \
                         (stack.contents[stack.top].data[0x00] == tAdd) || \
                         (stack.contents[stack.top].data[0x00] == tSub))
                     {
                        /* Current operand is lower or equal precedence, pop top of stack and push current to stack */ 
                        selement = StackPop(&stack);
                        for (i = 0; i < selement.length; i++)
                        {
                           pos++;
                           XLS4W_TOKEN[pos] = selement.data[i];
                        }
                        StackPush(&stack, element);
                     }
                     else
                     {
                        /* Current operand is higher precedence, push to stack */
                        StackPush(&stack, element);
                     }
                  }
                  else
                  {
                     StackPush(&stack, element); 
                  }
                  break;
                   
               case tConcat:
                  if (!StackIsEmpty(&stack))
                  {
                     if ((stack.contents[stack.top].data[0x00] == tPower) || \
                         (stack.contents[stack.top].data[0x00] == tMul) || \
                         (stack.contents[stack.top].data[0x00] == tDiv) || \
                         (stack.contents[stack.top].data[0x00] == tAdd) || \
                         (stack.contents[stack.top].data[0x00] == tSub))
                     {
                        /* Current operand is lower or equal precedence, pop top of stack and push current to stack */ 
                        selement = StackPop(&stack);
                        for (i = 0; i < selement.length; i++)
                        {
                           pos++;
                           XLS4W_TOKEN[pos] = selement.data[i];
                        }
                        StackPush(&stack, element);
                     }
                     else
                     {
                        /* Current operand is higher precedence, push to stack */
                        StackPush(&stack, element);
                     }
                  }
                  else
                  {
                     StackPush(&stack, element); 
                  }
                  break;
                   
               default:
                  if (!StackIsEmpty(&stack))
                  {
                    /* Assume current operand is lower or equal precedence, pop top of stack and push current to stack */ 
                     selement = StackPop(&stack);
                     for (i = 0; i < selement.length; i++)
                     {
                        pos++;
                        XLS4W_TOKEN[pos] = selement.data[i];
                     }
                     StackPush(&stack, element);
                  }
                  else
                  {
                      StackPush(&stack, element);
                  } 
                  break;
            }  /* End of case */             
         }     /* End of processing recognized token */
         

      }

      /* Pop all entries from stack */
      while (!StackIsEmpty(&stack)) 
      {
         selement = StackPop(&stack);
         for (i = 0; i < selement.length; i++)
         {
            pos++;
            XLS4W_TOKEN[pos] = selement.data[i];
         }
      }
      
      i = (pos + 1);
      SWAP_SHORT(i);
      copybyte(&XLS4W_DATA[0x10], &i);
      for (i = 0; i <= pos; i++)
      {
         XLS4W_DATA[0x12 + i] = XLS4W_TOKEN[i];
      }
      StackDestroy(&stack);
      errcode+= BIFFRECORD(handle, XLS4W_OPCODE_FORMULA + pos + 1, XLS4W_DATA);
   
      if (fvaluetype == xlsText)
      {
         /* Add STRING record if formula result is a string */
         memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
         
         fbiffdata.length = strlen(fbiffdata.string);
         SWAP_SHORT(fbiffdata.length);
         copybyte(&XLS4W_DATA[0x00], &fbiffdata.length);
         sprintf(&XLS4W_DATA[0x02], "%s", fbiffdata.string);
         errcode+= BIFFRECORD(handle, XLS4W_OPCODE_STRING + strlen(fbiffdata.string), XLS4W_DATA);
      }
   }

   if (valuetype == xlsText)
   {
      biffdata.length = strlen(biffdata.string);
      if (biffdata.length == 0)
      {
         /* BLANK record */
         errcode+= BIFFRECORD(handle, XLS4W_OPCODE_BLANK, XLS4W_DATA);
      }
      else
      {
         /* LABEL record */
         SWAP_SHORT(biffdata.length);
         copybyte(&XLS4W_DATA[0x06], &biffdata.length);
         sprintf(&XLS4W_DATA[0x08], "%s", biffdata.string);
         errcode+= BIFFRECORD(handle, XLS4W_OPCODE_LABEL + strlen(biffdata.string), XLS4W_DATA);
      }
   }

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wswrite >>\n\n");
#endif

   retshort(errcode);
   return 1;
}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wbclose(wbhandle, wshandle1, wshandle2, ...) returning errcode
*            wbhandle                  = WORKBOOK handle
*            wshandle1, wshandle2, ... = WORKSHEET handle
*
*  Purpose : Close and save WORKBOOK and WORKSHEET streams
*
*  Return  : errcode
*            errcode    = 0 for success, else for failed
*
*  IMPORTANT NOTE:
*            1. WORKBOOK handle must be the 1st parameter
*            2. WORKSHEET handle must be at least one and cannot exceed 32
*
*  Author  : WM Thum
*
*  History : Created on 22th Dec 2006.
*
***************************************************************************/
int fgl_xls4w_wbclose(nargs)
int nargs;
{
   short  errcode = 0;
   char   worksheetname[32][32];   /* Max of 31 chars as supported by Excel 2000 */
   FILE   *wbhandle, *wshandle[32];
   int    i, j, k, l, m, n;
   int    wscount = 0;
   int    wsloop = 0;
   int    wsoffset = 0;
   int    wsnamelen = 0;
   int    wssize = 0;
   int    fglhandle = 0;
   long   filehandle = 0;
   char   XLS4W_DATA[256];
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wbclose >>\n");
#endif

   if (nargs < 2)  {
      fprintf(stderr, "fgl_xls4w_wbclose: wrong number of arguments\n");
      exit(1);
   }

   for (wsloop=0; wsloop<nargs; wsloop++)  
   {
         popint(&fglhandle);
         filehandle = fglhandle;
#ifdef V64
         filehandle = filehandle - (pow(2,31)-1);
#endif
         if (wsloop == nargs - 1)
            wbhandle = (FILE *)filehandle;
         else
            wshandle[wsloop] = (FILE *)filehandle;
   }
   wscount = nargs - 1;

   /*** Count length of BOUNDSHEET BLOCK ***/
   wsoffset = 0;
   for (wsloop=wscount-1; wsloop>=0; wsloop--)
   {
      fseek(wshandle[wsloop], 8, SEEK_SET);   /* Read worksheet name length */
      wsnamelen=fgetc(wshandle[wsloop]);
      fread(worksheetname[wsloop], wsnamelen, 1, wshandle[wsloop]);
      worksheetname[wsloop][wsnamelen] = '\0';
      wsoffset = wsoffset + 2 + 2 + 1 + wsnamelen;       /* Opcode = 2; Length = 2; WorksheetName Length = 1; */
   }

   /*** Add all fixed record size to offset variable to get BLOCK SIZE for WORKBOOK ***/
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_BOF);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_WRITEACCESS);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_CODEPAGE);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_SHEETSOFFSET);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN0038);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_WINDOW1);
   for (wsloop=wscount; wsloop>0; wsloop--)
   {
      wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN0038);
      wsoffset+= getbiffdatalen(XLS4W_OPCODE_WINDOW1);
      wsoffset+= getbiffdatalen(XLS4W_OPCODE_WINDOW2);
      wsoffset+= getbiffdatalen(XLS4W_OPCODE_SELECTION);
   }
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_CALCMODE);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_CALCCOUNT);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_REFMODE);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_ITERATION);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_DELTA);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_SAVERECALC);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN0046);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN0047);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN0049);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN0048);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN004A);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN004B);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN004C);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN0039);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN004E);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN004F);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN008A);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN00A8);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_UNKNOWN008B);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_BACKUP);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_WINDOWPROTECT);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_PROTECT);
   wsoffset+= getbiffdatalen(XLS4W_OPCODE_PASSWORD);
   /*wsoffset = 0x0169 + wsoffset;*/              /* Add fixed header components */

#ifdef DEBUG
   printf("worksheet offset : %d\n",wsoffset);
#endif

   /*** Write WORKBOOK header BLOCK ***/
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   SWAP_INT(wsoffset);
   /*sprintf(&XLS4W_DATA[0x00], "%s", &wsoffset);*/
   copybyte(&XLS4W_DATA[0x00], &wsoffset);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_SHEETSOFFSET, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c", 0x00, 0x00, 0x00, 0x01);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN0038, XLS4W_DATA);
   
   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x2D, 0x00, 0x5B, 0x3B, 0xFD, 0x20, 0x00, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_WINDOW1, XLS4W_DATA);
   
   for (wsloop=wscount; wsloop>0; wsloop--)
   {
      sprintf(&XLS4W_DATA[0x00], "%c", wsloop);
      sprintf(&XLS4W_DATA[0x01], "%c%c%c", 0x00, 0x10, 0x00);
      errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN0038, XLS4W_DATA);
   
      sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x2D, 0x00, 0x5B, 0x3B, 0xFD, 0x20, 0x04, 0x00);
      errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_WINDOW1, XLS4W_DATA);
   
      sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0xB6, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00);
      errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_WINDOW2, XLS4W_DATA);
   
      sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00);
      sprintf(&XLS4W_DATA[0x0A], "%c%c%c%c%c", 0x00, 0x00, 0x00, 0x00, 0x00);
      errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_SELECTION, XLS4W_DATA);
   }

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_CALCMODE, XLS4W_DATA);
   
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x64, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_CALCCOUNT, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_REFMODE, XLS4W_DATA);
   
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_ITERATION, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c", 0xFC, 0xA9, 0xF1, 0xD2, 0x4D, 0x62, 0x50, 0x3F);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_DELTA, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_SAVERECALC, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN0046, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN0047, XLS4W_DATA);
   
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN0049, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN0048, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN004A, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x04, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN004B, XLS4W_DATA);
   
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x2F, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN004C, XLS4W_DATA);
   
   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN0039, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x02, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN004E, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN004F, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x02, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN008A, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x01, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN00A8, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_UNKNOWN008B, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_BACKUP, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_WINDOWPROTECT, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_PROTECT, XLS4W_DATA);

   sprintf(&XLS4W_DATA[0x00], "%c%c", 0x00, 0x00);
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_PASSWORD, XLS4W_DATA);
   
#ifdef DEBUG
   printf("Begin to write BOUNDSHEET\n",wsoffset);
#endif
   /*** Write BOUNDSHEET record to WORKBOOK header BLOCK ***/
   for (wsloop=wscount-1; wsloop>=0; wsloop--)
   {
      wsnamelen = strlen(worksheetname[wsloop]);
      sprintf(&XLS4W_DATA[0x00], "%c", wsnamelen);
      sprintf(&XLS4W_DATA[0x01], "%s", worksheetname[wsloop]);
      errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_BOUNDSHEET + wsnamelen, XLS4W_DATA);
   }

#ifdef DEBUG
   printf("Begin to bind worksheet\n",wsoffset);
#endif

   /*** Bind each WORKSHEET in ORDER into WORKBOOK stream ***/
   for (wsloop=wscount-1; wsloop>=0; wsloop--)
   {
      fseek(wshandle[wsloop], 0, SEEK_END);   /* Make sure at end of file */
      
      /*** Need to add ROW records here ***/


      /*** Need to add RK, LABEL, NUMBER, FORMULA records here ***/
  

      sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x2D, 0x00, 0x5B, 0x3B, 0xFD, 0x20, 0x00, 0x00);
      errcode+= BIFFRECORD(wshandle[wsloop], XLS4W_OPCODE_WINDOW1, XLS4W_DATA);

      sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0xB6, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00);
      errcode+= BIFFRECORD(wshandle[wsloop], XLS4W_OPCODE_WINDOW2, XLS4W_DATA);

      sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00);
      sprintf(&XLS4W_DATA[0x0A], "%c%c%c%c%c", 0x00, 0x00, 0x00, 0x00, 0x00);
      errcode+= BIFFRECORD(wshandle[wsloop], XLS4W_OPCODE_SELECTION, XLS4W_DATA);

      /*
      sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x00, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF);
      sprintf(&XLS4W_DATA[0x0A], "%c%c%c%c%c%c%c%c%c%c", 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF);
      sprintf(&XLS4W_DATA[0x14], "%c%c%c%c%c%c%c%c%c%c", 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF);
      sprintf(&XLS4W_DATA[0x1E], "%c%c%c%c", 0xFF, 0xFF, 0xFF, 0xFF);
      */
      sprintf(&XLS4W_DATA[0x00], "%c%c%c%c%c%c%c%c%c%c", 0x20, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00);
      sprintf(&XLS4W_DATA[0x0A], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00);
      sprintf(&XLS4W_DATA[0x14], "%c%c%c%c%c%c%c%c%c%c", 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00);
      sprintf(&XLS4W_DATA[0x1E], "%c%c%c%c", 0x00, 0x00, 0x00, 0x00);
      errcode+= BIFFRECORD(wshandle[wsloop], XLS4W_OPCODE_GCW, XLS4W_DATA);

      /*** Update SHEETHDR record (bytes 4-7) with worksheet size ***/
      wsnamelen = strlen(worksheetname[wsloop]);
      fseek(wshandle[wsloop], 0, SEEK_END);   /* Return to end of file */
      wssize = ftell(wshandle[wsloop]);       /* Get total worksheet size */
      wsoffset = wssize + 4 - (4 + 5 + wsnamelen);   /* Add 4 bytes for EOF & MINUS SHEETHDR record size */
      SWAP_INT(wsoffset);
      fseek(wshandle[wsloop], 4, SEEK_SET);   /* Return to BOF + 4 bytes */
      fwrite(&wsoffset, sizeof(wsoffset), 1, wshandle[wsloop]);
      fseek(wshandle[wsloop], 0, SEEK_SET);   /* Return to BOF */

#ifdef DEBUG
      printf("Bind loop - wssize = %d\n", wssize);
      wsnamelen = ftell(wbhandle);
      printf("A wbhandle pos = %d\n",wsnamelen);
      wsnamelen = ftell(wshandle[wsloop]);
      printf("A wshandle pos = %d\n",wsnamelen);
      wsnamelen = 0;
#endif

      /*** Bind worksheet records to workbook ***/
      wsnamelen = 0;
      memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
      while( !feof(wshandle[wsloop]) ) 
      {
         wsnamelen++;
         if (wsnamelen > wssize)
            break;
         fputc( fgetc(wshandle[wsloop]), wbhandle );
      }
#ifdef DEBUG
      printf("B size added = %d\n",wsnamelen);
      wsnamelen = ftell(wbhandle);
      printf("B wbhandle pos = %d\n",wsnamelen);
      wsnamelen = ftell(wshandle[wsloop]);
      printf("B wshandle pos = %d\n",wsnamelen);
      wssize = 0;
      wsnamelen = 0;
      i = getbiffoccurs(wshandle[wsloop], XLS4W_OPCODE_FONT, 0, &j, &k, &l, &m, &n);
/*int getbiffoccurs(FILE *handle, unsigned short opcode, unsigned short n, unsigned short ncount, unsigned int npos)*/
      printf("getbiffoccurs = %d, %d, %d, %d, %d, %d\n", i, j, k, l, m, n);
#endif

      fclose(wshandle[wsloop]);
      /*** Add EOF record ***/
      memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
      errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_EOF, XLS4W_DATA);
   }

#ifdef DEBUG
   printf("Complete binding worksheet\n",wsoffset);
#endif
   /*** Add EOF record for WORKBOOK ***/
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   errcode+= BIFFRECORD(wbhandle, XLS4W_OPCODE_EOF, XLS4W_DATA);

   fclose(wbhandle);
   
#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wbclose >>\n\n");
#endif

   retshort(errcode);
   return 1;

}

/***************************************************************************
*
*  Syntax  : fgl_xls4w_wsaddnote(handle, row, col, note) returning errcode
*            handle     = the file handle to the worksheet stream
*            row        = the row number (0 based)
*            col        = the col number (0 based)
*            note       = note string
*
*  Purpose : Add note to a cell in worksheet
*
*  Return  : errcode
*            errcode     = 0 for success, else for failed
*
*  IMPORTANT NOTE:
*            WORKSHEET handle is DIFFERENT from WORKBOOK handle
*
*  Author  : WM Thum
*
*  History : Created on 30th Jan 2007.
*
***************************************************************************/
int fgl_xls4w_wsaddnote(nargs)
int nargs;
{
   short  errcode = 0;
   FILE   *handle;
   int    fglhandle = 0;
   long   filehandle = 0;
   unsigned short  row = 0;
   unsigned short  col = 0;
   int    xfindex = -1;
   int    nfilepos = 0;
   int    nopcode = 0;
   int    nreclen = 0;
   int    nfilesize = 0;
   char   XLS4W_DATA[256];
   struct biffvar
   {
      short length;
      char  string[2048];
   };
   
   struct biffvar biffdata;
   
#ifdef DEBUG
   printf("<< Entering fgl_xls4w_wsaddnote >>\n");
#endif

   if (nargs != 4)  {
      fprintf(stderr, "fgl_xls4w_wsaddnote: wrong number of arguments\n");
      exit(1);
   }

   popquote(biffdata.string, sizeof(biffdata.string));
   clipped(biffdata.string);
   biffdata.length = strlen(biffdata.string);
   
   popshort(&col);
   popshort(&row);
   
   if ((row <= 0) || (col <= 0) || (row > 65535) || (col > 256))
   {
      /* Invalid cell reference */
      retshort(1);
      return 1;
   }

   /* Make the reference to be 1 based */
   row--;
   col--;
   
   popint(&fglhandle);
   filehandle = fglhandle;

#ifdef V64
   filehandle = filehandle - (pow(2,31)-1);
#endif

   handle = (FILE *)filehandle;

   /*** Check to ensure correct writing sequence ***/

   /*** Check for NOTE record ***/
   errcode = getbiffoccurs(handle, XLS4W_OPCODE_NOTE, 0, &xfindex, &nfilepos, &nopcode, &nreclen, &nfilesize);

   if (!(((xfindex > 0) && (nopcode == 0x001C) && \
         (nfilepos + nreclen + 4 == nfilesize)) || \
         ((xfindex == 0) && ((nopcode == 0x027E) || (nopcode == 0x0204) || \
         (nopcode == 0x0201) || (nopcode == 0x0203) || (nopcode == 0x0205) || \
         (nopcode == 0x0207) || (nopcode == 0x0406)) && \
         (nfilepos + nreclen + 4 == nfilesize) ) ))
   {
      /*** Sequence error - MUST be NOTE, BLANK, BOOLERR, 
           STRING, FORMULA, RK, LABEL, NUMBER record ***/
      errcode = 0xFF;
      retshort(errcode);
      return 1;
   }
  
   errcode = 0;
   memset(&XLS4W_DATA, 0, sizeof(XLS4W_DATA));
   SWAP_SHORT(row);
   copybyte(&XLS4W_DATA[0x00], &row);

   SWAP_SHORT(col);
   copybyte(&XLS4W_DATA[0x02], &col);

   SWAP_SHORT(biffdata.length);
   copybyte(&XLS4W_DATA[0x04], &biffdata.length);

   sprintf(&XLS4W_DATA[0x06], "%s", biffdata.string);
   
   errcode+= BIFFRECORD(handle, XLS4W_OPCODE_NOTE + strlen(biffdata.string), XLS4W_DATA);

#ifdef DEBUG
   printf("<< Exiting fgl_xls4w_wsaddnote >>\n\n");
#endif

   retshort(errcode);
   return 1;
}
