/* This will parse a 4gl file, and create a cross-reference
 * of user variables/functions/labels.
 *
 * Scope rules are applied to all variables
 *
 * Output is in the form
 *
 *      Name  [Defn] (Freq) #, #, ...
 *
 *   where 'Name' is the variable/function/label
 *         'Defn' is where a label or function is defined
 *         'Freq' is the number of times used (excluding the line
 *                of defn in the case of labels or functions)
 *         # are lines numbers where used
 *
 * This program was inspired by Dave Snyder's "dbbeauty" program.
 *
 * Written by Stuart kemp (stuart@coral.cs.jcu.edu.au)
 * Copyright 1992, All rights reserved
 *
 * This program is offered 'as is'; the author accepts no responsibility
 * for any consequences of its use.
 *
 * May be freely distributed as long as this comment remains. You may NOT
 * sell it, and don't claim you wrote it.
 *
 */

#include <stdio.h>
#include <ctype.h>
#include <stdlib.h>
#include <strings.h>
#include <stdlib.h>

/* #define DEBUG */
/* #define DEBUG1 */

#define TRUE	1
#define FALSE 	0

#define FLG_GLOBAL	0x0001	/* Global variable */
#define FLG_LOCAL	0x0002	/* Local variable */
#define FLG_FUNC    	0x0004	/* Function call */
#define FLG_LABEL	0x0008	/* Label */
#define FLG_REPORT    	0x0010	/* Report */
#define FLG_CURSOR	0x0020	/* Cursor */
#define FLG_TBLSCR	0x0040	/* A table or screen record */
#define FLG_SCR		0x0040	/* Will try separate these one day :-) */
#define FLG_TABLE	0x0040
#define FLG_FIELD	0x0080	/* Part of a record/table/screen-array */
#define FLG_WINDOW	0x0100	/* A window */
#define FLG_UNKNOWN	0x0200	/* Unknown type */

#define FLG_MASK	0x0FFF

#define STAY_DEFINE	0x4000
#define FLG_INACTIVE	0x2000	/* Variable out of scope */
#define DEFN_BIT	0x1000	/* Bit indicates a definition */
#define IS_DEFN(x)	((x) & DEFN_BIT)

#define DEFN_GLOBAL	(FLG_GLOBAL  | DEFN_BIT)
#define DEFN_LOCAL	(FLG_LOCAL   | DEFN_BIT)
#define DEFN_FUNC	(FLG_FUNC    | DEFN_BIT)
#define DEFN_LABEL	(FLG_LABEL   | DEFN_BIT)
#define DEFN_REPORT	(FLG_REPORT  | DEFN_BIT)
#define DEFN_UNKNOWN	(FLG_UNKNOWN | DEFN_BIT)

#define TOKEN_CONTROL	     1
#define TOKEN_DEFINE	     2
#define TOKEN_END	     3
#define TOKEN_FUNCTION	     4
#define TOKEN_GLOBAL	     5
#define TOKEN_INSERT         6
#define TOKEN_INTO           7
#define TOKEN_KEY	     8
#define TOKEN_LIKE	     9
#define TOKEN_RECORD	    10
#define TOKEN_REPORT	    11
#define TOKEN_SELECT	    12
#define TOKEN_SET	    13
#define TOKEN_WHERE	    14

#include "dbxref.h"

#define MAX_VAR_LEN	32
typedef char VarType[MAX_VAR_LEN + 1];
typedef short BOOLEAN;

/* Definition records for each variable.
 * There will be a separate definition record each time this
 * variable appears in a DEFINE statement.
 */
typedef
struct _DefnRec
  { unsigned DefnLine;		/* Where defined */
    unsigned NumTimesUsed;	/* # times this var used */
    unsigned Space;		/* Space for this many refs */
    unsigned *LineNums;		/* Lines #'s where used */
    unsigned Flags;		/* Global, Local, Active, etc. */
    struct _DefnRec *Next;	/* Next var with this name */
  } DefnRec;

/* Header record. Has only the name, and pointers.
 */
typedef
struct _Entry
  { VarType TheVar;		/* var's name */
    struct _DefnRec *Defn;	/* Definitions */
    struct _Entry *Next;	/* Next var */
  } Entry;

typedef char WordType[128];

FILE *fp;		/* Input file */
FILE *FpOut = stdout;	/* Output file */
char *OutFileName;	/* Name of output file (default is stdout) */
Entry *List = NULL;	/* Start of linked list */
unsigned LineNo;	/* Current line in input file */
unsigned FoundOn;	/* Line where token found */
BOOLEAN MultipleRefs;	/* Show if used > 1 per line */
BOOLEAN InDefine, InGlobal, InFunction, InParams;

void *
xmalloc(unsigned Bytes)
{
  void *p = malloc(Bytes);

  if (p == NULL)
  { fprintf(stderr, "malloc() failed\n");
    exit(-1);
  }

  return(p);
}

void *
xrealloc(void *OldPtr, unsigned Bytes)
{
  void *p = realloc(OldPtr, Bytes);

  if (p == NULL)
  { fprintf(stderr, "realloc() failed\n");
    exit(-1);
  }

  return(p);
}

/* Searches for the named variable. If found, returns 0,
 * otherwise 1, and the 'Behind' is set to the node just
 * behind the one that was greater than this var
 */
int
SearchForVar(VarType Var, Entry **Behind)
{
  Entry *p;
  int Ans;

  *Behind = NULL;
  for (p = List; p; p = p->Next)
  { Ans = strcasecmp(p->TheVar, Var);
    if (Ans >= 0) return(Ans);	/* Current is >= search */
    *Behind = p;
  }

  return(1);	/* Not found in list */
}

/* Marks all 'local' variables as being inactive.
 * Basically, this routine is called after each 'END FUNCTION'
 */
void
AllInactive()
{
  Entry *p;
  DefnRec *q;

  for (p = List; p; p = p->Next)
  { for (q = p->Defn; q; q = q->Next)
      if (q->Flags == DEFN_LOCAL ||
          q->Flags & FLG_LABEL) q->Flags |= FLG_INACTIVE;
  }
}

/* Adds a line-number reference to an existinf definition record.
 * The given line-number will be added if it has not been used before,
 * or if the user has explicitly requested that multiple references
 * be reported.
 */
void
AddLineNum(DefnRec *q, unsigned LineNum)
{
  if (MultipleRefs || q->NumTimesUsed == 0 ||
      q->LineNums[q->NumTimesUsed - 1] != LineNum)
  { if (q->NumTimesUsed == q->Space)
    { q->Space += 20;
      q->LineNums = xrealloc(q->LineNums, q->Space * sizeof(unsigned));
    }
    q->LineNums[q->NumTimesUsed++] = LineNum;
  }
}

/* Create and initialise a new definition record.
 */
DefnRec *
MakeDefnRec()
{
  DefnRec *q;

  q = xmalloc(sizeof(DefnRec));	/* New defn rec */
  q->LineNums = (unsigned*) xmalloc(20 * sizeof(unsigned));
  q->Space = 20;		/* Place for references */
  q->DefnLine = 0;
  q->Flags = 0;
  q->NumTimesUsed = 0;
  q->Next = NULL;

  return(q);
}

/* Adds usage of a variable at specified line #
 * The 'DefnType' specified either local or global var
 */
BOOLEAN
UseVariable(Entry *Head, unsigned Line, unsigned DefnType)
{
  DefnRec *q;

#ifdef DEBUG
  fprintf(stderr, "Use: `%s' Line: %d  DefnType: %X  ",
          Head->TheVar, Line, DefnType);
#endif

  for (q = Head->Defn; q; q = q->Next)
  {
#ifdef DEBUG
    fprintf(stderr, " 0x%X(%u)", q->Flags, q->DefnLine);
#endif
    if ((q->Flags == DefnType) && !(q->Flags & FLG_INACTIVE))
    { AddLineNum(q, Line);
#ifdef DEBUG
      fputc('\n', stderr); fflush(stderr);
#endif
      return(TRUE);
    }
  }

#ifdef DEBUG
  fputc('\n', stderr); fflush(stderr);
#endif
  return(FALSE);
}

/* Gets a header-node or the named token.
 * If there is no header-node, one is created.
 */
Entry *
GetHeader(VarType NewVar)
{
  Entry *p, *Behind;

  if (SearchForVar(NewVar, &Behind))	/* NOT in list */
  { p = (Entry*) xmalloc(sizeof(Entry));
    strncpy(p->TheVar, NewVar, MAX_VAR_LEN);
    *(p->TheVar + MAX_VAR_LEN) = 0;       /* Safety! */
    p->Defn = NULL;
#ifdef DEBUG
    fprintf(stderr, "Add header for `%s'\n", NewVar); fflush(stderr);
#endif

    if (Behind == NULL)
    { p->Next = List;
      List = p;
    }
    else
    { p->Next = Behind->Next;
      Behind->Next = p;
    }
  }
  else
    p = Behind ? Behind->Next : List;

  return(p);
}

/* Used to add a local/global variable.
 * Appends a new definition record
 */
DefnRec *
AddNode(VarType NewVar)
{
  Entry *p;
  DefnRec *q, *r;

  p = GetHeader(NewVar);

  for (q = p->Defn; q && (q->Flags & FLG_INACTIVE); q = q->Next);

  if (!q)
  { q = MakeDefnRec();

    if (p->Defn)
    { for (r = p->Defn; r->Next; r = r->Next);
      r->Next = q;
    }
    else
      p->Defn = q;
  }

  return(q);
}

/* Finds the 'active' definition for the specified variable of the
 * given type. If no active record is found, then create one, and
 * append it to the list.
 * It is possible that this variable already exists and is of
 * unknown type ... this entry will then be returned.
 * For a variable, a this will NOT return the GLOBAL defn.
 */
DefnRec *
GetActive(Entry *p, unsigned Type)
{
  DefnRec *q, *r;

  for (q = p->Defn; q; q = q->Next)
  { if (q->Flags & FLG_INACTIVE) continue;	/* Out of scope */
    if (q->Flags & Type) break;			/* Found it */
    if (q->Flags == DEFN_UNKNOWN) break;	/* Determined later */
  }

  if (!q)
  { q = MakeDefnRec();
    if (p->Defn)
    { for (r = p->Defn; r->Next; r = r->Next);
      r->Next = q;
    }
    else
      p->Defn = q;
  }

  return(q);
}

void
AddDefinition(VarType NewVar, unsigned Line, unsigned Flags)
{
  Entry *p;
  DefnRec *q;

#ifdef DEBUG
  fprintf(stderr, "  Add defn for `%s' Line: %u  Flags: 0x%X\n",
          NewVar, Line, Flags); fflush(stderr);
#endif

  switch (Flags)
  { case DEFN_GLOBAL:
      q = AddNode(NewVar);
      q->DefnLine = Line;
      q->Flags = DEFN_GLOBAL;
      break;

    case DEFN_UNKNOWN:
      p = GetHeader(NewVar);
      q = GetActive(p, 0);
      q->Flags = DEFN_UNKNOWN;
      AddLineNum(q, Line);
      break;

    case DEFN_LOCAL:
      p = GetHeader(NewVar);
      q = GetActive(p, InParams ? 0 : FLG_LOCAL);
      q->Flags = DEFN_LOCAL;
      if (InParams)
	AddLineNum(q, Line);
      else
	q->DefnLine = Line;
      break;

    case DEFN_LABEL:
    case DEFN_FUNC:
      p = GetHeader(NewVar);
      q = GetActive(p, Flags & ~DEFN_BIT);
      q->Flags = Flags;
      q->DefnLine = Line;
      break;
    default:
      fprintf(stderr, "UNKNOWN DEFINITION  FOR `%s' TYPE: 0x%X\n", NewVar, Flags);
      break;
  }
}

void
AddEntry(VarType NewVar, char CharAfter, unsigned Line, unsigned Flags)
{
  Entry *p;
  DefnRec *q;
  static char CharBefore = 0;

#ifdef DEBUG
  fprintf(stderr, "AddEntry: `%s' type: 0x%X on line %u\n",
          NewVar, Flags, Line); fflush(stderr);
#endif

  if (InParams)
    AddDefinition(NewVar, Line, DEFN_LOCAL);
  else
    if (InDefine)
    {
        AddDefinition(NewVar, Line, !InFunction ? DEFN_GLOBAL : DEFN_LOCAL);
    }
    else
      if (IS_DEFN(Flags))
        AddDefinition(NewVar, Line, Flags);
  else
  { p = GetHeader(NewVar);
    switch (Flags & FLG_MASK)
    { case 0:		/* No explicit type */
        if (!UseVariable(p, Line, DEFN_LOCAL) &&
            !UseVariable(p, Line, DEFN_GLOBAL) &&
            !UseVariable(p, Line, DEFN_FUNC) &&
            !UseVariable(p, Line, FLG_CURSOR) &&
            !UseVariable(p, Line, FLG_TBLSCR) &&
            !UseVariable(p, Line, FLG_WINDOW) &&
            !UseVariable(p, Line, FLG_FIELD) &&
            !UseVariable(p, Line, DEFN_UNKNOWN))
        {
#ifdef DEBUG
          fprintf(stderr, "  Unknown token `%s' on line %u\n", NewVar, Line);
#endif
          AddDefinition(NewVar, Line, DEFN_UNKNOWN);
        }
        break;
      case FLG_FUNC:
      case FLG_REPORT:
      case FLG_LABEL:
      case FLG_CURSOR:
      case FLG_TBLSCR:
      case FLG_FIELD:
      case FLG_WINDOW:
        q = GetActive(p, Flags & FLG_MASK);
        q->Flags = Flags & FLG_MASK;
        AddLineNum(q, Line);
        break;
      default:
          fprintf(stderr, "AddEntry: Unknown `%s' type: 0x%X on line %u\n",
                  NewVar, Flags, Line);
        break;
    }
  }
  CharBefore = CharAfter;	/* For next time */
}

/* Prints out 'variables' of certain type.
 * Keep a count of the # bytes printed per line, so can do 'nice' output.
 */
void
PrintType(unsigned Mask, unsigned Type)
{
  Entry *p;
  DefnRec *q;
  char Num[16];
  unsigned *i, j, Chars, Indent;

  for (p = List; p; p = p->Next)
    for (q = p->Defn; q; q = q->Next)
    if ((q->Flags & Mask) == Type)
    { Chars = 13;
      fprintf(FpOut, "%-13s", p->TheVar);
      if (Type != FLG_UNKNOWN &&
          Type != FLG_WINDOW &&
          Type != FLG_TBLSCR &&
          Type != FLG_FIELD)
        if (q->DefnLine)
        { sprintf(Num, " [%4u]", q->DefnLine);
          fputs(Num, FpOut);
          Chars += strlen(Num);
        }
        else
        { fputs("       ", FpOut);
          Chars += 7;
        }
      sprintf(Num, " (%2u)", q->NumTimesUsed);
      fputs(Num, FpOut);
      Chars += strlen(Num);
      Indent = Chars;	/* Indent on subsequent lines */

      for (i = q->LineNums, j = q->NumTimesUsed; j > 0; j--, i++)
      { if (Chars > 75)
        { Chars = Indent;
          fprintf(FpOut, "\n%*s", Indent, " ");
        }
        sprintf(Num, " %u", *i);
        fputs(Num, FpOut);
        Chars += strlen(Num);
      }
      fputc('\n', FpOut);
    }
}

void
PrintList()
{
  fprintf(FpOut, "GLOBAL VARIABLES\n");
  PrintType(FLG_MASK, FLG_GLOBAL);

  fprintf(FpOut, "\nLOCAL VARIABLES\n");
  PrintType(FLG_MASK, FLG_LOCAL);

  fprintf(FpOut, "\nUNKNOWN VARIABLES\n");
  PrintType(FLG_MASK, FLG_UNKNOWN);

  fprintf(FpOut, "\nFUNCTION NAMES\n");
  PrintType(FLG_MASK, FLG_FUNC);

  fprintf(FpOut, "\nLABELS\n");
  PrintType(FLG_MASK, FLG_LABEL);

  fprintf(FpOut, "\nCURSORS\n");
  PrintType(FLG_MASK, FLG_CURSOR);

  fprintf(FpOut, "\nREPORTS\n");
  PrintType(FLG_MASK, FLG_REPORT);

  fprintf(FpOut, "\nWINDOWS\n");
  PrintType(FLG_MASK, FLG_WINDOW);

  fprintf(FpOut, "\nTABLES & SCREEN ARRAYS\n");
  PrintType(FLG_MASK, FLG_TBLSCR);

  fprintf(FpOut, "\nFIELDS\n");
  PrintType(FLG_MASK, FLG_FIELD);
}

int
fglalpha(int c)
{
	return((c >= 'a' && c <= 'z') ||
               (c >= 'A' && c <= 'Z') ||
               (c == '_') ||
               (c >= '0' && c <= '9'));
}

/* Be careful when setting the line-number ... cannot use the
 * 'LineNo' when this routine ends, coz there may have been
 * some additional processing after the token was found e.g.
 * if a comment is parsed off.
 */
int
ParseFile(char *Strng)
{
  int c;
  char *p = Strng;

  MultipleRefs = FALSE;
  OutFileName = NULL;
  FoundOn = 0;	/* Not found yet */

  while ((c = fgetc(fp)) != EOF)
  { switch (c)
    { case '{':
        do
        { c = fgetc(fp);
          if (c == '\n') LineNo++;
        } while (c != '}' && c != EOF);
        continue;         /* Continue while */
      case '"':
        do
        { c = fgetc(fp);
          if (c == '\n') LineNo++;
        } while (c != '"' && c != EOF);
        continue;
      case '\'':
        do
        { c = fgetc(fp);
          if (c == '\n') LineNo++;
        } while (c != '\'' && c != EOF);
        continue;
      case '-':
        c = fgetc(fp);
        if (c == '-')
        { while ((c = fgetc(fp)) != '\n');
          LineNo++;
        }
        else
        { ungetc(c, fp);
          c = '-';
        }
        break;
      case '#':
        while ((c = fgetc(fp)) != '\n');
        LineNo++;
        continue;
      default:
        if (c == '\n') LineNo++;
        break;
    }
    if (!fglalpha(c)) break;   /* from while */
    *p++ = c;
    if (!FoundOn) FoundOn = LineNo;
  }
  *p = 0;
  return(c);
}

int
node_compare(char *node1, Node *node2)
{
  return strcasecmp(node1, node2->Name);
}

/* Special processing if in the DEFINE section.
 * Check to see if got a token that is still in this section.
 */
void
CheckDefineEnd(char *Word, unsigned Flags, unsigned TokenId)
{
  if (TokenId == TOKEN_RECORD) return;
  if (TokenId == TOKEN_LIKE) return;

  if (!(Flags & STAY_DEFINE))
  {
fprintf(stderr, "Exit `InDefine' with `%s'\n", Word);
    InDefine = FALSE;
  }
}

void
Usage(char *ProgName)
{
  fprintf(stderr, "\nUsage: %s [-m] [-o output] filename\n", ProgName);
  fprintf(stderr, "\t\t-m         show repeated line numbers\n");
  fprintf(stderr, "\t\t-o output  name of output file (default is stdout)\n");
  fprintf(stderr, "\t\tuse filename of '-' for stdin\n\n");
  exit(0);
}

void
ParseCommandLine(int argc, char **argv)
{
  int i;

  fputs("\nInformix 4GL Cross-Reference v2.1  Released: 29 Dec 1992\n\n", stderr);
  if (argc == 1) Usage(*argv);

  fp = NULL;	/* Input file not yet determined */
  i = 1;
  while (i < argc)
  { if (argv[i][0] != '-') break;
    switch (argv[i][1])
    { case '\0':
        fp = stdin;
        break;
      case 'm':
        MultipleRefs = TRUE;
        break;
      case 'o':
        if (++i == argc)
        { fprintf(stderr, "No output file specified with `-o'\n");
          Usage(argv[0]);
        }
        OutFileName = argv[i];
        break;
      default:
        fprintf(stderr, "Unrecognised option `%s'\n", argv[i]);
        Usage(argv[0]);
        break;
    }
    i++;
  }

  if (fp == NULL)	/* No stdin found */
  { if (i != argc - 1) Usage(argv[0]);	/* Want *one* filename */
    if ((fp = fopen(argv[i], "r")) == NULL)
    { fprintf(stderr, "Cannot open input file `%s'\n", argv[i]);
      exit(-1);
    }
  }

  if (OutFileName)
    if ((FpOut = fopen(OutFileName, "w")) == NULL)
    { fprintf(stderr, "Cannot open output file `%s'\n", OutFileName);
      exit(-1);
    }
}

void
Error(char *Msg)
{
  fprintf(stderr, "Error: Line %d: %s\n", FoundOn, Msg);
  exit(-1);
}

/* `LIKE' found. Parameter says whether to expect column-name
 * as well.
 */
void
ProcessLike(BOOLEAN WithColumn)
{
  Entry *p;
  DefnRec *q;
  char Ch;
  WordType Word;

  Ch = ParseFile(Word);

  p = GetHeader(Word);
  q = GetActive(p, FLG_TABLE);
  q->Flags = FLG_TABLE;
  AddLineNum(q, FoundOn);

  if (WithColumn)
  { Ch = ParseFile(Word);

    p = GetHeader(Word);
    q = GetActive(p, FLG_FIELD);
    q->Flags = FLG_FIELD;
    AddLineNum(q, FoundOn);
  }
}

/* The last token was 'RECORD'
 */
void
ProcessRecord()
{
  Node *Ptr;
  char Ch;
  WordType Word;

  Ch = ParseFile(Word);
  Ptr = (Node *)bsearch((void *)Word, word_table, WORD_TABSIZE,
                        sizeof(word_table[0]), node_compare);
  if (Ptr)
  { if (Ptr->TokenId == TOKEN_END) return;
    if (Ptr->TokenId != TOKEN_LIKE)
      Error("`LIKE' expected");
    ProcessLike(FALSE);
  }
  else	/* Actual record defn follows */
  {
    do
    {
      Ch = ParseFile(Word);
      Ptr = (Node *)bsearch((void *)Word,
                            word_table, WORD_TABSIZE,
                            sizeof(word_table[0]), node_compare);
    } while (!Ptr || Ptr->TokenId != TOKEN_RECORD);

  }
}

int
main(int argc, char **argv)
{
  Node *Ptr;
  char Ch, Word[128];
  static char CharBefore = 0;
  unsigned LastToken = 0;
  unsigned Flags = 0;
  BOOLEAN WantNext = TRUE, GotEnd, MaybeTbl;

  ParseCommandLine(argc, argv);

  LineNo = 1;
  MaybeTbl = InGlobal = InParams = InFunction = GotEnd = InDefine = FALSE;

  for (;; CharBefore = Ch)
  { Ch = ParseFile(Word);
    if (Word[0] && !isdigit(Word[0]) && !(Word[0] == '.' && Word[1] == 0))
    { Ptr = (Node *)bsearch((void *)Word,
                            word_table, WORD_TABSIZE,
                            sizeof(word_table[0]), node_compare);

      if (Ptr)			/* Check for special cases first */
      { if (Ptr->TokenId == TOKEN_END)
        { GotEnd = TRUE;
          Flags = 0;		/* Nothing special about next token */
          continue;
        }

        if (GotEnd)	/* Last was an "end" */
        { switch(Ptr->TokenId)
          { case TOKEN_FUNCTION:
            case TOKEN_REPORT:
              InFunction = InDefine = FALSE;
              AllInactive();	/* Kill local scope */
              break;
            case TOKEN_GLOBAL:
              InGlobal = FALSE;
              break;
          }
          GotEnd = FALSE;
          Flags = 0;
          continue;
        }

        if (Ptr->TokenId == TOKEN_CONTROL ||	/* CONTROL-? */
            Ptr->TokenId == TOKEN_KEY)		/* KEY xxx */
        { WantNext = FALSE;			/* Ignore next token */
          Flags = 0;
          continue;		/* continue 'for' */
        }
      }

      GotEnd = FALSE;		/* No effect on valid 4GL! */

      if (!WantNext)		/* An unwanted token */
      { WantNext = TRUE;	/* Yeah, take the following one! */
        continue;
      }
  
#ifdef DEBUG1
fprintf(stderr, "`%s' Reserved: %s\n", Word, Ptr ? "Yes" : "No");
fflush(stderr);
#endif

      if (Ptr == NULL) 		/* Not a "reserved" word */
      { if (MaybeTbl)
        { Flags |= (Ch == '.' ? FLG_TABLE : FLG_FIELD);
          if (LastToken != TOKEN_SELECT) MaybeTbl = FALSE;
        }
        else
        { if (CharBefore == '.') Flags |= FLG_FIELD;	/* Field in record */
        }
        AddEntry(Word, Ch, FoundOn, Flags);
        if (Flags == DEFN_FUNC) InParams = TRUE;   /* Param after fn name */
        Flags = 0;
      }
      else			/* Check for certain "reserved" words */
      { Flags = Ptr->Flags;	/* Get flags for next token */
        if (InDefine) CheckDefineEnd(Word, Flags, Ptr->TokenId);
        InParams = FALSE;	/* If reserved word -> not parameter */
        MaybeTbl = FALSE;
        switch (Ptr->TokenId)
        { case TOKEN_DEFINE:
            InDefine = TRUE;
            break;
          case TOKEN_FUNCTION:
          case TOKEN_REPORT:
            InFunction = TRUE;
            break;
          case TOKEN_GLOBAL:
            InGlobal = TRUE;
            break;
          case TOKEN_LIKE:
            if (InDefine)
            { ProcessLike(TRUE);
              Ch = 0;
            }
            else Error("Unexpected `LIKE'");
            break;
          case TOKEN_RECORD:
            if (InDefine)
            { ProcessRecord();
              Ch = 0;
            }
            else Error("Unexpected `RECORD'");
            break;
          case TOKEN_INTO:
            if (LastToken == TOKEN_INSERT) Flags = FLG_TABLE;
            break;
          case TOKEN_WHERE:
          case TOKEN_SELECT:
          case TOKEN_SET:
            MaybeTbl = TRUE;
            break;
          default:
            break;
        }
        LastToken = Ptr->TokenId;
      }
    }
    if (Ch == EOF) break;
  }

  PrintList();

  fclose(fp);
  if (OutFileName) fclose(FpOut);
  return(0);
}
