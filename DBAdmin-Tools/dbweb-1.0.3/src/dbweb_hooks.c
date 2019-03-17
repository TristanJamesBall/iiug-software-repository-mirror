#include "dbweb_hooks.h"

#include "dbweb.h"

#include "token.h"
#include "tabinfo.h"
#include "alias_info.h"
#include "sql.h"
#include "database.h"

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <assert.h>

#ifndef MAX_LINES
	#define MAX_LINES 16384
#endif

void	dbweb_format(char *buffer)
{
	char	**linebuffer;
	char	*tmp;
	char	c;
	int		i, j, k, l;
	int		max_lines;
	token_t	*token;
	tok_pos_t pos;

	set_default_database(params[DBW_PDBNAME]->value);
	set_default_server(params[DBW_PINST]->value);
	set_dbweb_id(atoi(params[DBW_PID]->value));

	max_lines=MAX_LINES;

	linebuffer=(char**) malloc(sizeof(char*) * max_lines);
	if	( linebuffer == (char**) NULL)
	{
		perror("Cannot malloc linebuffer");
		exit(1);
	}

	tmp=(char*) malloc(sizeof(char) * 1024);
	if	( tmp == (char*) NULL)
	{
		perror("Cannot malloc tmp");
		exit(1);
	}

	l=0;
	
	j=strlen(buffer);
	k=0;

	for (i=0;i<j;i++)
	{
		c=buffer[i];

		if	( c == '\n' )
		{
			tmp[k]='\0';
			linebuffer[l++]=strdup(tmp);
			k=0;
			continue;
		}

		tmp[k++]=c;
	}

	if	( k != 0 )
	{
		tmp[k]='\0';
		linebuffer[l]=strdup(tmp);
	}

	free(tmp);
		
	init_tokens((const char**) linebuffer, ++l);

	/* done with line buffer, so free it ... */
	for	(i=0;i<l;i++) free(linebuffer[i]);
	free(linebuffer);

	pos=get_token_pos();

	build_select_list();

	restore_token_pos(pos);

	for	(;;)
	{
		if	( sql() )
		{ /* do nothing */ }
		else
		{
			/* skip over this token */
			token=get_token_comments();
			token=get_token();
			rewind_token();
		}

		if	( curr_token==(token_t*) NULL ) break;
	}

	restore_token_pos(pos);

	output_tokens();

	free_tokens();
}

void	output_tokens()
{
	token_t		*token;
	int			t;
	int			ws;
	tok_pos_t	pos;
	FILE		*outfile;

	outfile=stdout;

	fprintf(outfile, "\n<pre>\n");

	pos.l=0;
	pos.t=-1;
	restore_token_pos(pos);

	t=-1;

	for	(;;)
	{
		if	( (token=get_token_())==(token_t*) NULL ) break;

		if	( token->t != t )
		{
			if	( t!=-1) fprintf(outfile, "</font>");
			t=token->t;

			switch (t)
			{
				case TOK_SQL_WORD :
				case TOK_SPL_WORD :
				case TOK_XPS_WORD :
				case TOK_SQL_OP :
				case TOK_COLLECTION :
					fprintf(outfile, "<font color=\"navy\">");
					break;
				case TOK_LIT_NUMBER :
					fprintf(outfile, "<font color=\"magenta\">");
					break;
				case TOK_LIT_STRING :
					fprintf(outfile, "<font color=\"red\">");
					break;
				case TOK_COMMENT :
					fprintf(outfile, "<font color=\"green\">");
					break;
				case TOK_SQL_DATATYPE :
					fprintf(outfile, "<font color=\"teal\">");
					break;
				case TOK_OPT_DIRECTIVE :
					fprintf(outfile, "<font color=\"gray\">");
					break;
				case TOK_OPT_COMMENT :
					fprintf(outfile, "<font color=\"silver\">");
					break;
				default :
					fprintf(outfile, "<font color=\"black\">");
			}
		}

		if	( token->w == 0 ) fprintf(outfile, "\n");

		for	(ws=0;ws<(token->ws);ws++) fprintf(outfile, "&nbsp;");

		if	( token->href != (char*) NULL )
			fprintf(outfile, "%s", token->href);
		else
			fprintf(outfile, "%s", token->token);

		fflush(outfile);
	}

	if	( t!=-1) fprintf(outfile, "</font>");

	fprintf(outfile, "</pre>\n");

	free_tokens();
	free_tabinfo();

	fclose(outfile);
}

