/*
 ----------------------------------------------------------------------------
       PROGRAM: cnvt_type.h
        MODULE: cnvt_type.h
   DESCRIPTION: Header file for the cnvt_type.ec module.
        AUTHOR: Tim Schaefer, The Computer Business Company, Inc.
       CREATED: Tue Nov 28 16:16:09 EST 1995
        LATEST: Sun Jun 1 1997
         USAGE: $include "cnvt_type.h"
  DEPENDENCIES: cnvt_type.ec 
          MAKE: $include "cnvt_type.h";
         NOTES: 
 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
          $Id: cnvt_type.h,v 1.1 1997-06-01 12:22:34-04 inxutil Exp $
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:34-04 $
      $Locker:  $
         $Log: cnvt_type.h,v $
         Revision 1.1  1997-06-01 12:22:34-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/

#include <ctype.h>
#include <decimal.h>
#include <errno.h>
#include <math.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>

$ include datetime ;
$ include decimal ;
$ include sqlca ;
$ include sqlda ;
$ include sqlhdr ;
$ include sqltypes ;

$ char db_space[41] ;
$ char db_name[61] ;
$ char idx_name[21] ;
$ char dbenv[81] ;
$ char tblname[19] ;
$ char server[19] ;

char ct_str[51] ;
char dt_size[36] ;
char fld_nm[12] ;
char hex_string[5] ;
char intv_size[36] ;
char large_fld[12] ;
char msgbuf[81] ;
char not_null[10] ;
char small_fld[12] ;

float datrows ; 
float homerow ; 
float overpage ; 
float diskpages ; 
float datpages ; 
float homemax ; 

long fld_size ; 
long large_lngth ; 
long large_size ;
long max_length ;
long maxrow ; 
long min_length ;
long msize ;
long nsize ;
long null_size ;
long small_lngth ; 
long small_size ;

long estrows ; 
long expages ; 
long pagesize ; 
long pageuse ; 
long rowsize ; 
long typrow ; 
long ret_lngth ; 
