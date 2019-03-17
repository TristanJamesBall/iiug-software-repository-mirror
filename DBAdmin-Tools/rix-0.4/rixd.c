static char ident[] = "@(#) $Id: rixd.c,v 1.3 2002/12/05 12:09:06 rix Exp $";

/*
	rixd.c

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
 * $Log: rixd.c,v $
 * Revision 1.3  2002/12/05 12:09:06  rix
 * missing netinet/in.h
 *
 * Revision 1.2  2002/11/25 17:37:10  rix
 * changed exit(errno) for exit(EXIT_FAILURE)
 *
 * Revision 1.1  2002/10/28 14:43:41  rix
 * Initial revision
 *
 */


#include "rixd.h"

#include "rix.h"
#include "rixnet.h"
#include "rix_config.h"
#include "commands.h"
#include "vector.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#else
	#define LIBEXECDIR "/usr/local/libexec"
	#define RETSIGTYPE void
	#define PACKAGE "rix"
	#define VERSION "<unknown>"
#endif

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <errno.h>
#include <signal.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <unistd.h>
#include <netdb.h>
#include <netinet/in.h>
#include <syslog.h>

#ifndef NULL
	#define NULL 0
#endif

#ifndef INADDR_NONE
	#define INADDR_NONE (struct in_addr) -1
#endif

int		rixd_socket=0;
int		rix_socket=0;

char	*progname;

typedef struct
{
	unsigned short	rixstat;
	unsigned short	exitstat;
	char			*remote_host;
	instance_t		*instance;
	char			*command;
} rix_res_t;

#define RIXD_TOUT		10

static int		bind_socket(void);
static void	process_rixd(int his_socket, int commands, int hosts);

static rix_res_t	*new_result(void);
static void	free_result(rix_res_t *result);

static rix_res_t	*recv_command(int his_socket,
					int commands,
					int hosts);

static int	send_host(int his_socket, const char *hostname);
static void	send_host_list(int his_socket, int hosts);
static void	send_instance_list(int his_socket, int hosts);
static void send_exitcode(int his_socket, unsigned short exitcode);

static RETSIGTYPE	rixd_timedout(int signum);
static RETSIGTYPE	rixd_killed(int signum);

static void	rixd_exit(void);

static void	execute_rix(int his_socket, rix_res_t *result);

static void	run_command(int his_socket, rix_res_t *result);

int main(int argc, char **argv)
{
	config_t	*config;
	int			hosts, commands;
	int			config_test;

	progname=ident;

	progname=strdup(argv[0]);

	config_test=0;

	if	( argc == 2 )
	{
		if	( strcmp(argv[1], "-V") == 0
			||	strcmp(argv[1], "--version") == 0
			)
		{
			rixd_version();
			exit(EXIT_SUCCESS);
		}

		if	( strcmp(argv[1], "-?") == 0
			||	strcmp(argv[1], "--help") == 0
			)
		{
			rixd_usage();
			exit(EXIT_SUCCESS);
		}
	}

	if	( argc < 2 || argc > 3 )
	{
		rixd_usage();
		exit(EXIT_FAILURE);
	}

	if	( argc == 3 )
	{
		if	(	strcmp(argv[2], "-t") == 0
			||	strcmp(argv[2], "--test") == 0
			)
			config_test=1;
		else
		{
			rixd_usage();
			exit(EXIT_FAILURE);
		}
	}

	if	( (config=new_config(argv[1])) == (config_t*) NULL )
	{
		perror(progname);
		exit(EXIT_FAILURE);
	}

	commands=new_vector(32, free_command);
	hosts=new_vector(1, free_host);

	parse_config(config, commands, hosts);
	free_config(config);

	if	( config_test )
	{
		fprintf(stdout, "%s: Config file okay\n", progname);
		exit(EXIT_SUCCESS);
	}

	rixd(commands, hosts);

	destroy_vector(hosts);
	destroy_vector(commands);

	exit(EXIT_SUCCESS);
}

void	rixd_usage()
{
	fprintf(stdout, "Usage:\n");
	fprintf(stdout, "\t%s <config-file>\n", progname);
	fprintf(stdout, "\t%s <config-file> -t|--test\tTest <config-file>, don't start demon\n", progname);
	fprintf(stdout, "\t%s -?|--help\t\tPrint this then exit\n", progname);
	fprintf(stdout, "\t%s -V|--version\t\tPrint version\n", progname);
}

void	rixd_version()
{
	fprintf(stdout, "%s-%s\n", PACKAGE, VERSION);
}

void	rixd(int commands, int hosts)
{
	int		my_socket;
	int		his_socket;
	struct sockaddr_in	his_address;
	size_t	len;
	pid_t	daemon;
	pid_t	worker;

	my_socket=bind_socket();

	if	( (daemon=fork()) == -1 )
	{
		fprintf(stderr, "%s: Cannot fork. Errno %i\n", progname, errno);
		close(my_socket);
		rixd_socket=0;
		exit(EXIT_FAILURE);
	}

	if	( daemon != 0 )	/* ie, the parent */
	{
		close(my_socket);
		rixd_socket=0;
		exit(EXIT_SUCCESS);
	}

	if	( (daemon=setsid()) == -1 )
	{
		fprintf(stderr, "%s: Cannot set session. Errno %i\n", progname, errno);
		close(my_socket);
		rixd_socket=0;
		exit(EXIT_FAILURE);
	}

	openlog("rixd", LOG_PID, LOG_USER);
	syslog(LOG_NOTICE, "Started, pid = %i", daemon);

	signal(SIGQUIT, rixd_killed);
	signal(SIGHUP, rixd_killed);
	signal(SIGINT, rixd_killed);
	signal(SIGTERM, rixd_killed);

	atexit(rixd_exit);

	listen(my_socket, 8);

	for (;;)
	{
		len=sizeof(his_address);
		his_socket=accept(my_socket, (struct sockaddr*) &his_address, &len);

		rix_socket=his_socket;

		worker=fork();

		if	( worker == -1 )
		{
			syslog(LOG_ERR, "Cannot fork back-end, errno = %i", errno);

			close(his_socket);
			close(my_socket);

			rixd_socket=0;
			rix_socket=0;

			exit(EXIT_FAILURE);
		}

		if	( worker == 0 )
		{
			signal(SIGCHLD, SIG_DFL);

			process_rixd(his_socket, commands, hosts);

			close(his_socket);
			close(my_socket);

			rixd_socket=0;
			rix_socket=0;

			exit(EXIT_SUCCESS);
		}
		else
		{
			close(his_socket);

			rix_socket=0;

			signal(SIGCHLD, SIG_IGN);
		}
	}

	exit(EXIT_SUCCESS);
}

static int		bind_socket()
{
	int					my_socket;
	int					on;
	struct sockaddr_in	my_address;
	struct servent		*rixd_service;

	if	( (my_socket=socket(AF_INET, SOCK_STREAM, 0)) == -1 )
	{
		fprintf(stderr, "%s: Cannot create socket. Errno %i\n", progname, errno);
		exit(EXIT_FAILURE);
	}

	on=1;

	if	( setsockopt(my_socket,
					SOL_SOCKET,
					SO_REUSEADDR,
					(int*) &on,
					sizeof(on))
			== -1 )
	{
		fprintf(stderr, "%s: Cannot set socket option (reuseaddr). Errno %i\n", progname, errno);
		exit(EXIT_FAILURE);
	}

	rixd_service=getservbyname("rix", "tcp");
	if	( rixd_service == (struct servent*) NULL )
	{
		fprintf(stderr, "%s: Cannot find service rix. Errno %i\n", progname, errno);
		exit(EXIT_FAILURE);
	}

	my_address.sin_family = AF_INET;
	my_address.sin_addr.s_addr = htonl(INADDR_ANY);
    my_address.sin_port = rixd_service->s_port;

	if	( (bind(my_socket, (struct sockaddr*) &my_address, sizeof(my_address))) == -1 )
	{
		fprintf(stderr, "%s: Cannot bind to port. Errno %i\n", progname, errno);
		exit(EXIT_FAILURE);
	}

	rixd_socket=my_socket;

	return(my_socket);
}

static void	process_rixd(int his_socket, int commands, int hosts)
{
	char	*rbuf;
	rix_res_t	*result;
	unsigned short nr;
	int			n, m;

	rbuf=(char*) malloc(sizeof(char) * 256);

	m=sizeof(unsigned short);

	result=(rix_res_t*) NULL;

	signal(SIGALRM, rixd_timedout);

	for (;;)
	{
		alarm(RIXD_TOUT);

		if	( recv(his_socket, (void*) rbuf, 5, 0) == 5 )
		{
			if	( strcmp(rbuf, "EXIT") == 0 ) break;

			if	( strcmp(rbuf, "HLST") == 0 )
			{
				send_host_list(his_socket, hosts);
				continue;
			}

			if	( strcmp(rbuf, "ILST") == 0 )
			{
				send_instance_list(his_socket, hosts);
				continue;
			}

			if	( strcmp(rbuf, "RCMD") == 0 )
			{
				result=recv_command(his_socket, commands, hosts);
				continue;
			}

			if	( result==(rix_res_t*) NULL ) break;

			if	( strcmp(rbuf, "CHCK") == 0 && send_okay(his_socket) )
			{
				nr=htons(result->rixstat);
				n=send(his_socket, (void*) &nr, m, 0);
				continue;
			}

			if	(	strcmp(rbuf, "RHST") == 0
				&&	result->remote_host != (char*) NULL
				)
			{
				send_host(his_socket, result->remote_host);
				continue;
			}

			if	( strcmp(rbuf, "EXEC") == 0 )
			{
				execute_rix(his_socket, result);
				continue;
			}

			syslog(LOG_WARNING, "Unknown command \"%s\", exiting ...", rbuf);

			if	( rix_socket != 0 )
			{
				shutdown(rixd_socket, 2);
				close(rix_socket);
				rix_socket=0;
			}

			if	( rixd_socket != 0 )
			{
				shutdown(rixd_socket, 2);
				close(rixd_socket);
				rixd_socket=0;
			}

			break;
		}

		break;
	}

	free(rbuf);

	if	( result!=(rix_res_t*) NULL ) free_result(result);

	alarm(0);
}

static rix_res_t	*new_result()
{
	rix_res_t	*result;

	result=(rix_res_t*) malloc(sizeof(rix_res_t));

	result->rixstat=255;
	result->exitstat=255;
	result->remote_host=(char*) malloc(sizeof(char*) * 256);
	result->instance=(instance_t*) NULL;
	result->command=(char*) NULL;

	return(result);
}

static void	free_result(rix_res_t *result)
{
	if	( result->command != (char*) NULL) free(result->command);
	if	( result->remote_host != (char*) NULL) free(result->remote_host);

	free(result);
}

static rix_res_t	*recv_command(int his_socket,
					int commands,
					int hosts)
{
	char		*host, *user, *instance, *cmdline;
	cmd_t		*tmp_command, *chk_command;
	rix_res_t	*result;
	int			x;

	result=new_result();
	result->rixstat=RIX_ERROR;

	if	(	send_okay(his_socket)
		&&	(host=(char*)recv_x(his_socket, "HOST")) != (char*) NULL
		&&	(user=(char*)recv_x(his_socket, "USER")) != (char*) NULL
		&&	(instance=(char*)recv_x(his_socket, "INST")) != (char*) NULL
		&&	(cmdline=(char*)recv_x(his_socket, "CMDR")) != (char*) NULL
		)
	{
		/* phew! */

		for (;;)
		{
			tmp_command=build_command(cmdline);
			chk_command=find_command(commands, tmp_command);

			if	( chk_command == (cmd_t*) NULL )
			{
				result->command=(char*) NULL;
				result->rixstat=RIX_COMMAND;
				break;
			}

			result->command=strdup(cmdline);

			result->instance=find_instance(instance, hosts);

			if	( result->instance == (instance_t*) NULL )
			{
				result->rixstat=RIX_INSTANCE;
				break;
			}

			if	( !get_permissions(result->instance->permissions,
									chk_command, user, host) )
			{
				result->rixstat=RIX_PERMISSION;
				break;
			}

			x=local_instance(result->instance, result->remote_host);

			if	( x == -1 )
			{
				result->rixstat=RIX_ERROR;
				break;
			}

			if	( x == 0 )
			{
				result->instance=(instance_t*) NULL;
				result->rixstat=RIX_REFER;
				break;
			}

			result->rixstat=RIX_OKAY;
			break;
		}
	}

	return(result);
}

static int	send_host(int his_socket, const char *hostname)
{
	unsigned short	h;
	int				l;

	if	( send_okay(his_socket) )
	{
		h=strlen(hostname) + 1;
		l=sizeof(h);

		h=htons(h);

		if	( send(his_socket, (void*) &h, l, 0) == l )
		{
			if	( send(his_socket, (void*) hostname, h, 0) == h )
			{
				return(1);
			}
		}

		perror("send_host");
	}

	return(0);
}

static RETSIGTYPE	rixd_timedout(int signum)
{
	if	( rix_socket != 0 )
	{
		close(rix_socket);
		rix_socket=0;
	}

	if	( rixd_socket != 0 )
	{
		close(rixd_socket);
		rixd_socket=0;
	}

	exit(EXIT_FAILURE);
}

static RETSIGTYPE	rixd_killed(int signum)
{
	if	( rix_socket != 0 )
	{
		close(rix_socket);
		rix_socket=0;
	}

	if	( rixd_socket != 0 )
	{
		close(rixd_socket);
		rixd_socket=0;
	}

	exit(EXIT_FAILURE);
}

static void	rixd_exit()
{
	if	( rix_socket != 0 )
	{
		close(rix_socket);
		rix_socket=0;
	}

	if	( rixd_socket != 0 )
	{
		close(rixd_socket);
		rixd_socket=0;
	}
}

static void	execute_rix(int his_socket, rix_res_t *result)
{
	if	( result->rixstat != RIX_OKAY )
	{
		result->rixstat=RIX_ERROR;
		return;
	}

	if	( result->instance == (instance_t*) NULL
		|| result->command == (char*) NULL )
	{
		result->rixstat=RIX_ERROR;
		return;
	}

	if	( send_okay(his_socket) )
	{
		run_command(his_socket, result);

		if	( result->rixstat != RIX_OKAY )
			send_x(his_socket, "OUTP", "ERROR !");

		send_exitcode(his_socket, result->exitstat);
	}
}

static void send_exitcode(int his_socket, unsigned short exitcode)
{
	int	l, i;
	unsigned short x;

	if	( (i=send(his_socket, (void*) "STAT", 5, 0)) != 5 )
	{
		return;
	}
	
	if	( recv_okay(his_socket) )
	{
		l=sizeof(exitcode);
		x=htons(exitcode);

		if	( (i=send(his_socket, (void*) &x, l, 0)) == l )
		{
			/* was: (void) send_okay(his_socket); */
			(void) recv_okay(his_socket);
		}
	}
}

static void	run_command(int his_socket, rix_res_t *result)
{
	char		command_line[2048];
	FILE		*fp;
	char		s[2];
	int			c, x;
	char		msg[1024];
	int			env_v;
	int			i, n;
	env_t		*env;
	char		tmp[256];
	char		environment[2048];

	environment[0]='\0';

	env_v=result->instance->host->env;
	n=get_count(env_v);
	for (i=0;i<n;i++)
	{
		env=(env_t*) get_elem(env_v, i);
		sprintf(tmp, "%s %s ", env->name, env->value);
		strcat(environment, tmp);
	}

	env_v=result->instance->env;
	n=get_count(env_v);
	for (i=0;i<n;i++)
	{
		env=(env_t*) get_elem(env_v, i);
		sprintf(tmp, "%s %s ", env->name, env->value);
		strcat(environment, tmp);
	}

	sprintf(command_line,
				"%s/runrix %s INFORMIXSERVER %s RIX %s",
				LIBEXECDIR,
				environment,
				result->instance->name,
				result->command);

	msg[0]='\0';
	i=0;

	if	( (fp=popen(command_line, "r")) != (FILE*) NULL )
	{
		s[1]='\0';

		x=0;
		for (;;)
		{
			if	( (c=fgetc(fp)) == EOF )
				break;
			else
			{
				msg[i++]=c;
				msg[i]='\0';

				if	( c == '\n' )
				{
					alarm(RIXD_TOUT);
					msg[--i]='\0';
					send_x(his_socket, "OUTP", msg);
					msg[0]='\0';
					i=0;
				}
			}
		}

		if	( i != 0 )
		{
			alarm(RIXD_TOUT);
			msg[--i]='\0';
			send_x(his_socket, "OUTP", msg);
			msg[0]='\0';
			i=0;
		}

		x=pclose(fp);

		result->exitstat=(x & 0xff00) / 256;
	}
	else
	{
		result->exitstat=255;
		result->rixstat=RIX_ERROR;
	}
}

static void	send_host_list(int his_socket, int hosts)
{
	int		i, n;
	host_t	*host;

	if	( send_okay(his_socket) )
	{
		n=get_count(hosts);

		for	(i=0;i<n;i++)
		{
			host=(host_t*) get_elem(hosts, i);
			send_x(his_socket, "HOST", host->name);
		}

		send_x(his_socket, "HOST", "--END--");
	}
}

static void	send_instance_list(int his_socket, int hosts)
{
	int			i, j, m, n;
	host_t		*host, *host2;
	instance_t	*instance;
	char		*hostname;

	host2=(host_t*) NULL;

	if	( send_okay(his_socket) )
	{
		hostname=(char*)recv_x(his_socket, "HOST");

		if	( hostname != (char*) NULL )
		{
			n=get_count(hosts);

			for	(i=0;i<n;i++)
			{
				host=(host_t*) get_elem(hosts, i);

				if	( strcmp(host->name, hostname) == 0 )
				{
					host2=host;
					break;
				}

				m=get_count(host->alias);

				for	(j=0;j<m;j++)
				{
					if	( strcmp((char*) get_elem(host->alias, j), hostname) == 0 )
					{
						host2=host;
						break;
					}
				}
			}

			if	( host2 != (host_t*) NULL )
			{
				n=get_count(host2->instances);

				for	(i=0;i<n;i++)
				{
					instance=(instance_t*)get_elem(host2->instances, i);
					send_x(his_socket, "INST", instance->name);
				}
			}

			free(hostname);
		}

		send_x(his_socket, "INST", "--END--");
	}
}
