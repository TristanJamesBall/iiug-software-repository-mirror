/*
 -----------------------------------------------------------------------------
   FUNCTION: sqlerr_msg()

DESCRIPTION: Returns an SQL ERROR message and an ISAM error message to a
             4GL program.

     AUTHOR: Tim Schaefer, The Computer Business Company, Inc.

    CREATED: Mon Sep 10 10:41:35 EDT 1995

    OUTPUTS: Loads the  sql_err_msg string with a string for SQLCA.SQLCODE
             Loads the sql_isam_msg string with a string for SQLCA.SQLERRD[1]

      NOTES: Put the same strings in your 4GL GLOBALs reference.  The strings
             are loaded here, you need only DISPLAY them in your 4GL program,
             or write them out to an error log file in the 4GL program.
 -----------------------------------------------------------------------------
*/

#include <stdio.h>
#include <string.h>
$include sqlca;


extern char sql_err_msg[500];
extern char sql_isam_msg[500];

sqlerr_msg()
{
  char get_err_msg[500];

  rgetmsg( (short)sqlca.sqlcode,  get_err_msg ,  sizeof(get_err_msg));
  sprintf(sql_err_msg, "SQLCA.SQLCODE     SQL [%d]:%s\n", sqlca.sqlcode, get_err_msg );
  rgetmsg( sqlca.sqlerrd[1],  get_err_msg ,  sizeof(get_err_msg));
  sprintf(sql_isam_msg,"SQLCA.SQLERRD[1] ISAM [%d]:%s\n", sqlca.sqlerrd[1], get_err_msg );
  return(0);
}
