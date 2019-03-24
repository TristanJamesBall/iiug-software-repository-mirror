/*******************************************************************************
 maxextents.c: Determines the total number of INFORMIX extents for a table based 
               on a few parameters.
       Author: Tim Schaefer, Copyright 1996 All Rights Reserved
    Reference: Informix Guide to SQL Tutorial Version 4.1, July 1991
               Informix Press, Part No. 000-7028
*******************************************************************************/
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

main( argc, argv )
int argc ;
int **argv ;
{
int pagesize = 0 ; /* BUFFSIZE 2048     */
int colspace = 0 ; /* # of cols         */
int idxspace = 0 ; /* # of idxs         */
int idxparts = 0 ; /* # of cols in idxs */

int numcols  = 0 ;
int numidxs  = 0 ;
int numidxp  = 0 ;
int calc1    = 0 ;
int calc2    = 0 ;

float extspace = 0.00 ;
int maxetxsp = 0 ;

int pageuse  = 0 ;
int rowsize  = 0 ;
int homerow  = 0 ;
int overpage = 0 ;
int homemax  = 0 ;

if ( argc != 1 )
   {
    pagesize = atoi( argv[1] ) ;
    numcols  = atoi( argv[2] ) ;
    numidxs  = atoi( argv[3] ) ;
    numidxp  = atoi( argv[4] ) ;
   if ( numidxs == 0 ) 
      { 
      idxspace = 0 ;
      }
   else
      {
      idxspace = 12 * numidxs ;
      }  
   colspace = 4 * numcols ;
   pageuse  = pagesize - 28 ;
   calc1    = colspace + idxspace + idxparts + 84 ;
   extspace = pagesize - calc1 ;
   calc2    = extspace / 8 ;
   printf("Max Extents  [%d]\n", calc2 );
   }
else
   {
   printf("Usage: dbspace pagesize numcols numidxs numidxparts \n" ) ;
   print ("where: \n" );
   printf("pagesize    - page size known as BUFFSIZE in tbstat -c output \n" ) ;
   printf("numcols     - total number of columns in a table\n" ) ;
   printf("numidxs     - total number of indexes in a table\n" ) ;
   printf("numidxparts - total number of columns in each index \n" ) ;
   }
}


