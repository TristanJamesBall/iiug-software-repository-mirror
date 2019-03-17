/*
 * Little program to take a numeric argument from the command line,
 * interpretted as a long and convert it to a date and time representation.
 */

#include <time.h>
#include <stdio.h>

/* 
 * This is the routine that actually formats the long into a time.
 * It will print it out in MM/DD/YY HH:MM:SS format.
 */
void
FmtTime (time_t*     clock)
{
    struct tm*  times;      /* time format */
 
    times = localtime(clock);
 
    fprintf (stdout, "%02d/%02d/%04d %02d:%02d:%02d\n",
        times->tm_mon + 1, times->tm_mday, times->tm_year +1900,
        times->tm_hour, times->tm_min, times->tm_sec);
}

/*
 * Print usage and exit if improper usage.
 */
void 
usageNexit(char *prog)
{
    fprintf (stderr, "Usage: %s val\n", prog);
    fprintf (stderr, "\twhere val is a long representation of a time value\n");
    exit(-1);
}

void
main(argc, argv)
int argc;
char *argv[];
{
    long longTime;
    /* Check if the correct number of args are passed in. */
    if (argc != 2)
	usageNexit(argv[0]);
    /* take the first argument and convert to a long. */
	if	((argv[1][0] == '0') && (argv[1][1] == 'x'))
		sscanf(argv[1], "0x%x", &longTime);
	else longTime = atol(argv[1]);
    /* Pass that long into the formating routine. */
    FmtTime(&longTime);
}


