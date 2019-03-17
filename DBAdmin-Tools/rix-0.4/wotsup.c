static char ident[] = "@(#) $Id: wotsup.c,v 1.2 2002/11/24 10:37:47 rix Exp $";

/*
	wotsup.c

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
 * $Log: wotsup.c,v $
 * Revision 1.2  2002/11/24 10:37:47  rix
 * 'rixhost' variable removed
 *
 * Revision 1.1  2002/10/22 15:10:35  rix
 * Initial revision
 *
 */


#include "rix.h"
#include "vector.h"

#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <errno.h>

char	*progname;

void	wotsup(void);

int	main(int argc, char **argv)
{
	progname=(char*) strdup(argv[0]);

	wotsup();
	return(0);
}

void	wotsup()
{
	int			rix_id, rix_id2;
	int			cmd_id;
	int			hosts, instances;
	int			n, m;
	char		*hostname, *instancename;
	char		*txt;
	int			i, j;
	int			output;
	unsigned short exitcode;

	if	( (rix_id=rix_connect(rix_get_rixhost())) <= 0 )
	{
		perror(progname);
		exit(errno);
	}

	hosts=rix_get_hosts(rix_id);

	n=get_count(hosts);

	for	(i=0; i<n; i++)
	{
		hostname=(char*) get_elem(hosts, i);

		instances=rix_get_instances(rix_id, hostname);

		if	( (rix_id2=rix_connect(hostname)) <= 0 )
		{
			perror(hostname);
			continue;
		}

		m=get_count(instances);

		for	(j=0;j<m;j++)
		{
			instancename=(char*) get_elem(instances, j);

			cmd_id=rix_new_command(rix_id2, instancename, "onstat -");

			if	( rix_execute_command(rix_id2, cmd_id) == RIX_OKAY )
			{
				output=rix_get_output(rix_id2, cmd_id);
				exitcode=rix_get_exitcode(rix_id2, cmd_id);

				fprintf(stdout, "%s (%s) is ", instancename, hostname);

				switch (exitcode)
				{
					case 0 :
						fprintf(stdout, "Initializing");
						break;
					case 1 :
						fprintf(stdout, "Quiescent");
						break;
					case 2 :
						fprintf(stdout, "in Fast Recovery");
						break;
					case 3 :
						fprintf(stdout, "Archive Backup");
						break;
					case 4 :
						fprintf(stdout, "Shutting Down");
						break;
					case 5 :
						fprintf(stdout, "Online");
						break;
					case 6 :
						fprintf(stdout, "Aborting");
						break;
					case 255 :
						fprintf(stdout, "Offline");
						break;
					default :
						fprintf(stdout, "Unknown exit-status: %i", exitcode);
						break;
				}

				/* the third line of the output contains useful info,
				 eg: "Blocked:CHECKP_REQ", if it's not empty, print it. */

				txt=(char*) get_elem(output,2);

				if	( txt != (char*) NULL )
				{
					if	( strlen(txt) != 0 )
						fprintf(stdout, " -- %s --", txt);
				}

				fprintf(stdout, "\n");
			}

			rix_free_command(rix_id2, cmd_id);
		}

		destroy_vector(instances);
		rix_disconnect(rix_id2);
	}
			
	destroy_vector(hosts);
	rix_disconnect(rix_id);
}
