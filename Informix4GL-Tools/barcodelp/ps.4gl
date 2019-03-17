#
# Filename: ps.4gl
# SCCS    : @(#) ps.4gl 1.1 96/04/18 15:04:58 (C)
# Desc    : Routines to print effects on postscript printers
# Version : 1.00
# Author  : Ti Lian Hwang (tilh@sin-co.sg.dhl.com)
# Date    : 04 Oct 95
# 
# FUNCTION lj_init_pr (prtpipestr,fname,papsize)	
#				- initialise the postscript system
#				  prtpipestr is the command to PIPE to
#                                 fname is the name of a header file
# FUNCTION lj_term_pr ()	- terminates the postscript system
# FUNCTION lj_tray (paper_source)	- selects paper tray (dummy )
# FUNCTION lj_newpage ()	- prints a newpage
# FUNCTION lj_moveto (mode,x,y)	- moves Absolete/Relative to (x,y)
# FUNCTION lj_show_str (str)	- prints str at current position
# FUNCTION lj_column (x)	- moves to x-pos at the same y-pos
# FUNCTION lj_newline (x)	- starts a new line at x-pos
# FUNCTION lj_change_font (font,size) 
#				- changes to a new font of size points
#                               - if size is 0, retain previous size
# FUNCTION lj_box (x,y,xsize,ysize,lwidth,shade)
#                               - draw at (x,y) xsize to right, ysize up
#				- lwidth points thick
#				- shade ranges from 0 to 1 (black)
#
#				- note that all coordinates are in inches
#				- unless stated
#
# Env Var :
#
# Amended :
# Initials   Amend date   Version    Description of amendment
#   tilh     04 Oct 95    1.00       initial release
# 
DEFINE x_inch,y_inch SMALLFLOAT
DEFINE filename CHAR(64)
DEFINE line CHAR(512)
DEFINE fmt CHAR(12)

{
# test routine
MAIN
DEFINE filename CHAR(64)
LET filename = ARG_VAL(1)
CALL init_pr(filename)
CALL moveto ('A',1,9.5)
CALL show_str ("I'am at 1,9.5")
CALL column (4)
CALL show_str ("I'am at 4,9.5")
CALL newline (1)
CALL show_str ("I'am at 1,9.5 one line down")
CALL newline (2)
CALL change_font ('BI',20)
CALL show_str ("I'am at 2,9.5 another line down and italics, size 20")

CALL barcode (1,6.5,"12345",3.0,1.0)

CALL barcode (1,5.5,"ABCDEF",1.0,0.75)

CALL newpage()
CALL term_pr()
END MAIN
}
FUNCTION lj_sccs ()
LET line = "@(#)ps.4gl	1.1\t04/18/96"
END FUNCTION

FUNCTION lj_init_pr (prtpipestr,fname,papsize)
DEFINE prtpipestr,fname CHAR(64), papsize CHAR(5)

LET filename = fname

LET x_inch = 0
LET y_inch = 720
LET fmt = "-<<<<<<.<<<<"
IF LENGTH(prtpipestr) > 0 THEN                  
        START REPORT lj_prtline TO PIPE prtpipestr
ELSE                                            
        START REPORT lj_prtline TO PRINTER        
END IF                                          


END FUNCTION

FUNCTION lj_tray (papersource)
DEFINE papersource CHAR
{
# this may be HP laserjet specific - still needs to remap depending on model !
OUTPUT TO REPORT lj_prtline ("statusdict begin")
LET line = papersource USING "<<", " setpapertray"
OUTPUT TO REPORT lj_prtline (line)
OUTPUT TO REPORT lj_prtline ("end")
}
END FUNCTION

FUNCTION lj_newpage ()
OUTPUT TO REPORT lj_prtline ("showpage")
END FUNCTION

FUNCTION lj_term_pr ()
FINISH REPORT lj_prtline
END FUNCTION

FUNCTION lj_moveto (mode,x,y)
DEFINE x,y SMALLFLOAT
DEFINE mode CHAR

CASE mode
WHEN 'A'
	LET x_inch = x
	LET y_inch = y
WHEN 'R'
	LET x_inch = x_inch + x
	LET y_inch = y_inch + y
END CASE

LET line = x_inch USING fmt," inch ",y_inch USING fmt," inch moveto"
OUTPUT TO REPORT lj_prtline (line)
LET line = "/vpos ",y_inch USING fmt," inch def"
OUTPUT TO REPORT lj_prtline (line)
LET line = "/hpos ",x_inch USING fmt," inch def"
OUTPUT TO REPORT lj_prtline (line)
END FUNCTION

FUNCTION lj_show_str (str)
DEFINE x,y SMALLFLOAT
DEFINE str CHAR(128)
DEFINE i,j SMALLINT

LET line = "("
LET j = 2
FOR i = 1 TO LENGTH(str CLIPPED)
	IF str[i,i] = ")" OR str[i,i] = "(" THEN
		LET line[j,j] = "\\"
		LET j = j + 1
	END IF
	LET line[j,j] = str[i,i]
	LET j = j + 1
END FOR
LET line = line CLIPPED, ") show"
OUTPUT TO REPORT lj_prtline (line)

END FUNCTION

FUNCTION lj_newline (x)
DEFINE x SMALLFLOAT

LET line = "/hpos ",x USING fmt," inch def"
OUTPUT TO REPORT lj_prtline (line)
OUTPUT TO REPORT lj_prtline ("newline")
END FUNCTION

FUNCTION lj_column (x)
DEFINE x SMALLFLOAT

LET line = x USING fmt," inch column"
OUTPUT TO REPORT lj_prtline (line)
END FUNCTION

FUNCTION lj_change_font (font,size)
DEFINE font CHAR(3)
DEFINE size SMALLFLOAT

IF size <> 0 THEN 
	LET line = size USING fmt
	IF font[1,1] = "P" THEN
		LET line = line CLIPPED," pn_scale scalefont setfont"
	ELSE 
		LET line = line CLIPPED," fn_scale scalefont setfont"
	END IF
ELSE
	LET line = " setfont"
END IF
CASE font

# constant width fonts
WHEN 'B'
	LET line = "Bfont ",line CLIPPED
WHEN 'I'
	LET line = "Ifont ",line CLIPPED
WHEN 'BI'
	LET line = "BIfont ",line CLIPPED
WHEN 'IB'
	LET line = "BIfont ",line CLIPPED

# proportional spacing fonts
WHEN 'P'
	LET line = "PNfont ",line CLIPPED
WHEN 'PI'
	LET line = "PIfont ",line CLIPPED
WHEN 'PB'
	LET line = "PBfont ",line CLIPPED
WHEN 'PBI'
	LET line = "PBIfont ",line CLIPPED
WHEN 'PIB'
	LET line = "PBIfont ",line CLIPPED
OTHERWISE
	LET line = "Nfont ",line CLIPPED
END CASE

OUTPUT TO REPORT lj_prtline (line)
END FUNCTION

FUNCTION lj_box (x,y,xsize,ysize,lwidth,shade)
DEFINE x,y,xsize,ysize,lwidth,shade SMALLFLOAT
DEFINE l CHAR(512)

LET line = x USING fmt, " inch ", y using fmt , " inch moveto ",
	xsize USING fmt, " inch 0 rlineto ",
	"0 ",ysize USING fmt, " inch rlineto ",
	-xsize USING fmt, " inch 0 rlineto"
OUTPUT TO REPORT lj_prtline (line)

IF shade >= 0 THEN
	LET shade = 1 - (shade * 0.5)
	LET l = shade USING fmt, " setgray fill 0 setgray"
	OUTPUT TO REPORT lj_prtline (l)
	OUTPUT TO REPORT lj_prtline (line)
END IF

LET line =  "closepath ",lwidth USING fmt," setlinewidth stroke"
OUTPUT TO REPORT lj_prtline (line)

END FUNCTION

REPORT lj_prtline (str)
DEFINE str CHAR(128)
DEFINE cnt SMALLINT
OUTPUT
	TOP MARGIN 0
	BOTTOM MARGIN 0
	LEFT MARGIN 0
	PAGE LENGTH 5
FORMAT
FIRST PAGE HEADER 
LET cnt = 1

ON EVERY ROW

IF cnt = 1 AND LENGTH(filename) > 0 THEN
	PRINT FILE filename
	LET cnt = cnt + 1
END IF
PRINT str CLIPPED
END REPORT
#
# low-level postscript commands to for barcode
#
FUNCTION lj_DoRectangle(atx,xsize,aty,ysize)
	DEFINE atx,xsize,aty,ysize SMALLINT

	LET line = atx USING fmt, aty USING fmt, " moveto"
	OUTPUT TO REPORT lj_prtline (line)

	LET line = xsize USING fmt, " 0 rlineto"
	OUTPUT TO REPORT lj_prtline (line)

	LET line = "0 ", ysize USING fmt, " rlineto"
	OUTPUT TO REPORT lj_prtline (line)

	LET line = -xsize USING fmt, " 0 rlineto"
	OUTPUT TO REPORT lj_prtline (line)

	OUTPUT TO REPORT lj_prtline ("closepath fill")
END FUNCTION

FUNCTION lj_InitBar (xpos,ypos,x,y,font_size,barscale)
DEFINE xpos,ypos,x,y SMALLFLOAT	# in inches
DEFINE font_size SMALLFLOAT	# in points
DEFINE barscale SMALLFLOAT	# scaling of barwidth

	OUTPUT TO REPORT lj_prtline ("gsave")
	LET line = xpos USING fmt," inch ", ypos USING fmt," inch translate"
	OUTPUT TO REPORT lj_prtline (line)

	OUTPUT TO REPORT lj_prtline ("/Helvetica findfont");               
	LET line = "[",font_size/barscale USING fmt, " 0 0 ",
		font_size USING fmt, " 0 0 ] makefont setfont"
	OUTPUT TO REPORT lj_prtline (line)

	LET line = barscale USING fmt, " 1 scale"
	OUTPUT TO REPORT lj_prtline (line)

	OUTPUT TO REPORT lj_prtline ("newpath")
END FUNCTION

FUNCTION lj_TermBar()

	OUTPUT TO REPORT lj_prtline ("grestore")

END FUNCTION

FUNCTION lj_PrintChar(x,c)
DEFINE x SMALLINT
DEFINE c CHAR

	LET line = x, " 0 moveto"
	OUTPUT TO REPORT lj_prtline (line)
	LET line = "(",c, ") show"
	OUTPUT TO REPORT lj_prtline (line)
END FUNCTION
