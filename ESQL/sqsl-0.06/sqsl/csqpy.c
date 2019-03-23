/* A Bison parser, made by GNU Bison 2.3.  */

/* Skeleton implementation for Bison's Yacc-like parsers in C

   Copyright (C) 1984, 1989, 1990, 2000, 2001, 2002, 2003, 2004, 2005, 2006
   Free Software Foundation, Inc.

   This program is free software; you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation; either version 2, or (at your option)
   any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program; if not, write to the Free Software
   Foundation, Inc., 51 Franklin Street, Fifth Floor,
   Boston, MA 02110-1301, USA.  */

/* As a special exception, you may create a larger work that contains
   part or all of the Bison parser skeleton and distribute that work
   under terms of your choice, so long as that work isn't itself a
   parser generator using the skeleton or a modified version thereof
   as a parser skeleton.  Alternatively, if you modify or redistribute
   the parser skeleton itself, you may (at your option) remove this
   special exception, which will cause the skeleton and the resulting
   Bison output files to be licensed under the GNU General Public
   License without this special exception.

   This special exception was added by the Free Software Foundation in
   version 2.2 of Bison.  */

/* C LALR(1) parser skeleton written by Richard Stallman, by
   simplifying the original so-called "semantic" parser.  */

/* All symbols defined below should begin with yy or YY, to avoid
   infringing on user name space.  This should be done even for local
   variables, as they might otherwise be expanded by user macros.
   There are some unavoidable exceptions within include files to
   define necessary library symbols; they are noted "INFRINGES ON
   USER NAME SPACE" below.  */

/* Identify Bison output.  */
#define YYBISON 1

/* Bison version.  */
#define YYBISON_VERSION "2.3"

/* Skeleton name.  */
#define YYSKELETON_NAME "yacc.c"

/* Pure parsers.  */
#define YYPURE 0

/* Using locations.  */
#define YYLSP_NEEDED 0

/* Substitute the variable and function names.  */
#define yyparse csqpyparse
#define yylex   csqpylex
#define yyerror csqpyerror
#define yylval  csqpylval
#define yychar  csqpychar
#define yydebug csqpydebug
#define yynerrs csqpynerrs


/* Tokens.  */
#ifndef YYTOKENTYPE
# define YYTOKENTYPE
   /* Put the tokens into the symbol table, so that GDB and other debuggers
      know about them.  */
   enum yytokentype {
     END = 258,
     INSERT = 259,
     SELECT = 260,
     EXECUTE = 261,
     CALL = 262,
     INTO = 263,
     USING = 264,
     FORMAT = 265,
     CNST = 266,
     VAR = 267,
     FNCT = 268,
     FNDP = 269,
     FNDN = 270,
     PFIXFNCT = 271,
     LASTOK = 272,
     VASTOK = 273,
     VARTOK = 274,
     XPRTOK = 275,
     S_END = 276,
     COMPOUND = 277,
     IMMEDIATE = 278,
     BEGIN = 279,
     QUIT = 280,
     C_END = 281,
     DONE = 282,
     THEN = 283,
     FI = 284,
     ELSE = 285,
     ELIF = 286,
     IF = 287,
     WAIT = 288,
     PARENT = 289,
     CLONE = 290,
     WHILE = 291,
     FOREACH = 292,
     FOR = 293,
     EXIT = 294,
     BREAK = 295,
     CONTINUE = 296,
     WHENEVER = 297,
     UNLOAD = 298,
     LOAD = 299,
     INVOKE = 300,
     DISPOSE = 301,
     LET = 302,
     DISPLAY = 303,
     WIDTH = 304,
     READ = 305,
     INPUT = 306,
     WRITE = 307,
     OUTPUT = 308,
     APPEND = 309,
     PIPE = 310,
     FREE = 311,
     PREPARE = 312,
     CREATE = 313,
     UPDATE = 314,
     DELETE = 315,
     SOURCE = 316,
     USER = 317,
     AS = 318,
     CONNECTION = 319,
     SET = 320,
     DISCONNECT = 321,
     CONNECT = 322,
     HOLD = 323,
     WITH = 324,
     CURSOR = 325,
     FUNCTION = 326,
     PROCEDURE = 327,
     SQLTOK = 328,
     RETURNING = 329,
     HTML = 330,
     PLAIN = 331,
     DEFAULT = 332,
     STOP = 333,
     LOG = 334,
     ERROR = 335,
     DELIMITER = 336,
     BY = 337,
     TO = 338,
     FROM = 339,
     PATTERN = 340,
     AGGREGATE = 341,
     IN = 342,
     HEADERS = 343,
     BINARY = 344,
     DELIMITED = 345,
     FULL = 346,
     VERTICAL = 347,
     BRIEF = 348,
     EXTERNAL = 349,
     SCRATCH = 350,
     TEMP = 351,
     NULLVALUE = 352,
     IS = 353,
     WHEN = 354,
     CASE = 355,
     PICTURE = 356,
     COLUMN = 357,
     ESCAPE = 358,
     LIKE = 359,
     MATCHES = 360,
     BETWEEN = 361,
     TYPEDATE = 362,
     TYPEINTVL = 363,
     TYPEDTIME = 364,
     TYPEMONEY = 365,
     TYPEDEC = 366,
     TYPEFLOAT = 367,
     TYPEINT = 368,
     TYPEBYTE = 369,
     TYPESTRING = 370,
     FRACTION = 371,
     SECOND = 372,
     MINUTE = 373,
     HOUR = 374,
     DAY = 375,
     MONTH = 376,
     YEAR = 377,
     ASSIGN = 378,
     OR = 379,
     AND = 380,
     GEQ = 381,
     LEQ = 382,
     NEQ = 383,
     EQ = 384,
     NOT = 385,
     DPIPE = 386,
     CAST = 387,
     PLUS = 388,
     NEG = 389,
     UNITS = 390
   };
#endif
/* Tokens.  */
#define END 258
#define INSERT 259
#define SELECT 260
#define EXECUTE 261
#define CALL 262
#define INTO 263
#define USING 264
#define FORMAT 265
#define CNST 266
#define VAR 267
#define FNCT 268
#define FNDP 269
#define FNDN 270
#define PFIXFNCT 271
#define LASTOK 272
#define VASTOK 273
#define VARTOK 274
#define XPRTOK 275
#define S_END 276
#define COMPOUND 277
#define IMMEDIATE 278
#define BEGIN 279
#define QUIT 280
#define C_END 281
#define DONE 282
#define THEN 283
#define FI 284
#define ELSE 285
#define ELIF 286
#define IF 287
#define WAIT 288
#define PARENT 289
#define CLONE 290
#define WHILE 291
#define FOREACH 292
#define FOR 293
#define EXIT 294
#define BREAK 295
#define CONTINUE 296
#define WHENEVER 297
#define UNLOAD 298
#define LOAD 299
#define INVOKE 300
#define DISPOSE 301
#define LET 302
#define DISPLAY 303
#define WIDTH 304
#define READ 305
#define INPUT 306
#define WRITE 307
#define OUTPUT 308
#define APPEND 309
#define PIPE 310
#define FREE 311
#define PREPARE 312
#define CREATE 313
#define UPDATE 314
#define DELETE 315
#define SOURCE 316
#define USER 317
#define AS 318
#define CONNECTION 319
#define SET 320
#define DISCONNECT 321
#define CONNECT 322
#define HOLD 323
#define WITH 324
#define CURSOR 325
#define FUNCTION 326
#define PROCEDURE 327
#define SQLTOK 328
#define RETURNING 329
#define HTML 330
#define PLAIN 331
#define DEFAULT 332
#define STOP 333
#define LOG 334
#define ERROR 335
#define DELIMITER 336
#define BY 337
#define TO 338
#define FROM 339
#define PATTERN 340
#define AGGREGATE 341
#define IN 342
#define HEADERS 343
#define BINARY 344
#define DELIMITED 345
#define FULL 346
#define VERTICAL 347
#define BRIEF 348
#define EXTERNAL 349
#define SCRATCH 350
#define TEMP 351
#define NULLVALUE 352
#define IS 353
#define WHEN 354
#define CASE 355
#define PICTURE 356
#define COLUMN 357
#define ESCAPE 358
#define LIKE 359
#define MATCHES 360
#define BETWEEN 361
#define TYPEDATE 362
#define TYPEINTVL 363
#define TYPEDTIME 364
#define TYPEMONEY 365
#define TYPEDEC 366
#define TYPEFLOAT 367
#define TYPEINT 368
#define TYPEBYTE 369
#define TYPESTRING 370
#define FRACTION 371
#define SECOND 372
#define MINUTE 373
#define HOUR 374
#define DAY 375
#define MONTH 376
#define YEAR 377
#define ASSIGN 378
#define OR 379
#define AND 380
#define GEQ 381
#define LEQ 382
#define NEQ 383
#define EQ 384
#define NOT 385
#define DPIPE 386
#define CAST 387
#define PLUS 388
#define NEG 389
#define UNITS 390




/* Copy the first part of user declarations.  */
#line 1 "csqpy.y"

/*
	CSQPY.y  -  SQSL interpreter parser and scanner

	The 4glWorks application framework
	The Structured Query Scripting Language
	Copyright (C) 1992-2009 Marco Greco (marco@4glworks.com)

	Initial release: Mar 00
	Current release: Jan 09

	This library is free software; you can redistribute it and/or
	modify it under the terms of the GNU Lesser General Public
	License as published by the Free Software Foundation; either
	version 2.1 of the License, or (at your option) any later version.

	This library is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
	Lesser General Public License for more details.

	You should have received a copy of the GNU Lesser General Public
	License along with this library; if not, write to the Free Software
	Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA
*/

#include <errno.h>
#include <math.h>
#include <ctype.h>
#include <pwd.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>
#include <stdio.h>


#include "ccmnc.h"
#include "ccmpc.h"
#include "cfioc.h"
#include "chstc.h"
#include "csqec.h"
#include "csqhc.h"
#include "csqoc.h"
#include "csqpc.h"
#include "csqrc.h"
#include "csqsc.h"
#include "csqxc.h"
#include <sqlca.h>

#ifndef YYBISON
#define yyparse yyparse_sqp     /* just in case we decide to have */
#define yylex yylex_sqp         /* multiple parsers */
#define yyerror yyerror_sqp
#define yyval yyval_sqp
#define yylval yylval_sqp
#define yyvs yyvs_sqp
#define yycheck yycheck_sqp
#define yychar yychar_sqp
#define yylhs yylhs_sqp
#define yylen yylen_sqp
#define yydefred yydefred_sqp
#define yydgoto yydgoto_sqp
#define yysindex yysindex_sqp
#define yyrindex yyrindex_sqp
#define yygindex yygindex_sqp
#define yytable yytable_sqp
#endif

#define FAIL(e)		{ \
			    status=e; \
			    yyerror(""); \
			    YYERROR; \
			}

#define FAILSYN		{ \
			    yyerror(""); \
			    YYERROR; \
			}

#define FAILCHECK	if (status) \
			{ \
			    yyerror(""); \
			    YYERROR; \
			}

#define FAILTEST(a)	if (status==a) \
			{ \
			    yyerror(""); \
			    YYERROR; \
			}

#define NUMTOKENS (sizeof(tokenlist)/sizeof(tokenlist_t))
#define STRINGCONVSIZE 30

/*
** function & reserved words descriptor list
*/
typedef struct tokenlist
{
    char *name;
    int (*func)();
    int type;
    int alttype;
    int parms;
    struct tokenlist *next;
} tokenlist_t;

/*
** parser kludges
*/
#define NOOPTION	0x0000
#define STMTHACK	0x0001
#define EXPRHACK	0x0002
#define LASTHACK	0x0004

#define PREPAREHACK	0x0008
#define DMLHACK		0x0010
#define SELECTHACK	0x0020
#define SQLHACK		0x0040
#define FOREACHHACK	0x0080

#define DTHACK		0x0100
#define FUNCHACK	0x0200

#define RESVARHACK	0x0400
#define SAFECOPYHACK	0x0800

#define AGGREGATEHACK	0x1000
#define VALUESHACK	0x2000

/*
** runtime hacks
*/
#define RT_HASHASH	0x0001
#define RT_HASSUB1	0x0002
#define RT_HASSUB2	0x0004
#define RT_SAFECOPY	0x0008
#define RT_RESVAR	0x1000
#define RT_HASHVAR	0x2000

/*
** stack markers and flags
*/
#define EMPTYMARKER	-1
#define RETSTACK	 0x0001
#define HASHONSTACK	 0x0002
#define NOTONTSS	 0x0004

/*
** parser and scanner state
*/
static parserstate_t *pstate;
static int delimident=-1;

/*
** fork/exec status
*/
static int is_child=0;
static int childstatus=0;

/*
** stack memory (dis)allocation
*/
#define fgw_smalloc(s) fgw_tssmalloc(&pstate->exphead, s)
#define fgw_sfree(str) fgw_tssfree(&pstate->exphead, str)

/*
** intermediate buffers for ops
*/
static int iholder1, iholder2;
static double fholder1, fholder2;
static dec_t *dholder1, *dholder2;
static char *sholder1, *sholder2;
static int nullind;

/*
** current statements:
**
** sql move op: statement stack
*/
typedef struct {
    fgw_stmttype *stmt;
    char *sqlstart;
    char *sqlend;
    char sqlsv;
} stmtstack_t;

#define STMTSTACKSZ 2
stmtstack_t stmtstack[STMTSTACKSZ], *ssp;
int stmtcnt;

/*
** column() op: current statement
** this normally corresponds to stmtstack[0].stmt, but just for clarity...
*/
fgw_stmttype *curstmt;

/*
** forward declarations
**
** runtime execution
*/
static instruction_t *sqt_newinstr();
static instruction_t *sqt_setjump();
static void sqt_emptypcode();
static void sqt_swappcode();
static int sqt_jump();

static int sqt_aggrbreak();
static int sqt_aggrcont();
static int sqt_column();

static int sqt_constant();
static int sqt_identifier();
static int sqt_variable();
static int sqt_dohashstar();
static int sqt_to();
static int sqt_emptylist();
static int sqt_listcount();
static int sqt_checkfunc();
static int sqt_assign();
static int sqt_assign2();
static int sqt_assign3();

static int sqt_whenbool();
static int sqt_whenexpr();
static int sqt_elseexpr();

static int sqt_dpipe();
static int sqt_picture();
static int sqt_add();
static int sqt_sub();
static int sqt_mul();
static int sqt_div();
static int sqt_units();
static int sqt_tointeger();
static int sqt_todouble();
static int sqt_todecimal();
static int sqt_todate();
static int sqt_todatetime();
static int sqt_tointerval();
static int sqt_tostring();
static int sqt_tobyte();
static int sqt_plus();
static int sqt_minus();

static int sqt_in();
static int sqt_inend();
static int sqt_ni();
static int sqt_niend();
static int sqt_between();
static int sqt_matches();
static int sqt_like();
static int sqt_and();
static int sqt_or();
static int sqt_not();
static int sqt_isnull();
static int sqt_eq();
static int sqt_ne();
static int sqt_gt();
static int sqt_ge();
static int sqt_lt();
static int sqt_le();

/*
** known functions
*/
static int user_sqp();
static int wait_sqp();

/*
** clone support
*/
static int dofork_sqp();
static int dowaitpid_sqp();

/*
** stack manipulation and expression conversion
*/
static char *fgw_getstring();
static char *fgw_getvar();
static void fgw_freetssstack();
static int fgw_exprtype();
static int fgw_optype();
static int fgw_compare();
static void fgw_2int();
static int fgw_2decimal();
static void fgw_2double();
static void fgw_2string();
static int fgw_qualifier();
static int inaddsub_sqp();
static int inadd();
static int insub();
static void dtadd_sqp();
static void dtaddinv_sqp();
static void dtsub_sqp();
static void dtsubinv_sqp();
static int fgw_cvvar();
static int fgw_evalhash();
static void fgw_setint();
static void fgw_setdouble();

/*
** parser
*/
static void yyerror();
static int yylex();


/* Enabling traces.  */
#ifndef YYDEBUG
# define YYDEBUG 0
#endif

/* Enabling verbose error messages.  */
#ifdef YYERROR_VERBOSE
# undef YYERROR_VERBOSE
# define YYERROR_VERBOSE 1
#else
# define YYERROR_VERBOSE 0
#endif

/* Enabling the token table.  */
#ifndef YYTOKEN_TABLE
# define YYTOKEN_TABLE 0
#endif

#if ! defined YYSTYPE && ! defined YYSTYPE_IS_DECLARED
typedef union YYSTYPE
#line 312 "csqpy.y"
{
char		*var;		/* variable names */
tokenlist_t	*fntok;		/* function descriptors */
int 		(*func)();	/* function pointers */
instruction_t	*node;		/* instruction generation */
instruction_t	instr;		/* intermediate instructions */
exprstack_t	stack;		/* expression result */
char 		*tstart;	/* token start in source - for sql hacks */
fgw_fdesc	*fd;		/* output statements */
}
/* Line 193 of yacc.c.  */
#line 696 "csqpy.c"
	YYSTYPE;
# define yystype YYSTYPE /* obsolescent; will be withdrawn */
# define YYSTYPE_IS_DECLARED 1
# define YYSTYPE_IS_TRIVIAL 1
#endif



/* Copy the second part of user declarations.  */


/* Line 216 of yacc.c.  */
#line 709 "csqpy.c"

#ifdef short
# undef short
#endif

#ifdef YYTYPE_UINT8
typedef YYTYPE_UINT8 yytype_uint8;
#else
typedef unsigned char yytype_uint8;
#endif

#ifdef YYTYPE_INT8
typedef YYTYPE_INT8 yytype_int8;
#elif (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
typedef signed char yytype_int8;
#else
typedef short int yytype_int8;
#endif

#ifdef YYTYPE_UINT16
typedef YYTYPE_UINT16 yytype_uint16;
#else
typedef unsigned short int yytype_uint16;
#endif

#ifdef YYTYPE_INT16
typedef YYTYPE_INT16 yytype_int16;
#else
typedef short int yytype_int16;
#endif

#ifndef YYSIZE_T
# ifdef __SIZE_TYPE__
#  define YYSIZE_T __SIZE_TYPE__
# elif defined size_t
#  define YYSIZE_T size_t
# elif ! defined YYSIZE_T && (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
#  include <stddef.h> /* INFRINGES ON USER NAME SPACE */
#  define YYSIZE_T size_t
# else
#  define YYSIZE_T unsigned int
# endif
#endif

#define YYSIZE_MAXIMUM ((YYSIZE_T) -1)

#ifndef YY_
# if YYENABLE_NLS
#  if ENABLE_NLS
#   include <libintl.h> /* INFRINGES ON USER NAME SPACE */
#   define YY_(msgid) dgettext ("bison-runtime", msgid)
#  endif
# endif
# ifndef YY_
#  define YY_(msgid) msgid
# endif
#endif

/* Suppress unused-variable warnings by "using" E.  */
#if ! defined lint || defined __GNUC__
# define YYUSE(e) ((void) (e))
#else
# define YYUSE(e) /* empty */
#endif

/* Identity function, used to suppress warnings about constant conditions.  */
#ifndef lint
# define YYID(n) (n)
#else
#if (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
static int
YYID (int i)
#else
static int
YYID (i)
    int i;
#endif
{
  return i;
}
#endif

#if ! defined yyoverflow || YYERROR_VERBOSE

/* The parser invokes alloca or malloc; define the necessary symbols.  */

# ifdef YYSTACK_USE_ALLOCA
#  if YYSTACK_USE_ALLOCA
#   ifdef __GNUC__
#    define YYSTACK_ALLOC __builtin_alloca
#   elif defined __BUILTIN_VA_ARG_INCR
#    include <alloca.h> /* INFRINGES ON USER NAME SPACE */
#   elif defined _AIX
#    define YYSTACK_ALLOC __alloca
#   elif defined _MSC_VER
#    include <malloc.h> /* INFRINGES ON USER NAME SPACE */
#    define alloca _alloca
#   else
#    define YYSTACK_ALLOC alloca
#    if ! defined _ALLOCA_H && ! defined _STDLIB_H && (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
#     include <stdlib.h> /* INFRINGES ON USER NAME SPACE */
#     ifndef _STDLIB_H
#      define _STDLIB_H 1
#     endif
#    endif
#   endif
#  endif
# endif

# ifdef YYSTACK_ALLOC
   /* Pacify GCC's `empty if-body' warning.  */
#  define YYSTACK_FREE(Ptr) do { /* empty */; } while (YYID (0))
#  ifndef YYSTACK_ALLOC_MAXIMUM
    /* The OS might guarantee only one guard page at the bottom of the stack,
       and a page size can be as small as 4096 bytes.  So we cannot safely
       invoke alloca (N) if N exceeds 4096.  Use a slightly smaller number
       to allow for a few compiler-allocated temporary stack slots.  */
#   define YYSTACK_ALLOC_MAXIMUM 4032 /* reasonable circa 2006 */
#  endif
# else
#  define YYSTACK_ALLOC YYMALLOC
#  define YYSTACK_FREE YYFREE
#  ifndef YYSTACK_ALLOC_MAXIMUM
#   define YYSTACK_ALLOC_MAXIMUM YYSIZE_MAXIMUM
#  endif
#  if (defined __cplusplus && ! defined _STDLIB_H \
       && ! ((defined YYMALLOC || defined malloc) \
	     && (defined YYFREE || defined free)))
#   include <stdlib.h> /* INFRINGES ON USER NAME SPACE */
#   ifndef _STDLIB_H
#    define _STDLIB_H 1
#   endif
#  endif
#  ifndef YYMALLOC
#   define YYMALLOC malloc
#   if ! defined malloc && ! defined _STDLIB_H && (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
void *malloc (YYSIZE_T); /* INFRINGES ON USER NAME SPACE */
#   endif
#  endif
#  ifndef YYFREE
#   define YYFREE free
#   if ! defined free && ! defined _STDLIB_H && (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
void free (void *); /* INFRINGES ON USER NAME SPACE */
#   endif
#  endif
# endif
#endif /* ! defined yyoverflow || YYERROR_VERBOSE */


#if (! defined yyoverflow \
     && (! defined __cplusplus \
	 || (defined YYSTYPE_IS_TRIVIAL && YYSTYPE_IS_TRIVIAL)))

/* A type that is properly aligned for any stack member.  */
union yyalloc
{
  yytype_int16 yyss;
  YYSTYPE yyvs;
  };

/* The size of the maximum gap between one aligned stack and the next.  */
# define YYSTACK_GAP_MAXIMUM (sizeof (union yyalloc) - 1)

/* The size of an array large to enough to hold all stacks, each with
   N elements.  */
# define YYSTACK_BYTES(N) \
     ((N) * (sizeof (yytype_int16) + sizeof (YYSTYPE)) \
      + YYSTACK_GAP_MAXIMUM)

/* Copy COUNT objects from FROM to TO.  The source and destination do
   not overlap.  */
# ifndef YYCOPY
#  if defined __GNUC__ && 1 < __GNUC__
#   define YYCOPY(To, From, Count) \
      __builtin_memcpy (To, From, (Count) * sizeof (*(From)))
#  else
#   define YYCOPY(To, From, Count)		\
      do					\
	{					\
	  YYSIZE_T yyi;				\
	  for (yyi = 0; yyi < (Count); yyi++)	\
	    (To)[yyi] = (From)[yyi];		\
	}					\
      while (YYID (0))
#  endif
# endif

/* Relocate STACK from its old location to the new one.  The
   local variables YYSIZE and YYSTACKSIZE give the old and new number of
   elements in the stack, and YYPTR gives the new location of the
   stack.  Advance YYPTR to a properly aligned location for the next
   stack.  */
# define YYSTACK_RELOCATE(Stack)					\
    do									\
      {									\
	YYSIZE_T yynewbytes;						\
	YYCOPY (&yyptr->Stack, Stack, yysize);				\
	Stack = &yyptr->Stack;						\
	yynewbytes = yystacksize * sizeof (*Stack) + YYSTACK_GAP_MAXIMUM; \
	yyptr += yynewbytes / sizeof (*yyptr);				\
      }									\
    while (YYID (0))

#endif

/* YYFINAL -- State number of the termination state.  */
#define YYFINAL  32
/* YYLAST -- Last index in YYTABLE.  */
#define YYLAST   1054

/* YYNTOKENS -- Number of terminals.  */
#define YYNTOKENS  151
/* YYNNTS -- Number of nonterminals.  */
#define YYNNTS  141
/* YYNRULES -- Number of rules.  */
#define YYNRULES  330
/* YYNRULES -- Number of states.  */
#define YYNSTATES  611

/* YYTRANSLATE(YYLEX) -- Bison symbol number corresponding to YYLEX.  */
#define YYUNDEFTOK  2
#define YYMAXUTOK   390

#define YYTRANSLATE(YYX)						\
  ((unsigned int) (YYX) <= YYMAXUTOK ? yytranslate[YYX] : YYUNDEFTOK)

/* YYTRANSLATE[YYLEX] -- Bison symbol number corresponding to YYLEX.  */
static const yytype_uint8 yytranslate[] =
{
       0,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,   143,     2,     2,     2,
     145,   146,   137,   136,   144,   135,   150,   138,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,   147,     2,
     127,   126,   128,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,   148,     2,   149,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     2,     2,     2,     2,
       2,     2,     2,     2,     2,     2,     1,     2,     3,     4,
       5,     6,     7,     8,     9,    10,    11,    12,    13,    14,
      15,    16,    17,    18,    19,    20,    21,    22,    23,    24,
      25,    26,    27,    28,    29,    30,    31,    32,    33,    34,
      35,    36,    37,    38,    39,    40,    41,    42,    43,    44,
      45,    46,    47,    48,    49,    50,    51,    52,    53,    54,
      55,    56,    57,    58,    59,    60,    61,    62,    63,    64,
      65,    66,    67,    68,    69,    70,    71,    72,    73,    74,
      75,    76,    77,    78,    79,    80,    81,    82,    83,    84,
      85,    86,    87,    88,    89,    90,    91,    92,    93,    94,
      95,    96,    97,    98,    99,   100,   101,   102,   103,   104,
     105,   106,   107,   108,   109,   110,   111,   112,   113,   114,
     115,   116,   117,   118,   119,   120,   121,   122,   123,   124,
     125,   129,   130,   131,   132,   133,   134,   139,   140,   141,
     142
};

#if YYDEBUG
/* YYPRHS[YYN] -- Index of the first RHS symbol of rule number YYN in
   YYRHS.  */
static const yytype_uint16 yyprhs[] =
{
       0,     0,     3,     6,     9,    12,    13,    16,    17,    25,
      29,    33,    37,    39,    40,    43,    46,    47,    54,    57,
      58,    61,    63,    65,    66,    69,    72,    73,    79,    82,
      85,    88,    89,    92,    94,    97,   100,   103,   106,   109,
     111,   114,   116,   119,   120,   127,   134,   138,   139,   140,
     150,   151,   152,   163,   168,   169,   171,   173,   176,   182,
     187,   191,   196,   199,   204,   206,   209,   210,   212,   217,
     221,   223,   225,   227,   232,   237,   240,   246,   248,   250,
     255,   260,   265,   269,   270,   273,   276,   281,   286,   291,
     296,   300,   304,   308,   312,   314,   316,   318,   320,   322,
     324,   326,   327,   330,   334,   336,   339,   340,   341,   343,
     344,   351,   355,   356,   361,   362,   368,   370,   377,   382,
     386,   387,   390,   391,   396,   399,   401,   402,   405,   407,
     408,   421,   422,   428,   432,   434,   437,   439,   441,   443,
     446,   450,   455,   461,   466,   469,   473,   476,   477,   481,
     484,   486,   489,   491,   495,   500,   503,   505,   507,   509,
     510,   511,   512,   516,   517,   520,   521,   522,   526,   527,
     528,   532,   536,   538,   543,   548,   550,   552,   554,   555,
     558,   561,   562,   563,   564,   568,   570,   574,   578,   582,
     584,   585,   587,   588,   591,   595,   597,   600,   601,   604,
     605,   608,   611,   613,   617,   619,   621,   623,   625,   627,
     629,   631,   633,   635,   637,   639,   642,   644,   647,   648,
     653,   657,   661,   665,   669,   673,   677,   678,   683,   684,
     689,   692,   695,   699,   701,   704,   709,   710,   717,   723,
     728,   733,   737,   741,   744,   748,   752,   756,   760,   764,
     768,   772,   776,   778,   780,   782,   784,   786,   789,   792,
     794,   796,   798,   801,   804,   807,   808,   812,   814,   816,
     819,   824,   825,   829,   830,   837,   838,   842,   846,   852,
     853,   857,   858,   862,   864,   866,   868,   871,   872,   876,
     878,   880,   882,   884,   886,   888,   892,   895,   898,   900,
     903,   905,   906,   912,   913,   916,   917,   923,   926,   927,
     929,   932,   934,   936,   940,   942,   944,   948,   954,   958,
     960,   963,   967,   969,   971,   974,   976,   979,   981,   984,
     987
};

/* YYRHS -- A `-1'-separated list of the rules' RHS.  */
static const yytype_int16 yyrhs[] =
{
     152,     0,    -1,    20,   247,    -1,    19,   256,    -1,    18,
     196,    -1,    -1,   153,   154,    -1,    -1,    21,    22,    17,
     155,   218,   221,    17,    -1,    21,    23,    17,    -1,    24,
      23,   175,    -1,    24,    22,   175,    -1,    17,    -1,    -1,
     156,   157,    -1,    25,    17,    -1,    -1,     3,   160,   158,
     218,   221,    17,    -1,    58,   160,    -1,    -1,   159,   161,
      -1,    71,    -1,    72,    -1,    -1,   162,   168,    -1,   165,
      17,    -1,    -1,   166,   163,   243,   174,   175,    -1,    30,
     175,    -1,   167,    17,    -1,    34,   175,    -1,    -1,   164,
     180,    -1,    27,    -1,    26,    38,    -1,    26,    37,    -1,
      26,    36,    -1,    26,    35,    -1,    26,    33,    -1,    31,
      -1,    30,    32,    -1,    29,    -1,    26,    32,    -1,    -1,
      38,   256,   169,    87,   244,   175,    -1,    37,   176,   224,
     219,   230,    17,    -1,    36,   243,   175,    -1,    -1,    -1,
      35,   245,     8,   170,   256,   144,   171,   256,   175,    -1,
      -1,    -1,    33,    38,   172,   244,   173,     8,   256,   144,
     256,   175,    -1,    32,   243,   174,   175,    -1,    -1,    28,
      -1,    17,    -1,   218,   177,    -1,     6,    73,   218,   222,
     221,    -1,     7,   218,   222,   221,    -1,     6,   245,   222,
      -1,   178,     5,   222,   221,    -1,   184,   241,    -1,    12,
      70,   179,    38,    -1,   179,    -1,    69,    68,    -1,    -1,
     181,    -1,    45,   261,   189,    17,    -1,    46,   259,    17,
      -1,   195,    -1,   193,    -1,   182,    -1,    53,    10,   187,
      17,    -1,    53,    49,   245,    17,    -1,   183,   211,    -1,
      80,    79,    83,   245,    17,    -1,   199,    -1,   205,    -1,
      42,    80,   188,    17,    -1,    44,    84,   245,   191,    -1,
      43,    83,   245,   191,    -1,    39,   192,    17,    -1,    -1,
      40,    17,    -1,    41,    17,    -1,    54,    83,   186,    17,
      -1,    53,    83,   245,    17,    -1,    55,    83,   245,    17,
      -1,    52,    83,   245,    17,    -1,   184,   218,   241,    -1,
      51,    84,   185,    -1,    55,    84,   185,    -1,    50,    84,
     245,    -1,   245,    -1,    77,    -1,   245,    -1,    76,    -1,
      75,    -1,    41,    -1,    78,    -1,    -1,    74,   190,    -1,
     190,   144,   256,    -1,   256,    -1,    81,   245,    -1,    -1,
      -1,   243,    -1,    -1,    48,   218,   194,   244,   230,    17,
      -1,    47,   196,    17,    -1,    -1,   257,   197,   126,   247,
      -1,    -1,   257,   198,   265,   126,   247,    -1,   200,    -1,
      67,    83,   245,   204,   201,   202,    -1,    65,    64,   203,
      17,    -1,    66,   203,    17,    -1,    -1,    63,   245,    -1,
      -1,    62,   245,     9,   245,    -1,    77,   204,    -1,   245,
      -1,    -1,    61,    12,    -1,   209,    -1,    -1,    57,   256,
     206,    84,   208,   218,   222,   221,   224,   219,   232,    17,
      -1,    -1,     6,   245,   207,   222,   211,    -1,    56,   245,
      17,    -1,     5,    -1,     6,    73,    -1,     7,    -1,   217,
      -1,    73,    -1,   210,   211,    -1,   216,   221,    17,    -1,
       5,   218,   222,   221,    -1,     6,    73,   218,   222,   221,
      -1,     7,   218,   222,   221,    -1,   224,   212,    -1,   219,
     230,    17,    -1,   213,    17,    -1,    -1,   215,   214,   221,
      -1,     6,   245,    -1,     4,    -1,     6,    73,    -1,     7,
      -1,   217,   218,   222,    -1,     5,    73,   218,   222,    -1,
      73,   218,    -1,     4,    -1,    59,    -1,    60,    -1,    -1,
      -1,    -1,     8,   220,   190,    -1,    -1,    64,   203,    -1,
      -1,    -1,     9,   223,   284,    -1,    -1,    -1,    86,   225,
     226,    -1,   226,   144,   227,    -1,   227,    -1,   145,   253,
     146,   228,    -1,    99,   253,    28,   228,    -1,   196,    -1,
      40,    -1,    41,    -1,    -1,   229,   196,    -1,   232,   231,
      -1,    -1,    -1,    -1,    10,   233,   234,    -1,    93,    -1,
      92,   235,   236,    -1,    91,   235,   236,    -1,    90,   235,
     238,    -1,    89,    -1,    -1,   245,    -1,    -1,    88,   237,
      -1,   237,   144,   245,    -1,   245,    -1,   239,   240,    -1,
      -1,    82,   245,    -1,    -1,   103,   245,    -1,    85,   242,
      -1,   245,    -1,    90,   235,   238,    -1,    89,    -1,   246,
      -1,   245,    -1,   284,    -1,   248,    -1,   253,    -1,   253,
      -1,   248,    -1,    11,    -1,    97,    -1,   258,    -1,   258,
     265,    -1,   261,    -1,   248,    16,    -1,    -1,   100,   249,
     272,     3,    -1,   248,   134,   248,    -1,   248,   101,   248,
      -1,   248,   136,   248,    -1,   248,   135,   248,    -1,   248,
     137,   248,    -1,   248,   138,   248,    -1,    -1,   248,   142,
     250,   269,    -1,    -1,   248,   139,   251,   255,    -1,   135,
     248,    -1,   136,   248,    -1,   145,   248,   146,    -1,   252,
      -1,   143,   248,    -1,   102,   145,   248,   146,    -1,    -1,
     248,   286,   254,   145,   287,   146,    -1,   248,   288,   248,
     125,   248,    -1,   248,   289,   248,   291,    -1,   248,   290,
     248,   291,    -1,   247,   124,   247,    -1,   247,   125,   247,
      -1,   133,   247,    -1,   248,    98,   282,    -1,   248,   283,
     248,    -1,   248,   131,   248,    -1,   248,   130,   248,    -1,
     248,   127,   248,    -1,   248,   129,   248,    -1,   248,   128,
     248,    -1,   145,   253,   146,    -1,   113,    -1,   112,    -1,
     111,    -1,   110,    -1,   107,    -1,   109,   267,    -1,   108,
     267,    -1,   115,    -1,   114,    -1,   257,    -1,    12,   260,
      -1,    12,   260,    -1,    12,   260,    -1,    -1,   145,   284,
     146,    -1,    62,    -1,    33,    -1,    13,   264,    -1,    12,
     147,    12,   264,    -1,    -1,    15,   262,   266,    -1,    -1,
      14,   145,   284,   146,   263,   266,    -1,    -1,   145,   284,
     146,    -1,   148,   248,   149,    -1,   148,   248,   144,   248,
     149,    -1,    -1,   268,    83,   269,    -1,    -1,   268,    83,
     269,    -1,   271,    -1,   116,    -1,   271,    -1,   116,   270,
      -1,    -1,   145,    11,   146,    -1,   122,    -1,   121,    -1,
     120,    -1,   119,    -1,   118,    -1,   117,    -1,   248,   273,
     277,    -1,   274,   281,    -1,   273,   275,    -1,   275,    -1,
     274,   279,    -1,   279,    -1,    -1,    99,   248,   276,    28,
     248,    -1,    -1,   278,   281,    -1,    -1,    99,   247,   280,
      28,   248,    -1,    30,   248,    -1,    -1,    97,    -1,   133,
      97,    -1,   126,    -1,   132,    -1,   284,   144,   285,    -1,
     285,    -1,   247,    -1,   259,   150,   137,    -1,   259,   150,
     145,   284,   146,    -1,   247,    83,   247,    -1,    87,    -1,
     133,    87,    -1,   287,   144,   247,    -1,   247,    -1,   106,
      -1,   133,   106,    -1,   105,    -1,   133,   105,    -1,   104,
      -1,   133,   104,    -1,   103,   248,    -1,    -1
};

/* YYRLINE[YYN] -- source line where rule number YYN was defined.  */
static const yytype_uint16 yyrline[] =
{
       0,   392,   392,   404,   416,   426,   426,   433,   433,   467,
     481,   507,   533,   534,   534,   572,   578,   578,   604,   629,
     629,   642,   643,   648,   648,   665,   833,   833,   860,   873,
     883,   902,   902,   910,   911,   912,   913,   914,   915,   917,
     918,   920,   921,   926,   926,   949,  1006,  1043,  1050,  1043,
    1086,  1088,  1086,  1121,  1138,  1139,  1142,  1144,  1145,  1149,
    1153,  1165,  1169,  1171,  1172,  1174,  1175,  1181,  1200,  1209,
    1226,  1227,  1228,  1267,  1268,  1278,  1287,  1300,  1301,  1302,
    1303,  1327,  1352,  1353,  1355,  1356,  1358,  1361,  1370,  1379,
    1387,  1397,  1403,  1410,  1419,  1447,  1448,  1458,  1463,  1465,
    1466,  1468,  1476,  1485,  1488,  1492,  1493,  1504,  1505,  1522,
    1522,  1537,  1542,  1542,  1555,  1555,  1570,  1579,  1623,  1638,
    1654,  1655,  1657,  1658,  1660,  1666,  1668,  1669,  1684,  1693,
    1693,  1746,  1746,  1763,  1779,  1780,  1781,  1782,  1783,  1785,
    1786,  1794,  1795,  1796,  1798,  1802,  1833,  1881,  1881,  1893,
    1909,  1910,  1911,  1913,  1914,  1915,  1917,  1918,  1919,  1921,
    1926,  1927,  1927,  1945,  1951,  1970,  1971,  1971,  1990,  1991,
    1991,  2005,  2006,  2008,  2009,  2010,  2012,  2019,  2026,  2026,
    2044,  2046,  2166,  2167,  2167,  2185,  2189,  2193,  2197,  2214,
    2218,  2219,  2223,  2224,  2226,  2235,  2245,  2247,  2257,  2259,
    2268,  2270,  2272,  2275,  2299,  2306,  2307,  2309,  2321,  2326,
    2335,  2336,  2341,  2357,  2365,  2379,  2390,  2396,  2405,  2405,
    2425,  2431,  2437,  2443,  2449,  2455,  2461,  2461,  2472,  2472,
    2483,  2489,  2495,  2496,  2505,  2506,  2511,  2511,  2539,  2548,
    2557,  2566,  2573,  2580,  2587,  2596,  2603,  2610,  2617,  2624,
    2631,  2638,  2640,  2643,  2646,  2650,  2654,  2657,  2662,  2667,
    2670,  2674,  2682,  2723,  2766,  2805,  2809,  2819,  2832,  2842,
    2851,  2863,  2863,  2885,  2885,  2905,  2913,  2925,  2928,  2932,
    2937,  2946,  2950,  2958,  2961,  2965,  2968,  2972,  2975,  3000,
    3003,  3006,  3009,  3012,  3015,  3019,  3020,  3022,  3023,  3025,
    3026,  3028,  3028,  3053,  3053,  3061,  3061,  3086,  3087,  3096,
    3099,  3103,  3104,  3106,  3110,  3115,  3118,  3129,  3132,  3141,
    3144,  3148,  3158,  3169,  3172,  3176,  3179,  3183,  3186,  3190,
    3191
};
#endif

#if YYDEBUG || YYERROR_VERBOSE || YYTOKEN_TABLE
/* YYTNAME[SYMBOL-NUM] -- String name of the symbol SYMBOL-NUM.
   First, the terminals, then, starting at YYNTOKENS, nonterminals.  */
static const char *const yytname[] =
{
  "$end", "error", "$undefined", "END", "INSERT", "SELECT", "EXECUTE",
  "CALL", "INTO", "USING", "FORMAT", "CNST", "VAR", "FNCT", "FNDP", "FNDN",
  "PFIXFNCT", "LASTOK", "VASTOK", "VARTOK", "XPRTOK", "S_END", "COMPOUND",
  "IMMEDIATE", "BEGIN", "QUIT", "C_END", "DONE", "THEN", "FI", "ELSE",
  "ELIF", "IF", "WAIT", "PARENT", "CLONE", "WHILE", "FOREACH", "FOR",
  "EXIT", "BREAK", "CONTINUE", "WHENEVER", "UNLOAD", "LOAD", "INVOKE",
  "DISPOSE", "LET", "DISPLAY", "WIDTH", "READ", "INPUT", "WRITE", "OUTPUT",
  "APPEND", "PIPE", "FREE", "PREPARE", "CREATE", "UPDATE", "DELETE",
  "SOURCE", "USER", "AS", "CONNECTION", "SET", "DISCONNECT", "CONNECT",
  "HOLD", "WITH", "CURSOR", "FUNCTION", "PROCEDURE", "SQLTOK", "RETURNING",
  "HTML", "PLAIN", "DEFAULT", "STOP", "LOG", "ERROR", "DELIMITER", "BY",
  "TO", "FROM", "PATTERN", "AGGREGATE", "IN", "HEADERS", "BINARY",
  "DELIMITED", "FULL", "VERTICAL", "BRIEF", "EXTERNAL", "SCRATCH", "TEMP",
  "NULLVALUE", "IS", "WHEN", "CASE", "PICTURE", "COLUMN", "ESCAPE", "LIKE",
  "MATCHES", "BETWEEN", "TYPEDATE", "TYPEINTVL", "TYPEDTIME", "TYPEMONEY",
  "TYPEDEC", "TYPEFLOAT", "TYPEINT", "TYPEBYTE", "TYPESTRING", "FRACTION",
  "SECOND", "MINUTE", "HOUR", "DAY", "MONTH", "YEAR", "ASSIGN", "OR",
  "AND", "'='", "'<'", "'>'", "GEQ", "LEQ", "NEQ", "EQ", "NOT", "DPIPE",
  "'-'", "'+'", "'*'", "'/'", "CAST", "PLUS", "NEG", "UNITS", "'$'", "','",
  "'('", "')'", "':'", "'['", "']'", "'.'", "$accept", "target", "@1",
  "stmt", "@2", "@3", "stmt1", "@4", "@5", "fnproc", "stmt2", "@6", "@7",
  "@8", "done", "elif", "endif", "ctrl", "@9", "@10", "@11", "@12", "@13",
  "then", "lastok", "fselect", "fsel1", "cursor", "whold", "plain",
  "breaks", "output", "input", "input1", "input2", "append", "outfmt",
  "errcl", "retcl", "retlist", "del", "exitcl", "display", "@14", "assign",
  "assign1", "@15", "@16", "connect", "conn1", "as", "user", "con", "src",
  "sql", "@17", "@18", "psql", "sql1", "select", "destcl", "dstcl",
  "dstcl1", "@19", "dstcl2", "sql2", "dml", "newstcl", "into", "@20",
  "tmpcon", "using", "@21", "aggcl", "@22", "agglst", "aggasn", "aggas1",
  "@23", "format", "format2", "format1", "@24", "ftype", "fspec",
  "headers", "hlist", "fdel", "fdel1", "delesc", "pattern", "pat1",
  "allexp", "elist", "exp", "boolexp", "t_aexp", "t_exp", "@25", "@26",
  "@27", "t_exp1", "t_bexp", "@28", "typecl", "ovarcl", "ovarcl1",
  "ivarcl", "dvarcl", "ivarcl1", "funcl", "@29", "@30", "flist", "rangecl",
  "qualcl", "castql", "unitcls", "unitcle", "fractcl", "unitcl", "casecl",
  "olcase", "obcase", "lcase", "@31", "lelse", "@32", "bcase", "@33",
  "elsecl", "nullcl", "eqcl", "t_elist", "t_elst1", "incl", "inlist",
  "betweencl", "mrexcl", "lrexcl", "escape", 0
};
#endif

# ifdef YYPRINT
/* YYTOKNUM[YYLEX-NUM] -- Internal token number corresponding to
   token YYLEX-NUM.  */
static const yytype_uint16 yytoknum[] =
{
       0,   256,   257,   258,   259,   260,   261,   262,   263,   264,
     265,   266,   267,   268,   269,   270,   271,   272,   273,   274,
     275,   276,   277,   278,   279,   280,   281,   282,   283,   284,
     285,   286,   287,   288,   289,   290,   291,   292,   293,   294,
     295,   296,   297,   298,   299,   300,   301,   302,   303,   304,
     305,   306,   307,   308,   309,   310,   311,   312,   313,   314,
     315,   316,   317,   318,   319,   320,   321,   322,   323,   324,
     325,   326,   327,   328,   329,   330,   331,   332,   333,   334,
     335,   336,   337,   338,   339,   340,   341,   342,   343,   344,
     345,   346,   347,   348,   349,   350,   351,   352,   353,   354,
     355,   356,   357,   358,   359,   360,   361,   362,   363,   364,
     365,   366,   367,   368,   369,   370,   371,   372,   373,   374,
     375,   376,   377,   378,   379,   380,    61,    60,    62,   381,
     382,   383,   384,   385,   386,    45,    43,    42,    47,   387,
     388,   389,   390,    36,    44,    40,    41,    58,    91,    93,
      46
};
# endif

/* YYR1[YYN] -- Symbol number of symbol that rule YYN derives.  */
static const yytype_uint16 yyr1[] =
{
       0,   151,   152,   152,   152,   153,   152,   155,   154,   154,
     154,   154,   154,   156,   154,   157,   158,   157,   157,   159,
     157,   160,   160,   162,   161,   161,   163,   161,   161,   161,
     161,   164,   161,   165,   165,   165,   165,   165,   165,   166,
     166,   167,   167,   169,   168,   168,   168,   170,   171,   168,
     172,   173,   168,   168,   174,   174,   175,   176,   176,   176,
     176,   177,   177,   178,   178,   179,   179,   180,   180,   180,
     180,   180,   180,   180,   180,   180,   180,   180,   180,   180,
     180,   180,   180,   180,   181,   181,   182,   182,   182,   182,
     183,   184,   184,   184,   185,   186,   186,   187,   187,   188,
     188,   189,   189,   190,   190,   191,   191,   192,   192,   194,
     193,   195,   197,   196,   198,   196,   199,   200,   200,   200,
     201,   201,   202,   202,   203,   203,   204,   204,   205,   206,
     205,   207,   205,   205,   208,   208,   208,   208,   208,   209,
     209,   210,   210,   210,   211,   212,   212,   214,   213,   213,
     215,   215,   215,   216,   216,   216,   217,   217,   217,   218,
     219,   220,   219,   221,   221,   222,   223,   222,   224,   225,
     224,   226,   226,   227,   227,   227,   228,   228,   229,   228,
     230,   231,   232,   233,   232,   234,   234,   234,   234,   234,
     235,   235,   236,   236,   237,   237,   238,   239,   239,   240,
     240,   241,   242,   242,   242,   243,   243,   244,   245,   246,
     247,   247,   248,   248,   248,   248,   248,   248,   249,   248,
     248,   248,   248,   248,   248,   248,   250,   248,   251,   248,
     248,   248,   248,   248,   252,   252,   254,   253,   253,   253,
     253,   253,   253,   253,   253,   253,   253,   253,   253,   253,
     253,   253,   255,   255,   255,   255,   255,   255,   255,   255,
     255,   256,   257,   258,   259,   260,   260,   261,   261,   261,
     261,   262,   261,   263,   261,   264,   264,   265,   265,   266,
     266,   267,   267,   268,   268,   269,   269,   270,   270,   271,
     271,   271,   271,   271,   271,   272,   272,   273,   273,   274,
     274,   276,   275,   278,   277,   280,   279,   281,   281,   282,
     282,   283,   283,   284,   284,   285,   285,   285,   285,   286,
     286,   287,   287,   288,   288,   289,   289,   290,   290,   291,
     291
};

/* YYR2[YYN] -- Number of symbols composing right hand side of rule YYN.  */
static const yytype_uint8 yyr2[] =
{
       0,     2,     2,     2,     2,     0,     2,     0,     7,     3,
       3,     3,     1,     0,     2,     2,     0,     6,     2,     0,
       2,     1,     1,     0,     2,     2,     0,     5,     2,     2,
       2,     0,     2,     1,     2,     2,     2,     2,     2,     1,
       2,     1,     2,     0,     6,     6,     3,     0,     0,     9,
       0,     0,    10,     4,     0,     1,     1,     2,     5,     4,
       3,     4,     2,     4,     1,     2,     0,     1,     4,     3,
       1,     1,     1,     4,     4,     2,     5,     1,     1,     4,
       4,     4,     3,     0,     2,     2,     4,     4,     4,     4,
       3,     3,     3,     3,     1,     1,     1,     1,     1,     1,
       1,     0,     2,     3,     1,     2,     0,     0,     1,     0,
       6,     3,     0,     4,     0,     5,     1,     6,     4,     3,
       0,     2,     0,     4,     2,     1,     0,     2,     1,     0,
      12,     0,     5,     3,     1,     2,     1,     1,     1,     2,
       3,     4,     5,     4,     2,     3,     2,     0,     3,     2,
       1,     2,     1,     3,     4,     2,     1,     1,     1,     0,
       0,     0,     3,     0,     2,     0,     0,     3,     0,     0,
       3,     3,     1,     4,     4,     1,     1,     1,     0,     2,
       2,     0,     0,     0,     3,     1,     3,     3,     3,     1,
       0,     1,     0,     2,     3,     1,     2,     0,     2,     0,
       2,     2,     1,     3,     1,     1,     1,     1,     1,     1,
       1,     1,     1,     1,     1,     2,     1,     2,     0,     4,
       3,     3,     3,     3,     3,     3,     0,     4,     0,     4,
       2,     2,     3,     1,     2,     4,     0,     6,     5,     4,
       4,     3,     3,     2,     3,     3,     3,     3,     3,     3,
       3,     3,     1,     1,     1,     1,     1,     2,     2,     1,
       1,     1,     2,     2,     2,     0,     3,     1,     1,     2,
       4,     0,     3,     0,     6,     0,     3,     3,     5,     0,
       3,     0,     3,     1,     1,     1,     2,     0,     3,     1,
       1,     1,     1,     1,     1,     3,     2,     2,     1,     2,
       1,     0,     5,     0,     2,     0,     5,     2,     0,     1,
       2,     1,     1,     3,     1,     1,     3,     5,     3,     1,
       2,     3,     1,     1,     2,     1,     2,     1,     2,     2,
       0
};

/* YYDEFACT[STATE-NAME] -- Default rule to reduce with in state
   STATE-NUM when YYTABLE doesn't specify something else to do.  Zero
   means the default is an error.  */
static const yytype_uint16 yydefact[] =
{
       5,     0,     0,     0,     0,    13,   265,     4,   112,     3,
     261,   212,   265,   275,     0,   271,   268,   267,   213,   218,
       0,     0,     0,     0,     0,     0,     2,   211,   233,   210,
     214,   216,     1,    12,     0,     0,     6,    19,     0,   262,
       0,     0,     0,   263,     0,   269,     0,   279,     0,     0,
     243,     0,   230,   231,   234,     0,   211,   210,     0,     0,
     217,   319,     0,     0,   327,   325,   323,   311,     0,     0,
       0,     0,     0,   312,     0,     0,     0,     0,     0,     0,
     228,   226,     0,   236,     0,     0,     0,     0,   215,     0,
       0,     0,     0,     0,     0,     0,    14,    31,   265,   315,
       0,     0,   314,     0,     0,   275,     0,     0,   284,   294,
     293,   292,   291,   290,   289,   272,     0,   283,     0,     0,
       0,   308,   300,     0,     0,   232,   251,   241,   242,   309,
       0,   244,   221,   248,   250,   249,   247,   246,   320,   328,
     326,   324,   220,   223,   222,   224,   225,     0,     0,   245,
       0,     0,   330,   330,     0,     7,     9,    56,    11,    10,
      21,    22,    16,    15,    18,     0,    33,    41,     0,    39,
       0,    20,     0,    83,     0,    26,     0,   263,     0,     0,
       0,   266,   113,     0,   270,   276,   273,     0,   305,     0,
     303,   298,   219,     0,   299,   296,   235,   310,   256,   281,
     281,   255,   254,   253,   252,   260,   259,   229,   287,   227,
     285,     0,     0,     0,   239,   240,     0,   277,   159,   159,
      42,    38,    37,    36,    35,    34,    40,    28,    30,     0,
       0,     0,     0,   159,     0,    24,   156,   159,     0,   159,
     107,     0,     0,     0,     0,     0,     0,     0,     0,   159,
       0,     0,     0,     0,     0,     0,     0,     0,   157,   158,
       0,     0,     0,   159,     0,    32,    67,    72,   168,   159,
      71,    70,    77,   116,    78,   128,   168,   163,   159,    25,
       0,    29,   318,   316,     0,   313,   115,   279,   280,     0,
     301,   297,   295,   308,   307,   258,     0,   257,     0,   286,
     322,     0,   238,   329,     0,   163,   163,    54,   206,   205,
     208,   209,    50,     0,   208,     0,     0,   159,   168,    66,
      43,   159,   165,   159,   131,   165,     0,   108,    84,    85,
       0,     0,     0,     0,   101,   265,     0,     0,   109,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,   129,
       0,   126,     0,   125,     0,   155,     0,   169,    75,   160,
       0,   139,     0,     0,   165,    54,     0,   274,     0,     0,
     304,     0,     0,     0,   237,   278,     0,     0,    55,     0,
       0,    47,    46,   159,   165,   165,   160,     0,     0,     0,
      57,     0,    64,     0,     0,   165,   166,   163,   165,   165,
     163,    82,    99,   100,     0,   106,   106,     0,     0,   264,
      69,   111,     0,    93,    91,    94,     0,    98,    97,     0,
       0,     0,    95,     0,    96,     0,    92,   133,     0,     0,
       0,   124,   119,   126,     0,     0,   150,     0,   152,   161,
     144,     0,   147,   182,     0,    90,   164,   140,   153,     0,
     317,   306,     0,   282,   288,   321,     8,    17,    53,    51,
     207,     0,   165,    60,   163,   182,    66,    65,   165,    62,
       0,   154,     0,   141,   163,   168,   143,    79,     0,    81,
      80,   102,   104,    68,   182,    89,    73,    74,    87,    86,
      88,     0,   118,   127,   120,     0,     0,     0,   175,   170,
     172,   151,   149,     0,   146,   163,   183,     0,   181,   204,
     190,   201,   202,    27,   302,     0,     0,   163,    59,     0,
       0,   163,     0,   167,   142,   132,   105,     0,     0,   134,
       0,   136,   138,   159,   137,     0,   122,    76,   210,   210,
       0,   162,   148,     0,   145,   180,   197,   191,     0,    48,
      58,    45,    63,    61,    44,   103,   110,   135,   165,   121,
       0,   117,   178,   178,   171,   189,   190,   190,   190,   185,
     184,     0,   203,   199,     0,     0,   163,     0,   176,   177,
     174,     0,   173,   197,   192,   192,   198,     0,   196,     0,
       0,   168,     0,   179,   188,     0,   187,   186,   200,     0,
      49,   160,   123,   193,   195,    52,   182,     0,     0,   194,
     130
};

/* YYDEFGOTO[NTERM-NUM].  */
static const yytype_int16 yydefgoto[] =
{
      -1,     4,     5,    36,   218,    37,    96,   219,    97,   162,
     171,   172,   280,   173,   174,   175,   176,   235,   394,   461,
     575,   380,   515,   379,   158,   318,   390,   391,   392,   265,
     266,   267,   268,   269,   414,   423,   419,   404,   408,   481,
     479,   326,   270,   412,   271,   498,    40,    41,   272,   273,
     536,   561,   352,   431,   274,   428,   399,   533,   275,   276,
     358,   440,   441,   505,   442,   277,   278,   305,   443,   503,
     363,   397,   472,   359,   435,   499,   500,   580,   581,   507,
     545,   508,   543,   570,   546,   596,   603,   572,   573,   588,
     445,   511,   307,   459,   308,   309,    99,   314,    48,   148,
     147,    28,    29,   150,   207,   482,    10,    30,   100,    39,
      31,    47,   287,    45,    88,   115,   295,   116,   209,   299,
     117,   120,   190,   121,   191,   369,   292,   293,   122,   289,
     195,   131,    82,   460,   102,    83,   301,    84,    85,    86,
     214
};

/* YYPACT[STATE-NUM] -- Index in YYTABLE of the portion describing
   STATE-NUM.  */
#define YYPACT_NINF -448
static const yytype_int16 yypact[] =
{
     114,    29,    29,    52,    80,   101,   -92,  -448,  -136,  -448,
    -448,  -448,  -103,   -29,   -26,  -448,  -448,  -448,  -448,  -448,
     -15,    52,   739,   739,   739,    52,    -1,   835,  -448,  -448,
     -57,  -448,  -448,  -448,   123,   159,  -448,    11,   433,  -448,
      15,   -57,   143,  -448,   433,  -448,   433,   351,   493,   739,
    -448,   739,    33,    33,  -448,    -1,   726,    14,    52,    52,
    -448,  -448,   -59,   739,  -448,  -448,  -448,  -448,   739,   739,
     739,   739,   739,  -448,   -54,   739,   739,   739,   739,   739,
    -448,  -448,   739,  -448,   739,   739,   739,   739,  -448,   140,
     161,   169,   169,   112,   174,   112,  -448,   863,  -103,   -27,
      50,   -60,  -448,    52,    77,   -29,     7,    12,  -448,  -448,
    -448,  -448,  -448,  -448,  -448,  -448,   125,  -448,    52,   629,
     207,   -11,  -448,   228,   319,  -448,  -448,    87,  -448,  -448,
     119,  -448,   672,   850,   850,   850,   850,   850,  -448,  -448,
    -448,  -448,   130,    35,    35,  -107,  -107,   378,   727,   850,
      82,   422,   575,   575,   275,  -448,  -448,  -448,  -448,  -448,
    -448,  -448,  -448,  -448,  -448,   274,  -448,  -448,     8,  -448,
     169,  -448,   390,   974,   208,  -448,   222,   102,    52,   -30,
     433,  -448,    -1,    52,  -448,  -448,  -448,   727,    -1,   739,
     144,  -448,  -448,   739,  -448,  -448,  -448,  -448,  -448,   351,
     351,  -448,  -448,  -448,  -448,  -448,  -448,  -448,   109,  -448,
    -448,    52,   739,   739,  -448,  -448,   739,  -448,  -448,  -448,
    -448,  -448,  -448,  -448,  -448,  -448,  -448,  -448,  -448,    52,
     221,   739,    52,   192,    29,  -448,  -448,   187,   590,  -448,
      52,   244,   253,   200,   199,   202,   156,   271,    29,  -448,
     204,   205,   209,     6,   210,   122,   739,    29,  -448,  -448,
     220,   604,   211,  -448,   206,  -448,  -448,  -448,   213,  -448,
    -448,  -448,  -448,  -448,  -448,  -448,   213,   231,  -448,  -448,
      52,  -448,    -1,  -448,   433,  -448,    -1,   351,  -448,   272,
     850,  -448,  -448,   273,   850,  -448,   219,  -448,   294,  -448,
      -1,    19,   850,   850,   212,   231,   231,   286,  -448,  -448,
     782,   106,  -448,   307,   850,   169,   646,  -448,   213,    93,
    -448,  -448,   313,  -448,  -448,   313,   299,  -448,  -448,  -448,
     -17,   739,   739,   176,   250,   -92,   308,   309,  -448,   739,
     739,   739,   158,   739,   739,   660,   739,   739,   314,  -448,
     604,   269,   315,  -448,   739,  -448,   251,  -448,  -448,    22,
     248,  -448,   604,   320,   313,   286,    20,  -448,   739,   310,
    -448,   727,   190,    52,  -448,  -448,   324,   325,  -448,   169,
     433,  -448,  -448,  -448,   313,   313,   335,   282,   261,   287,
    -448,   352,  -448,   248,   288,   313,  -448,   231,   313,   313,
     231,  -448,  -448,  -448,   341,   278,   278,    29,   356,  -448,
    -448,  -448,   433,  -448,  -448,  -448,   360,  -448,  -448,   361,
     365,   371,  -448,   372,  -448,   376,  -448,  -448,   285,   381,
     388,  -448,  -448,   269,   739,     5,  -448,   683,  -448,  -448,
    -448,   384,  -448,   395,   306,  -448,  -448,  -448,  -448,   169,
    -448,   850,   739,  -448,  -448,    -1,  -448,  -448,  -448,  -448,
     263,    29,   313,  -448,   231,   395,   346,  -448,   313,  -448,
     433,  -448,   433,  -448,   231,   213,  -448,  -448,   739,  -448,
    -448,   277,  -448,  -448,   395,  -448,  -448,  -448,  -448,  -448,
    -448,    53,  -448,  -448,   353,   401,    52,    52,  -448,   290,
    -448,  -448,  -448,    29,  -448,   231,  -448,   412,  -448,  -448,
     739,  -448,  -448,  -448,   850,   424,   293,   231,  -448,   413,
     402,   231,   169,   263,  -448,  -448,  -448,    29,   426,  -448,
     377,  -448,  -448,  -448,  -448,   739,   398,  -448,   434,   317,
       5,   277,  -448,   184,  -448,  -448,   370,  -448,    29,  -448,
    -448,  -448,  -448,  -448,  -448,  -448,  -448,  -448,   313,  -448,
     739,  -448,   201,   201,  -448,  -448,   739,   739,   739,  -448,
    -448,   739,  -448,   379,   331,    29,   231,   455,  -448,  -448,
    -448,    29,  -448,   370,   392,   392,  -448,   739,  -448,    29,
     169,   213,   739,  -448,  -448,   739,  -448,  -448,  -448,   169,
    -448,   335,  -448,   337,  -448,  -448,   395,   739,   466,  -448,
    -448
};

/* YYPGOTO[NTERM-NUM].  */
static const yytype_int16 yypgoto[] =
{
    -448,  -448,  -448,  -448,  -448,  -448,  -448,  -448,  -448,   403,
    -448,  -448,  -448,  -448,  -448,  -448,  -448,  -448,  -448,  -448,
    -448,  -448,  -448,   132,   -89,  -448,  -448,  -448,    34,  -448,
    -448,  -448,  -448,   180,   155,  -448,  -448,  -448,  -448,     9,
      97,  -448,  -448,  -448,  -448,     1,  -448,  -448,  -448,  -448,
    -448,  -448,  -328,    76,  -448,  -448,  -448,  -448,  -448,  -448,
    -266,  -448,  -448,  -448,  -448,  -448,    25,  -102,  -377,  -448,
    -177,  -205,  -448,  -312,  -448,  -448,   -23,   -52,  -448,  -447,
    -448,   -93,  -448,  -448,  -428,   -66,  -448,   -61,  -448,  -448,
     131,  -448,  -209,  -392,    40,  -448,    18,    24,  -448,  -448,
    -448,  -448,   -18,  -448,  -448,    -2,     0,  -448,   280,    -8,
     283,  -448,  -448,   423,   490,   245,   334,    46,  -179,  -448,
    -133,  -448,  -448,  -448,   347,  -448,  -448,  -448,   415,  -448,
     246,  -448,  -448,   -33,   358,  -448,  -448,  -448,  -448,  -448,
     389
};

/* YYTABLE[YYPACT[STATE-NUM]].  What to do in state STATE-NUM.  If
   positive, shift that token.  If negative, reduce the rule which
   number is the opposite.  If zero, do what YYDEFACT says.
   If YYTABLE_NINF, syntax error.  */
#define YYTABLE_NINF -265
static const yytype_int16 yytable[] =
{
       9,     8,     7,   159,    43,   101,   386,    57,   288,   465,
     361,   106,  -114,   107,    93,   210,   342,     6,   519,   193,
     484,    26,   429,   315,   402,   157,   436,    27,   437,   438,
     439,   327,    80,   138,   446,    81,    94,   528,   129,    50,
     226,     6,    38,    55,    42,    27,    52,    53,    54,    56,
     139,   140,   141,    38,   210,   343,   178,   236,   529,   530,
     531,   403,    27,    11,    12,    13,    14,    15,    27,    95,
      27,   365,   119,   123,   130,   124,   127,   128,   522,   227,
      32,   228,    27,    27,   180,    16,   181,   132,   118,   344,
     177,    87,   133,   134,   135,   136,   137,    58,    59,   142,
     143,   144,   145,   146,   496,   387,   149,   283,   151,   152,
     153,   154,   258,   259,    17,   284,    44,   306,    33,    46,
     400,   182,    34,    58,    59,    35,   532,    27,   376,   377,
      49,   319,     1,     2,     3,   322,   188,   325,   583,   584,
     585,   103,    27,   250,   251,    89,    90,   338,   388,    18,
     497,   180,    19,   185,    20,   105,   180,   155,   186,   448,
     126,   355,   389,   373,   180,   374,   450,   360,   333,    13,
      14,    15,    78,    79,    80,    81,   364,    81,   156,   463,
     464,    91,    92,   160,   161,    21,   157,    22,    23,    16,
     471,   163,   453,   474,   475,    24,   282,    25,   316,   317,
     179,   286,    27,   183,    27,   346,   347,    27,   187,   525,
     192,   311,    59,   290,   311,   385,   197,   294,    17,   395,
     473,   398,   311,   476,   606,   279,   382,   211,    60,   300,
    -210,  -210,   320,   417,   418,    27,   302,   303,   210,   281,
     304,   578,   579,   189,    60,   296,   296,    55,     8,   337,
      55,   366,  -264,   310,   298,   349,   310,   517,    55,   312,
     321,   328,   311,   521,   310,    76,    77,    78,    79,    80,
     329,   313,    81,   565,   566,   567,   568,   569,   324,   601,
     330,   462,   331,   335,   350,   356,   332,   518,   339,   340,
     458,    60,   341,   345,   354,   362,   348,   524,    55,   357,
     368,   353,   371,   193,   310,   372,   220,   221,    27,   222,
     223,   224,   225,    63,   378,   381,   401,    11,    12,    13,
      14,    15,   396,    42,   407,   410,   411,   409,   542,    63,
     430,   427,   432,   444,   434,    60,   454,   447,   452,    16,
     550,   456,   457,   439,   553,   347,    75,    76,    77,    78,
      79,    80,   466,   576,    81,   467,   384,   468,   477,   478,
     513,   375,    75,    76,    77,    78,    79,    80,    17,   491,
      81,   405,   406,   483,   196,   470,    63,   485,   486,   413,
     415,   416,   487,   420,   421,   424,   425,   415,   488,   489,
     353,   455,   451,   490,   433,   509,   510,    27,   492,   591,
     493,   504,   353,    18,    27,   506,    19,   180,    20,    75,
      76,    77,    78,    79,    80,   389,   535,    81,   537,   216,
      63,   527,   229,   230,   217,   231,   232,   233,   234,   544,
     551,   558,   548,   554,   540,     8,    27,   549,    60,   523,
     552,    22,    23,   556,    11,    98,    13,    14,    15,    24,
     557,    51,   571,    75,    76,    77,    78,    79,    80,   516,
     560,    81,   562,   563,   592,   125,    16,   108,   109,   110,
     111,   112,   113,   114,   495,   589,   514,   502,   538,   539,
     595,   607,   587,   610,   512,   198,   199,   200,   201,   202,
     203,   204,   205,   206,    27,    17,    27,   449,   164,   393,
     520,   600,   426,   480,    11,    12,    13,    14,    15,   494,
     605,   582,   541,   608,    55,    55,   534,   564,   526,   597,
      27,    27,   594,    63,   469,   555,    16,   336,   184,   334,
      18,   104,   367,    19,   297,    20,   194,   291,   285,   370,
       8,     0,   215,     0,     0,     0,   574,   212,     0,     0,
     547,     0,     0,     0,     0,    17,    75,    76,    77,    78,
      79,    80,     0,     0,    81,     0,    21,     0,    22,    23,
       0,     0,     0,   590,     0,   559,    24,     0,    25,     0,
       0,     8,   593,     0,     0,     0,     0,   599,     0,     0,
      18,    60,   118,    19,     0,    20,     0,     0,     0,     0,
     577,    11,    12,    13,    14,    15,   547,   547,   547,     0,
       0,   586,     0,     0,     0,    11,    12,    13,    14,    15,
       0,     0,     0,    16,     0,     0,     0,   598,    22,    23,
       0,     0,   602,     0,     0,   604,    24,    16,    51,     0,
       0,     0,     0,     0,     0,    60,     0,   609,     0,     0,
       0,     0,    17,     0,     0,     0,     0,    11,    12,    13,
      14,    15,     0,   323,     0,     0,    17,     0,     0,     0,
       0,    11,    12,    13,    14,    15,    63,     0,   213,    16,
       0,   351,     0,     0,     0,     0,     0,    18,    60,     0,
      19,     0,    20,    16,    11,    12,    13,    14,    15,     0,
       0,    18,     0,     0,    19,     0,    20,     0,    17,    75,
      76,    77,    78,    79,    80,     0,    16,    81,     0,   383,
       0,     0,    17,     0,     0,    22,    23,     0,   189,     0,
      63,     0,     0,    24,     0,    51,     0,   422,     0,    22,
      23,     0,    60,    18,     0,    17,    19,    24,    20,    51,
      11,    12,    13,    14,    15,     0,   501,    18,     0,     0,
      19,     0,    20,    75,    76,    77,    78,    79,    80,     0,
       0,    81,    16,  -265,     0,     0,     0,     0,     0,     0,
      18,    22,    23,    19,     0,    20,     0,     0,     0,    24,
       0,    51,     0,     0,     0,    22,    23,     0,    60,     0,
       0,    17,     0,    24,     0,    51,    75,    76,    77,    78,
      79,    80,     0,    61,    81,     0,     0,     0,    22,    23,
       0,     0,     0,     0,    62,     0,    24,    63,    51,     0,
      64,    65,    66,     0,     0,     0,    18,     0,     0,    19,
       0,    20,     0,   208,   109,   110,   111,   112,   113,   114,
       0,    60,    67,    68,    69,    70,    71,    72,    73,    74,
      75,    76,    77,    78,    79,    80,    60,     0,    81,    61,
       0,     0,   125,     0,    22,    23,     0,     0,     0,     0,
      62,     0,    24,    63,    51,     0,    64,    65,    66,   165,
     166,     0,   167,   168,   169,   -23,   -23,   170,   -23,   -23,
     -23,   -23,     0,     0,     0,     0,  -211,  -211,    67,    68,
      69,    70,    71,    72,    73,    74,    75,    76,    77,    78,
      79,    80,    61,     0,    81,     0,     0,     0,     0,     0,
       0,     0,     0,    62,     0,     0,    63,     0,     0,    64,
      65,    66,     0,     0,     0,     0,     0,     0,     0,     0,
       0,    63,     0,     0,     0,     0,     0,     0,     0,     0,
       0,    67,    68,    69,    70,    71,    72,    73,    74,    75,
      76,    77,    78,    79,    80,     0,     0,    81,   236,   237,
     238,   239,     0,     0,    75,    76,    77,    78,    79,    80,
       0,     0,    81,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,     0,     0,     0,     0,     0,     0,     0,
       0,     0,     0,   240,   241,   242,   243,   244,   245,   246,
     247,   248,   249,     0,   250,   251,   252,   253,   254,   255,
     256,   257,     0,   258,   259,     0,     0,     0,     0,   260,
     261,   262,     0,     0,     0,     0,     0,   263,     0,     0,
       0,     0,     0,     0,   264
};

static const yytype_int16 yycheck[] =
{
       2,     1,     1,    92,    12,    38,   318,    25,   187,   386,
     276,    44,   148,    46,     3,   148,    10,    12,   465,    30,
     412,     3,   350,   232,    41,    17,     4,     3,     6,     7,
       8,   240,   139,    87,   362,   142,    25,   484,    97,    21,
      32,    12,   145,    25,   147,    21,    22,    23,    24,    25,
     104,   105,   106,   145,   187,    49,    83,     4,     5,     6,
       7,    78,    38,    11,    12,    13,    14,    15,    44,    58,
      46,   280,    48,    49,   133,    51,    58,    59,   470,   168,
       0,   170,    58,    59,   144,    33,   146,    63,    99,    83,
      98,   148,    68,    69,    70,    71,    72,   124,   125,    75,
      76,    77,    78,    79,    99,    12,    82,   137,    84,    85,
      86,    87,    59,    60,    62,   145,   145,   219,    17,   145,
     325,   103,    21,   124,   125,    24,    73,   103,   305,   306,
     145,   233,    18,    19,    20,   237,   118,   239,   566,   567,
     568,   126,   118,    50,    51,    22,    23,   249,    55,    97,
     145,   144,   100,   146,   102,    12,   144,    17,   146,   364,
     146,   263,    69,   144,   144,   146,   146,   269,    12,    13,
      14,    15,   137,   138,   139,   142,   278,   142,    17,   384,
     385,    22,    23,    71,    72,   133,    17,   135,   136,    33,
     395,    17,   371,   398,   399,   143,   178,   145,     6,     7,
     150,   183,   178,   126,   180,    83,    84,   183,    83,   475,
       3,   229,   125,   189,   232,   317,    97,   193,    62,   321,
     397,   323,   240,   400,   601,    17,   315,   145,    16,   211,
     124,   125,   234,    75,    76,   211,   212,   213,   371,    17,
     216,    40,    41,    99,    16,   199,   200,   229,   248,   248,
     232,   284,   150,   229,   145,   257,   232,   462,   240,    38,
      73,    17,   280,   468,   240,   135,   136,   137,   138,   139,
      17,   231,   142,    89,    90,    91,    92,    93,   238,   591,
      80,   383,    83,    12,    64,    79,    84,   464,    84,    84,
     379,    16,    83,    83,    83,    64,   256,   474,   280,    86,
      28,   261,    83,    30,   280,    11,    32,    33,   284,    35,
      36,    37,    38,   101,    28,     8,    17,    11,    12,    13,
      14,    15,     9,   147,    74,    17,    17,   335,   505,   101,
      61,    17,    17,    85,    83,    16,   146,    17,    28,    33,
     517,    17,    17,     8,   521,    84,   134,   135,   136,   137,
     138,   139,    70,   558,   142,    68,   316,     5,    17,    81,
     449,   149,   134,   135,   136,   137,   138,   139,    62,    84,
     142,   331,   332,    17,   146,    87,   101,    17,    17,   339,
     340,   341,    17,   343,   344,   345,   346,   347,    17,    17,
     350,   373,   368,    17,   354,    89,    90,   373,    17,   576,
      12,    17,   362,    97,   380,    10,   100,   144,   102,   134,
     135,   136,   137,   138,   139,    69,    63,   142,    17,   144,
     101,   144,    32,    33,   149,    35,    36,    37,    38,    17,
      17,   533,     8,   522,   144,   435,   412,   144,    16,   472,
      38,   135,   136,    17,    11,    12,    13,    14,    15,   143,
      73,   145,    82,   134,   135,   136,   137,   138,   139,   461,
      62,   142,    28,   146,     9,   146,    33,   116,   117,   118,
     119,   120,   121,   122,   434,   144,   452,   437,   496,   497,
      88,   144,   103,    17,   444,   107,   108,   109,   110,   111,
     112,   113,   114,   115,   470,    62,   472,   365,    95,   319,
     466,   590,   347,   406,    11,    12,    13,    14,    15,   433,
     599,   563,   503,   606,   496,   497,   491,   540,   478,   585,
     496,   497,   583,   101,   393,   527,    33,   247,   105,   246,
      97,    41,   287,   100,   200,   102,   121,   190,   180,   293,
     540,    -1,   153,    -1,    -1,    -1,   548,   125,    -1,    -1,
     510,    -1,    -1,    -1,    -1,    62,   134,   135,   136,   137,
     138,   139,    -1,    -1,   142,    -1,   133,    -1,   135,   136,
      -1,    -1,    -1,   575,    -1,   535,   143,    -1,   145,    -1,
      -1,   581,   581,    -1,    -1,    -1,    -1,   589,    -1,    -1,
      97,    16,    99,   100,    -1,   102,    -1,    -1,    -1,    -1,
     560,    11,    12,    13,    14,    15,   566,   567,   568,    -1,
      -1,   571,    -1,    -1,    -1,    11,    12,    13,    14,    15,
      -1,    -1,    -1,    33,    -1,    -1,    -1,   587,   135,   136,
      -1,    -1,   592,    -1,    -1,   595,   143,    33,   145,    -1,
      -1,    -1,    -1,    -1,    -1,    16,    -1,   607,    -1,    -1,
      -1,    -1,    62,    -1,    -1,    -1,    -1,    11,    12,    13,
      14,    15,    -1,    73,    -1,    -1,    62,    -1,    -1,    -1,
      -1,    11,    12,    13,    14,    15,   101,    -1,   103,    33,
      -1,    77,    -1,    -1,    -1,    -1,    -1,    97,    16,    -1,
     100,    -1,   102,    33,    11,    12,    13,    14,    15,    -1,
      -1,    97,    -1,    -1,   100,    -1,   102,    -1,    62,   134,
     135,   136,   137,   138,   139,    -1,    33,   142,    -1,    73,
      -1,    -1,    62,    -1,    -1,   135,   136,    -1,    99,    -1,
     101,    -1,    -1,   143,    -1,   145,    -1,    77,    -1,   135,
     136,    -1,    16,    97,    -1,    62,   100,   143,   102,   145,
      11,    12,    13,    14,    15,    -1,    73,    97,    -1,    -1,
     100,    -1,   102,   134,   135,   136,   137,   138,   139,    -1,
      -1,   142,    33,   101,    -1,    -1,    -1,    -1,    -1,    -1,
      97,   135,   136,   100,    -1,   102,    -1,    -1,    -1,   143,
      -1,   145,    -1,    -1,    -1,   135,   136,    -1,    16,    -1,
      -1,    62,    -1,   143,    -1,   145,   134,   135,   136,   137,
     138,   139,    -1,    87,   142,    -1,    -1,    -1,   135,   136,
      -1,    -1,    -1,    -1,    98,    -1,   143,   101,   145,    -1,
     104,   105,   106,    -1,    -1,    -1,    97,    -1,    -1,   100,
      -1,   102,    -1,   116,   117,   118,   119,   120,   121,   122,
      -1,    16,   126,   127,   128,   129,   130,   131,   132,   133,
     134,   135,   136,   137,   138,   139,    16,    -1,   142,    87,
      -1,    -1,   146,    -1,   135,   136,    -1,    -1,    -1,    -1,
      98,    -1,   143,   101,   145,    -1,   104,   105,   106,    26,
      27,    -1,    29,    30,    31,    32,    33,    34,    35,    36,
      37,    38,    -1,    -1,    -1,    -1,   124,   125,   126,   127,
     128,   129,   130,   131,   132,   133,   134,   135,   136,   137,
     138,   139,    87,    -1,   142,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    98,    -1,    -1,   101,    -1,    -1,   104,
     105,   106,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   101,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,   126,   127,   128,   129,   130,   131,   132,   133,   134,
     135,   136,   137,   138,   139,    -1,    -1,   142,     4,     5,
       6,     7,    -1,    -1,   134,   135,   136,   137,   138,   139,
      -1,    -1,   142,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,    -1,
      -1,    -1,    -1,    39,    40,    41,    42,    43,    44,    45,
      46,    47,    48,    -1,    50,    51,    52,    53,    54,    55,
      56,    57,    -1,    59,    60,    -1,    -1,    -1,    -1,    65,
      66,    67,    -1,    -1,    -1,    -1,    -1,    73,    -1,    -1,
      -1,    -1,    -1,    -1,    80
};

/* YYSTOS[STATE-NUM] -- The (internal number of the) accessing
   symbol of state STATE-NUM.  */
static const yytype_uint16 yystos[] =
{
       0,    18,    19,    20,   152,   153,    12,   196,   257,   256,
     257,    11,    12,    13,    14,    15,    33,    62,    97,   100,
     102,   133,   135,   136,   143,   145,   247,   248,   252,   253,
     258,   261,     0,    17,    21,    24,   154,   156,   145,   260,
     197,   198,   147,   260,   145,   264,   145,   262,   249,   145,
     247,   145,   248,   248,   248,   247,   248,   253,   124,   125,
      16,    87,    98,   101,   104,   105,   106,   126,   127,   128,
     129,   130,   131,   132,   133,   134,   135,   136,   137,   138,
     139,   142,   283,   286,   288,   289,   290,   148,   265,    22,
      23,    22,    23,     3,    25,    58,   157,   159,    12,   247,
     259,   284,   285,   126,   265,    12,   284,   284,   116,   117,
     118,   119,   120,   121,   122,   266,   268,   271,    99,   248,
     272,   274,   279,   248,   248,   146,   146,   247,   247,    97,
     133,   282,   248,   248,   248,   248,   248,   248,    87,   104,
     105,   106,   248,   248,   248,   248,   248,   251,   250,   248,
     254,   248,   248,   248,   248,    17,    17,    17,   175,   175,
      71,    72,   160,    17,   160,    26,    27,    29,    30,    31,
      34,   161,   162,   164,   165,   166,   167,   260,    83,   150,
     144,   146,   247,   126,   264,   146,   146,    83,   247,    99,
     273,   275,     3,    30,   279,   281,   146,    97,   107,   108,
     109,   110,   111,   112,   113,   114,   115,   255,   116,   269,
     271,   145,   125,   103,   291,   291,   144,   149,   155,   158,
      32,    33,    35,    36,    37,    38,    32,   175,   175,    32,
      33,    35,    36,    37,    38,   168,     4,     5,     6,     7,
      39,    40,    41,    42,    43,    44,    45,    46,    47,    48,
      50,    51,    52,    53,    54,    55,    56,    57,    59,    60,
      65,    66,    67,    73,    80,   180,   181,   182,   183,   184,
     193,   195,   199,   200,   205,   209,   210,   216,   217,    17,
     163,    17,   247,   137,   145,   285,   247,   263,   269,   280,
     248,   275,   277,   278,   248,   267,   268,   267,   145,   270,
     247,   287,   248,   248,   248,   218,   218,   243,   245,   246,
     248,   253,    38,   245,   248,   243,     6,     7,   176,   218,
     256,    73,   218,    73,   245,   218,   192,   243,    17,    17,
      80,    83,    84,    12,   261,    12,   259,   196,   218,    84,
      84,    83,    10,    49,    83,    83,    83,    84,   245,   256,
      64,    77,   203,   245,    83,   218,    79,    86,   211,   224,
     218,   211,    64,   221,   218,   243,   284,   266,    28,   276,
     281,    83,    11,   144,   146,   149,   221,   221,    28,   174,
     172,     8,   175,    73,   245,   218,   224,    12,    55,    69,
     177,   178,   179,   184,   169,   218,     9,   222,   218,   207,
     222,    17,    41,    78,   188,   245,   245,    74,   189,   260,
      17,    17,   194,   245,   185,   245,   245,    75,    76,   187,
     245,   245,    77,   186,   245,   245,   185,    17,   206,   203,
      61,   204,    17,   245,    83,   225,     4,     6,     7,     8,
     212,   213,   215,   219,    85,   241,   203,    17,   222,   174,
     146,   248,    28,   269,   146,   247,    17,    17,   175,   244,
     284,   170,   218,   222,   222,   219,    70,    68,     5,   241,
      87,   222,   223,   221,   222,   222,   221,    17,    81,   191,
     191,   190,   256,    17,   244,    17,    17,    17,    17,    17,
      17,    84,    17,    12,   204,   245,    99,   145,   196,   226,
     227,    73,   245,   220,    17,   214,    10,   230,   232,    89,
      90,   242,   245,   175,   248,   173,   256,   222,   221,   230,
     179,   222,   244,   284,   221,   211,   245,   144,   230,     5,
       6,     7,    73,   208,   217,    63,   201,    17,   253,   253,
     144,   190,   221,   233,    17,   231,   235,   245,     8,   144,
     221,    17,    38,   221,   175,   256,    17,    73,   218,   245,
      62,   202,    28,   146,   227,    89,    90,    91,    92,    93,
     234,    82,   238,   239,   256,   171,   222,   245,    40,    41,
     228,   229,   228,   235,   235,   235,   245,   103,   240,   144,
     256,   221,     9,   196,   238,    88,   236,   236,   245,   256,
     175,   224,   245,   237,   245,   175,   219,   144,   232,   245,
      17
};

#define yyerrok		(yyerrstatus = 0)
#define yyclearin	(yychar = YYEMPTY)
#define YYEMPTY		(-2)
#define YYEOF		0

#define YYACCEPT	goto yyacceptlab
#define YYABORT		goto yyabortlab
#define YYERROR		goto yyerrorlab


/* Like YYERROR except do call yyerror.  This remains here temporarily
   to ease the transition to the new meaning of YYERROR, for GCC.
   Once GCC version 2 has supplanted version 1, this can go.  */

#define YYFAIL		goto yyerrlab

#define YYRECOVERING()  (!!yyerrstatus)

#define YYBACKUP(Token, Value)					\
do								\
  if (yychar == YYEMPTY && yylen == 1)				\
    {								\
      yychar = (Token);						\
      yylval = (Value);						\
      yytoken = YYTRANSLATE (yychar);				\
      YYPOPSTACK (1);						\
      goto yybackup;						\
    }								\
  else								\
    {								\
      yyerror (YY_("syntax error: cannot back up")); \
      YYERROR;							\
    }								\
while (YYID (0))


#define YYTERROR	1
#define YYERRCODE	256


/* YYLLOC_DEFAULT -- Set CURRENT to span from RHS[1] to RHS[N].
   If N is 0, then set CURRENT to the empty location which ends
   the previous symbol: RHS[0] (always defined).  */

#define YYRHSLOC(Rhs, K) ((Rhs)[K])
#ifndef YYLLOC_DEFAULT
# define YYLLOC_DEFAULT(Current, Rhs, N)				\
    do									\
      if (YYID (N))                                                    \
	{								\
	  (Current).first_line   = YYRHSLOC (Rhs, 1).first_line;	\
	  (Current).first_column = YYRHSLOC (Rhs, 1).first_column;	\
	  (Current).last_line    = YYRHSLOC (Rhs, N).last_line;		\
	  (Current).last_column  = YYRHSLOC (Rhs, N).last_column;	\
	}								\
      else								\
	{								\
	  (Current).first_line   = (Current).last_line   =		\
	    YYRHSLOC (Rhs, 0).last_line;				\
	  (Current).first_column = (Current).last_column =		\
	    YYRHSLOC (Rhs, 0).last_column;				\
	}								\
    while (YYID (0))
#endif


/* YY_LOCATION_PRINT -- Print the location on the stream.
   This macro was not mandated originally: define only if we know
   we won't break user code: when these are the locations we know.  */

#ifndef YY_LOCATION_PRINT
# if YYLTYPE_IS_TRIVIAL
#  define YY_LOCATION_PRINT(File, Loc)			\
     fprintf (File, "%d.%d-%d.%d",			\
	      (Loc).first_line, (Loc).first_column,	\
	      (Loc).last_line,  (Loc).last_column)
# else
#  define YY_LOCATION_PRINT(File, Loc) ((void) 0)
# endif
#endif


/* YYLEX -- calling `yylex' with the right arguments.  */

#ifdef YYLEX_PARAM
# define YYLEX yylex (YYLEX_PARAM)
#else
# define YYLEX yylex ()
#endif

/* Enable debugging if requested.  */
#if YYDEBUG

# ifndef YYFPRINTF
#  include <stdio.h> /* INFRINGES ON USER NAME SPACE */
#  define YYFPRINTF fprintf
# endif

# define YYDPRINTF(Args)			\
do {						\
  if (yydebug)					\
    YYFPRINTF Args;				\
} while (YYID (0))

# define YY_SYMBOL_PRINT(Title, Type, Value, Location)			  \
do {									  \
  if (yydebug)								  \
    {									  \
      YYFPRINTF (stderr, "%s ", Title);					  \
      yy_symbol_print (stderr,						  \
		  Type, Value); \
      YYFPRINTF (stderr, "\n");						  \
    }									  \
} while (YYID (0))


/*--------------------------------.
| Print this symbol on YYOUTPUT.  |
`--------------------------------*/

/*ARGSUSED*/
#if (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
static void
yy_symbol_value_print (FILE *yyoutput, int yytype, YYSTYPE const * const yyvaluep)
#else
static void
yy_symbol_value_print (yyoutput, yytype, yyvaluep)
    FILE *yyoutput;
    int yytype;
    YYSTYPE const * const yyvaluep;
#endif
{
  if (!yyvaluep)
    return;
# ifdef YYPRINT
  if (yytype < YYNTOKENS)
    YYPRINT (yyoutput, yytoknum[yytype], *yyvaluep);
# else
  YYUSE (yyoutput);
# endif
  switch (yytype)
    {
      default:
	break;
    }
}


/*--------------------------------.
| Print this symbol on YYOUTPUT.  |
`--------------------------------*/

#if (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
static void
yy_symbol_print (FILE *yyoutput, int yytype, YYSTYPE const * const yyvaluep)
#else
static void
yy_symbol_print (yyoutput, yytype, yyvaluep)
    FILE *yyoutput;
    int yytype;
    YYSTYPE const * const yyvaluep;
#endif
{
  if (yytype < YYNTOKENS)
    YYFPRINTF (yyoutput, "token %s (", yytname[yytype]);
  else
    YYFPRINTF (yyoutput, "nterm %s (", yytname[yytype]);

  yy_symbol_value_print (yyoutput, yytype, yyvaluep);
  YYFPRINTF (yyoutput, ")");
}

/*------------------------------------------------------------------.
| yy_stack_print -- Print the state stack from its BOTTOM up to its |
| TOP (included).                                                   |
`------------------------------------------------------------------*/

#if (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
static void
yy_stack_print (yytype_int16 *bottom, yytype_int16 *top)
#else
static void
yy_stack_print (bottom, top)
    yytype_int16 *bottom;
    yytype_int16 *top;
#endif
{
  YYFPRINTF (stderr, "Stack now");
  for (; bottom <= top; ++bottom)
    YYFPRINTF (stderr, " %d", *bottom);
  YYFPRINTF (stderr, "\n");
}

# define YY_STACK_PRINT(Bottom, Top)				\
do {								\
  if (yydebug)							\
    yy_stack_print ((Bottom), (Top));				\
} while (YYID (0))


/*------------------------------------------------.
| Report that the YYRULE is going to be reduced.  |
`------------------------------------------------*/

#if (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
static void
yy_reduce_print (YYSTYPE *yyvsp, int yyrule)
#else
static void
yy_reduce_print (yyvsp, yyrule)
    YYSTYPE *yyvsp;
    int yyrule;
#endif
{
  int yynrhs = yyr2[yyrule];
  int yyi;
  unsigned long int yylno = yyrline[yyrule];
  YYFPRINTF (stderr, "Reducing stack by rule %d (line %lu):\n",
	     yyrule - 1, yylno);
  /* The symbols being reduced.  */
  for (yyi = 0; yyi < yynrhs; yyi++)
    {
      fprintf (stderr, "   $%d = ", yyi + 1);
      yy_symbol_print (stderr, yyrhs[yyprhs[yyrule] + yyi],
		       &(yyvsp[(yyi + 1) - (yynrhs)])
		       		       );
      fprintf (stderr, "\n");
    }
}

# define YY_REDUCE_PRINT(Rule)		\
do {					\
  if (yydebug)				\
    yy_reduce_print (yyvsp, Rule); \
} while (YYID (0))

/* Nonzero means print parse trace.  It is left uninitialized so that
   multiple parsers can coexist.  */
int yydebug;
#else /* !YYDEBUG */
# define YYDPRINTF(Args)
# define YY_SYMBOL_PRINT(Title, Type, Value, Location)
# define YY_STACK_PRINT(Bottom, Top)
# define YY_REDUCE_PRINT(Rule)
#endif /* !YYDEBUG */


/* YYINITDEPTH -- initial size of the parser's stacks.  */
#ifndef	YYINITDEPTH
# define YYINITDEPTH 200
#endif

/* YYMAXDEPTH -- maximum size the stacks can grow to (effective only
   if the built-in stack extension method is used).

   Do not make this value too large; the results are undefined if
   YYSTACK_ALLOC_MAXIMUM < YYSTACK_BYTES (YYMAXDEPTH)
   evaluated with infinite-precision integer arithmetic.  */

#ifndef YYMAXDEPTH
# define YYMAXDEPTH 10000
#endif



#if YYERROR_VERBOSE

# ifndef yystrlen
#  if defined __GLIBC__ && defined _STRING_H
#   define yystrlen strlen
#  else
/* Return the length of YYSTR.  */
#if (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
static YYSIZE_T
yystrlen (const char *yystr)
#else
static YYSIZE_T
yystrlen (yystr)
    const char *yystr;
#endif
{
  YYSIZE_T yylen;
  for (yylen = 0; yystr[yylen]; yylen++)
    continue;
  return yylen;
}
#  endif
# endif

# ifndef yystpcpy
#  if defined __GLIBC__ && defined _STRING_H && defined _GNU_SOURCE
#   define yystpcpy stpcpy
#  else
/* Copy YYSRC to YYDEST, returning the address of the terminating '\0' in
   YYDEST.  */
#if (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
static char *
yystpcpy (char *yydest, const char *yysrc)
#else
static char *
yystpcpy (yydest, yysrc)
    char *yydest;
    const char *yysrc;
#endif
{
  char *yyd = yydest;
  const char *yys = yysrc;

  while ((*yyd++ = *yys++) != '\0')
    continue;

  return yyd - 1;
}
#  endif
# endif

# ifndef yytnamerr
/* Copy to YYRES the contents of YYSTR after stripping away unnecessary
   quotes and backslashes, so that it's suitable for yyerror.  The
   heuristic is that double-quoting is unnecessary unless the string
   contains an apostrophe, a comma, or backslash (other than
   backslash-backslash).  YYSTR is taken from yytname.  If YYRES is
   null, do not copy; instead, return the length of what the result
   would have been.  */
static YYSIZE_T
yytnamerr (char *yyres, const char *yystr)
{
  if (*yystr == '"')
    {
      YYSIZE_T yyn = 0;
      char const *yyp = yystr;

      for (;;)
	switch (*++yyp)
	  {
	  case '\'':
	  case ',':
	    goto do_not_strip_quotes;

	  case '\\':
	    if (*++yyp != '\\')
	      goto do_not_strip_quotes;
	    /* Fall through.  */
	  default:
	    if (yyres)
	      yyres[yyn] = *yyp;
	    yyn++;
	    break;

	  case '"':
	    if (yyres)
	      yyres[yyn] = '\0';
	    return yyn;
	  }
    do_not_strip_quotes: ;
    }

  if (! yyres)
    return yystrlen (yystr);

  return yystpcpy (yyres, yystr) - yyres;
}
# endif

/* Copy into YYRESULT an error message about the unexpected token
   YYCHAR while in state YYSTATE.  Return the number of bytes copied,
   including the terminating null byte.  If YYRESULT is null, do not
   copy anything; just return the number of bytes that would be
   copied.  As a special case, return 0 if an ordinary "syntax error"
   message will do.  Return YYSIZE_MAXIMUM if overflow occurs during
   size calculation.  */
static YYSIZE_T
yysyntax_error (char *yyresult, int yystate, int yychar)
{
  int yyn = yypact[yystate];

  if (! (YYPACT_NINF < yyn && yyn <= YYLAST))
    return 0;
  else
    {
      int yytype = YYTRANSLATE (yychar);
      YYSIZE_T yysize0 = yytnamerr (0, yytname[yytype]);
      YYSIZE_T yysize = yysize0;
      YYSIZE_T yysize1;
      int yysize_overflow = 0;
      enum { YYERROR_VERBOSE_ARGS_MAXIMUM = 5 };
      char const *yyarg[YYERROR_VERBOSE_ARGS_MAXIMUM];
      int yyx;

# if 0
      /* This is so xgettext sees the translatable formats that are
	 constructed on the fly.  */
      YY_("syntax error, unexpected %s");
      YY_("syntax error, unexpected %s, expecting %s");
      YY_("syntax error, unexpected %s, expecting %s or %s");
      YY_("syntax error, unexpected %s, expecting %s or %s or %s");
      YY_("syntax error, unexpected %s, expecting %s or %s or %s or %s");
# endif
      char *yyfmt;
      char const *yyf;
      static char const yyunexpected[] = "syntax error, unexpected %s";
      static char const yyexpecting[] = ", expecting %s";
      static char const yyor[] = " or %s";
      char yyformat[sizeof yyunexpected
		    + sizeof yyexpecting - 1
		    + ((YYERROR_VERBOSE_ARGS_MAXIMUM - 2)
		       * (sizeof yyor - 1))];
      char const *yyprefix = yyexpecting;

      /* Start YYX at -YYN if negative to avoid negative indexes in
	 YYCHECK.  */
      int yyxbegin = yyn < 0 ? -yyn : 0;

      /* Stay within bounds of both yycheck and yytname.  */
      int yychecklim = YYLAST - yyn + 1;
      int yyxend = yychecklim < YYNTOKENS ? yychecklim : YYNTOKENS;
      int yycount = 1;

      yyarg[0] = yytname[yytype];
      yyfmt = yystpcpy (yyformat, yyunexpected);

      for (yyx = yyxbegin; yyx < yyxend; ++yyx)
	if (yycheck[yyx + yyn] == yyx && yyx != YYTERROR)
	  {
	    if (yycount == YYERROR_VERBOSE_ARGS_MAXIMUM)
	      {
		yycount = 1;
		yysize = yysize0;
		yyformat[sizeof yyunexpected - 1] = '\0';
		break;
	      }
	    yyarg[yycount++] = yytname[yyx];
	    yysize1 = yysize + yytnamerr (0, yytname[yyx]);
	    yysize_overflow |= (yysize1 < yysize);
	    yysize = yysize1;
	    yyfmt = yystpcpy (yyfmt, yyprefix);
	    yyprefix = yyor;
	  }

      yyf = YY_(yyformat);
      yysize1 = yysize + yystrlen (yyf);
      yysize_overflow |= (yysize1 < yysize);
      yysize = yysize1;

      if (yysize_overflow)
	return YYSIZE_MAXIMUM;

      if (yyresult)
	{
	  /* Avoid sprintf, as that infringes on the user's name space.
	     Don't have undefined behavior even if the translation
	     produced a string with the wrong number of "%s"s.  */
	  char *yyp = yyresult;
	  int yyi = 0;
	  while ((*yyp = *yyf) != '\0')
	    {
	      if (*yyp == '%' && yyf[1] == 's' && yyi < yycount)
		{
		  yyp += yytnamerr (yyp, yyarg[yyi++]);
		  yyf += 2;
		}
	      else
		{
		  yyp++;
		  yyf++;
		}
	    }
	}
      return yysize;
    }
}
#endif /* YYERROR_VERBOSE */


/*-----------------------------------------------.
| Release the memory associated to this symbol.  |
`-----------------------------------------------*/

/*ARGSUSED*/
#if (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
static void
yydestruct (const char *yymsg, int yytype, YYSTYPE *yyvaluep)
#else
static void
yydestruct (yymsg, yytype, yyvaluep)
    const char *yymsg;
    int yytype;
    YYSTYPE *yyvaluep;
#endif
{
  YYUSE (yyvaluep);

  if (!yymsg)
    yymsg = "Deleting";
  YY_SYMBOL_PRINT (yymsg, yytype, yyvaluep, yylocationp);

  switch (yytype)
    {

      default:
	break;
    }
}


/* Prevent warnings from -Wmissing-prototypes.  */

#ifdef YYPARSE_PARAM
#if defined __STDC__ || defined __cplusplus
int yyparse (void *YYPARSE_PARAM);
#else
int yyparse ();
#endif
#else /* ! YYPARSE_PARAM */
#if defined __STDC__ || defined __cplusplus
int yyparse (void);
#else
int yyparse ();
#endif
#endif /* ! YYPARSE_PARAM */



/* The look-ahead symbol.  */
int yychar;

/* The semantic value of the look-ahead symbol.  */
YYSTYPE yylval;

/* Number of syntax errors so far.  */
int yynerrs;



/*----------.
| yyparse.  |
`----------*/

#ifdef YYPARSE_PARAM
#if (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
int
yyparse (void *YYPARSE_PARAM)
#else
int
yyparse (YYPARSE_PARAM)
    void *YYPARSE_PARAM;
#endif
#else /* ! YYPARSE_PARAM */
#if (defined __STDC__ || defined __C99__FUNC__ \
     || defined __cplusplus || defined _MSC_VER)
int
yyparse (void)
#else
int
yyparse ()

#endif
#endif
{
  
  int yystate;
  int yyn;
  int yyresult;
  /* Number of tokens to shift before error messages enabled.  */
  int yyerrstatus;
  /* Look-ahead token as an internal (translated) token number.  */
  int yytoken = 0;
#if YYERROR_VERBOSE
  /* Buffer for error messages, and its allocated size.  */
  char yymsgbuf[128];
  char *yymsg = yymsgbuf;
  YYSIZE_T yymsg_alloc = sizeof yymsgbuf;
#endif

  /* Three stacks and their tools:
     `yyss': related to states,
     `yyvs': related to semantic values,
     `yyls': related to locations.

     Refer to the stacks thru separate pointers, to allow yyoverflow
     to reallocate them elsewhere.  */

  /* The state stack.  */
  yytype_int16 yyssa[YYINITDEPTH];
  yytype_int16 *yyss = yyssa;
  yytype_int16 *yyssp;

  /* The semantic value stack.  */
  YYSTYPE yyvsa[YYINITDEPTH];
  YYSTYPE *yyvs = yyvsa;
  YYSTYPE *yyvsp;



#define YYPOPSTACK(N)   (yyvsp -= (N), yyssp -= (N))

  YYSIZE_T yystacksize = YYINITDEPTH;

  /* The variables used to return semantic value and location from the
     action routines.  */
  YYSTYPE yyval;


  /* The number of symbols on the RHS of the reduced rule.
     Keep to zero when no symbol should be popped.  */
  int yylen = 0;

  YYDPRINTF ((stderr, "Starting parse\n"));

  yystate = 0;
  yyerrstatus = 0;
  yynerrs = 0;
  yychar = YYEMPTY;		/* Cause a token to be read.  */

  /* Initialize stack pointers.
     Waste one element of value and location stack
     so that they stay on the same level as the state stack.
     The wasted elements are never initialized.  */

  yyssp = yyss;
  yyvsp = yyvs;

  goto yysetstate;

/*------------------------------------------------------------.
| yynewstate -- Push a new state, which is found in yystate.  |
`------------------------------------------------------------*/
 yynewstate:
  /* In all cases, when you get here, the value and location stacks
     have just been pushed.  So pushing a state here evens the stacks.  */
  yyssp++;

 yysetstate:
  *yyssp = yystate;

  if (yyss + yystacksize - 1 <= yyssp)
    {
      /* Get the current used size of the three stacks, in elements.  */
      YYSIZE_T yysize = yyssp - yyss + 1;

#ifdef yyoverflow
      {
	/* Give user a chance to reallocate the stack.  Use copies of
	   these so that the &'s don't force the real ones into
	   memory.  */
	YYSTYPE *yyvs1 = yyvs;
	yytype_int16 *yyss1 = yyss;


	/* Each stack pointer address is followed by the size of the
	   data in use in that stack, in bytes.  This used to be a
	   conditional around just the two extra args, but that might
	   be undefined if yyoverflow is a macro.  */
	yyoverflow (YY_("memory exhausted"),
		    &yyss1, yysize * sizeof (*yyssp),
		    &yyvs1, yysize * sizeof (*yyvsp),

		    &yystacksize);

	yyss = yyss1;
	yyvs = yyvs1;
      }
#else /* no yyoverflow */
# ifndef YYSTACK_RELOCATE
      goto yyexhaustedlab;
# else
      /* Extend the stack our own way.  */
      if (YYMAXDEPTH <= yystacksize)
	goto yyexhaustedlab;
      yystacksize *= 2;
      if (YYMAXDEPTH < yystacksize)
	yystacksize = YYMAXDEPTH;

      {
	yytype_int16 *yyss1 = yyss;
	union yyalloc *yyptr =
	  (union yyalloc *) YYSTACK_ALLOC (YYSTACK_BYTES (yystacksize));
	if (! yyptr)
	  goto yyexhaustedlab;
	YYSTACK_RELOCATE (yyss);
	YYSTACK_RELOCATE (yyvs);

#  undef YYSTACK_RELOCATE
	if (yyss1 != yyssa)
	  YYSTACK_FREE (yyss1);
      }
# endif
#endif /* no yyoverflow */

      yyssp = yyss + yysize - 1;
      yyvsp = yyvs + yysize - 1;


      YYDPRINTF ((stderr, "Stack size increased to %lu\n",
		  (unsigned long int) yystacksize));

      if (yyss + yystacksize - 1 <= yyssp)
	YYABORT;
    }

  YYDPRINTF ((stderr, "Entering state %d\n", yystate));

  goto yybackup;

/*-----------.
| yybackup.  |
`-----------*/
yybackup:

  /* Do appropriate processing given the current state.  Read a
     look-ahead token if we need one and don't already have one.  */

  /* First try to decide what to do without reference to look-ahead token.  */
  yyn = yypact[yystate];
  if (yyn == YYPACT_NINF)
    goto yydefault;

  /* Not known => get a look-ahead token if don't already have one.  */

  /* YYCHAR is either YYEMPTY or YYEOF or a valid look-ahead symbol.  */
  if (yychar == YYEMPTY)
    {
      YYDPRINTF ((stderr, "Reading a token: "));
      yychar = YYLEX;
    }

  if (yychar <= YYEOF)
    {
      yychar = yytoken = YYEOF;
      YYDPRINTF ((stderr, "Now at end of input.\n"));
    }
  else
    {
      yytoken = YYTRANSLATE (yychar);
      YY_SYMBOL_PRINT ("Next token is", yytoken, &yylval, &yylloc);
    }

  /* If the proper action on seeing token YYTOKEN is to reduce or to
     detect an error, take that action.  */
  yyn += yytoken;
  if (yyn < 0 || YYLAST < yyn || yycheck[yyn] != yytoken)
    goto yydefault;
  yyn = yytable[yyn];
  if (yyn <= 0)
    {
      if (yyn == 0 || yyn == YYTABLE_NINF)
	goto yyerrlab;
      yyn = -yyn;
      goto yyreduce;
    }

  if (yyn == YYFINAL)
    YYACCEPT;

  /* Count tokens shifted since error; after three, turn off error
     status.  */
  if (yyerrstatus)
    yyerrstatus--;

  /* Shift the look-ahead token.  */
  YY_SYMBOL_PRINT ("Shifting", yytoken, &yylval, &yylloc);

  /* Discard the shifted token unless it is eof.  */
  if (yychar != YYEOF)
    yychar = YYEMPTY;

  yystate = yyn;
  *++yyvsp = yylval;

  goto yynewstate;


/*-----------------------------------------------------------.
| yydefault -- do the default action for the current state.  |
`-----------------------------------------------------------*/
yydefault:
  yyn = yydefact[yystate];
  if (yyn == 0)
    goto yyerrlab;
  goto yyreduce;


/*-----------------------------.
| yyreduce -- Do a reduction.  |
`-----------------------------*/
yyreduce:
  /* yyn is the number of a rule to reduce with.  */
  yylen = yyr2[yyn];

  /* If YYLEN is nonzero, implement the default value of the action:
     `$$ = $1'.

     Otherwise, the following line sets YYVAL to garbage.
     This behavior is undocumented and Bison
     users should not rely upon it.  Assigning to YYVAL
     unconditionally makes the parser a bit smaller, and it avoids a
     GCC warning that YYVAL may be used uninitialized.  */
  yyval = yyvsp[1-yylen];


  YY_REDUCE_PRINT (yyn);
  switch (yyn)
    {
        case 2:
#line 392 "csqpy.y"
    {
/*
** reposition lex pointer to first unparsed char
*/
			    if (yychar==0)
				pstate->ibufp--;
			    else if (yychar>0)
				pstate->ibufp=pstate->tokstart;
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			    YYACCEPT;
			;}
    break;

  case 3:
#line 404 "csqpy.y"
    {
/*
** reposition lex pointer to first unparsed char
*/
			    if (yychar==0)
				pstate->ibufp--;
			    else if (yychar>0)
				pstate->ibufp=pstate->tokstart;
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			    YYACCEPT;
			;}
    break;

  case 4:
#line 416 "csqpy.y"
    {
/*
** reposition lex pointer to first unparsed char
*/
			    if (yychar==0)
				pstate->ibufp--;
			    else if (yychar>0)
				pstate->ibufp=pstate->tokstart;
			    YYACCEPT;
			;}
    break;

  case 5:
#line 426 "csqpy.y"
    { pstate->parseroptions|=LASTHACK; ;}
    break;

  case 7:
#line 433 "csqpy.y"
    {
			    if (!pstate->control.count)
				FAILSYN;
			    switch (((controlstack_t *)
					fgw_stackpeek(&pstate->control))->state)
			    {
			      case S_COMPOUND:
			      case S_DISCOMP:
				break;
			      default:
				FAILSYN;
			    }
			;}
    break;

  case 8:
#line 445 "csqpy.y"
    {
			    controlstack_t *c;

			    if ((c=((controlstack_t *)
				fgw_stackpeek(&pstate->control)))->state)
			    {
				ssp->sqlend=c->text_end;
				ssp->sqlsv=*ssp->sqlend;
				*ssp->sqlend='\0';
				sql_run(c->text_start, ssp->stmt,
					pstate->touch);
				sql_freestatement(ssp->stmt);
				status=ssp->stmt->ca->sqlcode;
				ssp->stmt=NULL;
				if (status!=RC_NROWS)
				    if (pstate->error_cont)
					status=0;
				    else
					FAILCHECK
			    }
			    fgw_stackdrop(&pstate->control, 1);
			;}
    break;

  case 9:
#line 467 "csqpy.y"
    {
			    if (!pstate->control.count)
				FAILSYN;
			    switch (((controlstack_t *)
					fgw_stackpeek(&pstate->control))->state)
			    {
			      case S_DISIMM:
			      case S_IMMEDIATE:
				break;
			      default:
				FAILSYN;
			    }
			    fgw_stackdrop(&pstate->control, 1);
			;}
    break;

  case 10:
#line 481 "csqpy.y"
    {
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    if (pstate->control.count)
				switch (((controlstack_t *)
				    fgw_stackpeek(&pstate->control))->state)
				{
				  case S_ACTIVE:
				    c.state=S_IMMEDIATE;
				    break;
				  case S_IMMEDIATE:
				  case S_DISIMM:
				  case S_COMPOUND:
				  case S_DISCOMP:
				  case S_INPROC:
				  case S_DISPROC:
				    FAILSYN;
				    break;
				  default:
				    c.state=S_DISIMM;
				}
			    else
				c.state=S_IMMEDIATE;
			    fgw_stackpush(&pstate->control, &c);
			;}
    break;

  case 11:
#line 507 "csqpy.y"
    {
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    if (pstate->control.count)
				switch (((controlstack_t *)
				    fgw_stackpeek(&pstate->control))->state)
				{
				  case S_ACTIVE:
				    c.state=S_COMPOUND;
				    break;
				  case S_IMMEDIATE:
				  case S_DISIMM:
				  case S_COMPOUND:
				  case S_DISCOMP:
				  case S_INPROC:
				  case S_DISPROC:
				    FAILSYN;
				    break;
				  default:
				    c.state=S_DISCOMP;
				}
			    else
				c.state=S_COMPOUND;
			    fgw_stackpush(&pstate->control, &c);
			;}
    break;

  case 13:
#line 534 "csqpy.y"
    {
	    int s;
	    controlstack_t *c;

	    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
	    s=pstate->control.count? c->state: S_ACTIVE;
	    switch (s)
	    {
	      case S_IMMEDIATE:
		if (!(ssp->stmt=sql_newstatement(pstate)))
		    FAIL(RC_NOMEM)
		sql_setstmtcon(ssp->stmt, sql_getconnection(),
			       NULL, pstate);
		status=ssp->stmt->ca->sqlcode;
		FAILCHECK
		sql_run(ssp->sqlstart, ssp->stmt,
			pstate->touch);
		sql_freestatement(ssp->stmt);
		status=ssp->stmt->ca->sqlcode;
		ssp->stmt=NULL;
		if (status!=RC_NROWS)
		    if (pstate->error_cont)
			status=0;
		    else
			FAILCHECK

		/* fallthrough */
	      case S_DISIMM:
	      case S_DISCOMP:
		YYACCEPT;
		break;
	      case S_COMPOUND:
		if (!c->text_start)
		    c->text_start=ssp->sqlstart;
		c->text_end=ssp->sqlend;
	    }
	  ;}
    break;

  case 15:
#line 572 "csqpy.y"
    {
			    if (pstate->quit)
				pstate->ca.sqlcode=status=RC_QUIT;
			    else
				FAILSYN;
			;}
    break;

  case 16:
#line 578 "csqpy.y"
    {
			    if (!pstate->control.count)
				FAILSYN;
			    if (((controlstack_t *)
				fgw_stackpeek(&pstate->control))->stmt_type!=
				(yyvsp[(2) - (2)].stack).type)
				FAILSYN;
			;}
    break;

  case 17:
#line 585 "csqpy.y"
    {
			    controlstack_t *c;

			    if ((c=((controlstack_t *)
				fgw_stackpeek(&pstate->control)))->state)
			    {
				sql_run(c->text_start, ssp->stmt,
					pstate->touch);
				sql_freestatement(ssp->stmt);
				status=ssp->stmt->ca->sqlcode;
				ssp->stmt=NULL;
				if (status!=RC_NROWS)
				    if (pstate->error_cont)
					status=0;
				    else
					FAILCHECK
			    }
			    fgw_stackdrop(&pstate->control, 1);
			;}
    break;

  case 18:
#line 604 "csqpy.y"
    {
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    c.stmt_type=(yyvsp[(2) - (2)].stack).type;
			    if (pstate->control.count)
				switch (((controlstack_t *)
				    fgw_stackpeek(&pstate->control))->state)
				{
				  case S_ACTIVE:
				    c.state=S_INPROC;
				    break;
				  case S_INPROC:
				  case S_DISPROC:
				    FAILSYN;
				    break;
				  default:
				    c.state=S_DISPROC;
				}
			    else
				c.state=S_INPROC;
			    c.text_start=(yyvsp[(1) - (2)].tstart);
			    fgw_stackpush(&pstate->control, &c);
			    YYACCEPT;
			;}
    break;

  case 19:
#line 629 "csqpy.y"
    {
	    int s;

	    s=pstate->control.count? ((controlstack_t *)
		fgw_stackpeek(&pstate->control))->state: S_ACTIVE;
	    switch (s)
	    {
	      case S_INPROC:
	      case S_DISPROC:
		YYACCEPT;
	    }
	  ;}
    break;

  case 21:
#line 642 "csqpy.y"
    { (yyval.stack).type=FUNCTION; ;}
    break;

  case 22:
#line 643 "csqpy.y"
    { (yyval.stack).type=PROCEDURE; ;}
    break;

  case 23:
#line 648 "csqpy.y"
    {
/*
** if we don't have to do anything, we don't parse, just accept
*/
	    if (pstate->control.count &&
		((controlstack_t *) fgw_stackpeek(&pstate->control))->state<
							S_ACTIVE)
	    {
		controlstack_t c;

		byfill(&c, sizeof(c), 0);
		c.stmt_type=yychar;
		c.state=S_DISABLED;
		fgw_stackpush(&pstate->control, &c);
		YYACCEPT;
	    }
	  ;}
    break;

  case 25:
#line 665 "csqpy.y"
    {
			    controlstack_t *c;
			    exprstack_t *e, *v;
			    hst_t iv, pv, rv;
			    int pid;

			    if (!pstate->control.count)
				FAILSYN
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    if ((yyvsp[(1) - (2)].stack).type!=DONE && (yyvsp[(1) - (2)].stack).type!=c->stmt_type)
				FAILSYN
			    switch(c->stmt_type)
			    {
			      case FOR:
				if (c->state!=S_DISABLED &&
				    c->element<c->forcount)
				{
				    status=sqt_execute(&c->destvar, NULL);
				    FAILCHECK;
				    v=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				    c->element++;
				    e=(exprstack_t *)
					fgw_stackpeek(&pstate->exprlist)-
					    c->forcount+c->element;
				    xpr_setvar(pstate->vars, e, v->val.identifier);
				    c->state=S_ACTIVE;
				    pstate->phase1=c->phase1;
				}
				else
				{
				    if (c->forcount)
				    {
					e=(exprstack_t *)
					    fgw_stackpeek(&pstate->exprlist)-
						c->element;
					while (c->element--)
					    fgw_freetssstack(++e);
					fgw_stackdrop(&pstate->exprlist,
							c->forcount);
				    }
				    fgw_stackdrop(&pstate->control, 1);
				}
				break;
			      case FOREACH:
				if (c->state!=S_DISABLED)
				{
				    if (c->stmt->fmt_type!=FMT_NULL &&
					pstate->curr_fd!=c->curr_fd)
				    {
					closeoutput_sql();
					sql_openfile(pstate->txtvar, c->curr_fd);
					pstate->curr_fd=c->curr_fd;
				    }
				    c->state=S_ACTIVE;
				    sql_dorows(c->stmt, pstate->txtvar, 0);
				    if (status==SQLNOTFOUND)
				    {
					if (c->stmt->fmt_type!=FMT_NULL)
					    pstate->style=c->style;
					status=0;
					c->state=S_DISABLED;
				    }
				    else if (!risnull(CINTTYPE, (char *) &status))
					if (pstate->error_cont)
					    status=0;
					else
					    FAILCHECK
				}
				if (c->state==S_DISABLED)
				{
				    if (c->stmt)
					if (c->stmt->st_entry.signature &
					      SS_INTERNAL)
					    sql_closestatement(c->stmt);
					else
					    sql_freestatement(c->stmt);
				    if (c->curr_fd &&
					c->curr_fd!=(fgw_fdesc *) -1)
				    c->curr_fd->fd_refcount--;
				    fgw_stackdrop(&pstate->control, 1);
				}
				else
				    pstate->phase1=c->phase1;
				break;
			      case WHILE:
				if (c->state!=S_DISABLED)
				{
				    c->nextphase1=pstate->phase1;
				    pstate->phase1=c->phase1;
				    c->state=S_WHILE;
				}
				else
				    fgw_stackdrop(&pstate->control, 1);
				break;
			      case CLONE:
				if (c->flags & CS_ISCHILD)
			        {
				    pstate->ca.sqlcode=status=RC_EXIT;
				    fgw_stackdrop(&pstate->control, 1);
				}
				else if (c->state!=S_DISABLED &&
					 c->element<c->forcount)
				{
				    int pid;

				    status=sqt_execute(&c->destvar, NULL);
				    FAILCHECK;
				    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				    iv=e->val.identifier;
				    c->element++;
				    fgw_hstidxadd(pstate->vars, iv, CINTTYPE,
					  0, (char *) &c->element);
				    status=sqt_execute(&c->clone, NULL);
				    FAILCHECK;
				    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				    pv=e->val.identifier;
				    pid=dofork_sqp(&pstate->exprlist);
				    fgw_hstidxadd(pstate->vars, pv, CINTTYPE,
					  0, (char *) &pid);
				    pstate->phase1=c->phase1;
			    	    c->flags|=pid? 0: CS_ISCHILD;
				    c->state=pid? S_DISPAR: S_ACTIVE;
				}
				else
				    fgw_stackdrop(&pstate->control, 1);
				break;
			      case WAIT:
				if (c->state!=S_DISABLED &&
				    c->element<c->forcount)
				{
				    status=sqt_execute(&c->destvar, NULL);
				    FAILCHECK;
				    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				    rv=e->val.identifier;
				    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				    pv=e->val.identifier;
				    c->element++;
				    e=(exprstack_t *)
					fgw_stackpeek(&pstate->exprlist)-
					    c->forcount+c->element;
				    xpr_setvar(pstate->vars, e, pv);
				    pid=xpr_toint(e, NULL);
				    childstatus=0;
				    pid=dowaitpid_sqp(pid);
				    fgw_hstidxadd(pstate->vars, rv, CINTTYPE,
					  0, (char *) &childstatus);
				    c->state=S_ACTIVE;
				    pstate->phase1=c->phase1;
				}
				else
				{
				    if (c->forcount)
				    {
					e=(exprstack_t *)
					    fgw_stackpeek(&pstate->exprlist)-
						c->element;
					while (c->element--)
					    fgw_freetssstack(++e);
					fgw_stackdrop(&pstate->exprlist,
							c->forcount);
				    }
				    fgw_stackdrop(&pstate->control, 1);
				}
				break;
			      default:
				FAILSYN;
			    }
			;}
    break;

  case 26:
#line 833 "csqpy.y"
    {
			    controlstack_t *c;

			    if (!pstate->control.count)
				FAILSYN;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    if (c->stmt_type!=IF)
				FAILSYN;
			    if (c->state!=S_IF)
			    {
				c->state=S_DISABLED;
				YYACCEPT;
			    }
			;}
    break;

  case 27:
#line 846 "csqpy.y"
    {
			    controlstack_t *c;
			    exprstack_t *s;
			    int r, n;
 
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    r=xpr_toboolean(s, &n);
			    fgw_freetssstack(s);
			    if (n || !r)
				c->state=S_IF;
			    else
				c->state=S_ACTIVE;
			;}
    break;

  case 28:
#line 860 "csqpy.y"
    {
			    controlstack_t *c;

			    if (!pstate->control.count)
				FAILSYN;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    if (c->stmt_type!=IF)
				FAILSYN;
			    if (c->state==S_IF)
				c->state=S_ACTIVE;
			    else
				c->state=S_DISABLED;
			;}
    break;

  case 29:
#line 873 "csqpy.y"
    {
			    controlstack_t *c;

			    if (!pstate->control.count)
				FAILSYN;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    if (c->stmt_type!=IF)
				FAILSYN;
			    fgw_stackdrop(&pstate->control, 1);
			;}
    break;

  case 30:
#line 883 "csqpy.y"
    {
			    controlstack_t *c;

			    if (!pstate->control.count)
				FAILSYN;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    if (c->stmt_type!=CLONE)
				FAILSYN
			    else if (c->flags & CS_ISCHILD)
			    {
				if (c->state==CS_ISCHILD)
				    FAILSYN
				c->state=S_DISCLD;
			    }
			    else if (c->state==S_DISPAR)
				c->state=S_ACTIVE;
			    else if (c->state==S_ACTIVE)
				FAILSYN
			;}
    break;

  case 31:
#line 902 "csqpy.y"
    { 
	    if (pstate->control.count &&
		((controlstack_t *) fgw_stackpeek(&pstate->control))->state!=
		  S_ACTIVE)
		YYACCEPT;
	  ;}
    break;

  case 33:
#line 910 "csqpy.y"
    { (yyval.stack).type=DONE ;}
    break;

  case 34:
#line 911 "csqpy.y"
    { (yyval.stack).type=FOR ;}
    break;

  case 35:
#line 912 "csqpy.y"
    { (yyval.stack).type=FOREACH ;}
    break;

  case 36:
#line 913 "csqpy.y"
    { (yyval.stack).type=WHILE ;}
    break;

  case 37:
#line 914 "csqpy.y"
    { (yyval.stack).type=CLONE ;}
    break;

  case 38:
#line 915 "csqpy.y"
    { (yyval.stack).type=WAIT ;}
    break;

  case 43:
#line 926 "csqpy.y"
    {
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    sqt_swappcode(&pstate->pcode, &c.destvar);
			    c.stmt_type=FOR;
			    fgw_stackpush(&pstate->control, &c);
			    pstate->parseroptions|=SAFECOPYHACK;
			;}
    break;

  case 44:
#line 934 "csqpy.y"
    {
			    controlstack_t *c;
			    exprstack_t *e, *v;

			    pstate->parseroptions&=~SAFECOPYHACK;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    status=sqt_execute(&c->destvar, NULL);
			    FAILCHECK;
			    v=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    e=xpr_arglist(&pstate->exprlist, &c->forcount);
			    c->element=1;
			    c->state=S_ACTIVE;
			    c->phase1=pstate->phase1;
			    xpr_setvar(pstate->vars, e, v->val.identifier);
			;}
    break;

  case 45:
#line 949 "csqpy.y"
    {
			    int r=0;
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    c.stmt_type=FOREACH;
			    c.state=S_ACTIVE;
			    c.phase1=pstate->phase1;
			    if (ssp->stmt->fmt_type!=FMT_NULL)
			    {
				c.style=pstate->style;
				pstate->style=pstate->newstyle;
				c.curr_fd=pstate->curr_fd;
				if (pstate->curr_fd &&
				    pstate->curr_fd!=(fgw_fdesc *) -1)
				    pstate->curr_fd->fd_refcount++;
			    }
			    if ((yyvsp[(2) - (6)].var))
			    {
				sql_setcursor(ssp->stmt, (yyvsp[(2) - (6)].var));
				FAILCHECK
				fgw_tssfree(&pstate->lexhead, (yyvsp[(2) - (6)].var));
			    }
			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    if (ssp->stmt->curstate==ST_UNINITIALIZED)
			    {
			        sql_prepare(ssp->stmt, ssp->sqlstart);
				r=ssp->stmt->ca->sqlcode;
			    }
			    if (!r)
			    {
				if (ssp->stmt->curstate!=ST_DECLARED)
				    status=RC_NDECL;
				else
				{
				    ssp->stmt->refcnt++;
				    sql_dorows(ssp->stmt, pstate->txtvar, 0);
				}
				if (status==SQLNOTFOUND)
				{
				    status=0;
				    c.state=S_DISABLED;
				}
			    }
			    if (!status)
				status=r;
			    if (status!=RC_NROWS)
				if (pstate->error_cont)
				    status=0;
				else
				    FAILCHECK
			    c.stmt=ssp->stmt;
			    fgw_stackpush(&pstate->control, &c);
/* avoid yyerror freeing a statement already in the control stack */
			    ssp->stmt=NULL;
			;}
    break;

  case 46:
#line 1006 "csqpy.y"
    {
			    controlstack_t c, *oc;
			    exprstack_t *s;
			    int r, n;

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    r=xpr_toboolean(s, &n);
			    fgw_freetssstack(s);
			    if (pstate->control.count)
			    {
			        oc=(controlstack_t *)
					fgw_stackpeek(&pstate->control);
				if (oc->state==S_WHILE)
				{
				    if (n || !r)
					if (pstate->states & PS_INSIDEEXPANSION)
					    oc->state=S_DISABLED;
					else
					{
					    pstate->phase1=oc->nextphase1;
					    fgw_stackdrop(&pstate->control, 1);
					}
				    else
					oc->state=S_ACTIVE;
				    goto done_while;
				}
			    }
			    byfill(&c, sizeof(c), 0);
			    c.stmt_type=WHILE;
			    if (n || !r)
				c.state=S_DISABLED;
			    else
				c.state=S_ACTIVE;
			    c.phase1=pstate->prevphase1;
			    fgw_stackpush(&pstate->control, &c);
done_while:		    ;			/* keeps gcc happy */
			;}
    break;

  case 47:
#line 1043 "csqpy.y"
    {
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    sqt_swappcode(&pstate->pcode, &c.destvar);
			    c.stmt_type=CLONE;
			    fgw_stackpush(&pstate->control, &c);
			;}
    break;

  case 48:
#line 1050 "csqpy.y"
    {
			    controlstack_t *c;

			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    sqt_swappcode(&pstate->pcode, &c->destvar);

			;}
    break;

  case 49:
#line 1056 "csqpy.y"
    {
			    controlstack_t *c;
			    exprstack_t *e;
			    hst_t iv, pv;
			    int pid;

			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    sqt_swappcode(&pstate->pcode, &c->clone);
			    status=sqt_execute(&c->destvar, NULL);
			    FAILCHECK;
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    iv=e->val.identifier;
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    c->forcount=xpr_toint(e, &nullind);
			    if (c->forcount<1 || c->forcount>128 || nullind)
				FAIL(RC_ERANG)
			    c->element=1;
			    c->phase1=pstate->phase1;
			    fgw_hstidxadd(pstate->vars, iv, CINTTYPE, 0,
					  (char *) &c->element);
			    status=sqt_execute(&c->clone, NULL);
			    FAILCHECK;
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    pv=e->val.identifier;
			    pid=dofork_sqp(&pstate->exprlist);
			    fgw_hstidxadd(pstate->vars, pv, CINTTYPE, 0,
					  (char *) &pid);
			    c->flags|=pid? 0: CS_ISCHILD;
			    c->state=pid? S_DISPAR: S_ACTIVE;
			;}
    break;

  case 50:
#line 1086 "csqpy.y"
    {
			    pstate->parseroptions|=SAFECOPYHACK;
			;}
    break;

  case 51:
#line 1088 "csqpy.y"
    {
			    controlstack_t c;

			    byfill(&c, sizeof(c), 0);
			    sqt_swappcode(&pstate->pcode, &c.destvar);
			    c.stmt_type=WAIT;
			    fgw_stackpush(&pstate->control, &c);
			    pstate->parseroptions&=~SAFECOPYHACK;
			;}
    break;

  case 52:
#line 1096 "csqpy.y"
    {
			    controlstack_t *c;
			    exprstack_t *e;
			    hst_t pv, rv;
			    int pid;

			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    sqt_swappcode(&pstate->pcode, &c->destvar);
			    status=sqt_execute(&c->destvar, NULL);
			    FAILCHECK;
			    c->element=1;
			    c->state=S_ACTIVE;
			    c->phase1=pstate->phase1;
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    rv=e->val.identifier;
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    pv=e->val.identifier;
			    e=xpr_arglist(&pstate->exprlist, &c->forcount);
			    xpr_setvar(pstate->vars, e, pv);
			    pid=xpr_toint(e, NULL);
			    childstatus=0;
			    pid=dowaitpid_sqp(pid);
			    fgw_hstidxadd(pstate->vars, rv, CINTTYPE,
				  0, (char *) &childstatus);
			;}
    break;

  case 53:
#line 1121 "csqpy.y"
    {
			    controlstack_t c;
			    exprstack_t *s;
			    int r, n;

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    r=xpr_toboolean(s, &n);
			    fgw_freetssstack(s);
			    byfill(&c, sizeof(c), 0);
			    c.stmt_type=IF;
			    if (n || !r)
				c.state=S_IF;
			    else
				c.state=S_ACTIVE;
			    fgw_stackpush(&pstate->control, &c);
			;}
    break;

  case 57:
#line 1144 "csqpy.y"
    { (yyval.var)=(yyvsp[(2) - (2)].var); ;}
    break;

  case 58:
#line 1145 "csqpy.y"
    {
			    ssp->sqlstart=(yyvsp[(1) - (5)].tstart);
			    (yyval.var)=NULL;
			;}
    break;

  case 59:
#line 1149 "csqpy.y"
    {
			    ssp->sqlstart=(yyvsp[(1) - (4)].tstart);
			    (yyval.var)=NULL;
			;}
    break;

  case 60:
#line 1153 "csqpy.y"
    {
			    int s;
			    exprstack_t *e;

			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    s=xpr_toint(e, NULL);
			    if (!(ssp->stmt=fgw_findstmt(s,
					pstate->signature | SS_INTERNAL)))
				FAIL(RC_INSID)
			    (yyval.var)=NULL;
			;}
    break;

  case 61:
#line 1165 "csqpy.y"
    {
			    ssp->sqlstart=(yyvsp[(2) - (4)].tstart);
			    (yyval.var)=(yyvsp[(1) - (4)].var);
			;}
    break;

  case 62:
#line 1169 "csqpy.y"
    { (yyval.var)=NULL; ;}
    break;

  case 63:
#line 1171 "csqpy.y"
    { (yyval.var)=(yyvsp[(1) - (4)].var); ;}
    break;

  case 64:
#line 1172 "csqpy.y"
    { (yyval.var)=NULL; ;}
    break;

  case 65:
#line 1174 "csqpy.y"
    { ssp->stmt->options|=SO_WITHHOLD; ;}
    break;

  case 67:
#line 1181 "csqpy.y"
    {
			    controlstack_t *c;
			    int i;

			    i=pstate->control.count;
			    c=(controlstack_t *) fgw_stackpeek(&pstate->control);
			    while (i && c->stmt_type==IF)
			    {
				i--;
				c->state=S_DISABLED;
				c--;
			    }
			    if (!i)
				FAILSYN;
			    if ((yyvsp[(1) - (1)].stack).type==BREAK)
				c->state=S_DISABLED;
			    else
				c->state=S_CONTINUE;
			;}
    break;

  case 68:
#line 1200 "csqpy.y"
    {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_assign2;
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			;}
    break;

  case 69:
#line 1209 "csqpy.y"
    {
			    exprstack_t *m;
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    fgw_move(i, &(yyvsp[(2) - (3)].instr), sizeof(instruction_t));
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			    m=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    if (m->val.identifier)
			    {
				fgw_hstidxdrop(pstate->vars, m->val.identifier,
						-1);
				FAILCHECK
			    }
			;}
    break;

  case 72:
#line 1228 "csqpy.y"
    {
/*
** if it is a pipe, see if we can write to it, or child has gone away
*/
			    if (!status && (yyvsp[(1) - (1)].fd) &&
				(yyvsp[(1) - (1)].fd)!=(fgw_fdesc *) -1 && (yyvsp[(1) - (1)].fd)->fd_pid)
			    {
/*
** give the child shell the time to exec the correct image
** FIXME - older SYSV might not know about usleep
*/
			        (void) usleep(100000);
			        fgw_fdwrite((yyvsp[(1) - (1)].fd), "", 0);
			        if (status)
				{
				    pstate->oserr.sqlcode=status;
				    childstatus=fgw_fdclose((yyvsp[(1) - (1)].fd));
				}
			    }
			    if (!status)
			    {
				closeoutput_sql();
				sql_openfile(pstate->txtvar, (yyvsp[(1) - (1)].fd));
				pstate->curr_fd=(yyvsp[(1) - (1)].fd);
				pstate->style=F_NONE;
/*
** we sign file descriptors (bar the default one) so that we don't interfere
** with anybody else and viceversa
*/
				if ((yyvsp[(1) - (1)].fd)!=pstate->def_fd &&
				    !(yyvsp[(1) - (1)].fd)->fd_entry.signature)
				    (yyvsp[(1) - (1)].fd)->fd_entry.signature=pstate->signature;
			    }
			    else
			    {
				pstate->oserr.sqlcode=status;
				status=0;
			    }
			;}
    break;

  case 74:
#line 1268 "csqpy.y"
    {
			    exprstack_t *s;
			    int r, n;

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    r=xpr_toint(s, &n);
			    fgw_freetssstack(s);
			    if (r>=MINWIDTH && r<=MAXWIDTH)
				pstate->width=r;
			;}
    break;

  case 75:
#line 1278 "csqpy.y"
    {
			    if (status!=RC_NROWS)
				if (pstate->error_cont)
				    status=0;
				else
				    FAILCHECK
			    sql_freestatement(ssp->stmt);
			    ssp->stmt=NULL;
			;}
    break;

  case 76:
#line 1287 "csqpy.y"
    {
			    exprstack_t *s;
			    char *c;

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    c=xpr_tostring(s, &pstate->errorlog, NULL);

			    /* no need to zero terminate */
			    if (c!=(char *) &pstate->errorlog)
				strncpy((char *) &pstate->errorlog, c,
					sizeof(pstate->errorlog));
			    fgw_freetssstack(s);
			;}
    break;

  case 80:
#line 1303 "csqpy.y"
    {
			    exprstack_t f, d;

			    d=*(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    f=*(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    fgw_2string(&f, &d);
/* FIXME: implemented only if using 4gl */
/* FIXME: using 4gl internals */
#if I4GLVER>730
			    ibm_efm_loadInFormMode(sholder1, sholder2,
				pstate->tokstart);
			    status=sqlca.sqlcode;
#elif defined(I4GLVER)
			    _ffload(sholder1, sholder2, pstate->tokstart);
			    status=sqlca.sqlcode;
#else
			    status=RC_NIMPL;
#endif
			    fgw_freetssstack(&f);
			    fgw_freetssstack(&d);
			    FAILCHECK
			    status=RC_NROWS;
			    YYACCEPT;
			;}
    break;

  case 81:
#line 1327 "csqpy.y"
    {
			    exprstack_t *f, *d;

			    d=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    f=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    fgw_2string(f, d);
/* FIXME: implemented only if using 4gl */
/* FIXME: using 4gl internals */
#if I4GLVER>730
			    ibm_efm_unloadInFormMode(sholder1, sholder2,
				pstate->tokstart, 0, (struct sqlvar_struct *)0);
			    status=sqlca.sqlcode;
#elif defined(I4GLVER)
			    _ffunload(sholder1, sholder2, pstate->tokstart,
				      0, (struct sqlvar_struct *)0);
			    status=sqlca.sqlcode;
#else
			    status=RC_NIMPL;
#endif
			    fgw_freetssstack(f);
			    fgw_freetssstack(d);
			    FAILCHECK
			    status=RC_NROWS;
			    YYACCEPT;
			;}
    break;

  case 82:
#line 1352 "csqpy.y"
    { pstate->ca.sqlcode=status=RC_EXIT; ;}
    break;

  case 84:
#line 1355 "csqpy.y"
    { (yyval.stack).type=BREAK; ;}
    break;

  case 85:
#line 1356 "csqpy.y"
    { (yyval.stack).type=CONTINUE; ;}
    break;

  case 86:
#line 1358 "csqpy.y"
    {
			    (yyval.fd)=(yyvsp[(3) - (4)].fd);
			;}
    break;

  case 87:
#line 1361 "csqpy.y"
    {
			    exprstack_t *s;
			    char cbuf[STRINGCONVSIZE];

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    (yyval.fd)=fgw_fileopen(xpr_tostring(s, &cbuf, NULL), "w");
			    status=errno;
			    fgw_freetssstack(s);
			;}
    break;

  case 88:
#line 1370 "csqpy.y"
    {
			    exprstack_t *s;
			    char cbuf[STRINGCONVSIZE];

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    (yyval.fd)=fgw_pipeopen(xpr_tostring(s, &cbuf, NULL), "w");
			    status=errno;
			    fgw_freetssstack(s);
			;}
    break;

  case 89:
#line 1379 "csqpy.y"
    {
			    exprstack_t *s;

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    (yyval.fd)=fgw_findfd(xpr_toint(s, NULL),
						pstate->signature | SS_INTERNAL);
			;}
    break;

  case 90:
#line 1387 "csqpy.y"
    {	/* avoid s/r conflict with PIPE TO */
			    ssp->stmt->ca=&pstate->oserr;
			;}
    break;

  case 91:
#line 1397 "csqpy.y"
    {
			    exprstack_t f;

			    byfill(&f, sizeof(f), 0);
			    fgw_stackpush(&pstate->exprlist, &f);
			;}
    break;

  case 92:
#line 1403 "csqpy.y"
    {
			    exprstack_t f;

			    byfill(&f, sizeof(f), 0);
			    f.type=-1;
			    fgw_stackpush(&pstate->exprlist, &f);
			;}
    break;

  case 93:
#line 1410 "csqpy.y"
    {
			    exprstack_t *e, f;

			    byfill(&f, sizeof(f), 0);
			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    f.type=xpr_toint(e, NULL);
			    fgw_stackpush(&pstate->exprlist, &f);
			;}
    break;

  case 94:
#line 1419 "csqpy.y"
    {
			    exprstack_t *e;

			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    switch (e->type)
			    {
			      case CSTRINGTYPE:

/* FIXME: this is most definitely a dirty hack */
				if (!(e->flags & NOTONTSS))
				{
				    fgw_tssdetach(&pstate->exphead,
						  e->val.string);
				    fgw_tssattach(&pstate->lexhead,
						  e->val.string);
				}
				e->flags=NOTONTSS;
				ssp->sqlstart=e->val.string;
				break;
			      default:
				ssp->sqlstart=fgw_tssmalloc(&pstate->lexhead,
							    STRINGCONVSIZE);
 				ssp->sqlstart=xpr_tostring(e, ssp->sqlstart,
							   NULL);
			    }
			    fgw_freetssstack(e);
			;}
    break;

  case 95:
#line 1447 "csqpy.y"
    { (yyval.fd)=pstate->def_fd; ;}
    break;

  case 96:
#line 1448 "csqpy.y"
    {
			    exprstack_t *s;
			    char cbuf[STRINGCONVSIZE];

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    (yyval.fd)=fgw_fileopen(xpr_tostring(s, &cbuf, NULL), "a");
			    status=errno;
			    fgw_freetssstack(s);
			;}
    break;

  case 97:
#line 1458 "csqpy.y"
    {
			    if (pstate->style!=F_NONE)
				FAIL(RC_NOFMT)
			    pstate->html=0;
			;}
    break;

  case 98:
#line 1463 "csqpy.y"
    { pstate->html=1; ;}
    break;

  case 99:
#line 1465 "csqpy.y"
    { pstate->error_cont=1; ;}
    break;

  case 100:
#line 1466 "csqpy.y"
    { pstate->error_cont=0; ;}
    break;

  case 101:
#line 1468 "csqpy.y"
    {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_emptylist;
			    i->constant.count=0;
			;}
    break;

  case 102:
#line 1476 "csqpy.y"
    {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_listcount;
			    i->constant.count=(yyvsp[(2) - (2)].stack).count;
			;}
    break;

  case 103:
#line 1485 "csqpy.y"
    {
			    (yyval.stack).count=(yyvsp[(1) - (3)].stack).count+1;
			;}
    break;

  case 104:
#line 1488 "csqpy.y"
    {
			    (yyval.stack).count=1;
			;}
    break;

  case 106:
#line 1493 "csqpy.y"
    {
			    exprstack_t s;

			    byfill(&s, sizeof(s), 0);
			    s.type=CSTRINGTYPE;
			    s.flags=NOTONTSS;
			    if (!(s.val.string=getenv("DBDELIMITER")))
				s.val.string="|";
			    fgw_stackpush(&pstate->exprlist, &s);
			;}
    break;

  case 108:
#line 1505 "csqpy.y"
    {
			    if (is_child)
			    {
				exprstack_t *e;
				int r, n;

				e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				r=xpr_toint(e, &n);
				fgw_freetssstack(e);
				if (n || r<0 || r>127)
				    FAIL(RC_ERANG)
				is_child+=r;
			    }
			    else
				FAILSYN;
			;}
    break;

  case 109:
#line 1522 "csqpy.y"
    {
			    sql_setwidth(ssp->stmt, pstate->width);
	  		;}
    break;

  case 110:
#line 1524 "csqpy.y"
    {
			    exprstack_t *s, *e;
			    int c, i;

			    s=xpr_arglist(&pstate->exprlist, &c);
			    sql_display(ssp->stmt, pstate->txtvar, s, c);
			    for (i=c, e=s; i; i--, e++)
			        fgw_freetssstack(e);
			    sql_freestatement(ssp->stmt);
			    fgw_stackdrop(&pstate->exprlist, c);
			    ssp->stmt=NULL;
			;}
    break;

  case 111:
#line 1537 "csqpy.y"
    {
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			;}
    break;

  case 112:
#line 1542 "csqpy.y"
    {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    fgw_move(i, &(yyvsp[(1) - (1)].instr), sizeof(instruction_t));
			;}
    break;

  case 113:
#line 1548 "csqpy.y"
    {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_assign;
			;}
    break;

  case 114:
#line 1555 "csqpy.y"
    {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    fgw_move(i, &(yyvsp[(1) - (1)].instr), sizeof(instruction_t));
			;}
    break;

  case 115:
#line 1561 "csqpy.y"
    {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_assign;
			    i->flags=(yyvsp[(3) - (5)].instr).flags;
			;}
    break;

  case 116:
#line 1570 "csqpy.y"
    {
		    if (!risnull(CINTTYPE, (char *) &status))
			if (pstate->error_cont)
			    status=0;
			else
			    FAILCHECK
		    YYACCEPT;
		;}
    break;

  case 117:
#line 1579 "csqpy.y"
    {
			    char *host, hostb[STRINGCONVSIZE];
			    char *as=NULL, asb[STRINGCONVSIZE];
			    char *src=NULL, srcb[STRINGCONVSIZE];
			    exprstack_t *s1, *s2=NULL, *s3=NULL,
					*s4=NULL, *s5=NULL;

			    if ((yyvsp[(6) - (6)].stack).type)
			    {
			        s5=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			        s4=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			        fgw_2string(s4, s5);
			    }
			    else
			    {
				sholder1=NULL;
				sholder2=NULL;
			    }
			    if ((yyvsp[(5) - (6)].stack).type)
			    {
			        s3=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				as=xpr_tostring(s3, &asb, NULL);
			    }
			    if ((yyvsp[(4) - (6)].stack).type)
			    {
			        s2=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
				src=xpr_tostring(s2, &srcb, NULL);
			    }
			    s1=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    host=xpr_tostring(s1, &hostb, NULL);
			    sql_connect(pstate, host, src, as,
					sholder1, sholder2, pstate->tokstart);
			    status=pstate->ca.sqlcode;
			    if (s4)
			    {
				fgw_freetssstack(s5);
				fgw_freetssstack(s4);
			    }
			    if (s3)
				fgw_freetssstack(s3);
			    if (s2)
				fgw_freetssstack(s2);
			    fgw_freetssstack(s1);
			;}
    break;

  case 118:
#line 1623 "csqpy.y"
    {
			    char *h=NULL, hb[STRINGCONVSIZE], *s=NULL;
			    exprstack_t *e=NULL;

			    if ((yyvsp[(3) - (4)].stack).type!=DEFAULT)
			        e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    if ((yyvsp[(3) - (4)].stack).type==SOURCE)
			        s=xpr_tostring(e, &hb, NULL);
			    else if (!(yyvsp[(3) - (4)].stack).type)
			        h=xpr_tostring(e, &hb, NULL);
			    sql_setconnection(pstate, h, s);
			    status=pstate->ca.sqlcode;
			    if (e)
				fgw_freetssstack(e);
			;}
    break;

  case 119:
#line 1638 "csqpy.y"
    {
			    char *h=NULL, hb[STRINGCONVSIZE], *s=NULL;
			    exprstack_t *e=NULL;

			    if ((yyvsp[(2) - (3)].stack).type!=DEFAULT)
			        e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    if ((yyvsp[(2) - (3)].stack).type==SOURCE)
			        s=xpr_tostring(e, &hb, NULL);
			    else if (!(yyvsp[(2) - (3)].stack).type)
			        h=xpr_tostring(e, &hb, NULL);
			    sql_disconnect(pstate, h, s);
			    status=pstate->ca.sqlcode;
			    if (e)
				fgw_freetssstack(e);
			;}
    break;

  case 120:
#line 1654 "csqpy.y"
    { (yyval.stack).type=0; ;}
    break;

  case 121:
#line 1655 "csqpy.y"
    { (yyval.stack).type=AS; ;}
    break;

  case 122:
#line 1657 "csqpy.y"
    { (yyval.stack).type=0; ;}
    break;

  case 123:
#line 1658 "csqpy.y"
    { (yyval.stack).type=USER; ;}
    break;

  case 124:
#line 1660 "csqpy.y"
    {
			    if (!(yyvsp[(2) - (2)].stack).type)
				(yyval.stack).type=DEFAULT;
			    else
				(yyval.stack)=(yyvsp[(2) - (2)].stack);
			;}
    break;

  case 125:
#line 1666 "csqpy.y"
    { (yyval.stack).type=0; ;}
    break;

  case 126:
#line 1668 "csqpy.y"
    { (yyval.stack).type=0; ;}
    break;

  case 127:
#line 1669 "csqpy.y"
    {
			    exprstack_t e;

			    byfill(&e, sizeof(e), 0);
			    fgw_tssdetach(&pstate->lexhead, (yyvsp[(2) - (2)].var));
			    fgw_tssattach(&pstate->exphead, (yyvsp[(2) - (2)].var));
			    e.type=CSTRINGTYPE;
			    e.val.string=(yyvsp[(2) - (2)].var);
			    fgw_stackpush(&pstate->exprlist, &e);
			    (yyval.stack).type=SOURCE;
			;}
    break;

  case 128:
#line 1684 "csqpy.y"
    {
			    if (status!=RC_NROWS)
				if (pstate->error_cont)
				    status=0;
				else
				    FAILCHECK
			    sql_freestatement(ssp->stmt);
			    ssp->stmt=NULL;
			;}
    break;

  case 129:
#line 1693 "csqpy.y"
    {
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			 ;}
    break;

  case 130:
#line 1697 "csqpy.y"
    {
			    exprstack_t *v;

			    v=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    if (!ssp->stmt->fmt_type)
				ssp->stmt->options|=(SO_CLRFMT|SO_NOFMT);
			    if (!ssp->stmt->usingvars.pcodehead)
				ssp->stmt->options|=SO_CLRVAR;
			    if (!ssp->stmt->intovars.pcodehead)
				ssp->stmt->options|=SO_CLRDST;
			    if (!ssp->stmt->aggregates.pcodehead)
				ssp->stmt->options|=SO_CLRAGG;
			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    sql_prepare(ssp->stmt, ssp->sqlstart);
			    if (!(status=ssp->stmt->ca->sqlcode))
			    {
				if (ssp->stmt->curstate==ST_EXECUTABLE &&
				    (!(ssp->stmt->options & SO_CLRFMT) ||
				     !(ssp->stmt->options & SO_CLRAGG) ||
				     !(ssp->stmt->options & SO_CLRDST)))
				{
				    sql_freestatement(ssp->stmt);
				    FAIL(RC_NDECL)
				}
				else
				{
				    ssp->stmt->st_entry.signature=
					pstate->signature | SS_INTERNAL;
				    fgw_hstidxadd(pstate->vars,
					v->val.identifier, CINTTYPE, 0,
					(char *) &ssp->stmt->st_entry.int_id);
				    ssp->stmt=NULL;
/*
** provide some feedback that the prepare was successfull
*/
				    status=RC_NROWS;
				}
			    }
			    else
			    {
				sql_freestatement(ssp->stmt);
				if (pstate->error_cont)
				    status=0;
				else
				    FAILSYN
			     }
			;}
    break;

  case 131:
#line 1746 "csqpy.y"
    {
			    int s;
			    exprstack_t *e;

			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    s=xpr_toint(e, NULL);
			    if (!(ssp->stmt=fgw_findstmt(s,
					pstate->signature | SS_INTERNAL)))
				FAIL(RC_INSID)
			;}
    break;

  case 132:
#line 1755 "csqpy.y"
    {
			    if (status!=RC_NROWS)
				if (pstate->error_cont && status!=RC_NDECL)
				    status=0;
				else
				    FAILCHECK
			    sql_closestatement(ssp->stmt);
			;}
    break;

  case 133:
#line 1763 "csqpy.y"
    {
			    fgw_stmttype *st;
			    int s;
			    exprstack_t *e;

			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    s=xpr_toint(e, NULL);
			    if (!(st=fgw_findstmt(s,
					pstate->signature | SS_INTERNAL)))
				FAIL(RC_INSID)
			    if (st->refcnt)
				FAIL(RC_USSTM)
			    sql_freestatement(st);
			;}
    break;

  case 134:
#line 1779 "csqpy.y"
    { ssp->sqlstart=(yyvsp[(1) - (1)].tstart); ;}
    break;

  case 135:
#line 1780 "csqpy.y"
    { ssp->sqlstart=(yyvsp[(1) - (2)].tstart); ;}
    break;

  case 136:
#line 1781 "csqpy.y"
    { ssp->sqlstart=(yyvsp[(1) - (1)].tstart); ;}
    break;

  case 137:
#line 1782 "csqpy.y"
    {;}
    break;

  case 138:
#line 1783 "csqpy.y"
    { ssp->sqlstart=(yyvsp[(1) - (1)].tstart); ;}
    break;

  case 140:
#line 1786 "csqpy.y"
    {
			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    sql_run(ssp->sqlstart, ssp->stmt, pstate->touch);
			    status=ssp->stmt->ca->sqlcode;
			;}
    break;

  case 141:
#line 1794 "csqpy.y"
    {;}
    break;

  case 142:
#line 1795 "csqpy.y"
    {;}
    break;

  case 143:
#line 1796 "csqpy.y"
    {;}
    break;

  case 145:
#line 1802 "csqpy.y"
    {
			    int r=0;

			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    if (ssp->stmt->curstate==ST_UNINITIALIZED)
			    {
			        sql_prepare(ssp->stmt, ssp->sqlstart);
				r=ssp->stmt->ca->sqlcode;
			    }
			    if (ssp->stmt->curstate==ST_EXECUTABLE)
			    {
				if (!ssp->stmt->intovars.pcodehead &&
				    !ssp->stmt->fmt_type)
				{
				    sql_run("", ssp->stmt, pstate->touch);
				    status=ssp->stmt->ca->sqlcode;
				}
				else
				    status=RC_NDECL;
			    }
			    else if (!r)
			    {
				sql_dorows(ssp->stmt, pstate->txtvar, 1);
				status=ssp->stmt->ca->sqlcode;
			    }
			    if (!status)
				status=r;
			    else if (status==SQLNOTFOUND)
				status=0;
			;}
    break;

  case 146:
#line 1833 "csqpy.y"
    {
			    int r=0;

			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    if (stmtstack[0].stmt->curstate==ST_UNINITIALIZED)
			    {
				sql_prepare(stmtstack[0].stmt,
					stmtstack[0].sqlstart);
				r=stmtstack[0].stmt->ca->sqlcode;
			    }
			    if (!r)
			    {
				if (stmtstack[0].stmt->curstate!=ST_DECLARED)
				    FAIL(RC_NISTR)
				if (stmtstack[1].stmt->curstate==ST_UNINITIALIZED)
				{
				     sql_prepare(stmtstack[1].stmt,
						stmtstack[1].sqlstart);
				     r=stmtstack[1].stmt->ca->sqlcode;
				}
				if (!r)
				{
/*
** only an insert with values clause or execute procedure, both with
** placeholders will do!
*/
				    if (!pstate->phcount ||
					(pstate->parseroptions & VALUESHACK) ||
					stmtstack[1].stmt->curstate!=ST_EXECUTABLE)
					FAIL(RC_NOSTR)
				    if (stmtstack[1].stmt->usingvars.pcodehead)
					FAIL(RC_SPPHD)
				    if (sqsl_asktouch(pstate->touch))
					sql_move(stmtstack[0].stmt,
						 stmtstack[1].stmt);
				    r=pstate->ca.sqlcode;
				    if (ssp->stmt->st_entry.signature &
					  SS_INTERNAL)
					sql_closestatement(ssp->stmt);
				    else
					sql_freestatement(ssp->stmt);
				}
			    }
			    (ssp--)->stmt=NULL;
			    status=r;
			;}
    break;

  case 147:
#line 1881 "csqpy.y"
    {
		 	    if ((yyvsp[(1) - (1)].tstart)<ssp->sqlend)
				ssp->sqlend=(yyvsp[(1) - (1)].tstart)-1;
			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    ssp++;
			    pstate->phcount=0;
			    if (!(ssp->stmt=sql_newstatement(pstate)))
				FAIL(RC_NOMEM)
			    ssp->sqlstart=(yyvsp[(1) - (1)].tstart);
			    ssp->stmt->options|=SO_INSCURS;
			;}
    break;

  case 149:
#line 1893 "csqpy.y"
    {
			    int s;
			    exprstack_t *e;

			    e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    s=xpr_toint(e, NULL);
		 	    if ((yyvsp[(1) - (2)].tstart)<ssp->sqlend)
				ssp->sqlend=(yyvsp[(1) - (2)].tstart)-1;
			    ssp->sqlsv=*ssp->sqlend;
			    *ssp->sqlend='\0';
			    ssp++;
			    if (!(ssp->stmt=fgw_findstmt(s,
					pstate->signature | SS_INTERNAL)))
				FAIL(RC_INSID)
			;}
    break;

  case 150:
#line 1909 "csqpy.y"
    { (yyval.tstart)=(yyvsp[(1) - (1)].tstart); ;}
    break;

  case 151:
#line 1910 "csqpy.y"
    { (yyval.tstart)=(yyvsp[(1) - (2)].tstart); ;}
    break;

  case 152:
#line 1911 "csqpy.y"
    { (yyval.tstart)=(yyvsp[(1) - (1)].tstart); ;}
    break;

  case 153:
#line 1913 "csqpy.y"
    {;}
    break;

  case 154:
#line 1914 "csqpy.y"
    {;}
    break;

  case 155:
#line 1915 "csqpy.y"
    {;}
    break;

  case 156:
#line 1917 "csqpy.y"
    { ssp->sqlstart=(yyvsp[(1) - (1)].tstart); ;}
    break;

  case 157:
#line 1918 "csqpy.y"
    { ssp->sqlstart=(yyvsp[(1) - (1)].tstart); ;}
    break;

  case 158:
#line 1919 "csqpy.y"
    { ssp->sqlstart=(yyvsp[(1) - (1)].tstart); ;}
    break;

  case 159:
#line 1921 "csqpy.y"
    {
			    if (!(ssp->stmt=sql_newstatement(pstate)))
				FAIL(RC_NOMEM)
			;}
    break;

  case 161:
#line 1927 "csqpy.y"
    {
			    if (ssp->stmt->intovars.curbuf)
				FAIL(RC_SPDST)
			    sqt_swappcode(&pstate->pcode, &ssp->stmt->intovars);
			    pstate->parseroptions|=RESVARHACK;
	  ;}
    break;

  case 162:
#line 1932 "csqpy.y"
    {
                            instruction_t *i;

			    pstate->parseroptions&=~RESVARHACK;
			    sqt_swappcode(&pstate->pcode, &ssp->stmt->intovars);
			    if ((yyvsp[(1) - (3)].tstart)<ssp->sqlend)
				ssp->sqlend=(yyvsp[(1) - (3)].tstart);
                            i=sqt_newinstr(pstate);
                            FAILCHECK
                            i->func=sqt_listcount;
                            i->constant.count=(yyvsp[(3) - (3)].stack).count;
			;}
    break;

  case 163:
#line 1945 "csqpy.y"
    {
			    sql_setstmtcon(ssp->stmt, sql_getconnection(),
					   NULL, pstate);
			    status=ssp->stmt->ca->sqlcode;
			    FAILCHECK
			;}
    break;

  case 164:
#line 1951 "csqpy.y"
    {
			    char *h=NULL, hb[STRINGCONVSIZE], *s=NULL;
			    exprstack_t *e=NULL;

			    if ((yyvsp[(1) - (2)].tstart)<ssp->sqlend)
				ssp->sqlend=(yyvsp[(1) - (2)].tstart);
			    if ((yyvsp[(2) - (2)].stack).type!=DEFAULT)
			        e=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    if ((yyvsp[(2) - (2)].stack).type==SOURCE)
			        s=xpr_tostring(e, &hb, NULL);
			    else if (!(yyvsp[(2) - (2)].stack).type)
			        h=xpr_tostring(e, &hb, NULL);
			    sql_setstmtcon(ssp->stmt, h, s, pstate);
			    status=ssp->stmt->ca->sqlcode;
			    FAILCHECK
			    if (e)
				fgw_freetssstack(e);
			;}
    break;

  case 166:
#line 1971 "csqpy.y"
    {
			    if (ssp->stmt->usingvars.pcodehead)
				FAIL(RC_SPPHD)
			    sqt_swappcode(&pstate->pcode,
					  &ssp->stmt->usingvars);
	  ;}
    break;

  case 167:
#line 1976 "csqpy.y"
    {
			    instruction_t *i;

			    sqt_swappcode(&pstate->pcode,
					  &ssp->stmt->usingvars);
			    if ((yyvsp[(1) - (3)].tstart)<ssp->sqlend)
				ssp->sqlend=(yyvsp[(1) - (3)].tstart);
			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_listcount;
			    i->constant.count=(yyvsp[(3) - (3)].stack).count;
			    i->constant.flags=(yyvsp[(3) - (3)].stack).flags;
			;}
    break;

  case 169:
#line 1991 "csqpy.y"
    {
			    if (ssp->stmt->aggregates.pcodehead)
				FAIL(RC_SPPHD)
			    sqt_swappcode(&pstate->pcode,
					  &ssp->stmt->aggregates);
			    pstate->parseroptions|=AGGREGATEHACK;
	  ;}
    break;

  case 170:
#line 1997 "csqpy.y"
    {
			    pstate->parseroptions&=~AGGREGATEHACK;
			    sqt_swappcode(&pstate->pcode,
					  &ssp->stmt->aggregates);
			    if ((yyvsp[(1) - (3)].tstart)<ssp->sqlend)
				ssp->sqlend=(yyvsp[(1) - (3)].tstart);
			;}
    break;

  case 176:
#line 2012 "csqpy.y"
    {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_aggrbreak;
			;}
    break;

  case 177:
#line 2019 "csqpy.y"
    {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_aggrcont;
			;}
    break;

  case 178:
#line 2026 "csqpy.y"
    {
			    instruction_t *i;
		   	    parsestack_t p;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_whenbool;
			    p.type=AGGREGATE;
			    p.instr=i;
			    fgw_stackpush(&pstate->parsestack, &p);
			;}
    break;

  case 179:
#line 2036 "csqpy.y"
    {
			    instruction_t *e;
			    parsestack_t *p;

			    p=(parsestack_t *) fgw_stackpop(&pstate->parsestack);
			    p->instr->skip_to=sqt_setjump(pstate);
			;}
    break;

  case 181:
#line 2046 "csqpy.y"
    {
			    char *pre_table="", *post_table="";

			    if (!ssp->stmt->fmt_type)
			    {
				if (ssp->stmt->curstate!=ST_EXECUTABLE ||
				    !(ssp->stmt->options & SO_NOFMT))
/*
** turn off output if INTO clause and no explicit FORMAT clause
*/
				    ssp->stmt->fmt_type=(
					ssp->stmt->intovars.pcodehead?
					FMT_NULL:
/*
** default format is BRIEF
*/
					(pstate->html? FMT_FULL: FMT_BRIEF));
			    }
			    else if (pstate->html)
				switch (ssp->stmt->fmt_type)
				{
				  case FMT_BRIEF:
				    ssp->stmt->fmt_type==FMT_FULL;
				    break;
				}
			    ssp->stmt->width=pstate->width;
			    if (ssp->stmt->fmt_type!=FMT_NULL)
			    {
				pstate->states|=PS_DONEDISPLAY;
/*
** set html strings here
*/
				if (pstate->html)
				{
				    if (pstate->style!=F_TABLE)
				    {
					pre_table=H_PRETABLE;
					post_table=H_POSTTABLE;
				    }
/*
** no tags within a <PRE> block
*/
				    if (pstate->style!=F_PRE)
				    {
/*
** vertical format
*/
					if (ssp->stmt->fmt_type==FMT_VERTICAL)
					{
					    ssp->stmt->pretable="";
					    ssp->stmt->posttable="";
					    ssp->stmt->prerow=pre_table;
					    ssp->stmt->postrow=post_table;
					    ssp->stmt->preheader=H_VERTHEADER;
					    ssp->stmt->postheader=H_VERTPOSTHEA;
					    ssp->stmt->prefield=H_VERTFIELD;
					    ssp->stmt->postfield=H_VERTPOSTFIELD;
					    sql_countfields(ssp->stmt,
						(strlen(pre_table)==0),
						strlen(post_table));
					}
/*
** full format and explicit fields
*/
					else if (ssp->stmt->fmt_type==FMT_FULL &&
					         (ssp->stmt->options & SO_TABULAR))
					{
					    ssp->stmt->pretable=pre_table;
					    ssp->stmt->posttable=post_table;
					    ssp->stmt->prerow="<TR>\n";
					    ssp->stmt->postrow="</TR>\n";
					    ssp->stmt->preheader=H_FULLHEADER;
					    ssp->stmt->postheader=H_FULLPOSTHEA;
					    ssp->stmt->prefield=H_FULLFIELD;
					    ssp->stmt->postfield=H_FULLPOSTFIELD;
					    sql_countfields(ssp->stmt, 1,
						strlen(pre_table));
					    pstate->newstyle=F_TABLE;
					}
/*
** full or delimited format and inside a table already
*/
					else if (pstate->style==F_TABLE)
					{
					    char *s;

					    fgw_tssmalloc(&ssp->stmt->htmlhead, 32);
					    sprintf(s, H_FULLTABLE,
						sql_fieldcount());
					    ssp->stmt->pretable=s;
					    ssp->stmt->posttable=H_FULLPOSTTABLE;
					    ssp->stmt->prerow="";
					    ssp->stmt->postrow="";
					    ssp->stmt->preheader="";
					    ssp->stmt->postheader="";
					    ssp->stmt->prefield="";
					    ssp->stmt->postfield="";
					    pstate->newstyle=F_PRE;
					}
/*
** full format and no explicit fields, delimited
*/
					else
					{
					    ssp->stmt->pretable="<PRE>\n";
					    ssp->stmt->posttable="</PRE>\n";
					    ssp->stmt->prerow="";
					    ssp->stmt->postrow="";
					    ssp->stmt->preheader="";
					    ssp->stmt->postheader="";
					    ssp->stmt->prefield="";
					    ssp->stmt->postfield="";
					    sql_countfields(ssp->stmt, 0, 1);
					    pstate->newstyle=F_PRE;
					}
				    }
				}
			    }
			;}
    break;

  case 182:
#line 2166 "csqpy.y"
    { ssp->stmt->options|=SO_TABULAR; ;}
    break;

  case 183:
#line 2167 "csqpy.y"
    {
			    if (ssp->stmt->fmt_type)
				FAIL(RC_SPFMT)
	  ;}
    break;

  case 184:
#line 2170 "csqpy.y"
    {
			    char cbuf[STRINGCONVSIZE];

			    if ((yyvsp[(1) - (3)].tstart)<ssp->sqlend)
				ssp->sqlend=(yyvsp[(1) - (3)].tstart);
			    ssp->stmt->width=pstate->width;
/* need to set format string after headers */
			    if (xpr_isnull(&((yyvsp[(3) - (3)].stack))))
				ssp->stmt->options|=SO_TABULAR;
			    else
				sql_setformat(ssp->stmt, xpr_tostring(&((yyvsp[(3) - (3)].stack)),
								&cbuf, NULL));
			    fgw_freetssstack(&((yyvsp[(3) - (3)].stack)));
			;}
    break;

  case 185:
#line 2185 "csqpy.y"
    {
			    xpr_setnull(&((yyval.stack)), CINTTYPE);
			    ssp->stmt->fmt_type=FMT_BRIEF;
			;}
    break;

  case 186:
#line 2189 "csqpy.y"
    {
			    (yyval.stack)=(yyvsp[(2) - (3)].stack);
			    ssp->stmt->fmt_type=FMT_VERTICAL;
			;}
    break;

  case 187:
#line 2193 "csqpy.y"
    {
			    (yyval.stack)=(yyvsp[(2) - (3)].stack);
			    ssp->stmt->fmt_type=FMT_FULL;
			;}
    break;

  case 188:
#line 2197 "csqpy.y"
    {
			    char bd[STRINGCONVSIZE], be[STRINGCONVSIZE];
			    int nd, ne;
			    exprstack_t *ed, *ee;

			    (yyval.stack)=(yyvsp[(2) - (3)].stack);
			    ssp->stmt->fmt_type=FMT_DELIMITED;
			    ee=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    ed=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    ssp->stmt->del[0]=*xpr_tostring(ed, &bd, &nd);
			    ssp->stmt->esc[0]=*xpr_tostring(ee, &be, &ne);
			    if (nd || ne || !ssp->stmt->del[0] ||
				!ssp->stmt->esc[0])
				FAIL(RC_BADDE)
			    fgw_freetssstack(ed);
			    fgw_freetssstack(ee);
			;}
    break;

  case 189:
#line 2214 "csqpy.y"
    {
			    FAIL(RC_NIMPL)
			;}
    break;

  case 190:
#line 2218 "csqpy.y"
    { xpr_setnull(&((yyval.stack)), CINTTYPE); ;}
    break;

  case 191:
#line 2219 "csqpy.y"
    {
			    (yyval.stack)=*(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			;}
    break;

  case 194:
#line 2226 "csqpy.y"
    {
			    exprstack_t *s;
			    char cbuf[STRINGCONVSIZE];

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    sql_setheader(ssp->stmt, xpr_tostring(s, &cbuf,
								  NULL));
			    fgw_freetssstack(s);
			;}
    break;

  case 195:
#line 2235 "csqpy.y"
    {
			    exprstack_t *s;
			    char cbuf[STRINGCONVSIZE];

			    s=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    sql_setheader(ssp->stmt, xpr_tostring(s, &cbuf,
								  NULL));
			    fgw_freetssstack(s);
			;}
    break;

  case 197:
#line 2247 "csqpy.y"
    {
			    exprstack_t s;

			    byfill(&s, sizeof(s), 0);
			    s.type=CSTRINGTYPE;
			    s.flags|=NOTONTSS;
			    if (!(s.val.string=getenv("DBDELIMITER")))
				s.val.string="|";
			    fgw_stackpush(&pstate->exprlist, &s);
			;}
    break;

  case 199:
#line 2259 "csqpy.y"
    {
			    exprstack_t s;

			    byfill(&s, sizeof(s), 0);
			    s.type=CSTRINGTYPE;
			    s.flags|=NOTONTSS;
			    s.val.string="\\";
			    fgw_stackpush(&pstate->exprlist, &s);
			;}
    break;

  case 202:
#line 2272 "csqpy.y"
    {
			    FAIL(RC_NIMPL)
			;}
    break;

  case 203:
#line 2275 "csqpy.y"
    {
			    char *d, *e,
				 bd[STRINGCONVSIZE], be[STRINGCONVSIZE];
			    int nd, ne;
			    exprstack_t *ed, *ee, *et;

			    ee=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    ed=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
/*
** optional pattern specs should be here in the stack, after the stream type,
** but have been popped prior to the delimiter/escape being pushed
** (code reuse, you see...)
*/
			    if (!xpr_isnull(&((yyvsp[(2) - (3)].stack))))
				FAIL(RC_NIMPL)
			    et=(exprstack_t *) fgw_stackpop(&pstate->exprlist);
			    d=xpr_tostring(ed, &bd, &nd);
			    e=xpr_tostring(ee, &be, &ne);
			    if (nd || ne || !*d || !*e)
				FAIL(RC_BADDE)
			    status=ldd_newstatement(ssp->stmt, d, e, et->type);
			    fgw_freetssstack(ed);
			    fgw_freetssstack(ee);
			;}
    break;

  case 204:
#line 2299 "csqpy.y"
    {
			    FAIL(RC_NIMPL)
			;}
    break;

  case 207:
#line 2309 "csqpy.y"
    {
			    instruction_t *i;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_listcount;
			    i->constant.count=(yyvsp[(1) - (1)].stack).count;
			    i->constant.flags=(yyvsp[(1) - (1)].stack).flags;
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			;}
    break;

  case 208:
#line 2321 "csqpy.y"
    {
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			;}
    break;

  case 209:
#line 2326 "csqpy.y"
    {
			    status=sqt_execute(NULL, NULL);
			    FAILCHECK
			;}
    break;

  case 212:
#line 2341 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_constant;
				    fgw_move(&i->constant, &(yyvsp[(1) - (1)].stack),
						sizeof(exprstack_t));
				    if ((yyvsp[(1) - (1)].stack).type==CSTRINGTYPE)
				    {
					fgw_tssdetach(&pstate->lexhead,
						      (yyvsp[(1) - (1)].stack).val.string);
					fgw_tssattach(&pstate->pcode.parsehead,
						      (yyvsp[(1) - (1)].stack).val.string);
				    }
				;}
    break;

  case 213:
#line 2357 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_constant;
				    xpr_setnull(&i->constant, CINTTYPE);
				;}
    break;

  case 214:
#line 2365 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    (yyvsp[(1) - (1)].instr).func=sqt_variable;
				    if (pstate->parseroptions & SAFECOPYHACK)
					(yyvsp[(1) - (1)].instr).flags|=RT_SAFECOPY;
				    fgw_move(i, &(yyvsp[(1) - (1)].instr), sizeof(instruction_t));
				;}
    break;

  case 215:
#line 2379 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    (yyvsp[(1) - (2)].instr).func=sqt_variable;
				    (yyvsp[(1) - (2)].instr).flags=(yyvsp[(2) - (2)].instr).flags;
				    if (pstate->parseroptions & SAFECOPYHACK)
					(yyvsp[(1) - (2)].instr).flags|=RT_SAFECOPY;
				    fgw_move(i, &(yyvsp[(1) - (2)].instr), sizeof(instruction_t));
				;}
    break;

  case 216:
#line 2390 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_checkfunc;
				;}
    break;

  case 217:
#line 2396 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_listcount;
				    i->constant.count=1;
				    i=sqt_newinstr(pstate);
				    i->func=(yyvsp[(2) - (2)].fntok)->func;
				;}
    break;

  case 218:
#line 2405 "csqpy.y"
    {
		   parsestack_t p;

		   p.type=CASE;
		   fgw_stackpush(&pstate->parsestack, &p);
	       ;}
    break;

  case 219:
#line 2410 "csqpy.y"
    {
				    parsestack_t *p;
				    instruction_t *e;

				    e=sqt_setjump(pstate);
				    for (;;)
				    {
					p=(parsestack_t *) fgw_stackpop(
							&pstate->parsestack);
					if (p->type==CASE)
					    break;
				        else if (p->type==THEN)
					    p->instr->skip_to=e;
				    }
				;}
    break;

  case 220:
#line 2425 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_dpipe;
				;}
    break;

  case 221:
#line 2431 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_picture;
				;}
    break;

  case 222:
#line 2437 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_add;
				;}
    break;

  case 223:
#line 2443 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_sub;
				;}
    break;

  case 224:
#line 2449 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_mul;
				;}
    break;

  case 225:
#line 2455 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_div;
				;}
    break;

  case 226:
#line 2461 "csqpy.y"
    { pstate->parseroptions|=FUNCHACK; ;}
    break;

  case 227:
#line 2461 "csqpy.y"
    {
				    instruction_t *i;

				    pstate->parseroptions&=~FUNCHACK;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_units;
				    i->constant.type=CINTTYPE;
				    i->constant.val.intvalue=TU_IENCODE(5,
						(yyvsp[(4) - (4)].stack).type, (yyvsp[(4) - (4)].stack).type);
				;}
    break;

  case 228:
#line 2472 "csqpy.y"
    { pstate->parseroptions|=FUNCHACK; ;}
    break;

  case 229:
#line 2472 "csqpy.y"
    {
				    instruction_t *i;

				    pstate->parseroptions&=~FUNCHACK;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=(yyvsp[(4) - (4)].instr).func;
				    i->constant.type=(yyvsp[(4) - (4)].instr).constant.type;
				    i->constant.val.intvalue=
					(yyvsp[(4) - (4)].instr).constant.val.intvalue;
				;}
    break;

  case 230:
#line 2483 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_minus;
				;}
    break;

  case 231:
#line 2489 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    i->func=sqt_plus;
				;}
    break;

  case 233:
#line 2496 "csqpy.y"
    {
				    instruction_t *i;

				    if (!(pstate->parseroptions & AGGREGATEHACK))
					FAILSYN
				    i=sqt_newinstr(pstate);
				    i->func=sqt_column;
				;}
    break;

  case 236:
#line 2511 "csqpy.y"
    {
			    parsestack_t p;

			    p.type=IN;
			    fgw_stackpush(&pstate->parsestack, &p);
			;}
    break;

  case 237:
#line 2516 "csqpy.y"
    {
				    parsestack_t *p;
				    instruction_t *e;

				    e=sqt_setjump(pstate);
				    p=(parsestack_t *)
					fgw_stackpop(&pstate->parsestack);
				    p->instr->func=((yyvsp[(2) - (6)].stack).type==IN)?
							sqt_inend: sqt_niend;
				    for (;;)
				    {
					p=(parsestack_t *)
					    fgw_stackpop(&pstate->parsestack);
					if (p->type==IN)
					    break;
				        else if (p->type==~IN)
					{
					    p->instr->func=((yyvsp[(2) - (6)].stack).type==IN)?
							   sqt_in: sqt_ni;
					    p->instr->skip_to=e;
					}
				    }
				;}
    break;

  case 238:
#line 2539 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_between;
				    i->constant.type=CINTTYPE;
				    i->constant.val.intvalue=(yyvsp[(2) - (5)].stack).val.intvalue;
				;}
    break;

  case 239:
#line 2548 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_matches;
				    i->constant.type=CINTTYPE;
				    i->constant.val.intvalue=(yyvsp[(2) - (4)].stack).val.intvalue;
				;}
    break;

  case 240:
#line 2557 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_like;
				    i->constant.type=CINTTYPE;
				    i->constant.val.intvalue=(yyvsp[(2) - (4)].stack).val.intvalue;
				;}
    break;

  case 241:
#line 2566 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_or;
				;}
    break;

  case 242:
#line 2573 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_and;
				;}
    break;

  case 243:
#line 2580 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_not;
				;}
    break;

  case 244:
#line 2587 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_isnull;
				    i->constant.type=CINTTYPE;
				    i->constant.val.intvalue=(yyvsp[(3) - (3)].stack).val.intvalue;
				;}
    break;

  case 245:
#line 2596 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_eq;
				;}
    break;

  case 246:
#line 2603 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_ne;
				;}
    break;

  case 247:
#line 2610 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_le;
				;}
    break;

  case 248:
#line 2617 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_lt;
				;}
    break;

  case 249:
#line 2624 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_ge;
				;}
    break;

  case 250:
#line 2631 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_gt;
				;}
    break;

  case 252:
#line 2640 "csqpy.y"
    {
				    (yyval.instr).func=sqt_tointeger;
				;}
    break;

  case 253:
#line 2643 "csqpy.y"
    {
				    (yyval.instr).func=sqt_todouble;
				;}
    break;

  case 254:
#line 2646 "csqpy.y"
    {
				    (yyval.instr).func=sqt_todecimal;
				    (yyval.instr).constant.type=CDECIMALTYPE;
				;}
    break;

  case 255:
#line 2650 "csqpy.y"
    {
				    (yyval.instr).func=sqt_todecimal;
				    (yyval.instr).constant.type=CMONEYTYPE;
				;}
    break;

  case 256:
#line 2654 "csqpy.y"
    {
				    (yyval.instr).func=sqt_todate;
				;}
    break;

  case 257:
#line 2657 "csqpy.y"
    {
				    (yyval.instr).func=sqt_todatetime;
				    (yyval.instr).constant.type=CINTTYPE;
				    (yyval.instr).constant.val.intvalue=(yyvsp[(2) - (2)].stack).val.intvalue;
				;}
    break;

  case 258:
#line 2662 "csqpy.y"
    {
				    (yyval.instr).func=sqt_tointerval;
				    (yyval.instr).constant.type=CINTTYPE;
				    (yyval.instr).constant.val.intvalue=(yyvsp[(2) - (2)].stack).val.intvalue;
				;}
    break;

  case 259:
#line 2667 "csqpy.y"
    {
				    (yyval.instr).func=sqt_tostring;
				;}
    break;

  case 260:
#line 2670 "csqpy.y"
    {
				    (yyval.instr).func=sqt_tobyte;
				;}
    break;

  case 261:
#line 2674 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    fgw_move(i, &(yyvsp[(1) - (1)].instr), sizeof(instruction_t));
				;}
    break;

  case 262:
#line 2682 "csqpy.y"
    {
				    fgw_hstentry *e;
				    int d;

				    (yyval.instr).func=sqt_identifier;
				    (yyval.instr).flags|=(yyvsp[(2) - (2)].stack).type;
				    (yyval.instr).constant.type=FGWIDTYPE;
				    (yyval.instr).constant.count=(yyvsp[(2) - (2)].stack).count;
				    (yyval.instr).constant.flags=(yyvsp[(2) - (2)].stack).flags;
				    if ((yyvsp[(2) - (2)].stack).count)
				    {
					if (e=fgw_hstget(pstate->vars, 0,
							 (yyvsp[(1) - (2)].var), &d))
					{
					    if (e->type!=T_HASH) 
						FAIL(RC_INSCL)
					    (yyval.instr).constant.val.identifier=e->magic;
				    	}
					else if (status)
					    FAIL(status)
					else
					{
					    (yyval.instr).constant.val.identifier=
						fgw_hstaddnode(pstate->vars, 0,
							       (yyvsp[(1) - (2)].var), 8);
					    FAILCHECK
					}
				    }
				    else if (e=fgw_hstreserve(pstate->vars, 0,
							      (yyvsp[(1) - (2)].var), 32))
				    {
					if (e->type==T_HASH)
					     FAIL(RC_INHST)
					(yyval.instr).constant.val.identifier=e->magic;
				    }
				    else
					FAILCHECK
				    fgw_tssfree(&pstate->lexhead, (yyvsp[(1) - (2)].var));
				    (yyval.instr).flags=RT_RESVAR;
				;}
    break;

  case 263:
#line 2723 "csqpy.y"
    {
				    fgw_hstentry *e;
				    int d;

				    (yyval.instr).func=sqt_identifier;
				    (yyval.instr).flags|=(yyvsp[(2) - (2)].stack).type;
				    (yyval.instr).constant.type=FGWIDTYPE;
				    (yyval.instr).constant.count=(yyvsp[(2) - (2)].stack).count;
				    (yyval.instr).constant.flags=(yyvsp[(2) - (2)].stack).flags;
				    if ((yyvsp[(2) - (2)].stack).count)
				    {
					if (e=fgw_hstget(pstate->vars, 0,
							 (yyvsp[(1) - (2)].var), &d))
					{
					    if (e->type!=T_HASH) 
						FAIL(RC_INSCL)
					    (yyval.instr).constant.val.identifier=e->magic;
				    	}
					else if (status)
					    FAIL(status)
					else
					{
					    (yyval.instr).constant.val.identifier=
						fgw_hstaddnode(pstate->vars, 0,
							   (yyvsp[(1) - (2)].var), 8);
					    FAILCHECK
					}
				    }
				    else if (e=fgw_hstreserve(pstate->vars, 0,
					     (yyvsp[(1) - (2)].var), (pstate->parseroptions &
						  RESVARHACK)?  32: 0))
				    {
					if (e->type==T_HASH)
					     FAIL(RC_INHST)
					(yyval.instr).constant.val.identifier=e->magic;
				    }
				    else  if (pstate->parseroptions & RESVARHACK)
					FAIL(status)
				    else
					(yyval.instr).constant.val.identifier=0;
				    fgw_tssfree(&pstate->lexhead, (yyvsp[(1) - (2)].var));
				;}
    break;

  case 264:
#line 2766 "csqpy.y"
    {
				    fgw_hstentry *e;
				    int d;

				    (yyval.instr).func=sqt_identifier;
				    (yyval.instr).flags|=((yyvsp[(2) - (2)].stack).type||RT_HASHVAR);
				    (yyval.instr).constant.type=FGWIDTYPE;
				    (yyval.instr).constant.count=(yyvsp[(2) - (2)].stack).count;
				    (yyval.instr).constant.flags=(yyvsp[(2) - (2)].stack).flags;
				    if ((yyvsp[(2) - (2)].stack).count)
				    {
					if (e=fgw_hstget(pstate->vars, 0,
							 (yyvsp[(1) - (2)].var), &d))
					{
					    if (e->type!=T_HASH) 
						FAIL(RC_INSCL)
					    (yyval.instr).constant.val.identifier=e->magic;
				    	}
					else if (status)
					    FAIL(status)
					else
					{
					    (yyval.instr).constant.val.identifier=
						fgw_hstaddnode(pstate->vars, 0,
							   (yyvsp[(1) - (2)].var), 8);
					    FAILCHECK
					}
				    }
				    else if (e=fgw_hstreserve(pstate->vars, 0,
					     (yyvsp[(1) - (2)].var), (pstate->parseroptions &
						  RESVARHACK)?  32: 0))
					(yyval.instr).constant.val.identifier=e->magic;
				    else  if (pstate->parseroptions & RESVARHACK)
					FAIL(status)
				    else
					(yyval.instr).constant.val.identifier=0;
				    fgw_tssfree(&pstate->lexhead, (yyvsp[(1) - (2)].var));
				;}
    break;

  case 265:
#line 2805 "csqpy.y"
    {
				    (yyval.stack).type=0;
				    (yyval.stack).count=0;
				;}
    break;

  case 266:
#line 2809 "csqpy.y"
    {
				    (yyval.stack).type=RT_HASHASH;
				    (yyval.stack).count=(yyvsp[(2) - (3)].stack).count;
				    (yyval.stack).flags=(yyvsp[(2) - (3)].stack).flags;
				;}
    break;

  case 267:
#line 2819 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_emptylist;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=user_sqp;
				;}
    break;

  case 268:
#line 2832 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_emptylist;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=wait_sqp;
				;}
    break;

  case 269:
#line 2842 "csqpy.y"
    {
				    instruction_t *i;

				    if ((yyvsp[(2) - (2)].stack).count!=(yyvsp[(1) - (2)].fntok)->parms && (yyvsp[(1) - (2)].fntok)->parms>=0)
					FAIL(RC_WACNT)
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=(yyvsp[(1) - (2)].fntok)->func;
				;}
    break;

  case 270:
#line 2851 "csqpy.y"
    {
				    instruction_t *i;
				    int (*func)();

				    if (!(func=sql_getobject(pstate, (yyvsp[(1) - (4)].var), (yyvsp[(3) - (4)].var))))
					 FAIL(pstate->ca.sqlcode)
				    fgw_tssfree(&pstate->lexhead, (yyvsp[(1) - (4)].var));
				    fgw_tssfree(&pstate->lexhead, (yyvsp[(3) - (4)].var));
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=func;
				;}
    break;

  case 271:
#line 2863 "csqpy.y"
    { pstate->parseroptions|=FUNCHACK; ;}
    break;

  case 272:
#line 2863 "csqpy.y"
    {
				    pstate->parseroptions&=~FUNCHACK;
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_listcount;
				    i->constant.count=1;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=(yyvsp[(3) - (3)].instr).func;
				    i->constant.type=(yyvsp[(3) - (3)].instr).constant.type;
				    i->constant.val=(yyvsp[(3) - (3)].instr).constant.val;
				;}
    break;

  case 273:
#line 2885 "csqpy.y"
    { pstate->parseroptions|=FUNCHACK; ;}
    break;

  case 274:
#line 2885 "csqpy.y"
    {
				    exprstack_t *s;

				    instruction_t *i;

				    pstate->parseroptions&=~FUNCHACK;
				    if ((yyvsp[(3) - (6)].stack).count!=(yyvsp[(1) - (6)].fntok)->parms && (yyvsp[(1) - (6)].fntok)->parms>=0)
					FAIL(RC_WACNT)
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_listcount;
				    i->constant.count=(yyvsp[(3) - (6)].stack).count+1;
				    i->constant.flags|=(yyvsp[(3) - (6)].stack).flags;
				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=(yyvsp[(6) - (6)].instr).func;
				    i->constant.type=(yyvsp[(6) - (6)].instr).constant.type;
				    i->constant.val=(yyvsp[(6) - (6)].instr).constant.val;
				;}
    break;

  case 275:
#line 2905 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_emptylist;
				    (yyval.stack).count=0;
				;}
    break;

  case 276:
#line 2913 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_listcount;
				    i->constant.count=(yyvsp[(2) - (3)].stack).count;
				    i->constant.flags=(yyvsp[(2) - (3)].stack).flags;
				    (yyval.stack).count=(yyvsp[(2) - (3)].stack).count;
				    (yyval.stack).flags=(yyvsp[(2) - (3)].stack).flags;
				;}
    break;

  case 277:
#line 2925 "csqpy.y"
    {
				    (yyval.instr).flags=RT_HASSUB1;
				;}
    break;

  case 278:
#line 2928 "csqpy.y"
    {
				    (yyval.instr).flags=RT_HASSUB2;
				;}
    break;

  case 279:
#line 2932 "csqpy.y"
    {
				    (yyval.instr).func=sqt_constant;
				    (yyval.instr).constant.type=CINTTYPE;
				    (yyval.instr).constant.val.intvalue=-1;
				;}
    break;

  case 280:
#line 2937 "csqpy.y"
    {
				    if ((yyvsp[(1) - (3)].stack).type>(yyvsp[(3) - (3)].stack).type)
					FAIL(RC_IQUAL)
				    (yyval.instr).func=sqt_constant;
				    (yyval.instr).constant.type=CINTTYPE;
				    (yyval.instr).constant.val.intvalue=TU_DTENCODE((yyvsp[(1) - (3)].stack).type,
								     (yyvsp[(3) - (3)].stack).type);
				;}
    break;

  case 281:
#line 2946 "csqpy.y"
    {
				    (yyval.stack).type=CINTTYPE;
				    (yyval.stack).val.intvalue=-1;
				;}
    break;

  case 282:
#line 2950 "csqpy.y"
    {
				    if ((yyvsp[(1) - (3)].stack).type>(yyvsp[(3) - (3)].stack).type)
					FAIL(RC_IQUAL)
				    (yyval.stack).type=CINTTYPE;
				    (yyval.stack).val.intvalue=TU_DTENCODE((yyvsp[(1) - (3)].stack).type,
								(yyvsp[(3) - (3)].stack).type);
				;}
    break;

  case 283:
#line 2958 "csqpy.y"
    {
				    (yyval.stack)=(yyvsp[(1) - (1)].stack);
				;}
    break;

  case 284:
#line 2961 "csqpy.y"
    {
				    (yyval.stack).type=TU_F1;
				;}
    break;

  case 285:
#line 2965 "csqpy.y"
    {
				    (yyval.stack)=(yyvsp[(1) - (1)].stack);
				;}
    break;

  case 286:
#line 2968 "csqpy.y"
    {
				    (yyval.stack)=(yyvsp[(2) - (2)].stack);
				;}
    break;

  case 287:
#line 2972 "csqpy.y"
    {
				    (yyval.stack).type=TU_F5;
				;}
    break;

  case 288:
#line 2975 "csqpy.y"
    {
				    if ((yyvsp[(2) - (3)].stack).type!=CINTTYPE)
					FAILSYN;
				    switch((yyvsp[(2) - (3)].stack).val.intvalue)
				    {
				      case 1:
					(yyval.stack).type=TU_F1;
					break;
				      case 2:
					(yyval.stack).type=TU_F2;
					break;
				      case 3:
					(yyval.stack).type=TU_F3;
					break;
				      case 4:
					(yyval.stack).type=TU_F4;
					break;
				      case 5:
					(yyval.stack).type=TU_F5;
					break;
				      default:
					FAILSYN;
				    }
				;}
    break;

  case 289:
#line 3000 "csqpy.y"
    {
				    (yyval.stack).type=TU_YEAR;
				;}
    break;

  case 290:
#line 3003 "csqpy.y"
    {
				    (yyval.stack).type=TU_MONTH;
				;}
    break;

  case 291:
#line 3006 "csqpy.y"
    {
				    (yyval.stack).type=TU_DAY;
				;}
    break;

  case 292:
#line 3009 "csqpy.y"
    {
				    (yyval.stack).type=TU_HOUR;
				;}
    break;

  case 293:
#line 3012 "csqpy.y"
    {
				    (yyval.stack).type=TU_MINUTE;
				;}
    break;

  case 294:
#line 3015 "csqpy.y"
    {
				    (yyval.stack).type=TU_SECOND;
				;}
    break;

  case 301:
#line 3028 "csqpy.y"
    {
			    instruction_t *i;
			    parsestack_t p;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_whenexpr;
			    p.type=WHEN;
			    p.instr=i;
			    fgw_stackpush(&pstate->parsestack, &p);
			;}
    break;

  case 302:
#line 3038 "csqpy.y"
    {
				    instruction_t *i;
				    parsestack_t p, *pp;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_jump;
				    pp=(parsestack_t *)
					   fgw_stackpop(&pstate->parsestack);
				    pp->instr->skip_to=sqt_setjump(pstate);
				    p.type=THEN;
				    p.instr=i;
				    fgw_stackpush(&pstate->parsestack, &p);
				;}
    break;

  case 303:
#line 3053 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_elseexpr;
				;}
    break;

  case 305:
#line 3061 "csqpy.y"
    {
			    instruction_t *i;
			    parsestack_t p;

			    i=sqt_newinstr(pstate);
			    FAILCHECK
			    i->func=sqt_whenbool;
			    p.type=WHEN;
			    p.instr=i;
			    fgw_stackpush(&pstate->parsestack, &p);
			;}
    break;

  case 306:
#line 3071 "csqpy.y"
    {
				    instruction_t *i;
				    parsestack_t p, *pp;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_jump;
				    pp=(parsestack_t *)
					    fgw_stackpop(&pstate->parsestack);
				    pp->instr->skip_to=sqt_setjump(pstate);
				    p.type=THEN;
				    p.instr=i;
				    fgw_stackpush(&pstate->parsestack, &p);
				;}
    break;

  case 308:
#line 3087 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_constant;
				    xpr_setnull(&i->constant, CINTTYPE);
				;}
    break;

  case 309:
#line 3096 "csqpy.y"
    {
				    (yyval.stack).type=NULLVALUE;
				;}
    break;

  case 310:
#line 3099 "csqpy.y"
    {
				    (yyval.stack).type=~NULLVALUE;
				;}
    break;

  case 313:
#line 3106 "csqpy.y"
    {
				    (yyval.stack).count=(yyvsp[(1) - (3)].stack).count+1;
				    (yyval.stack).count|=(yyvsp[(1) - (3)].stack).flags;
				;}
    break;

  case 314:
#line 3110 "csqpy.y"
    {
				    (yyval.stack).count=1;
				    (yyval.stack).flags|=(yyvsp[(1) - (1)].stack).flags
				;}
    break;

  case 315:
#line 3115 "csqpy.y"
    {
				    (yyval.stack).flags=0;
				;}
    break;

  case 316:
#line 3118 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    fgw_move(i, &(yyvsp[(1) - (3)].instr), sizeof(instruction_t));
				    i->func=sqt_dohashstar;
				    if (pstate->parseroptions & SAFECOPYHACK)
					 i->flags|=RT_SAFECOPY;
				    (yyval.stack).flags=HASHONSTACK;
				;}
    break;

  case 317:
#line 3129 "csqpy.y"
    {
				    FAIL(RC_NIMPL)
				;}
    break;

  case 318:
#line 3132 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_to;
				    (yyval.stack).flags=HASHONSTACK;
				;}
    break;

  case 319:
#line 3141 "csqpy.y"
    {
				    (yyval.stack).type=IN;
				;}
    break;

  case 320:
#line 3144 "csqpy.y"
    {
				    (yyval.stack).type=~IN;
				;}
    break;

  case 321:
#line 3148 "csqpy.y"
    {
				    parsestack_t p;
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    p.type=~IN;
				    p.instr=i;
				    fgw_stackpush(&pstate->parsestack, &p);
				;}
    break;

  case 322:
#line 3158 "csqpy.y"
    {
				    parsestack_t p;
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    p.type=~IN;
				    p.instr=i;
				    fgw_stackpush(&pstate->parsestack, &p);
				;}
    break;

  case 323:
#line 3169 "csqpy.y"
    {
				    (yyval.stack).type=BETWEEN;
				;}
    break;

  case 324:
#line 3172 "csqpy.y"
    {
				    (yyval.stack).type=~BETWEEN;
				;}
    break;

  case 325:
#line 3176 "csqpy.y"
    {
				    (yyval.stack).type=MATCHES;
				;}
    break;

  case 326:
#line 3179 "csqpy.y"
    {
				    (yyval.stack).type=~MATCHES;
				;}
    break;

  case 327:
#line 3183 "csqpy.y"
    {
				    (yyval.stack).type=LIKE;
				;}
    break;

  case 328:
#line 3186 "csqpy.y"
    {
				    (yyval.stack).type=~LIKE;
				;}
    break;

  case 330:
#line 3191 "csqpy.y"
    {
				    instruction_t *i;

				    i=sqt_newinstr(pstate);
				    FAILCHECK
				    i->func=sqt_constant;
				    i->constant.type=CSTRINGTYPE;
				    i->constant.flags|=NOTONTSS;
				    i->constant.val.string="\\";
				;}
    break;


/* Line 1267 of yacc.c.  */
#line 6292 "csqpy.c"
      default: break;
    }
  YY_SYMBOL_PRINT ("-> $$ =", yyr1[yyn], &yyval, &yyloc);

  YYPOPSTACK (yylen);
  yylen = 0;
  YY_STACK_PRINT (yyss, yyssp);

  *++yyvsp = yyval;


  /* Now `shift' the result of the reduction.  Determine what state
     that goes to, based on the state we popped back to and the rule
     number reduced by.  */

  yyn = yyr1[yyn];

  yystate = yypgoto[yyn - YYNTOKENS] + *yyssp;
  if (0 <= yystate && yystate <= YYLAST && yycheck[yystate] == *yyssp)
    yystate = yytable[yystate];
  else
    yystate = yydefgoto[yyn - YYNTOKENS];

  goto yynewstate;


/*------------------------------------.
| yyerrlab -- here on detecting error |
`------------------------------------*/
yyerrlab:
  /* If not already recovering from an error, report this error.  */
  if (!yyerrstatus)
    {
      ++yynerrs;
#if ! YYERROR_VERBOSE
      yyerror (YY_("syntax error"));
#else
      {
	YYSIZE_T yysize = yysyntax_error (0, yystate, yychar);
	if (yymsg_alloc < yysize && yymsg_alloc < YYSTACK_ALLOC_MAXIMUM)
	  {
	    YYSIZE_T yyalloc = 2 * yysize;
	    if (! (yysize <= yyalloc && yyalloc <= YYSTACK_ALLOC_MAXIMUM))
	      yyalloc = YYSTACK_ALLOC_MAXIMUM;
	    if (yymsg != yymsgbuf)
	      YYSTACK_FREE (yymsg);
	    yymsg = (char *) YYSTACK_ALLOC (yyalloc);
	    if (yymsg)
	      yymsg_alloc = yyalloc;
	    else
	      {
		yymsg = yymsgbuf;
		yymsg_alloc = sizeof yymsgbuf;
	      }
	  }

	if (0 < yysize && yysize <= yymsg_alloc)
	  {
	    (void) yysyntax_error (yymsg, yystate, yychar);
	    yyerror (yymsg);
	  }
	else
	  {
	    yyerror (YY_("syntax error"));
	    if (yysize != 0)
	      goto yyexhaustedlab;
	  }
      }
#endif
    }



  if (yyerrstatus == 3)
    {
      /* If just tried and failed to reuse look-ahead token after an
	 error, discard it.  */

      if (yychar <= YYEOF)
	{
	  /* Return failure if at end of input.  */
	  if (yychar == YYEOF)
	    YYABORT;
	}
      else
	{
	  yydestruct ("Error: discarding",
		      yytoken, &yylval);
	  yychar = YYEMPTY;
	}
    }

  /* Else will try to reuse look-ahead token after shifting the error
     token.  */
  goto yyerrlab1;


/*---------------------------------------------------.
| yyerrorlab -- error raised explicitly by YYERROR.  |
`---------------------------------------------------*/
yyerrorlab:

  /* Pacify compilers like GCC when the user code never invokes
     YYERROR and the label yyerrorlab therefore never appears in user
     code.  */
  if (/*CONSTCOND*/ 0)
     goto yyerrorlab;

  /* Do not reclaim the symbols of the rule which action triggered
     this YYERROR.  */
  YYPOPSTACK (yylen);
  yylen = 0;
  YY_STACK_PRINT (yyss, yyssp);
  yystate = *yyssp;
  goto yyerrlab1;


/*-------------------------------------------------------------.
| yyerrlab1 -- common code for both syntax error and YYERROR.  |
`-------------------------------------------------------------*/
yyerrlab1:
  yyerrstatus = 3;	/* Each real token shifted decrements this.  */

  for (;;)
    {
      yyn = yypact[yystate];
      if (yyn != YYPACT_NINF)
	{
	  yyn += YYTERROR;
	  if (0 <= yyn && yyn <= YYLAST && yycheck[yyn] == YYTERROR)
	    {
	      yyn = yytable[yyn];
	      if (0 < yyn)
		break;
	    }
	}

      /* Pop the current state because it cannot handle the error token.  */
      if (yyssp == yyss)
	YYABORT;


      yydestruct ("Error: popping",
		  yystos[yystate], yyvsp);
      YYPOPSTACK (1);
      yystate = *yyssp;
      YY_STACK_PRINT (yyss, yyssp);
    }

  if (yyn == YYFINAL)
    YYACCEPT;

  *++yyvsp = yylval;


  /* Shift the error token.  */
  YY_SYMBOL_PRINT ("Shifting", yystos[yyn], yyvsp, yylsp);

  yystate = yyn;
  goto yynewstate;


/*-------------------------------------.
| yyacceptlab -- YYACCEPT comes here.  |
`-------------------------------------*/
yyacceptlab:
  yyresult = 0;
  goto yyreturn;

/*-----------------------------------.
| yyabortlab -- YYABORT comes here.  |
`-----------------------------------*/
yyabortlab:
  yyresult = 1;
  goto yyreturn;

#ifndef yyoverflow
/*-------------------------------------------------.
| yyexhaustedlab -- memory exhaustion comes here.  |
`-------------------------------------------------*/
yyexhaustedlab:
  yyerror (YY_("memory exhausted"));
  yyresult = 2;
  /* Fall through.  */
#endif

yyreturn:
  if (yychar != YYEOF && yychar != YYEMPTY)
     yydestruct ("Cleanup: discarding lookahead",
		 yytoken, &yylval);
  /* Do not reclaim the symbols of the rule which action triggered
     this YYABORT or YYACCEPT.  */
  YYPOPSTACK (yylen);
  YY_STACK_PRINT (yyss, yyssp);
  while (yyssp != yyss)
    {
      yydestruct ("Cleanup: popping",
		  yystos[*yyssp], yyvsp);
      YYPOPSTACK (1);
    }
#ifndef yyoverflow
  if (yyss != yyssa)
    YYSTACK_FREE (yyss);
#endif
#if YYERROR_VERBOSE
  if (yymsg != yymsgbuf)
    YYSTACK_FREE (yymsg);
#endif
  /* Make sure YYID is used.  */
  return YYID (yyresult);
}


#line 3203 "csqpy.y"


/*
** csqpc interface
*/
static void init_sqp();

/*
** the parser
*/
int sql_parser(state)
parserstate_t *state;
{
    int r;
    parserstate_t *save_pstate;

    save_pstate=pstate;
    pstate=state;
    if (pstate->parseroptions)
	pstate->parseroptions|=EXPRHACK;
    else
  	pstate->parseroptions=STMTHACK;
    pstate->ibufp=pstate->o_query+pstate->phase1.stmt_start;
    pstate->ibufe=pstate->ibufp+strlen(pstate->ibufp);
    pstate->prevtoken=-1;
 
/* FIXME non reentrant */
    stmtcnt=1;
    memset(&stmtstack, 0, sizeof(stmtstack));
    stmtstack[0].sqlstart=pstate->ibufp;
    stmtstack[0].sqlend=pstate->ibufe;
    stmtstack[1].sqlend=pstate->ibufe;
    ssp=(stmtstack_t *) &stmtstack;
/* */

    pstate->instrp=NULL;
    pstate->phcount=0;
    init_sqp();
    status=0;
    yyparse();
/*
** stored procedures and outer layers require buffer untouched
** restore whatever damage we have done
*/
    if (stmtstack[0].sqlsv)
	*stmtstack[0].sqlend=stmtstack[0].sqlsv;
    if (stmtstack[1].sqlsv)
	*stmtstack[1].sqlend=stmtstack[1].sqlsv;
/*
** free string resources
*/
    fgw_tssdrop(&(pstate->lexhead));
    sqt_emptypcode(pstate);
    pstate=save_pstate;
/*
** status clear defensively not to affect 4gl code
*/
    r=status;
    status=0;
    return r;
}

/*
** instantiates internal parser resources
*/
sql_parserinit(state)
parserstate_t *state;
{
    fgw_stackinit(&state->parsestack, sizeof(parsestack_t));
}

/*
** frees internal parser resources
*/
sql_parserfree(state)
parserstate_t *state;
{
    fgw_tssdrop(&state->lexhead);
    fgw_stackfree(&state->parsestack, NULL);
}

/*
** returns delimident flag
*/
fgw_delimident()
{
    return delimident;
}

/*
** returns child flag / return code
*/
fgw_ischild()
{
    return is_child;
}

/*
** sets fork status (output/append/pipe)
*/
fgw_setfork(ec, cs)
int ec, cs;
{
    pstate->oserr.sqlcode=ec;
    childstatus=cs;
}

/*
** statement related ops
**
** closes existing output stream
*/
closeoutput_sql()
{
    if (pstate->curr_fd &&
	pstate->curr_fd!=(fgw_fdesc *) -1)
    {
	sql_flush(pstate->txtvar, 1);
	if (pstate->curr_fd!=pstate->def_fd &&
	    !pstate->curr_fd->fd_refcount &&
	    !(pstate->curr_fd->fd_entry.signature & SS_INTERNAL))
	{
	    childstatus=fgw_fdclose(pstate->curr_fd);
	    pstate->oserr.sqlcode=status;
	}
    }
}

/*
** function API
**
** returns first element in list, element count
*/
exprstack_t *xpr_arglist(s, c)
fgw_stacktype *s;
int *c;
{
    exprstack_t *i;

    if (i=(exprstack_t *) fgw_stackpeek(s))
    {
	if (c)
	    *c=i->count;
	if (i->type==-1)
	    return NULL;
	else
	    return i-i->count+1;
    }
/*
** there should always be an empty arg list marker, but you never know
*/
    else
    {
	if (c)
	     *c=0;
	return NULL;
    }
}

/*
** drops args list
*/
void xpr_noresult(s)
fgw_stacktype *s;
{
    exprstack_t *i;
    int c, c1;

    i=(exprstack_t *) fgw_stackpeek(s);
    if ((c=i->count) && (i->type!=EMPTYMARKER))
	for (c1=c; c1; c1--, i--)
	    fgw_freetssstack(i);
    if (c>1)
	fgw_stackdrop(s, c-1);
    i=(exprstack_t *) fgw_stackpeek(s);
    i->type=EMPTYMARKER;
    i->count=0;
}

/*
** drops args list, pushes return value (can be called repeatedly)
*/
void xpr_pushresult(s, o)
fgw_stacktype *s;
exprstack_t *o;
{
    exprstack_t *i;
    int c, c1;
 
    i=(exprstack_t *) fgw_stackpeek(s);
    o->count=1;
    o->flags|=RETSTACK;
    if (i->type==EMPTYMARKER)
	fgw_stackdrop(s, 1);
    else if ((c=i->count) && !(i->flags & RETSTACK))
    {
	for (c1=c; c1; c1--, i--)
	    fgw_freetssstack(i);
	fgw_stackdrop(s, c);
    }
    else
	o->count=c+1;
    fgw_stackpush(s, o);
}

/*
** expression stack memory allocation
*/
char *xpr_malloc(s, d)
int s, d;
{
    if (d==FGW_STMTDURATION)
	return fgw_tssmalloc(&pstate->lexhead, s);
    else
	return fgw_tssmalloc(&pstate->exphead, s);
}

#define TAPEBLOCK	64

/*
** instruction generation & execution
**
** allocate new node
*/
instruction_t *sqt_newinstr(state)
parserstate_t *state;
{
    instruction_t *next, *last;
    
    if (state->pcode.parsecnt>1)
	next=state->pcode.curbuf+TAPEBLOCK-((state->pcode.parsecnt)--);
    else
    {
	if (!(next=(instruction_t *) fgw_tssmalloc(&state->pcode.pcodehead,
					   TAPEBLOCK*sizeof(instruction_t))))
	    return NULL;
	if (state->pcode.curbuf)
	{
	    last=state->pcode.curbuf+TAPEBLOCK-((state->pcode.parsecnt)--);
	    memset(last, 0 , sizeof(instruction_t));
	    last->func=sqt_jump;
	    last->skip_to=next;
	}
	state->pcode.curbuf=next;
	state->pcode.parsecnt=TAPEBLOCK-1;
	if (!pstate->pcode.entry)
	    pstate->pcode.entry=next;
    }
    memset(next, 0 , sizeof(instruction_t));
    return next;
}

/*
** returns last pcode entry as a jump address
*/
instruction_t *sqt_setjump(state)
parserstate_t *state;
{
    if (state->pcode.parsecnt>0)
	return state->pcode.curbuf+TAPEBLOCK-((state->pcode.parsecnt));
    else
	return NULL;
}

/*
** leave one empty pcode block
*/
void sqt_emptypcode(state)
parserstate_t *state;
{
    fgw_tsstype *next;

    if (state->pcode.pcodehead)
    {
	if (next=state->pcode.pcodehead->next)	/* being naughty here.... */
	    fgw_tssdrop(&next);
	state->pcode.curbuf=(instruction_t *) &(state->pcode.pcodehead->string);
	state->pcode.pcodehead->next=NULL;
	state->pcode.parsecnt=TAPEBLOCK;
	state->pcode.entry=state->pcode.curbuf;
	fgw_tssdrop(&state->pcode.parsehead);
    }
}

/*
** frees pcode blocks
*/
void sqt_droppcode(pcode)
pcode_t *pcode;
{
    if (pcode && pcode->pcodehead)
    {
	fgw_tssdrop(&pcode->parsehead);
	fgw_tssdrop(&pcode->pcodehead);
	byfill(pcode, 0, sizeof(pcode_t));
    }
}

/*
** swaps two pcodes
*/
void sqt_swappcode(s1, s2)
pcode_t *s1;
pcode_t *s2;
{
    pcode_t d;

    fgw_move(&d, s1, sizeof(d));
    fgw_move(s1, s2, sizeof(d));
    fgw_move(s2, &d, sizeof(d));
}

/*
** execute pcode
**
** FIXME: here's a whole collections of hacks (pcode, stack, exphead, stmt)
*/
int sqt_execute(pcode, stmt)
pcode_t *pcode;
fgw_stmttype *stmt;
{
    int rc;
    fgw_stacktype *stack;
    instruction_t *last, *saveinstrp=pstate->instrp;
    fgw_tsstype *saveexphead=pstate->exphead;

    if (stmt)
    {
	stack=&stmt->stack;
	pstate->exphead=stmt->usinghead;
	curstmt=stmt;
    }
    else
    {
	stack=&pstate->exprlist;
	curstmt=NULL;
    }
    if (pcode)
    {
	pstate->instrp=pcode->entry;
	last=pcode->curbuf+TAPEBLOCK-pcode->parsecnt;
    }
    else
    {
	if (!pstate->instrp)
	     pstate->instrp=pstate->pcode.entry;
	last=pstate->pcode.curbuf+TAPEBLOCK-pstate->pcode.parsecnt;
    }
    while (pstate->instrp!=last)
    {
	if (rc=pstate->instrp->func(stack))
	    return rc;
	pstate->instrp++;
    }
    if (pcode)
	pstate->instrp=saveinstrp;
    if (stmt)
	pstate->exphead=saveexphead;
    return 0;
}

/*
** operators et similia
**
** unconditional jump
*/
int sqt_jump(s)
fgw_stacktype *s;
{
    pstate->instrp=(pstate->instrp->skip_to)-1;
    return 0;
}

/*
** aggregate boolean tests: break clause
*/
int sqt_aggrbreak(s)
fgw_stacktype *s;
{
    exprstack_t *e;
    int t;

    e=(exprstack_t *) fgw_stackpop(s);
    t=xpr_toboolean(e, &nullind);
    fgw_freetssstack(e);
    if  (nullind || !t)
	return 0;
    return SQLNOTFOUND;
}

/*
** aggregate boolean tests: continue clause
*/
int sqt_aggrcont(s)
fgw_stacktype *s;
{
    exprstack_t *e;
    int t;

    e=(exprstack_t *) fgw_stackpop(s);
    t=xpr_toboolean(e, &nullind);
    fgw_freetssstack(e);
    if  (nullind || !t)
	return 0;
    return RC_CONTINUE;
}

/*
** aggregate clause: push nth column
*/
int sqt_column(s)
fgw_stacktype *s;
{
    exprstack_t *e, o;
    int f;

/*
** shouldn't happen, but just in case
*/
    if (!curstmt)
	return RC_PSNTX;
    e=(exprstack_t *) fgw_stackpop(s);
    e->count=0;				/* just to be sure */
    f=xpr_toint(e, &nullind);
    if (nullind || f<1 || !(e=sql_nexttoken(f-1, curstmt)))
    {
	xpr_setnull(&o, CINTTYPE);
	xpr_pushresult(s, &o);
	return 0;
    }
    fgw_move(&o, e, sizeof(o));
    switch (e->type)
    {
      case CDECIMALTYPE:
      case CMONEYTYPE:
      case CDTIMETYPE:
      case CINVTYPE:
      case CSTRINGTYPE:
	o.flags|=NOTONTSS;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** push constant
*/
int sqt_constant(s)
fgw_stacktype *s;
{
    fgw_stackpush(s, &(pstate->instrp->constant));
    if (pstate->instrp->constant.type==CSTRINGTYPE)
    {
	exprstack_t *e;

	e=(exprstack_t *) fgw_stackpeek(s);
	e->flags|=NOTONTSS;
    }
    return 0;
}

/*
** push variable contents
*/
int sqt_variable(s)
fgw_stacktype *s;
{
    exprstack_t *e, *t, *x, v, vs;
    int rs=-1, re, n1, n2;
    int l;
    int rc;
    hst_t hid;
    char *c, sbuf[STRINGCONVSIZE];

    if (pstate->instrp->flags & RT_HASSUB1)
    {
	t=(exprstack_t *) fgw_stackpop(s);
	re=xpr_toint(t, &n1);
	if (re<=0 || re>0x7fff || n1)
	    return RC_ISUBS;
	re--;
	rs=re;
    }
    else if (pstate->instrp->flags & RT_HASSUB2)
    {
	t=(exprstack_t *) fgw_stackpop(s);
	re=xpr_toint(t, &n1);
	t=(exprstack_t *) fgw_stackpop(s);
	rs=xpr_toint(t, &n2);
	if (re<=0 || rs<=0 || rs>re || re>0x7fff || n1 || n2)
	    return RC_ISUBS;
	rs--;
	re--;
    }
    if (!pstate->instrp->constant.count)
	hid=pstate->instrp->constant.val.identifier;
    else if (rc=fgw_evalhash(s, &hid))
	return rc;

    byfill(&v, sizeof(v), 0);
    if (rc=fgw_cvvar(&v, hid, (pstate->instrp->flags & RT_SAFECOPY)))
	return rc;
    if (rs<0)
    {
	fgw_stackpush(s, &v);
	return 0;
    }
    c=xpr_tostring(&v, &sbuf, &n1);
    vs.type=CSTRINGTYPE;
    if (!(vs.val.string=fgw_smalloc(l=re-rs+1)))
	return(RC_NOMEM);
    if (rs>stleng(c) || n1)
	xpr_setnull(&vs, CSTRINGTYPE);
    else
    {
	bycopy(c+rs, vs.val.string, l);
	*(vs.val.string+l)='\0';
    }
    fgw_stackpush(s, &vs);
    return 0;
}

/*
** push hash contents
*/
int sqt_dohashstar(s)
fgw_stacktype *s;
{
    exprstack_t o, *v;
    fgw_hstentry *e, *h;
    fgw_hstnode *n;
    hst_t eid, hid;
    int l, rc;

    if (!pstate->instrp->constant.count)
	hid=pstate->instrp->constant.val.identifier;
    else if (rc=fgw_evalhash(s, &hid))
	return rc;

/*
** nullify if symbol undefined
** FIXME return error instead?
*/
    if (!hid || !(h=fgw_hstidxget(pstate->vars, hid)))
    {
	xpr_setnull(&o, CINTTYPE);
	o.count=1;
	fgw_stackpush(s, &o);
	return 0;
    }
    else if (h->type!=T_HASH)
	return RC_INSCL;
/*
** FIXME should this be in chstc.c?
** FIXME there should never be a hash with no elements, but just in case?
*/
    o.count=1;
    n=(fgw_hstnode *) &h->entry;
    for (l=0; l<n->buckets; l++)
    {
	if (!(eid=n->bucket[l]))
	    continue;
	while (eid)
	{
	    e=fgw_hashentry(pstate->vars, eid);
	    if (e->type==T_HASH)
		return RC_INHSH;
	    if (rc=fgw_cvvar(&o, eid, (pstate->instrp->flags & RT_SAFECOPY)))
		return rc;
	    fgw_stackpush(s, &o);
	    o.count++;
	    eid=e->next;
	}
    }
    return rc;
}

/*
** TO list clause
*/
int sqt_to(s)
fgw_stacktype *s;
{
    exprstack_t *f, *t, r;
    int fi, ti, fn, tn, d;

    t=(exprstack_t *) fgw_stackpop(s);
    f=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    fi=xpr_toint(f, &fn);
    ti=xpr_toint(t, &tn);
    fgw_freetssstack(f);
    fgw_freetssstack(t);
    if (fn || tn)
    {
        xpr_setnull(&r, CINTTYPE);
	fgw_stackpush(s, &r);
    }
    else
    {
	d=(f<t)? 1: -1;
	r.type=CINTTYPE;
	r.count=1;
	r.val.intvalue=fi;
	for (;;)
	{
	    fgw_stackpush(s, &r);
	    if (r.val.intvalue==ti)
		break;
	    r.val.intvalue+=d;
	    r.count++;
	}
    }
    return 0;
}

/*
** evaluate identifier
*/
int sqt_identifier(s)
fgw_stacktype *s;
{
    exprstack_t r= { FGWIDTYPE };
    int rc=0;

    rc=fgw_evalhash(s, &r.val.identifier);
    r.count=0;
    fgw_stackpush(s, &r);
    return rc;
}

/*
** empty argument list marker
*/
int sqt_emptylist(s)
fgw_stacktype *s;
{
    exprstack_t e={ EMPTYMARKER, 0, 0, 0 };

    fgw_stackpush(s, &e);
    return 0;
}

/*
** set list length
*/
int sqt_listcount(s)
fgw_stacktype *s;
{
    exprstack_t *o, *e;
    int i, c;

    o=(exprstack_t *) fgw_stackpeek(s);
    c=pstate->instrp->constant.count;
/*
** keep track of expanded hashes on list
*/
    if (pstate->instrp->constant.flags & HASHONSTACK)
	for (i=c, e=o; i; i--, e--)
	    if (e->count)
	    {
		c+=e->count-1;
		e-=(e->count-1);
	    }
    o->count=c;
    return 0;
}

/*
** check return list from function
*/
int sqt_checkfunc(s)
fgw_stacktype *s;
{
    exprstack_t *o;

    o=(exprstack_t *) fgw_stackpeek(s);

    if (!(o->flags & RETSTACK) || o->count!=1)
	return RC_WRCNT;
    o->count=0;
    o->flags&=!RETSTACK;
    return 0;
}

/*
** assignment
*/
int sqt_assign(s)
fgw_stacktype *s;
{
    exprstack_t cv, *t, *e, *sub;
    int rs=-1, re, n1, n2;
    int vl, el, ol, sp;
    int rc;
    char *tb, *eb, ebuf[STRINGCONVSIZE];
    char *v, vbuf[STRINGCONVSIZE];

    e=(exprstack_t *) fgw_stackpop(s);
    if (pstate->instrp->flags & RT_HASSUB1)
    {
	t=(exprstack_t *) fgw_stackpop(s);
	re=xpr_toint(t, &n1);
	if (re<=0 || re>0x7fff || n1)
	    return RC_ISUBS;
	re--;
	rs=re;
    }
    else if (pstate->instrp->flags & RT_HASSUB2)
    {
	t=(exprstack_t *) fgw_stackpop(s);
	re=xpr_toint(t, &n1);
	t=(exprstack_t *) fgw_stackpop(s);
	rs=xpr_toint(t, &n2);
	if (re<=0 || rs<=0 || rs>re || re>0x7fff || n1 || n2)
	    return RC_ISUBS;
	rs--;
	re--;
    }
    t=(exprstack_t *) fgw_stackpop(s);
    if (rs<0)
    {
	if (t->type!=FGWIDTYPE)
	    return RC_INHST;
	xpr_setvar(pstate->vars, e, t->val.identifier);
	fgw_freetssstack(e);
	return 0;
    }
    if (t->type!=FGWIDTYPE)
	return RC_INHST;

/* FIXME: this could be optimized */
    if (rc=fgw_cvvar(&cv, t->val.identifier, 0))
	return rc;
    v=xpr_tostring(&cv, &vbuf, &n1);
    vl=stleng(v);
    if (!(tb=fgw_smalloc(ol=rs-re+1)))
	return RC_NOMEM;
    stcopy(v, tb);
    eb=xpr_tostring(e, &ebuf, &n2);
    if ((el=stleng(eb))>ol)
	el=ol;
    bycopy(eb, tb+rs, el);
/*
** fill with spaces as appropriate
*/
    if (rs>vl)
	byfill(tb+vl, rs-vl, ' ');
    if ((sp=rs+el)<=re)
	byfill(tb+sp, re-sp+1, ' ');
/*
** zero terminate if appropriate
*/
    if (re>=vl)
        *(tb+re+1)='\0';
    fgw_hstidxadd(pstate->vars, t->val.identifier, CSTRINGTYPE, 0, tb);
    fgw_sfree(tb);
    fgw_freetssstack(e);
    return 0;
}

/*
** multiple assignment
** (INVOKE - complain if source and target haven't equal count)
*/
int sqt_assign2(s)
fgw_stacktype *s;
{
    exprstack_t *t, *e;
    int i, tc, ec;

    t=(exprstack_t *) fgw_stackpeek(s);
    tc=t->count;
    if (tc)
	e=t-tc;
    else
	e=t-1;
    ec=e->count;
    if (ec==tc)
    {
	for (i=ec; i; i--, e--, t--)
	{
	    xpr_setvar(pstate->vars, e, t->val.identifier);
	    fgw_freetssstack(e);
	}
	fgw_stackdrop(s, tc? tc: 1);
	fgw_stackdrop(s, ec? ec: 1);
	return 0;
    }
    else
    {
	for (i=ec; i; i--, e--);
	    fgw_freetssstack(e);
	fgw_stackdrop(s, tc? tc: 1);
	fgw_stackdrop(s, ec? ec: 1);
	return RC_WRCNT;
    }
}

/*
** multiple assignment
** (INTO - assign as much as possible, no complaints)
*/
int sqt_assign3(s)
fgw_stacktype *s;
{
    exprstack_t *t, *e, *ef;
    int i, tc, ec;

    t=(exprstack_t *) fgw_stackpeek(s);
    tc=t->count;
    if (tc)
	e=t-tc;
    else
	e=t-1;
    ec=e->count;
    if (ec>1)
	e=e-ec+1;
    if (tc>1)
	t=t-tc+1;
    ef=e;
    for (i=0; i<ec && i<tc; i++, e++, t++);
	xpr_setvar(pstate->vars, e, t->val.identifier);
    for (i=ec; i; i--, ef++)
	fgw_freetssstack(ef);
    fgw_stackdrop(s, tc? tc: 1);
    fgw_stackdrop(s, ec? ec: 1);
    return 0;
}

/*
** when operator (boolean expression)
*/
int sqt_whenbool(s)
fgw_stacktype *s;
{
    exprstack_t *e;
    int t;

    e=(exprstack_t *) fgw_stackpop(s);
    t=xpr_toboolean(e, &nullind);
    fgw_freetssstack(e);
    if  (nullind || !t)
	return sqt_jump(s);
    return 0;
}

/*
** when operator (expression comparison)
*/
int sqt_whenexpr(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2;

    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpeek(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_freetssstack(o2);
    if  (nullind || t)
	return sqt_jump(s);
    fgw_freetssstack(o1);
    fgw_stackdrop(s, 1);
    return 0;
}

/*
** else operator (expression comparison): cleanup expression from stack
*/
int sqt_elseexpr(s)
fgw_stacktype *s;
{
    exprstack_t *e;

    e=(exprstack_t *) fgw_stackpop(s);
    fgw_freetssstack(e);
    return 0;
}

/*
** concatenation
*/
int sqt_dpipe(s)
fgw_stacktype *s;
{
    exprstack_t *o1, *o2, r;
    int rc=0, l;

    byfill(&r, sizeof(r), 0);
    xpr_setnull(&r, CINTTYPE);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    fgw_2string(o1, o2);
    r.val.string=(char *) fgw_smalloc((l=strlen(sholder1)+strlen(sholder2)));
    if (!(r.val.string))
    	rc=RC_NOMEM;
    else
    {
	r.type=CSTRINGTYPE;
	r.length=
	stcopy(sholder1, r.val.string);
	stcat(sholder2, r.val.string);
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** picture
*/
int sqt_picture(s)
fgw_stacktype *s;
{
    char *f;
    int n, rc=0;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    r.type=CSTRINGTYPE;
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    if (!(f=fgw_smalloc(64)))
    {
	xpr_setnull(&r, CSTRINGTYPE);
	rc=RC_NOMEM;
    }
    else if (o2->type==CSTRINGTYPE)
    {
	r.val.string=xpr_tofmtstring(o1, f, 64, o2->val.string, &n);
	rc=status;
    }
    else
	r.val.string=xpr_tostring(o2, f, &n);
    if (n)
	xpr_setnull(&r, CSTRINGTYPE);
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** addition
*/
int sqt_add(s)
fgw_stacktype *s;
{
    exprstack_t *l, *r;
    exprstack_t *o1, *o2, d;
    intrvl_t in1, in2;
    int rc=0;

    byfill(&d, sizeof(d), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    switch(d.type=fgw_optype(o1, o2, &l, &r))
    {
      case CDTIMETYPE:
	dtaddinv_sqp(l, r, &d);
	break;
      case CDATETYPE:
	if (xpr_isnull(l)||xpr_isnull(r))
	    xpr_setnull(&d, CDATETYPE);
	else switch (r->type)
	{
	  case CINTTYPE:
	  case CDOUBLETYPE:
	    d.type=CDATETYPE;
	    d.val.intvalue=l->val.intvalue+xpr_toint(r, NULL);
	    break;
	  default:
	    dtaddinv_sqp(l, r, &d);
	}
	break;
      case CINVTYPE:
	if (inaddsub_sqp(o1, o2, &in1, &in2, &d) &&
	    (rc=inadd(&in1, &in2, d.val.interval)))
	    xpr_setnull(&d, CINVTYPE);
	break;
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (fgw_2decimal(o1, o2, &d) &&
	    (rc=decadd(dholder1, dholder2, d.val.decimal)))
	    xpr_setnull(&r, d.type);
	break;
      case CDOUBLETYPE:
      case CSTRINGTYPE:
	fgw_2double(o1, o2);
	fgw_setdouble(&d, fholder1+fholder2);
	break;
      case CINTTYPE:
	fgw_2int(o1, o2);
	fgw_setint(&d, iholder1+iholder2);
	break;
      default:
	xpr_setnull(&d, CINTTYPE);
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &d);
    return rc;
}

/*
** subtraction
*/
int sqt_sub(s)
fgw_stacktype *s;
{
    int d, rc=0;
    intrvl_t in1, in2;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    if (o1->type==CDTIMETYPE)
    {
	if (o2->type==CINVTYPE)
	    dtsubinv_sqp(o1, o2, &r);
	else
	    dtsub_sqp(o1, o2, &r);
    }
    else if (o1->type==CDATETYPE)
    {
	if (xpr_isnull(o1)||xpr_isnull(o2))
	    xpr_setnull(&r, CDATETYPE);
	else switch (o2->type)
	{
	  case CINTTYPE:
	  case CDOUBLETYPE:
	    r.type=CDATETYPE;
	    r.val.intvalue=o1->val.intvalue-xpr_toint(o2, NULL);
	    break;
	  case CINVTYPE:
	    dtsubinv_sqp(o1, o2, &r);
	    break;
	  case CDTIMETYPE:
	    dtsub_sqp(o1, o2, &r);
	    break;
	  default:
	    d=xpr_todate(o2, NULL);
	    r.type=CINTTYPE;
	    r.val.intvalue=o1->val.intvalue-d;
	}
    }
    else if (o1->type==CINVTYPE)
    {
	if (inaddsub_sqp(o1, o2, &in1, &in2, &r) &&
	    (rc=insub(&in1, &in2, r.val.interval)))
	    xpr_setnull(&r, CINVTYPE);
    }
    else switch (r.type=fgw_exprtype(o1->type, o2->type))
    {
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (fgw_2decimal(o1, o2, &r) &&
	    (rc=decsub(dholder1, dholder2, r.val.decimal)))
	    xpr_setnull(&r, r.type);
	break;
      case CSTRINGTYPE:
      case CDOUBLETYPE:
	fgw_2double(o1, o2);
	fgw_setdouble(&r, fholder1-fholder2);
	break;
      case CINTTYPE:
	fgw_2int(o1, o2);
	fgw_setint(&r, iholder1-iholder2);
	break;
      default:
	xpr_setnull(&r, CINTTYPE);
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** multiplication
*/
int sqt_mul(s)
fgw_stacktype *s;
{
    exprstack_t *l, r;
    exprstack_t *o1, *o2, d;
    intrvl_t *ip1, in1;
    int n1, n2, rc=0;
    double f;

    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    byfill(&d, sizeof(d), 0);
    switch (d.type=fgw_optype(o1, o2, &l, &r))
    {
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (fgw_2decimal(o1, o2, &d) &&
	    (rc=decmul(dholder1, dholder2, d.val.decimal)))
	    xpr_setnull(&d, d.type);
	break;
      case CDOUBLETYPE:
      case CSTRINGTYPE:
	fgw_2double(o1, o2);
	fgw_setdouble(&d, fholder1*fholder2);
	break;
      case CINTTYPE:
	fgw_2int(o1, o2);
	fgw_setint(&d, iholder1*iholder2);
	break;
      case CINVTYPE:
	ip1=xpr_toinv(l, &in1, -1, &n1);
	f=xpr_todouble(r, &n2);
	if (!(d.val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
	{
	    xpr_setnull(&d, CINVTYPE);
	    rc=RC_NOMEM;
	}
	else
	{
	    if (n1||n2)
		xpr_setnull(&d, CINVTYPE);
	    rc=invmuldbl(ip1, f, d.val.interval);
	}
	break;
      default:
	xpr_setnull(&d, CINTTYPE);
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &d);
    return rc;
}

/*
** division
*/
int sqt_div(s)
fgw_stacktype *s;
{
    exprstack_t *o1, *o2, r;
    int rc=0;

    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (o1->type==CINVTYPE)
    {
	int n1, n2;
	intrvl_t *ip1, *ip2, in2;
	double f;

	if (o2->type==CINTTYPE || o2->type==CDOUBLETYPE)
	{
	    ip1=xpr_toinv(o1, &in2, -1, &n1);
	    f=xpr_todouble(o2, &n2);
	    r.type=CINVTYPE;
	    if (!(r.val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
	    {
		xpr_setnull(&r, CINVTYPE);
		rc=RC_NOMEM;
	    }
	    else
	    {
		r.val.interval->in_qual=ip1->in_qual;
		if (n1||n2 || (rc=invdivdbl(ip1, f, r.val.interval)))
		    xpr_setnull(&r, CINVTYPE);
	    }
	}
	else
	{
	    ip1=xpr_toinv(o1, &in2, -1, &n1);
	    ip2=xpr_toinv(o2, &in2, -1, &n2);
	    r.type=CDOUBLETYPE;
	    if (n1||n2 || (rc=invdivinv(ip1, ip2, &(r.val.real))))
		xpr_setnull(&r, CDOUBLETYPE);
	}
    }
    else switch (r.type=fgw_exprtype(o1->type, o2->type))
    {
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (fgw_2decimal(o1, o2, &r) &&
	    (rc=decdiv(dholder1, dholder2, r.val.decimal)))
	    xpr_setnull(&r, r.type);
	break;
      case CSTRINGTYPE:
      case CDOUBLETYPE:
	fgw_2double(o1, o2);
/*
** avoid problems with null or 0 divisors...
*/
	if (nullind)
	    xpr_setnull(&r, CDOUBLETYPE);
	else if (fholder2==0)
	    rc=RC_DZERO;
	else
	    fgw_setdouble(&r, fholder1/fholder2);
	break;
      case CINTTYPE:
	fgw_2int(o1, o2);
	if (nullind)
	    xpr_setnull(&r, CINTTYPE);
	else if (iholder2==0)
	    rc=RC_DZERO;
	else
	    fgw_setint(&r, iholder1/iholder2);
	break;
      default:
	xpr_setnull(&r, CINTTYPE);
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** units
*/
int sqt_units(s)
fgw_stacktype *s;
{
    exprstack_t i, *o, r;
    int n, rc=0;

    byfill(&r, sizeof(r), 0);
    xpr_setnull(&r, CINVTYPE);
    o=(exprstack_t *) fgw_stackpop(s);
/*
**  we complicate things a bit to have units behave as in the engine
**  rather than an interval shorthand
*/
    i.type=CINTTYPE;
    i.val.intvalue=xpr_toint(o, NULL);
    r.type=CINVTYPE;
    if (!(r.val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
    {
	xpr_setnull(&r, CINVTYPE);
	rc=RC_NOMEM;
    }
    else
    {
	xpr_toinv(&i, r.val.interval, pstate->instrp->constant.val.intvalue,
		  &n);
	if (n)
	    xpr_setnull(&r, CINVTYPE);
    }
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** casts: integer
*/
int sqt_tointeger(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CINTTYPE);
    else
	r.val.intvalue=xpr_toint(o, NULL);
    r.type=CINTTYPE;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** casts: double
*/
int sqt_todouble(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CDOUBLETYPE);
    else
	r.val.real=xpr_todouble(o, NULL);
    r.type=CDOUBLETYPE;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** casts: decimal, money
*/
int sqt_todecimal(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;
    char *b;
    int rc=0;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, pstate->instrp->constant.type);
    else if (!(b=fgw_smalloc(sizeof(dec_t))))
	rc=RC_NOMEM;
    else
	r.val.decimal=xpr_todecimal(o, b, NULL);
    r.type=pstate->instrp->constant.type;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** casts: date
*/
int sqt_todate(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CDATETYPE);
    else
	r.val.intvalue=xpr_todate(o, NULL);
    r.type=CDATETYPE;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** casts: datetime
*/
int sqt_todatetime(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;
    char *b;
    int rc=0;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CDTIMETYPE);
    else if (!(b=fgw_smalloc(sizeof(dtime_t))))
	rc=RC_NOMEM;
    else
	r.val.datetime=xpr_todtime(o, b, pstate->instrp->constant.val.intvalue,
				   NULL);
    r.type=CDTIMETYPE;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** casts: interval
*/
int sqt_tointerval(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;
    char *b;
    int rc=0;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CINVTYPE);
    else if (!(b=fgw_smalloc(sizeof(intrvl_t))))
	rc=RC_NOMEM;
    else
	r.val.interval=xpr_toinv(o, b, pstate->instrp->constant.val.intvalue,
				 NULL);
    r.type=CINVTYPE;
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** casts: string
*/
int sqt_tostring(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;
    char *b;
    int rc=0;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CSTRINGTYPE);
    else if (o->type==CSTRINGTYPE)
    {
	r.type=o->type;
	r.val.string=o->val.string;
	o->val.string=NULL;
    }
    else
    {
	r.type=CSTRINGTYPE;
	if (!(b=fgw_smalloc(STRINGCONVSIZE)))
	    rc=RC_NOMEM;
	else
	    r.val.string=xpr_tostring(o, b, NULL);
    }
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** casts: byte
*/
int sqt_tobyte(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;
    int rc=0;

    o=(exprstack_t *) fgw_stackpop(s);
    byfill(&r, sizeof(r), 0);
    if (xpr_isnull(o))
        xpr_setnull(&r, CLOCATORTYPE);
    else
	rc=RC_NIMPL;		/* FIXME */
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** unary plus
*/
int sqt_plus(s)
fgw_stacktype *s;
{
    exprstack_t *o, r;

    byfill(&r, sizeof(r), 0);
    o=(exprstack_t *) fgw_stackpop(s);
    if (xpr_isnull(o))
	r=*o;
    else
	switch (o->type)
 	{
 	  case CSTRINGTYPE:
	    fgw_setdouble(&r, xpr_todouble(o, &nullind));
	    break;
 	  case CDECIMALTYPE:
 	  case CMONEYTYPE:
 	  case CDOUBLETYPE:
	  case CINTTYPE:
	  case CINVTYPE:
	    r=*o;
	    break;
/* FIXME datetime */
	  default:
	    xpr_setnull(&r, CINTTYPE);
	}
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** unary minus
*/
int sqt_minus(s)
fgw_stacktype *s;
{
    int rc=0;
    dec_t dec1;
    exprstack_t *o, r;

    byfill(&r, sizeof(r), 0);
    o=(exprstack_t *) fgw_stackpop(s);
    if (xpr_isnull(o))
	r=*o;
    else
	switch (o->type)
 	{
 	  case CSTRINGTYPE:
	    fgw_setdouble(&r, -xpr_todouble(o, &nullind));
	    break;
	  case CDECIMALTYPE:
	  case CMONEYTYPE:
	    rc=deccvlong(-1, &dec1);
	    r.type=o->type;
	    if (!(r.val.decimal=(dec_t *) fgw_smalloc(sizeof(dec_t))))
		rc=RC_NOMEM;
	    else
		decmul(o->val.decimal, &dec1, r.val.decimal);
	    break;
 	  case CDOUBLETYPE:
	    r.type=o->type;
	    r.val.real=-o->val.real;
	    break;
	  case CINTTYPE:
	    r.type=o->type;
	    r.val.intvalue=-o->val.intvalue;
	    break;
	  case CINVTYPE:
	    r.type=o->type;
	    if (!(r.val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
		rc=RC_NOMEM;
	    else
		invmuldbl(o->val.interval, -1.0, r.val.interval);
	    break;

/* FIXME: date, datetime */
	  default:
	    xpr_setnull(&r, r.type);
	}
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** in: member comparison
*/
int sqt_in(s)
fgw_stacktype *s;
{
    exprstack_t *m, *e, r;
    int t;

    byfill(&r, sizeof(r), 0);
    m=(exprstack_t *) fgw_stackpop(s);
    e=(exprstack_t *) fgw_stackpeek(s);
    if (xpr_isnull(e))
	xpr_setnull(&r, CINTTYPE);
    else
    {
	t=fgw_compare(e->type, e, m);
	if (!nullind && !t)
	{
	    r.type=CINTTYPE;
	    r.val.intvalue=1;
	}
	else 
	{
	    fgw_freetssstack(m);
	    return 0;
	}
    }
    fgw_freetssstack(m);
    fgw_freetssstack(e);
    fgw_stackdrop(s, 1);
    fgw_stackpush(s, &r);
    return sqt_jump(s);
}

/*
** in: last member comparison - test & cleanup
*/
int sqt_inend(s)
fgw_stacktype *s;
{
    exprstack_t *m, *e, r;
    int t;

    byfill(&r, sizeof(r), 0);
    m=(exprstack_t *) fgw_stackpop(s);
    e=(exprstack_t *) fgw_stackpop(s);
    if (xpr_isnull(e))
	xpr_setnull(&r, CINTTYPE);
    else
    {
	r.type=CINTTYPE;
	r.val.intvalue=0;

	t=fgw_compare(e->type, e, m);
	if (!nullind && !t)
	    r.val.intvalue=1;
    }
    fgw_freetssstack(m);
    fgw_freetssstack(e);
    fgw_stackpush(&pstate->exprlist, &r);
    return 0;
}

/*
** not in: member comparison
*/
int sqt_ni(s)
fgw_stacktype *s;
{
    exprstack_t *m, *e, r;
    int t;

    byfill(&r, sizeof(r), 0);
    m=(exprstack_t *) fgw_stackpop(s);
    e=(exprstack_t *) fgw_stackpeek(s);
    if (xpr_isnull(e))
	xpr_setnull(&r, CINTTYPE);
    else
    {
	t=fgw_compare(e->type, e, m);
/*
** a null in a NOT IN clause will yield NULL
** (NOT exp IN & exp NOT IN are semantically different. is this right?)
*/
	if (nullind)
	    xpr_setnull(&r, CINTTYPE);
	else if (!t)
	{
	    r.type=CINTTYPE;
	    r.val.intvalue=0;
	}
	else
	{
	    fgw_freetssstack(m);
	    return 0;
	}
    }
    fgw_freetssstack(m);
    fgw_freetssstack(e);
    fgw_stackdrop(s, 1);
    fgw_stackpush(s, &r);
    return sqt_jump(s);
}

/*
** not in: last member comparison - test & cleanup
*/
int sqt_niend(s)
fgw_stacktype *s;
{
    exprstack_t *m, *e, r;
    int t;

    byfill(&r, sizeof(r), 0);
    m=(exprstack_t *) fgw_stackpop(s);
    e=(exprstack_t *) fgw_stackpop(s);
    if (xpr_isnull(e))
	xpr_setnull(&r, CINTTYPE);
    else
    {
	r.type=CINTTYPE;
	r.val.intvalue=1;

	t=fgw_compare(e->type, e, m);
/*
** a null in a NOT IN clause will yield NULL
** (NOT exp IN & exp NOT IN are semantically different. is this right?)
*/
	if (nullind)
	    xpr_setnull(&r, CINTTYPE);
	else if (!t)
	    r.val.intvalue=0;
    }
    fgw_freetssstack(m);
    fgw_freetssstack(e);
    fgw_stackpush(&pstate->exprlist, &r);
    return 0;
}

/*
** between
*/
int sqt_between(s)
fgw_stacktype *s;
{
    int rl, rh;
    exprstack_t *e, *el, *eh, r;

    byfill(&r, sizeof(r), 0);
    eh=(exprstack_t *) fgw_stackpop(s);
    el=(exprstack_t *) fgw_stackpop(s);
    e=(exprstack_t *) fgw_stackpop(s);
    if (xpr_isnull(e))
	xpr_setnull(&r, CINTTYPE);
    else
    {
/*
** el needs to be smaller than eh, but that's ok the engine
** behaves the same way
*/
	rl=fgw_compare(e->type, e, el);
	if (nullind)
	    xpr_setnull(&r, CINTTYPE);
	else
	{
	    rh=fgw_compare(e->type, e, eh);
	    if (nullind)
		xpr_setnull(&r, CINTTYPE);
	    else if (pstate->instrp->constant.type==BETWEEN)
		fgw_setint(&r, rl>=0 && rh<=0);
	    else
		fgw_setint(&r, rl<0 || rh>0);
	}
    }
    fgw_freetssstack(e);
    fgw_freetssstack(el);
    fgw_freetssstack(eh);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** matches
*/
int sqt_matches(s)
fgw_stacktype *s;
{
    int t, rc=0;
    char *e, esc[STRINGCONVSIZE];
    exprstack_t *o1, *o2, *o3, r;

    byfill(&r, sizeof(r), 0);
    o3=(exprstack_t *) fgw_stackpop(s);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);

    fgw_2string(o1, o2);
    if (nullind)
	xpr_setnull(&r, CINTTYPE);
    else
    {
#ifdef I4GLVER	/* FIXME: implemented only if using 4gl */
	retquote(sholder1);
	retquote(sholder2);
 	e=xpr_tostring(o3, &esc, NULL);
/* FIXME: should I be testing for a null escape here? */
/* FIXME: using 4gl internals */
	_domatches((char) *e);
	popint(&t);
	if (pstate->instrp->constant.type==MATCHES)
	    fgw_setint(&r, t);
	else
	    fgw_setint(&r, !t);
#else
	xpr_setnull(&r, CINTTYPE);
	rc=RC_NIMPL;
#endif
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_freetssstack(o3);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** like
*/
int sqt_like(s)
fgw_stacktype *s;
{
    int t, rc=0;
    char *e, esc[STRINGCONVSIZE];
    exprstack_t *o1, *o2, *o3, r;

    byfill(&r, sizeof(r), 0);
    o3=(exprstack_t *) fgw_stackpop(s);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    fgw_2string(o1, o2);
    if (nullind)
	xpr_setnull(&r, CINTTYPE);
    else
    {
#ifdef I4GLVER	/* FIXME: implemented only if using 4gl */
	retquote(sholder1);
	retquote(sholder1);
	retquote(sholder2);
 	e=xpr_tostring(o3, &esc, NULL);
/* FIXME: should I be testing for a null escape here? */
/* FIXME: using 4gl internals */
	_dolike((char) *e);
	popint(&t);
	if (pstate->instrp->constant.type==LIKE)
	    fgw_setint(&r, t);
	else
	    fgw_setint(&r, !t);
#else
	xpr_setnull(&r, CINTTYPE);
	rc=RC_NIMPL;
#endif
    }
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_freetssstack(o3);
    fgw_stackpush(s, &r);
    return rc;
}

/*
** or
*/
int sqt_or(s)
fgw_stacktype *s;
{
    int b1, b2, n1, n2, t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    b1=xpr_toboolean(o1, &n1);
    b2=xpr_toboolean(o2, &n2);
    t=b1 || b2;
    nullind=(n1 && n2) || ((n1 || n2) && !(b1 || b2));
    fgw_setint(&r, t);
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** and
*/
int sqt_and(s)
fgw_stacktype *s;
{
    int b1, b2, n1, n2;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    b1=xpr_toboolean(o1, &n1);
    b2=xpr_toboolean(03, &n2);
    nullind=n1||n2;
    fgw_setint(&r, b1 && b2);
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** not
*/
int sqt_not(s)
fgw_stacktype *s;
{
    int b;
    exprstack_t *o, r;

    byfill(&r, sizeof(r), 0);
    o=(exprstack_t *) fgw_stackpop(s);
    b=xpr_toboolean(o, &nullind);
    fgw_setint(&r, !b);
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** is [not] null
*/
int sqt_isnull(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o, r;

    byfill(&r, sizeof(r), 0);
    o=(exprstack_t *) fgw_stackpop(s);
    nullind=0;
    t=xpr_isnull(o);
    if (pstate->instrp->constant.type==NULLVALUE)
	fgw_setint(&r, t);
    else
	fgw_setint(&r, !t);
    fgw_freetssstack(o);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** equal
*/
int sqt_eq(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, !t);
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** not equal
*/
int sqt_ne(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, (t!=0));
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** greater
*/
int sqt_gt(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, (t>0));
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** greater or equal
*/
int sqt_ge(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, (t>=0));
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** less than
*/
int sqt_lt(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, (t<0));
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** less than or equal
*/
int sqt_le(s)
fgw_stacktype *s;
{
    int t;
    exprstack_t *o1, *o2, r;

    byfill(&r, sizeof(r), 0);
    o2=(exprstack_t *) fgw_stackpop(s);
    o1=(exprstack_t *) fgw_stackpop(s);
    t=fgw_compare(fgw_exprtype(o1->type, o2->type), o1, o2);
    fgw_setint(&r, (t<=0));
    fgw_freetssstack(o1);
    fgw_freetssstack(o2);
    fgw_stackpush(s, &r);
    return 0;
}

/*
** known functions
**
** ascii
*/
static int ascii_sqp(s)
fgw_stacktype *s;
{
    int c, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
/* FIXME: not GLS aware */
    if (!(o.val.string=fgw_smalloc(1)))
	 return RC_NOMEM;
    else
    {
	o.type=CSTRINGTYPE;
	c=xpr_toint(i, &n);
	if (n)
	   xpr_setnull(&o, CSTRINGTYPE);
	else if (c<1 || c>255)
	   return RC_BFINV;
	else
	{
	    *o.val.string=(char) c;
	    *(o.val.string+1)='\0';
	}
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** clipped
*/
static int clipped_sqp(s)
fgw_stacktype *s;
{
    int n, l;
    exprstack_t *i, o;
    char *c, cbuf[STRINGCONVSIZE], *p;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    if (n)
	l=0;
    else if (l=stleng(c))
    {
	p=c+l-1;
	while (*p--==' ')
	    l--;
    }
    if (!(o.val.string=fgw_smalloc(l)))
	return RC_NOMEM;
    else
    {
	o.type=CSTRINGTYPE;
	if (n)
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	{
	    if (l)
		bycopy(c, o.val.string, l);
	    *(o.val.string+l)='\0';
	}
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** does actual padding
*/
static dopadding_sqp(cnt, ist, ost)
int cnt;
char *ist, *ost;
{
    int l;

    l=stleng(ist);
    while (cnt>0)
    {
	bycopy(ist, ost, cnt);
	cnt-=l;
	ost+=l;
    }
}

/*
** spaces
*/
static int spaces_sqp(s)
fgw_stacktype *s;
{
    int sp, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    sp=xpr_toint(i, &n);
    if (n)
	sp=1;
    if (sp<=0)
	return RC_BFINV;
    else if (!(o.val.string=(char *) fgw_smalloc(sp)))
	return RC_NOMEM;
    if (n)
	xpr_setnull(&o, CSTRINGTYPE);
    else
    {
	o.type=CSTRINGTYPE;
	dopadding_sqp(sp, " ", o.val.string);
	*(o.val.string+sp)='\0';
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sleep
*/
static int sleep_sqp(s)
fgw_stacktype *s;
{
    int t, n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    i=xpr_arglist(s, NULL);
    t=xpr_toint(i, &n);
    byfill(&o, sizeof(o), 0);
    o.type=CINTTYPE;
    if (n || t<1 || t>1000)
	xpr_setnull(&o, CINTTYPE);
    else
	o.val.intvalue=sleep(t);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** exec
*/
static int exec_sqp(s)
fgw_stacktype *s;
{
    int n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    else
    {
	c=xpr_tostring(i, &cbuf, &n);
/*
** a bit too overprotective, but only childs can exec
*/
	if (is_child)
	{
	    fgw_zapfd(0);
	    sql_zapstmt(0);
	    execl("/bin/sh", "sh", "-c", c, NULL);
	    pstate->oserr.sqlcode=errno;
	}
	else
	    return RC_CNUHR;
	o.type=CINTTYPE;
	o.val.intvalue=-1;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** fork
*/
static int dofork_sqp(s)
fgw_stacktype *s;
{
    int pid;

    pid=(int) fork();
/*
** parent branch
*/
    if (pid)
	pstate->oserr.sqlcode=errno;
/*
** child branch
*/
    else
    {
/*
** children do not have a default output and don't mess with the parent
** current output
*/
	pstate->def_fd=(fgw_fdesc *) -1;
	pstate->curr_fd=pstate->def_fd;
	sql_openfile(pstate->txtvar, pstate->def_fd);
	sql_flush(pstate->txtvar, 1);
	pstate->forkbase=pstate->control.count;
	fgw_zapfd(0);
	sql_zapstmt(-1);
	is_child=0x100;
    }
    return pid;
}

static int fork_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    if (!pstate->touch || risnull(CINTTYPE, (char *) &pstate->touch))
	return RC_NOFRK;
    o.type=CINTTYPE;
    o.val.intvalue=dofork_sqp(s);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** fopen
*/
static int fopen_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;
    fgw_fdesc *fd_p;

    byfill(&o, sizeof(o), 0);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    i=xpr_arglist(s, NULL);
    fgw_2string(i, i+1);
    if (fd_p=fgw_fileopen(sholder1, sholder2))
    {
	fd_p->fd_entry.signature=pstate->signature | SS_INTERNAL;
	o.type=CINTTYPE;
	o.val.intvalue=fd_p->fd_entry.int_id;
    }
    else
    {
	xpr_setnull(&o, CINTTYPE);
	pstate->oserr.sqlcode=errno;
	status=0;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** popen
*/
static int popen_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;
    fgw_fdesc *fd_p;

    byfill(&o, sizeof(o), 0);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    i=xpr_arglist(s, NULL);
    fgw_2string(i, i+1);
    if (fd_p=fgw_pipeopen(sholder1, sholder2))
    {
	fd_p->fd_entry.signature=pstate->signature | SS_INTERNAL;
	o.type=CINTTYPE;
	o.val.intvalue=fd_p->fd_entry.int_id;
    }
    else
    {
	xpr_setnull(&o, CINTTYPE);
	pstate->oserr.sqlcode=errno;
	status=0;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sclose
*/
static int sclose_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;
    fgw_fdesc *fd_p;

    byfill(&o, sizeof(o), 0);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    i=xpr_arglist(s, NULL);
    if (fd_p=fgw_findfd(xpr_toint(i, NULL), pstate->signature | SS_INTERNAL))
	childstatus=fgw_fdclose(fd_p);
    o.type=CINTTYPE;
    o.val.intvalue=status? -1: 0;
    pstate->oserr.sqlcode=status;
    status=0;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** getenv
*/
static int getenv_sqp(s)
fgw_stacktype *s;
{
    int n, l;
    char *e, ebuf[STRINGCONVSIZE], *v;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    l=0;
    i=xpr_arglist(s, NULL);
    e=xpr_tostring(i, &ebuf, &n);
    if (!n && (v=getenv(e)))
	l=stleng(v);
    if (!(o.val.string=fgw_smalloc(l)))
	return RC_NOMEM;
    else
    {
	o.type=CSTRINGTYPE;
	if (n)
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	{
	    if (l)
		bycopy(v, o.val.string, l);
	    *(o.val.string+l)='\0';
	}
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** wait
*/
static int wait_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    o.type=CINTTYPE;
    do
    {
        o.val.intvalue=wait(&childstatus);
    } while (o.val.intvalue==-1 && errno==EINTR);
    if (o.val.intvalue==-1)
        pstate->oserr.sqlcode=errno;
    else
        childstatus=childstatus>>8;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** waitpid
*/
static int dowaitpid_sqp(p)
int p;
{
    int r;

/* FIXME handle NULLs */
    do
    {
	r=waitpid(p, &childstatus, WUNTRACED);
    } while (r==-1 && errno==EINTR);
    if (r==-1)
        pstate->oserr.sqlcode=errno;
    else
        childstatus=childstatus>>8;
    return r;
}

static int waitpid_sqp(s)
fgw_stacktype *s;
{
    int pid, n1;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    if (pstate->parseroptions & (EXPRONLY|VARONLY|VASONLY))
	return RC_CNUHR;
    else
    {
	pid=xpr_toint(i, &n1);
	o.type=CINTTYPE;
	o.val.intvalue=dowaitpid_sqp(pid);
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** index
*/
static int index_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    fgw_2string(i, i+1);
    if (nullind)
	xpr_setnull(&o, CINTTYPE);
    else
    {
	o.type=CINTTYPE;
	o.val.intvalue=fgw_pos(sholder1, sholder2);
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** pad
*/
static int pad_sqp(s)
fgw_stacktype *s;
{
    int sp, n1, n2;
    char *ps, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    ps=xpr_tostring(i++, &cbuf, &n2);
    sp=xpr_toint(i, &n1);
    if (n1||n2)
	sp=1;
    else if (sp<=0)
	return RC_BFINV;
    else if (!(o.val.string=(char *) fgw_smalloc(sp)))
	return RC_NOMEM;
    if (n1||n2)
	xpr_setnull(&o, CSTRINGTYPE);
    else
    {
	o.type=CSTRINGTYPE;
	dopadding_sqp(sp, ps, o.val.string);
	*(o.val.string+sp)='\0';
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** random
*/
static int random_sqp(s)
fgw_stacktype *s;
{
    int newseed, top, p, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, &p);
    o.type=CINTTYPE;
    switch (p)
    {
      case 2:
	newseed=xpr_toint(i+1, &n);
	if (n)
	    return RC_BFINV;	
	else
	    srand48(newseed);
      case 1:
	top=xpr_toint(i, &n);
	if (n)
	    xpr_setnull(&o, CINTTYPE);
	else
	    o.val.intvalue=lrand48() % top;
	break;
      default:
	return RC_WACNT;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** current
*/
static int current_sqp(s)
fgw_stacktype *s;
{
    int q;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    if ((q=i->val.intvalue)<0)
	q=TU_DTENCODE(TU_YEAR, TU_SECOND);
    o.type=CDTIMETYPE;
    if (!(o.val.datetime=(dtime_t *) fgw_smalloc(sizeof(dtime_t))))
	return RC_NOMEM;
    else
    {
	o.val.datetime->dt_qual=q;
	dtcurrent(o.val.datetime);
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** today
*/
static int today_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CDATETYPE;
    rtoday(&o.val.intvalue);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** user
*/
static int user_sqp(s)
fgw_stacktype *s;
{
    struct passwd *p;
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CSTRINGTYPE;
    if (p=getpwuid(getuid()))
    {
	if (o.val.string=fgw_smalloc(strlen(p->pw_name)))
	    stcopy(p->pw_name, o.val.string);
	else
	    return RC_NOMEM;
    }
    else
    {
	if (o.val.string=fgw_smalloc(1))
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	    return RC_NOMEM;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** decode
*/
static int decode_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, *w, o;
    int p, c;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, &p);
    xpr_setnull(&o, CINTTYPE);
    w=i+1;
    c=p-1;
    while (c)
    {
	int r;

	if (c>1)
	{
	    r=fgw_compare(i->type, i, w);
	    w++;
	    c--;
	    if (r)
	    {
		w++;
		c--;
		continue;
	    }
	}
	o=*w;
	fgw_setint(w, 0);		/* hack: avoid freeing strings */
	break;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** nvl
*/
static int nvl_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    if (xpr_isnull(i))
        i++;
    o=*i;
    fgw_setint(i, 0);		/* hack: avoid freeing strings */
    xpr_pushresult(s, &o);
    return 0;
}

/*
** abs
*/
static int abs_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=fabs(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** mod
*/
static int mod_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    fgw_2int(i, i+1);
    o.type=CINTTYPE;
    if (nullind)
	xpr_setnull(&o, CINTTYPE);
    else if (iholder2==0)
	return RC_BFINV;
    else
	o.val.intvalue=iholder1-(iholder1/iholder2)*iholder2;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** pow
*/
static int pow_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    fgw_2double(i, i+1);
    o.type=CDOUBLETYPE;
    if (nullind)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=pow(fholder1, fholder2);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** root
*/
static int root_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    fgw_2double(i, i+1);
    o.type=CDOUBLETYPE;
    if (nullind)
	xpr_setnull(&o, CDOUBLETYPE);
    else if (fholder2==0.0)
	return RC_BFINV;
    else
	o.val.real=pow(fholder1, 1.0/fholder2);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** does actual rounding
*/
static int fgw_round(s, r)
fgw_stacktype *s;
double r;
{
    double f;
    int k, n1, n2, p;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
/*
** check args & convert
*/
    i=xpr_arglist(s, &p);
    f=xpr_todouble(i, &n1);
    if (p>2)
	return RC_WACNT;
    else
    {
	if (p==2)
	    k=xpr_toint(i+1, &n2);
	else
	{
	    k=0;
	    n2=0;
	}
	o.type=CDOUBLETYPE;
	if (n1||n2)
	    xpr_setnull(&o, CDOUBLETYPE);
	else
	{
	    double d;

	    d=pow(10.0, -k);
	    if (f>0.0)
		o.val.real=floor((f/d)+r)*d;
	    else
		o.val.real=floor((f/d)-r)*d;
	}
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** round
*/
static int round_sqp(s)
fgw_stacktype *s;
{
    return fgw_round(s, 0.5);
}

/*
** sqrt
*/
static int sqrt_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=sqrt(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** trunc
*/
static int trunc_sqp(s)
fgw_stacktype *s;
{
    return fgw_round(s, 0.0);
}

/*
** dbinfo
*/
static int dbinfo_sqp(s)
fgw_stacktype *s;
{
    int n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
/* FIXME: don't check for GLS overruns */
    rdownshift(c);
    o.type=CINTTYPE;
    if (n)
	return RC_IDBIF;
    else if (!strcmp(c, "sqlca.sqlerrd1"))
	o.val.intvalue=pstate->ca.sqlerrd1;
    else if (!strcmp(c, "sqlca.sqlerrd2"))
	o.val.intvalue=pstate->ca.sqlerrd2;
    else if (!strcmp(c, "sqlca.sqlcode"))
	o.val.intvalue=SQ_TOSQLCODE(pstate->ca.sqlcode);
    else if (!strcmp(c, "errno"))
	o.val.intvalue=pstate->oserr.sqlcode;
    else if (!strcmp(c, "$?"))
	o.val.intvalue=childstatus;
    else
	return RC_IDBIF;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sqlcode
*/
static int sqlcode_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CINTTYPE;
    o.val.intvalue=SQ_TOSQLCODE(pstate->ca.sqlcode);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sqlerrd1
*/
static int sqlerrd1_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CINTTYPE;
    o.val.intvalue=pstate->ca.sqlerrd1;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sqlerrd2
*/
static int sqlerrd2_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CINTTYPE;
    o.val.intvalue=pstate->ca.sqlerrd2;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** errno
*/
static int errno_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;

    byfill(&o, sizeof(o), 0);
    o.type=CINTTYPE;
    o.val.intvalue=pstate->oserr.sqlcode;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** exp
*/
static int exp_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=exp(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** log10
*/
static int log10_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else if (f<=0.0)
	return RC_BFINV;
    else
	o.val.real=log10(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** logn
*/
static int logn_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else if (f<=0.0)
	return RC_BFINV;
    else
	o.val.real=log(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** hex
*/
static int hex_sqp(s)
fgw_stacktype *s;
{
    int k, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    if (!(o.val.string=fgw_smalloc(11)))
	return RC_NOMEM;
    else
    {
	k=xpr_toint(i, &n);
	o.type=CSTRINGTYPE;
	if (n)
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	    sprintf(o.val.string, "0x%x", k);
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** char_length
*/
static int charlength_sqp(s)
fgw_stacktype *s;
{
    char *c, cbuf[STRINGCONVSIZE];
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    o.type=CINTTYPE;
    if (n)
	o.val.intvalue=0;
    else
	o.val.intvalue=stleng(c);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** length
*/
static int length_sqp(s)
fgw_stacktype *s;
{
    char *c, *p, cbuf[STRINGCONVSIZE];
    int l, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    o.type=CINTTYPE;
    if (n || !(l=stleng(c)))
	o.val.intvalue=0;
    else
    {
	p=c+l-1;
	while (l && *p--==' ')
	    l--;
	o.val.intvalue=l;
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** datetime
*/
static int datetime_sqp(s)
fgw_stacktype *s;
{
    int n1, n2, q, pc, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, &pc);
    pc--;
    if ((q=(i+pc)->val.intvalue)<0)
	q=TU_DTENCODE(TU_YEAR, TU_SECOND);
    o.type=CDTIMETYPE;
    if (!(o.val.datetime=(dtime_t *) fgw_smalloc(sizeof(dtime_t))))
	return RC_NOMEM;
#ifdef HAS_DTFMT
    if (pc==2)
    {
	o.val.datetime->dt_qual=q;
	fgw_2string(i, i+1);
	r=dtcvfmtasc(sholder1, sholder2, o.val.datetime);
    }
    else if (pc>2)
	return RC_WACNT;
    else
#endif
    {
	(void) xpr_todtime(i, o.val.datetime, q, &n1);
	if (n1)
	    xpr_setnull(&o, CDTIMETYPE);
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** interval
*/
static int interval_sqp(s)
fgw_stacktype *s;
{
    int n1, n2, q, pc, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, &pc);
    pc--;
    if ((q=(i+pc)->val.intvalue)<0)
	q=TU_IENCODE(5, TU_DAY, TU_F5);
    else
	q=TU_IENCODE(5, TU_START(q), TU_END(q));
    o.type=CINVTYPE;
    if (!(o.val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
	return RC_NOMEM;
#ifdef HAS_DTFMT
    if (pc==2)
    {
	o.val.interval->in_qual=q;
	fgw_2string(i, i+1);
	r=incvfmtasc(sholder1, sholder2, o.val.interval);
    }
    else if (pc>2)
	return RC_WACNT;
    else
#endif
    {
	(void) xpr_toinv(i, o.val.interval, q, &n1);
	if (n1)
	    xpr_setnull(&o, CINVTYPE);
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** date
*/
static int date_sqp(s)
fgw_stacktype *s;
{
    int n1, n2, p, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, &p);
    o.type=CDATETYPE;
    switch(p)
    {
      case 1:
	o.val.intvalue=xpr_todate(i, &n1);
	if (n1)
	    xpr_setnull(&o, CDATETYPE);
	break;
      case 2:
	fgw_2string(i, i+1);
	r=rdefmtdate(&o.val.intvalue, sholder2, sholder1);
	break;
      default:
	return RC_WACNT;
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** day
*/
static int day_sqp(s)
fgw_stacktype *s;
{
    short mdy[3];
    int d, n, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    d=xpr_todate(i, &n);
    if (n)
	xpr_setnull(&o, CINTTYPE);
    else
    {
	o.type=CINTTYPE;
	r=rjulmdy(d, mdy);
	o.val.intvalue=mdy[1];
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** month
*/
static int month_sqp(s)
fgw_stacktype *s;
{
    short mdy[3];
    int d, n, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    d=xpr_todate(i, &n);
    if (n)
	xpr_setnull(&o, CINTTYPE);
    else
    {
	o.type=CINTTYPE;
	r=rjulmdy(d, mdy);
	o.val.intvalue=mdy[0];
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** year
*/
static int year_sqp(s)
fgw_stacktype *s;
{
    short mdy[3];
    int d, n, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    d=xpr_todate(i, &n);
    if (n)
	xpr_setnull(&o, CINTTYPE);
    else
    {
	o.type=CINTTYPE;
	r=rjulmdy(d, mdy);
	o.val.intvalue=mdy[2];
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** weekday
*/
static int weekday_sqp(s)
fgw_stacktype *s;
{
    int d, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    d=xpr_todate(i, &n);
    if (n)
	xpr_setnull(&o, CINTTYPE);
    else
    {
	o.type=CINTTYPE;
	o.val.intvalue=rdayofweek(d);
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** mdy
*/
static int mdy_sqp(s)
fgw_stacktype *s;
{
    short mdy[3];
    int c, d, n, r=0;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    for (c=0; c<3; c++, i++)
    {
	d=xpr_toint(i, &n);
	if (n)
	{
	    xpr_setnull(&o, CDATETYPE);
	    break;
	}
	mdy[c]=d;
    }
    o.type=CDATETYPE;
    r=rmdyjul(mdy, &o.val.intvalue);
    xpr_pushresult(s, &o);
    return r;
}

/*
** cos
*/
static int cos_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=cos(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** sin
*/
static int sin_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=sin(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** tan
*/
static int tan_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=tan(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** acos
*/
static int acos_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
/* if not in [-1..1] will return nan on most systems */
	o.val.real=acos(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** asin
*/
static int asin_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else

/* if not in [-1..1] will return nan on most systems */
	o.val.real=asin(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** atan
*/
static int atan_sqp(s)
fgw_stacktype *s;
{
    double f;
    int n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    f=xpr_todouble(i, &n);
    o.type=CDOUBLETYPE;
    if (n)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=atan(f);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** atan2
*/
static int atan2_sqp(s)
fgw_stacktype *s;
{
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    fgw_2double(i, i+1);
    o.type=CDOUBLETYPE;
    if (nullind)
	xpr_setnull(&o, CDOUBLETYPE);
    else
	o.val.real=atan2(fholder1, fholder2);
    xpr_pushresult(s, &o);
    return 0;
}

/*
** substr
*/
static int substr_sqp(s)
fgw_stacktype *s;
{
    int l, n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    o.type=CSTRINGTYPE;
    c=xpr_tostring(i, &cbuf, &n);
    fgw_2int(i+1, i+2);
    if (n||nullind)
    {
	if (!(o.val.string=fgw_smalloc(0)))
	    return RC_NOMEM;
	xpr_setnull(&o, CSTRINGTYPE);
	goto end;
    }
/*
** can't have a negative length
*/
    if (iholder2<1)
	return RC_BFINV;
/*
**  if start is negative, we count from the tail
*/
    l=stleng(c);
    if (iholder1<0)
	iholder1=l+iholder1;
    else if (iholder1)
	iholder1--;
/*
** can't have a negative start
*/
    if (iholder1<0)
	return RC_BFINV;
/*
** and avoid stupid segvs
*/
    if (iholder1+iholder2>l)
	iholder2=l-iholder1;
    if (!(o.val.string=fgw_smalloc(iholder2+1)))
	return RC_NOMEM;
    if (iholder1>l)
	*o.val.string='\0';
    else
    {
	bycopy(c+iholder1, o.val.string, iholder2);
	*(o.val.string+iholder2)='\0';
    }
end:
    xpr_pushresult(s, &o);
    return 0;
}

/*
** replace
*/
static int replace_sqp(s)
fgw_stacktype *s;
{
    int pc, n, ni, idx, st, l, fl, tl, ol, il;
    exprstack_t *p;
    char *ob;
    char *sb, sbuf[STRINGCONVSIZE];
    char *fb, fbuf[STRINGCONVSIZE];
    char *tb, tbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
/*
** sort out parms:
*/
    i=xpr_arglist(s, &pc);
    if (pc<2 || pc>5)
	return RC_WACNT;
/*
** original string
*/
    sb=xpr_tostring(i, &sbuf, &n);
    if (n)
	ol=0;
    else
	ol=stleng(sb);
/*
** from string
*/
    fb=xpr_tostring(i+1, &fbuf, &ni);
    if (ni)
	fl=0;
    else
	fl=stleng(fb);
    n|=ni;
/*
** optional to string
*/
    if (pc>2)
    {
	tb=xpr_tostring(i+2, &tbuf, &ni);
	if (ni)
	    tl=0;
	else
	    tl=stleng(tb);
/*	n|=ni; */	/* we allow removal of substrings */
    }
    else
    {
	tb=(char *) &tbuf;
	*tb='\0';
	tl=0;
    }
/*
** optional start
*/
    if (pc>3)
    {
	st=xpr_toint(i+3, &ni);
	n|=ni;
	if (st<0)
	   st=ol+st;
	else if (st)
	    st--;
    }
    else
	st=0;
/*
** optional length
*/
    if (pc>4)
    {
	il=xpr_toint(i+4, &ni);
	n|=ni;
    }
    else
	il=ol;
/*
** allocate memory
*/
    o.type=CSTRINGTYPE;
    if (!(o.val.string=fgw_smalloc(ol)))
	return RC_NOMEM;
/*
** & return null if any parm null
*/
    if (n)
	xpr_setnull(&o, CSTRINGTYPE);
/*
** wrong parms
*/
    else if (il<1 || st<0)
	return RC_BFINV;
/*
** empty from string, nothing to change
*/
    else if (!*fb)
	stcopy(sb, o.val.string);
    else
    {
	l=0;
	ob=o.val.string;
	if (st)
	{
	    bycopy(sb, ob, st);
	    sb+=st;
	    ob+=st;
	    il-=st;
	}
/*
** scan input string
*/
	for (;;)
	{
/*
** search next instance of 'from' text
*/
	    if (!(idx=fgw_pos(sb, fb)) || (idx--)>il)
	    {
/*
** not there or beyond limit
*/
		stcopy(sb, ob);
		goto end;
	    }
	    if (l+il+tl-fl>ol)
/*
** output buffer doesn't fit, resize
*/
	    	if (ob=fgw_smalloc(l+il+tl-fl))
		{
		    bycopy(o.val.string, ob, l);
		    fgw_sfree(o.val.string);
		    o.val.string=ob;
		    ob+=l;
		}
		else
		    return RC_NOMEM;
/*
** copy and adjust pointers
*/
	    if (idx)
		bycopy(sb, ob, idx);
	    ob+=idx;
	    if (tl)
		bycopy(tb, ob, tl);
	    l+=tl+idx;
	    ob+=tl;
	    sb+=idx+fl;
	    il-=(idx+fl);
	}
    }
end:
    xpr_pushresult(s, &o);
    return 0;
}

/*
** common bit of lpad & rpad
*/
static int dorlpad_sqp(s, o, c, cbuf, p, pbuf, l , il, pc)
fgw_stacktype *s;
exprstack_t *o;
char **c, *cbuf, **p, *pbuf;
int *l, *il, *pc;
{
    exprstack_t *i;
    int n1, n2, n3;

    byfill(o, sizeof(exprstack_t), 0);
    i=xpr_arglist(s, pc);
    if (*pc!=2 && *pc!=3)
	return RC_WACNT;
    else
    {
	o->type=CSTRINGTYPE;
	*c=xpr_tostring(i, cbuf, &n1);
	*l=xpr_toint(i+1, &n2);
	if (*pc==3)
	    *p=xpr_tostring(i+2, pbuf, &n3);
	else
	{
	    *p=" ";
	    n3=0;
	}
	if (n2)
	   *l=1;
	if (!(o->val.string=fgw_smalloc(*l)))
	    return RC_NOMEM;
	else if (n1 || n2 || n3)
	    xpr_setnull(&o, CSTRINGTYPE);
	else if (*l<=(*il=stleng(*c)))
	{
	    bycopy(*c, o->val.string, *l);
	    *(o->val.string+*l)='\0';
	}
    }
    return 0;
}

/*
** lpad
*/
static int lpad_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;
    char *c, cbuf[STRINGCONVSIZE], *p, pbuf[STRINGCONVSIZE];
    int l, il, pc, r;

    byfill(&o, sizeof(o), 0);
    r=dorlpad_sqp(s, &o, &c, &cbuf, &p, &pbuf, &l , &il, &pc);
    if (l>il && !r)
    {
	dopadding_sqp(l-il, p, o.val.string);
	bycopy(c, o.val.string+l-il, il);
	*(o.val.string+l)='\0';
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** rpad
*/
static int rpad_sqp(s)
fgw_stacktype *s;
{
    exprstack_t o;
    char *c, cbuf[STRINGCONVSIZE], *p, pbuf[STRINGCONVSIZE];
    int l, il, pc, r;

    r=dorlpad_sqp(s, &o, &c, &cbuf, &p, &pbuf, &l , &il, &pc);
    if (l>il && !r)
    {
	bycopy(c, o.val.string, il);
	dopadding_sqp(l-il, p, o.val.string+il);
	*(o.val.string+l)='\0';
    }
    xpr_pushresult(s, &o);
    return r;
}

/*
** upper
*/
static int upper_sqp(s)
fgw_stacktype *s;
{
    int n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    if (o.val.string=fgw_smalloc(strlen(c)*2))
    {
	o.type=CSTRINGTYPE;
	if (n)
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	{
	    stcopy(c, o.val.string);
	    rupshift(o.val.string);
	}
    }
    else
	return RC_NOMEM;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** lower
*/
static int lower_sqp(s)
fgw_stacktype *s;
{
    int n;
    char *c, cbuf[STRINGCONVSIZE];
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    if (o.val.string=fgw_smalloc(strlen(c)*2))
    {
	o.type=CSTRINGTYPE;
	if (n)
	    xpr_setnull(&o, CSTRINGTYPE);
	else
	{
	    stcopy(c, o.val.string);
	    rdownshift(o.val.string);
	}
    }
    else
	return RC_NOMEM;
    xpr_pushresult(s, &o);
    return 0;
}

/*
** initcap
*/
static int initcap_sqp(s)
fgw_stacktype *s;
{
    char *c, *ip, *op, cbuf[STRINGCONVSIZE];
    int notaletter, n;
    exprstack_t *i, o;

    byfill(&o, sizeof(o), 0);
    i=xpr_arglist(s, NULL);
    c=xpr_tostring(i, &cbuf, &n);
    if (n)
	o.val.intvalue=0;
    else if (!(o.val.string=fgw_smalloc(stleng(c))))
	return RC_NOMEM;
    else
    {
	o.type=CSTRINGTYPE;
	ip=c;
	op=o.val.string;
	notaletter=1;
/* FIXME: not GLS aware */
	for (;;)
	    if (*ip>='a' && *ip<='z' && notaletter)
	    {
		*op++=toupper(*ip++);
		notaletter=0;
	    }
	    else
	    {
		notaletter=(*ip<'A' || (*ip>'Z' && *ip<'a') || *ip>'z');
		if (!(*op++=*ip++))
		    break;
	    }
    }
    xpr_pushresult(s, &o);
    return 0;
}

/*
** scanner & parser hacks
**
** reserved words list
*/
static tokenlist_t tokenlist[]=
{
    "quit", NULL, QUIT, 0, 0, NULL,

    "for", NULL, FOR, 0, 0, NULL,
    "foreach", NULL, FOREACH, 0, 0, NULL,
    "while", NULL, WHILE, 0, 0, NULL,
    "clone", NULL, CLONE, 0, 0, NULL,
    "parent", NULL, PARENT, 0, 0, NULL,
    "if", NULL, IF, 0, 0, NULL,
    "elif", NULL, ELIF, 0, 0, NULL,
    "else", NULL, ELSE, 0, 0, NULL,
    "then", NULL, THEN, 0, 0, NULL,
    "fi", NULL, FI, 0, 0, NULL,
    "done", NULL, DONE, 0, 0, NULL,
    "continue", NULL, CONTINUE, 0, 0, NULL,
    "break", NULL, BREAK, 0, 0, NULL,
    "exit", NULL, EXIT, 0, 0, NULL,

    "display", NULL, DISPLAY, 0, 0, NULL,
    "let", NULL, LET, 0, 0, NULL,
    "dispose", NULL, DISPOSE, 0, 0, NULL,
    "invoke", NULL, INVOKE, 0, 0, NULL,

    "pipe", NULL, PIPE, 0, 0, NULL,
    "append", NULL, APPEND, 0, 0, NULL,
    "output", NULL, OUTPUT, 0, 0, NULL,
    "write", NULL, WRITE, 0, 0, NULL,
    "read", NULL, READ, 0, 0, NULL,
    "input", NULL, INPUT, 0, 0, NULL,

    "whenever", NULL, WHENEVER, 0, 0, NULL,
    "load", NULL, LOAD, 0, 0, NULL,
    "unload", NULL, UNLOAD, 0, 0, NULL,
    "select", NULL, SELECT, 0, 0, NULL,
    "insert", NULL, INSERT, 0, 0, NULL,
    "delete", NULL, DELETE, 0, 0, NULL,
    "update", NULL, UPDATE, 0, 0, NULL,
    "execute", NULL, EXECUTE, 0, 0, NULL,
    "call", NULL, CALL, 0, 0, NULL,
    "create", NULL, CREATE, 0, 0, NULL,
    "end", NULL, END, 0, 0, NULL,
    "prepare", NULL, PREPARE, 0, 0, NULL,
    "free", NULL, FREE, 0, 0, NULL,

    "connect", NULL, CONNECT, 0, 0, NULL,
    "disconnect", NULL, DISCONNECT, 0, 0, NULL,
    "set", NULL, SET, 0, 0, NULL,
    "connection", NULL, CONNECTION, 0, 0, NULL,

    "begin", NULL, BEGIN, 0, 0, NULL,
    "immediate", NULL, IMMEDIATE, 0, 0, NULL,
    "compound", NULL, COMPOUND, 0, 0, NULL,

    "error", NULL, ERROR, 0, 0, NULL,
    "log", NULL, LOG, 0, 0, NULL,
    "stop", NULL, STOP, 0, 0, NULL,
    "procedure", NULL, PROCEDURE, 0, 0, NULL,
    "function", NULL, FUNCTION, 0, 0, NULL,
    "cursor", NULL, CURSOR, 0, 0, NULL,
    "with", NULL, WITH, 0, 0, NULL,
    "hold", NULL, HOLD, 0, 0, NULL,
    "as", NULL, AS, 0, 0, NULL,
    "source", NULL, SOURCE, 0, 0, NULL,
    "default", NULL, DEFAULT, 0, 0, NULL,

    "plain", NULL, PLAIN, 0, 0, NULL,
    "html", NULL, HTML, 0, 0, NULL,
    "width", NULL, WIDTH, 0, 0, NULL,

    "returning", NULL, RETURNING, 0, 0, NULL,

    "in", NULL, IN, 0, 0, NULL,
    "aggregate", NULL, AGGREGATE, 0, 0, NULL,
    "into", NULL, INTO, 0, 0, NULL,
    "using", NULL, USING, 0, 0, NULL,
    "format", NULL, FORMAT, 0, 0, NULL,
    "brief", NULL, BRIEF, 0, 0, NULL,
    "vertical", NULL, VERTICAL, 0, 0, NULL,
    "full", NULL, FULL, 0, 0, NULL,
    "delimited", NULL, DELIMITED, 0, 0, NULL,
    "binary", NULL, BINARY, 0, 0, NULL,
    "headers", NULL, HEADERS, 0, 0, NULL,
    "pattern", NULL, PATTERN, 0, 0, NULL,
    "from", NULL, FROM, 0, 0, NULL,
    "to", NULL, TO, 0, 0, NULL,
    "by", NULL, BY, 0, 0, NULL,
    "delimiter", NULL, DELIMITER, 0, 0, NULL,

    "temp", NULL, TEMP, 0, 0, NULL,
    "scratch", NULL, SCRATCH, 0, 0, NULL,
    "external", NULL, EXTERNAL, 0, 0, NULL,

    "integer", NULL, TYPEINT, 0, 0, NULL,
    "int", NULL, TYPEINT, 0, 0, NULL,
    "float", NULL, TYPEFLOAT, 0, 0, NULL,
    "decimal", NULL, TYPEDEC, 0, 0, NULL,
    "dec", NULL, TYPEDEC, 0, 0, NULL,
    "money", NULL, TYPEMONEY, 0, 0, NULL,
    "string", NULL, TYPESTRING, 0, 0, NULL,
    "byte", NULL, TYPEBYTE, 0, 0, NULL,

    "and", NULL, AND, 0, 0, NULL,
    "or", NULL, OR, 0, 0, NULL,
    "not", NULL, NOT, 0, 0, NULL,
    "is", NULL, IS, 0, 0, NULL,
    "case", NULL, CASE, 0, 0, NULL,
    "when", NULL, WHEN, 0, 0, NULL,
    "then", NULL, THEN, 0, 0, NULL,
    "null", NULL, NULLVALUE, 0, 0, NULL,
    "between", NULL, BETWEEN, 0, 0, NULL,
    "matches", NULL, MATCHES, 0, 0, NULL,
    "like", NULL, LIKE, 0, 0, NULL,
    "escape", NULL, ESCAPE, 0, 0, NULL,
    "units", NULL, UNITS, 0, 0, NULL,
    "hour", NULL, HOUR, 0, 0, NULL,
    "minute", NULL, MINUTE, 0, 0, NULL,
    "second", NULL, SECOND, 0, 0, NULL,
    "fraction", NULL, FRACTION, 0, 0, NULL,

    "column", NULL, COLUMN, 0, 0, NULL,

    "ascii", ascii_sqp, FNCT, 0, 1, NULL,
    "clipped", clipped_sqp, PFIXFNCT, 0, 1, NULL,
    "spaces", spaces_sqp, PFIXFNCT, 0, 1, NULL,
    "picture", NULL, PICTURE, 0, 0, NULL,

    "sleep", sleep_sqp, FNCT, 0, 1, NULL,
    "exec", exec_sqp, FNCT, 0, 1, NULL,
    "fork", fork_sqp, FNCT, 0, 0, NULL,
/*    "wait", wait_sqp, FNCT, 0, 0, NULL, */
    "wait", NULL, WAIT, 0, 0, NULL,
    "waitpid", waitpid_sqp, FNCT, 0, 1, NULL,
    "fopen", fopen_sqp, FNCT, 0, 2, NULL,
    "popen", popen_sqp, FNCT, 0, 2, NULL,
    "sclose", sclose_sqp, FNCT, 0, 1, NULL,
    "getenv", getenv_sqp, FNCT, 0, 1, NULL,

    "index", index_sqp, FNCT, 0, 2, NULL,
    "pad", pad_sqp, FNCT, 0, 2, NULL,
    "random", random_sqp, FNCT, 0, -1, NULL,

    "current", current_sqp, FNDN, 0, 0, NULL,
    "today", today_sqp, FNCT, 0, 0, NULL,
    "user", NULL, USER, 0, 0, NULL,		/* damn connect statement */
/*    "user", user_sqp, FCNT, 0, 0, NULL, */

/* dbservername */
/* sitename */

    "decode", decode_sqp, FNCT, 0, -1, NULL,
    "nvl", nvl_sqp, FNCT, 0, 2, NULL,

    "abs", abs_sqp, FNCT, 0, 1, NULL,
    "mod", mod_sqp, FNCT, 0, 2, NULL,
    "pow", pow_sqp, FNCT, 0, 2, NULL,
    "root", root_sqp, FNCT, 0, 2, NULL,
    "round", round_sqp, FNCT, 0, -1, NULL,
    "sqrt", sqrt_sqp, FNCT, 0, 1, NULL,
    "trunc", trunc_sqp, FNCT, 0, -1, NULL,

    "dbinfo", dbinfo_sqp, FNCT, 0, 1, NULL,
    "sqlcode", sqlcode_sqp, FNCT, 0, 0, NULL,
    "sqlerrd1", sqlerrd1_sqp, FNCT, 0, 0, NULL,
    "sqlerrd2", sqlerrd2_sqp, FNCT, 0, 0, NULL,
    "errno", errno_sqp, FNCT, 0, 0, NULL,

    "exp", exp_sqp, FNCT, 0, 1, NULL,
    "log10", log10_sqp, FNCT, 0, 1, NULL,
    "logn", logn_sqp, FNCT, 0, 1, NULL,
    "hex", hex_sqp, FNCT, 0, 1, NULL,

    "char_length", charlength_sqp, FNCT, 0, 1, NULL,
    "character_length", charlength_sqp, FNCT, 0, 1, NULL,
    "length", length_sqp, FNCT, 0, 1, NULL,
/* octet_length e */

#ifdef HAS_DTFMT
    "datetime", datetime_sqp, FNDP, TYPEDTIME, -1, NULL,
    "interval", interval_sqp, FNDP, TYPEINTVL, -1, NULL,
#else
    "datetime", datetime_sqp, FNDP, TYPEDTIME, 1, NULL,
    "interval", interval_sqp, FNDP, TYPEINTVL, 1, NULL,
#endif
    "date", date_sqp, FNCT, TYPEDATE, -1, NULL,
    "day", day_sqp, FNCT, DAY, 1, NULL,
    "month", month_sqp, FNCT, MONTH, 1, NULL,
    "year", year_sqp, FNCT, YEAR, 1, NULL,
    "weekday", weekday_sqp, FNCT, 0, 1, NULL,
    "mdy", mdy_sqp, FNCT, 0, 3, NULL,
/* extend e / f to l */
/* to_char e /fmt */
/* to_date e /fmt */

    "cos", cos_sqp, FNCT, 0, 1, NULL,
    "sin", sin_sqp, FNCT, 0, 1, NULL,
    "tan", tan_sqp, FNCT, 0, 1, NULL,
    "acos", acos_sqp, FNCT, 0, 1, NULL,
    "asin", asin_sqp, FNCT, 0, 1, NULL,
    "atan", atan_sqp, FNCT, 0, 1, NULL,
    "atan2", atan2_sqp, FNCT, 0, 2, NULL,

/* trim leading/trailing/both e from e */
/* substring e from start for length */
    "substr", substr_sqp, FNCT, 0, 3, NULL,
    "replace", replace_sqp, FNCT, 0, -1, NULL,
    "lpad", lpad_sqp, FNCT, 0, -1, NULL,
    "rpad", rpad_sqp, FNCT, 0, -1, NULL,

    "lower", lower_sqp, FNCT, 0, 1, NULL,
    "upper", upper_sqp, FNCT, 0, 1, NULL,
    "initcap", initcap_sqp, FNCT, 0, 1, NULL
};

/*
** error handler
*/
static void yyerror(s)
char *s;
{
    int i;

/*
** set error if not alread set
*/
    if (!status)
	status=RC_PSNTX;
/*
** free resources
*/
    for (i=0; i<STMTSTACKSZ; i++)
	if (stmtstack[i].stmt)
	{
	    if (stmtstack[i].stmt->st_entry.signature & SS_INTERNAL)
		sql_closestatement(stmtstack[i].stmt);
	    else
		sql_freestatement(stmtstack[i].stmt);
	    stmtstack[i].stmt=NULL;
	}
}

/*
** scanner
*/
static int scanner_sql()
{
    char c;
    int r;
    tokenlist_t *t;

/* if we ever want to revert to true datetime/interval constant syntax,
   here's the place to

    if (pstate->parseroptions & DTHACK)
    {
	pstate->parseroptions&=~DTHACK;
	while (c=*pstate->ibufp++!=')')
...etc
    }
    else
*/
    while (c=*pstate->ibufp++)
    {
/*
** skip spaces, tabs & newlines
*/
	if (c==' ' || c=='\t' || c=='\n')
	    continue;
	pstate->tokstart=pstate->ibufp-1;
/*
** looks like an hex number
*/
	if (c=='0' && (*pstate->ibufp=='x' ||
		       *pstate->ibufp=='X'))
	{
	    yylval.stack.type=CINTTYPE;
	    yylval.stack.val.intvalue=strtol(pstate->tokstart,
					     &(pstate->ibufp), 16);
	    return CNST;
	}
/*
** integer or float
*/
	else if (c>='0' && c<='9')
	{
	    yylval.stack.val.intvalue=strtol(pstate->tokstart,
					     &(pstate->ibufp), 10);
	    if (*pstate->ibufp=='.')
	    {
		yylval.stack.type=CDOUBLETYPE;
		yylval.stack.val.real=yylval.stack.val.intvalue+
					strtod(pstate->ibufp,
					       &(pstate->ibufp));
	    }
	    else
		yylval.stack.type=CINTTYPE;
	    return CNST;
	}
/*
** variable, function or keyword
*/
	else if ((c>='A' && c<='Z') || (c>='a' &&c<='z'))
	{
	    if (!(yylval.var=fgw_getvar(&(pstate->lexhead), pstate->tokstart,
					&(pstate->ibufp))))
/*
** no memory, so stop scanning & parsing, issue an error
*/
	    {
		status=RC_NOMEM;
		return 0;
	    }
	    t=&tokenlist[fgw_hash(yylval.var, NUMTOKENS)];
	    while (t)
	    {
		if (stcmpr(t->name, yylval.var))
		    t=t->next;
		else
		{
		    fgw_tssfree(&pstate->lexhead, yylval.var);
		    if (t->alttype && (pstate->parseroptions & FUNCHACK))
		    {
			yylval.tstart=pstate->tokstart;
			return t->alttype;
		    }
		    else if (t->func)
		    {
			yylval.fntok=t;
			return t->type;
		    }
		    else
		    {
			yylval.tstart=pstate->tokstart;
			return t->type;
		    }
		}
	    }
	    return VAR;
	}
/*
** delimited identifiers
*/
	else if (c=='\"' && delimident)
	{
	    if (yylval.var=fgw_getstring(&(pstate->lexhead), pstate->tokstart,
					 &(pstate->ibufp)))
		return VAR;
	    else
		return 0;
	}
/*
** strings
*/
	else if (c=='\'' || c=='\"')
	{
	    yylval.stack.type=CSTRINGTYPE;
	    if (yylval.stack.val.string=fgw_getstring(&(pstate->lexhead),
						      pstate->tokstart,
						      &(pstate->ibufp)))
		return CNST;
	    else
		return 0;
	}
/*
** operators
*/
	else if (c=='<' && *pstate->ibufp=='>')
	{
	    pstate->ibufp++;
	    return NEQ;
	}
	else if ((r=GEQ, c=='>') || (r=LEQ, c=='<') ||
		 (r=EQ, c=='=') || (r=NEQ, c=='!'))
	{
	    if (*pstate->ibufp=='=')
	    {
		pstate->ibufp++;
	    	return r;
	    }
	}
	else if (c=='|' && *pstate->ibufp=='|')
	{
	    pstate->ibufp++;
	    return DPIPE;
	}
	else if (c==':' && *pstate->ibufp==':')
	{
	    pstate->ibufp++;
	    return CAST;
	}
/*
** comments
*/
	else if (c=='{')
	{
	    while (*pstate->ibufp && *pstate->ibufp!='}')
		pstate->ibufp++;
	    if (!*pstate->ibufp)
	    {
		status=RC_BADCMT;
		return 0;
	    }
	    else
		pstate->ibufp++;
	    continue;
	}
	else if (c=='-' && *pstate->ibufp=='-')
	{
	    pstate->ibufp++;
	    while (*pstate->ibufp && *pstate->ibufp!='\n')
		pstate->ibufp++;
	    if (!*pstate->ibufp)
	    {
		status=RC_BADCMT;
		return 0;
	    }
	    else
		pstate->ibufp++;
	    continue;
	}
/*
** everything else
*/
	return c;
    }
    pstate->tokstart=pstate->ibufp-1;
    return 0;
}

/*
** parser hacks
*/
static int yylex()
{
    static YYSTYPE svlval;
    YYSTYPE swlval;
    int t;

    if (pstate->prevtoken>=0)
    {
	t=pstate->prevtoken;
	pstate->prevtoken=-1;
	yylval=svlval;
	return t;
    }
    else if (pstate->parseroptions & EXPRHACK)
    {
	pstate->parseroptions&=~EXPRHACK;
	if (pstate->parseroptions & EXPRONLY)
	    return XPRTOK;
	else if (pstate->parseroptions & VARONLY)
	    return VARTOK;
	else
	    return VASTOK;
    }
    else if (pstate->parseroptions & (DMLHACK | SELECTHACK | SQLHACK))
    {
	for(;;)
	{
	    t=scanner_sql();
	    switch (t)
	    {
/*
** we could actually postpone cleaning up those to when lexhead is dropped
** we do it here to avoid allocating needlessly memory
** FIXME: we could get scanner_sql to avoid allocating memory in the first place
*/
	      case VAR:
/*
** we try to capture the VALUES clause of an INSERT statement for the benefit
** of the redirection clause
*/
		if ((pstate->parseroptions & VALUESHACK) &&
		    !strcmp(yylval.var, "values"))
		    pstate->parseroptions&=~VALUESHACK;
		fgw_tssfree(&pstate->lexhead, yylval.var);
		break;
	      case CNST:
		if (yylval.stack.type==CSTRINGTYPE)
		    fgw_tssfree(&pstate->lexhead, yylval.stack.val.string);
		break;
	      case '?':
		pstate->phcount++;
		break;
	      case INTO:
		if (!(pstate->parseroptions & SELECTHACK))
		    break;
		swlval=yylval;
		t=scanner_sql();
		if (t==VAR)
		{
		    pstate->parseroptions&=~(DMLHACK | SELECTHACK);
		    pstate->prevtoken=t;
		    svlval=yylval;
		    yylval=swlval;
		    return INTO;
		}
		if (t==CNST && yylval.stack.type==CSTRINGTYPE)
		    fgw_tssfree(&pstate->lexhead, yylval.stack.val.string);
		break;
	      case INSERT:
	      case EXECUTE:
	      case CALL:
		if (!(pstate->parseroptions & SELECTHACK))
		    break;
		pstate->parseroptions=(pstate->parseroptions | STMTHACK) &
			~SELECTHACK;
		goto redirhack;
	      case AGGREGATE:
	      case FORMAT:
		if (!(pstate->parseroptions & SELECTHACK))
		    break;
	      case USING:
		pstate->parseroptions&=~(DMLHACK | SELECTHACK);
		return t;
	      case 0:
		if (pstate->parseroptions & LASTHACK)
		{
		    pstate->prevtoken=t;
		    t=LASTOK;
		}
	      case CONNECTION:
		pstate->parseroptions&=~(DMLHACK | SELECTHACK | SQLHACK);
		return t;
	    }
	}
    }
    t=scanner_sql();
redirhack:
    if (pstate->parseroptions & (STMTHACK | FOREACHHACK))
    {
	swlval=yylval;
	switch (t)
	{
/*
** differentiate between EXECUTE FUNCTION/PROCEDURE & EXECUTE
*/
	  case EXECUTE:
	    pstate->prevtoken=scanner_sql();
	    if (pstate->prevtoken==FUNCTION || pstate->prevtoken==PROCEDURE)
	    {
		pstate->prevtoken=SQLTOK;
		pstate->parseroptions|=SELECTHACK;
	    }
	    else
		svlval=yylval;
	    pstate->parseroptions&=~(STMTHACK|FOREACHHACK);
	    break;
	}
	yylval=swlval;
    }
    if (pstate->parseroptions & STMTHACK)
    {
	swlval=yylval;
	switch (t)
	{
	  case VAR:
	    t=SQLTOK;
	    break;
/*
** avoid one R/R conflict between create proc and create something else
** VAR or CNST removed from tss at stmt end
*/
	  case CREATE:
	    pstate->prevtoken=scanner_sql();
	    if (pstate->prevtoken!=FUNCTION && pstate->prevtoken!=PROCEDURE)
	    {
		t=SQLTOK;
		pstate->prevtoken=-1;
	    }
	    break;
/*
** same for set connection & set something else
*/
	  case SET:
	    pstate->prevtoken=scanner_sql();
	    if (pstate->prevtoken!=CONNECTION)
	    {
		t=SQLTOK;
		pstate->prevtoken=-1;
	    }
	    break;
/*
** same for begin immediate/compound & begin work
*/
	  case BEGIN:
	    pstate->prevtoken=scanner_sql();
	    if (pstate->prevtoken!=IMMEDIATE && pstate->prevtoken!=COMPOUND)
	    {
		t=SQLTOK;
		pstate->prevtoken=-1;
	    }
	    break;
/*
** avoid shift reduce conflicts for END IMMEDIATE & COMPOUND vs
** END PROCEDURE & FUNCTION vs END IF & FOR & FOREACH & WHILE (keeps grammar
** simpler)
*/
	  case END:
	    switch (pstate->prevtoken=scanner_sql())
	    {
	      case IMMEDIATE:
	      case COMPOUND:
		t=S_END;
		break;
	      case IF:
	      case FOR:
	      case FOREACH:
	      case WHILE:
	      case CLONE:
	      case WAIT:
		t=C_END;
		break;
	    }
	    break;
	}
	yylval=swlval;
	pstate->parseroptions&=~STMTHACK;
    }
    switch (t)
    {
      case INSERT:
	pstate->parseroptions|=VALUESHACK;
      case DELETE:
      case UPDATE:
	pstate->parseroptions|=DMLHACK;
	break;
      case SELECT:
	pstate->parseroptions|=SELECTHACK;
	break;
      case SQLTOK:
	pstate->parseroptions|=SQLHACK;
	break;
      case FOREACH:
	pstate->parseroptions|=FOREACHHACK;
	break;
      case PREPARE:
	pstate->parseroptions|=PREPAREHACK;
	break;
      case FROM:
	if (pstate->parseroptions & PREPAREHACK)
	    pstate->parseroptions|=STMTHACK;
	pstate->parseroptions&=~PREPAREHACK;
	break;
      case 0:
	if (pstate->parseroptions & LASTHACK)
	{
	    pstate->prevtoken=t;
	    t=LASTOK;
	}
    }
    return t;
}

/*
** initiliazes module
*/
static void init_sqp()
{
    tokenlist_t src[NUMTOKENS], temp[NUMTOKENS], *t;
    int i, b, f;
    char *c;
    long h;

    if (delimident>=0)
	return;
    delimident=(getenv("DELIMIDENT")!=NULL);
    srand48(time(NULL));
/*
** initialize token lists
*/
    for (i=0; i<NUMTOKENS; i++)
	src[i]=tokenlist[i];
    byfill(&tokenlist, sizeof(tokenlist), 0);
    byfill(&temp, sizeof(temp), 0);
    b=0;
    for (i=0; i<NUMTOKENS; i++)
    {
/*
** hash name, determine bucket
*/
	h=fgw_hash(src[i].name, NUMTOKENS);
/*
** oops, bucket already in use
*/
	if (tokenlist[h].name)
	{
	    temp[b]=src[i];
	    temp[b++].next=&tokenlist[h];
	}
	else
	    tokenlist[h]=src[i];
    }
/*
** insert remaining tokens
*/
   f=0;
   for (i=0; i<b; i++)
   {
/*
** scan bucket chain
*/
	t=temp[i].next;
	while (t->next)
	    t=t->next;
/*
** find next free entry
*/
	while (tokenlist[f].name)
	    f++;
	tokenlist[f]=temp[i];
	tokenlist[f].next=NULL;
	t->next=&tokenlist[f];
    }
}

/*
** scans input buffer for variable name
*/
char *fgw_getvar(hd, s, n, t)
fgw_tsstype **hd;
char *s, **n;
tokenlist_t **t;
{
    char *v, *c;

    *n=s+1;
    while ((**n>='a' && **n<='z') ||
	   (**n>='A' && **n<='Z') ||
	   (**n>='0' && **n<='9') ||
	   (**n=='_'))
	(*n)++;
    if (v=(char *) fgw_tssmalloc(hd, (int) ((*n)-s)))
    {
	c=v;
	while (s<*n)
	   *c++=tolower(*s++);
	*c='\0';
    }
    return v;
}

/*
** scans input buffer for string
*/
char *fgw_getstring(h, s, n)
fgw_tsstype **h;
char *s, **n;
{
    char d, *sbuf=NULL;
    int sz=0, newsz;

    d=*s++;
    *n=s;
    for(;;)
    {
/*
** scan till end of quote
*/
	while ((**n) && (**n!=d))
	    (*n)++;
/*
** none found, bail out
*/
	if (!(**n))
	{
	    status=RC_BADQT;
	    goto bad_exit;
	}
/*
** allocate new memory
*/
	newsz=(int) ((*n)-s);
	if (!(sbuf=(char *) fgw_tssrealloc(h, sbuf, sz+newsz)))
	{
	    status=RC_NOMEM;
	    goto bad_exit;
	}
/*
** copy string & adjust sizes
*/
	if (newsz)
	    bycopy(s, sbuf+sz, newsz);
	sz+=newsz;
	*(sbuf+sz)='\0';
/*
** single quote: we're thru
*/
	if (*++(*n)!=d)
	    return sbuf;
/*
** if it was two quotes instead, will have to start again
*/
	else
	    s=(*n)++;
    }
bad_exit:
    if (sbuf)
	fgw_tssfree(h, sbuf);
    return NULL;
}

/*
** expression related stuff
**
** determines overall expression type
*/
static int fgw_exprtype(t1, t2)
int t1, t2;
{
    if (t1==CDTIMETYPE || t2==CDTIMETYPE)
	return CDTIMETYPE;
    if (t1==CDATETYPE || t2==CDATETYPE)
	return CDATETYPE;
    if (t1==CINVTYPE || t2==CINVTYPE)
	return CINVTYPE;
    if (t1==CMONEYTYPE || t2==CMONEYTYPE)
	return CMONEYTYPE;
    if (t1==CDECIMALTYPE || t2==CDECIMALTYPE)
	return CDECIMALTYPE;
    if (t1==CDOUBLETYPE || t2==CDOUBLETYPE)
	return CDOUBLETYPE;
    if (t1==CINTTYPE || t2==CINTTYPE)
	return CINTTYPE;
    return CSTRINGTYPE;
}

/*
** determines overall expression type for arithmetic operators
*/
static int fgw_optype(s1, s2, sl, sr)
exprstack_t *s1, *s2, **sl, **sr;
{
    int t;

    if ((t=fgw_exprtype(s1->type, s2->type))==s1->type)
    {
	*sl=s1;
	*sr=s2;
    }
    else
    {
	*sl=s2;
	*sr=s1;
    }
    return t;
}

/*
** compares r1 & r2 converting to type t first
*/
static int fgw_compare(t, r1, r2)
int t;
exprstack_t *r1, *r2;
{
    int r, q;
    dtime_t dt1, dt2, dt3, dt4, *dp1, *dp2;
    intrvl_t in1, in2, in3, in4, *ip1, *ip2;
    dec_t *decp1, *decp2, dec1, dec2;
    int d1, d2;
    int n1, n2;

    switch (t)
    {
      case CDATETYPE:
	d1=xpr_todate(r1, &n1);
	d2=xpr_todate(r2, &n2);
	if (nullind=n1||n2)
	    r=0;
	else
	    r=(d1-d2);
	break;
      case CINTTYPE:
	fgw_2int(r1, r2);
	r=(iholder1-iholder2);
	break;
      case CDECIMALTYPE:
      case CMONEYTYPE:
	decp1=xpr_todecimal(r1, &dec1);
	decp2=xpr_todecimal(r2, &dec2);
	if (nullind=n1||n2)
	    r=0;
	else
	    r=deccmp(decp1, decp2);
	break;
      case CDOUBLETYPE:
	fgw_2double(r1, r2);
	r=(fholder1>fholder2? 1: (fholder1<fholder2? -1: 0));
	break;
      case CSTRINGTYPE:
	fgw_2string(r1, r2);
	r=stcmpr(sholder1, sholder2);
	break;
      case CDTIMETYPE:
	dp1=xpr_todtime(r1, &dt1, -1, &n1);
	dp2=xpr_todtime(r2, &dt2, -1, &n2);
	if (nullind=n1||n2)
	    r=0;
	else
	{
	    q=fgw_qualifier(dp1->dt_qual, dp2->dt_qual, 0);
	    dt3.dt_qual=q;
	    status=dtextend(dp1, &dt3);
	    dt4.dt_qual=q;
	    status=dtextend(dp2, &dt4);
	    r=deccmp(&dt3.dt_dec, &dt4.dt_dec);
	}
	break;
      case CINVTYPE:
	ip1=xpr_toinv(r1, &in1, -1, &n1);
	ip2=xpr_toinv(r2, &in2, -1, &n2);
	if (nullind=n1||n2)
	    r=0;
	else
	{
	    q=fgw_qualifier(ip1->in_qual, ip2->in_qual, 1);
/*
** check correct qualifier range
*/
	    if (TU_START(q)<TU_DAY && TU_END(q)>=TU_DAY)
		return RC_IDTIV;
	    else
	    {
		in3.in_qual=q;
		(void) invextend(ip1, &in3);
		in4.in_qual=q;
		(void) invextend(ip2, &in4);
		r=deccmp(&in3.in_dec, &in4.in_dec);
	    }
	}
    }
    return r;
}

/*
** converts stack entries to ints
*/
static void fgw_2int(r1, r2)
exprstack_t *r1, *r2;
{
    int n1, n2;

    iholder1=xpr_toint(r1, &n1);
    iholder2=xpr_toint(r2, &n2);
    nullind=n1||n2;
}

static dec_t decbuf1, decbuf2;

/*
** converts stack entries to decimals
*/
static int fgw_2decimal(r1, r2, rr)
exprstack_t *r1, *r2, *rr;
{
    int n1, n2;

    if (!(rr->val.decimal=(dec_t *) fgw_smalloc(sizeof(dec_t))))
    {
	status=RC_NOMEM;
	return 0;
    }
    dholder1=xpr_todecimal(r1, &decbuf1, &n1);
    dholder2=xpr_todecimal(r2, &decbuf2, &n2);
    if (nullind=n1||n2)
    {
	xpr_setnull(rr, CDECIMALTYPE);
	return 0;
    }
    return 1;
}

/*
** converts stack entries to floats
*/
static void fgw_2double(r1, r2)
exprstack_t *r1, *r2;
{
    int n1, n2;

    fholder1=xpr_todouble(r1, &n1);
    fholder2=xpr_todouble(r2, &n2);
    nullind=n1||n2;
}

static char sbuf1[STRINGCONVSIZE], sbuf2[STRINGCONVSIZE];
/*
** converts stack entries to strings
*/
static void fgw_2string(r1, r2)
exprstack_t *r1, *r2;
{
    int n1, n2;

    sholder1=xpr_tostring(r1, &sbuf1, &n1);
    sholder2=xpr_tostring(r2, &sbuf2, &n2);
    nullind=n1||n2;
}

/*
**  determines largest qualifier for 2 intervals or datetimes
*/
static int fgw_qualifier(q1, q2, i)
int q1, q2, i;
{
    int s1, s2, s, l1, l2, e;

    e=TU_END(q1);
    if (e<TU_END(q2))
	e=TU_END(q2);
    s1=TU_START(q1);
    s2=TU_START(q2);
    if (s1>s2)
	s=s2;
    else
	s=s1;
/*
**  for intervals we need to work out the length as well
*/
    if (i)
    {
	l1=TU_FLEN(q1);
	l2=TU_FLEN(q2);
	if (s1==s2 && l2>l1)
	    l1=l2;
	return TU_IENCODE(l1+1, s, e);
    }
    else
	return TU_DTENCODE(s, e);
}

#ifdef NEED_DTINVS
/*
**  need our homegrown invextend
*/
static int invextend(ii, oi)
intrvl_t *ii, *oi;
{
    int q;

    q=oi->in_qual;
/* FIXME: using 4gl internals */
    pushinv(ii);
    popinv(oi, q);
    return status;
}

/*
**  need our homegrown dtaddinv
*/
static int dtaddinv(id, ii, od)
dtime_t *id;
intrvl_t *ii;
dtime_t *od;
{
    int q;

    q=id->dt_qual;
/* FIXME: using 4gl internals */
    pushdtime(id);
    pushinv(ii);
    _doadd();
    popdtime(od, q);
    return status;
}

/*
**  need our homegrown dtsub
*/
static int dtsub(id, id2, oi)
dtime_t *id, *id2;
intrvl_t *oi;
{
    int q;

    q=oi->in_qual;
/* FIXME: using 4gl internals */
    pushdtime(id);
    pushdtime(id2);
    _dosub();
    popinv(oi, q);
    return status;
}

/*
**  need our homegrown dtsubinv
*/
static int dtsubinv(id, ii, od)
dtime_t *id;
intrvl_t *ii;
dtime_t *od;
{
    int q;

    q=id->dt_qual;
/* FIXME: using 4gl internals */
    pushdtime(id);
    pushinv(ii);
    _dosub();
    popdtime(od, q);
    return status;
}

/*
**  need our homegrown invmuldbl
*/
static int invmuldbl(ii, f, oi)
intrvl_t *ii;
double f;
intrvl_t *oi;
{
    int q;

    q=ii->in_qual;
/* FIXME: using 4gl internals */
    pushinv(ii);
    pushdub(&f);
    _domult();
    popinv(oi, q);
    return status;
}

/*
**  need our homegrown invdivdbl
*/
static int invdivdbl(ii, f, oi)
intrvl_t *ii;
double f;
intrvl_t *oi;
{
    int q;

    q=ii->in_qual;
/* FIXME: using 4gl internals */
    pushinv(ii);
    pushdub(&f);
    _dodiv();
    popinv(oi, q);
    return status;
}

/*
**  need our homegrown invdivinv
*/
static int invdivinv(ii, ii2, of)
intrvl_t *ii, *ii2;
double *of;
{
/* FIXME: using 4gl internals */
/* FIXME: apparently always yields null with 4.x */
    pushinv(ii);
    pushinv(ii2);
    _dodiv();
    popdub(of);
    return status;
}
#endif

/*
**  need our homegrown inadd
*/
static int inadd(ii, ii2, oi)
intrvl_t *ii, *ii2;
intrvl_t *oi;
{
#ifdef I4GLVER
    int q;

    q=oi->in_qual;
    pushinv(ii);
    pushinv(ii2);
    _doadd();
    popinv(oi, q);
#else
    dtime_t d1, d2, d3;

    d2.dt_qual=TU_DTENCODE(TU_YEAR, TU_YEAR);
    (void) dtcvasc("0", &d2);
    d1.dt_qual=TU_DTENCODE(TU_YEAR, TU_END(oi->in_qual));
    (void) dtextend(&d2, &d1);
    status=dtaddinv(&d1, ii, &d2);
    status=dtaddinv(&d2, ii2, &d3);
    status=dtsub(&d3, &d1, oi);
#endif
    return status;
}

/*
**  need our homegrown insub
*/
static int insub(ii, ii2, oi)
intrvl_t *ii, *ii2;
intrvl_t *oi;
{
#ifdef I4GLVER
    int q;

    q=oi->in_qual;
    pushinv(ii);
    pushinv(ii2);
    _dosub();
    popinv(oi, q);
#else
    dtime_t d1, d2, d3;

    d2.dt_qual=TU_DTENCODE(TU_YEAR, TU_YEAR);
    (void) dtcvasc("0", &d2);
    d1.dt_qual=TU_DTENCODE(TU_YEAR, TU_END(oi->in_qual));
    (void) dtextend(&d2, &d1);
    status=dtaddinv(&d1, ii, &d2);
    status=dtsubinv(&d2, ii2, &d3);
    status=dtsub(&d3, &d1, oi);
#endif
    return status;
}

/*
** does datetime interval addition
*/
static void dtaddinv_sqp(r1, r2, rs)
exprstack_t *r1, *r2, *rs;
{
    int n1, n2;
    dtime_t *dp1, dt1, dte;
    intrvl_t *ip1, in1;

    dp1=xpr_todtime(r1, &dt1, -1, &n1);
    ip1=xpr_toinv(r2, &in1, -1, &n2);
/*
**  need to extend the resulting datetime
*/
    dte.dt_qual=fgw_qualifier(dp1->dt_qual, ip1->in_qual, 0);
    status=dtextend(dp1, &dte);
    if (!(rs->val.datetime=(dtime_t *)
	fgw_smalloc(sizeof(dtime_t))))
	status=RC_NOMEM;
    else
    {
	rs->type=CDTIMETYPE;
	if (n1||n2)
	    xpr_setnull(rs, CDTIMETYPE);
	else
	    status=dtaddinv(&dte, ip1, rs->val.datetime);
    }
}

/*
** does datetime interval subtraction
*/
static void dtsubinv_sqp(r1, r2, rs)
exprstack_t *r1, *r2, *rs;
{
    int n1, n2;
    dtime_t *dp1, dt1, dte;
    intrvl_t *ip1, in1;

    dp1=xpr_todtime(r1, &dt1, -1, &n1);
    ip1=xpr_toinv(r2, &in1, -1, &n2);
/*
**  need to extend the resulting datetime
*/
    dte.dt_qual=fgw_qualifier(dp1->dt_qual, ip1->in_qual, 0);
    status=dtextend(dp1, &dte);
    if (!(rs->val.datetime=(dtime_t *)
	fgw_smalloc(sizeof(dtime_t))))
	status=RC_NOMEM;
    else
    {
	rs->type=CDTIMETYPE;
	if (n1||n2)
	    xpr_setnull(rs, CDTIMETYPE);
	else
	    status=dtsubinv(&dte, ip1, rs->val.datetime);
    }
}

/*
** does datetime datetime subtraction
*/
static void dtsub_sqp(r1, r2, rs)
exprstack_t *r1, *r2, *rs;
{
    int n1, n2;
    dtime_t *dp1, *dp2, dt1, dt2;

    dp1=xpr_todtime(r1, &dt1, -1, &n1);
    dp2=xpr_todtime(r2, &dt2, -1, &n2);
    if (!(rs->val.interval=(intrvl_t *)
	fgw_smalloc(sizeof(intrvl_t))))
	status=RC_NOMEM;
    else
    {
	rs->type=CINVTYPE;
/*
**  need to initialize the resulting interval qualifier
**  FIXME: as there's no way in the syntax to specify the class, we will use
**  day to ...
*/
	rs->val.interval->in_qual=fgw_qualifier(dp1->dt_qual, dp2->dt_qual, 0);
	if (TU_START(rs->val.interval->in_qual)<TU_DAY)
	    rs->val.interval->in_qual=TU_IENCODE(5, TU_DAY,
					TU_END(rs->val.interval->in_qual));
	if (n1||n2)
	    xpr_setnull(rs, CINVTYPE);
	else
	    status=dtsub(dp1, dp2, rs->val.interval);
    }
}

/*
**  prepares for interval addition/subtraction
*/
static int inaddsub_sqp(i1, i2, oi1, oi2, or)
exprstack_t *i1, *i2;
intrvl_t *oi1, *oi2;
exprstack_t *or;
{
    int n1, n2, q;
    intrvl_t *ip1, *ip2, in1, in2;

    ip1=xpr_toinv(i1, &in1, -1, &n1);
    ip2=xpr_toinv(i2, &in2, -1, &n2);
    or->type=CINVTYPE;
    if (!(or->val.interval=(intrvl_t *) fgw_smalloc(sizeof(intrvl_t))))
    {
	status=RC_NOMEM;
	return 0;
    }
    if (n1||n2)
    {
	xpr_setnull(or, CINVTYPE);
	return 0;
    }
    else
    {
	oi1->in_qual=fgw_qualifier(ip1->in_qual, ip2->in_qual, 1);
	oi2->in_qual=oi1->in_qual;
	or->val.interval->in_qual=oi1->in_qual;
	if (status=invextend(ip1, oi1))
	   return 0;
	status=invextend(ip2, oi2);
	return !status;
    }
}

/*
**  generates stack entry from var
**
**  WARNING: set sc for expressions that will last across statements,
**  eg FOR or WAIT FOR loops, or for assignments done inside the
**  expression parser: hashes do reoptimize, and in such cases a safe
**  copy (as opposed to just copying the pointer) will avoid nasty crashes
*/
static int fgw_cvvar(s, v, sc)
exprstack_t *s;
hst_t v;
int sc;
{
    fgw_hstentry *e;
    int rc;

/*
** nullify if symbol undefined
*/
    if (!v || !(e=fgw_hstidxget(pstate->vars, v)))
    {
	xpr_setnull(s, CINTTYPE);
	return 0;
    }
    else switch (s->type=e->type)
    {
      case CSTRINGTYPE:
	if (sc)
	{
	    int l=strlen((char *) &(e->entry))+1;

	    s->val.string=fgw_smalloc(l);
	    fgw_move(s->val.string, (char *) &(e->entry), l);
	}
	else
	{
	    s->flags|=NOTONTSS;
	    s->val.string=(char *) &(e->entry);
	}
	break;
      case CDTIMETYPE:
      case CINVTYPE:
	if (sc)
	{
	    s->val.datetime=(dtime_t *) fgw_smalloc(sizeof(dtime_t));
	    fgw_move((char *) s->val.datetime, (char *) &(e->entry),
		    sizeof(dtime_t));
	}
	else
	    s->flags|=NOTONTSS;
	    s->val.datetime=(dtime_t *) &(e->entry);
	{
	}
	break;
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (sc)
	{
	    s->val.decimal=(dec_t *) fgw_smalloc(sizeof(dec_t));
	    fgw_move((char *) s->val.decimal, (char *) &(e->entry),
		    sizeof(dec_t));
	}
	else
	{
	    s->flags|=NOTONTSS;
	    s->val.decimal=(dec_t *) &(e->entry);
	}
	break;
      case CDOUBLETYPE:
	s->val.real=*(double *) &(e->entry);
	break;
/*
** byte we don't know how to handle, hence we set to null
** FIXME: disparity with csqoc
*/
      case FGWBYTETYPE:
	xpr_setnull(s, FGWBYTETYPE);
	break;
      case T_HASH:
	return RC_INHST;
      default:
	s->val.intvalue=*(int *) &(e->entry);
    }
    s->length=e->len;
    return 0;
}

/*
** evaluates hash expressions and returns hst pointing to target variable
*/
static int fgw_evalhash(s, hid)
fgw_stacktype *s;
hst_t *hid;
{
    fgw_hstentry *e;
    exprstack_t *t, *x;
    int c, d, i;
    int rc=0;
    int sz=(pstate->instrp->flags & RT_RESVAR)? 32: 0;
    hst_t m=0;
    char *n, buff[STRINGCONVSIZE];


    if (!(*hid=pstate->instrp->constant.val.identifier))
    {
	if (pstate->instrp->flags & RT_RESVAR)
	    rc=RC_NOVAR;
	goto exit;
    }
    if (!(e=fgw_hstidxget(pstate->vars,
			  pstate->instrp->constant.val.identifier)))
    {
	rc=RC_NOVAR;
	goto exit;
    }
    if (c=pstate->instrp->constant.count)
    {
/*
** keep track of expanded hashes on list
*/
	if (pstate->instrp->constant.flags & HASHONSTACK)
	    for (i=c, t=(exprstack_t *) fgw_stackpeek(s); i; i--, t--)
		if (t->count)
		{
		    c+=t->count-1;
		    t-=(t->count-1);
		}
	t=((exprstack_t *) fgw_stackpeek(s))-c+1;
	for (i=1, x=t; ; i++, x++)
	{
	    if (e->type!=T_HASH)
	    {
		rc=RC_INSCL;
		goto exit;
	    }

/* FIXME I should we be handling NULL or empty strings specially? */
	    n=xpr_tostring(x, &buff, NULL);
	    m=e->magic;
	    if (i==c)
		break;
	    if (!(e=fgw_hstget(pstate->vars, m, n, &d)))
	        if (sz)
		{
		    if (!(m=fgw_hstaddnode(pstate->vars, m, n, 8)))
		    {
			rc=status;
			goto exit;
		    }
		    else
			e=fgw_hstidxget(pstate->vars, m);
		}
		else
		    break;
	}
	for (i=c, x=t; i; i--, x++)
	    fgw_freetssstack(x);
	if (e=fgw_hstreserve(pstate->vars, m, n, sz))
	{
	    if (e->type==T_HASH &&
		!(pstate->instrp->flags & RT_HASHVAR))
	    {
		rc=RC_INHST;
		goto exit;
	    }
	    else
		*hid=e->magic;
	}
	else if (pstate->parseroptions & RT_RESVAR)
	{
	    rc=status;
	    goto exit;
	}
	else
	    *hid=0;
	fgw_stackdrop(s, pstate->instrp->constant.count);
	return 0;
    }
    else if (e->type==T_HASH && !(pstate->instrp->flags & RT_HASHVAR))
	rc=RC_INHST;
    else
	return 0;

exit:
    if (pstate->instrp->constant.count)
	fgw_stackdrop(s, pstate->instrp->constant.count);
    *hid=0;
    return rc;
}

/*
** assigns int value to stack entry
*/
static void fgw_setint(r, v)
exprstack_t *r;
int v;
{
    
    r->type=CINTTYPE;
    if (nullind)
	xpr_setnull(r, CINTTYPE);
    else
    {
	r->val.intvalue=v;
	r->length=0;
    }
}

/*
** assigns double value to stack entry
*/
static void fgw_setdouble(r, v)
exprstack_t *r;
double v;
{
    
    r->type=CDOUBLETYPE;
    if (nullind)
	xpr_setnull(r, CDOUBLETYPE);
    else
    {
	r->val.real=v;
	r->length=0;
    }
}

/*
** frees temporary memory on stack
*/
static void fgw_freetssstack(r1)
exprstack_t *r1;
{
    switch(r1->type)
    {
      case CSTRINGTYPE:
      case CINVTYPE:
      case CDTIMETYPE:
      case CDECIMALTYPE:
      case CMONEYTYPE:
	if (r1->val.string && !(r1->flags & NOTONTSS))
	    fgw_tssfree(&pstate->exphead, r1->val.string);
    }
}

