/*
 ----------------------------------------------------------------------------
       PROGRAM: ascii_lib.h
        MODULE: ascii_lib.h
   DESCRIPTION: Header file for the ascii_lib.ec module and other programs.
        AUTHOR: Tim Schaefer, Data Design Technologies, Inc.
         USAGE: ascii_lib.h
  DEPENDENCIES: ascii_lib.ec 
          MAKE: if used , include this line in your ESQLC module:
                $ include "ascii_lib.h";
 -----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
          $Id: ascii_lib.h,v 1.1 1997-06-01 12:22:50-04 inxutil Exp $
    $Revision: 1.1 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-01 12:22:50-04 $
      $Locker:  $
         $Log: ascii_lib.h,v $
         Revision 1.1  1997-06-01 12:22:50-04  inxutil
         Initial revision

 ----------------------------------------------------------------------------

include "cnvt_type.h"
*/

#include <ctype.h>
#include <decimal.h>
#include <errno.h>
#include <math.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>


$char col_name[19] ;
$char created[21] ;
$char locklevel[2];
$char owner[9];
$char tab_name[19] ;
$char tabname[20];
$char tabtype[2];


$int fextsize ;
$int nextsize ;
$int tabid  ;

FILE *ccx_file_ptr ;
FILE *col_file_ptr ;
FILE *constr_file_ptr ;
FILE *idx_file_ptr ;
FILE *tbl_file_ptr ;

char c_file_name[41] ;
char ccx_file_name[41] ;
char col_file_name[41] ;
char constr_file_name[41] ;
char idx_file_name[41] ;
char ref_ptr_chr[2];
char t_colname[19];
char t_constrname[19];
char t_cpart[19];
char t_db_name[41];
char t_file_name[41];
char t_idxname[19];
char t_tabname[19];
char t_target[21];
char tbl_file_name[41] ;
char title_string[81];

float datpages ; 
float diskpages ; 
float homemax ; 

int file_flag  ;
int ref_ptr_int;

long col_cnt ;
long con_cnt ;
long estrows ; 
long idx_cnt ;
long pageuse ; 
long small_lngth ; 
long small_size ;
long tab_cnt ;


