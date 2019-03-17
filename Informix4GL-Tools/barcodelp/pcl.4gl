#
# Filename: pcl.4gl
# SCCS    : @(#) pcl.4gl 1.2 96/08/01 16:02:41
# Desc    : Routines to print effects on PCL printers
# Version : 1.00
# Author  : Ti Lian Hwang (tilh@sin-co.sg.dhl.com)
# Date    : 04 Oct 95
# 
# FUNCTION lj_init_pr (prtpipestr,fname,papsize)
#				- initialises printer
#				- papsize is 'A4' (dummy at present)
# FUNCTION lj_term_pr ()	- terminates the PCL system
# FUNCTION lj_tray (paper_source)
#				- prints paper from paper_source
# FUNCTION lj_newpage ()	- prints a newpage
# FUNCTION lj_moveto (mode,x,y)	- moves Absolute/Relative to (x,y)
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
#				  measured from bottom left
#				- unless stated
#
# Env Var :
#
# Amended :
# Initials   Amend date   Version    Description of amendment
#   tilh     04 Oct 95    1.00       initial release
# 
DEFINE ytotal SMALLFLOAT	# length of paper
DEFINE x_inch,y_inch SMALLFLOAT
DEFINE filename CHAR(64)
DEFINE line CHAR(256)
DEFINE fmt CHAR(12)
DEFINE vmi SMALLFLOAT
DEFINE pfont,nfont CHAR(32)
DEFINE psize,nsize CHAR(16)

# barcode variables
DEFINE x0,y0 SMALLFLOAT		# top-left corner in decipoints
DEFINE width,height SMALLFLOAT	# barcode size in decipoints
DEFINE fontsize	 SMALLFLOAT	# size of font in points
DEFINE xscale	 SMALLFLOAT	# scaling of barcode units to decipoints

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
LET line = "@(#)pcl.4gl	1.2\t08/01/96"
END FUNCTION

######################################################################
FUNCTION lj_init_pr (prtpipestr,fname,papsize)
######################################################################
DEFINE prtpipestr,fname CHAR(64), papsize CHAR(5)

LET filename = fname
LET vmi = 12		# points

LET ytotal = 11.19 * 720		# A4 paper - 0.5 inch of top margin
LET x_inch = 0
LET y_inch = 0
LET fmt = "<<<<<<<.<<<<"
LET psize = "08V"
LET nsize = "12H"
LET nfont =  ASCII(27),"(s0p0s0b4099t"
LET pfont =  ASCII(27),"(s1p0s0b4101t"

IF LENGTH(prtpipestr) > 0 THEN
	START REPORT lj_prtline TO PIPE prtpipestr
ELSE
	START REPORT lj_prtline TO PRINTER
END IF

IF LENGTH(filename) = 0 THEN
	LET line = ASCII(27), "E"
ELSE
	LET line = ""
END IF

LET line = line CLIPPED, nfont CLIPPED,nsize CLIPPED
OUTPUT TO REPORT lj_prtline (line CLIPPED)

END FUNCTION

######################################################################
FUNCTION lj_tray (paper_source)
######################################################################
DEFINE paper_source CHAR
LET line = ASCII(27),"&l",paper_source,"H"
OUTPUT TO REPORT lj_prtline (line CLIPPED)
END FUNCTION

######################################################################
FUNCTION lj_newpage ()
######################################################################

LET line = ASCII(12)
OUTPUT TO REPORT lj_prtline (line CLIPPED)
END FUNCTION

######################################################################
FUNCTION lj_term_pr ()
######################################################################
LET line = ASCII(27),"E"
OUTPUT TO REPORT lj_prtline (line CLIPPED)
FINISH REPORT lj_prtline
END FUNCTION

######################################################################
FUNCTION lj_moveto (mode,x,y)
######################################################################
DEFINE x,y SMALLFLOAT
DEFINE mode CHAR
DEFINE xc,yc CHAR
DEFINE x_deci, y_deci SMALLINT

CASE mode
WHEN 'A'
	LET x_inch = x 
	LET y_inch = y
	LET xc = ""
	LET yc = ""
WHEN 'R'
	LET x_inch = x_inch + x
	LET y_inch = y_inch + y
	IF x > 0
		THEN LET xc = "+"
		ELSE LET xc = "-"
	END IF
	IF y > 0
		THEN LET yc = "+"
		ELSE LET yc = "-"
	END IF
END CASE

LET x_deci = x_inch * 720
LET y_deci = ytotal - (y_inch * 720)

LET line = ASCII(27),"&a",
	xc CLIPPED,x_deci USING fmt,"h",yc CLIPPED,y_deci USING fmt ,"V"

OUTPUT TO REPORT lj_prtline (line CLIPPED)
END FUNCTION

######################################################################
FUNCTION lj_show_str (str)
######################################################################
DEFINE str CHAR(128)

LET line = str CLIPPED
OUTPUT TO REPORT lj_prtline (line CLIPPED)

END FUNCTION

######################################################################
FUNCTION lj_newline (x)
######################################################################
DEFINE x SMALLFLOAT
DEFINE x_deci SMALLINT

LET x_deci = x * 720
LET x_inch = x
LET y_inch = y_inch + vmi * 10

LET line = ASCII(10),ASCII(27),"&a",x_deci USING fmt,"H"
OUTPUT TO REPORT lj_prtline (line CLIPPED)
END FUNCTION

######################################################################
FUNCTION lj_column (x)
######################################################################
DEFINE x SMALLFLOAT
DEFINE x_deci SMALLINT

LET x_deci = x * 720
LET x_inch = x

LET line = ASCII(27),"&a",x_deci USING fmt,"H"

OUTPUT TO REPORT lj_prtline (line CLIPPED)
END FUNCTION

######################################################################
FUNCTION lj_change_font (font,size)
######################################################################
DEFINE font CHAR(3)
DEFINE size SMALLFLOAT

IF size > 0 THEN 
	CASE font[1,1]
		WHEN 'P'  LET psize = size USING fmt,"V"
		OTHERWISE LET nsize = size USING fmt,"H"
	END CASE
END IF

CASE font
# constant width fonts
WHEN 'B'
	LET line = nfont CLIPPED,nsize CLIPPED,ASCII(27),"(s3B"
WHEN 'I'
	LET line = nfont CLIPPED,nsize CLIPPED,ASCII(27),"(s1S"
WHEN 'BI'
	LET line = nfont CLIPPED,nsize CLIPPED,ASCII(27),"(s1s3B" 
WHEN 'IB'
	LET line = nfont CLIPPED,nsize CLIPPED,ASCII(27),"(s1s3B"

# proportional spacing fonts
WHEN 'P'
	LET line = pfont CLIPPED,psize CLIPPED
WHEN 'PI'
	LET line = pfont CLIPPED,psize CLIPPED,ASCII(27),"(s1S"
WHEN 'PB'
	LET line = pfont CLIPPED,psize CLIPPED,ASCII(27),"(s3B" 
WHEN 'PBI'
	LET line = pfont CLIPPED,psize CLIPPED,ASCII(27),"(s1s3B" 
WHEN 'PIB'
	LET line = pfont CLIPPED,psize CLIPPED,ASCII(27),"(s1s3B" 
# default font
OTHERWISE
	LET line = nfont CLIPPED,nsize CLIPPED
END CASE

OUTPUT TO REPORT lj_prtline (line CLIPPED)
END FUNCTION

######################################################################
FUNCTION lj_box (x,y,xsize,ysize,lwidth,shade)
######################################################################
DEFINE x,y,xsize,ysize,lwidth,shade SMALLFLOAT
DEFINE x_deci,y_deci,ytop SMALLINT

LET lwidth = lwidth * 10

LET ytop = ytotal - ((y + ysize) * 720)
# move to top-left
LET x_deci = x * 720
LET y_deci = ytop
LET line = 
	ASCII(27),"&a",x_deci USING fmt,"h",y_deci USING fmt,"V"

# draw top-left to top-right
LET x_deci = xsize * 720
LET y_deci = lwidth
LET line = line CLIPPED,
	ASCII(27),"*c",x_deci USING fmt,"h",y_deci USING fmt,"v0P"
OUTPUT TO REPORT lj_prtline (line CLIPPED)

# move to top-right
LET x_deci = (x + xsize) * 720 - lwidth
LET y_deci = ytop
LET line = 
	ASCII(27),"&a",x_deci USING fmt,"h",y_deci USING fmt,"V"

# draw top-right to bottom-right
LET x_deci = lwidth
LET y_deci = ysize * 720
LET line = line CLIPPED,
	ASCII(27),"*c",x_deci USING fmt,"h",y_deci USING fmt,"v0P"
OUTPUT TO REPORT lj_prtline (line CLIPPED)

# move to top-left
LET x_deci = x * 720
LET y_deci = ytop
LET line = 
	ASCII(27),"&a",x_deci USING fmt,"h",y_deci USING fmt,"V"

#draw top-left to bottom-left
LET x_deci = lwidth
LET y_deci = ysize * 720
LET line = line CLIPPED,
	ASCII(27),"*c",x_deci USING fmt,"h",y_deci USING fmt,"v0P"
OUTPUT TO REPORT lj_prtline (line CLIPPED)

# move to bottom-left
LET x_deci = x * 720
LET y_deci = ytop + (ysize * 720) - lwidth
LET line = 
	ASCII(27),"&a",x_deci USING fmt,"h",y_deci USING fmt,"V"

#draw bottom-left to bottom-right
LET x_deci = xsize * 720
LET y_deci = lwidth
LET line = line CLIPPED,
	ASCII(27),"*c",x_deci USING fmt,"h",y_deci USING fmt,"v0P"

OUTPUT TO REPORT lj_prtline (line CLIPPED)

IF shade > 0 THEN
	LET x_deci = x * 720
	LET y_deci = ytop
	LET line = 
		ASCII(27),"&a",x_deci USING fmt,"h",y_deci USING fmt,"V"
	LET x_deci = xsize * 720
	LET y_deci = ysize * 720
	LET shade = shade * 100
	LET line = line CLIPPED, ASCII(27),"*c",shade USING fmt,"g",
		x_deci USING fmt,"h",y_deci USING fmt,"v2P"
	OUTPUT TO REPORT lj_prtline (line CLIPPED)
END IF

END FUNCTION

######################################################################
REPORT lj_prtline (str)
######################################################################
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
END IF
	PRINT str CLIPPED;
	LET cnt = cnt + 1
END REPORT

# barcode functions

######################################################################
FUNCTION lj_InitBar (xpos,ypos,x,y,font_size,barscale)
######################################################################
DEFINE xpos,ypos SMALLFLOAT	# in inches, 0,0 is bottom-left
DEFINE x,y SMALLFLOAT		# in inches, size of bar
DEFINE font_size SMALLFLOAT	# in points
DEFINE barscale SMALLFLOAT	# scaling of barcode units to points 

LET width = x * 720
LET height = y * 720
LET x0 = xpos * 720
LET y0 = ytotal - (ypos * 720) - height
LET fontsize = font_size
LET xscale = barscale * 10

# attempt 300 dpi if no 600 dpi
LET line = ASCII(27),"*t300R", ASCII(27),"*t600R"
OUTPUT TO REPORT lj_prtline (line CLIPPED)
END FUNCTION

#
# low-level hp commands to fill rectangles
#
######################################################################
FUNCTION lj_DoRectangle(atx,xsize,aty,ysize)
######################################################################
DEFINE atx,xsize,aty,ysize SMALLINT
DEFINE xabs,yabs SMALLFLOAT

LET xabs = x0 + (atx * xscale)
LET yabs = y0
LET line = ASCII(27),"&a", xabs USING fmt, "h", yabs USING fmt, "V" # position

LET xabs = xsize * xscale
LET yabs = height 
LET line = line CLIPPED,  
	ASCII(27),"*c", xabs USING fmt, "h", yabs USING fmt, "V"	# size
LET line = line CLIPPED,  ASCII(27),"*c0P"				# fill

OUTPUT TO REPORT lj_prtline (line CLIPPED)

END FUNCTION

######################################################################
FUNCTION lj_TermBar()
######################################################################
END FUNCTION

FUNCTION lj_PrintChar(x,c)
DEFINE x SMALLINT		# in barcode units
DEFINE c CHAR

DEFINE xabs,yabs SMALLFLOAT

LET xabs = x0 + x * xscale
LET yabs = y0 + height + (fontsize * 12)

LET line = ASCII(27),"&a",xabs USING fmt,"h",yabs USING fmt ,"V",c
OUTPUT TO REPORT lj_prtline (line CLIPPED)

END FUNCTION
