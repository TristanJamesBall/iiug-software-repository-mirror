/* $Id: commands.h,v 1.3 2002/11/24 09:58:12 rix Exp $ */

/*
	commands.h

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
 * $Log: commands.h,v $
 * Revision 1.3  2002/11/24 09:58:12  rix
 * made some functions static
 *
 * Revision 1.2  2002/11/23 00:05:59  rix
 * moved dump_* to commands.c
 *
 * Revision 1.1  2002/10/22 15:32:49  rix
 * Initial revision
 *
 */


#ifndef COMMANDS_H
	#define COMMANDS_H

	#include "rix_config.h"

	typedef struct
	{
		char	*arg;
		int		is_literal;
	} arg_t;

	typedef struct
	{
		char	*command;
		char	*program;
		int		options; /* vector of vector of arg_t */
	} cmd_t;

	typedef struct
	{
		char	*command;
		char	*host;
		char	*user;
		char	allow;	/* 'Y' or 'N' */
	} perm_t;

	typedef struct
	{
		char	*name;
		char	*value;
	} env_t;

	typedef struct host_s
	{
		char	*name;
		int		env;			/* vetcor of *env_t */
		int		alias;			/* vetcor of *char */
		int		instances;		/* vetcor of *instance_t */
	} host_t;

	typedef struct
	{
		char	*name;
		int		env;			/* vetcor of *env_t */
		host_t	*host;			/* pointer back to host */
		int		alias;			/* vector of *char */
		int		permissions;	/* vector of *perm_t */
	} instance_t;

	void	parse_config(config_t *config, int commands, int hosts);

	cmd_t	*new_command(const char *cmd);
	void	free_command(void *ptr);

	void	free_host(void *ptr);

	instance_t	*find_instance(const char *instance, int hosts);
	int		local_instance(instance_t *instance, char *remote_host);

	cmd_t	*build_command(const char *command);
	cmd_t	*find_command(int commands, cmd_t *command);

	int		get_permissions(int permissions, cmd_t *command,
								const char *user, const char *host);

#endif
