#
# Filename: bc.4gl
# Desc    : Barcodes on Laser Printers
# SCCS    : @(#) bc.4gl 1.1 96/04/18 15:33:10
# Author  : Ti Lian Hwang (tilh@sin-co.sg.dhl.com)
# Date    : 04 Oct 95
# 
# FUNCTION lj_barcode(xpos,ypos,str,x,y)		
#		draws barcode at (xpos,ypos) with values of str
#               of size x,y (all units in inches from bottom-right)
#
# FUNCTION lj_PrintThis(str)			- internal function
# FUNCTION lj_PutBars(c)				- internal function
# FUNCTION lj_BarChar(mapstring)			- internal function
#
# Amended :
# Initials   Amend date   Version    Description of amendment
#   tilh     04 Oct 95    1.00       initial implementation with 4GL
#                                    from original by Dennis Taylor
#
# The following code produces CODE 39 barcodes on an Postscript. There are
# several different barcode standards, but these days most barcode readers
# will read all the major ones.
#
# In CODE 39, each character consists of 9 bars, 5 of which are black, and
# 4 of which are white (the gaps are considered bars). 3 of the 9 are thick
# bars (thus code 39), and 6 are thin. there is a thin gap between each
# character. every bar code starts and ends with an asterisk, which is
# generally accepted as the delimiter character.
#
# the ratio of thick to thin is supposed to be in the range 2:1 to 3:1. i
# find that 2.5:1 works well.
#

DEFINE atx,aty SMALLINT
DEFINE ysize SMALLINT
DEFINE littlebar SMALLINT
DEFINE bigbar SMALLINT

FUNCTION lj_bc_sccs ()
DEFINE s CHAR(16)
LET s = "@(#)bc.4gl	1.1\t04/18/96"	# sccs
END FUNCTION

FUNCTION lj_barcode(xpos,ypos,str,x,y)
DEFINE str CHAR(64)
DEFINE xpos,ypos,bar_length,x,y SMALLFLOAT
DEFINE i SMALLINT
DEFINE char_length SMALLINT
DEFINE font_size SMALLFLOAT
DEFINE bar_scale SMALLFLOAT

LET littlebar=8 	# these numbers are arbitrary, as long as the ratio
LET bigbar=20		# stays between 2:1 and 3:1

	LET ysize = y * 72.0		# inch to points
	LET font_size = y * 14.4	# 2/10 of height of bar
	LET aty = y * 14.4		# 2/10 of height of bar
	LET atx = 0
	LET char_length = 3 * bigbar + 6 * littlebar

	LET i = LENGTH (str) + 2				# delimiters
	LET bar_length = char_length * i + (i-1) * littlebar	# gap

	LET bar_scale = (72.0 * x) / bar_length
	CALL lj_InitBar(xpos,ypos,x,y,font_size,bar_scale)

	CALL lj_PrintThis(UPSHIFT(str))

	CALL lj_TermBar()
END FUNCTION

#
# given an asciiz string, do what's necessary. tack on delimiter '*'s
#
FUNCTION lj_PrintThis(str)

        DEFINE str CHAR(64)
	DEFINE x SMALLINT

        CALL lj_PutBars('*')   # starting delimiter */
        FOR x=1 TO LENGTH(str)

		CALL lj_PrintChar (atx,str[x,x])
                CALL lj_PutBars(str[x,x])     # do each char */

        END FOR
        CALL lj_PutBars('*')   # ending delimiter */
END FUNCTION

#
# determine the actual thick/thin pattern for the submitted character
#
FUNCTION lj_PutBars(c)
	DEFINE c CHAR
        
	CASE (c)
                WHEN '0'	CALL lj_BarChar("000110100")
                WHEN '1'	CALL lj_BarChar("100100001")
                WHEN '2'	CALL lj_BarChar("001100001")
                WHEN '3'	CALL lj_BarChar("101100000")
                WHEN '4'	CALL lj_BarChar("000110001")
                WHEN '5'	CALL lj_BarChar("100110000")
                WHEN '6'	CALL lj_BarChar("001110000")
                WHEN '7'	CALL lj_BarChar("000100101")
                WHEN '8'	CALL lj_BarChar("100100100")
                WHEN '9'	CALL lj_BarChar("001100100")
                WHEN '-'	CALL lj_BarChar("010000101")
                WHEN '.'	CALL lj_BarChar("110000100")
                WHEN ' '	CALL lj_BarChar("011000100")
                WHEN '+'	CALL lj_BarChar("010001010")
                WHEN '%'	CALL lj_BarChar("000101010")
                WHEN '$'	CALL lj_BarChar("010101000")
                WHEN '/'	CALL lj_BarChar("010100010")
                WHEN 'A'	CALL lj_BarChar("100001001")
                WHEN 'B'	CALL lj_BarChar("001001001")
                WHEN 'C'	CALL lj_BarChar("101001000")
                WHEN 'D'	CALL lj_BarChar("000011001")
                WHEN 'E'	CALL lj_BarChar("100011000")
                WHEN 'F'	CALL lj_BarChar("001011000")
                WHEN 'G'	CALL lj_BarChar("000001101")
                WHEN 'H'	CALL lj_BarChar("100001100")
                WHEN 'I'	CALL lj_BarChar("001001100")
                WHEN 'J'	CALL lj_BarChar("000011100")
                WHEN 'K'	CALL lj_BarChar("100000011")
                WHEN 'L'	CALL lj_BarChar("001000011")
                WHEN 'M'	CALL lj_BarChar("101000010")
                WHEN 'N'	CALL lj_BarChar("000010011")
                WHEN 'O'	CALL lj_BarChar("100010010")
                WHEN 'P'	CALL lj_BarChar("001010010")
                WHEN 'Q'	CALL lj_BarChar("000000111")
                WHEN 'R'	CALL lj_BarChar("100000110")
                WHEN 'S'	CALL lj_BarChar("001000110")
                WHEN 'T'	CALL lj_BarChar("000010110")
                WHEN 'U'	CALL lj_BarChar("110000001")
                WHEN 'V'	CALL lj_BarChar("011000001")
                WHEN 'W'	CALL lj_BarChar("111000000")
                WHEN 'X'	CALL lj_BarChar("010010001")
                WHEN 'Y'	CALL lj_BarChar("110010000")
                WHEN 'Z'	CALL lj_BarChar("011010000")
                OTHERWISE	CALL lj_BarChar("010010100")
        END CASE
END FUNCTION

#
# given the thick/thin map of 9 0's and 1's, order up some rectangles
# of the appropriate sizes and positions
#
FUNCTION lj_BarChar(mapstring)
	DEFINE mapstring CHAR(9)
        DEFINE x,barsize SMALLINT

        FOR x=1 TO 9
                IF (mapstring[x,x]=='0') THEN
                        # thin one */
                        LET barsize=littlebar
                ELSE 
                        # thick one */
                        LET barsize=bigbar
                END IF
                IF x MOD 2 THEN
                        # black bar - draw it
                        CALL lj_DoRectangle(atx,barsize,aty ,ysize)
                ELSE
                        # gap - do nothing 
                END IF
                LET atx = atx + barsize	# move over that much
        END FOR
        LET atx = atx + littlebar       # gap between each bar code character
END FUNCTION
