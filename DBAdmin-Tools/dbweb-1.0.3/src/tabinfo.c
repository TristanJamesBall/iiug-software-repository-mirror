#include "tabinfo.h"

#include <string.h>
#include <ctype.h>
#include <stdlib.h>
#include <stdio.h>
#include <errno.h>
#include <assert.h>

char	*current_dbserver=(char*) NULL;
char	*current_dbname=(char*) NULL;
char	*current_owner=(char*) NULL;
char	*current_tabname=(char*) NULL;	/* or routine-name, row-type ... */
char	*current_alias=(char*) NULL;
int		is_collection=0;

int		dbweb_id=0;
char	*default_dbname=(char*) NULL;
char	*default_dbserver=(char*) NULL;

char	**table_list;
int		ntabs;

char	**rowtype_list;
int		nrows;

char	**udr_list;
int		nudrs;

void	reset_dbweb_info()
{
	if	( current_dbserver != (char*) NULL )
	{
		free(current_dbserver);
		current_dbserver=(char*) NULL;
	}

	if	( current_dbname != (char*) NULL )
	{
		free(current_dbname);
		current_dbname=(char*) NULL;
	}

	if	( current_owner != (char*) NULL )
	{
		free(current_owner);
		current_owner=(char*) NULL;
	}

	if	( current_tabname != (char*) NULL )
	{
		free(current_tabname);
		current_tabname=(char*) NULL;
	}

	if	( (current_dbserver=(char*) malloc(sizeof(char*) * 129)) == (char*) NULL )
	{
		perror("Cannot malloc current_dbserver");
		assert(current_dbserver!=(char*) NULL);
	}

	if	( (current_dbname=(char*) malloc(sizeof(char) * 129)) == (char*) NULL )
	{
		perror("Cannot malloc current_dbname");
		assert(current_dbname!=(char*) NULL);
	}

	if	( (current_owner=(char*) malloc(sizeof(char*) * 129)) == (char*) NULL )
	{
		perror("Cannot malloc current_owner");
		assert(current_owner!=(char*) NULL);
	}

	if	( (current_tabname=(char*) malloc(sizeof(char*) * 129)) == (char*) NULL )
	{
		perror("Cannot malloc current_tabname");
		assert(current_tabname!=(char*) NULL);
	}

	current_dbserver[0]='\0';
	current_dbname[0]='\0';
	current_owner[0]='\0';
	current_tabname[0]='\0';
	is_collection=0;
}

void	set_collection_derived()
{
	is_collection=1;
}

int		is_collection_derived()
{
	return(is_collection);
}

void	set_default_server(const char *dbserver)
{
	if	( default_dbserver != (char*) NULL )
	{
		free(default_dbserver);
		default_dbserver=(char*) NULL;
	}

	default_dbserver=strdup(dbserver);
}

void	set_default_database(const char *dbname)
{
	if	( default_dbname != (char*) NULL )
	{
		free(default_dbname);
		default_dbname=(char*) NULL;
	}

	default_dbname=strdup(dbname);
}

char	*get_default_dbserver()
{
	char	*dbserver;

	if	( default_dbserver == (char*) NULL )
		dbserver=strdup("!!!server!!!");
	else
		dbserver=strdup(default_dbserver);

	return(dbserver);
}

char	*get_default_dbname()
{
	char	*dbname;

	if	( default_dbname == (char*) NULL )
		dbname=strdup("!!!server!!!");
	else
		dbname=strdup(default_dbname);

	return(dbname);
}

void	set_dbserver(const char *dbserver)
{
	current_dbserver=strdup(dbserver);
}

void	set_dbname(const char *dbname)
{
	current_dbname=strdup(dbname);
}

void	set_owner(const char *owner)
{
	current_owner=strdup(owner);
}

void	set_tabname(const char *tabname)
{
	current_tabname=strdup(tabname);
}

void	set_alias(const char *alias)
{
	current_alias=strdup(alias);
}

char	*get_dbserver()
{
	char	*dbserver;

	if	( current_dbserver == (char*) NULL )
		dbserver=get_default_dbserver();
	else
	{
		if	( current_dbserver[0] == '\0' )
			dbserver=get_default_dbserver();
		else
			dbserver=strdup(current_dbserver);
	}

	return(dbserver);
}

char	*get_dbname()
{
	char	*dbname;

	if	( current_dbname == (char*) NULL )
		dbname=get_default_dbname();
	else
	{
		if	( current_dbname[0] == '\0' )
			dbname=get_default_dbname();
		else
			dbname=strdup(current_dbname);
	}

	return(dbname);
}

char	*get_owner()
{
	char	*owner;

	if	( current_owner == (char*) NULL )
		owner=strdup("");
	else
	{
		if	( current_dbname[0] == '\0' )
			owner=strdup("");
		else
			owner=strdup(current_owner);
	}

	return(owner);
}

char	*get_tabname()
{
	char	*tabname;

	if	( current_tabname == (char*) NULL )
		tabname=strdup("NULL");
	else
	{
		if	( current_tabname[0] == '\0' )
			tabname=strdup("EMPTY");
		else
			tabname=strdup(current_tabname);
	}

	return(tabname);
}

void add_table(token_t *target, token_t *source)
{
	assert(source != (token_t*) NULL);
	assert(target != (token_t*) NULL);

	target->href=(char*) malloc(sizeof(char) * 256);
	assert(target->href != (char*) NULL);

	sprintf(target->href,
			"<a name=\"%s\">%s</a>",
			source->token, target->token);

	if	( table_list == (char**) NULL )
	{
		table_list=(char**) malloc(sizeof(char*) * 1024);
		assert(table_list != (char**) NULL);
		ntabs=0;
	}

	table_list[ntabs]=strdup(source->token);
	ntabs++;
}

int	known_table(char *tabname)
{
	int		i;
	int		r;

	if	( table_list == (char**) NULL ) return(0);

	if	( ntabs == 0 ) return(0);

	r=0;

	for	(i=0;i<ntabs;i++)
	{
		if	( strcasecmp(tabname, table_list[i]) == 0 )
		{
			r=1;
			break;
		}
	}

	return(r);
}

void add_rowtype(token_t *target, token_t *source)
{
	assert(source != (token_t*) NULL);
	assert(target != (token_t*) NULL);

	target->href=(char*) malloc(sizeof(char) * 256);
	assert(target->href != (char*) NULL);

	sprintf(target->href,
			"<a name=\"%s\">%s</a>",
			source->token, target->token);

	if	( rowtype_list == (char**) NULL )
	{
		rowtype_list=(char**) malloc(sizeof(char*) * 1024);
		assert(rowtype_list != (char**) NULL);
		nrows=0;
	}

	rowtype_list[nrows]=strdup(source->token);
	nrows++;
}

int	known_rowtype(char *rowname)
{
	int		i;
	int		r;

	if	( rowtype_list == (char**) NULL ) return(0);

	if	( nrows == 0 ) return(0);

	r=0;

	for	(i=0;i<nrows;i++)
	{
		if	( strcasecmp(rowname, rowtype_list[i]) == 0 )
		{
			r=1;
			break;
		}
	}

	return(r);
}

char	*get_alias()
{
	char	*alias;

	if	( current_alias == (char*) NULL )
		alias=get_tab_phrase();
	else
	{
		if	( current_alias[0] == '\0' )
			alias=strdup("EMPTY");
		else
			alias=strdup(current_alias);
	}

	return(alias);
}

char	*get_tab_phrase()
{
	char	*tab_phrase;

	if	( is_collection )
	{
		return((char*) NULL);
	}

	tab_phrase=(char*) malloc(sizeof(char) * 1024);
	assert(tab_phrase != (char*) NULL);

	if	(	current_dbserver == (char*) NULL
		&&	current_dbname == (char*) NULL
		&&	current_owner == (char*) NULL
		&&	current_tabname != (char*) NULL
		)
	{
		sprintf(tab_phrase, "%s", current_tabname);

		return(tab_phrase);
	}

	if	(	current_dbserver == (char*) NULL
		&&	current_dbname == (char*) NULL
		&&	current_owner != (char*) NULL
		&&	current_tabname != (char*) NULL
		)
	{
		sprintf(tab_phrase, "%s . %s",
				current_owner,
				current_tabname);

		return(tab_phrase);
	}

	if	(	current_dbserver == (char*) NULL
		&&	current_dbname != (char*) NULL
		&&	current_owner != (char*) NULL
		&&	current_tabname != (char*) NULL
		)
	{
		sprintf(tab_phrase, "%s : %s . %s",
				current_dbname,
				current_owner,
				current_tabname);

		return(tab_phrase);
	}

	if	(	current_dbserver != (char*) NULL
		&&	current_dbname != (char*) NULL
		&&	current_owner != (char*) NULL
		&&	current_tabname != (char*) NULL
		)
	{
		sprintf(tab_phrase, "%s @ %s : %s . %s",
				current_dbname,
				current_dbserver,
				current_owner,
				current_tabname);

		return(tab_phrase);
	}

	/* not reached */
	assert(0);
}

void add_udr(token_t *target, token_t *source)
{
	assert(source != (token_t*) NULL);
	assert(target != (token_t*) NULL);

	target->href=(char*) malloc(sizeof(char) * 256);
	assert(target->href != (char*) NULL);

	sprintf(target->href,
			"<a name=\"udr_%s\">%s</a>",
			source->token, target->token);

	if	( udr_list == (char**) NULL )
	{
		udr_list=(char**) malloc(sizeof(char*) * 1024);
		assert(udr_list != (char**) NULL);
		nudrs=0;
	}

	udr_list[nudrs]=strdup(source->token);
	nudrs++;
}

int	known_udr(char *udrname)
{
	int		i;
	int		r;

	if	( udr_list == (char**) NULL ) return(0);

	if	( nudrs == 0 ) return(0);

	r=0;

	for	(i=0;i<nudrs;i++)
	{
		if	( strcasecmp(udrname, udr_list[i]) == 0 )
		{
			r=1;
			break;
		}
	}

	return(r);
}

void	set_dbweb_id(int id)
{
	dbweb_id=id;
}

int		get_dbweb_id()
{
	return(dbweb_id);
}

void	free_tabinfo()
{
	int	i;

	if	( current_dbserver != (char*) NULL ) free(current_dbserver);
	if	( current_dbname != (char*) NULL ) free(current_dbname);
	if	( current_owner != (char*) NULL ) free(current_owner);
	if	( current_tabname != (char*) NULL ) free(current_tabname);
	if	( current_alias != (char*) NULL ) free(current_alias);
	if	( default_dbname != (char*) NULL ) free(default_dbname);
	if	( default_dbserver != (char*) NULL ) free(default_dbserver);

	if	( ntabs != 0 )
	{
		for	(i=0;i<ntabs;i++)
		{
			free(table_list[1]);
		}

		free(table_list);
	}

	if	( nrows != 0 )
	{
		for	(i=0;i<nrows;i++)
		{
			free(rowtype_list[1]);
		}

		free(rowtype_list);
	}

	if	( nudrs != 0 )
	{
		for	(i=0;i<nudrs;i++)
		{
			free(udr_list[1]);
		}

		free(udr_list);
	}
}
