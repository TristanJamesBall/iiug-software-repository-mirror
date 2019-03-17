/******************************************************************************

       PROGRAM: fgl_lib.c
        MODULE: fgl_lib.c
   DESCRIPTION: fgl_isalnum, fgl_isdigit, fgl_strstr functions for 4GL
        AUTHOR: Tim Schaefer, Data Design Technologies, Inc.
         LOGIN: tschaefe, informix
      ORIGINAL: Fri Oct 20 12:01:43 EDT 1995
         USAGE: Link into your 4GL program. 


          MAKE: cc -c fgl_lib.c -o fgl_lib.o

          c4gl: c4gl -c fgl_lib.c

	Use with another 4GL compile:

	c4gl my.4gl fgl_lib.c -o my.4ge

	-------------------------------------------------------------------
                                RCS LOG
         $Author: informix $
           $Date: 1999/08/06 00:46:21 $
            $Log: fgl_lib.c,v $
            Revision 1.1  1999/08/06 00:46:21  informix
            Initial revision

	-------------------------------------------------------------------

	NOTES: 

	These functions are linked in at compile time to provide a 
	validation on any character string passed to either of these 
	functions for:

	fgl_isdigit	- is it a digit only string	- isdigit() 
	fgl_strstr	- find string2 in string1 	- strstr()
	fgl_strcmp	- compare two strings      	- strcmp()
        
	Return codes are zero for characters that do not qualify yes.

	SAMPLE 4GL FOUND in check_string.4gl. 

 	CALL fgl_isdigit ( string, str_len )              RETURNING ret_code
	CALL  fgl_strstr ( str1, str2, strlen1, strlen2 ) RETURNING ret_code
	CALL  fgl_strcmp ( str1, str2, strlen1, strlen2 ) RETURNING ret_code

	------------------------------------------------------------------------

        Additional strcmp Code Sample:

	Here a separate function holds an if-statement for each field edited in 
        an INPUT statement.

	The input is completed, and you might put a call to this function AFTER 
	INPUT:

	FUNCTION my_function()

	INPUT ...
	.
	.
	.

	AFTER INPUT

	CALL chk_fields()

	.
	.
	.
	END FUNCTION

	FUNCTION chk_fields()

	DEFINE ret_code		INTEGER
	DEFINE str_len1		INTEGER
	DEFINE str_len2		INTEGER
	DEFINE note_str		CHAR(70)
	
	# One field is shown but you should have one of these for each field
	  in your INPUT block:

        LET ret_code = 0
        LET str_len1 = length ( hold_buf.zip )
        LET str_len2 = length ( edit_buf.zip )

        CALL fgl_strcmp( hold_buf.zip, edit_buf.zip,  str_len1, str_len2 ) 
		RETURNING ret_code

        IF ret_code != 0 THEN
	        LET note_str = "zip [", hold_buf.zip CLIPPED, "] > [", 
			edit_buf.zip CLIPPED, "]"
	        CALL audit_trail ( note_str )
        END IF

	END FUNCTION


	FUNCTION audit_trail ( note_str )
	DEFINE note_str		CHAR(70)

		INSERT INTO my-audit-trail-table
			note_str

	END FUNCTION

 ----------------------------------------------------------------------------
                               RCS Information
 ----------------------------------------------------------------------------

      $Header: /home/informix/Work/4GL/RCS/fgl_lib.c,v 1.1 1999/08/06 00:46:21 informix Exp $
      $Source: /home/informix/Work/4GL/RCS/fgl_lib.c,v $
          $Id: fgl_lib.c,v 1.1 1999/08/06 00:46:21 informix Exp $
    $Revision: 1.1 $
      $Author: informix $
       $State: Exp $
        $Date: 1999/08/06 00:46:21 $
      $Locker:  $
         $Log: fgl_lib.c,v $
         Revision 1.1  1999/08/06 00:46:21  informix
         Initial revision

  Revision 1.1  1995/11/28  14:37:42  tims
  Initial revision

 ******************************************************************************/ 

#include <stdio.h>
#include <ctype.h>
#include <string.h>
#include <pwd.h>
#include "/opt/informix/ids/incl/tools/fglapi.h"
#include "/opt/informix/ids/incl/tools/fgllib.h"
#include "/opt/informix/ids/incl/tools/fglsys.h"

/*

	You need to change the above paths to
	correspond to the correct path to your
	$INFORMIXDIR!!!

*/

/******************************************************************************
 * fgl_isdigit: C routine to check if a char is a digit
 *
 * Returns a NON-ZERO value if string passed IS A DIGIT-ONLY-STRING
 *
 * Usage: CALL fgl_isdigit ( string, str_len ) RETURNING ret_code
 *
 ******************************************************************************/ 
fgl_isdigit( num_args )
int num_args;
{
long ret_code ;
int i;
int str_len; 
char char_str[21] ; 
popint(&str_len);
++str_len;
popquote(&char_str,str_len);

ret_code = 0;
for ( i = 0 ; i < str_len ; i++ )
    {
       if ( char_str[i] != NULL ) 
          {

          ret_code = isdigit ( char_str[i] ) ;

          if ( ret_code == 0 && i < str_len  )
             {
             break;
             }
          }
    }
   --str_len;
   retint( ret_code );
   return(1);
}

/******************************************************************************
 * fgl_strstr: C routine to check if a string is present in another string
 *
 * Returns a ZERO value if string2 is in string1 
 * String1 must be longer than string2
 *
 * Usage: CALL fgl_strstr ( str1, str2, strlen1, strlen2 ) RETURNING ret_code
 *
 ******************************************************************************/ 

fgl_strstr( nargs )
int nargs;
{
int ret_code ;

int str_len1;
int str_len2;
char char_str1[501]; 
char char_str2[501]; 

popint(&str_len1);
++str_len1;

popint(&str_len2);
++str_len2;

popquote( &char_str1, str_len1 );
popquote( &char_str2, str_len2 );


ret_code = 0;
ret_code = strstr( char_str1, char_str2 );


retint(ret_code);
return(1);
}


/*******************************************************************************
 * fgl_strcmp: compare two strings.
 * 
 * Returns a non-zero value if the strings are not the same.
 * 
 * Usage: CALL fgl_strcmp ( str1, str2, strlen1, strlen2 ) RETURNING ret_code
 *
 *******************************************************************************/

fgl_strcmp( nargs )
int nargs;
{
int ret_code ;

int str_len1;
int str_len2;
char char_str1[501]; 
char char_str2[501]; 

popint(&str_len1);
++str_len1;
popint(&str_len2);
++str_len2;
popquote( &char_str1, str_len1 );
popquote( &char_str2, str_len2 );

ret_code = 0 ;
ret_code = strcmp( char_str1, char_str2 );

retint(ret_code);
return(1);
}

