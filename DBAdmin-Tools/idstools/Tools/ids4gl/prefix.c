/*
                                   prefix.c

      AUTHOR: Tim Schaefer, 
              Copyright 1991, 1992, 1993, 1994  ALL RIGHTS RESERVED

      LATEST: Mon May 23 13:30:21 EDT 1994
       USAGE: prefix.c     

 DESCRIPTION: returns the prefix of a string passed to it. 
       USAGE: prefix number-of-chars string
     RETURNS: -1 on error, prefix of string if successful.
   -------------------------------------------------------------------
       $Author: informix $
         $Date: 1999/07/24 00:20:46 $
      $Modtime:$
          $Log: prefix.c,v $
          Revision 1.1  1999/07/24 00:20:46  informix
          Initial revision

   -------------------------------------------------------------------
*/
#include <stdio.h>

#define BUF_SIZE 250

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
   int i = 0;
   char string[BUF_SIZE]  ;
   char new_prefix[BUF_SIZE];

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
            new_prefix[i] = '\0' ;
                string[i] = '\0' ;
          }

      new_length = atoi( argv[1] ) ;
      strcpy( string , argv[2] );

      --new_length;

      for ( i = 0; i <= new_length; ++i )
          { 
            new_prefix[i] = string[i]; 
          }
      printf("%s", new_prefix ) ;
      }
}
