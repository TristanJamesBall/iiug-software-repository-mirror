/* usr_funcs.c
 * This module contains 'C' functions that are used by Informix-4GL
 * at run-time.  They should work with both RAPID and COMPILED 4GL.
 */

#include <malloc.h>
#include <stdio.h>
#include <string.h>

#define LT_FOUR_ONE		/* Un-comment if running 4GL versions < 4.10 */


/******************************************************************************
* This function prints whatever is on the screen (including windows).         *
******************************************************************************/

#define bool		char
#define CHAR		short
#define _ATTRIBUTE	(0x7f00)
#define _CHARACTER	(0x00ff)
#define _GRAPHMODE	(0x8000)

typedef struct window {
	short	_cury, _curx;
	short	_maxy, _maxx;
	short	_begy, _begx;
	short	_flags;
	bool	_clear;
	bool	_leave;
	bool	_scroll;
	CHAR	**_y;
	short	*_firstch;
	short	*_lastch;
	short	_attr;
} WINDOW;

typedef struct _efwindow {
	struct _efwindow *upper, *lower;
	int *win;
	int *swin;
	char *formname;
	int *winfrm;
	short rows, columns;
	short promptline;
	short msgline;
	short formline;
	short cmtline;
	short flag;
	short forecolor;
	unsigned long ucount;
} _EFwindow;


extern _EFwindow	*topwin, *botwin, *_Wscreen;
extern WINDOW		*_efbigwin;
extern char	*GB;

fgl_prtscr(arg)
int	arg;
{
	register FILE		*fp;
	register _EFwindow	*scr;
	register WINDOW		*win;
	register CHAR		**line, *data;
	register int	y, x;
	register char	c;
	char	*getenv(), *dbprint;

	if ((dbprint = getenv("DBPRINT")) == NULL)
		dbprint = "lp -s";

	if (topwin == _Wscreen)
		/* the user is looking at the "screen" */

		win = (WINDOW * ) _Wscreen->win;
	else {
		/* the user is looking at the one or more "windows" */

		win = _efbigwin;

		for (scr = botwin; scr != (_EFwindow * )0; 
		    scr  = (_EFwindow * )scr->upper) {
			overwrite((WINDOW * ) scr->win, win);
		}
	}

	if ((fp = popen(dbprint, "w")) != (FILE * )0) {
		for (y = 0, line = win->_y; y < win->_maxy; y++, line++) {
			for (x = 0, data = *line; x < win->_maxx; x++, data++) {
				c = (char) *data & _CHARACTER;

				if ((*data & _GRAPHMODE) && *GB) {
					if (c == GB[0])
						c = '+';
					else if (c == GB[1])
						c = '+';
					else if (c == GB[2])
						c = '+';
					else if (c == GB[3])
						c = '+';
					else if (c == GB[4])
						c = '-';
					else if (c == GB[5])
						c = '|';
				}
				(void)fputc(c, fp);
			}
			(void)fputc('\n', fp);
		}
		(void)pclose(fp);
	}
	return 0;
}


/******************************************************************************
* This function waits for a key on the keyboard to be hit and returns an      *
* INTEGER code for that key.                                                  *
******************************************************************************/

extern short	eflastkey;

fgl_getkey(arg)
int	arg;
{
	extern short	_acckey;
	short	keyhit;

	eflastkey = ((keyhit = rgetkey()) == _acckey) ? 2016 : keyhit;
	clrmsg();
	retlong((long) eflastkey);
	return(1);
}


#ifdef LT_FOUR_ONE
/*******************************************************************************
* This function returns the character value of an environment variable.        *
*******************************************************************************/

fgl_getenv(arg)
int	arg;
{
	char	s[33], *getenv();
	register int	i;

	popquote(s, sizeof(s));
	for (i = strlen(s) - 1; i >= 0; i--)
		if (s[i] == ' ')
			s[i] = '\0';
	retquote(getenv(s));
	return(1);
}


/*******************************************************************************
* This function returns an INTEGER code for the last key a user hit before the *
* function was called.                                                         *
*******************************************************************************/

fgl_lastkey(arg)
int	arg;
{
	retlong((long) eflastkey);
	return(1);
}


/******************************************************************************
* This function lets you provide a character string or character variable     *
* which the value obtained by fgl_lastkey() or fgl_getkey() can be compared   *
* against.  (Informix handles F1 through F64, if you have more than 16        *
* function keys in your application then you finish keying them in!)          *
******************************************************************************/

fgl_keyval(arg)
int	arg;
{
	char	s[10];
	register int	i;

	popquote(s, sizeof(s));
	for (i = strlen(s) - 1; i >= 0; i--)
		if (s[i] == ' ')
			s[i] = '\0';
	if (strlen(s) > 1)
		rdownshift(s);

	if (!strcmp(s, "control-a"))
		retlong(1L);
	else if (!strcmp(s, "control-b"))
		retlong(2L);
	else if (!strcmp(s, "control-c"))
		retlong(3L);
	else if (!strcmp(s, "control-d"))
		retlong(4L);
	else if (!strcmp(s, "control-e"))
		retlong(5L);
	else if (!strcmp(s, "control-f"))
		retlong(6L);
	else if (!strcmp(s, "control-g"))
		retlong(7L);
	else if (!strcmp(s, "control-h"))
		retlong(8L);
	else if (!strcmp(s, "control-i"))
		retlong(9L);
	else if (!strcmp(s, "control-j"))
		retlong(10L);
	else if (!strcmp(s, "control-k"))
		retlong(11L);
	else if (!strcmp(s, "control-l"))
		retlong(12L);
	else if (!strcmp(s, "control-m") || !strcmp(s, "return"))
		retlong(13L);
	else if (!strcmp(s, "control-n"))
		retlong(14L);
	else if (!strcmp(s, "control-o"))
		retlong(15L);
	else if (!strcmp(s, "control-p"))
		retlong(16L);
	else if (!strcmp(s, "control-q"))
		retlong(17L);
	else if (!strcmp(s, "control-r"))
		retlong(18L);
	else if (!strcmp(s, "control-s"))
		retlong(19L);
	else if (!strcmp(s, "control-t"))
		retlong(20L);
	else if (!strcmp(s, "control-u"))
		retlong(21L);
	else if (!strcmp(s, "control-v"))
		retlong(22L);
	else if (!strcmp(s, "control-w"))
		retlong(23L);
	else if (!strcmp(s, "control-x"))
		retlong(24L);
	else if (!strcmp(s, "control-y"))
		retlong(25L);
	else if (!strcmp(s, "control-z"))
		retlong(26L);
	else if (!strcmp(s, "esc") || !strcmp(s, "escape"))
		retlong(27L);
	else if (strlen(s) == 1)
		retlong((long) s[0]);
	else if (!strcmp(s, "up"))
		retlong(2000L);
	else if (!strcmp(s, "down"))
		retlong(2001L);
	else if (!strcmp(s, "left"))
		retlong(2002L);
	else if (!strcmp(s, "right"))
		retlong(2003L);
	else if (!strcmp(s, "nextpage"))
		retlong(2005L);
	else if (!strcmp(s, "prevpage"))
		retlong(2006L);
	else if (!strcmp(s, "insert"))
		retlong(2009L);
	else if (!strcmp(s, "delete"))
		retlong(2010L);
	else if (!strcmp(s, "interrupt"))
		retlong(2011L);
	else if (!strcmp(s, "accept"))
		retlong(2016L);
	else if (!strcmp(s, "f1"))
		retlong(3000L);
	else if (!strcmp(s, "f2"))
		retlong(3001L);
	else if (!strcmp(s, "f3"))
		retlong(3002L);
	else if (!strcmp(s, "f4"))
		retlong(3003L);
	else if (!strcmp(s, "f5"))
		retlong(3004L);
	else if (!strcmp(s, "f6"))
		retlong(3005L);
	else if (!strcmp(s, "f7"))
		retlong(3006L);
	else if (!strcmp(s, "f8"))
		retlong(3007L);
	else if (!strcmp(s, "f9"))
		retlong(3008L);
	else if (!strcmp(s, "f10"))
		retlong(3009L);
	else if (!strcmp(s, "f11"))
		retlong(3010L);
	else if (!strcmp(s, "f12"))
		retlong(3011L);
	else if (!strcmp(s, "f13"))
		retlong(3012L);
	else if (!strcmp(s, "f14"))
		retlong(3013L);
	else if (!strcmp(s, "f15"))
		retlong(3014L);
	else if (!strcmp(s, "f16"))
		retlong(3015L);
	else
		retlong(0L);

	return(1);
}
#endif /* LT_FOUR_ONE */


/******************************************************************************
* These four(4) functions handle the dynamic rowid array for all standard     *
* 4GL screens.                                                                *
******************************************************************************/

static long	*ptr;

i_rowid_s(arg)
int	arg;
{
	ptr = (long *)malloc(sizeof(long));
	return(0);

}


r_rowid_s(arg)
int	arg;
{
	int	pos;

	popint(&pos);
	retint(ptr[pos]);
	return(1);
}


s_rowid_s(arg)
int	arg;
{
	int	size;

	popint(&size);
	if ((ptr = (long *)realloc((char *)ptr, (unsigned)(size + 1) * sizeof(long))) != NULL)
		retint(0);
	else
		retint(1);
	return(1);
}


w_rowid_s(arg)
int	arg;
{
	int	pos, value;

	popint(&value);
	popint(&pos);
	ptr[pos] = value;
	return(0);
}


