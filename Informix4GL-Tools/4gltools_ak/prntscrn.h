#include <sqlfm.h>

#define bool	char
#define _ATTRIBUTE	(0x7f00)
#define _CHARACTER	(0x00ff)
#define _GRAPHMODE	(0x0080)

typedef struct window {
    short _cury, curx;
    short _maxy, _maxx;
    short _begy, _begx;
    short _flags;
    bool _clear;
    bool _leave;
    bool _scroll;
    short **_y;
    short *_firstch;
    short *_lastch;
    short _attr;
} WINDOW;

extern _EFwindow *topwin, *botwin, *_Wscreen;
extern WINDOW *_efbigwin;
extern char *GB;

void prntscrn( FILE *fp, WINDOW *win );
