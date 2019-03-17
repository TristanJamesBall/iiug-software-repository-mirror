static char ident[] = "@(#) $Id: token.c,v 1.2 2002/12/17 12:28:51 rix Exp $";

/*
	token.c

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
 * $Log: token.c,v $
 * Revision 1.2  2002/12/17 12:28:51  rix
 * missing prototype
 *
 * Revision 1.1  2002/10/22 15:09:54  rix
 * Initial revision
 *
 */


#include "token.h"

#include "vector.h"

#ifdef HAVE_CONFIG_H
	#include "config.h"
#endif

#include <stdlib.h>
#include <string.h>

#ifdef TOKEN_DEBUG
	#include <stdio.h>
#endif

#ifndef NULL
	#define NULL 0
#endif

static int	token_info_v=-1;
static int	next_tokens_id=-1;

	typedef struct token_info_s
	{
		int		tokens_id;
		int		tokens;		/* vector of vector of token_t*s */
		int		token_list;	/* vector of char*s */
		short	tl_min;		/* min strlen of token_list */
		short	tl_max;		/* max strlen of token_list */
		int		tabstop;	/* expand tabs accordingly */
		int		curr_line;
		int		curr_token;
	} token_info_t;

	typedef struct token_s
	{
		int		ws;		/* preceding white-space */
		char	*token;	/* the token */
	} token_t;

	static token_info_t		*new_token_info(int tokens_id);
	static void				free_token_info(void *ptr);

	static void				free_vector(void *ptr);

	static token_info_t*	get_token_info(int tokens_id);
	static int	get_token_info_pos(int tokens_id);

	static token_t	*new_token(int ws, const char *token);
	static token_t	*copy_token(const token_t *src);
	static void	free_token(void *ptr);

	static char	*expand_tabs(const token_info_t* info, const char *txt);
	static int expand_tokens(const token_info_t* info, int in);
	static int expand_token(const token_info_t *info, const token_t* token);

	static void	tokenize(const token_info_t* info,
							const char *txt,
							const void *in,
							void (callback) (int, int, int, const char*, const void*)
						);

	static token_t *get_token_(token_info_t *info);

void	init_tokens()
{
	token_info_v=new_vector(1, free_token_info);
	next_tokens_id=1;
}

int		new_tokens()
{
	token_info_t	*info;

	info=new_token_info(next_tokens_id++);

	(void) insert_elem(token_info_v, (void*) info);

	return(info->tokens_id);
}

void	destroy_tokens(int tokens_id)
{
	int		pos;

	if	( (pos=get_token_info_pos(tokens_id)) != -1 )
		delete_elem(token_info_v, pos);
}

static token_info_t*	get_token_info(int tokens_id)
{
	int				pos;

	if	( (pos=get_token_info_pos(tokens_id)) != -1 )
		return((token_info_t*) get_elem(token_info_v, pos));
	else
		return((token_info_t*) NULL);
}

static int	get_token_info_pos(int tokens_id)
{
	int				i, n;
	token_info_t	*token_info;
	int				pos;

	if	( token_info_v == -1 )
		return(-1);

	if	( (n=get_count(token_info_v)) == 0 )
		return(-1);

	pos=-1;

	for	(i=0;i<n;i++)
	{
		token_info=(token_info_t*) get_elem(token_info_v, i);

		if	( token_info->tokens_id == tokens_id )
		{
			pos=i;
			break;
		}
	}

	return(pos);
}

void	add_line(int tokens_id, const char *txt,
						const void *in,
						void (callback) (int, int, int, const char*, const void*))
{
	token_info_t	*info;

	if	( (info=get_token_info(tokens_id)) == (token_info_t*) NULL )
		return;

	tokenize(info, txt, in, callback);
}

void	add_token(int tokens_id, const char *token)
{
	token_info_t	*info;
	int				l;

	l=strlen(token);

	if	( l == 0 ) return;

	if	( (info=get_token_info(tokens_id)) == (token_info_t*) NULL )
		return;

	(void) insert_elem(info->token_list, (void*) strdup(token));

	if	( info->tl_min == 0 || l < info->tl_min )
		info->tl_min = l;

	if	( info->tl_max == 0 || l > info->tl_max )
		info->tl_max = l;
}

void	set_tabstop(int tokens_id, int ts)
{
	token_info_t	*info;

	if	( (info=get_token_info(tokens_id)) == (token_info_t*) NULL )
		return;

	info->tabstop=ts;
}

static token_t	*new_token(int ws, const char *token)
{
	token_t	*tmp;

	if	( (tmp=(token_t*) malloc(sizeof(token_t))) == (token_t*) NULL )
		return((token_t*) NULL);

	tmp->ws=ws;
	tmp->token=strdup(token);

	return(tmp);
}

static token_t	*copy_token(const token_t* src)
{
	return(new_token(src->ws, src->token));
}

static void	free_token(void *ptr)
{
	token_t	*token;

	token=(token_t*) ptr;

	free(token->token);
	free(token);
}

static char	*expand_tabs(const token_info_t *info, const char *txt)
{
	char	c;
	int		i, l;
	int		j;
	int		s, r;
	char	*xtxt;

	l=strlen(txt);

	if	( (xtxt=(char*) malloc(sizeof(char) * (l+128))) == (char*) NULL )
	{
		return((char*) NULL);
	}

	j=0;

	for	(i=0;i<l;i++)
	{
		c=txt[i];

		if	(c=='\t')
		{
			s=j%info->tabstop;
			if	( !s)
				s=info->tabstop;
			else
				s=info->tabstop-s;
			
			for	(r=0; r<s; r++) xtxt[j++]=' ';
		}
		else
			xtxt[j++]=c;
	}

	xtxt[j]='\0';

	return((char*) xtxt);
}

static void	tokenize(const token_info_t	*info,
					const char *txt,
					const void *in,
					void (callback) (int, int, int, const char*, const void*))
{
	char	*work;
	char	c;
	int		tokens;		/* vector of token_t*s */
	int		tokens2;	/* vector of token_t*s */
	char	token[1024];

	int		i, l;
	int		ws;
	int		p;
	int		n;

	token_t		*tmp;

	work=expand_tabs(info, txt);

	tokens=new_vector(8, free_token);

	l=strlen(work);

	ws=0;
	token[0]='\0';

	p=0;

	for	(i=0;i<l;i++)
	{
		c=work[i];

		if	( c == ' ' )
		{
			if	( token[0] != '\0' )
			{
				insert_elem(tokens, (void*) new_token(ws, token));
				ws=0;
				token[0]='\0';
				p=0;
			}

			ws++;

			continue;
		}

		token[p]=c;
		token[++p]='\0';
	}

	if	( token[0] != '\0' )
	{
		insert_elem(tokens, (void*) new_token(ws, token));
	}

	tokens2=expand_tokens(info, tokens);

	destroy_vector(tokens);

	(void) insert_elem(info->tokens, (void*) tokens2);

	l = get_count(info->tokens) - 1;

	if	( callback != NULL )
	{
		n=get_count(tokens2);
		for (i=0;i<n;i++)
		{
			tmp=(token_t*) get_elem(tokens2, i);

			callback(l, i, tmp->ws, tmp->token, in);
		}
	}
}

static void free_vector(void *ptr)
{
	destroy_vector((int) ptr);
}

static token_info_t	*new_token_info(int tokens_id)
{
	token_info_t	*info;

	if	( (info=(token_info_t*) malloc(sizeof(token_info_t))) == (token_info_t*) NULL )
		return((token_info_t*) NULL);

	info->tokens_id = tokens_id;
	info->tokens = new_vector(32, free_vector);
	info->token_list = new_vector(8, free);
	info->tl_min = 0;
	info->tl_max = 0;
	info->tabstop = 1;
	info->curr_line = 0;
	info->curr_token = 0;

	return(info);
}

static void	free_token_info(void *ptr)
{
	token_info_t	*info;

	info=(token_info_t*) ptr;

	destroy_vector(info->token_list);
	destroy_vector(info->tokens);

	free(info);
}

int		get_curr_line(int tokens_id)
{
	token_info_t	*info;

	if	( (info=get_token_info(tokens_id)) == (token_info_t*) NULL )
		return(-1);

	return(info->curr_line);
}

int		get_curr_token(int tokens_id)
{
	token_info_t	*info;

	if	( (info=get_token_info(tokens_id)) == (token_info_t*) NULL )
		return(-1);

	return(info->curr_token);
}

int		no_more_tokens(int tokens_id)
{
	token_info_t	*info;

	if	( (info=get_token_info(tokens_id)) == (token_info_t*) NULL )
	{
		return(-1);
	}

	if	( info->curr_line == -1 && info->curr_token == -1 )
	{
		return(1);
	}

	return(0);
}

char	*get_token(int tokens_id)
{
	token_info_t	*info;
	token_t			*token;

	if	( (info=get_token_info(tokens_id)) == (token_info_t*) NULL )
		return((char*) NULL);

	if	( (token=get_token_(info)) == (token_t*) NULL )
		return((char*) NULL);
	else
		return(token->token);
}

static token_t	*get_token_(token_info_t *info)
{
	int		line;
	token_t	*token;

	if	( (line=(int) get_elem(info->tokens, info->curr_line)) == (int) NULL )
		return((token_t*) NULL);

	if	( (token=(token_t*) get_elem(line, info->curr_token)) == (token_t*) NULL )
		return((token_t*) NULL);

	info->curr_token++;

	if	( info->curr_token == get_count(line) )
	{
		info->curr_token = 0;
		info->curr_line++;

		if	( info->curr_line == get_count(info->tokens) )
		{
			/* no more tokens */
			info->curr_line=-1;
			info->curr_token=-1;
		}
	}

	return(token);
}

static int		expand_token(const token_info_t *info, const token_t* token)
{
	int		out;
	int		left, right;
	char	*haystack, *needle;
	char	*ptr, *rest;
	int		i, n;
	int		j, m;
	int		t;
	token_t	*mid;

	out=-1;

	if	( strlen(token->token) == 0 )
		return(-1);

	haystack=strdup(token->token);

	for	(t=info->tl_max;t>=info->tl_min;t--)
	{
		if	( strlen(haystack) < t )
		{
			break;
		}

		n=get_count(info->token_list);

		for	(i=0;i<n;i++)
		{
			needle=(char*) get_elem(info->token_list, i);

			if	( strlen(needle) != t ) continue;

			if	( (ptr=strstr(haystack, needle)) == (char*) NULL )
					continue;

			rest=ptr+t;

			if	( ptr == haystack )
			{
				left=-1;
				mid=new_token(token->ws, needle);
				right=expand_token(info, new_token(0, rest));
			}
			else
			{
				*ptr='\0';
				left=expand_token(info, new_token(token->ws, haystack));
				mid=new_token(0, needle);
				right=expand_token(info, new_token(0, rest));
			}

			free(haystack);

			out=new_vector(8, free_token);

			if	( left != -1 )
			{
				m=get_count(left);

				for (j=0;j<m;j++)
					(void) insert_elem(out,
							(void*) copy_token((token_t*) get_elem(left, j)));
				
				destroy_vector(left);
			}

			(void) insert_elem(out, (void*) mid);

			if	( right != -1 )
			{
				m=get_count(right);

				for (j=0;j<m;j++)
					(void) insert_elem(out,
							(void*) copy_token((token_t*) get_elem(right, j)));
				
				destroy_vector(right);
			}

			break;
		}

		if	( out != -1 ) break;
	}


	if	( out == -1 )
	{
		out=new_vector(1, free_token);
		(void) insert_elem(out, (void*) copy_token(token));
	}

	return(out);
}

static int		expand_tokens(const token_info_t *info, int in)
{
	int		out;
	int		tmp;
	token_t	*token;
	int		i, n;
	int		j, m;

	out=new_vector(32, free_token);

	n=get_count(in);

	for	(i=0;i<n;i++)
	{
		token=(token_t*) get_elem(in, i);

		tmp=expand_token(info, token);

		if	( tmp != -1 )
		{
			m=get_count(tmp);

			for (j=0;j<m;j++)
				(void) insert_elem(out,
							(void*) copy_token((token_t*) get_elem(tmp, j)));

			destroy_vector(tmp);
		}
	}

	return(out);
}

int		token_phrase(int tokens_id,
					const char *phrase,
					const void *param,
					void (callback) (int, int, int, const char*, const void *)
		)
{
	token_info_t	*info;
	int				save_line, save_token;
	int				curr_line, curr_token;
	token_t			*token;
	char			*tmp;
	char			*tok;
	int				i;
	int				t;
	int				e;
	int				r;

	if	( strlen(phrase) == 0 ) return(0);

	if ( (info=get_token_info(tokens_id)) == (token_info_t*) NULL )
		return(0);

	save_line=info->curr_line;
	save_token=info->curr_token;

	t=0;

	tmp=strdup(phrase);

	tok=strtok(tmp, " \t\n");
	for (;;)
	{
		e=0;

		if	( tok == (char*) NULL ) break;

		curr_line=info->curr_line;
		curr_token=info->curr_token;

		if	( (token=get_token_(info)) == (token_t*) NULL )
		{
			e=1;
			break;
		}

		if	( strcasecmp(tok, token->token) == 0 )
		{
			t++;
			tok=strtok(NULL, " \t\n");
			continue;
		}

		e=1;
		break;
	}

	if	( e )
	{
		info->curr_line=save_line;
		info->curr_token=save_token;

		r=0;
	}
	else
	{
		if	( callback != NULL )
		{
			info->curr_line=save_line;
			info->curr_token=save_token;

			for (i=0;i<t;i++)
			{
				curr_line=info->curr_line;
				curr_token=info->curr_token;

				token=get_token_(info);

				callback(curr_line, curr_token, token->ws, token->token, param);
			}
		}

		r=1;
	}

	return(r);
}

char	*get_word(int tokens_id, char *word)
{
	token_info_t	*info;
	token_t			*token;

	if	( (info=get_token_info(tokens_id)) == (token_info_t*) NULL )
		return((char*) NULL);

	if	( (token=get_token_(info)) == (token_t*) NULL )
		return((char*) NULL);

	word[0]='\0';

	(void) strcat(word, token->token);

	for	(;;)
	{
		if	( info->curr_token == 0 ) break;
	
		if	( (token=get_token_(info)) == (token_t*) NULL ) break;

		if	( token->ws != 0 ) break;

		(void) strcat(word, token->token);
	}

	return(word);
}

#ifdef TOKEN_DEBUG
void	dump_tokens(int tokens_id)
{
	token_info_t	*info;
	int				tokens;
	token_t			*token;
	int				i,j,n,m;

	fprintf(stdout, "Dump of tokens for id == %i\n\n", tokens_id);

	if	( (info=get_token_info(tokens_id)) == (token_info_t*) NULL )
	{
		fprintf(stdout, "No tokens with an id of %i !\n", tokens_id);
		return;
	}

	n=get_count(info->tokens);

	fprintf(stdout, "\tThere are %i lines\n\n", n);

	for	(i=0;i<n;i++)
	{
		tokens=(int) get_elem(info->tokens, i);

		m=get_count(tokens);

		fprintf(stdout, "\t\tline: %i, tokens: %i\n", i, m);

		for	(j=0;j<m;j++)
		{
			token=(token_t*) get_elem(tokens, j);

			fprintf(stdout, "\t\t\t[%i,%i]\t(%i) \"%s\"\n",
				i, j, token->ws, token->token);
		}
	}

}
#endif /* TOKEN_DEBUG */
