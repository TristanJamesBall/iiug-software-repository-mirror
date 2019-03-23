/*
 ----------------------------------------------------------------------------
       PROGRAM: sqlerr.ec
        MODULE: sqlerr.ec
   DESCRIPTION: Displays SQL error messages.
        AUTHOR: Tim Schaefer, The Computer Business Company, Inc.
         LOGIN: tims
        LATEST: Tue Nov 28 15:52:58 EST 1995
         USAGE: Link into ESQL C program.
  DEPENDENCIES: sqlerr.ec
          MAKE: esql sqlerr.ec -o sqlerr
         NOTES: 
 ----------------------------------------------------------------------------
*/

/* This is new information */

#include <stdio.h>
#include <string.h>
$include sqlca;

extern char sql_err_msg[1000];

sqlerr_msg()
{
char get_err_msg[1000];

strcpy(get_err_msg,'\0');
strcpy(sql_err_msg,'\0');

       rgetmsg( (short)sqlca.sqlcode,  get_err_msg ,  sizeof(get_err_msg));
       sprintf(sql_err_msg, "[%d]:%s\n", sqlca.sqlcode, get_err_msg );
       return(0);
}
