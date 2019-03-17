%{
/*
**  Originally written by Steven M. Bellovin <smb@research.att.com> while
**  at the University of North Carolina at Chapel Hill.  Later tweaked by
**  a couple of people on Usenet.  Completely overhauled by Rich $alz
**  <rsalz@bbn.com> and Jim Berets <jberets@bbn.com> in August, 1990;
**  send any email to Rich.
**
**  This grammar has 10 shift/reduce conflicts.
**
**  This code is in the public domain and has no copyright.
** 
**  Art S. Kagel, 2/28/1995 - enhanced to handle dates between 1902-01-01
**  and 2037-12-31.  Also enhanced to accept hh:mm:ss.fff, times with fractions
**  of a second (requires 24-hour time format).  Also enhanced error handling.
**  since there are now valid dates <0 returned, now returns LONG_MIN on error
**  and places an error code into a global variable: get_date_err, similar to 
**  UNIX getdate().
**
**  Marco Greco, 12/18/1997 - moved time.h, sys/time.h, sys/timeb.h inclusion
**  into an include file in common w/4gl interface. Created os dependent
**  includes. Pass thru bison/yacc with the -l flag, or cbuild barfs!
**  A couple of other changes in the way - now yacc doesn't barf ;-)
**
**  Art S. Kagel, 10/10/2002 - Recoded to use new data structure gdt_t, defined
**  in the getdateandtime.h header file for all intermediate work and as a
**  return type.  This to permit conversion of dates that are not valid time_t
**  values and so cannot be handled by struct tv or struct timeb.  This is
**  basically a struct tm plus nanosecs and timezone information.  A gdt_t
**  always stored GMT/UTC with the tz field indicating the original timezone as
**  minutes west of GMT/UTC.  Also fixed the relative day-of-week code so 'next
**  wednesday' and 'third thursday hence' work.
*/
/* SUPPRESS 287 on yaccpar_sccsid *//* Unused static variable */
/* SUPPRESS 288 on yyerrlab *//* Label unused */
/*
$Header: getdateandtime.y,v 1.2 2002/10/16 20:33:20 robocop Exp $
 */

#include <stdlib.h>
#include <unistd.h>
#include <string.h>
#include <stdio.h>
#include <ctype.h>
#include <limits.h>
#include <time.h>
#include <search.h>

#ifdef vms
#include <types.h>
#else
#include <sys/types.h>
#endif

#if defined (STDC_HEADERS) || defined (USG)
#include <string.h>
#endif

#include "getdateandtime.h"


/* Some old versions of bison generate parsers that use bcopy.
   That loses on systems that don't provide the function, so we have
   to redefine it here.  */
#if !defined (HAVE_BCOPY) && defined (HAVE_MEMCPY) && !defined (bcopy)
#define bcopy(from, to, len) memcpy ((to), (from), (len))
#endif

extern struct tm	*gmtime();
extern struct tm	*localtime();

#ifndef yyparse
#define yyparse getdateandtime_yyparse
#define yylex getdateandtime_yylex
#define yyerror getdateandtime_yyerror
#endif

static int yylex ();
static int yyerror( char *msg );

#define EPOCH		1970
#define HOUR(x)		((time_t)(x) * 60)
#define SECSPERDAY	(24L * 60L * 60L)


/*
**  An entry in the lexical lookup table.
*/
typedef struct _TABLE {
    char	*name;
    int		type;
    time_t	value;
} TABLE;


/*
**  Daylight-savings mode:  on, off, or not yet known.
*/
typedef enum _DSTMODE {
    DSToff = 0, DSTon = 1, DSTmaybe = -1
} DSTMODE;

/*
**  Meridian:  am, pm, or 24-hour style.
*/
typedef enum _MERIDIAN {
    MERam, MERpm, MER24, MERnoon, MERmidn
} MERIDIAN;


/*
**  Global variables.  We could get rid of most of these by using a good
**  union as the yacc stack.  (This routine was originally written before
**  yacc had the %union construct.)  Maybe someday; right now we only use
**  the %union very rarely.
*/
static char	*yyInput;
static DSTMODE	yyDSTmode;
static time_t	yyDayOrdinal;
static time_t	yyDayNumber;
static int	yyHaveDate;
static int	yyHaveDay;
static int	yyHaveRel;
static int	yyHaveTime;
static int	yyHaveZone;
static int	yyHaveJulian;
static time_t	yyTimezone;
static time_t	yyJulian;
static time_t	yyDay;
static time_t	yyHour;
static time_t	yyMinutes;
static time_t	yyMonth;
static time_t	yySeconds;
static time_t   yyNanoSecs;
static time_t	yyYear;
static MERIDIAN	yyMeridian;
static time_t	yyRelMonth;
static time_t	yyRelMinutes;
static time_t	yyRelSeconds;

long get_date_err;  /* Error return variable. Needed now that date can go <0 */
%}

%union {
    time_t		Number;
    double		Fraction;
    enum _MERIDIAN	Meridian;
}

%token	tAGO tSINCE tDAY tDAYZONE tID tMERIDIAN tMINUTE_UNIT tMONTH tMONTH_UNIT
%token	tSEC_UNIT tSNUMBER tUNUMBER tFRACTION tZONE tDST

%type	<Number>	tDAY tDAYZONE tMINUTE_UNIT tMONTH tMONTH_UNIT
%type	<Number>	tSEC_UNIT tSNUMBER tUNUMBER tZONE
%type   <Fraction>	tFRACTION
%type	<Meridian>	tMERIDIAN o_merid

%%

spec	: /* NULL */
	| spec item
	;

item	: time {
	    yyHaveTime++;
	}
	| zone {
	    yyHaveZone++;
	}
	| julian {
	    yyHaveJulian++;
	}
	| datetime {
	    yyHaveDate++;
	    yyHaveTime++;
	}
	| datetimez {
	    yyHaveDate++;
	    yyHaveTime++;
	    yyHaveZone++;
	}
	| date {
	    yyHaveDate++;
	}
	| day {
	    yyHaveDay++;
	}
	| rel {
	    yyHaveRel++;
	}
	| number
	;

time	: tUNUMBER tMERIDIAN {
	    if ($1 > 24) {
		yyHour = $1 / 100;
		yyMinutes = $1 % 100;
	    } else {
		yyHour = $1;
		yyMinutes = 0;
	    }
	    yySeconds = 0;
	    yyNanoSecs = 0;
	    yyMeridian = $2;
	}
	| tUNUMBER ':' tUNUMBER {
	    yyHour = $1;
	    yyMinutes = $3;
	    yySeconds = 0;
	    yyNanoSecs = 0;
	    yyMeridian = MER24;
	}
	| tUNUMBER ':' tUNUMBER o_merid {
	    yyHour = $1;
	    yyMinutes = $3;
	    yySeconds = 0;
	    yyNanoSecs = 0;
	    yyMeridian = $4;
	}
	| tUNUMBER ':' tUNUMBER tSNUMBER {
	    yyHour = $1;
	    yyMinutes = $3;
	    yyMeridian = MER24;
	    yyDSTmode = DSToff;
	    yyTimezone = - ($4 % 100 + ($4 / 100) * 60);
	}
	| tUNUMBER ':' tUNUMBER ':' tUNUMBER o_merid {
	    yyHour = $1;
	    yyMinutes = $3;
	    yySeconds = $5;
	    yyNanoSecs = 0;
	    yyMeridian = $6;
	}
	| tUNUMBER ':' tUNUMBER ':' tFRACTION {
	    yyHour = $1;
	    yyMinutes = $3;
	    yySeconds = (time_t)$5;
	    yyNanoSecs = (time_t)(1000000.0 * (($5 - (double)yySeconds ) + 0.0000005001));
	    yyMeridian = MER24;
	}
	| tUNUMBER ':' tUNUMBER ':' tUNUMBER tSNUMBER {
	    yyHour = $1;
	    yyMinutes = $3;
	    yySeconds = $5;
	    yyNanoSecs = 0;
	    yyMeridian = MER24;
	    yyDSTmode = DSToff;
	    yyTimezone = - ($6 % 100 + ($6 / 100) * 60);
	}
	;

zone	: tZONE {
	    yyTimezone = $1;
	    yyDSTmode = DSToff;
	}
	| tDAYZONE {
	    yyTimezone = $1;
	    yyDSTmode = DSTon;
	}
	|
	  tZONE tDST {
	    yyTimezone = $1;
	    yyDSTmode = DSTon;
	}
	;

day	: tDAY {
	    yyDayOrdinal = 1;
	    yyDayNumber = $1;
	}
	| tDAY ',' {
	    yyDayOrdinal = 1;
	    yyDayNumber = $1;
	}
	| tUNUMBER tDAY {
	    yyDayOrdinal = $1;
	    yyDayNumber = $2;
	}
	| tUNUMBER tDAY tSINCE {
	    yyDayOrdinal = $1;
	    yyDayNumber = $2;
	}
	| tUNUMBER tDAY tAGO {
	    yyDayOrdinal = 0 - $1;
	    yyDayNumber = $2;
	}
	;
datetimez : tMONTH tUNUMBER tUNUMBER ':' tUNUMBER ':' tUNUMBER tZONE tUNUMBER {
	    /* Format: MMM DDD HH:MM:SS ZZZ YYYY -- Std time zone incl. */
	    yyMonth = $1;
	    yyDay = $2;
	    yyHour = $3;
	    yyMinutes = $5;
	    yySeconds = $7;
	    yyNanoSecs = 0;
	    yyDSTmode = DSToff;
	    yyTimezone = $8;
	    yyYear = $9;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	| tMONTH tUNUMBER tUNUMBER ':' tUNUMBER ':' tUNUMBER tDAYZONE tUNUMBER {
	    /* Format: MMM DDD HH:MM:SS ZZZ YYYY -- DST time zone incl. */
	    yyMonth = $1;
	    yyDay = $2;
	    yyHour = $3;
	    yyMinutes = $5;
	    yySeconds = $7;
	    yyNanoSecs = 0;
	    yyDSTmode = DSTon;
	    yyTimezone = $8;
	    yyYear = $9;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	| tMONTH tUNUMBER tUNUMBER ':' tUNUMBER ':' tFRACTION tZONE tUNUMBER {
	    /* Format: MMM DDD HH:MM:SS.FFFFFF ZZZ YYYY -- Std time zone incl. */
	    yyMonth = $1;
	    yyDay = $2;
	    yyHour = $3;
	    yyMinutes = $5;
	    yySeconds = (time_t)$7;
	    yyNanoSecs = (time_t)(1000000.0 * (($7 - (double)yySeconds ) + 0.0000005001));
	    yyDSTmode = DSToff;
	    yyTimezone = $8;
	    yyYear = $9;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	| tMONTH tUNUMBER tUNUMBER ':' tUNUMBER ':' tFRACTION tDAYZONE tUNUMBER {
	    /* Format: MMM DDD HH:MM:SS.FFFFFF ZZZ YYYY --DST time zone incl. */
	    yyMonth = $1;
	    yyDay = $2;
	    yyHour = $3;
	    yyMinutes = $5;
	    yySeconds = (time_t)$7;
	    yyNanoSecs = (time_t)(1000000.0 * (($7 - (double)yySeconds ) + 0.0000005001));
	    yyDSTmode = DSTon;
	    yyTimezone = $8;
	    yyYear = $9;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	};

datetime : tMONTH tUNUMBER tUNUMBER ':' tUNUMBER ':' tUNUMBER tUNUMBER {
	    /* Format: MMM DDD HH:MM:SS YYYY  -- Local zone assumed. */
	    yyMonth = $1;
	    yyDay = $2;
	    yyHour = $3;
	    yyMinutes = $5;
	    yySeconds = $7;
	    yyNanoSecs = 0;
	    yyYear = $8;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	| tMONTH tUNUMBER tUNUMBER ':' tUNUMBER tUNUMBER {
	    /* Format: MMM DDD HH:MM:SS YYYY  -- Local zone assumed. */
	    yyMonth = $1;
	    yyDay = $2;
	    yyHour = $3;
	    yyMinutes = $5;
	    yySeconds = 0;
	    yyNanoSecs = 0;
	    yyYear = $6;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	| tMONTH tUNUMBER tUNUMBER ':' tUNUMBER {
	    /* Format: MMM DDD HH:MM:SS YYYY  -- Local zone assumed. */
	    yyMonth = $1;
	    yyDay = $2;
	    yyHour = $3;
	    yyMinutes = $5;
	    yySeconds = 0;
	    yyNanoSecs = 0;
	}
	| tMONTH tUNUMBER tUNUMBER ':' tUNUMBER ':' tFRACTION tUNUMBER {
	    /* Format: MMM DDD HH:MM:SS.FFFFFF YYYY  -- Local zone assumed. */
	    yyMonth = $1;
	    yyDay = $2;
	    yyHour = $3;
	    yyMinutes = $5;
	    yySeconds = (time_t)$7;
	    yyNanoSecs = (time_t)(1000000.0 * (($7 - (double)yySeconds ) + 0.0000005001));
	    yyYear = $8;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	};

date	: tUNUMBER '/' tUNUMBER {
            /* 5/31 or 31/05 */
	    if ($1 > 12) {
		/* Best guess European format. */
		yyMonth = $3;
		yyDay = $1;
	    } else {
		/* When in doubt US Format. */
		yyMonth = $1;
		yyDay = $3;
	    }
	}
	| tUNUMBER '/' tUNUMBER '/' tUNUMBER {
	    /* 5/31/02 or 31/05/02 */
	    if ($1 > 12) {
		/* Best guess European format. */
		yyMonth = $3;
		yyDay = $1;
	    } else {
		/* When in doubt US Format. */
		yyMonth = $1;
		yyDay = $3;
	    }
	    yyYear = $5;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	| tUNUMBER tSNUMBER tSNUMBER {
	    /* ISO 8601 format.  yyyy-mm-dd.  */
	    yyYear = $1;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	    yyMonth = -$2;
	    yyDay = -$3;
	}
	| tUNUMBER tUNUMBER tUNUMBER {
	    /* Really dumb format.  yyyy mm dd, mm dd yyyy, or dd mm yyyy.  */
	    if ($3 > 31 && $1 <= 12) {
		/* Must be mm dd yyyy */
		yyYear = $3;
		yyMonth = $1;
		yyDay = $2;
	    } else if ($3 > 31) {
		/* Must be dd mm yyyy */
		yyYear = $3;
		yyMonth = $2;
		yyDay = $1;
	    } else {
		/* Must be yyyy mm dd */
		yyYear = $1;
		yyMonth = $2;
		yyDay = $3;
	    }
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	| tUNUMBER tMONTH tSNUMBER {
	    /* e.g. 17-JUN-1992.  */
	    yyDay = $1;
	    yyMonth = $2;
	    yyYear = -$3;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	| tMONTH tUNUMBER {
	    /* May 5 */
	    yyMonth = $1;
	    yyDay = $2;
	}
	| tMONTH tUNUMBER ',' tUNUMBER {
	    /* eg: May 5, 2002 */
	    yyMonth = $1;
	    yyDay = $2;
	    yyYear = $4;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	| tMONTH tUNUMBER tUNUMBER {
	    /* eg: May 5 2002 */
	    yyMonth = $1;
	    yyDay = $2;
	    yyYear = $3;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	| tUNUMBER tMONTH {
	    /* 5 May */
	    yyMonth = $2;
	    yyDay = $1;
	}
	| tUNUMBER tMONTH tUNUMBER {
	    /* 1 Jan 2002 */
	    yyMonth = $2;
	    yyDay = $1;
	    yyYear = $3;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	;

julian	: tFRACTION {
	    /* Julian Date yyyy.ddd */
	    yyJulian = (((long)(($1 + 0.00005001) * 1000)) % 1000);
	    yyYear = (long)$1;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	}
	;

rel	: relunit tAGO {
	    yyRelSeconds = -yyRelSeconds;
	    yyRelMinutes = -yyRelMinutes;
	    yyRelMonth = -yyRelMonth;
	}
        | relunit tSINCE {
	    yyRelSeconds = yyRelSeconds;
	    yyRelMinutes = yyRelMinutes;
	    yyRelMonth = yyRelMonth;
	}
	| relunit
	;

relunit	: tUNUMBER tMINUTE_UNIT {
	    yyRelMinutes += $1 * $2;
	}
	| tSNUMBER tMINUTE_UNIT {
	    yyRelMinutes += $1 * $2;
	}
	| tMINUTE_UNIT {
	    yyRelMinutes += $1;
	}
	| tSNUMBER tSEC_UNIT {
	    yyRelSeconds += $1;
	}
	| tUNUMBER tSEC_UNIT {
	    yyRelSeconds += $1;
	}
	| tSEC_UNIT {
	    yyRelSeconds++;
	}
	| tSNUMBER tMONTH_UNIT {
	    yyRelMonth += $1 * $2;
	}
	| tUNUMBER tMONTH_UNIT {
	    yyRelMonth += $1 * $2;
	}
	| tMONTH_UNIT {
	    yyRelMonth += $1;
    }
    ;

number	: tUNUMBER {
	if (yyHaveTime && yyHaveDate && !yyHaveRel) {
	    yyYear = $1;
	    if (yyYear < 1800 && yyYear > 55)
		yyYear += 1900;
	    else if (yyYear < 1800)
		yyYear += 2000;
	    if (yyYear >= 1800)
		yyYear -= 1900;
	} else {
	    if ($1 > 10000) {
		yyHaveDate++;
		yyDay= ($1)%100;
		yyMonth= ($1/100)%100;
		yyYear = $1/10000;
		if (yyYear < 1800 && yyYear > 55)
		    yyYear += 1900;
		else if (yyYear < 1800)
		    yyYear += 2000;
		if (yyYear >= 1800)
		    yyYear -= 1900;
	    } else {
		yyHaveTime++;
		if ($1 < 100) {
		    yyHour = $1;
		    yyMinutes = 0;
		} else {
		    yyHour = $1 / 100;
		    yyMinutes = $1 % 100;
		}
		yySeconds = 0;
		yyMeridian = MER24;
	    }
	}
    }
    ;

o_merid	: /* NULL */ {
	    $$ = MER24;
	}
	| tMERIDIAN {
	    $$ = $1;
	}
	;

%%

/* Month and day table. */
static TABLE const MonthDayTable[] = {
    { "january",	tMONTH,  1 },
    { "february",	tMONTH,  2 },
    { "march",		tMONTH,  3 },
    { "april",		tMONTH,  4 },
    { "may",		tMONTH,  5 },
    { "june",		tMONTH,  6 },
    { "july",		tMONTH,  7 },
    { "august",		tMONTH,  8 },
    { "september",	tMONTH,  9 },
    { "sept",		tMONTH,  9 },
    { "october",	tMONTH, 10 },
    { "november",	tMONTH, 11 },
    { "december",	tMONTH, 12 },
    { "sunday",		tDAY, 0 },
    { "sun",		tDAY, 0 },
    { "monday",		tDAY, 1 },
    { "mon",		tDAY, 1 },
    { "tuesday",	tDAY, 2 },
    { "tues",		tDAY, 2 },
    { "wednesday",	tDAY, 3 },
    { "wednes",		tDAY, 3 },
    { "wed",		tDAY, 3 },
    { "thursday",	tDAY, 4 },
    { "thurs",		tDAY, 4 },
    { "thur",		tDAY, 4 },
    { "friday",		tDAY, 5 },
    { "fri",		tDAY, 5 },
    { "saturday",	tDAY, 6 },
    { "sat",		tDAY, 6 },
    { "shabbat",	tDAY, 6 },
    { NULL }
};

/* Time units table. */
static TABLE const UnitsTable[] = {
    { "year",		tMONTH_UNIT,	12 },
    { "month",		tMONTH_UNIT,	1 },
    { "fortnight",	tMINUTE_UNIT,	14 * 24 * 60 },
    { "week",		tMINUTE_UNIT,	7 * 24 * 60 },
    { "day",		tMINUTE_UNIT,	1 * 24 * 60 },
    { "hour",		tMINUTE_UNIT,	60 },
    { "minute",		tMINUTE_UNIT,	1 },
    { "min",		tMINUTE_UNIT,	1 },
    { "second",		tSEC_UNIT,	1 },
    { "sec",		tSEC_UNIT,	1 },
    { NULL }
};

/* Assorted relative-time words. */
static TABLE const OtherTable[] = {
    { "tomorrow",	tMINUTE_UNIT,	1 * 24 * 60 },
    { "yesterday",	tMINUTE_UNIT,	-1 * 24 * 60 },
    { "today",		tMINUTE_UNIT,	0 },
    { "now",		tMINUTE_UNIT,	0 },
    { "last",		tUNUMBER,	-1 },
    { "this",		tUNUMBER,	0 },
    { "next",		tUNUMBER,	1 },
    { "first",		tUNUMBER,	1 },
/*  { "second",		tUNUMBER,	2 }, *//* Clash with time unit */
    { "third",		tUNUMBER,	3 },
    { "fourth",		tUNUMBER,	4 },
    { "fifth",		tUNUMBER,	5 },
    { "sixth",		tUNUMBER,	6 },
    { "seventh",	tUNUMBER,	7 },
    { "eighth",		tUNUMBER,	8 },
    { "ninth",		tUNUMBER,	9 },
    { "tenth",		tUNUMBER,	10 },
    { "eleventh",	tUNUMBER,	11 },
    { "twelfth",	tUNUMBER,	12 },
    { "one",		tUNUMBER,	1 },
    { "two",		tUNUMBER,	2 },
    { "three",		tUNUMBER,	3 },
    { "four",		tUNUMBER,	4 },
    { "five",		tUNUMBER,	5 },
    { "six",		tUNUMBER,	6 },
    { "seven",		tUNUMBER,	7 },
    { "eight",		tUNUMBER,	8 },
    { "nine",		tUNUMBER,	9 },
    { "ten",		tUNUMBER,	10 },
    { "eleven",		tUNUMBER,	11 },
    { "twelve",		tUNUMBER,	12 },
    { "since",          tSINCE, 1 },
    { "after",          tSINCE, 1 },
    { "hence",          tSINCE, 1 },
    { "to come",        tSINCE, 1 },
    { "ago",		tAGO,	1 },
    { "past",		tAGO,	1 },
    { "before",		tAGO,	1 },
    { "prior to",	tAGO,	1 },
    { NULL }
};

/* The timezone table. */
/* Some of these are commented out because a time_t can't store a float. */
static TABLE const TimezoneTable[] = {
    { "utc",	tZONE,     HOUR( 0) },  /* Universal Coordinated Time */
    { "gmt",	tZONE,     HOUR( 0) },	/* Greenwich Mean -- not PC use UTC */
    { "ut",	tZONE,     HOUR( 0) },	/* Universal (Coordinated) */
    { "wet",	tZONE,     HOUR( 0) },	/* Western European */
    { "bst",	tDAYZONE,  HOUR( 0) },	/* British Summer */
    { "wat",	tZONE,     HOUR( 1) },	/* West Africa */
    { "at",	tZONE,     HOUR( 2) },	/* Azores */
#if	0
    /* For completeness.  BST is also British Summer, and GST is
     * also Guam Standard. */
    { "bst",	tZONE,     HOUR( 3) },	/* Brazil Standard */
    { "gst",	tZONE,     HOUR( 3) },	/* Greenland Standard */
#endif
#if 0
    { "nft",	tZONE,     HOUR(3.5) },	/* Newfoundland */
    { "nst",	tZONE,     HOUR(3.5) },	/* Newfoundland Standard */
    { "ndt",	tDAYZONE,  HOUR(3.5) },	/* Newfoundland Daylight */
#endif
    { "ast",	tZONE,     HOUR( 4) },	/* Atlantic Standard */
    { "adt",	tDAYZONE,  HOUR( 4) },	/* Atlantic Daylight */
    { "est",	tZONE,     HOUR( 5) },	/* Eastern Standard */
    { "edt",	tDAYZONE,  HOUR( 5) },	/* Eastern Daylight */
    { "cst",	tZONE,     HOUR( 6) },	/* Central Standard */
    { "cdt",	tDAYZONE,  HOUR( 6) },	/* Central Daylight */
    { "mst",	tZONE,     HOUR( 7) },	/* Mountain Standard */
    { "mdt",	tDAYZONE,  HOUR( 7) },	/* Mountain Daylight */
    { "pst",	tZONE,     HOUR( 8) },	/* Pacific Standard */
    { "pdt",	tDAYZONE,  HOUR( 8) },	/* Pacific Daylight */
    { "yst",	tZONE,     HOUR( 9) },	/* Yukon Standard */
    { "ydt",	tDAYZONE,  HOUR( 9) },	/* Yukon Daylight */
    { "hst",	tZONE,     HOUR(10) },	/* Hawaii Standard */
    { "hdt",	tDAYZONE,  HOUR(10) },	/* Hawaii Daylight */
    { "cat",	tZONE,     HOUR(10) },	/* Central Alaska */
    { "ahst",	tZONE,     HOUR(10) },	/* Alaska-Hawaii Standard */
    { "nt",	tZONE,     HOUR(11) },	/* Nome */
    { "idlw",	tZONE,     HOUR(12) },	/* International Date Line West */
    { "cet",	tZONE,     -HOUR(1) },	/* Central European */
    { "met",	tZONE,     -HOUR(1) },	/* Middle European */
    { "mewt",	tZONE,     -HOUR(1) },	/* Middle European Winter */
    { "mest",	tDAYZONE,  -HOUR(1) },	/* Middle European Summer */
    { "swt",	tZONE,     -HOUR(1) },	/* Swedish Winter */
    { "sst",	tDAYZONE,  -HOUR(1) },	/* Swedish Summer */
    { "fwt",	tZONE,     -HOUR(1) },	/* French Winter */
    { "fst",	tDAYZONE,  -HOUR(1) },	/* French Summer */
    { "eet",	tZONE,     -HOUR(2) },	/* Eastern Europe, USSR Zone 1 */
    { "bt",	tZONE,     -HOUR(3) },	/* Baghdad, USSR Zone 2 */
#if 0
    { "it",	tZONE,     -HOUR(3.5) },/* Iran */
#endif
    { "zp4",	tZONE,     -HOUR(4) },	/* USSR Zone 3 */
    { "zp5",	tZONE,     -HOUR(5) },	/* USSR Zone 4 */
#if 0
    { "ist",	tZONE,     -HOUR(5.5) },/* Indian Standard */
#endif
    { "zp6",	tZONE,     -HOUR(6) },	/* USSR Zone 5 */
#if	0
    /* For completeness.  NST is also Newfoundland Stanard, and SST is
     * also Swedish Summer. */
    { "nst",	tZONE,     -HOUR(6.5) },/* North Sumatra */
    { "sst",	tZONE,     -HOUR(7) },	/* South Sumatra, USSR Zone 6 */
#endif	/* 0 */
    { "wast",	tZONE,     -HOUR(7) },	/* West Australian Standard */
    { "wadt",	tDAYZONE,  -HOUR(7) },	/* West Australian Daylight */
#if 0
    { "jt",	tZONE,     -HOUR(7.5) },/* Java (3pm in Cronusland!) */
#endif
    { "cct",	tZONE,     -HOUR(8) },	/* China Coast, USSR Zone 7 */
    { "jst",	tZONE,     -HOUR(9) },	/* Japan Standard, USSR Zone 8 */
#if 0
    { "cast",	tZONE,     -HOUR(9.5) },/* Central Australian Standard */
    { "cadt",	tDAYZONE,  -HOUR(9.5) },/* Central Australian Daylight */
#endif
    { "east",	tZONE,     -HOUR(10) },	/* Eastern Australian Standard */
    { "eadt",	tDAYZONE,  -HOUR(10) },	/* Eastern Australian Daylight */
    { "gst",	tZONE,     -HOUR(10) },	/* Guam Standard, USSR Zone 9 */
    { "nzt",	tZONE,     -HOUR(12) },	/* New Zealand */
    { "nzst",	tZONE,     -HOUR(12) },	/* New Zealand Standard */
    { "nzdt",	tDAYZONE,  -HOUR(12) },	/* New Zealand Daylight */
    { "idle",	tZONE,     -HOUR(12) },	/* International Date Line East */
    {  NULL  }
};

/* Military timezone table. */
static TABLE const MilitaryTable[] = {
    { "a",	tZONE,	HOUR(  1) },
    { "b",	tZONE,	HOUR(  2) },
    { "c",	tZONE,	HOUR(  3) },
    { "d",	tZONE,	HOUR(  4) },
    { "e",	tZONE,	HOUR(  5) },
    { "f",	tZONE,	HOUR(  6) },
    { "g",	tZONE,	HOUR(  7) },
    { "h",	tZONE,	HOUR(  8) },
    { "i",	tZONE,	HOUR(  9) },
    { "k",	tZONE,	HOUR( 10) },
    { "l",	tZONE,	HOUR( 11) },
    { "m",	tZONE,	HOUR( 12) },
    { "n",	tZONE,	HOUR(- 1) },
    { "o",	tZONE,	HOUR(- 2) },
    { "p",	tZONE,	HOUR(- 3) },
    { "q",	tZONE,	HOUR(- 4) },
    { "r",	tZONE,	HOUR(- 5) },
    { "s",	tZONE,	HOUR(- 6) },
    { "t",	tZONE,	HOUR(- 7) },
    { "u",	tZONE,	HOUR(- 8) },
    { "v",	tZONE,	HOUR(- 9) },
    { "w",	tZONE,	HOUR(-10) },
    { "x",	tZONE,	HOUR(-11) },
    { "y",	tZONE,	HOUR(-12) },
    { "z",	tZONE,	HOUR(  0) },
    { NULL }
};




/* ARGSUSED */
static int yyerror(char *s)
{
    char *t;
    t=s;
    s=(char*)0;

    return 0;
}


static int LookupWord(char *buff)
{
    register char	*p;
    register char	*q;
    register const TABLE	*tp;
    int			i;
    int			abbrev;

    /* Make it lowercase. */
    for (p = buff; *p; p++)
	if (isupper(*p))
	    *p = tolower(*p);

    if (strcmp(buff, "am") == 0 ||
	strcmp(buff, "a.m.") == 0)
    {
	yylval.Meridian = MERam;
	return tMERIDIAN;
    } else if (strcmp(buff, "pm") == 0 ||
	       strcmp(buff, "p.m.") == 0)
    {
	yylval.Meridian = MERpm;
	return tMERIDIAN;
    } else if (strcmp( buff, "midnight" ) == 0 ||
	       strcmp( buff, "mid" ) == 0)
    {
	yylval.Meridian = MERmidn;
	return tMERIDIAN;
    } else if (strcmp( buff, "noon" ) == 0)
    {
	yylval.Meridian = MERnoon;
	return tMERIDIAN;
    }

    /* See if we have an abbreviation for a month. */
    if (strlen(buff) == 3)
	abbrev = 1;
    else if (strlen(buff) == 4 && buff[3] == '.') {
	abbrev = 1;
	buff[3] = '\0';
    }
    else
	abbrev = 0;

    for (tp = MonthDayTable; tp->name; tp++) {
	if (abbrev) {
	    if (strncmp(buff, tp->name, 3) == 0) {
		yylval.Number = tp->value;
		return tp->type;
	    }
	} else if (strcmp(buff, tp->name) == 0) {
	    yylval.Number = tp->value;
	    return tp->type;
	}
    }

    /* Strip off any plural and try the month-day name table again. */
    i = strlen(buff) - 1;
    if (buff[i] == 's' && !abbrev) {
	buff[i] = '\0';
	for (tp = MonthDayTable; tp->name; tp++) {
	    if (strcmp(buff, tp->name) == 0) {
		yylval.Number = tp->value;
		return tp->type;
	    }
	}
	buff[i] = 's';		/* Put back for further testing below. */
    }

    for (tp = TimezoneTable; tp->name; tp++)
	if (strcmp(buff, tp->name) == 0) {
	    yylval.Number = tp->value;
	    return tp->type;
	}

    if (strcmp(buff, "dst") == 0) 
	return tDST;

    for (tp = UnitsTable; tp->name; tp++)
	if (strcmp(buff, tp->name) == 0) {
	    yylval.Number = tp->value;
	    return tp->type;
	}

    /* Strip off any plural and try the units table again. */
    i = strlen(buff) - 1;
    if (buff[i] == 's') {
	buff[i] = '\0';
	for (tp = UnitsTable; tp->name; tp++)
	    if (strcmp(buff, tp->name) == 0) {
		yylval.Number = tp->value;
		return tp->type;
	    }
	buff[i] = 's';		/* Put back for "this" in OtherTable. */
    }

    for (tp = OtherTable; tp->name; tp++)
	if (strcmp(buff, tp->name) == 0) {
	    yylval.Number = tp->value;
	    return tp->type;
	}

    /* Military timezones. */
    if (buff[1] == '\0' && isalpha(*buff)) {
	for (tp = MilitaryTable; tp->name; tp++)
	    if (strcmp(buff, tp->name) == 0) {
		yylval.Number = tp->value;
		return tp->type;
	    }
    }

    /* Drop out any periods and try the timezone table again. */
    for (i = 0, p = q = buff; *q; q++)
	if (*q != '.')
	    *p++ = *q;
	else
	    i++;
    *p = '\0';
    if (i)
	for (tp = TimezoneTable; tp->name; tp++)
	    if (strcmp(buff, tp->name) == 0) {
		yylval.Number = tp->value;
		return tp->type;
	    }

    return tID;
}


static int yylex( )
{
    register char	c;
    register char	*p;
    char		buff[20];
    int			Count;
    int			sign, sawfrac = 0;
    double		temp, fdiv = 10.0;

    for ( ; ; ) {
	while (isspace(*yyInput))
	    yyInput++;

	if (isdigit(c = *yyInput) || c == '-' || c == '+' || c == '.') {
	    if (c == '-' || c == '+') {
		sign = c == '-' ? -1 : 1;
		if (!isdigit(*++yyInput))
		    /* skip the '-' sign */
		    continue;
	    }
	    else
		sign = 0;
	    yylval.Number = 0;
	    for (;;) {
		c = *yyInput++;
		if (isdigit( c ))
		    if (!sawfrac)
			yylval.Number = 10 * yylval.Number + c - '0';
		    else {
			yylval.Fraction += ((double)(c - '0')) / fdiv;
			fdiv *= 10.0;
		    }
		else if (c == '.' && !sawfrac) {
		    sawfrac = 1;
		    temp = yylval.Number;
		    yylval.Fraction = temp;
		} else
		    break;
	    }

	    yyInput--;
	    if (sawfrac) {
		if (sign < 0)
		    yylval.Fraction = -yylval.Fraction;
		return tFRACTION;
	    } else {
		if (sign < 0)
		    yylval.Number = -yylval.Number;
		return sign ? tSNUMBER : tUNUMBER;
	    }
	}
	if (isalpha(c)) {
	    for (p = buff; isalpha(c = *yyInput++) || c == '.'; )
		if (p < &buff[sizeof buff - 1])
		    *p++ = c;
	    *p = '\0';
	    yyInput--;
	    return LookupWord(buff);
	}
	if (c != '(')
	    return *yyInput++;
	Count = 0;
	do {
	    c = *yyInput++;
	    if (c == '\0')
		return c;
	    if (c == '(')
		Count++;
	    else if (c == ')')
		Count--;
	} while (Count > 0);
    }
}

#define TM_YEAR_ORIGIN 1900

/* Yield A - B, measured in seconds.  */
static long difftm ( struct tm *a, struct tm *b )
{
  int ay = a->tm_year + (TM_YEAR_ORIGIN - 1);
  int by = b->tm_year + (TM_YEAR_ORIGIN - 1);
  int days = (
	      /* difference in day of year */
	      a->tm_yday - b->tm_yday
	      /* + intervening leap days */
	      +  ((ay >> 2) - (by >> 2))
	      -  (ay/100 - by/100)
	      +  ((ay/100 >> 2) - (by/100 >> 2))
	      /* + difference in years * 365 */
	      +  (long)(ay-by) * 365
	      );
  return (60*(60*(24*days + (a->tm_hour - b->tm_hour))
	      + (a->tm_min - b->tm_min))
	  + (a->tm_sec - b->tm_sec));
}

/* -ASK- Return minutes west of GMT given lcl & gmt */
static long CalcTz( struct tm *gmt, struct tm *lcl )
{
    long secs = difftm( gmt, lcl );
    enum {halfday=43200, wholeday=86400};

    secs %= wholeday;

    if (secs > halfday)
	secs = (halfday - (secs - halfday)) * -1;

    return (secs / 60);
}

static int MonthDays[13] = { 0, 31, 59, 90, 120, 151, 181, 212, 243, 273,
			     304, 334, 365 };
static int MonthDaysLeap[13] = { 0, 31, 60, 91, 121, 152, 182, 213, 244,
				 274, 305, 335, 366 };
static int OneMonthDays[12] = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31,
				30, 31 };
static int OneMonthDaysLeap[12] = { 31, 29, 31, 30, 31, 30, 31, 31, 30, 31,
				    30, 31 };

/* -ASK- Validate fields of a tm structure for sanity. */
long gdt_Validate_Tm( struct tm *tm )
{
    long retval = 0;
    int *OMD, adj_yr, ydays;

    if (tm->tm_sec > 60)
	retval |= GDT_SecsBad;
    if (tm->tm_min > 60)
	retval |= GDT_MinsBad;
    if (tm->tm_hour >= 24)
	retval |= GDT_HourBad;
    if (tm->tm_year < -100)
	retval |= GDT_YearBad;
    if (tm->tm_mon < 0 || tm->tm_mon >= 12)
	retval |= GDT_MonBad;
    adj_yr = tm->tm_year + 1900;
    if ((adj_yr % 400) == 0 ||
	((adj_yr % 100) != 0 && (adj_yr % 4) ==0))
	OMD=OneMonthDaysLeap;
    else
	OMD=OneMonthDays;
    if (tm->tm_mday > OMD[tm->tm_mon])
	retval |= GDT_MDayBad;
    if (tm->tm_wday < 0 || tm->tm_wday > 6)
	retval |= GDT_WDayBad;
    if ((adj_yr % 400) == 0 ||
	((adj_yr % 100) != 0 && (adj_yr % 4) ==0))
	ydays = 365;
    else
	ydays = 364;
    if (tm->tm_yday < 0 || tm->tm_yday > ydays)
	retval |= GDT_YDayBad;

    if (retval != 0) {
	get_date_err |= retval;
	return -1;
    } else
	return 0;
}

static const char RCSHeader[] = "@(#)$Header: getdateandtime.y,v 1.2 2002/10/16 20:33:20 robocop Exp $";
static const char RCSWhat[] = "$What: <@(#) getdateandtime.y,v	 1.2 > $ $Date: 2002/10/16 20:33:20 $";
static const char RCSCompile[] = "@(#)$cc: " __FILE__ " " __DATE__ " " __TIME__ " $";


/*
 *
 * Parameter 'now' is a pointer to a pointer to struct gdt.  If *now == (struct
 * gdt *)NULL a pointer to a static struct is returned, the contents should be
 * used or copied immediately as subsequent calls will overwrite the contents.
 *
 * The resulting converted time is returned in the location supplied by now as
 * a struct gdt.  Dates from 1800-1-1 00:00:00.000000 and forward are handled
 * correctly now.  Note that dates <1799-1-1 12:59:59.999999 are treated as two
 * digit years traditionally are (ie add 1900) so 1799-1-1 is converted as
 * 3699-1-1.  For consistency with standard practice 2 digit years < 55 are
 * converted by adding 2000 while all other short-hand years add 1900 as above.
 * This calculation is now distributed, a later update should can it into a
 * single adjustment function so users can configure it.
 *  */

long get_date_and_time(char *p, gdt_t **now)
{
    gdt_t		*gtm;
    long		retval = 0;
    struct tm		*tm, *gmt;
    static gdt_t	ftz;
    time_t		Start;
    time_t		tod, tmp;
    int			years, adj_yr, lst_yr, ii, *MDays;

    get_date_err = 0;
    yyInput = p;
    if (*now == NULL) {
	*now = &ftz;
    }
    (void)time((time_t *)&Start);

    /* Get a base time in UTC to initialize . */
    if (! (gmt = gmtime((time_t *)&Start))) {
	get_date_err |= GDT_BaseBad;
	retval--;

	return retval;
    }
    (**now).tm = *gmt;  /* Copy base time structure data to return pointer. */
    gmt = &((*now)->tm);  /* Point to the embedded (struct tm) */
    (**now).nsecs = 0;
    
    /* Get a base time in local time. */
    if (! (tm = localtime((time_t *)&Start))) {
	get_date_err = GDT_BaseBad;
	retval--;

	return retval;
    }

    /* Make the return pointer the one we use from now on. */
    gtm = *now;

    yyYear = gtm->tm.tm_year;
    yyMonth = gtm->tm.tm_mon + 1;
    yyDay = gtm->tm.tm_mday;
    gtm->tm.tm_isdst = tm->tm_isdst;
    yyDSTmode = (DSTMODE)gtm->tm.tm_isdst;
    gtm->tz = CalcTz( gmt, tm ) + (tm->tm_isdst ? 60 : 0);
    yyTimezone = gtm->tz;
    
    yyHour = gtm->tm.tm_hour;
    yyMinutes = gtm->tm.tm_min;
  
    yySeconds = gtm->tm.tm_sec;
    yyNanoSecs = (time_t)gtm->nsecs;
    yyMeridian = MER24;
    yyRelSeconds = 0;
    yyRelMinutes = 0;
    yyRelMonth = 0;
    yyHaveDate = 0;
    yyHaveDay = 0;
    yyHaveRel = 0;
    yyHaveTime = 0;
    yyHaveZone = 0;

    if (yyparse()
     || yyHaveTime > 1 || yyHaveZone > 1 || yyHaveDate > 1 || yyHaveDay > 1) {
	get_date_err = GDT_ParsBad;  /* Bad date format during parse. */
	retval--;

	return retval;
    }

    gtm->tz = yyTimezone;

    if (yyHaveDate || yyHaveTime || yyHaveDay) {
	gtm->tm.tm_year = yyYear;
	gtm->tm.tm_mon = yyMonth - 1;
	gtm->tm.tm_mday = yyDay;
	if (yyMeridian == MERnoon && yyHour < 12) {
	    yyMeridian = MERpm;
	} else if (yyMeridian == MERmidn && yyHour <= 12) {
	    yyMeridian = MERam;
	} else if (yyMeridian == MERmidn || yyMeridian == MERnoon) {
	    yyMeridian = MER24;
	}
	if (yyMeridian == MERpm && yyHour < 12)
	    gtm->tm.tm_hour = yyHour + 12;
	else if (yyMeridian == MERam && yyHour == 12)
	    gtm->tm.tm_hour = yyHour - 12;
	else if (yyMeridian == MERmidn && yyHour == 12)
	    gtm->tm.tm_hour = 0;
	else
	    gtm->tm.tm_hour = yyHour;
	gtm->tm.tm_min = yyMinutes;
	gtm->tm.tm_sec = yySeconds;
	gtm->nsecs = yyNanoSecs;
	if (yyMeridian == MER24 &&
	    yyHour == 24 &&
	    yyMinutes == 0 &&
	    yySeconds == 0 &&
	    yyNanoSecs == 0)
	{
	    gtm->tm.tm_hour = 0;
	    gtm->tm.tm_mday++;
	    gtm->tm.tm_yday++;
	}
	gtm->tm.tm_isdst = yyDSTmode;
	adj_yr = gtm->tm.tm_year + 1900;
	if ((adj_yr % 400) == 0 ||
	    ((adj_yr % 100) != 0 && (adj_yr % 4) ==0)) {
	    MDays = MonthDaysLeap;
	} else {
	    MDays = MonthDays;
	}
	gtm->tm.tm_yday = MDays[gtm->tm.tm_mon] + gtm->tm.tm_mday - 1;
	/* Verify hard entered dates. */
	retval -= gdt_Validate_Tm( &gtm->tm );
    } else if (yyHaveJulian) {
	gtm->tm.tm_year = yyYear;
	gtm->tm.tm_yday = yyJulian - 1;
	/* Verify hard entered Julian dates. */
	retval -= gdt_Validate_Tm( &gtm->tm );
    }

    if (yyRelMinutes < 0) {
	if (yyRelMinutes <= -1440) {
	    gtm->tm.tm_yday += (yyRelMinutes / 1440);
	    yyRelMinutes %= 1440;
	}
    }
    if (yyRelMinutes > 0) {
	if (yyRelMinutes >= 1440) {
	    gtm->tm.tm_yday += (yyRelMinutes / 1440);
	    yyRelMinutes %= 1440;
	}
    }
    if (yyRelMinutes) {
	gtm->tm.tm_hour += (yyRelMinutes / 60L);
	gtm->tm.tm_min  += (yyRelMinutes % 60L);
    }
    if (yyRelSeconds < 0) {
	if (yyRelSeconds <= -86400) {
	    gtm->tm.tm_yday += (yyRelSeconds / 86400);
	    yyRelSeconds %= 86400;
	}
    }
    if (yyRelSeconds > 0) {
	if (yyRelSeconds >= 86400) {
	    gtm->tm.tm_yday += (yyRelSeconds / 86400);
	    yyRelSeconds %= 86400;
	}
    }
    if (yyRelSeconds) {
	gtm->tm.tm_hour += (yyRelSeconds / 3600L);
	gtm->tm.tm_min  += ((yyRelSeconds / 60L) % 60L);
	gtm->tm.tm_sec  += (yyRelSeconds % 60L);
    }
    if (yyRelMonth) {
	long months, month;

	month = gtm->tm.tm_mon;
	if (yyRelMonth > 0) {
	    adj_yr = gtm->tm.tm_year + 1900;
	    for (months=yyRelMonth; months > 0; months--) {
		if ((adj_yr % 400) == 0 ||
		    ((adj_yr % 100) != 0 && (adj_yr % 4) ==0))
		    MDays = OneMonthDaysLeap;
		else
		    MDays = OneMonthDays;
		gtm->tm.tm_yday += MDays[month];
		month++;
		if (month >= 12) {
		    adj_yr++;
		    month = 0;
		}
	    }
	} else {
	    adj_yr = gtm->tm.tm_year + 1900;
	    for (months=yyRelMonth; months < 0; months++) {
		month--;
		if (month < 0)
		    month = 11;
		if ((adj_yr % 400) == 0 ||
		    ((adj_yr % 100) != 0 && (adj_yr % 4) ==0))
		    MDays = OneMonthDaysLeap;
		else
		    MDays = OneMonthDays;
		gtm->tm.tm_yday -= MDays[month];
		if (month <= 0) {
		    adj_yr--;
		}
	    }
	}
    }

    /* Back out timezone so we return GMT always for sorting and comparison. */
    if (yyHaveTime)
	gtm->tm.tm_min += (gtm->tz - (gtm->tm.tm_isdst ? 60 : 0));

    /* Relative day of the week adjustment. */
    if (yyHaveDay && !yyHaveDate) {
	int adj, diff;

	diff = (yyDayNumber - gtm->tm.tm_wday);
	adj = abs(diff);

	if (yyDayOrdinal >= 0) {
	    if (diff < 0) {
		gtm->tm.tm_yday += (7 - adj);
		gtm->tm.tm_mday += (7 - adj);
	    } else if (diff > 0) {
		gtm->tm.tm_yday += adj;
		gtm->tm.tm_mday += adj;
	    }
	    if (yyDayOrdinal != 0 && diff != 0)
		yyDayOrdinal--;
	} else {
	    if (diff > 0) {
		gtm->tm.tm_yday -= (7 - adj);
		gtm->tm.tm_mday -= (7 - adj);
	    } else if (diff < 0) {
		gtm->tm.tm_yday -= adj;
		gtm->tm.tm_mday -= adj;
	    }
	    if (yyDayOrdinal != 0 && diff != 0)
		yyDayOrdinal++;
	}
	gtm->tm.tm_yday += (7 * yyDayOrdinal);
	gtm->tm.tm_mday += (7 * yyDayOrdinal);
	gtm->tm.tm_wday = yyDayNumber;
    }

    /* Date normalization coding */
    /* Adjust seconds < 0 */
    if (gtm->tm.tm_sec < 0) {
	gtm->tm.tm_min += ((gtm->tm.tm_sec / 60L) - 1);
	gtm->tm.tm_sec = (gtm->tm.tm_sec % 60) + 60;
    }
    /* Adjust minutes < 0 */
    if (gtm->tm.tm_min < 0) {
	gtm->tm.tm_hour += ((gtm->tm.tm_min / 60L) - 1);
	gtm->tm.tm_min  = (gtm->tm.tm_min % 60) + 60;
    }
    /* Adjust hours < 0 */
    if (gtm->tm.tm_hour < 0) {
	gtm->tm.tm_yday += ((gtm->tm.tm_hour / 24L) - 1);
	gtm->tm.tm_hour = (gtm->tm.tm_hour % 24) + 24;
    }
    /* Adjust yday < 0 */
    while (gtm->tm.tm_yday < 0) {
	gtm->tm.tm_year--;
	adj_yr = gtm->tm.tm_year + 1900;
	if ((adj_yr % 400) == 0 ||
	    ((adj_yr % 100) != 0 && (adj_yr % 4) ==0))
	{
	    gtm->tm.tm_yday += 366; /* Leap year */
	} else {
	    gtm->tm.tm_yday += 365; /* Non-leap year */
	}
    }
    /*Adjust seconds >= minute */
    if (gtm->tm.tm_sec > 59) {
	gtm->tm.tm_min += (gtm->tm.tm_sec / 60L);
	gtm->tm.tm_sec %= 60;
    }
    /* Adjust minutes >= hour */
    if (gtm->tm.tm_min > 59) {
	gtm->tm.tm_hour += (gtm->tm.tm_min / 60L);
	gtm->tm.tm_min %= 60;
    }
    /* Adjust hours >= day */
    if (gtm->tm.tm_hour > 23) {
	gtm->tm.tm_yday += (gtm->tm.tm_hour / 24L);
	gtm->tm.tm_hour %= 24;
    }
    
    /* Adjust ydays >= full year. */
    {
	long ydays, year;

	adj_yr = gtm->tm.tm_year + 1900;
	if ((adj_yr % 400) == 0 ||
	    ((adj_yr % 100) != 0 && (adj_yr % 4) ==0))
	    ydays = 366;	/* Leap year. */
	else
	    ydays = 365;	/* Non-leap year. */
	if (gtm->tm.tm_yday >= ydays) {
	    years = 1 + (gtm->tm.tm_yday - 365) / 365;
	    if (years >= 365)
		years += years / 365;
	    while (gtm->tm.tm_yday >= ydays) {
		gtm->tm.tm_yday -= ydays;
		gtm->tm.tm_year++;
		adj_yr++;
		if (((adj_yr % 400) == 0 ||
		    ((adj_yr % 100) != 0 && (adj_yr % 4) ==0))/* &&
		    (gtm->tm.tm_yday %= ydays) > 59 */)
		    ydays = 366;	/* Leap year. */
		else
		    ydays = 365;	/* Non-leap year. */
	    }
	}
    }

    /* Day of the week calculation. */
    adj_yr = gtm->tm.tm_year + 1900;
    gtm->tm.tm_wday = 2;
    for (ii=1800; ii<=adj_yr; ii++) {
	gtm->tm.tm_wday++;
	lst_yr = ii - 1;
	if ((lst_yr % 400) == 0 ||
	    ((lst_yr % 100) != 0 && (lst_yr % 4) ==0))
	    gtm->tm.tm_wday++;
    }
    gtm->tm.tm_wday += gtm->tm.tm_yday;
    gtm->tm.tm_wday %= 7;


    /* Adjust mon to agree with yday */
    adj_yr = gtm->tm.tm_year + 1900;
    if ((adj_yr % 400) == 0 ||
	((adj_yr % 100) != 0 && (adj_yr % 4) ==0))
	MDays = MonthDaysLeap;
    else
	MDays = MonthDays;
    for (ii=1; ii <= 12 && gtm->tm.tm_yday >= MDays[ii]; ii++)
	;
    if (ii <= 12)
	gtm->tm.tm_mon = ii-1;

    /* Now just convert yday to mon & mday. -- ASK */

    gtm->tm.tm_mon = 0;
    adj_yr = gtm->tm.tm_year + 1900;
    if ((adj_yr % 400) == 0 ||
	((adj_yr % 100) != 0 && (adj_yr % 4) ==0))
	MDays = MonthDaysLeap;
    else
	MDays = MonthDays;
    for (ii=1; ii<12; ii++) {
	if (gtm->tm.tm_yday >= MDays[ii])
	    gtm->tm.tm_mon++;
	else
	    break;
    }
    gtm->tm.tm_mday = 1 + gtm->tm.tm_yday - MDays[ii-1];

    /* Validate conversion is a valid date. */
    retval -= gdt_Validate_Tm ( &gtm->tm );

    return retval;
}

static int cmpzone( const void *one, const void *two )
{
    TABLE *first = (TABLE *)one;
    TABLE *second = (TABLE *)two;

    if (first->value < second->value)
	return -1;
    else if (first->value > second->value)
	return 1;
    else if (first->type < second->type)
	return -1;
    else if (first->type > second->type)
	return 1;
    else
	return 0;
}

char *gdt_format( gdt_t tm, char *result, int local )
{
    char weekdays[7][6] = {"Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" };
    char months[12][6] = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul",
			  "Aug", "Sep", "Oct", "Nov", "Dec" };
    long year, month, dow, day, hour, minute, second, nano, tz;
    char *p, tzstr[12];
    int nels = sizeof TimezoneTable / sizeof (TABLE);
    TABLE *tztbl, zone;
    int *MDays;

    if (result == (char *)NULL)
	return (char *)NULL;

    year = tm.tm.tm_year + 1900;
    day = tm.tm.tm_mday;
    month = tm.tm.tm_mon;
    dow = tm.tm.tm_wday;
    if (local == 1) {
	/* Time zone adjustment */
	zone.value = tm.tz;
	if (tm.tm.tm_isdst > 0)
	    zone.type = tDAYZONE;
	else
	    zone.type = tZONE;
	tztbl = (TABLE *)lfind( &zone,
				TimezoneTable,
				(size_t *)&nels,
				sizeof (TABLE),
				cmpzone );
	if (tztbl == (TABLE *)NULL)
	    zone.name = "UNKN";
	else
	    zone.name = tztbl->name;
	strcpy( tzstr, zone.name );
	/* Make it upper. */
	for (p=tzstr; *p; p++)
	    if (islower(*p))
		*p = toupper(*p);
		
	tz = tm.tz - (tm.tm.tm_isdst == 1 ? 60 : 0);
	hour = tm.tm.tm_hour - (tz / 60);
	minute = tm.tm.tm_min - (tz % 60);

	/* Normalize it. */
	while (minute < 0) {
	    hour--;
	    minute += 60;
	}
	while (minute > 60) {
	    hour++;
	    minute -= 60;
	}
	while (hour < 0) {
	    day--;
	    hour += 24;
	}
	while (hour > 24) {
	    day++;
	    hour -= 24;
	}
	if ((year  % 400) == 0 ||
	    (year % 100) != 0 && (year % 4) == 0)
	    MDays = OneMonthDaysLeap;
	else
	    MDays = OneMonthDays;
	
	while (day <= 0) {
	    month--;
	    day += MDays[(month > 0) ? (month - 1) : 11];
	}
	while ((day-1) > MDays[month-1]) {
	    day -= MDays[month-1];
	    month++;
	}
	while (month < 0) {
	    year--;
	    month += 12;
	}
	while (month < 0) {
	    year++;
	    month -= 12;
	}
    } else {
	tz = 0;
	strcpy( tzstr, "UTC" );
	hour = tm.tm.tm_hour;
	minute = tm.tm.tm_min;
    }
    second = tm.tm.tm_sec;
    nano = tm.nsecs;
	

    sprintf( result,
	     "%s %s %2d %02.2d:%02.2d:%02.2d.%06.6d %s %4d",
	     weekdays[dow],
	     months[month],
	     day,
	     hour,
	     minute,
	     second,
	     nano,
	     tzstr,
	     year );

    return result;
}

#if	defined(getdateandtime_TEST)
/* Test program. */
int main(int ac, char *av[])
{
    char *p, buff[1028], datestr[1028];
    gdt_t tm, *tmp;
    long d;

    tmp = &tm;
    (void)printf("Enter date, or blank line to exit.\n\t> ");
    (void)fflush(stdout);
    while (gets(buff) && buff[0]) {
	d = get_date_and_time( buff, &tmp );
	if (d != 0) {
	    (void)printf("Bad format - couldn't convert, get_date_err = %d.\n",
			 get_date_err );
	} else {

	    printf( "gdt_format(1): %s\n", gdt_format( tm,
						       datestr,
						       GDT_Local ) );
	    printf( "gdt_format(0): %s\n", gdt_format( tm,
						       datestr,
						       GDT_UTC ) );
	    printf( "Julian date: %d.%03d.\n",
		    tm.tm.tm_year + 1900,
		    tm.tm.tm_yday + 1 );

	    p = asctime( &tm.tm );
	    p[strlen(p) - 1] = (char)0;
	    printf( "asctime: %s UTC\n", p );
	}
	(void)printf("\t> ");
	(void)fflush(stdout);
    }
    exit(0);
    /* NOTREACHED */
}
#endif	/* defined(getdateandtime_TEST) */
