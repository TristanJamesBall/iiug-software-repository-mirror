#include "token.h"

#include "strutil.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <assert.h>

#ifdef HAVE_CONFIG_H
	#include "config.h"

	#ifdef DBW_TABSTOP
		#define TABSTOP DBW_TABSTOP
	#endif

	#ifdef DBW_CGIBIN
		#define CGIBIN DBW_CGIBIN
	#endif
#endif

#ifndef TABSTOP
	#define TABSTOP	4
#endif

#ifndef CGIBIN
	#define CGIBIN "/cgi-bin"
#endif

#ifndef MAX_TOKENS
	#define MAX_TOKENS 128
#endif

tok_line_t	**tok_lines;
int	tok_cline, tok_ctoken, tok_nlines;

token_t	*curr_token;

int		default_type=TOK_UNKNOWN;

void	init_tokens(const char **lines, int nlines)
{
	int	l;
	tok_line_t	*tok_line;

	tok_lines=(tok_line_t**) malloc((sizeof(tok_line_t*) * nlines));

	if	( tok_lines == (tok_line_t**) NULL )
	{
		perror("init_tokens: Cannot malloc tok_lines");
		assert(tok_lines != (tok_line_t**) NULL);
	}

	for	(l=0;l<nlines;l++)
	{
		if	( (tok_line=(tok_line_t*) malloc(sizeof(tok_line_t))) == (tok_line_t*) NULL )
		{
			perror("init_tokens: Cannot malloc tok_line");
			assert(tok_line != (tok_line_t*) NULL);
		}

		tok_line->linenum=l;
		tok_line->original_line=expand_tabs(lines[l]);
		tokenize(tok_line->original_line, tok_line);
		tok_line->formatted_line=(char*) NULL;

		tok_lines[l]=tok_line;
	}

	tok_nlines=nlines;
	tok_cline=0;
	tok_ctoken=-1;
}

char	*expand_tabs(const char *txt)
{
	char	c;
	int		i, l;
	int		j;
	int		s, r;
	char	*xtxt;

	l=strlen(txt);

	if	( (xtxt=(char*) malloc(sizeof(char) * (l+128))) == (char*) NULL )
	{
		perror("Cannot malloc xtxt");
		assert(xtxt != (char*) NULL);
	}

	j=0;

	for	(i=0;i<l;i++)
	{
		c=txt[i];

		assert(j<(l+128));


		if	(c=='\t')
		{
			s=j%TABSTOP;
			if	( !s)
				s=TABSTOP;
			else
				s=TABSTOP-s;
			
			for	(r=0; r<s; r++) xtxt[j++]=' ';
		}
		else
			xtxt[j++]=c;
	}

	xtxt[j]='\0';

	return((char*) xtxt);
}

void	tokenize(const char *line, tok_line_t *tok_line)
{
	token_t	**tokens;
	token_t	*token;
	char	*tmp;
	int		w, t;
	int		i, j, l, n;
	char	c, cn;
	static char	*cclist[]={"//","::", \
					"!=","<=",">=", "<>", \
					"**", "--", "||", "==", "/*", "*/"};
	static char	*clist[]={"+","-","*","/", \
							"<",">","=", \
							"'", "\"", \
							"[", "]", \
							"(",")",":","@",";",",",".", "{", "}", "#"};
	int		ccnum, cnum, x;
	int		f;
	int		ws;

	ccnum=sizeof(cclist) / sizeof(char*);
	cnum=sizeof(clist) / sizeof(char*);

	if	( (tokens=(token_t**) malloc(sizeof(token_t*) * MAX_TOKENS)) == (token_t**) NULL )
	{
		perror("tokenize: cannot malloc tokens");
		assert(tokens != (token_t**) NULL);
	}

	l=strlen(line);
	
	if	( (tmp=(char*) malloc(sizeof(char) * 256)) == (char*) NULL )
	{
		perror("tokenize: cannot malloc tmp");
		assert(tmp != (char*) NULL);
	}

	tmp[0]='\0';

	n=0;
	j=0;

	w=0;
	t=0;

	ws=0;

	for	(i=0;i<l;i++)
	{
		assert(n<MAX_TOKENS);

		c=line[i];

		if	( (i+1) < l )
			cn=line[(i+1)];
		else
			cn='\0';

		if	( c==' ' || c=='\t' )
		{
			/* finish current token */
			if	( tmp[0]!='\0' ) 
			{
				tmp[j]='\0';

				token=new_token();

				token->w=w++;
				token->ws=ws;
				token->token=strdup(tmp);
				tokens[n++]=token;

				ws=0;
			}

			ws++;

			j=0;
			tmp[0]='\0';

			continue;
		}

		/* double-char ... */
		f=0;
		for	( x=0;x<ccnum;x++ )
		{
			if	(	( c==cclist[x][0] && cn==cclist[x][1] ) )
			{
				f=1;

				/* finish current token */
				if	( tmp[0]!='\0' ) 
				{
					tmp[j]='\0';
					token=new_token();
					token->w=w++;
					token->token=strdup(tmp);
					token->ws=ws;
					tokens[n++]=token;

					ws=0;
				}

				token=new_token();
				token->w=w++;
				token->token=(char*) malloc(sizeof(char) * 3);
				assert(token->token != (char*) NULL);
				sprintf(token->token, "%c%c", c, cn);
				token->ws=ws;
				tokens[n++]=token;

				ws=0;

				j=0;
				tmp[0]='\0';
	
				break;
			}
		}

		if	( f )
		{
			i++;
			continue;
		}
		/* ... double-char */

		/* single-char ... */
		f=0;
		for	(x=0;x<cnum;x++)
		{
			if	( c==clist[x][0] )
			{
				f=1;

				/* finish current token */
				if	( tmp[0]!='\0' ) 
				{
					tmp[j]='\0';
					token=new_token();
					token->w=w++;
					token->token=strdup(tmp);
					token->ws=ws;
					tokens[n++]=token;

					ws=0;
				}

				token=new_token();
				token->w=w++;
				token->token=(char*) malloc(sizeof(char) * 2);
				assert(token->token != (char*) NULL);
				sprintf(token->token, "%c", c);
				token->ws=ws;
				tokens[n++]=token;

				ws=0;
				j=0;
				tmp[0]='\0';

				break;
			}
		}

		if	( f ) continue;
		/* ... single-char */

		tmp[j++]=c;
		tmp[j]='\0';
	}

	if	( tmp[0]!='\0' )
	{
		tmp[j]='\0';
		token=new_token();
		token->w=w++;
		token->token=strdup(tmp);
		token->ws=ws;
		tokens[n++]=token;

		ws=0;
	}

	if	(!n)
	{
		/* need a dummy token for blank lines */
		tmp[0]='\0';
		token=new_token();
		token->w=w++;
		token->token=strdup(tmp);
		token->ws=ws;
		tokens[n++]=token;
	}

	tok_line->tokens=tokens;
	tok_line->num_tokens=n;
}

token_t	*new_token()
{
	token_t	*token;

	if	( (token=(token_t*) malloc(sizeof(token_t))) == (token_t*) NULL )
	{
		perror("tokenize: cannot malloc token");
		assert(token != (token_t*) NULL);
	}

	token->t=TOK_UNKNOWN;
	token->href=(char*) NULL;

	return(token);
}

void	free_tokens()
{
	int	l;
	int t;
	int i;
	tok_line_t	*tok_line;

	for	(l=0;l<tok_nlines;l++)
	{
		tok_line=tok_lines[l];
		t=tok_line->num_tokens;

		for	(i=0;i<t;i++)
		{
			if	( tok_line->tokens[i]->token[0] == '\0' ) continue;

			if	( tok_line->tokens[i]->token != (char*) NULL )
			{
				free(tok_line->tokens[i]->token);
			}

			if	( tok_line->tokens[i]->href != (char*) NULL )
			{
				free(tok_line->tokens[i]->href);
			}

		}

		free(tok_line->tokens); 
		free(tok_line);
	}

	free(tok_lines);
}

tok_pos_t	get_token_pos()
{
	tok_pos_t	token_pos;

	token_pos.l=tok_cline;
	token_pos.t=tok_ctoken;

	return(token_pos);
}

void	restore_token_pos(tok_pos_t	token_pos)
{
	tok_cline=token_pos.l;
	tok_ctoken=token_pos.t;
}

void	rewind_token()
{
	tok_pos_t	keepme;
	tok_line_t	*tok_line;


	keepme=get_token_pos();

	tok_ctoken--;

	if	( tok_ctoken < 0 )
	{
		tok_cline--;

		if	( tok_cline < 0 )
		{
			restore_token_pos(keepme);
		}
		else
		{
			tok_line=tok_lines[tok_cline];
			tok_ctoken=tok_line->num_tokens;
			tok_ctoken--;
		}
	}
}

token_t *get_token()
{
	token_t	*token;

	for	(;;)
	{
		token=get_token_();

		if	( token != (token_t*) NULL )
		{
			/* skip blank lines */
			if	( strcmp(token->token, "") == 0 )
			{
				continue;
			}
				
			/* clear any existing href */
			if	( token->href != (char*) NULL )
			{
				free(token->href);
				token->href=(char*) NULL;
			}

			token->t=default_type;
		}

		break;
	}

	return(token);
}

token_t	*get_token_()
{
	tok_line_t	*tok_line;
	token_t		*token;

	tok_line=tok_lines[tok_cline];

	tok_ctoken++;

	if	( tok_ctoken == tok_line->num_tokens )
	{
		/* no more tokens on this line */

		tok_ctoken=0;
		tok_cline++;

		if	( tok_cline == tok_nlines )
		{
			/* out of lines */
			rewind_token();
			token=(token_t*) NULL;
			curr_token=(token_t*) NULL;
			return(token);
		}
	}

	tok_line=tok_lines[tok_cline];
	token=tok_line->tokens[tok_ctoken];

	curr_token=token;

	return(token);
}

int	tokencmp(const char *txt)
{
	token_t	*token;
	tok_pos_t	pos;
	int		cmp;

	pos=get_token_pos();
	token=get_token_comments();

	if	( token==(token_t*) NULL )
	{
		return(1);
	}

	cmp=strcmp(token->token, txt);

	if	( cmp ) restore_token_pos(pos);

	return(cmp);
}

int	tokencasecmp(const char *txt)
{
	token_t	*token;
	int		cmp;

	token=get_token_comments();

	if	( token==(token_t*) NULL ) return(1);

	cmp=strcasecmp(token->token, txt);

	if	( cmp ) rewind_token();

	return(cmp);
}

token_t	*get_token_comments()
{
	token_t	*token;

	for	(;;)
	{
		token=get_token();

		if	( token == (token_t*) NULL )
		{
			break;
		}

		if	( token->token == (char*) NULL )
		{
			assert(0);
			token=(token_t*) NULL;
			break;
		}

		if	( strcmp(token->token, "--") != 0
			&& strcmp(token->token, "#") != 0
			&& strcmp(token->token, "{") != 0 )
				break;

		if	( strcmp(token->token, "--") == 0
			|| strcmp(token->token, "#") == 0 )
		{
			/* comment until next line */
			token->t=TOK_COMMENT;

			for	(;;)
			{
				token=get_token();
				if	( token->w == 0 ) break;
				token->t=TOK_COMMENT;
			}
			
			rewind_token();
			continue;
		}

		if	( strcmp(token->token, "{") == 0 )
		{
			/* comment until next '}' */
			token->t=TOK_COMMENT;

			for	(;;)
			{
				token=get_token();
				token->t=TOK_COMMENT;
				if	( strcmp(token->token, "}") == 0 ) break;
			}

			continue;
		}

		break;
	}

	return(token);
}

void	set_curr_token(char *newtxt, int token_type)
{
	if	( newtxt != (char*) NULL )
	{
		free(curr_token->token);
		curr_token->token=strdup(newtxt);
	}

	if	( default_type == TOK_UNKNOWN ) curr_token->t=token_type;
}

void	set_curr_href(
				const int id,
				const char *server,
				const char *database,
				const char *enttype,
				const char *entname,
				const char *title
				)
{
	if	( (curr_token->href=(char*) malloc(sizeof(char) * 1024)) == (char*) NULL )
	{
		perror("Cannot malloc curr_token->href");
		assert(curr_token->href!=(char*) NULL);
	}

	sprintf(curr_token->href,
			"<A HREF=\"%s/dbweb.pl?id=%i&conn=%s&dbname=%s&enttype=%s&entname=%s\" TITLE=\"%s\">%s</A>",
			CGIBIN, id, server, database, enttype, downshift(entname), title, entname);
}

int	token_phrase(const char *phrase, int token_type)
{
	char		*tmp;
	char		*tok;
	tok_pos_t	pos;
	int			e;

	pos=get_token_pos();

	tmp=strdup(phrase);

	tok=strtok(tmp, " \t\n");

	for (;;)
	{
		e=0;

		if	( tok != (char*) NULL )
		{
			if	( tokencasecmp(tok) == 0 )
				set_curr_token(tok, token_type);
			else
			{
				e=1;
				break;
			}

			while ( (tok=strtok(NULL, " \t\n")) != (char*) NULL )
			{
				if	( tokencasecmp(tok) == 0 )
					set_curr_token(tok, token_type);
				else
				{
					e=1;
					break;
				}
			}
		}

		break;
	}

	if	(e)
	{
		restore_token_pos(pos);
		return(0);
	}

	return(1);
}

void	set_token_type(int token_type)
{
	default_type=token_type;
}

void	clear_token_type()
{
	set_token_type(TOK_UNKNOWN);
}
