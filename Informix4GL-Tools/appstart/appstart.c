/*   appstart.c   Start an Informix application from the shell
 *
 *
 *                        (c) Copyright 1992 by
 *
 *              Yerkes Research Center of Emory University
 *                        Atlanta, Georgia, U.S.A.
 *
 *                          All Rights Reserved.
 *
 *
 *   This file contains the source for a prototype of the program "appstart"
 *   described in the paper "Varying Informix Database Permissions by
 *   Application Under Unix" presented at the 1992 Informix Worldwide User
 *   Conference (IWUC92).
 *
 *   This version of appstart.c should compile and execute under a BSD-based
 *   Unix.  However, it should not be considered suitable for production use
 *   since its primary purpose is to demonstrate the technique described in
 *   the paper.  Code that is essential to safe operation, but is not directly
 *   related to setuid proccessing, has been removed.
 *
 *   No responsibility can be assumed for any use made of the information
 *   contained in this file.  If you utilize this technique in an end-user
 *   application, you should at minimum be very familiar with the concepts
 *   of C programming and running setuid in your particular environment.
 *
 */


#include <stdio.h>
#include <pwd.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <string.h>
#include <errno.h>


#ifdef lint

#define  PREFIX     ""
#define  SETDBPATH  ""
#define  SETPATH    ""
#define  SETSHELL   ""
#define  APPBINDIR  ""

#else

    static char SCCS_ID[] = "%Z% %M% %I% %G% %U%";

#endif


#define  MAXSTR  256

/*   Globals & Start of main()  */


    char *this_prog;            /* name of this program for error messages */

    char *app_bin = APPBINDIR;  /* menu directory pathname */
    char app_path [ MAXSTR ];   /* full pathname of application program */
    char inv_home [ MAXSTR ];   /* invoking user-ID's home directory */
    char apprptdir [ MAXSTR ];  /* report directory environment entry */


main ( argc, argv )

  int argc;
  char *argv[];

  {

    void err_exit();

    struct passwd *pwentry;  /* pointer to a passwd entry */

    char app_login[9];       /* application login-ID - 8 chars max + NULL */


    /*   Save name of this program for error messages   */

    this_prog = argv[0];

    /*
       This section gets the passwd entries for the invoking user-ID and its
       corresponding application user-ID.  It then sets the real and effective
       group and user ID's to be those required for the application.
    */


    /*   Get passwd entry for invoking uid & save home directory pathname   */

    if ( ( pwentry = getpwuid ( getuid() ) ) )
      {
        strncpy ( inv_home, pwentry->pw_dir, MAXSTR );
      }
    else
      {
        err_exit ( "cannot get your passwd file entry" );
      }


    /*   Construct application login-ID from invoking login-ID   */

    strncpy ( app_login, PREFIX, 8 );
    strncat ( app_login, pwentry->pw_name, ( 8 - strlen ( PREFIX ) ) );

    app_login[8] = '\0';  /* just in case */


    /*   Get passwd entry for application login-ID   */

    if ( ! ( pwentry = getpwnam ( app_login ) ) )
      {
        err_exit ( "cannot get your passwd file entry for this application" );
      }


    /*   Insure password entry for application login-ID is "*"   */

    if ( strcmp ( pwentry->pw_passwd, "*" ) )
      {
        err_exit ( "invalid application entry in passwd file" );
      }


    /*   Set real and effective gid's required to run application   */

    if ( setregid ( pwentry->pw_gid, pwentry->pw_gid ) )
      {
        err_exit ( "error setting application group-ID" );
      }


    /*   Set real and effective uid's required to run application   */

    if ( setreuid ( pwentry->pw_uid, pwentry->pw_uid ) )
      {
        err_exit ( "error setting application user-ID" );
      }

    /*
       This section sets up the application environment and exec's the
       application program with any arguments supplied to this program.
    */


    /*   Set important environment variables here for security   */

    putenv ( SETDBPATH );
    putenv ( SETPATH );
    putenv ( SETSHELL );


    /*   Set application report directory pathname in environment   */

    strcpy ( apprptdir, "APPRPTDIR=" );
    strcat ( apprptdir, inv_home );
    strcat ( apprptdir, "/appreports" );

    putenv ( apprptdir );


    /*   Build full application program pathname   */

    strcpy ( app_path, app_bin );
    strcat ( app_path, "/" );
    strcat ( app_path, pwentry->pw_shell );


    /*   Set the default file creation permission mask to eliminate   */
    /*   group and other permissions and user execute permission      */

    umask ( 0177 );  /* note constant is octal */


    /*   Set arg0 for the exec to be the name of the application program   */

    argv[0] = pwentry->pw_shell;


    /*   exec the application program with arguments from invoking argv[]   */

    execv ( app_path, argv );


    /*   If we get here, the exec failed   */

    err_exit ( "error starting application" );


  }   /* End of main() */

/*   err_exit   Print error message and exit   */


void err_exit ( msg )

    char *msg;  /* error message */

  {

    /*   Display error message on stderr and exit   */

    fputs ( this_prog, stderr );
    fputs ( ":  ", stderr );
    fputs ( msg, stderr );
    fputs ( "\n", stderr );

    exit ( ( errno ? errno : 1 ) );

  }
