/*
 *
 *    This program is the property of Oninit LLC. 
 *
 *    This version of the code is distributed under the 
 *    GNU General Public Licence version 3, and is only 
 *    distributed under that version General Public Licence 
 *    to this code. 
 *    
 *    The master versions of the GPL at the GNU web sites:
 *    
 *    http://www.gnu.org/licenses/gpl.html
 *
 *    Copyright (c) 2010 by Oninit LLC
*/

#include <stdio.h>
#include <stdlib.h>
#include <strings.h>
#include <getopt.h>
#include <sys/time.h>
#include <sys/types.h>

EXEC SQL INCLUDE sqlca;
EXEC SQL INCLUDE sqltypes;  

int main( int argc, char **argv )
{
      EXEC SQL BEGIN DECLARE SECTION;
      string zip[50];
      int id;
      EXEC SQL END DECLARE SECTION;
      int ch, iter, iterations = 3000;
      struct timeval start, end, diff;
      struct timezone tz;
      double avg;

      while ((ch = getopt( argc, argv, "i:k:" )) != EOF) {
         switch (ch) {
            case 'i':
               iterations = atoi( optarg );
               break;
            case 'h':
               printf("Usage: speedtest -i <iterations> -k <primary key>");
               exit;
            case 'k':
               id = atoi( optarg );
               break;
         }
      }

      EXEC SQL DATABASE web;
      if (sqlca.sqlcode != 0) {
         fprintf( stderr, "Connect error: %5d.\n", sqlca.sqlcode );
         return 1;
      }
      EXEC SQL PREPARE stmt FROM "SELECT zip FROM client_profile WHERE id=?";
      if (sqlca.sqlcode != 0) {
        fprintf( stderr, "Prepare error: %5d.\n", sqlca.sqlcode );
        return 1;
      }

      gettimeofday( &start, &tz );
      for (iter=0; iter < iterations; iter++) {
        EXEC SQL EXECUTE stmt INTO :zip USING :id;
      }

      gettimeofday( &end, &tz );
      diff.tv_sec = end.tv_sec - start.tv_sec;
      diff.tv_usec = end.tv_usec - start.tv_usec;
      if (diff.tv_usec < 0) {
         diff.tv_sec--;
         diff.tv_usec += 1000000;
      }

      fprintf( stderr, "Elapsed time for %d iterations: %01.1d.%06.6d.\n", iterations, diff.tv_sec, diff.tv_usec );

      avg = ((double)diff.tv_sec + ((double)diff.tv_usec / 1000000.0)) / (double)iterations;
      fprintf( stderr, "Average time for 1 of %d iterations: %f.\n", iterations, avg );

      return 0;
}
