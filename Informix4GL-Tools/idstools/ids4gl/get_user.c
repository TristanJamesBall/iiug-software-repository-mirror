/*
                                    get_user.c
       AUTHOR:  Tim Schaefer, 
                Copyright 1991, 1992, 1993, 1999  ALL RIGHTS RESERVED
        LATEST: Mon May 23 13:30:02 EDT 1994
         USAGE: get_user.c     
       PROGRAM: get_user.c
   DESCRIPTION: Gets the unix user id from the unix operating system.
         USAGE: get_user.c     

   This is the stand-alone C program companion to get_uid.c.  It 
   allows you to test the correct/best method for getting a user id
   out of the UNIX/freenix operating system.

   To use this program:  cc get_user.c -o get_user

   Only one of these should be necessary, there are four methods 
   included to allow you to try different things.

   -------------------------------------------------------------------
                                RCS LOG
       $Author: informix $
         $Date: 1999/07/24 00:27:37 $
      $Modtime:$
          $Log: get_user.c,v $
          Revision 1.1  1999/07/24 00:27:37  informix
          Initial revision

   -------------------------------------------------------------------

*/
#include <stdio.h>
#include <pwd.h>
#define BUF_SIZE 9
main()
{
  int i;
  int pw_usr_id = 0;
  int usr_id_no = 0;
  int eff_usr_id_no = 0;
 char usr_name_str[BUF_SIZE];
 char *usr_name ;

 for ( i = 1; i <= BUF_SIZE ; ++i ) 
     { 
       usr_name_str[i] = '\0'; 
     }

     usr_id_no = getuid();
 eff_usr_id_no = geteuid();
      usr_name = (char *) getlogin();
      cuserid(usr_name_str);  

 printf ("  getuid:[%d]\n", usr_id_no );
 printf (" geteuid:[%d]\n", eff_usr_id_no );
 printf ("getlogin:[%s]\n", usr_name );
 printf (" cuserid:[%s]\n", usr_name_str );
}
