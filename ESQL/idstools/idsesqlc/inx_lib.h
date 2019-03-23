/*
 ----------------------------------------------------------------------------
       PROGRAM: inx_lib.h
        MODULE: inx_lib.h
   DESCRIPTION: Header file for the html_lib.ec module and other programs.
        AUTHOR: Tim Schaefer, The Computer Business Company, Inc.
         USAGE: $include "inx_lib.h"
  DEPENDENCIES: inx_lib.ec 
          MAKE: if used , include this line in your ESQLC module:
                 $ include "inx_lib.h";
                 $ include "cnvt_type.h" ;
 -----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------
          $Id: inx_lib.h,v 1.2 1997-06-02 23:38:49-04 inxutil Exp $
    $Revision: 1.2 $
      $Author: inxutil $
       $State: Exp $
        $Date: 1997-06-02 23:38:49-04 $
      $Locker:  $
         $Log: inx_lib.h,v $
         Revision 1.2  1997-06-02 23:38:49-04  inxutil
         corrected documentation

         Revision 1.1  1997-06-01 12:22:53-04  inxutil
         Initial revision

 -----------------------------------------------------------------------------
*/

#include <stdio.h>

char t_dbspace[21];
char t_db_name[61];
char t_tabname[19];
char t_colname[19];
char t_idxname[19];
char t_cpart[19];
char t_file_name[41];
char t_target[21];
char t_constrname[19];
char t_owner[9];
char t_fe[20];
char t_ne[20];

int f_ext ;
int n_ext ;

$ char index_name[19];

char today_date[20];
long i_date;

char title_string[81];

long file_flag ;

FILE *tbl_file_ptr ;
FILE *col_file_ptr ;
FILE *ccx_file_ptr ;
FILE *constr_file_ptr ;
FILE *idx_file_ptr ;

char c_file_name[41] ;
char tbl_file_name[41] ;
char col_file_name[41] ;
char ccx_file_name[41] ;
char constr_file_name[41] ;
char idx_file_name[41] ;
