#include <stdio.h>
#include "prntscrn.h"

typedef enum modes { CHAR, ATTR, GRAPH } modes_t;

void prntscrn( FILE *fp, WINDOW *win )
{
    char c;
    unsigned char attr;
    short **line, *data, cs, as;
    register int x, y;
    modes_t charmode;
    
    for (y = 0, line = win->_y; y < win->_maxy; y++, line++) {
	for (x = 0, data = *line; x < (win->_maxx * 1); x++, data++) {
	    /* Each char is a 4byte word, as follows:
	       Byte 0: NULL
	            1: Character
		    2: 0x7F Indicates attribute 1/2 word
		    3: 0x80 if Character is a graphic character.
	    */
	    cs = *data;
	    data++;
	    as = *data;

	    c = (char)cs & _CHARACTER;
	    attr = (char)as & _CHARACTER;
	    if (attr == _GRAPHMODE) {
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
	    (void)fputc( c, fp);
	}
	(void)fputc( '\n', fp);
    }
}
