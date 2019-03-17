/*
 * $Header: getdateandtime.h,v 1.3 2002/10/10 21:23:57 kagel Exp $
 *
 */

#ifndef RCSID_getdateandtime_H
#define RCSID_getdateandtime_H

static char RCSid_getdateandtime_h[] = "$Id: getdateandtime.h,v 1.3 2002/10/10 21:23:57 kagel Exp $";

/* getdateandtime.h - Support for getdateandtime.c in datelib.
*/
/*
   RCS Header:
   -----------
   $Header: getdateandtime.h,v 1.3 2002/10/10 21:23:57 kagel Exp $

   RCS Log:
   --------
   $Log: getdateandtime.h,v $

*/

#if !defined( getdateandtimeHEADER )
#define getdateandtimeHEADER 1
static const char getdateandtimeRCSHeader[] = "@(#)$Header: getdateandtime.h,v 1.3 2002/10/10 21:23:57 kagel Exp $";
static const char getdateandtimeRCSWhat[] = "$What: <@(#) getdateandtime.h,v	 1.3 > $ $Date: 2002/10/10 21:23:57 $";


#include <sys/types.h>

#define TIME_WITH_SYS_TIME 1
#define HAVE_SYS_TIMEB_H 1
#define HAVE_TIMEVAL 1

#ifdef TIME_WITH_SYS_TIME
#include <sys/time.h>
#include <time.h>
#else
#ifdef HAVE_SYS_TIME_H
#include <sys/time.h>
#else
#include <time.h>
#endif
#endif

#ifdef timezone
#undef timezone /* needed for sgi */
#endif

/* Data structure returned by get_date_and_time.  Basically a struct tm plus 
   a field to hold nanoseconds and one for timezone. */
typedef struct gdt {
    struct tm tm;
    long nsecs;	/* Nanoseconds after the last second */
    long tz;	/* Minutes west of UTC/GMT */
} gdt_t;

long get_date_and_time(char *p, gdt_t **now);
char *gdt_format( gdt_t tm, char *result, int local );
long gdt_Validate_Tm( struct tm *tm );

/* Error values of get_date_err after call to get_date_and_time() */
/* Multiple errors are indicated by OR'in these together. */
enum get_date_err_values {
    GDT_NoError = 0,	/* No problems found. */
    GDT_ParsBad = 1,	/* Could not parse date string. */
    GDT_SecsBad = 2,	/* Bad second */
    GDT_MinsBad = 4,	/* Bad minute */
    GDT_HourBad = 8,	/* Bad hour */
    GDT_YearBad = 16,	/* Bad year, ie prior to 1/1/1800 */
    GDT_MonBad  = 32,	/* Bad month number */
    GDT_MDayBad = 64,	/* Bad day of the month, ie Jan. 45, 2002 */
    GDT_WDayBad = 128,	/* Bad day of the week -- unlikely error */
    GDT_YDayBad = 256,	/* Bad Julian Day */
    GDT_BaseBad = 512   /* An error was encountered getting current time/date */
};

enum gdt_format_outtypes { GDT_UTC = 0, GDT_Local = 1 };
#endif

#endif /* RCSID_getdateandtime_H */
