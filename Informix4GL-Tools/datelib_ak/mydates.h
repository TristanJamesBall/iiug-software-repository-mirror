/*
 * $Header: mydates.h,v 1.11 2002/10/14 20:45:40 kagel Exp $
 *
 */
/* mydates.h - Header for types and functions for comverting between Informix
 * other date formats.  
 */

#ifndef RCSID_mydates_H
#define RCSID_mydates_H

static char RCSid_mydates_h[] = "$Id: mydates.h,v 1.11 2002/10/14 20:45:40 kagel Exp $";

#ifndef lint
static char RCSHeader_mydates_h[] = "$Header: mydates.h,v 1.11 2002/10/14 20:45:40 kagel Exp $";
static char RCSWhat_mydates_h[] = "$What: <@(#) mydates.h,v	 1.11 > $ $Date: 2002/10/14 20:45:40 $";
#endif

/*
   RCS Header:
   -----------
   $Header: mydates.h,v 1.11 2002/10/14 20:45:40 kagel Exp $

   RCS Log:
   --------
   $Log: mydates.h,v $
*/

#include <sys/types.h>
#include <sys/timeb.h>
#include <sys/time.h>

#include <decimal.h>
#include <datetime.h>

typedef long Idate_t;		/* Typedef for Informix 'DATE' type values. */

typedef long Mydate4_t;		/* Typedef for integer w/ YYYYMMDD as a # */

typedef struct Mydate6 {
    short month, day, year;	/* Typedef for array as described. */
} Mydate6_t;

typedef struct My_Datetime {
    Mydate4_t MY_Date;		/* Date in Mydate4_t format */
    long     MY_Secs;		/* Time in seconds since midnight */
    long     MY_USec;		/* Microseconds (1/1MM) since last second */
} My_Datetime_t;


#endif /* RCSID_mydates_H */

/* Convert gdt_t to MyDatetime_t */
void gdttomydt( gdt_t *date, My_Datetime_t *mydt );

/* Convert an Informix DATE Type to an ANSI format date string - YYYY-MM-DD */
void idatetostr( long idate, char *target, size_t len );


/* Convert character string to a Mydate6_t date. */
void strtodate6( Mydate6_t *target, char *source );

/* Convert character string to a Mydate4_t date. */
Mydate4_t strtodate4( char *source );

/* Convert Mydate4_t date to Mydate6_t date.  */
void Mydate4to6( Mydate6_t *target, Mydate4_t source );

/* Convert Mydate4_t date to Mydate6_t date dropping century if present. */
void Mydate4to6x( Mydate6_t *target, Mydate4_t source );

/* Convert Mydate6_t date to Mydate4_t date with century */
Mydate4_t Mydate6to4( Mydate6_t source );

/* Convert Mydate6_t date to Informix Date type */
Idate_t Mydate6toidate( Mydate6_t source );

/* Convert Mydate4_t date to Informix Date type */
Idate_t Mydate4toidate( Mydate4_t source );

/* Convert Informix Date type to Mydate6_t date */
void idatetoMydate6( Mydate6_t *target, Idate_t source );

/* Convert Informix Date type to Mydate4_t date */
Mydate4_t idatetoMydate4( Idate_t source );

/* Convert string in format:  to Informix Date type */
Idate_t strtoidate( char *source );

/* Convert Informix Date to UNIX time_t */
time_t idatetotime( Idate_t source );

/* Convert Informix UNIX time_t to Date */
Idate_t timetoidate( time_t source );

/* Convert Informix DateTime type to My_DateTime_t structure. */
void idttomydt( struct dtime idt, My_Datetime_t *mydt );

/* Convert Informix Interval type to My_DateTime_t structure. */
void ivltomydt( struct intrvl idt, My_Datetime_t *mydt );

/* Convert My_DateTime_t structure to Informix DateTime type of precision prec. */
void mydttoidt( My_Datetime_t mydt, struct dtime *idt, int prec );

void timetomydt( My_Datetime_t *mydt, time_t tim );

/* Convert UNIX timeval structure to My_DateTime_t structure. */
void timevaltomydt( My_Datetime_t *mydt, struct timeval tv );

/* Convert My_DateTime_t structure to UNIX time_t. */
void mydttotime( time_t *tm, My_Datetime_t mydt );

/* Convert My_DateTime_t structure to UNIX timeval structure. */
void mydttotimeval( struct timeval *tv, My_Datetime_t mydt );

/* Convert string to My_DateTime_t structure. */
void strtomydt( char *DTStr, My_Datetime_t *mydt );

/* Convert My_DateTime_t structure to a String assuming local time. */
void mydttostr( My_Datetime_t mydt, char *Str, size_t len );

/* Convert My_DateTime_t structure to local time String assuming My_Datetime
   contains UCT. */
void mydttostrlcl( My_Datetime_t mydt, char *Str, size_t len, long MinWest );
