static char ident[] = "@(#) $Id: rix.c,v 1.3 2002/12/03 17:06:37 rix Exp $";

/*
	rix.c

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
 * $Log: rix.c,v $
 * Revision 1.3  2002/12/03 17:06:37  rix
 * compiler warnings
 *
 * Revision 1.2  2002/12/03 16:41:22  rix
 * rewrite get_hostent
 *
 * Revision 1.1  2002/10/22 15:11:22  rix
 * Initial revision
 *
 */

#include "rix.h"

#include "rixnet.h"
#include "vector.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#endif

#include <stdlib.h>
#include <netdb.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <pwd.h>
#include <string.h>
#include <errno.h>
#include <netinet/in.h>
#include <arpa/inet.h>

#ifndef NULL
	#define NULL 0
#endif

typedef struct rix_cmds_s
{
	int				cmd_id;
	char			*instance;
	char			*command;
	int				checked;
	int				result;
	int				executed;
	int				output;	/* vector of char*s */
	unsigned short	exitcode;
} rix_command_t;

typedef struct rix_conn_s
{
	int			rix_id;
	char		*hostname;
	char		*username;
	int			commands;		/* vector of rix_command_t*s */
} rix_connection_t;

static int		connections=-1;

static rix_connection_t *new_connection(int rix_id);
static void free_connection(void *connection);
static rix_connection_t	*get_connection(int rix_id);
static int	get_connection_pos(int rix_id);
static void free_rix_connection(int rix_id);
static char	*get_username(void);
static char *get_hostname(void);
static void free_command(void *cmd);
static rix_command_t	*get_command(int rix_id, int cmd_id);
static int	get_command_pos(rix_connection_t *connection, int cmd_id);
static int	send_command(int rix_id,
						const char *host,
						const char *user,
						const char *instance,
						const char *command);
static int	exec_rix(int rix_id, int cmd_id);
static char	*recv_output(int rix_id);
static unsigned short recv_exitcode(int rix_id);
static int		call_rix(const char* rixhost);
static void	send_exit(int rix_id);
static struct hostent	*copy_hostent(struct hostent *host);
static void	free_hostent(struct hostent *host);
static struct hostent *get_hostent(const char *hostname);
static unsigned short	recv_result(int my_socket);
static int get_hosts(int rix_id);
static int get_instances(int rix_id, const char *hostname);
static char	*recv_remote_host(int rix_id);

char	*rix_get_rixhost()
{
	char	*rixhost;

	rixhost=ident;	/* stop compiler warning */

	if	( (rixhost=getenv("RIXHOST")) == (char*) NULL )
		return(strdup("localhost"));
	else
		return(strdup(rixhost));
}

int		rix_connect(const char *hostname)
{
	int		rix_id;
	int		pos;

	rix_id=call_rix(hostname);

	if	( rix_id > 0 )
	{
		if	( connections == -1 )
		{
			connections=new_vector(1, free_connection);
		}

		pos=insert_elem(connections, (void*) new_connection(rix_id));
	}

	return(rix_id);
}

void	rix_disconnect(int rix_id)
{
	send_exit(rix_id);

	free_rix_connection(rix_id);

	close(rix_id);
}

int		rix_set_user(int rix_id,
					const char *username,
					const char *passwd)
{
	/* not implemented */
	errno=ENOSYS;
	return(-1);
}

int				rix_new_command(int rix_id,
								const char *instance,
								const char *command)
{
	int					cmd_id;

	rix_connection_t	*connection;
	rix_command_t		*cmd;

	connection=get_connection(rix_id);

	if	( connection->commands == -1 )
	{
		connection->commands=new_vector(1, free_command);
	}

	cmd=(rix_command_t*) malloc(sizeof(rix_command_t));

	if	( cmd == (rix_command_t*) NULL )
	{
		return(RIX_ERROR);
	}

	cmd_id=insert_elem(connection->commands, cmd);

	cmd->cmd_id = cmd_id;
	cmd->instance=strdup(instance);
	cmd->command=strdup(command);
	cmd->checked=0;
	cmd->result=255;
	cmd->executed=0;
	cmd->output=-1;
	cmd->exitcode=256;

	return(cmd_id);
}

void	rix_free_command(int rix_id, int cmd_id)
{
	rix_connection_t	*connection;
	int					pos;

	if	( (connection=get_connection(rix_id)) == (rix_connection_t*) NULL )
		return;

	if	( (pos=get_command_pos(connection, cmd_id)) == -1 )
		return;

	delete_elem(connection->commands, pos);
}

int		rix_check_command(int rix_id, int cmd_id)
{
	rix_connection_t	*connection;
	int					pos;
	rix_command_t		*command;

	if	( (connection=get_connection(rix_id)) == (rix_connection_t*) NULL )
		return(RIX_NO_CONNECTION);

	if	( (pos=get_command_pos(connection, cmd_id)) == -1 )
		return(RIX_NO_COMMAND);

	command=(rix_command_t*) get_elem(connection->commands, pos);

	if	( (send_command(rix_id,
					connection->hostname,
					connection->username,
					command->instance,
					command->command)) != 0 )
	{
		return(RIX_ERROR);	/* RIX_CANNOT_SEND */
	}

	command->checked=1;
	command->result=recv_result(rix_id);

	return(command->result);
}
	
int		rix_execute_command(int rix_id, int cmd_id)
{
	return(exec_rix(rix_id, cmd_id));
}

int		rix_get_output(int rix_id, int cmd_id)
{
	rix_command_t	*command;

	command=get_command(rix_id, cmd_id);

	if	( command == (rix_command_t*) NULL )
		return(RIX_NO_COMMAND);

	if	( command->executed == 1 )
		return(command->output);

	return(RIX_NOT_EXECUTED);
}

unsigned short	rix_get_exitcode(int rix_id, int cmd_id)
{
	rix_command_t	*command;

	command=get_command(rix_id, cmd_id);

	if	( command == (rix_command_t*) NULL )
		return(256);

	return(command->exitcode);	/* 256 if not executed */
}

int	rix_get_hosts(int rix_id)
{
	return(get_hosts(rix_id));
}

int	rix_get_instances(int rix_id, const char *host)
{
	return(get_instances(rix_id, host));
}

char	*rix_get_host(rix_id, cmd_id)
{
	if	( rix_check_command(rix_id, cmd_id) == RIX_REFER )
		return(recv_remote_host(rix_id));
	else
		return((char*) NULL);
}

/* private ... */

static rix_connection_t *new_connection(int rix_id)
{
	rix_connection_t	*connection;

	connection=(rix_connection_t*) malloc(sizeof(rix_connection_t));

	if	( connection == (rix_connection_t*) NULL )
	{
		return((rix_connection_t*) NULL);
	}

	connection->rix_id = rix_id;

	connection->hostname=get_hostname();
	connection->username=get_username();
	connection->commands=-1;

	return(connection);
}

static void free_connection(void *connection)
{
	rix_connection_t	*conn;

	conn=(rix_connection_t*) connection;

	if	( conn->hostname != (char*) NULL)
		free(conn->hostname);

	if	( conn->username != (char*) NULL )
		free(conn->username);

	if	( conn->commands != -1 )
		destroy_vector(conn->commands);

	free(conn);
}

static rix_connection_t	*get_connection(int rix_id)
{
	int					i, n;
	rix_connection_t	*rix_connection;

	if	( connections == -1 )
		return((rix_connection_t*) NULL);

	rix_connection=(rix_connection_t*) NULL;

	n=get_size(connections);

	for	(i=0;i<n;i++)
	{
		rix_connection=(rix_connection_t*) get_elem(connections, i);

		if	( rix_connection->rix_id == rix_id )
			break;

		rix_connection=(rix_connection_t*) NULL;
	}

	return(rix_connection);
}

static int	get_connection_pos(int rix_id)
{
	int					i, n, pos;
	rix_connection_t	*rix_connection;

	if	( connections == -1 )
		return(-1);

	pos=-1;

	n=get_size(connections);

	for	(i=0;i<n;i++)
	{
		rix_connection=(rix_connection_t*) get_elem(connections, i);

		if	( rix_connection->rix_id == rix_id )
		{
			pos=i;
			break;
		}
	}

	return(pos);
}

static void free_rix_connection(int rix_id)
{
	int					pos;

	if	( (pos=get_connection_pos(rix_id)) == -1 )
		return;

	delete_elem(connections, pos);
}

static char	*get_username(void)
{
	struct passwd	*pwd;
	char			*username;

	if	( (pwd=getpwuid(getuid())) == (struct passwd*) NULL )
	{
		return((char*) NULL);
	}

	username=(char*) pwd->pw_name;

	return(strdup(username));
}

static char *get_hostname(void)
{
	char	*hostname;

	hostname=(char*) malloc(sizeof(char) * 256);

	if	( hostname == (char*) NULL )
		return((char*) NULL);

	if	( gethostname(hostname, (size_t) 256) == -1 )
	{
		return((char*) NULL);
	}

	return(hostname);
}

static void free_command(void *cmd)
{
	rix_command_t	*command;

	command=(rix_command_t*) cmd;

	free(command->instance);
	free(command->command);

	if	( command->output != -1 )
		destroy_vector(command->output);
}

static rix_command_t	*get_command(int rix_id, int cmd_id)
{
	rix_connection_t	*connection;
	int					pos;

	if	( (connection=get_connection(rix_id)) == (rix_connection_t*) NULL )
		return((rix_command_t*) NULL);

	if	( (pos=get_command_pos(connection, cmd_id)) == -1 )
		return((rix_command_t*) NULL);

	return((rix_command_t*) get_elem(connection->commands, pos));
}

static int	get_command_pos(rix_connection_t *connection, int cmd_id)
{
	int				i, n, pos;
	rix_command_t	*command;

	pos=-1;

	if	( connection->commands == -1 )
		return(-1);

	n=get_count(connection->commands);

	for	(i=0; i<n;i++)
	{
		command=(rix_command_t*) get_elem(connection->commands, i);

		if	( command->cmd_id == cmd_id )
		{
			pos=i;
			break;
		}
	}

	return(pos);
}

static int	send_command(int rix_id,
						const char *host,
						const char *user,
						const char *instance,
						const char *command)
{
	if	( send(rix_id, (void*) "RCMD", 5, 0) != 5 )
	{
		return(1);
	}

	if	( recv_okay(rix_id) )
	{
		if	(	send_x(rix_id, "HOST", host)
			&&	send_x(rix_id, "USER", user)
			&&	send_x(rix_id, "INST", instance)
			&&	send_x(rix_id, "CMDR", command)
			)
		{
			return(0);
		}
	}

	return(-1);
}

static int		exec_rix(int rix_id, int cmd_id)
{
	rix_connection_t	*connection;
	int					pos;
	rix_command_t		*command;
	int					result;
	char				*what;

	if	( (connection=get_connection(rix_id)) == (rix_connection_t*) NULL )
		return(RIX_NO_CONNECTION);

	if	( (pos=get_command_pos(connection, cmd_id)) == -1 )
		return(RIX_NO_COMMAND);

	if	( (result=rix_check_command(rix_id, cmd_id)) != RIX_OKAY )
		return(result);

	command=(rix_command_t*) get_elem(connection->commands, pos);

	if	( send(rix_id, (void*) "EXEC", 5, 0) == 5 )
	{
		if	( recv_okay(rix_id) )
		{
			command->output=new_vector(16, free);

			for	(;;)
			{
				what=recv_what(rix_id);

				if	( what == (char*) NULL ) break;

				if	( strcmp(what, "OUTP") == 0 )
					insert_elem(command->output, (void*) recv_output(rix_id));

				if	( strcmp(what, "STAT") == 0 )
				{
					command->exitcode=recv_exitcode(rix_id);
					break;
				}

				free(what);
			}
		}
	}

	command->executed=1;

	return(RIX_OKAY);
}

static char	*recv_output(int rix_id)
{
	unsigned short l, n;
	int				m;
	char		*output;

	m=sizeof(unsigned short);

	if	( send_okay(rix_id) )
	{
		if	(	recv(rix_id, (void*) &n, m, 0) == m
				&&	send_okay(rix_id)
			)
		{
			l=ntohs(n);
			output=(char*) malloc(sizeof(char) * l);

			if	(	recv(rix_id, (void*) output, l, 0) == l )
			{
				output[--l]='\0';

				if	( !send_okay(rix_id) )
				{
					free(output);
					output=(char*) NULL;
				}

				return(output);
			}
			else
			{
				free(output);
				output=(char*) NULL;
			}
		}
	}

	return((char*) NULL);
}

static unsigned short recv_exitcode(int rix_id)
{
	unsigned short exitcode, x;
	int				m;

	m=sizeof(unsigned short);
	exitcode=1;

	if	( send_okay(rix_id) )
	{
		if	(	recv(rix_id, (void*) &x, m, 0) == m
				&&	send_okay(rix_id)
			)
		{

			exitcode=ntohs(x);
		}
	}

	return(exitcode);
}

static int		call_rix(const char* rixhost)
{
	struct hostent *host;
	int				rix_id;
	struct sockaddr_in	his_addr;
	struct in_addr		in;
	struct servent		*rixd_service;

	host=get_hostent(rixhost);

	if	( host == (struct hostent*) NULL )
	{
		return(RIX_UNKNOWN_HOST);
	}

	memcpy(&in.s_addr, host->h_addr, host->h_length);

	free_hostent(host);

	rixd_service=getservbyname("rix", "tcp");

	if	( rixd_service == (struct servent*) NULL )
	{
		return(RIX_NO_SERVICE);
	}

	his_addr.sin_family = AF_INET;
	his_addr.sin_addr.s_addr = in.s_addr;
	his_addr.sin_port = rixd_service->s_port;

	if	( (rix_id=socket(AF_INET, SOCK_STREAM, 0)) == -1 )
	{
		return(RIX_SOCKET);
	}

	if	( connect(rix_id,
					(struct sockaddr*) &his_addr,
					sizeof(his_addr) ) < 0 )
	{
		close(rix_id);

		return(RIX_CONNECT);
	}

	return(rix_id);
}

static void	send_exit(int rix_id)
{
	(void) send(rix_id, (void*) "EXIT", 5, 0);
}

static struct hostent	*copy_hostent(struct hostent *host)
{
	int				i, n;
	struct hostent	*new_host;

	new_host=(struct hostent*) malloc(sizeof(struct hostent));

	new_host->h_name=strdup(host->h_name);

	for (i=0;;i++)
	{
		if	( host->h_aliases[i] == NULL )
		{
			n=++i;
			break;
		}
	}

	new_host->h_aliases=(char**) malloc(sizeof(char*) * n);

	for (i=0;;i++)
	{
		if	( host->h_aliases[i] == NULL )
		{
			new_host->h_aliases[i] = (char*) NULL;
			break;
		}

		new_host->h_aliases[i]=strdup(host->h_aliases[i]);
	}

	for (i=0;;i++)
	{
		if	( host->h_addr_list[i] == NULL )
		{
			n=++i;
			break;
		}
	}

	new_host->h_addr_list=(char**) malloc(sizeof(char*) * n);

	for (i=0;;i++)
	{
		if	( host->h_addr_list[i] == NULL )
		{
			new_host->h_addr_list[i] = (char*) NULL;
			break;
		}
		
		new_host->h_addr_list[i]=(char*) malloc(sizeof(char) * host->h_length);
		memcpy(new_host->h_addr_list[i], host->h_addr_list[i], host->h_length);
	}

	new_host->h_length = host->h_length;
	new_host->h_addrtype = host->h_addrtype;

	return(new_host);
}

static void	free_hostent(struct hostent *host)
{
	int				i;

	free(host->h_name);

	for (i=0;;i++)
	{
		if	( host->h_aliases[i] == (char*) NULL )
		{
			break;
		}

		free(host->h_aliases[i]);
	}

	free(host->h_aliases);

	for (i=0;;i++)
	{
		if	( host->h_addr_list[i] == (char*) NULL )
		{
			break;
		}

		free(host->h_addr_list[i]);
	}

	free(host->h_addr_list);

	free(host);
}

static struct hostent *get_hostent(const char *hostname)
{
	struct hostent	*host;

	host=gethostbyname(hostname);

	if	( host == (struct hostent*) NULL )
		return((struct hostent*) NULL);

	return(copy_hostent(host));
}

static unsigned short	recv_result(int rix_id)
{
	int			n, m;
	unsigned short	r;

	m=sizeof(unsigned short);

	if	( send(rix_id, (void*) "CHCK", 5, 0) == 5 )
	{
		if	( recv_okay(rix_id) )
		{
			n=recv(rix_id, (void*) &r, m, 0);

			if	( n == m )
				return(ntohs(r));
		}
	}

	return(RIX_ERROR);
}

static int	get_hosts(int rix_id)
{
	int			hosts;
	char		*hostname;

	if	( send(rix_id, (void*) "HLST", 5, 0) != 5 )
	{
		return(-1);
	}

	hosts=new_vector(1, free);

	if	( recv_okay(rix_id) )
	{
		for	(;;)
		{
			hostname=(char*) recv_x(rix_id, "HOST");

			if	( strcmp(hostname, "--END--") == 0 )
				break;

			insert_elem(hosts, hostname);
		}
	}

	return(hosts);
}

static int	get_instances(int rix_id, const char *hostname)
{
	int		instances;
	char	*dbserver;

	if	( send(rix_id, (void*) "ILST", 5, 0) != 5 )
	{
		return(-1);
	}

	instances=new_vector(1, free);

	if	( recv_okay(rix_id) )
	{
		if	( send_x(rix_id, "HOST", hostname) )
		{
			for	(;;)
			{
				dbserver=(char*) recv_x(rix_id, "INST");
	
				if	( strcmp(dbserver, "--END--") == 0 )
					break;

				insert_elem(instances, dbserver);
			}
		}
	}

	return(instances);
}

static char	*recv_remote_host(int rix_id)
{
	unsigned short	h;
	char			*host;
	size_t			m;

	m=sizeof(h);

	host=(char*) NULL;

	if	( send(rix_id, (void*) "RHST", 5, 0) == 5 )
	{
		if	( recv_okay(rix_id) )
		{
			if	( recv(rix_id, (void*) &h, m, 0) == m )
			{
				h=ntohs(h);

				host=(char*) malloc(sizeof(char) * h);

				if	( recv(rix_id, (void*) host, h, 0) == h )
				{
					host[--h]='\0';
					return(host);
				}

				free(host);
				host=(char*) NULL;
			}
		}
	}

	return((char*) NULL);
}
