/*******************************************************************************

      PROGRAM: timestamp.ec

       AUTHOR: Tim Schaefer

      CREATED: Fri Apr 18 14:02:57 EDT 1997

  DESCRIPTION: Generates a datetime timestamp suitable for use with calctime.

     MAKEFILE: make -f timestamp.mk

               Requires Informix ESQLC.

        USAGE: timestamp

               No carriage-return is generated, as the intent is to use this
               command with a shell-script, such as a logging program that 
               records elapsed time.

               For example, in a shell-script you would use this program to
               capture a start_time:

               START_TIME=`timestamp`

               Then you would run a program:

               myprog

               Then capture the stop time:

               STOP_TIME=`timestamp`

               Now calulate the elapsed time:

               calctime "$START_TIME" "$STOP_TIME"

               Try this short test after you compile this program:

               START_TIME=`timestamp`
               sleep 60
               STOP_TIME=`timestamp`
               calctime "$START_TIME" "$STOP_TIME"
*******************************************************************************/

#include <stdio.h>

EXEC SQL include datetime;

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
    int x;
    char out_str[16];

    EXEC SQL BEGIN DECLARE SECTION;
        datetime year to second start_time , stop_time, curr_date ;
        datetime year to second diff_time;
    EXEC SQL END DECLARE SECTION;

    dtcurrent(&curr_date);
    dttoasc(&curr_date, out_str);
    printf("%s", out_str);
}
