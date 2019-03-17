/*
                                   suffix.c

      AUTHOR: Tim Schaefer, 
              Copyright 1991, 1992, 1993, 1994  ALL RIGHTS RESERVED
      LATEST: Mon May 23 13:30:26 EDT 1994
       USAGE: suffix.c     
 DESCRIPTION: returns the suffix of a string passed to it. 
       USAGE: suffix number-of-chars string
     RETURNS: -1 on error, suffix of string if successful.
   -------------------------------------------------------------------
       $Author: informix $
         $Date: 1999/07/24 00:20:26 $
      $Modtime:$
          $Log: suffix.c,v $
          Revision 1.1  1999/07/24 00:20:26  informix
          Initial revision

   -------------------------------------------------------------------
*/
#include <stdio.h>

#define BUF_SIZE 125

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
   int i = 0;
   int j = 0;
   char string[BUF_SIZE]  ;
   char new_suffix[BUF_SIZE];


   int old_length = 0;
   int new_length = 0;

   if ( argc != 3 ) 
      {
      printf("Usage:\t%s number-of-chars string \n", argv[0] );
      exit(-1);
      }
   else
      {
      for ( i = 0; i <= BUF_SIZE; ++i )
          {
            new_suffix[i] = '\0' ;
                string[i] = '\0' ;
          }

      new_length = atoi( argv[1] ) ;
      strcpy( string , argv[2] );
      old_length = strlen( string );

      for ( i = 0; i <= old_length; ++i )
          { 

            if ( i >= (old_length - new_length ))
               {
               new_suffix[j] = string[i]; 
               ++j;
               }
          }
      printf("%s", new_suffix ) ;
      }
}
