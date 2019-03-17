#
# Filename: barcode25.4gl
# Desc    : Barcodes on Laser Printers
# Date    : 15 Jul 2000
# Author  : Adecuaciones de Fernando Ortiz
#	    del programa original para barras 3 de 9 de
#	    Ti Lian Hwang (tilh@sin-co.sg.dhl.com)
# 
# FUNCTION lj_barcode_25(xpos,ypos,str,x,y)		
#		draws barcode at (xpos,ypos) with values of str
#               of size x,y (all units in inches from bottom-right)
#
# The following code produces CODE I25 barcodes on an PCL. There are
# several different barcode standards, but these days most barcode readers
# will read all the major ones.
#
# I modified the original program of Ti Lian to make a string of all the 
# escape sequences to build the barcode. That was much easier for me
# to use in the report.
#
# PAGE HEADER
#       PRINT g_esc, "&a0r0C"		# Go to very top of the page
#       PRINT ....
#
# ....
#
# PAGE TRAILER
#       LET w_refe = m_fech USING "ddmmyyyy", r.viaj USING "&&&&" # or whatever
#       LET w_barra = lj_barcode_25(4.3, 0.9, w_refe, 3.5, 0.8)
#       PRINT w_barra CLIPPED, ascii(12)		# Form feed
#

DEFINE atx,aty SMALLINT
DEFINE ysize SMALLINT
DEFINE littlebar SMALLINT
DEFINE bigbar SMALLINT

DEFINE even_odd SMALLINT

DEFINE ytotal SMALLFLOAT	# length of paper
DEFINE x_inch,y_inch SMALLFLOAT
DEFINE line CHAR(256)
DEFINE fmt CHAR(12)
DEFINE vmi SMALLFLOAT

# barcode variables
DEFINE x0,y0 SMALLFLOAT		# top-left corner in decipoints
DEFINE width,height SMALLFLOAT	# barcode size in decipoints
DEFINE fontsize	 SMALLFLOAT	# size of font in points
DEFINE xscale	 SMALLFLOAT	# scaling of barcode units to decipoints

############################################################################
FUNCTION lj_barcode_25(xpos,ypos,str,x,y)
############################################################################
DEFINE str CHAR(64)
DEFINE xpos,ypos,bar_length,x,y SMALLFLOAT
DEFINE i SMALLINT
DEFINE largo_car SMALLINT
DEFINE font_size SMALLFLOAT
DEFINE bar_scale SMALLFLOAT
DEFINE w_rollo CHAR(4096)

LET vmi = 12		# points
LET ytotal = 11.00 * 720		# inches by points per inch
LET x_inch = 0
LET y_inch = 0
LET fmt = "<<<<<<<.<<<<"

LET littlebar=8 	# these numbers are arbitrary, as long as the ratio
LET bigbar=20		# stays between 2:1 and 3:1

	LET ysize = y * 72.0		# inch to points
	LET font_size = y * 14.4	# 2/10 of height of bar
	LET aty = y * 14.4		# 2/10 of height of bar
	LET atx = 0
	LET largo_car = 2 * bigbar + 3 * littlebar

	LET i = LENGTH (str)
	LET bar_length = largo_car * i + 6 * littlebar +
					 1 * bigbar        # delimiter

	LET bar_scale = (72.0 * x) / bar_length
	LET w_rollo = ""
	LET w_rollo = w_rollo CLIPPED, 
		      lj_InitBar_25(xpos,ypos,x,y,font_size,bar_scale)
	LET w_rollo = w_rollo CLIPPED, lj_PrintThis_25(UPSHIFT(str))
	RETURN w_rollo CLIPPED
END FUNCTION

#
# given an asciiz string, do what's necessary. tack on delimiter '*'s
#
FUNCTION lj_PrintThis_25(str)

        DEFINE str CHAR(64),
	       w_rollo CHAR(4096)
	DEFINE x SMALLINT

	LET even_odd = TRUE  # start in black
        LET w_rollo = lj_PutBars_25('(')   # starting delimiter */
        FOR x=1 TO LENGTH(str) STEP 2

                LET w_rollo = w_rollo CLIPPED, lj_PutBars_25(str[x,x + 1])     
						      # do each double-char */

        END FOR
        LET w_rollo = w_rollo CLIPPED, lj_PutBars_25(')') # ending delimiter */
	RETURN w_rollo CLIPPED
END FUNCTION

#
# determine the actual thick/thin pattern for the submitted character
#
FUNCTION lj_PutBars_25(c)
	DEFINE c CHAR(2),
	       t1, t2 CHAR(5),
	       t CHAR(10),
	       w_rollo CHAR(256)
        
CASE (c)
    WHEN '('	
	LET w_rollo = lj_BarChar_25("0000")
    WHEN ')'	
	LET w_rollo = lj_BarChar_25("100")
    OTHERWISE
	LET t1 = lj_checa_char_25(c[1,1])
	LET t2 = lj_checa_char_25(c[2,2])
	LET t = t1[1,1], t2[1,1],
	        t1[2,2], t2[2,2],
	        t1[3,3], t2[3,3],
	        t1[4,4], t2[4,4],
	        t1[5,5], t2[5,5]
        LET w_rollo = lj_BarChar_25(t)
END CASE
RETURN w_rollo CLIPPED
END FUNCTION

FUNCTION lj_checa_char_25(c)
DEFINE c CHAR,
       t CHAR(5)

CASE (c)
    WHEN '1'	LET t = "10001"
    WHEN '2'	LET t = "01001"
    WHEN '3'	LET t = "11000"
    WHEN '4'	LET t = "00101"
    WHEN '5'	LET t = "10100"
    WHEN '6'	LET t = "01100"
    WHEN '7'	LET t = "00011"
    WHEN '8'	LET t = "10010"
    WHEN '9'	LET t = "01010"
    WHEN '0'	LET t = "00110"
END CASE
RETURN t
END FUNCTION

#
# given the thick/thin map of 9 0's and 1's, order up some rectangles
# of the appropriate sizes and positions
#
FUNCTION lj_BarChar_25(mapstring)
	DEFINE mapstring CHAR(10)
        DEFINE x,barsize SMALLINT
	DEFINE w_rollo CHAR(512)

	LET w_rollo = ""
        FOR x=1 TO length(mapstring)
                IF (mapstring[x,x]=='0') THEN
                        # thin one */
                        LET barsize=littlebar
                ELSE 
                        # thick one */
                        LET barsize=bigbar
                END IF
                IF even_odd THEN
                        # black bar - draw it
			LET even_odd = FALSE
                        LET w_rollo = w_rollo CLIPPED,
				      lj_DoRectangle_25(atx,barsize,aty ,ysize)
                ELSE
                        # gap - do nothing 
			LET even_odd = TRUE
                END IF
                LET atx = atx + barsize	# move over that much
        END FOR
	RETURN w_rollo
END FUNCTION

######################################################################
FUNCTION lj_InitBar_25 (xpos,ypos,x,y,font_size,barscale)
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
RETURN line CLIPPED
END FUNCTION

#
# low-level hp commands to fill rectangles
#
######################################################################
FUNCTION lj_DoRectangle_25(atx,xsize,aty,ysize)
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

RETURN line CLIPPED

END FUNCTION
