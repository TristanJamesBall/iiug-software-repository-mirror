#include "alias_info.h"

#include "strutil.h"

#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <assert.h>

#include "token.h"
#include "table.h"
#include "tabinfo.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#endif

#ifndef DBW_CGIBIN
	#define DBW_CGIBIN "/cgi-bin"
#endif

void	build_select_list()
{
	int		select_id;
	int		depth;
	token_t	*token;

	select_list=(select_t**) malloc(sizeof(select_t*) * 1024);
	assert(select_list != (select_t**) NULL);

	select_id=-1;
	depth=0;

	for (;;)
	{
		token=get_token_comments();

		if	( token==(token_t*) NULL ) break;
		if	( token->token==(char*) NULL ) continue;

		if	( strcmp(token->token, "(") == 0 ) depth++;
		if	( strcmp(token->token, ")") == 0 ) depth--;

		if	( strcasecmp(token->token, "SELECT") == 0 ) select_id++;

		if	( strcasecmp(token->token, "FROM") == 0 )
				build_table_list(select_id, depth);
	}
}

void build_table_list(int id, int depth)
{
	int		seq;

	select_list[id]=(select_t*) malloc(sizeof(select_t));
	assert(select_list[id] != (select_t*) NULL);

	select_list[id]->select_id=id;
	select_list[id]->depth=depth;
	select_list[id]->table_list=(table_t**) malloc(sizeof(table_t*) * 64);
	assert(select_list[id]->table_list != (table_t**) NULL);

	seq=-1;
	for (;;)
	{
		if	( tablename_clause(0) )
		{
			seq++;
			select_list[id]->table_list[seq]=add_table_alias();

			if	( tokencmp(",") != 0 ) break;
		}
		else
		{
			break;
		}
	}

	select_list[id]->ntabs=++seq;
}

table_t	*add_table_alias()
{
	table_t	*tmp;

	tmp=(table_t*) malloc(sizeof(table_t));
	assert(tmp != (table_t*) NULL);

	tmp->alias=get_alias();

	if	( is_collection_derived() )
	{
		tmp->dbserver=(char*) NULL;
		tmp->dbname=(char*) NULL;
		tmp->owner=(char*) NULL;
		tmp->tabname=(char*) NULL;
		tmp->col_href=(char*) NULL;
		tmp->idx_href="xyzzy"; /*(char*) NULL; */
		tmp->con_href=(char*) NULL;

		return(tmp);
	}

	tmp->dbserver=get_dbserver();
	tmp->dbname=get_dbname();
	tmp->owner=get_owner();
	tmp->tabname=get_tabname();

	tmp->col_href=(char*) malloc(sizeof(char) * 1024);
	assert(tmp->col_href != (char*) NULL);
	sprintf(
			tmp->col_href,
			"<A HREF=\"%s%s?id=%i&conn=%s&dbname=%s&enttype=c&entname=%s\" TITLE=\"Show columns for %s\">%s</A>",
			DBW_CGIBIN,
			"/dbweb.pl",
			get_dbweb_id(),
			tmp->dbserver,
			tmp->dbname,
			downshift(tmp->tabname),
			tmp->tabname,
			tmp->alias
			);

	tmp->idx_href=(char*) malloc(sizeof(char) * 1024);
	assert(tmp->idx_href != (char*) NULL);
	sprintf(
			tmp->idx_href,
			"<A HREF=\"%s%s?id=%i&conn=%s&dbname=%s&enttype=i&entname=%s\" TITLE=\"Show indices for %s\">%s</A>",
			DBW_CGIBIN,
			"/dbweb.pl",
			get_dbweb_id(),
			tmp->dbserver,
			tmp->dbname,
			downshift(tmp->tabname),
			tmp->tabname,
			tmp->alias
			);

	tmp->con_href=(char*) malloc(sizeof(char) * 1024);
	assert(tmp->con_href != (char*) NULL);
	sprintf(
			tmp->con_href,
			"<A HREF=\"%s%s?id=%i&conn=%s&dbname=%s&enttype=r&entname=%s\" TITLE=\"Show constraints for %s\">%s</A>",
			DBW_CGIBIN,
			"/dbweb.pl",
			get_dbweb_id(),
			tmp->dbserver,
			tmp->dbname,
			downshift(tmp->tabname),
			tmp->tabname,
			tmp->alias
			);

	return(tmp);
}

int	find_table_or_alias(int select_id)
{
	tok_pos_t	pos;
	int			i;
	select_t	*tmp_sel;
	table_t		*tmp_tab;

	pos=get_token_pos();

	tmp_sel=select_list[select_id];

	for	(i=0; i<tmp_sel->ntabs; i++)
	{
		tmp_tab=tmp_sel->table_list[i];

		if	( tmp_tab->alias == (char*) NULL ) continue;

		if	( token_phrase(tmp_tab->alias, TOK_UNKNOWN) )
		{
			return(i);
		}
	}

	restore_token_pos(pos);
	return(-1);
}

char	*get_col_href(int sel, int seq)
{
	return(select_list[sel]->table_list[seq]->col_href);
}

char	*get_idx_href(int sel, int seq)
{
	return(select_list[sel]->table_list[seq]->idx_href);
}

char	*get_con_href(int sel, int seq)
{
	return(select_list[sel]->table_list[seq]->con_href);
}
