/*
   -----------------------------------------------------------------------------
  
       PROGRAM: FOR USE WITH A 4GL PROGRAM ONLY - 
        MODULE: get_uid.c
   DESCRIPTION: gets the user id out of a freenix/unix environment

          MAKE: c4gl get_uid.c -c

        AUTHOR: Tim Schaefer, Data Design Technologies, Inc.
                Copyright 1999 All Rights Reserved.
  
       CREATED: Fri Jul 23 20:01:23 EDT 1999

         NOTES:

    You need to include get_uid.c in a 4GL makefile as an object file:

    get_uid.o: get_uid.c
	c4gl -c get_uid.c

    Additionally, you can compile it outside your makefile with 
    "c4gl -c get_uid.c " .  You also need to edit the informix path
    that is shown in get_uid.c for the header files--the .h files--
    and make sure they point to where the appropriate header file
    is located.  If you make sure the C file exists before running
    bas_4gl1 , it will be included when the make_mk program is called
    and creates the makefile.

    A sample 4GL code piece:

    DEFINE a_user_id    CHAR(8)

    INITIALIZE a_user_id TO NULL

    CALL get_usr_id ( numargs ) RETURNING a_user_id 

    LET err_file_name = \"/tmp/\",  a_user_id CLIPPED, \".errlog\"

   -----------------------------------------------------------------------------
                                RCS LOG
       $Author: informix $
         $Date: 1999/08/06 01:09:45 $
      $Modtime:$
          $Log: get_uid.c,v $
          Revision 1.2  1999/08/06 01:09:45  informix
          minor documentation changes

          Revision 1.1  1999/07/24 00:11:48  informix
          Initial revision

   -----------------------------------------------------------------------------
*/
#include <stdio.h>
#include <pwd.h>
#include "/opt/informix/ids/incl/tools/fglapi.h"
#include "/opt/informix/ids/incl/tools/fgllib.h"
#include "/opt/informix/ids/incl/tools/fglsys.h"
get_usr_id( nargs )
int nargs;
{
char *usr_name;
popint( &nargs );
usr_name = (char *) getlogin();
retquote( usr_name ); 
return(1)  ;
}
