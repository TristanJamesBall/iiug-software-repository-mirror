/*******************************************************************************

      PROGRAM: calctime.ec
       AUTHOR: Tim Schaefer
      CREATED: Fri Apr 18 14:02:57 EDT 1997
  DESCRIPTION: Calculates elapsed time for two datetime timestamps passed to it.
     MAKEFILE: make -f calctime.mk
               Requires Informix ESQLC.
        USAGE: calctime "1997-04-01 06:03:28" "1997-04-17 09:03:57"
               Quotes must be used to encapsulate the timestamps so that the 
               timestamps are formatted correctly as datetime values.
               Error checking is minimal at best.
 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
          $Id: calctime.ec,v 1.1 1997-06-01 12:22:32-04 inxutil Exp $
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:32-04 $
      $Locker:  $
         $Log: calctime.ec,v $
         Revision 1.1  1997-06-01 12:22:32-04  inxutil
         Initial revision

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
    char astart_time[20];
    char  astop_time[20];

    EXEC SQL BEGIN DECLARE SECTION;
        datetime year to second start_time , stop_time, curr_time ;
        interval day to second diff_time; 
    EXEC SQL END DECLARE SECTION;

/*  Today's Date   */
/*
    dtcurrent(&curr_time);
    dttoasc(&curr_time, out_str);
    printf("%s\n", out_str);
*/

    if ( argc < 2 )
        {
        disp_usage();
        exit(1);
        }

    strcpy(astart_time,argv[1] );
    strcpy(astop_time,argv[2] );

    dtcvasc(astart_time, &start_time);
    dtcvasc(astop_time, &stop_time);

    dtsub(&start_time, &stop_time, &diff_time);
    dttoasc(&diff_time, out_str);
    /*
    printf("[%s] [%s]\n", astart_time, astop_time);
    */
    printf("%s\n", out_str);

}
disp_usage()
{

	printf("Usage: calctime \"1997-04-01 06:03:28\" \"1997-04-17 09:03:57\"\n");
	printf("       where\n");
	printf("        first value - is a starting time\n");
	printf("       second value - is a stopping time\n");
}

