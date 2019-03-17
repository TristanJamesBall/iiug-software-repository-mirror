/*   get_user.c   Get User Login Name
 *
 *
 *   Summary:  C function to obtain current user's login-ID
 *
 *   Environment:  SunOS 4.1, Informix-4GL
 *
 *   Submitted by:  Walt Hultgren <walt@rmy.emory.edu>
 *
 *
 *   This function allows an Informix-4GL routine to obtain the Login-ID
 *   under which the process is running.  This is sometimes necessary
 *   since the "user" keyword can only be used in certain situations.
 *
 *
 *   Example:
 *
 *      define  user_id  char(8)  { user login-ID }
 *
 *      call get_user() returning user_id
 *
 */


#include <stdio.h>
#include <pwd.h>


int get_user ( narg )

  int narg;

  {
    struct passwd *pwentry;     /* pointer to a passwd entry */

    static char *null_st = "";  /* pointer to a null string, as opposed to */
                                /* a null string pointer                   */


    /*   Get passwd entry for real uid   */

    if ( ( pwentry = getpwuid ( getuid() ) ) == (struct passwd *)NULL )
      {
        pwentry->pw_name = null_st;
      }


    /*   Return user name to Informix-4GL by pushing its pointer onto   */
    /*   I4GL's stack.                                                  */

    retquote( pwentry->pw_name );

    return 1;
  }
