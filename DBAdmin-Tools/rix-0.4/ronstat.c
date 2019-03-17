static char ident[] = "@(#) $Id: ronstat.c,v 1.2 2002/11/25 17:18:30 rix Exp $";

/*
	ronstat.c

    rix - Remote InformiX
    Copyright (C) 2002  Oninit

    Richard Harnden <rh@oninit.com>


    This program is free software; you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation; either version 2 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program; if not, write to the Free Software
    Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
*/

/*
 * $Log: ronstat.c,v $
 * Revision 1.2  2002/11/25 17:18:30  rix
 * add error message functions
 * add workaround for lack of basename
 *
 * Revision 1.1  2002/10/22 15:12:46  rix
 * Initial revision
 *
 */


#include "rix.h"
#include "vector.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#else
	#define PACKAGE "rix"
	#define VERSION "?.?"
#endif

#include <stdio.h>
#include <errno.h>
#include <string.h>
#include <stdlib.h>

#ifdef HAVE_LIBGEN_H
	#include <libgen.h>
#endif

static inline void connect_error(int rix_id);
static inline void check_error(int rix_id, int check,
								const char *progname,
								const char *hostname,
								const char *instance,
								const char *command);

int	main(int argc, char **argv)
{
	int			rix_id;
	int			cmd_id;
	int			i,j,n;
	char		command[256];
	char		*hostname;
	int			check;
	int			output;
	unsigned short exitcode;
	char		*progname, *instance;
	char		*rixname;

	progname=argv[0];

	if	( argc == 2 && ( strcmp(argv[1], "-V") == 0 || strcmp(argv[1], "--version") == 0 ) )
	{
		fprintf(stdout, "%s %s\n", PACKAGE, VERSION);
		return(EXIT_SUCCESS);
	}

	if	( argc < 2 )
	{
		fprintf(stderr, "Usage: %s <instance> [<options> ...]\n", progname);
		return(EXIT_FAILURE);
	}

	#ifdef HAVE_LIBGEN_H
		rixname=basename(progname);
	#else
		if	( (rixname=strrchr(progname, '/')) == (char*) NULL )
			rixname=strdup(progname);
		else
			rixname++;
	#endif

	sprintf(command, &rixname[1]);

	instance=argv[1];

	for	(i=2;i<argc;i++)
	{
		if ( (strlen(command) + strlen(argv[i]) + 2) > 256 )
			break;

		strcat(command, " ");
		strcat(command, argv[i]);
	}

	hostname=rix_get_rixhost();

	for	(j=0;j<2;j++)
	{
		if	( (rix_id=rix_connect(hostname)) <= -1 )
		{
			fprintf(stderr, "%s: Cannot connect to rixd on %s ",
							progname, hostname);

			connect_error(rix_id);
		}

		if ( (cmd_id=rix_new_command(rix_id, instance, command)) == RIX_ERROR )
		{
			perror(progname);
			exit(EXIT_FAILURE);
		}

		check=rix_check_command(rix_id, cmd_id);

		if	( check != RIX_OKAY )
		{
			if	( check == RIX_REFER )	/* instance is not on current host */
			{
				hostname=rix_get_host(rix_id, cmd_id);
				fprintf(stdout, "%s: Trying %s ...\n", progname, hostname);
	
				rix_disconnect(rix_id);

				continue;
			}

			check_error(rix_id, check, progname, hostname, instance, command);
		}

		if	( (check=rix_execute_command(rix_id, cmd_id)) == RIX_OKAY )
		{
			output=rix_get_output(rix_id, cmd_id);

			n=get_count(output);

			for	(i=0; i<n; i++)
					fprintf(stdout, "%s\n", (char*) get_elem(output, i));

			exitcode=rix_get_exitcode(rix_id, cmd_id);
			rix_disconnect(rix_id);

			return(exitcode);
		}
		else
			check_error(rix_id, check, progname, hostname, instance, command);

		break;
	}

	return(EXIT_FAILURE);
}

static void connect_error(int rix_id)
{
	switch (rix_id)
	{
		case RIX_UNKNOWN_HOST :
			fprintf(stderr, "(unknown host)\n");
			break;
		case RIX_NO_SERVICE :
			fprintf(stderr, "(cannot find rix/tcp in /etc/services)\n");
			break;
		case RIX_SOCKET :
		case RIX_CONNECT :
			fprintf(stderr, "(%s)\n",
							errno==0 ? "network error" : strerror(errno));
			break;
		default :
			fprintf(stderr, "\n");
			break;
	}

	exit(EXIT_FAILURE);
}

static inline void check_error(int rix_id, int check,
								const char *progname,
								const char *hostname,
								const char *instance,
								const char *command)
{
	switch (check)
	{
		case RIX_INSTANCE :
			fprintf(stderr, "%s: Unknown instance \"%s\"\n",
									progname, instance);
			break;
		case RIX_COMMAND :
			fprintf(stderr, "%s: Unknown command \"%s\"\n",
								progname, command);
			break;
		case RIX_PERMISSION :
			fprintf(stderr, "%s: (%s:%s) Permission Denied\n",
								progname, hostname, instance);
			break;
		default :
			perror(progname);
			break;
	}

	rix_disconnect(rix_id);
	exit(EXIT_FAILURE);
}
