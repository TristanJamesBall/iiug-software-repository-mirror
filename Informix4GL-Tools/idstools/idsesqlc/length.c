/*
                                   length.c
      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
               Copyright 1991, 1992, 1993, 1994  ALL RIGHTS RESERVED
        USAGE: length.c     
  DESCRIPTION: returns the length of a string passed to it. 
        USAGE: length string
      RETURNS: -1 on error, length of string if successfull.
   -------------------------------------------------------------------
       $Author: informix $
         $Date: 1999/07/24 00:21:07 $
      $Modtime:$
          $Log: length.c,v $
          Revision 1.1  1999/07/24 00:21:07  informix
          Initial revision

   -------------------------------------------------------------------
*/
#include <stdio.h>

main( argc, argv, env )
int argc;
char **argv;
char **env;
{
   int len = 0;

if ( argc != 2 ) 
   {
   printf("Usage:\t%s string-to-measure \n", argv[0] );
   exit(-1);
   }
else
   {
      len = strlen ( argv[1] );
      printf("%i", len ) ;
   }
}
