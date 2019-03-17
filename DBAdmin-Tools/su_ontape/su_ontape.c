/*-----------------------------------------------------------------------------
Module: su_ontape.c
Author: mark collins
Date: 07/17/96
Comments:
	This program allows anyone with execute authority to run the Informix
	"ontape" utility.  Normally, this utility must be run by either "root"
	or "informix" user.  The program constructs a full path reference to
	the "ontape" executable.  It then searches the user database (/etc/passwd)
	to find the entry for user "informix" and switches to that user.
	Finally, it performs execv() to perform the "ontape" command.  It
	passes any command line arguments to ontape.

	For this to work, the executable of this program must be owned by
	user "informix" and permissions must be set to allow set-user
	(e.g., -rwsrwxrwx).

	For those systems which do not support the setresuid() call, modify
	main() to use the older setuid() call instead.  For details, see
	your man pages.

	With only a few changes in create_command_line() and check_args(),
	this program can be used to invoke onmode, oncheck, oninit, or many
	non-Informix utilities.


Contents:
	main()
	check_args()
	check_env_vars()
	create_command_line()
	print_error()


Warnings:
	This program has only been tested on Informix 7.10 running on HP-UX 9.04.
	No other platforms have been tested.  No support is provided for any
	platforms.

	Each installation will need to evaluate the list of allowed options in
	check_args() for suitability to their own situation.

---------------------------------------------------------------------------- */

#include <stdio.h>
#include <errno.h>
#include <pwd.h>
#include <grp.h>
#include <unistd.h>
#include <varargs.h>

extern char **environ;



/*-----------------------------------------------------------------------------
	function prototypes
	(I know, I know.  These should be in a "*.h" file.  Sue me.)
---------------------------------------------------------------------------- */
int check_args(char **argv);
int check_env_vars(void);
int create_command_line(char *cmd_line);
void print_error(char *error_msg);



/*-----------------------------------------------------------------------------
	Function: main
	Author: mark collins
	Date: 07/17/96
	Arguments: argc integer counter of arguments passed to the program,
		   argv a null-terminated list of pointers to character arrays
			holding the arguments passed to the program
	Decription:
	Return Value: none.  Since this program performs an execv(), the
			return code is actually that from ontape.
---------------------------------------------------------------------------- */
main(int argc, char** argv)

{
	char	user_name[] = "informix";
	char	root_user_name[] = "root";
	char	command_line[119]="";
	uid_t	informix_uid;
	uid_t	root_uid;
	uid_t	current_uid;

	struct passwd *password_entry;

/*																*/
/*	  Check environemt variables.  If they are not set, get out	*/
/*	  now.														*/
/*																*/
	if (check_env_vars ())
		return 1;

/*																*/
/*	  try to create the full path to "ontape".  If any errors,	*/
/*	  get out now.												*/
/*																*/
	if (create_command_line (command_line))
		return 1;

/*																*/
/*	  lookup user entry for "root" in /etc/passwd				*/
/*																*/
	password_entry = getpwnam(root_user_name);
	root_uid = password_entry->pw_uid;

/*																*/
/*	  lookup user entry for "informix" in /etc/passwd			*/
/*																*/
	password_entry = getpwnam(user_name);
	informix_uid = password_entry->pw_uid;

/*																*/
/*	  get uid for current user									*/
/*																*/
	current_uid = getuid();

/*																*/
/*	  If you're already "root" or "informix", bypass 			*/
/*	  check_args() and setresuid().  Assume that these guys 	*/
/*	  know what args to use.  Why would they use this and not 	*/
/*	  just go straight to ontape?  Maybe this is being called 	*/
/*	  from a script.											*/
/*																*/
	if ((current_uid != informix_uid) &&
		(current_uid != root_uid))
	{

	/*															*/
	/*	  Check command line arguments.  If a forbidden value 	*/
	/*	  is entered, quit.										*/
	/*															*/
		if (check_args (argv))
			return 1;
	
	/*															*/
	/*	  change real, effective, and saved user id to 			*/
	/*	  "informix"											*/
	/*															*/
		setresuid(informix_uid,
				informix_uid,
				informix_uid);
	}

/*																*/
/*	  reset argv[0] to be equal to the full-path description	*/
/*	  of "ontape".  Without this, ontape will receive argv[0]	*/
/*	  equal to the name used to invoke this program.  This may	*/
/*	  or may not be important, so I did it just to be safe.		*/
/*																*/
	argv[0] = command_line;

/*																*/
/*	  execv() to the "ontape" utility, passing command-line		*/
/*	  arguments.  The execv() will cause ontape to overlay		*/
/*	  this executable in memory, rather than create a new		*/
/*	  shell.  This should minimize (hopefully, eliminate)		*/
/*	  the risk of the newly-empowered user being able to use	*/
/*	  his/her god-like powers improperly.						*/
/*																*/
	execv(command_line, argv);

/*																*/
/*	  If we get to this point, the execv() did not work.   		*/
/*	  Display an error message and get out.						*/
/*																*/
	print_error("Unable to execv().  Call DBA.");
	return 1;
}


/*-----------------------------------------------------------------------------
	Function: check_args
	Author:   mark collins
	Date: 08/07/96
	Arguments: none
	Decription:

		Test each of the command line arguments.  If any forbidden values
		are encountered, quit.  Alternatively, it might be simpler just to
		check for the allowed values and quit if anything other than those
		were passed.

		For ontape, do not allow the following arguments:
			-r - restore from archive
			-l - perform logical restore
			-p - perform physical restore to HDR
			-N - change logging status to no logging
			-B - change logging status to buffered logging
			-U - change logging status to unbuffered logging
			-A - change logging status to ANSI

		For ontape, allow the following arguments:
			-s - perform archive as specified by accompanying args
			-L - level of archive (used with -s, above)
			-a - perform logical log backup
			-c - perform continuous logical log backup

	Return Value: int - 0 if successful, 1 if error
---------------------------------------------------------------------------- */

int check_args(char **argv)
{

	int i,j;

	for (i = 1; argv[i]; i++)
	{
	/*															*/
	/*	  if first char of arg is '-', this is a switch for		*/
	/*	  ontape.  Check each char in string.					*/
	/*															*/
		if (argv[i][0] == '-')
		{
			for (j = 1 ; argv[i,j]; j++)	
			{
				if (argv[i][j] == 'r' \
					|| argv[i][j] == 'l' \
					|| argv[i][j] == 'p' \
					|| argv[i][j] == 'N' \
					|| argv[i][j] == 'B' \
					|| argv[i][j] == 'U' \
					|| argv[i][j] == 'A' \
				   )
				{
					print_error("Must be user \"informix\" or \"root\" to use these command line options");
					return 1;
				}
			}
		}
	}

	return 0;
}


/*-----------------------------------------------------------------------------
	Function: check_env_vars
	Author:   mark collins
	Date: 08/01/96
	Arguments: none
	Decription:

		Test $INFORMIXSERVER and $ONCONFIG.  This just checks to see if
		they are set, it performs no validity testing.  I'm not sure if
		$ONCONFIG is actually required, may remove it later.  $INFORMIXDIR
		is tested in create_command_line(), so I do not bother with it
		here.

	Return Value: int - 0 if successful, 1 if error
---------------------------------------------------------------------------- */

int check_env_vars(void)
{
	char	env_var[99];

/*																*/
/*	  Check a couple of environment variables.  If they are		*/
/*    not set, present error message and return to calling		*/
/*	  statement.												*/
/*																*/
	strcpy(env_var,getenv("INFORMIXSERVER"));
	if (strlen(env_var) == 0)
	{
		print_error("Unable to read environment variable: INFORMIXSERVER");
		return 1;
	}
	strcpy(env_var,getenv("ONCONFIG"));
	if (strlen(env_var) == 0)
	{
		print_error("Unable to read environment variable: ONCONFIG");
		return 1;
	}
	return 0;
}



/*-----------------------------------------------------------------------------
	Function: create_command_line
	Author:   mark collins
	Date: 07/17/96
	Arguments: cmd_line - pointer to character array
	Decription:

		It might be nice to add a stat() of the resulting cmd_line.  This
		could verify that the file is owned by "informix" and has proper
		permissions.  This is not required, since the ontape will fail if
		these are not correct, thus someone will bring this to your
		attention.

	Return Value: int - 0 if successful, 1 if error
---------------------------------------------------------------------------- */

int create_command_line(char *cmd_line)
{
	char	dbdir[99];
	int		char_num=0;

/*																*/
/*	  Check value of $INFORMIXDIR.  If it is not set, present	*/
/*    error message and return to calling statement.			*/
/*																*/
	strcpy(dbdir,getenv("INFORMIXDIR"));
	if (strlen(dbdir) == 0)
	{
		print_error("Unable to read environment variable: INFORMIXDIR");
		return 1;
	}
	strcat(cmd_line,dbdir);
	char_num = strlen(cmd_line) - 1;

/*																*/
/*	  Does $INFORMIXDIR end with a "/"?							*/
/*																*/
	if (cmd_line[char_num] != '/')
		strcat(cmd_line,"/bin/ontape");
	else
		strcat(cmd_line,"bin/ontape");

	return 0;
}



/*-----------------------------------------------------------------------------
	Function: print_error
	Author:   mark collins
	Date: 07/17/96
	Arguments: error_msg - pointer to character array
	Decription:
	Return Value: void
---------------------------------------------------------------------------- */

void print_error(char *error_msg)
{
		fprintf(stderr,"\nERROR!  ERROR!  ERROR!  ERROR!  ERROR!\n");
		fprintf(stderr,"\t%s\n", error_msg);
}
