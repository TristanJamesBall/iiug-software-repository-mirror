/* kw.c
**
** Reads stdin, writes to stdout.  For use with vi !G
** or otherwise as a filter.
**
** Maps 4GL keywords to upper-case.
*/

#include <stdio.h>
#include <ctype.h>
#include <string.h>

#define HASHSIZE 101
#define MAXCHARS  200

struct nlist *lookup();
char * malloc();
void free();

struct nlist {  /* table entry: */
   struct nlist *next;  /* next entry in chain  */
   char * name;   /* defined name */
   char * defn;   /* replacement text */
};

static struct nlist * hashtab[HASHSIZE];  /* pointer table */

static char *initials[] = {   /* these are 4GL keywords */
      "absolute",     "ABSOLUTE",
      "accept",       "ACCEPT",
      "add",          "ADD",
      "after",        "AFTER",
      "all",          "ALL",
      "allowing",     "ALLOWING",
      "alter",        "ALTER",
      "and",          "AND",
      "any",          "ANY",
      "arg_val",      "ARG_VAL",
      "argc",         "ARGC",     /* set to 1,  extern int for cc */
      "array",        "ARRAY",
      "arr_count",    "ARR_COUNT",
      "arr_curr",     "ARR_CURR",
      "as",           "AS",
      "asc",          "ASC",
      "ascii",        "ASCII",
      "at",           "AT",
      "attribute",    "ATTRIBUTE",
      "attributes",   "ATTRIBUTES",
      "audit",        "AUDIT",
      "auto",         "AUTO",
      "autonext",     "AUTONEXT",    /* For Perform */
      "average",      "AVERAGE",
      "avg",          "AVG",
      "before",       "BEFORE",
      "begin",        "BEGIN",
      "between",      "BETWEEN",
      "blink",        "BLINK",
      "blue",         "BLUE",
      "bold",         "BOLD",
      "border",       "BORDER",
      "bottom",       "BOTTOM",
      "break",        "BREAK",
      "by",           "BY",
      "call",         "CALL",
      "case",         "CASE",
      "char",         "CHAR",
      "check",        "CHECK",
      "clear",        "CLEAR",
      "clipped",      "CLIPPED",
      "close",        "CLOSE",
      "cluster",      "CLUSTER",
      "column",       "COLUMN",
      "columns",      "COLUMNS",
      "command",      "COMMAND",
      "comment",      "COMMENT",
      "comments",     "COMMENTS",   /* for Perform */
      "commit",       "COMMIT",
      "committed",    "COMMITTED",   /* from esql manual */
      "composites",   "COMPOSITES",
      "connect",      "CONNECT",
      "construct",    "CONSTRUCT",
      "continue",     "CONTINUE",
      "control",      "CONTROL",
      "correct",      "CORRECT",
      "count",        "COUNT",
      "create",       "CREATE",
      "current",      "CURRENT",
      "cursor",       "CURSOR",
      "cyan",         "CYAN",
      "database",     "DATABASE",
      "date",         "DATE",
      "day",          "DAY",
      "dba",          "DBA",
      "dec_t",        "DEC_T",   /* from esql manual */
      "decimal",      "DECIMAL",
      "declare",      "DECLARE",
      "default",      "DEFAULT",
      "defaults",     "DEFAULTS",
      "defer",        "DEFER",
      "define",       "DEFINE",
      "delete",       "DELETE",
      "delimiter",    "DELIMITER",
      "desc",         "DESC",
      "describe",     "DESCRIBE",
      "descriptor",   "DESCRIPTOR",   /* from esql manual */
      "dim",          "DIM",
      "dirty",        "DIRTY",      /* from esql manual */
      "display",      "DISPLAY",
      "displayonly",  "DISPLAYONLY",
      "distinct",     "DISTINCT",
      "dos",          "DOS",
      "double",       "DOUBLE",
      "down",         "DOWN",
      "downshift",    "DOWNSHIFT",
      "drop",         "DROP",
      "else",         "ELSE",
      "end",          "END",
      "entry",        "ENTRY",
      "error",        "ERROR",
      "errorlog",     "ERRORLOG",
      "err_get",      "ERR_GET",
      "err_print",    "ERR_PRINT",
      "err_quit",     "ERR_QUIT",
      "esc",          "ESC",
      "escape",       "ESCAPE",
      "every",        "EVERY",
      "exclusive",    "EXCLUSIVE",
      "execute",      "EXECUTE",
      "exists",       "EXISTS",
      "exit",         "EXIT",
      "exitnow",      "EXITNOW",
      "extent",       "EXTENT",   /* from esql manual */
      "extern",       "EXTERN",   /* from esql manual */
      "external",     "EXTERNAL",
      "false",        "FALSE",
      "fetch",        "FETCH",
      "field",        "FIELD",
      "file",         "FILE",
      "finish",       "FINISH",
      "first",        "FIRST",
      "fixchar",      "FIXCHAR",   /* from esql manual */
      "float",        "FLOAT",
      "flush",        "FLUSH",
      "for",          "FOR",
      "foreach",      "FOREACH",
      "form",         "FORM",
      "form4gl",      "FORM4GL",
      "format",       "FORMAT",
      "formonly",     "FORMONLY",   /* not in keywords list */
      "free",         "FREE",    /* from esql manual */
      "from",         "FROM",
      "function",     "FUNCTION",
      "globals",      "GLOBALS",
      "goto",         "GOTO",
      "grant",        "GRANT",
      "green",        "GREEN",
      "group",        "GROUP",
      "having",       "HAVING",
      "header",       "HEADER",     /* Reports and ACE */
      "headings",     "HEADINGS",
      "help",         "HELP",
      "if",           "IF",
      "in",           "IN",
      "include",      "INCLUDE",
      "incorrect",    "INCORRECT",
      "index",        "INDEX",
      "initialize",   "INITIALIZE",
      "input",        "INPUT",
      "insert",       "INSERT",
      "instructions", "INSTRUCTIONS",
      "int",          "INT",    /* from esql manual */
      "int_flag",     "INT_FLAG",   /* 4gl global var */
      "integer",      "INTEGER",
      "interrupt",    "INTERRUPT",
      "into",         "INTO",
      "invisible",    "INVISIBLE",
      "is",           "IS",
      "isolation",    "ISOLATION",   /* from esql manual */
      "joining",      "JOINING",
      "key",          "KEY",
      "label",        "LABEL",
      "last",         "LAST",
      "left",         "LEFT",   /* not in keyword list */
      "length",       "LENGTH",
      "let",          "LET",
      "level",        "LEVEL",
      "like",         "LIKE",
      "line",         "LINE",
      "lineno",       "LINENO",
      "lines",        "LINES",
      "load",         "LOAD",
      "lock",         "LOCK",
      "log",          "LOG",
      "long",         "LONG",
      "magenta",      "MAGENTA",
      "main",         "MAIN",
      "margin",       "MARGIN",
      "master",       "MASTER",
      "matches",      "MATCHES",
      "max",          "MAX",
      "mdy",          "MDY",
      "menu",         "MENU",
      "message",      "MESSAGE",
      "min",          "MIN",
      "mod",          "MOD",
      "mode",         "MODE",
      "modify",       "MODIFY",
      "money",        "MONEY",
      "month",        "MONTH",
      "name",         "NAME",
      "need",         "NEED",
      "netauf",       "NETAUF",
      "next",         "NEXT",
      "nextfield",    "NEXTFIELD",
      "no",           "NO",
      "noentry",      "NOENTRY",
      "normal",       "NORMAL",
      "not",          "NOT",
      "notfound",     "NOTFOUND",
      "noupdate",     "NOUPDATE",
      "null",         "NULL",
      "num_args",     "NUM_ARGS",
      "of",           "OF",
      "off",          "OFF",   /* from esql manual */
      "on",           "ON",
      "open",         "OPEN",
      "option",       "OPTION",
      "options",      "OPTIONS",
      "or",           "OR",
      "order",        "ORDER",
      "otherwise",    "OTHERWISE",
      "outer",        "OUTER",
      "output",       "OUTPUT",
      "page",         "PAGE",
      "pageno",       "PAGENO",
      "pause",        "PAUSE",
      "percent",      "PERCENT",
      "picture",      "PICTURE",
      "pipe",         "PIPE",
      "prepare",      "PREPARE",
      "previous",     "PREVIOUS",
      "print",        "PRINT",
      "printer",      "PRINTER",
      "prior",        "PRIOR",
      "privileges",   "PRIVILEGES",
      "program",      "PROGRAM",
      "prompt",       "PROMPT",
      "public",       "PUBLIC",
      "put",          "PUT",
      "query",        "QUERY",
      "queryclear",   "QUERYCLEAR",
      "quit",         "QUIT",
      "quit_flag",    "QUIT_FLAG",   /* 4gl global variable */
      "read",         "READ",    /* from esql manual */
      "record",       "RECORD",
      "recover",      "RECOVER",  /* not in keyword list */
      "red",          "RED",
      "register",     "REGISTER",
      "relative",     "RELATIVE",
      "remove",       "REMOVE",
      "rename",       "RENAME",
      "repeatable",   "REPEATABLE",   /* from esql manual */
      "report",       "REPORT",
      "required",     "REQUIRED",
      "reslog",       "RESLOG",
      "resource",     "RESOURCE",
      "return",       "RETURN",
      "returning",    "RETURNING",
      "reverse",      "REVERSE",
      "revoke",       "REVOKE",
      "right",        "RIGHT",
      "rollback",     "ROLLBACK",
      "rollforward",  "ROLLFORWARD",
      "row",          "ROW",
      "rowid",        "ROWID",
      "rows",         "ROWS",
      "run",          "RUN",
      "screen",       "SCREEN",
      "scroll",       "SCROLL",
      "scr_line",     "SCR_LINE",
      "section",      "SECTION",   /* from esql manual */
      "select",       "SELECT",
      "serial",       "SERIAL",
      "set",          "SET",
      "set_count",    "SET_COUNT",
      "share",        "SHARE",
      "short",        "SHORT",  /* from esql manual */
      "size",         "SIZE",  /* from esql manual */
      "skip",         "SKIP",
      "sleep",        "SLEEP",
      "smallfloat",   "SMALLFLOAT",  /* from esql manual */
      "smallint",     "SMALLINT",
      "some",         "SOME",
      "space",        "SPACE",
      "spaces",       "SPACES",
      "sqlawarn",     "SQLAWARN",
      "sqlca",        "SQLCA",
      "sqlcode",      "SQLCODE",
      "sqlerrd",      "SQLERRD",
      "stability",    "STABILITY",   /* from esql manual */
      "start",        "START",
      "startlog",     "STARTLOG",
      "static",       "STATIC",   /* from esql manual */
      "statistics",   "STATISTICS",
      "step",         "STEP",
      "stop",         "STOP",
      "string",       "STRING",   /* from esql manual */
      "struct",       "STRUCT",   /* from esql manual */
      "sum",          "SUM",
      "synonym",      "SYNONYM",
      "systables",    "SYSTABLES",
      "table",        "TABLE",
      "tables",       "TABLES",
      "temp",         "TEMP",
      "text",         "TEXT",     /* cannot use in forms */
      "then",         "THEN",
      "through",      "THROUGH",
      "thru",         "THRU",
      "time",         "TIME",
      "to",           "TO",
      "today",        "TODAY",
      "top",          "TOP",
      "trailer",      "TRAILER",
      "true",         "TRUE",
      "type",         "TYPE",
      "typedef",      "TYPEDEF",
      "underline",    "UNDERLINE",
      "union",        "UNION",   /* from esql manual */
      "unique",       "UNIQUE",
      "unix",         "UNIX",
      "unload",       "UNLOAD",
      "unlock",       "UNLOCK",
      "up",           "UP",
      "update",       "UPDATE",
      "upshift",      "UPSHIFT",
      "user",         "USER",
      "using",        "USING",
      "validate",     "VALIDATE",
      "value",        "VALUE",
      "values",       "VALUES",
      "verify",       "VERIFY",
      "view",         "VIEW",
      "wait",         "WAIT",
      "waiting",      "WAITING",
      "warning",      "WARNING",
      "wcolor",       "WCOLOR",   /* from esql manual */
      "weekday",      "WEEKDAY",
      "when",         "WHEN",
      "whenever",     "WHENEVER",
      "where",        "WHERE",
      "while",        "WHILE",
      "white",        "WHITE",
      "window",       "WINDOW",
      "with",         "WITH",
      "without",      "WITHOUT",
      "work",         "WORK",
      "wrap",         "WRAP",
      "year",         "YEAR",
      "yellow",       "YELLOW",
      "zerofill",     "ZEROFILL",
      NULL,           NULL
};


unsigned 
hash(s)              /* hash: form hash value for string s */
char *s;
{
   unsigned hashval;

   for (hashval = 0; *s != '\0'; s++)
      hashval = *s + 31 * hashval;
   return hashval % HASHSIZE;
}

/* lookup: look for s in hashtab */
struct nlist * 
lookup(s)
char *s;
{
   struct  nlist *np;
   int hashval;
   hashval = hash(s);
   for (np = hashtab[hashval]; np != NULL;)
   {
      if (strcmp(s, np->name) == 0)
         return np;  /* found */
      np = np->next;
   }
   return NULL;   /* not found */
}

struct nlist *
install(name, defn)            /* install: put (name, defn) in hashtab */
char *name;
char *defn;
{
   struct nlist *np;
   unsigned hashval;

   if ((np = lookup(name)) == NULL)  /* not found */
   {
      np = (struct nlist *) malloc(sizeof (*np));
      if (np == NULL || (np->name = strdup(name)) == NULL)
      {
         perror("malloc");
         return NULL;
      }
      hashval = hash(name);
      np->next = hashtab[hashval];
      hashtab[hashval] = np;
   }
   else   /* already there */
      free((char *) np->defn);   /* free previous definition */

   if ((np->defn = strdup(defn)) == NULL)
      return NULL;                    /* malloc failed */
   return np;
}


main(argc, argv)
int    argc;
char   **argv;
{
   int          c;
   int          gotword;  /* flag - within "token" */
   int          incomment;   /* within comment, take literally */
   int          i;

   char         wordbuf[MAXCHARS];  /* temp storage for building words in */
   char         lcbuf[MAXCHARS];    /* after mapped to lower case */
   char         *cptr;             /* pointer into string */
   char         **aptr;            /* pointer into array of keywords */

   struct nlist *retval;

   aptr = initials;  /* point to first keyword */

   if (argc != 1)
   {
      fprintf(stderr, "\n%s: usage is\n\n      %s <infile   >outfile\n\n",
                  *argv, *argv);
      exit (1);
   }

   while (*aptr != 0)
   {
      install(*aptr, *(aptr + 1));  /* instal first pair of keywords */
      aptr += 2;                 /* step past them */
   }

   while ((c = getchar()) != EOF)  /* now start working */
   {
      if (c == '"') /* start of string */
      {
         putchar(c);  /* first double quote */

         while((c = getchar()) != EOF && c != '"')  /* read the rest */
         {
            if (c == '\\')  /* escape the next char */
            {
               putchar(c);
               if ((c = getchar()) == EOF)  /* got end of file */
                  ungetc(c, stdin);
            }
            putchar(c);
         }

         if (c == '"')
            putchar(c);   /* end of string */
         else
            ungetc(c, stdin);  /* EOF */

         continue;
      }

      incomment = 0;

      if (c == '{') /* start of comment */
      {
         putchar(c);  /* opening brace */
         incomment++;

         while((c = getchar()) != EOF && incomment)  /* read the rest */
         {
            switch(c)
            {
     /*          case '{':     This is wrong, since the first closing 
                  incomment++; brace ends the comment.
                  break;            */
               case '}':
                  incomment--;
                  break;
               default:
                  break;
            }
            putchar(c);
         }

         ungetc(c, stdin);  /* not a closing brace */
         continue;
      }

      if (c == '#') /* start of comment */
      {
         putchar(c);  /* # */

         while((c = getchar()) != EOF && c != '\n')  /* read rest of line */
            putchar(c);

         if (c == '\n')
            putchar(c);  /* newline */
         else
            ungetc(c, stdin);  /* EOF */
         continue;
      }

      if (isalnum(c) == NULL && c != '_')   /* not part of token */
      {
         putchar(c);
         continue;
      }

      ungetc(c, stdin);  /* might be a token */

      cptr = wordbuf;  /* note posn of buffer start */

      gotword = 0;  /* may not be token: could be number */

      while ((c = getchar()) != EOF)
      {
         if (isalnum(c) || c == '_')  /* in token ? */
         {
            *cptr++ = c;            /* save the char */
            gotword = 1;  /* token found */
         }
         else
            break;
      }
      *cptr = NULL;     /* terminate */

      if (gotword)
      {
                           /* map to lower-case */
         for (i = 0; i < MAXCHARS && *(wordbuf + i); i++)
         {
            if (isupper( *(wordbuf + i)))
               *(lcbuf + i) = tolower(*(wordbuf + i));
            else
               *(lcbuf + i) = *(wordbuf + i);
         }

         *(lcbuf + i) = NULL;     /* terminate */

         retval = lookup(lcbuf);  /* get new text */
   
         if (retval == NULL)
            fputs(wordbuf, stdout);  /* no substitute, use old text */
         else
            fputs(retval->defn, stdout);  /* substitute */
      }

      ungetc(c, stdin);  /* last char was not alnum */
   }
}
