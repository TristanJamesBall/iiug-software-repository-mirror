static char ident[] = "@(#) $Id: commands.c,v 1.3 2002/11/24 10:03:18 rix Exp $";

/*
	commands.c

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
 * $Log: commands.c,v $
 * Revision 1.3  2002/11/24 10:03:18  rix
 * made some functions static
 *
 * Revision 1.2  2002/11/23 00:07:13  rix
 * moved dump_* protos from commands.h
 * fixed find_command - was only looking at 1st option
 *
 * Revision 1.1  2002/10/22 15:07:03  rix
 * Initial revision
 *
 *
 */


#include "commands.h"

#include "token.h"
#include "vector.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#endif

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#ifndef NULL
	#define NULL 0
#endif

static void	free_options(void *ptr);
static void	insert_option(cmd_t *command, int option);
static void	add_arg(int option, const char *arg, int is_literal);
static void	free_arg(void *ptr);
static int	command_section(config_t *config, int commands);
static host_t	*new_host(const char *name);
static instance_t	*new_instance(const char *name, host_t *host);
static void	free_instance(void *ptr);
static void	free_perm(void *perm);
static int	host_section(config_t *config, int commands, int hosts);
static void	host_env_section(config_t *config, host_t *host);
static void	instance_section(config_t *config, int commands, host_t *host);
static void	ix_env_section(config_t *config, instance_t *instance);
static void	permissions_section(config_t *config,
						int commands, instance_t *instance);
static void	add_permission(config_t *config,
						instance_t *instance,
						int commands,
						int allow,
						const char *command_name,
						const char *host_name,
						const char *user_name);
static env_t	*new_env(const char *name, const char *value);
static void	free_env(void *ptr);
static inline char	*esc_strdup(const char *in);

#ifdef COMMANDS_DEBUG
	static void	dump_commands(int commands);
	static void	dump_command(cmd_t *command);
	static void	dump_hosts(int hosts);
	static void	dump_host(host_t *host);
	static void	dump_instance(instance_t *instance);
#endif

cmd_t	*new_command(const char *cmd)
{
	cmd_t	*command;

	command=(cmd_t*) malloc(sizeof(cmd_t));

	command->command=strdup(cmd);
	command->program=(char*) NULL;
	command->options=new_vector(1, free_options);

	return(command);
}

void	free_command(void *ptr)
{
	cmd_t	*cmd;

	cmd=(cmd_t*) ptr;

	free(cmd->command);

	if	( cmd->program != (char*) NULL ) free(cmd->program);

	destroy_vector(cmd->options);

	free(cmd);
}

static void	free_options(void *ptr)
{
	int		opt;

	opt=(int) ptr;
	destroy_vector(opt);
}

static void	insert_option(cmd_t *command, int option)
{
	(void) insert_elem(command->options, (void*) option);
}

static void	add_arg(int option, const char *arg, int is_literal)
{
	arg_t	*tmp;

	tmp=(arg_t*) malloc(sizeof(arg_t));
	tmp->arg=strdup(arg);
	tmp->is_literal=is_literal;

	(void) insert_elem(option, (void*) tmp);
}

static void	free_arg(void *ptr)
{
	arg_t	*arg;

	arg=(arg_t*) ptr;

	free(arg->arg);
	free(arg);
}

static int	command_section(config_t *config, int commands)
{
	char	*cmd;
	char	*prog;
	char	*opt, *arg;

	cmd_t	*command;
	int		option;

	command=(cmd_t*) NULL;

	if	( !token_phrase(config->tokens, "< COMMAND", NULL, NULL) )
		return(0);

	if	(	(cmd=get_token(config->tokens)) != (char*) NULL
		&&	token_phrase(config->tokens, ">", NULL, NULL)
		)
		command=new_command(cmd);
	else
		syntax_error(config, "command-name");

	for (;;)
	{
		if	( token_phrase(config->tokens, "< / COMMAND >", NULL, NULL) )
		{
			if	( command->program == (char*) NULL )
				syntax_error(config, "Expected COMMAND <program>");

			if	( get_count(command->options) == 0 )
			{
				(void) insert_elem(command->options, (void*) new_vector(1, free_command));
			}

			(void) insert_elem(commands, (void*) command);
			break;
		}

		if	( token_phrase(config->tokens, "COMMAND", NULL, NULL) )
		{
			if ( (prog=get_token(config->tokens)) != NULL )
			{
				command->program=strdup(prog);
				continue;
			}
			else
				syntax_error(config, "program-name");
		}

		if	( token_phrase(config->tokens, "< OPTIONS >", NULL, NULL) )
		{
			option=new_vector(8, free_arg);

			while (1)
			{
				if	( token_phrase(config->tokens, "< / OPTIONS >", NULL, NULL) )
				{
					(void) insert_elem(command->options, (void*) option);
					break;
				}

				opt=get_token(config->tokens);

				if	( opt[0] == '<' )
				{
					if	(	(arg=get_token(config->tokens)) != NULL
						&&	token_phrase(config->tokens, ">", NULL, NULL)
						)
					{
						add_arg(option, arg, 0);
						continue;
					}

					syntax_error(config, "argument (placeholder)");
				}

				add_arg(option, opt, 1);
			}

			continue;	/* for */
		} /* options */

		syntax_error(config, "syntax ?");
	} /* for */

	return(1);
}

void	parse_config(config_t *config, int commands, int hosts)
{
	for (;;)
	{
		if	(	command_section(config, commands)
			||	host_section(config, commands, hosts)
			)
		{
			if	( no_more_tokens(config->tokens) ) break;
			continue;
		}

		syntax_error(config, "syntax ?");
	}
}

static host_t	*new_host(const char *name)
{
	host_t	*host;

	host=(host_t*) malloc(sizeof(host_t));

	host->name=strdup(name);
	host->alias=new_vector(1, free);
	host->env=new_vector(8, free_env);
	host->instances=new_vector(1, free_instance);

	return(host);
}

void	free_host(void *ptr)
{
	host_t	*host;

	host=(host_t*) ptr;

	free(host->name);
	destroy_vector(host->alias);
	destroy_vector(host->env);
	destroy_vector(host->instances);

	free(host);
}

static instance_t	*new_instance(const char *name, host_t *host)
{
	instance_t	*instance;

	instance=(instance_t*) malloc(sizeof(instance_t));

	instance->host=host;
	instance->name=strdup(name);
	instance->alias=new_vector(1, free);
	instance->env=new_vector(8, free_env);
	instance->permissions=new_vector(32, free_perm);

	return(instance);
}

static void	free_instance(void *ptr)
{
	instance_t	*instance;

	instance=(instance_t*) ptr;

	free(instance->name);
	destroy_vector(instance->alias);
	destroy_vector(instance->env);
	destroy_vector(instance->permissions);

	free(instance);
}

static void	free_perm(void *perm)
{
	perm_t	*permission;

	permission=(perm_t*) perm;

	if	( permission->command != (char*) NULL ) free(permission->command);
	if	( permission->host != (char*) NULL ) free(permission->host);
	if	( permission->user != (char*) NULL ) free(permission->user);

	free(permission);
}

static int	host_section(config_t *config, int commands, int hosts)
{
	host_t	*host;
	char	*name, *alias;

	host=(host_t*) NULL;

	if	( !token_phrase(config->tokens, "< HOST", NULL, NULL) )
		return(0);

	if	(	(name=get_token(config->tokens)) != NULL
		&&	token_phrase(config->tokens, ">", NULL, NULL)
		)
			host=new_host(name);
	else
		syntax_error(config, "host-name");

	for (;;)
	{
		if	( token_phrase(config->tokens, "< / HOST >", NULL, NULL) )
		{
			(void) insert_elem(hosts, (void*) host);
			break;
		}

		if	( token_phrase(config->tokens, "ALIAS", NULL, NULL) )
		{
			if ( (alias=get_token(config->tokens)) != NULL )
			{
				(void) insert_elem(host->alias, (void*) strdup(alias));
				continue;
			}
			else
				syntax_error(config, "alias-name");
		}

		host_env_section(config, host);
		instance_section(config, commands, host);
	} /* for */

	return(1);
}

static void	host_env_section(config_t *config, host_t *host)
{
	char	*name, *value;
	char	word[1024];

	if	( token_phrase(config->tokens, "< ENVIRONMENT >", NULL, NULL) )
	{
		for (;;)
		{
			if	( token_phrase(config->tokens, "< / ENVIRONMENT >", NULL, NULL) )
			{
				break;
			}

			if	(	(name=get_token(config->tokens)) != (char*) NULL
				&&	token_phrase(config->tokens, "=", NULL, NULL)
				&&	(value=get_word(config->tokens, word)) != (char*) NULL
				)
			{
				(void) insert_elem(host->env, (void*) new_env(name, value));
			}
			else
				syntax_error(config, "Expected name=value");
		}
	}
}

static void	instance_section(config_t *config, int commands, host_t *host)
{
	instance_t	*instance;
	char	*name, *alias;

	instance=(instance_t*) NULL;

	if	( token_phrase(config->tokens, "< INSTANCE", NULL, NULL) )
	{
		if	(	(name=get_token(config->tokens)) != NULL
			&&	token_phrase(config->tokens, ">", NULL, NULL)
			)
			instance=new_instance(name, host);
		else
			syntax_error(config, "instance-name");

		for (;;)
		{
			if	( token_phrase(config->tokens, "< / INSTANCE >", NULL, NULL) )
			{
				(void) insert_elem(host->instances, (void*) instance);
				break;
			}

			if	( token_phrase(config->tokens, "ALIAS", NULL, NULL) )
			{
				if ( (alias=get_token(config->tokens)) != NULL )
				{
					(void) insert_elem(instance->alias, (void*) strdup(alias));
					continue;
				}
				else
					syntax_error(config, "dbserver-alias");
			}

			ix_env_section(config, instance);
			permissions_section(config, commands, instance);
		}
	}
}

static void	ix_env_section(config_t *config, instance_t *instance)
{
	char	*name, *value;
	char	word[1024];

	if	( token_phrase(config->tokens, "< ENVIRONMENT >", NULL, NULL) )
	{
		for (;;)
		{
			if	( token_phrase(config->tokens, "< / ENVIRONMENT >", NULL, NULL) )
			{
				break;
			}

			if	(	(name=get_token(config->tokens)) != (char*) NULL
				&&	token_phrase(config->tokens, "=", NULL, NULL)
				&&	(value=get_word(config->tokens, word)) != (char*) NULL
				)
			{
				(void) insert_elem(instance->env, (void*) new_env(name, value));
			}
			else
				syntax_error(config, "Expected name=value");
		}
	}
}

static void	permissions_section(config_t *config,
								int commands,
								instance_t *instance)
{
	char	*command_name, *host_name, *user_name;
	int		a;

	if	( token_phrase(config->tokens, "< PERMISSIONS >", NULL, NULL) )
	{
		for (;;)
		{
			if	( token_phrase(config->tokens, "< / PERMISSIONS >", NULL, NULL) )
			{
				break;
			}

			a=-1;

			if	( token_phrase(config->tokens, "ALLOW", NULL, NULL) )
				a=1;
			else
				if	( token_phrase(config->tokens, "DENY", NULL, NULL) )
					a=0;

			if	( a == -1 )
				syntax_error(config, "Expected <ALLOW|DENY>");

			if	(	(command_name=get_token(config->tokens)) != NULL
				&&	(host_name=get_token(config->tokens)) != NULL
				&&	(user_name=get_token(config->tokens)) != NULL
				)
			{
				add_permission(config, instance, commands,
								a, command_name, host_name, user_name);
				continue;
			}

		}
	}
}

static void	add_permission(config_t *config,
						instance_t *instance,
						int commands,
						int allow,
						const char *command_name,
						const char *host_name,
						const char *user_name)
{
	perm_t	*perm;
	cmd_t	*cmd;
	int		i, n;
	int		f;

	perm=(perm_t*) malloc(sizeof(perm_t));

	if	( allow )
		perm->allow='Y';
	else
		perm->allow='N';

	if	( command_name[0] == '*' )
	{
		perm->command=(char*) NULL;
	}
	else
	{
		f=0;

		n=get_count(commands);
		for (i=0;i<n;i++)
		{
			cmd=(cmd_t*) get_elem(commands, i);

			if	( strcasecmp(command_name, cmd->command) == 0 )
			{
				f=1;
				perm->command=strdup(cmd->command);
				break;
			}
		}

		if	( !f )
		{
			fprintf(stderr, "Unknow command \"%s\"\n", command_name);
			syntax_error(config, "command ?");
		}
	}

	if	( user_name[0] == '*' )
		perm->user=(char*) NULL;
	else
		perm->user=strdup(user_name);

	if	( host_name[0] == '*' )
		perm->host=(char*) NULL;
	else
		perm->host=strdup(host_name);

	(void) insert_elem(instance->permissions, (void*) perm);
}

instance_t	*find_instance(const char *instance, int hosts)
{
	int		i, j, k;
	int		m, n, o;
	int		f;
	host_t		*tmp_host;
	instance_t	*tmp_instance;

	f=0;

	tmp_instance=(instance_t*) NULL;

	n=get_count(hosts);

	for	(i=0;i<n;i++)
	{
		tmp_host=(host_t*) get_elem(hosts, i);

		m=get_count(tmp_host->instances);

		for	(j=0;j<m;j++)
		{
			tmp_instance=(instance_t*) get_elem(tmp_host->instances, j);

			if	( strcasecmp(tmp_instance->name, instance) == 0 )
			{
				f=1;
				break;
			}

			if	( f ) break;

			o=get_count(tmp_instance->alias);

			for	(k=0;k<o;k++)
			{
				if	( strcasecmp((char*) get_elem(tmp_instance->alias, k),
																instance) == 0 )
				{
					f=1;
					break;
				}
			}

			if	( f ) break;
		}

		if	( f ) break;
	}

	if	( !f )
		tmp_instance=(instance_t*) NULL;

	return(tmp_instance);
}

cmd_t	*build_command(const char *command)
{
	cmd_t		*tmp_cmd;
	int			tmp_option;
	char		*tmp_arg;
	char		*cmd_name;
	int			tokens_id;

	tokens_id=new_tokens();
	add_line(tokens_id, command, NULL, NULL);

	cmd_name=get_token(tokens_id);

	tmp_cmd=new_command("<unknown>");
	tmp_cmd->program=strdup(cmd_name);

	tmp_option=new_vector(8, free_arg);

	for	(;;)
	{
		if	( (tmp_arg=get_token(tokens_id)) == (char*) NULL )
			break;

		add_arg(tmp_option, tmp_arg, 1);
	}

	insert_option(tmp_cmd, tmp_option);

	destroy_tokens(tokens_id);

	return(tmp_cmd);
}

cmd_t	*find_command(int commands, cmd_t *command)
{
	int		i, j, k;
	int		n;
	cmd_t	*tmp_cmd;
	int		args, tmp_args;
	int		num_tmp_opts;
	int		num_args, num_tmp_args;
	arg_t	*arg, *tmp_arg;
	int		found;

	found=0;

	tmp_cmd=(cmd_t*) NULL;

	args=(int) get_elem(command->options, 0);
	num_args=get_count(args);

	n=get_count(commands);

	for	(i=0;i<n;i++)
	{
		tmp_cmd=(cmd_t*) get_elem(commands, i);
	
		if	( strcmp(tmp_cmd->program, command->program) != 0 ) continue;

		num_tmp_opts=get_count(tmp_cmd->options);

		for	(j=0;j<num_tmp_opts;j++)
		{
			tmp_args=(int) get_elem(tmp_cmd->options, j);

			num_tmp_args=get_count(tmp_args);

			if	( num_args == 0 && num_tmp_args == 0 )
			{
				found=1;
				break;
			}

			if	( num_args != num_tmp_args ) continue;

			for	(k=0;k<num_tmp_args;k++)
			{
				arg=(arg_t*) get_elem(args,k);
				tmp_arg=(arg_t*) get_elem(tmp_args,k);

				if	( tmp_arg->is_literal )
				{
					if	( strcmp(arg->arg, tmp_arg->arg) == 0 )
						found=1;
					else
					{
						found=0;
						break;
					}
				}
				else
					found=1;
			}

			if	( found ) break;
		}

		if	( found ) break;
	}

	if	( !found ) tmp_cmd=(cmd_t*) NULL;

	return(tmp_cmd);
}

int		get_permissions(int permissions, cmd_t *command, const char *user, const char *host)
{
	int		i, n;
	perm_t	*tmp_perm;
	int		p;

	p=0;

	n=get_count(permissions);

	for	(i=0;i<n;i++)
	{
		tmp_perm=(perm_t*) get_elem(permissions, i);

		p=0;

		if	(	(	tmp_perm->command == (char*) NULL
				||	strcmp(tmp_perm->command, command->command) == 0
				)
			&&	(	tmp_perm->host == (char*) NULL
				||	strcmp(tmp_perm->host, host) == 0
				)
			&&	(	tmp_perm->user == (char*) NULL
				||	strcmp(tmp_perm->user, user) == 0
				)
			)
			p=1;
		else
			continue;

		if	( p )
		{
			if	( tmp_perm->allow != 'Y' ) p=0;

			break;
		}
	}

	return(p);
}	

int		local_instance(instance_t *instance, char *remote_host)
{
	char	this_host[256];
	host_t	*host;
	int		i, n;

	if	( gethostname(this_host, 256) == -1 )
	{
		perror("local_instance");
		return(-1);
	}

	host=(host_t*) instance->host;
	strcpy(remote_host, host->name);

	if	( strcmp(host->name, this_host) == 0 )
	{
		return(1);
	}

	n=get_count(host->alias);

	for	(i=0;i<n;i++)
	{
		if	( strcmp((char*) get_elem(host->alias, i), this_host) == 0 )
		{
			return(1);
		}
	}

	return(0);
}

static env_t	*new_env(const char *name, const char *value)
{
	env_t	*env;

	env=(env_t*) malloc(sizeof(env_t));

	env->name=strdup(name);
	env->value=esc_strdup(value);

	return(env);
}

static void	free_env(void *ptr)
{
	env_t	*env;

	env=(env_t*) ptr;

	free(env->value);
	free(env->name);
	free(env);
}

static inline char	*esc_strdup(const char *in)
{
	char	*out;
	int		i, j, l;
	char	c;

	l=strlen(in);

	out=(char*) malloc(sizeof(char) * (l + 8));

	j=0;

	for (i=0;i<l;i++)
	{
		c=in[i];

		if	( c == '$' || c == '*' )
				out[j++]='\\';

		out[j++]=c;
	}

	out[j]='\0';

	return(out);
}


#ifdef COMMANDS_DEBUG
static void	dump_commands(int commands)
{
	int	i, n;
	cmd_t	*command;

	n=get_count(commands);

	for	(i=0; i<n;i++)
	{
		command=(cmd_t*) get_elem(commands, i);
		dump_command(command);
	}
}

static void	dump_command(cmd_t *command)
{
	int		options, arguments;
	arg_t	*arg;
	int		i, j, n, m;

	fprintf(stdout, "Command: %s\n", command->command);

	if	( command->program == (char*) NULL )
		fprintf(stdout, "\tProgram: <unknown>\n");
	else
		fprintf(stdout, "\tProgram: %s\n", command->program);

	options=command->options;
	n=get_count(options);

	if	( n == 0 )
		fprintf(stdout, "\t\t(no options)\n");
	else
	{
		fprintf(stdout, "\t\t(%i options)\n", n);

		for	(i=0;i<n;i++)
		{
			fprintf(stdout, "\t\t\t%i\t", i);

			arguments=(int) get_elem(options, i);
			m=get_count(arguments);

			if	( m == 0 )
				fprintf(stdout, "<no arguments>\n");
			else
			{
				for	(j=0;j<m;j++)
				{
					arg=(arg_t*) get_elem(arguments, j);

					if	(arg->is_literal)
						fprintf(stdout, " %s", arg->arg);
					else
						fprintf(stdout, " (%s)", arg->arg);
				}

				fprintf(stdout, "\n");
			}
		}
	}
}

static void	dump_hosts(int hosts)
{
	int	i, n;

	n=get_count(hosts);

	fprintf(stdout, "There are %i hosts defined\n\n", n);

	for	(i=0;i<n;i++)
	{
		dump_host((host_t*) get_elem(hosts, i));
	}
}

static void	dump_host(host_t *host)
{
	int	i, n;
	env_t	*env;

	fprintf(stdout, "\tHOST: %s\n", host->name);

	n=get_count(host->alias);

	for	(i=0;i<n;i++)
	{
		fprintf(stdout, "\t\tALIAS: %s\n", (char*) get_elem(host->alias, i));
	}

	fprintf(stdout, "\t\tEnvironment\n");

	n=get_count(host->env);

	for	(i=0;i<n;i++)
	{
		env=(env_t*) get_elem(host->env, i);
		fprintf(stdout, "\t\t\t%s = %s\n", env->name, env->value);
	}

	n=get_count(host->instances);
	fprintf(stdout, "\tThere are %i instances defined for %s\n", n, host->name);

	for	(i=0;i<n;i++)
	{
		dump_instance( (instance_t*) get_elem(host->instances, i) );
	}
}

static void	dump_instance(instance_t *instance)
{
	int	i, n;
	perm_t	*perm;
	env_t	*env;

	fprintf(stdout, "\t\tINSTANCE: %s\n", instance->name);

	n=get_count(instance->alias);

	for	(i=0;i<n;i++)
	{
		fprintf(stdout, "\t\t\tALIAS: %s\n",
			(char*) get_elem(instance->alias, i));
	}

	fprintf(stdout, "\t\t\tEnvironment\n");

	n=get_count(instance->env);

	for	(i=0;i<n;i++)
	{
		env=(env_t*) get_elem(instance->env, i);

		fprintf(stdout, "\t\t\t\t%s = %s\n", env->name, env->value);
	}

	fprintf(stdout, "\n\t\tPermissions:\n");

	n=get_count(instance->permissions);

	for	(i=0;i<n;i++)
	{
		perm=(perm_t*) get_elem(instance->permissions, i);

		if	( perm->allow == 'Y' )
			fprintf(stdout, "\t\t\tALLOW\t");
		else
			fprintf(stdout, "\t\t\tDENY\t");

		if	( perm->command == (char*) NULL )
			fprintf(stdout, "<Any Command>\t");
		else
			fprintf(stdout, "%s\t", perm->command);

		if	( perm->host == (char*) NULL )
			fprintf(stdout, "<Any Host>\t");
		else
			fprintf(stdout, "%s\t", perm->host);

		if	( perm->user == (char*) NULL )
			fprintf(stdout, "<Any User>\n");
		else
			fprintf(stdout, "%s\n", perm->user);
	}
}
#endif /* COMMANDS_DEBUG */

