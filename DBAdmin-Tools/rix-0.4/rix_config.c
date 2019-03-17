static char ident[] = "@(#) $Id: rix_config.c,v 1.1 2002/10/22 15:08:25 rix Exp $";

/*
	rix_config.c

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
 * $Log: rix_config.c,v $
 * Revision 1.1  2002/10/22 15:08:25  rix
 * Initial revision
 *
 */


#include "rix_config.h"

#include "token.h"
#include "vector.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#else
	#define SYSCONFDIR "/usr/local/etc"
#endif

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <errno.h>

#ifndef NULL
	#define NULL 0
#endif

extern char	*progname;

	typedef struct cfg_info_s
	{
		int		fileno;
		int		fileline;
		int		tokenline;
		char	*txt;
	} cfg_info_t;

	typedef struct cfg_param_s
	{
		int		vector_id;
		int		fileno;
		int		fileline;
		char	*txt;
	} cfg_param_t;


	static config_t		*malloc_config(void);

	static cfg_info_t	*new_cfg_info(int fileno,
										int fileline,
										int tokenline,
										const char *txt);

	static void			free_cfg_info(void *ptr);

	static cfg_param_t	*new_cfg_param(void);

	static void			free_cfg_param(void *ptr);

	static int			read_config(const char *filename,
										config_t *config,
										cfg_param_t *cfg_param);

	static void			tidy_arg(char *txt);

	static int			trim(char *line);

	static int			strip_comments(char *line);

config_t	*new_config(const char *filename)
{
	cfg_param_t	*cfg_param;
	config_t	*config;

	init_tokens();

	config = malloc_config();

	cfg_param = new_cfg_param();

	cfg_param->vector_id = new_vector(32, free_cfg_info);
	config->info = cfg_param->vector_id;

	if	( read_config(filename, config, cfg_param) != 0 )
	{
		free_config(config);
		config=(config_t*) NULL;
	}

	free_cfg_param(cfg_param);

	return(config);
}

void	free_config(void *ptr)
{
	config_t	*config;

	config=(config_t*) ptr;

	destroy_vector(config->filenames);

	if	( config->info != -1 )
		destroy_vector(config->info);

	destroy_tokens(config->tokens);
	free(config);
}

void	syntax_error(config_t *config, const char *msg)
{
	int		i, n;
	int		l, t;
	cfg_info_t	*info;

	l=get_curr_line(config->tokens);
	t=get_curr_token(config->tokens);

	fprintf(stdout, "%s: %s\n", progname, msg);

	n=get_count(config->info);

	for (i=0;i<n;i++)
	{
		info=(cfg_info_t*) get_elem(config->info, i);

		if	( info->tokenline == l )
		{
			fprintf(stdout,
						"Syntax Error in %s at line %i\n\"%s\"\n",
							(char*) get_elem(config->filenames, info->fileno),
							info->fileline,
							info->txt);

			break;
		}
	}

	exit(1);
}

void save_file_info(int line, int token, int ws, const char *txt, const void *param)
{
	cfg_param_t	*cfg_param;
	cfg_info_t	*cfg_info;

	if	( token == 0 )
	{
		cfg_param=(cfg_param_t*) param;

		cfg_info=new_cfg_info(cfg_param->fileno,
								cfg_param->fileline,
								line,
								cfg_param->txt);

		(void) insert_elem(cfg_param->vector_id, (void*) cfg_info);
	}
}

static config_t	*malloc_config()
{
	config_t	*config;

	config=(config_t*) malloc(sizeof(config_t));

	config->filenames=new_vector(8, free);
	config->tokens=new_tokens();
	config->info=-1;

	add_token(config->tokens, "<");
	add_token(config->tokens, ">");
	add_token(config->tokens, "/");
	add_token(config->tokens, "=");

	return(config);
}

static cfg_info_t	*new_cfg_info(int fileno, int fileline, int tokenline, const char *txt)
{
	cfg_info_t	*tmp;

	tmp=(cfg_info_t*) malloc(sizeof(cfg_info_t));

	tmp->fileno=fileno;
	tmp->fileline=fileline;
	tmp->tokenline=tokenline;
	tmp->txt=strdup(txt);

	return(tmp);
}

static void	free_cfg_info(void *ptr)
{
	cfg_info_t	*info;

	info=(cfg_info_t*) ptr;

	free(info->txt);
	free(info);
}

static cfg_param_t	*new_cfg_param()
{
	cfg_param_t	*cfg_param;

	cfg_param = (cfg_param_t*) malloc(sizeof(cfg_param_t));

	cfg_param->vector_id=-1;
	cfg_param->fileno=-1;
	cfg_param->fileline=-1;
	cfg_param->txt=(char*) NULL;

	return(cfg_param);
}

static void free_cfg_param(void *ptr)
{
	cfg_param_t	*cfg_param;

	cfg_param=(cfg_param_t*) ptr;

	free(cfg_param);
}

static int	read_config(const char *filename, config_t *config, cfg_param_t *cfg_param)
{
	FILE	*config_file;
	char	tmp[1024];

	int		x;
	char	include[256];
	char	inc_file[256];

	char	filepath[512];

	if	( (strlen(SYSCONFDIR) + strlen(filename) + 2) > 512 )
	{
		fprintf(stderr, "%s: Config-file name is too long\n", progname);
		errno=ENAMETOOLONG;
		return(-1);
	}

	sprintf(filepath, "%s/%s", SYSCONFDIR, filename);

	if	( (config_file=fopen(filepath, "r")) == NULL )
	{
		fprintf(stderr, "%s: Cannot open config-file \"%s\"\n",
						progname, filepath);
		return(-1);
	}

	cfg_param->fileno=insert_elem(config->filenames, (void*) strdup(filename));
	cfg_param->fileline=0;

	for	(;;)
	{
		if	( (fgets(tmp, 1024, config_file)) == NULL )
		{
			if	( errno == 0 )
			{
				break;
			}

			fprintf(stderr, "%s: Cannot read config-file \"%s\"\n",
							progname, filename);
			return(-1);
		}

		cfg_param->fileline++;

		if	( (trim(tmp)) == 0 )
		{
			/* blank line, ignore it */
			continue;
		}

		if	( (strip_comments(tmp)) == 0 )
		{
			/* only comments, ignore it */
			continue;
		}

		x=sscanf(tmp, "< %s %s >", include, inc_file);

		if	( x==2 && strcasecmp(include, "INCLUDE") == 0 )
		{
			tidy_arg(inc_file);


			if	( read_config(inc_file, config, cfg_param) != 0 )
			{
				fprintf(stderr,
						"%s: Cannot read file included from \"%s\"\n",
							progname, filename);
				exit(-1);
			}

			continue;
		}

		cfg_param->txt=tmp;
		add_line(config->tokens, tmp, (void*) cfg_param, save_file_info);

	}

	if ( fclose(config_file) != 0 )
	{
		fprintf(stdout, "%s: Cannot close config-file \"%s\"\n",
								progname, filename);
		return(-1);
	}

	return(0);
}

static void	tidy_arg(char *txt)
{
	int	l;

	l=strlen(txt) -1;

	if	( txt[l] == '>' ) txt[l]='\0';
}

static int		trim(char	*line)
{
	int	i, j, l;

	l=strlen(line) -1;

	if	( l == 0 )
	{
		return(0);
	}

	for (i=l;i>=0;--i)
	{
		if	( !isspace((int) line[i]) && line[i] !='\n' )
		{
			break;
		}

		line[i]='\0';
	}

	if	( i==0 )
	{
		return(0);
	}

	l=i+1;
	j=0;

	for (i=0;i<l;i++)
	{
		if	( !isspace((int) line[i]) )
		{
			j=i;
			break;
		}
	}

	if	( j!=0 )
	{
		l=l-j;

		for	(i=0;i<l;i++)
		{
			line[i]=line[j++];
		}

		line[l]='\0';
	}

	return(l);
}

static int		strip_comments(char	*line)
{
	int	i, l;

	l=strlen(line);

	if	( l == 0 )
	{
		return(0);
	}

	for	(i=0;i<l;i++)
	{
		if	( line[i] == '#' )
		{
			line[i]='\0';
			break;
		}
	}

	return(i);
}
