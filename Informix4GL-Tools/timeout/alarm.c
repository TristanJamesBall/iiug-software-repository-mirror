
/*
 * Program   : alarm.c
 * Date      : May-19-1994
 * Author    : Chetan Anand
 * Desc      : Initiates Alarm Signal Handler For 4GL Program Time out 
 * Compile   : c4gl -c alarm.c
 * Library   : Any Archive Library
 */

static char sccsid[]=" @(#) alarm.c 1.1 95/01/25 07:13:21 (C) Copyright ";

#ifndef _HPUX
#define _HPUX
#endif

#include <stdio.h>
#include <signal.h>
#include <time.h>
#include <sys/unistd.h>

#define	 FAILURE	-1
#define	 SUCCESS	 0

int TimeOut();

extern int applstop();

void initalarm();

/*
 * Initiates SIGNAL ALARM For Interval Seconds
 */

#ifdef _HPUX
struct itimerval rttimer;
struct itimerval old_rttimer;
#endif

void initalarm(nargs)
int nargs;
{
   unsigned int Interval;

   int Seconds;

   popint(&Seconds); /* Interval Seconds Set in Calling 4GL Program */

   Interval=Seconds;

   /*
    * Initiates Signal Alarm and Handler : TimeOut Will be Executed
    * Upon Expiring of the Interval Set
    */

   if((int)signal(SIGALRM, TimeOut) == (int)FAILURE) {
        perror("Failed to Initiate Signal Handler");
        sleep(1);
        exit(1);
   }

   /*
    * Passing ZERO For Interval Will Disable Signal Handler
    */

#ifdef _HPUX
   rttimer.it_value.tv_sec     = Interval;
   rttimer.it_value.tv_usec    = 0;
   rttimer.it_interval.tv_sec  = 0;
   rttimer.it_interval.tv_usec = 500000; /* 
                                          * 0.5 Seconds Subsequent Intervals 
                                          * Optional
                                          */
   setitimer(ITIMER_REAL, &rttimer, &old_rttimer);
#else
   alarm(Interval);
#endif

   sleep(1);

   return;
}

int TimeOut()
{
  exit((int)applstop()); /* External Function to EXIT Current Application */
}

/*
 * End of Timeout Routine
 */
