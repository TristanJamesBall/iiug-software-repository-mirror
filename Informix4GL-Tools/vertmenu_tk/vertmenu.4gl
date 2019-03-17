#       vertmenu.4gl - Vertical menu routines
#
#       Marco Greco (marcog@ctonline.it), Catania, Italy
#
#       Initial release: Nov 92
#       Last    release: Dec 96
#       Current release: Dec 02 Tony Kaser (akaser@the-connection.com)
#
#                               NOTICE
#       Permission to use, copy, modify and redistribute this software and
#       its documentation is hereby granted without fee provided that
#
#       - all copies of the software and related documentation contain this
#         notice and authorship information, UNMODIFIED
#
#       - no fee is charged for the physical act of redistributing this
#         software or modified copies thereof
#
#       THE SOFTWARE IS PROVIDED "AS-IS" AND WITHOUT WARRANTY OF ANY KIND,
#       EXPRESS, IMPLIED OR OTHERWISE, INCLUDING WITHOUT LIMITATION, ANY
#       WARRANTY OF MERCHANTABILITY OR FITNESS FOR A PARTICULAR PURPOSE.
#
#       IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, INCIDENTAL,
#       INDIRECT OR CONSEQUENTIAL DAMAGES OF ANY KIND, OR ANY DAMAGES WHATSOEVER
#       RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER OR NOT ADVISED
#       OF THE POSSIBILITY OF DAMAGE, AND ON ANY THEORY OF LIABILITY, ARISING
#       OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
#
#       ALL RISKS CONNECTED TO THE USE OF THIS SOFTWARE OR IMPOSSIBILITY
#       THEREOF LIE SOLELY ON YOU.
#       USE OF THIS SOFTWARE CONSTITUES AGREEMENT WITH THE ABOVE TERMS
#       AND CONDITIONS.
#

DEFINE    firstcol      SMALLINT
DEFINE    firstrow      SMALLINT
DEFINE    maxwidth      SMALLINT
DEFINE    maxlines      SMALLINT
DEFINE    help_msg      SMALLINT
DEFINE    menuRec       ARRAY[500] OF RECORD
  menuText          CHAR(60),
  hotKey            CHAR(1),
  ambigue           INTEGER
END RECORD
DEFINE menuTitle        CHAR(60)
DEFINE selectMsg        CHAR(60)
DEFINE titleX           SMALLINT
DEFINE titleY           SMALLINT
DEFINE displayed        INTEGER
DEFINE dfltItem         INTEGER
DEFINE menuMode         INTEGER
DEFINE hTCP             INTEGER
DEFINE hyperTextStr     CHAR(40)
DEFINE modeHotKey       INTEGER
DEFINE modeHyperText    INTEGER
DEFINE modePlain        INTEGER


##################################################
#  vertical menu initialization
##################################################
FUNCTION mnv_start(mTitle, sMsg, mode)
DEFINE mTitle           CHAR(60)
DEFINE sMsg             CHAR(60)
DEFINE mode             INTEGER
DEFINE i                INTEGER
#    DEFINE hm, c, r  smallint
LET modePlain = 0
LET modeHotKey = 1
LET modeHyperText = 2
LET maxlines=0
LET maxwidth=0
LET firstcol=3
LET firstrow=2
LET menuTitle = mTitle
LET selectMsg = sMsg
LET displayed = FALSE
LET dfltItem = 1
LET hTCP = 1
INITIALIZE hyperTextStr TO NULL

LET menuMode = mode
CASE 
  WHEN menuMode < 0
    LET menuMode = modePlain
  WHEN menuMode > 3
    LET menuMode = modeHyperText
END CASE


FOR i = 1 TO 500
  INITIALIZE menuRec[i].menuText TO NULL
  INITIALIZE menuRec[i].hotKey TO NULL
END FOR

IF LENGTH(menuTitle) > LENGTH(selectMsg)
THEN
  LET maxwidth = LENGTH(menuTitle)
ELSE
  LET maxwidth = LENGTH(selectMsg)
END IF

#    let help_msg=hm

END FUNCTION

################################################
#  insert item in vertical menu
################################################
FUNCTION mnv_opt(menuItem, hotKey)
DEFINE menuItem       CHAR(60)
DEFINE hotKey         CHAR(1)
DEFINE i              SMALLINT

IF maxlines=500
THEN
  RETURN FALSE
END IF

LET maxlines=maxlines+1
LET menuRec[maxlines].menuText=menuItem
LET menuRec[maxlines].hotKey=hotKey
LET menuRec[maxlines].ambigue=FALSE

IF LENGTH(menuItem)>maxwidth
THEN
  LET maxwidth=LENGTH(menuItem)
END IF

IF menuMode = modeHotKey
THEN
  FOR i=1 TO maxlines-1
    IF (menuRec[i].hotKey=hotKey)
    THEN
      LET menuRec[i].ambigue=TRUE
      LET menuRec[maxlines].ambigue=TRUE
    END IF
  END FOR
END IF

LET titleX = ((maxwidth/2) - (LENGTH(menuTitle)/2)) + 3
LET titleY = 1

RETURN maxlines

END FUNCTION

################################################
# Optional function used to set which menu item is the 
# default Item If it is not called the default Item is
# always item 1
#######################################################
FUNCTION mnv_dflt(defaultItem)
DEFINE defaultItem          INTEGER

IF defaultItem <= maxlines
  AND defaultItem > 0
THEN
  LET dfltItem = defaultItem
END IF

RETURN dfltItem
END FUNCTION

################################################
#  menu display & option selection
################################################
FUNCTION mnv_get()
DEFINE i                    SMALLINT 
DEFINE j                    SMALLINT 
DEFINE k                    SMALLINT 
DEFINE l                    SMALLINT
DEFINE linenum              SMALLINT
DEFINE oldline              SMALLINT
DEFINE firstline            SMALLINT
DEFINE pglen                SMALLINT
DEFINE rdwop                SMALLINT
DEFINE getit                INTEGER
DEFINE keyhit               CHAR(1)
DEFINE winSize              INTEGER
DEFINE dispLine             INTEGER
DEFINE sMsgY                SMALLINT
DEFINE sMsgX                SMALLINT
DEFINE ctlB                 CHAR(1)
DEFINE hyperStr             CHAR(41)
DEFINE searchStr            CHAR(40)
DEFINE l_offset             INTEGER
DEFINE maxSearchStr         INTEGER
DEFINE htPromptY            INTEGER
DEFINE htPromptX            INTEGER


LET INT_FLAG=FALSE
LET linenum=dfltItem
LET firstline=0
LET l_offset=2

CASE maxlines
  WHEN 0
    ERROR "No options available, sorry!"
    RETURN ""
  WHEN 1
    RETURN 1
END CASE

IF displayed = FALSE
THEN
  LET displayed = TRUE
  IF menuMode  = modePlain 
  THEN
    LET maxwidth=maxwidth+2
  ELSE
    LET maxwidth=maxwidth+6
  END IF
END IF

CASE
  WHEN firstcol<3
    LET firstcol=3
  WHEN firstcol>80-maxwidth
    LET firstcol=80-maxwidth
END CASE

CASE
  WHEN firstrow<2
    LET firstrow=2
  WHEN firstrow>19
    LET firstrow=19
END CASE

IF (maxlines>20-firstrow)       # WAS 23
THEN
  LET pglen=20-firstrow
ELSE
  LET pglen=maxlines
END IF

IF menuMode = modeHyperText
THEN
  LET pglen = pglen - 2
  LET winSize = pglen + 6
  LET maxSearchStr = maxwidth - 2
  IF maxSearchStr > 40
  THEN
    LET maxSearchStr = 40
  END IF
ELSE
  LET winSize = pglen + 4
END IF

LET sMsgY= winSize
LET sMsgX = 1

OPEN WINDOW mnv_win AT firstrow, firstcol WITH winSize ROWS, maxwidth COLUMNS
      ATTRIBUTE (BORDER, 
                 FORM LINE FIRST, 
                 COMMENT LINE LAST, 
                 PROMPT LINE LAST, 
                 MESSAGE LINE LAST)

LET rdwop=1
LET getit=TRUE

LET titleY = 1

DISPLAY menuTitle CLIPPED AT titleY, titleX ATTRIBUTE (REVERSE)
DISPLAY selectMsg CLIPPED AT sMsgY, sMsgX

LET hyperStr = ' '
IF menuMode   = modeHyperText
THEN
  LET htPromptX = maxwidth/2 - 4
  LET htPromptY = titleY + 1
  DISPLAY " Keyword " AT htPromptY, htPromptX ATTRIBUTE (UNDERLINE)
  LET htPromptY = htPromptY + 1
  FOR j = 2 TO (maxwidth - 1)
    DISPLAY " " AT htPromptY , j ATTRIBUTE (REVERSE)
  END FOR
  LET l_offset = 4
END IF

WHILE getit
  CASE
    WHEN rdwop!=0
      LET l=1 + l_offset
      LET j=firstline+pglen
      IF (j>maxlines)
      THEN
        LET j=maxlines
      END IF
      FOR k=firstline+1 TO j
        LET dispLine = l #+ l_offset
        IF (k!=linenum)
        THEN
          IF menuMode = modeHotKey
          THEN
            DISPLAY " ", menuRec[k].hotKey, " - ", menuRec[k].menuText AT dispLine, 1 ATTRIBUTE (NORMAL)
          ELSE
            DISPLAY " ",  menuRec[k].menuText AT dispLine, 1 ATTRIBUTE (NORMAL)
          END IF
        ELSE
          IF menuMode = modeHotKey
          THEN
            DISPLAY " ", menuRec[k].hotKey, " - ", menuRec[k].menuText AT dispLine, 1 ATTRIBUTE (REVERSE)
          ELSE
            DISPLAY " ", menuRec[k].menuText AT dispLine, 1 ATTRIBUTE (REVERSE)
          END IF
        END IF
        LET l=l+1
      END FOR
      IF (rdwop<0)
      THEN
        LET k = pglen + l_offset
        FOR k=l TO (pglen + l_offset)
          DISPLAY "                                                              " AT k, 1 ATTRIBUTE (NORMAL)
        END FOR
      END IF

    WHEN (oldline!=linenum)
      IF (oldline>0)
      THEN
        LET l=oldline-firstline
        LET dispLine = l + l_offset
        IF menuMode = modeHotKey
        THEN
          DISPLAY " ", menuRec[oldline].hotKey, " - ",  menuRec[oldline].menuText AT dispLine, 1 ATTRIBUTE (NORMAL)
        ELSE
          DISPLAY " ", menuRec[oldline].menuText AT dispLine, 1 ATTRIBUTE (NORMAL)
        END IF
      END IF
      LET l=linenum-firstline
      LET dispLine = l + l_offset
      IF menuMode = modeHotKey
      THEN
        DISPLAY " ", menuRec[linenum].hotKey, " - ",  menuRec[linenum].menuText AT dispLine, 1 ATTRIBUTE (REVERSE)
      ELSE
        DISPLAY " ", menuRec[linenum].menuText AT dispLine, 1 ATTRIBUTE (REVERSE)
      END IF
  END CASE

  LET rdwop=0
  LET oldline=linenum
  LET l=(linenum-firstline) + l_offset
  DISPLAY "" AT l, maxwidth
  LET keyhit=readkey()
  LET i=fgl_lastkey()

  CASE
    WHEN i=fgl_KEYVAL("INTERRUPT") OR i=fgl_KEYVAL("CONTROL-C")
      LET getit=FALSE
      LET linenum = -2
    WHEN i=fgl_KEYVAL("HELP")
      IF (help_msg IS NOT NULL)
      THEN
        CALL showhelp(help_msg)
#
#  a word of caution here:
#  4GL sets a global variable named efcode (which can't be used within
#  4GL code) instead of setting status, the result of this being that the
#  poor programmer has no way of knowing about (or trapping, for that matter)
#  a "missing message" error.
#  To make things worse, on entry menus, inputs, etc copy efcode value into
#  status so that the poor programmer gets a "no help message" error miles
#  away from where the error happened!
#  as a workaround help_ok checks & clears efcode
#
        IF NOT help_ok()
        THEN
          ERROR "Sorry, no help available"
        END IF
      END IF
      LET INT_FLAG=FALSE

    WHEN i=FGL_KEYVAL("CONTROL-B")
      LET getit=FALSE
      LET linenum = -1

    WHEN i=FGL_KEYVAL("CONTROL-I")
      LET getit=FALSE
      LET linenum = -9

    WHEN i=FGL_KEYVAL("ESC")
      LET getit=FALSE
      LET linenum = 0

    WHEN i=13
      LET getit=FALSE

    WHEN i=fgl_KEYVAL("NEXTPAGE")
      CASE
        WHEN (linenum+pglen-1<maxlines)
          LET linenum=linenum+pglen-1
          LET firstline=firstline+pglen-1
          LET rdwop=-1
        WHEN (firstline+pglen-1<maxlines)
          LET linenum=maxlines
          LET firstline=firstline+pglen-1
          LET rdwop=-1
        WHEN (linenum<maxlines)
          LET linenum=maxlines
      END CASE

    WHEN i=fgl_KEYVAL("PREVPAGE")
      CASE
        WHEN (firstline>=pglen-1)
          LET linenum=linenum-pglen+1
          LET firstline=firstline-pglen+1
          LET rdwop=1
        WHEN (firstline>0) AND (linenum>pglen-1)
          LET firstline=0
          LET linenum=linenum-pglen+1
          LET rdwop=-1
        WHEN (firstline>0)
          LET firstline=0
          LET linenum=1
          LET rdwop=-1
        WHEN (linenum>1)
          LET linenum=1
      END CASE

    WHEN i=fgl_KEYVAL("F1")
      CASE
        WHEN (linenum=1)
        WHEN (firstline=0)
          LET linenum=1
        OTHERWISE
          LET linenum=1
          LET firstline=0
          LET rdwop=-1
      END CASE

    WHEN i=fgl_KEYVAL("UP")
      CASE
        WHEN (linenum-firstline>1)
          LET linenum=linenum-1
        WHEN (linenum>1)
          LET rdwop=-1
          LET linenum=linenum-1
          LET firstline=firstline-1
        OTHERWISE
          CASE
            WHEN (linenum>=maxlines)
            WHEN (linenum-firstline<pglen) AND (maxlines-firstline<=pglen)
              LET linenum=maxlines
            OTHERWISE
              LET linenum=maxlines
              LET firstline=linenum-pglen
              LET rdwop=-1
          END CASE
      END CASE

    WHEN i=fgl_KEYVAL("DOWN")
      CASE
        WHEN (linenum>=maxlines)
          CASE
            WHEN (linenum=1)
            WHEN (firstline=0)
              LET linenum=1
            OTHERWISE
              LET linenum=1
              LET firstline=0
              LET rdwop=-1
          END CASE
        WHEN (linenum-firstline<pglen)
          LET linenum=linenum+1
        OTHERWISE
          LET rdwop=-1
          LET linenum=linenum+1
          LET firstline=firstline+1
      END CASE

    WHEN i=fgl_KEYVAL("F4")
      CASE
        WHEN (linenum>=maxlines)
        WHEN (linenum-firstline<pglen) AND (maxlines-firstline<=pglen)
          LET linenum=maxlines
        OTHERWISE
          LET linenum=maxlines
          LET firstline=linenum-pglen
          LET rdwop=-1
      END CASE
    WHEN keyhit IS NULL

    OTHERWISE
      IF menuMode != modePlain
      THEN
        IF menuMode   = modeHyperText
        THEN
          IF i=fgl_KEYVAL("LEFT") OR i=2004 OR i=127
          THEN
            LET hTCP = hTCP - 1
            IF hTCP < 1
            THEN
              LET hTCP = 1
            END IF
            LET hyperTextStr[hTCP] = ' '
          ELSE
#            IF keyhit MATCHES "[A-Za-z0-9 \?\.\*\%`\"]"
            IF keyhit MATCHES "[ -~-]"
            THEN
              LET hyperTextStr[hTCP] = keyHit
              LET hTCP = hTCP + 1
              IF hTCP > maxSearchStr
              THEN
                LET hTCP = maxSearchStr
              END IF
            END IF
          END IF
  
          FOR j = 2 TO (maxwidth - 1)
            DISPLAY " " AT htPromptY , j ATTRIBUTE (REVERSE)
          END FOR
          DISPLAY hyperTextStr CLIPPED AT htPromptY , 2 ATTRIBUTE (REVERSE)
        END IF
  
        LET j=1
        LET i=linenum
        WHILE (j<=maxlines)
          CASE menuMode
            WHEN modeHotKey
              IF (i=maxlines)
              THEN
                LET i=1
              ELSE
                LET i=i+1
              END IF
              LET keyhit=UPSHIFT(keyhit)
              CASE
                WHEN (menuRec[i].hotKey IS NULL)
                WHEN (menuRec[i].hotKey!=keyhit)
                WHEN (menuRec[i].ambigue)
                  LET linenum=i
                  IF (i<firstline) OR (i>firstline+pglen)
                  THEN
                    LET firstline=linenum-1
                    LET rdwop=-1
                  END IF
                  ERROR "Ambigue key hit. Hit <CR> to choose option"
                  EXIT WHILE
                OTHERWISE
                  LET linenum=i
                  LET getit=FALSE
                  EXIT WHILE
              END CASE
            WHEN modeHyperText
              LET hyperStr = hyperTextStr CLIPPED , '*'
              IF menuRec[j].menuText MATCHES hyperStr
              THEN
                LET linenum = j 
                LET rdwop=-1
                IF (linenum < firstline) 
                THEN
                  LET firstline=linenum-1
                ELSE
                  IF (linenum > firstline+pglen )
                  THEN
                    LET firstline = (linenum-pglen)
                  END IF
                END IF
                EXIT WHILE
              END IF
            END CASE
          LET j=j+1
        END WHILE
      END IF
  END CASE
END WHILE

CLOSE WINDOW mnv_win
IF INT_FLAG
THEN
  LET INT_FLAG=FALSE
END IF

RETURN linenum

END FUNCTION
