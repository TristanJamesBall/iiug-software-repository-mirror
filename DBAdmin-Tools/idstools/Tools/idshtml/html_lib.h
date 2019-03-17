/*
 ----------------------------------------------------------------------------
       PROGRAM: html_lib.h
        MODULE: html_lib.h
   DESCRIPTION: Header file for the html_lib.ec module and other programs.
        AUTHOR: Tim Schaefer, The Computer Business Company, Inc.
         USAGE: html_lib.h
  DEPENDENCIES: html_lib.ec 
          MAKE: if used , include this line in your ESQLC module:
                $ include "html_lib.h";
 -----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
          $Id: html_lib.h,v 1.1 1999/07/09 16:42:56 informix Exp $
    $Revision: 1.1 $
      $Author: informix $
       $State: Exp $
        $Date: 1999/07/09 16:42:56 $
      $Locker:  $
         $Log: html_lib.h,v $
         Revision 1.1  1999/07/09 16:42:56  informix
         Initial revision

 ----------------------------------------------------------------------------
*/

#include <ctype.h>
#include <decimal.h>
#include <errno.h>
#include <math.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <stdio.h>
#include <string.h>

$char col_name[19] ;
$char created[21] ;
$char db_name[61] ;
$char db_space[41] ;
$char dbenv[81] ;
$char idx_name[21] ;
$char locklevel[2];
$char owner[9];
$char server[19] ;
$char tab_name[19] ;
$char tabname[20];
$char tabtype[2];
$char tblname[19] ;

$int fextsize ;

FILE *ccx_file_ptr ;
FILE *col_file_ptr ;
FILE *constr_file_ptr ;
FILE *idx_file_ptr ;
FILE *tbl_file_ptr ;

char c_file_name[41] ;
char ccx_file_name[41] ;
char col_file_name[41] ;
char constr_file_name[41] ;
char ct_str[126] ;
char dt_size[36] ;
char fld_nm[12] ;
char hex_string[5] ;
char idx_file_name[41] ;
char intv_size[36] ;
char large_fld[12] ;
char msgbuf[81] ;
char not_null[10] ;
char ref_ptr_chr[2];
char small_fld[12] ;

$char t_colname[19];
$char t_constrname[19];
$char t_cpart[19];
$char t_db_name[41];
$char t_file_name[41];
$char t_idxname[19];
$char t_tabname[19];
$char t_target[21];
$char tbl_file_name[41] ;
$char title_string[81];

float datpages ; 
float datrows ; 
float diskpages ; 
float homemax ; 
float homerow ; 
float overpage ; 

int file_flag  ;
int ref_ptr_int;
int ret_lngth  ;

$ int tabid  ;
$ int rowsize ; 

long col_cnt ;
long con_cnt ;
long estrows ; 
long expages ; 
long fld_size ; 
long idx_cnt ;
long large_lngth ; 
long large_size ;
long max_length ;
long maxrow ; 
long min_length ;
long msize ;
long nsize ;
long null_size ;
long pagesize ; 
long pageuse ; 
long small_lngth ; 
long small_size ;
long tab_cnt ;
long typrow ; 
$int nextsize ;
