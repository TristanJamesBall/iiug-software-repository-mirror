#ifndef TOKEN_H
#define TOKEN_H

typedef struct
{
	int		w;			/* word number */
	int		t;			/* word type */
	int		ws;			/* preceding white-space */
	char	*token;		/* the word */
	char	*href;
} token_t;

typedef struct
{
	int		linenum;
	char	*original_line;
	int		num_tokens;
	token_t	**tokens;
	char	*formatted_line;
} tok_line_t;

typedef struct
{
	int	l;
	int t;
} tok_pos_t;

#define TOK_UNKNOWN			0	/* or don't care */
#define TOK_COMMENT			1
#define	TOK_SQL_WORD		2
#define	TOK_SQL_OP			3
#define	TOK_SQL_DATATYPE	4
#define	TOK_VARIABLE		5
#define	TOK_COLLECTION		6
#define	TOK_LIT_STRING		7
#define	TOK_LIT_NUMBER		8
#define	TOK_LIT_DATETIME	9
#define	TOK_LIT_INTERVAL	10
#define	TOK_NUMERIC_DATE	11
#define	TOK_OPT_DIRECTIVE	12
#define	TOK_OPT_COMMENT		13
#define TOK_SPL_WORD		14
#define TOK_XPS_WORD		15

char*		expand_tabs(const char *txt);
void		init_tokens(const char **lines, int nlines);
void		free_tokens(void);
void		tokenize(const char *line, tok_line_t *tok_line);
token_t		*new_token(void);
token_t		*get_token(void);
token_t		*get_token_(void);
tok_pos_t	get_token_pos(void);
void		restore_token_pos(tok_pos_t	token_pos);
void		rewind_token(void);

void		set_curr_token(char *newtxt, int token_type);
void		set_curr_href(
				const int id,
				const char *server,
				const char *database,
				const char *enttype,
				const char *entname,
				const char *title
				);

int		tokencasecmp(const char *txt);
int		tokencmp(const char *txt);
token_t	*get_token_comments(void);
int		token_phrase(const char *phrase, int token_type);

void	set_token_type(int token_type);
void	clear_token_type(void);

extern tok_line_t	**tok_lines;
extern int	tok_cline, tok_ctoken, tok_nlines;

extern token_t	*curr_token;

#endif /* TOKEN_H */

