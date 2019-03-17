/* $Header: Mydates.c,v 1.11 2002/10/14 20:47:46 robocop Exp $
 */

#ifndef lint
static char RCSident[] = "$Id: Mydates.c,v 1.11 2002/10/14 20:47:46 robocop Exp $";
#endif


/* Mydates.c - Functions to convert between UNIX/Informix/Mydate/string 
   date formats.
*/
/*
   RCS Header:
   -----------
   $Header: Mydates.c,v 1.11 2002/10/14 20:47:46 robocop Exp $

   RCS Log:
   --------

*/

static char RCSHeader[] = "$Header: Mydates.c,v 1.11 2002/10/14 20:47:46 robocop Exp $";
static char RCSWhat[] = "$What: <@(#) Mydates.c,v	 1.11 > $ $Date: 2002/10/14 20:47:46 $";

#include <stdlib.h>
#include <stdio.h>
#include <strings.h>
#include <sys/types.h>
#include <sys/timeb.h>
#include <sys/time.h>
#include <time.h>
#include <decimal.h>
#include <datetime.h>

#include "getdateandtime.h"
#include "mydates.h"

static char src[2048];

static int OneMonthDays[12] = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31,
				30, 31 };
static int OneMonthDaysLeap[12] = { 31, 29, 31, 30, 31, 30, 31, 31, 30, 31,
				    30, 31 };

/* Convert Informix DATE type to an ISO 8601 format date string: YYYY-MM-DD */
void idatetostr( long idate, char *target, size_t len )
{
    long day, month, year;
    int *MDays;

    year = 1899;
    month = 12;
    day = 31;

    if (idate > 0) {
	while (idate--) {
	    day++;
	    if ((year % 400) == 0 || ((year % 100) != 0 && (year % 4) == 0))
		MDays = OneMonthDaysLeap;
	    else
		MDays = OneMonthDays;
	    if (day > MDays[month-1]) {
		day -= MDays[month-1];
		month++;
	    }
	    if (month > 12) {
		year++;
		month -= 12;
	    }
	}
    } else if (idate < 0) {
	while (idate++) {
	    day--;
	    if ((year % 400) == 0 || ((year % 100) != 0 && (year % 4) == 0))
		MDays = OneMonthDaysLeap;
	    else
		MDays = OneMonthDays;
	    if (day <= 0) {
		month--;
	    }
	    if (month <= 0) {
		year--;
		month += 12;
	    }
	    if (day <= 0) {
		day = MDays[month-1];
	    }
	}
    }
    snprintf( target, len, "%4d-%02.2d-%02.2d", year, month, day );
}

/* Convert a date string to Mydate6_t date */
void strtodate6( Mydate6_t *target, char *source )
{
    Mydate4_t bdt4;

    bdt4 = strtodate4( source );
    Mydate4to6( target, bdt4 );
}

/* Convert Mydate4_t date to Mydate6_t date. */
void Mydate4to6( Mydate6_t *target, Mydate4_t source )
{
    target->year  = source / 10000;
    target->month = (source % 10000) / 100;
    target->day   = source % 100;
}

/* Convert Mydate4_t date to Mydate6_t date
   dropping century if present.
  */
void Mydate4to6x( Mydate6_t *target, Mydate4_t source )
{
    target->year  = (source / 10000) % 100;
    target->month = (source % 10000) / 100;
    target->day   = source % 100;
}

/* Convert Mydate6_t date to Mydate4_t date with century. */
Mydate4_t Mydate6to4( Mydate6_t source )
{
    Mydate4_t target;

    if (source.year < 60)
	source.year += 2000;
    else if (source.year < 1900)
	source.year += 1900;
    target = source.year * 10000 + source.month * 100 + source.day;

    return target;
}

/* Convert a date string to Mydate4_t date */
Mydate4_t strtodate4( char *source )
{
    My_Datetime_t mydt;

    strtomydt( source, &mydt );
    return mydt.MY_Date;
}


static long days_in_mo[12] = {0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334 };
static long days_in_lp[12] = {0, 31, 60, 91, 121, 152, 182, 213, 244, 274, 305, 335 };

/* Convert Mydate6_t date to Informix Date type */
Idate_t Mydate6toidate( Mydate6_t source )
{
    return Mydate4toidate( Mydate6to4( source ) );
}

/* Convert Mydate4_t date to Informix Date type */
Idate_t Mydate4toidate( Mydate4_t source )
{
  long years, leaps, day, month, year;
  Idate_t target;

  year = (source / 10000);
  years = year % 1900;
  month = (source % 10000) / 100;
  day   = (source % 100);
  leaps = ((year-1) / 4) - ((year-1) / 100) + ((year-1) / 400) - 460;
  if ((((year % 4 == 0) && (year % 100 != 0)) || (year % 400 == 0)) &&
      (((month == 2 && day > 29) || month > 2)))
      leaps++;
  target = years * 365 + leaps + days_in_mo[month - 1] + day;

  return target;
}

/* Convert Informix Date type to Mydate6_t date */
void idatetoMydate6( Mydate6_t *target, Idate_t source )
{
    char str[12];
    My_Datetime_t mydt;

    idatetostr( source, str, 12 );
    strtomydt( str, &mydt );
    target->year = mydt.MY_Date / 10000;
    target->month = (mydt.MY_Date / 100) % 100;
    target->day = (mydt.MY_Date % 100);
}

/* Convert Informix Date type to Mydate4_t date */
Mydate4_t idatetoMydate4( Idate_t source )
{
    Mydate6_t temp;

    idatetoMydate6( &temp, source );

    return Mydate6to4( temp );
}

/* Convert string to Informix Date type */
Idate_t strtoidate( char *source )
{
    Mydate6_t temp;

    strtodate6( &temp, source );
    return Mydate6toidate( temp );
}

/* Convert Informix Date to UNIX time_t */
time_t idatetotime( Idate_t source )
{
    return ((source - 25567) * 86400);
}

/* Convert UNIX time_t to Informix Date */
Idate_t timetoidate( time_t source )
{
    return ((source / 86400) + 25567);
}

/* Convert Informix DateTime type to My_Datetime_t structure. */
void idttomydt( dtime_t idt, My_Datetime_t *mydt )
{
    int strt, end;
    int year, month, day, hour, minute, second, fraction, multi;
    int index = 0, tmp;
    time_t tim;

    strt = TU_START( idt.dt_qual );
    end  = TU_END( idt.dt_qual );
    tim  = time( NULL );

    if (strt == TU_YEAR) {
	year = ((long)idt.dt_dec.dec_dgts[index]) * 100
	    + ((long)idt.dt_dec.dec_dgts[index+1]);
	index += 2;
    } else {
	/* Assume this year! */
	year = tim / 31536000;
	year += 1970;
    }
    tmp = (tim % 31536000) / 86400;
    tmp -= (tmp - 2) / 4; /* Adjust for leap years since 1970! */
    if (strt <= TU_MONTH && end >= TU_MONTH)
	month = ((long)idt.dt_dec.dec_dgts[index++]);
    else {
	month = 0;
	while (days_in_mo[month+1] < tmp)
	    month++;
    }
    if (strt <= TU_DAY && end >= TU_DAY) {
	day = ((long)idt.dt_dec.dec_dgts[index++]);
    } else {
	day = tmp - days_in_mo[month];
    }
    if (strt <= TU_HOUR && end >= TU_HOUR) {
	hour = ((long)idt.dt_dec.dec_dgts[index++]);
    } else {
	hour = (tim % 86400) / 3600;
    }
    if (strt <= TU_MINUTE && end >= TU_MINUTE) {
	minute = ((long)idt.dt_dec.dec_dgts[index++]);
    } else {
	minute = (tim % 3600) / 60;
    }
    if (strt <= TU_SECOND && end >= TU_SECOND) {
	second = ((long)idt.dt_dec.dec_dgts[index++]);
    } else {
	second = tim % 60;
    }
    if (end >= TU_F1) {
	switch (end) {
	  case TU_F5:
	    fraction = (long)idt.dt_dec.dec_dgts[index++];
	    fraction = fraction * 100 + (long)idt.dt_dec.dec_dgts[index++];
	    fraction = fraction * 100 + (long)idt.dt_dec.dec_dgts[index++];
	    multi = 1;
	    break;
	  case TU_F4:
	  case TU_F3:
	    fraction = (long)idt.dt_dec.dec_dgts[index++];
	    fraction = fraction * 100 + (long)idt.dt_dec.dec_dgts[index++];
	    multi = 100;
	    break;
	  case TU_F2:
	  case TU_F1:
	    fraction = (long)idt.dt_dec.dec_dgts[index++];
	    multi = 10000;
	    break;
	default:
	    fraction = 0;
	    multi = 1;
	    break;
	}
    } else {
	fraction = 0;
	multi = 1;
    }
    mydt->MY_Date = year * 10000 + month * 100 + day;
    mydt->MY_Secs = hour * 3600 + minute * 60 + second;
    mydt->MY_USec = fraction * multi;
}


/* Convert Informix Interval type to My_Datetime_t structure. */
void ivltomydt( struct intrvl idt, My_Datetime_t *mydt )
{
    int strt, end, ndigs;
    int year, month, day, hour, minute, second, fraction, multi;
    int index = 0;

    strt = TU_START( idt.in_qual );
    end  = TU_END( idt.in_qual );

    ndigs = end - strt;
    if (end % 2)
	ndigs += 1;
    ndigs = idt.in_dec.dec_ndgts - (ndigs >> 1);
    
    if (strt == TU_YEAR) {
	year = 0;
	while (ndigs--)
	    year = year * 100 + (long)idt.in_dec.dec_dgts[index++];
    } else {
	year = 0;
    }
    if (strt == TU_MONTH) {
	month = 0;
	while (ndigs--)
	    month = month * 100 + (long)idt.in_dec.dec_dgts[index++];
    } else if (strt < TU_MONTH && end >= TU_MONTH) {
	month = ((long)idt.in_dec.dec_dgts[index++]);
    } else {
	month = 0;
    }
    if (strt == TU_DAY) {
	day = 0;
	while (ndigs--)
	    day = day * 100 + (long)idt.in_dec.dec_dgts[index++];
    } else if (strt < TU_DAY && end >= TU_DAY) {
	day = ((long)idt.in_dec.dec_dgts[index++]);
    } else {
	day = 0;
    }
    if (strt == TU_HOUR) {
	hour = 0;
	while (ndigs--)
	    hour = hour * 100 + (long)idt.in_dec.dec_dgts[index++];
    } else if (strt < TU_HOUR && end >= TU_HOUR) {
	hour = ((long)idt.in_dec.dec_dgts[index++]);
    } else {
	hour = 0;
    }
    if (strt == TU_MINUTE) {
	minute = 0;
	while (ndigs--)
	    minute = minute * 100 + (long)idt.in_dec.dec_dgts[index++];
    } else if (strt < TU_MINUTE && end >= TU_MINUTE) {
	minute = ((long)idt.in_dec.dec_dgts[index++]);
    } else {
	minute = 0;
    }
    if (strt == TU_SECOND) {
	second = 0;
	while (ndigs--)
	    second = second * 100 + (long)idt.in_dec.dec_dgts[index++];
    } else if (strt < TU_SECOND && end >= TU_SECOND) {
	second = ((long)idt.in_dec.dec_dgts[index++]);
    } else {
	second = 0;
    }
    if (end >= TU_F1) {
	switch (end) {
	  case TU_F5:
	    fraction = (long)idt.in_dec.dec_dgts[index++];
	    fraction = fraction * 100 + (long)idt.in_dec.dec_dgts[index++];
	    fraction = fraction * 100 + (long)idt.in_dec.dec_dgts[index++];
	    multi = 1;
	    break;
	  case TU_F4:
	  case TU_F3:
	    fraction = (long)idt.in_dec.dec_dgts[index++];
	    fraction = fraction * 100 + (long)idt.in_dec.dec_dgts[index++];
	    multi = 100;
	    break;
	  case TU_F2:
	  case TU_F1:
	    fraction = (long)idt.in_dec.dec_dgts[index++];
	    multi = 10000;
	    break;
	default:
	    fraction = 0;
	    multi = 1;
	    break;
	}
    } else {
	fraction = 0;
	multi = 1;
    }
    mydt->MY_Date = year * 10000 + month * 100 + day;
    mydt->MY_Secs = hour * 3600 + minute * 60 + second;
    mydt->MY_USec = fraction * multi;
}


/* Convert MY_Datetime_t structure to Informix DateTime type of precision prec. */
void mydttoidt( My_Datetime_t mydt, dtime_t *idt, int prec )
{
    int strt, end;
    int year, month, day, hour, minute, second, fraction;
    int index = 0;
    time_t tim;

    tim  = time( NULL );

    idt->dt_qual = prec;
    idt->dt_dec.dec_ndgts = 8;
    idt->dt_dec.dec_exp = 7;
    idt->dt_dec.dec_pos = 1;

    strt = TU_START( idt->dt_qual );
    end  = TU_END( idt->dt_qual );
    year     = mydt.MY_Date / 10000;
    month    = (mydt.MY_Date % 10000) / 100;
    day      = mydt.MY_Date % 100;
    hour     = mydt.MY_Secs / 3600;
    minute   = (mydt.MY_Secs % 3600) / 60;
    second   = mydt.MY_Secs % 60;
    fraction = mydt.MY_USec;
    if (fraction >= 1000000) {
	second += fraction / 1000000;
	fraction %= 1000000;
    }
    if (strt == TU_YEAR) {
	idt->dt_dec.dec_dgts[index++] = year / 100;
	idt->dt_dec.dec_dgts[index++] = year % 100;
    }
    if (strt <= TU_MONTH && end >= TU_MONTH) {
	idt->dt_dec.dec_dgts[index++] = month;
    }
    if (strt <= TU_DAY && end >= TU_DAY) {
	idt->dt_dec.dec_dgts[index++] = day;
    }
    if (strt <= TU_HOUR && end >= TU_HOUR) {
	idt->dt_dec.dec_dgts[index++] = hour;
    }
    if (strt <= TU_MINUTE && end >= TU_MINUTE) {
	idt->dt_dec.dec_dgts[index++] = minute;
    }
    if (strt <= TU_SECOND && end >= TU_SECOND) {
	idt->dt_dec.dec_dgts[index++] = second;
    }
    if (end >= TU_F1) {
	switch (end) {
	  case TU_F5:
	    fraction -= fraction % 10;   /* strip off 1/1000000ths digit */
	    idt->dt_dec.dec_dgts[index++] = (fraction / 10000) % 100;
	    idt->dt_dec.dec_dgts[index++] = (fraction / 100) % 100;
	    idt->dt_dec.dec_dgts[index++] = fraction % 100;
	    break;
	  case TU_F3:
	    fraction -= fraction % 1000; /* strip off 1/10000ths digit */
	  case TU_F4:
	    idt->dt_dec.dec_dgts[index++] = (fraction / 10000) % 100;
	    idt->dt_dec.dec_dgts[index++] = (fraction / 100) % 100;
	    break;
	  case TU_F1:
	    fraction -= fraction % 100000; /* strip the 10ths digit */
	  case TU_F2:
	    idt->dt_dec.dec_dgts[index++] = fraction / 10000;
	    break;
	}
    }
}

/* Convert time_t to My_Datetime_t */
void timetomydt( My_Datetime_t *mydt, time_t tim )
{
    long idate;

    idate = timetoidate( tim );
    mydt->MY_Date = idatetoMydate4( idate );
    mydt->MY_Secs = tim % 86400;
    mydt->MY_USec = 0;
}

/* Convert struct timeval to My_Datetime_t */
void timevaltomydt( My_Datetime_t *mydt, struct timeval tv )
{
    timetomydt( mydt, tv.tv_sec );
    mydt->MY_USec = tv.tv_usec;
}

/* Convert My_Datetime_t to a time_t */
void mydttotime( time_t *tm, My_Datetime_t mydt )
{
    int leaps, month, year;

    year = *tm = (mydt.MY_Date / 10000);
    leaps = (*tm - 1970 + 1) / 4;
    *tm = (((*tm - 1970) * 365) + leaps) * 86400;
    month = ((mydt.MY_Date % 10000) / 100);
    *tm += (days_in_mo[month - 1] * 86400)
	+ ((month > 2 && (((year % 4) == 0 && (year % 100) != 0) || (year % 400) == 0)) ? 86400 : 0);
    *tm += (((mydt.MY_Date % 100) - 1) * 86400);
    *tm += mydt.MY_Secs;
}

/* Convert My_Datetime_t to a struct timeval */
void mydttotimeval( struct timeval *tv, My_Datetime_t mydt )
{
    tv->tv_usec = mydt.MY_USec;
    mydttotime( &tv->tv_sec, mydt );
}

/* Convert gdt_t to MyDatetime_t */
void gdttomydt( gdt_t *date, My_Datetime_t *mydt )
{
    mydt->MY_Date = (((date->tm.tm_year + 1900) * 10000) +
		    ((date->tm.tm_mon+1) * 100) +
		    date->tm.tm_mday);
    mydt->MY_Secs = ((date->tm.tm_hour * 3600) +
		     (date->tm.tm_min * 60) +
		     date->tm.tm_sec);
    mydt->MY_USec = date->nsecs;
}

/* Convert a string to My_Datetime_t */
void strtomydt( char *DTStr, My_Datetime_t *mydt )
{
    long d;
    gdt_t *date;

    date = (gdt_t *)NULL;
    d = get_date_and_time( DTStr, &date );
    gdttomydt( date, mydt );
}

/* Convert My_Datetime_t to a string assuming time is local. */
void mydttostr( My_Datetime_t mydt, char *Str, size_t len )
{
    snprintf( Str,
	      len,
	      "%2.2ld-%2.2ld-%2.2ld %2.2ld:%2.2ld:%2.2ld.%6.6ld",
	      mydt.MY_Date / 10000,
	      (mydt.MY_Date % 10000) / 100,
	      (mydt.MY_Date % 100),
	      (mydt.MY_Secs / 3600),
	      (mydt.MY_Secs % 3600) / 60,
	      mydt.MY_Secs % 60,
	      mydt.MY_USec );
}

/* Convert My_Datetime_t to a string in local TZ, assumes mydt contains UCT */
void mydttostrlcl( My_Datetime_t mydt, char *Str, size_t len, long MinWest )
{
    mydt.MY_Secs -= MinWest * 60;
    if (mydt.MY_Secs < 0) {
	mydt.MY_Secs += 86400;
	mydt.MY_Date -= 1;
    }
    mydttostr( mydt, Str, len );
}


