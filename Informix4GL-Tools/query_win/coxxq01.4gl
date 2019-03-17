###############################################################################
#                             CONDITIONS OF USE                               #
#                                                                             #
#                  Copyright Quanta Software Ltd 1994                         #
#                            500 Queen Street                                 #
#                            Auckland, New Zealand                            #
#                            Ph. +64-9 377-4473                               #
#                                                                             #
# This software is offered as-is, no warranty etc etc. If you decide to use   #
# this software I would appreciate it if you:                                 #
#                                                                             #
# 1. Told me who you are and where you work, either email to                  #
#    kerry@kcbbs.gen.nz or (if bounced) to 30 Frangipani Ave, Manurewa,       #
#    Auckland, New Zealand. I just want to know if this is being used!        #
#    You could even phone me c/- +64-9 2666-011                               #
#                                                                             #
# 2. You leave all comments, from this "CONDITIONS OF USE" down to the        #
#    "#END COMMENTS" marker, intact.                                          #
#                                                                             #
# 3. You don't try to sell it to anybody (but sure - use it in your           #
#    applications!)                                                           #
#                                                                             #
# 4. Offer me a well-paid senior programmer type role. ;-)                    #
#                                                                             #
###############################################################################

{******************************************************************************
*    Filename     :   coxxq01.4gl                                             *
*    System       :   Eunice 4GL - Common Module                              *
*    Purpose      :   Quick and dirty QBE selection window                    *
*    Returns      :   key value                                               *
*    Author       :   Kerry Sainsbury                                         *
*    Date Written :   12 August 1993                                          *
*    Last Change  :                                                           *
*                                                                             *
* 21/10/93 Kerry S  - Major changes to the front end                          *
*                   - Cleaning up Temp String Storage bug.                    *
* 22/10/93 Kerry S  - Cope with cancelling from QBE window if keycnt > 1      *
* 28/10/93 Kerry S  - Fields in "Query" QBE window now right-justified        *
* 29/10/93 Kerry S  - AS flag was not working                                 *
*                   - Null flag meant "Line" prompt did not display           *
* 12/11/93 Kerry S  - Large headings causing routine to fall over             *
* 12/11/93 Kerry S  - Stick "Nothing to list" message in a window             *
* 16/11/93 Kerry S  - If > 5 keys would not open correct form                 *
* 01/12/93 Kerry S  - Problems with numeric columns, and their headings       *
* 07/12/93 Kerry S  - Catch user's attempts to use wildcards in numeric fields*
* 07/12/93 Kerry S  - Cope with any error with QDsystem_error                 *
* 13/12/93 Kerry S  - Cope with headings of up to 80 characters (but only     *
*                     display first 30 characters)                            *
* 26/04/94 Kerry S  - Found the -4518 (Temp String Space) bug. Informix bug!  *
*                                                                             *
*******************************************************************************}

#!query_window(select_statement, headings, keycnt, flags)
#!        - select_statement : display columns need {[k]size} parameter
#!              eg: SELECT pmprodno{k15}, pmdesc{40}, smohdqty{8.2} etc
#!                  would specify that pmprodno is 15 characters wide,
#!                  pmdesc is 40 characters wide, and smohdqty is a numeric
#!                  field 8 characters wide with 2 figures after the
#!                  decimal points.
#!                 - A "k" after the "{" indicates the field can be queryed
#!                   under the "Query" menu option
#!        - headings : headings for the SELECTed columns (eg:Code, Description)
#!        - keycnt   : this number of columns which are keys
#!                        (the first <keycnt> columns are returned to
#!                         the calling function)
#!        - flags. User selection options, delimited by colons.
#!          "AS" - Automatically select if only one option to choose.
#!          "NS" - No line selection available.
#!          "FQ" - Force QBE before bringing up selection window
#!          "NQ" - No "Query" option on ring menu
#!
#END COMMENTS
#-------------
 
DATABASE eunice
DEFINE   m_lpp           SMALLINT,  # Number of lines per page
         m_bell          CHAR(1), # For ASCII(7)
         ma_desclen      ARRAY[10] OF DECIMAL(3,1), # Length of display field
         ma_number       ARRAY[10] OF SMALLINT,     # Is field a number ?
         ma_key          ARRAY[10] OF SMALLINT,     # Is field a key for QBE?
         ma_head         ARRAY[10] OF CHAR(30),     # Heading text
         ma_desc         ARRAY[10] OF CHAR(80),     # Data from current row
         ma_column       ARRAY[10] OF CHAR(20),     # Columns name
         m_select        CHAR(400),                 # Hold SQL SELECT string 
         m_change_text   CHAR(400),
         m_eighty_spaces CHAR(80),
         m_using         CHAR(20)   # For formatting numerics

FUNCTION query_any(l_table, l_keycolumn, l_desccolumn, # Easy frontend
                   l_keyname, l_heading,l_where, l_old)
DEFINE   l_table        LIKE systables.tabname,
         l_keycolumn    LIKE syscolumns.colname,
         l_desccolumn   LIKE syscolumns.colname,
         l_keyname      LIKE syscolumns.colname,
         l_heading      LIKE syscolumns.colname,
         l_where        CHAR(100),
         l_old          CHAR(80),
         l_flags        CHAR(20),
         l_key          CHAR(80),
         l_keylen       SMALLINT,
         l_desclen      SMALLINT,
         l_text         CHAR(200),
         l_head         CHAR(80),
         l_nrows        SMALLINT

   WHENEVER ANY ERROR CALL QDsystem_error
   IF l_where IS NULL THEN
      LET l_where = "1=1"
   END IF
   LET l_keylen  = QDgetcollen(l_table, l_keycolumn) # Get size of columns
   LET l_desclen = QDgetcollen(l_table, l_desccolumn)

   LET l_text =  # Build a SELECT string
 "SELECT ",l_keycolumn CLIPPED,"{k",l_keylen,"}, ", # in a format suitable
          l_desccolumn CLIPPED,"{",l_desclen,"}", # for query_window()
  " FROM ",l_table CLIPPED,
 " WHERE ",l_where CLIPPED,
" ORDER BY ",l_keycolumn CLIPPED

   LET l_head = l_keyname CLIPPED,",",l_heading CLIPPED

# Force QBE box if more than 50 rows in the table...

   SELECT nrows
     INTO l_nrows
     FROM systables
    WHERE tabname = l_table

   IF l_nrows > 50 THEN              # If more than 50 rows in table
      LET l_flags = "FQ"
   ELSE
      LET l_flags = ""
   END IF

   LET l_key = query_window(l_text, l_head, 1, l_flags) # Do it!

   IF l_key IS NULL THEN
      LET l_key = l_old
   END IF
   RETURN l_key
END FUNCTION


FUNCTION query_window(l_select, l_heading, l_keycnt, l_flags)
DEFINE   l_select        CHAR(400),
         l_heading       CHAR(100),
         l_keycnt        SMALLINT,
         l_flags         CHAR(20),

         l_desccolumn    CHAR(20),

         l_text          CHAR(400),
         l_fixwhere      CHAR(400),
         l_desc          CHAR(80),
         l_desclen       SMALLINT,
         l_wcol          SMALLINT,
         l_depth         SMALLINT,         
         l_width         SMALLINT,
         l_page          SMALLINT

# Setup global variables...

   WHENEVER ANY ERROR CALL QDsystem_error
   LET m_select = l_select
   LET m_lpp = 9       # There are 9 lines per page...
   LET m_bell = ASCII(7)
   LET m_using = "--------------------"
   LET m_eighty_spaces =  # Do not replace with "80 SPACES"
"                                                                                "

    IF l_flags IS NULL THEN
       LET l_flags = "|"
    END IF

# Extract options from l_desccolumn, and work out how wide the
# description field will be...

   LET l_desclen = QDget_desc_sizes()
   LET l_select = m_select      # Store our cleaned up SQL string for later
   LET l_heading = QDformat_heading(l_heading)

# Force QBE box ?

   IF l_flags MATCHES "*FQ*"          # If Force-Query flag turned on...
   THEN
      LET l_text = QDqbewindow()
      IF check_del("Query cancelled") THEN
         CASE
         WHEN l_keycnt = 0
            RETURN 
         WHEN l_keycnt = 1
            RETURN ""
         WHEN l_keycnt = 2
            RETURN "",""
         WHEN l_keycnt = 3
            RETURN "","",""
         WHEN l_keycnt = 4
            RETURN "","","",""
         WHEN l_keycnt = 5
            RETURN "","","","",""
         WHEN l_keycnt = 6
            RETURN "","","","","",""
         WHEN l_keycnt = 7
            RETURN "","","","","","",""
         WHEN l_keycnt = 8
            RETURN "","","","","","","",""
         WHEN l_keycnt = 9
            RETURN "","","","","","","","",""
         WHEN l_keycnt = 10
            RETURN "","","","","","","","","",""
         END CASE
      END IF
   ELSE 
      LET l_text = "1=1"
   END IF

   LET l_fixwhere = " WHERE ",l_text CLIPPED," AND "
   LET m_change_text = l_select
   CALL QDchange_text("WHERE", l_fixwhere)
   LET m_select = m_change_text

   IF m_change_text = l_select THEN      # Check for WHERE clause
      LET m_select = 
      "SYSTEM ERROR!<",
      "SELECT string passed to query_window() did not contain a WHERE clause. ",
      "Advise your support company of this error!"
      CALL message_prompt(m_select, "")
      CASE
      WHEN l_keycnt = 0
         RETURN 
      WHEN l_keycnt = 1
         RETURN ""
      WHEN l_keycnt = 2
         RETURN "",""
      WHEN l_keycnt = 3
         RETURN "","",""
      WHEN l_keycnt = 4
         RETURN "","","",""
      WHEN l_keycnt = 5
         RETURN "","","","",""
      WHEN l_keycnt = 6
         RETURN "","","","","",""
      WHEN l_keycnt = 7
         RETURN "","","","","","",""
      WHEN l_keycnt = 8
         RETURN "","","","","","","",""
      WHEN l_keycnt = 9
         RETURN "","","","","","","","",""
      WHEN l_keycnt = 10
         RETURN "","","","","","","","","",""
      END CASE
   END IF

   CALL QDbuild_cursor()

# If there's only one record, then don't bother with the selection window...
   
   IF l_flags MATCHES "*AS*" THEN    # If Auto-Select flag is on, then check
      CALL QDchoice(1, 2,FALSE)      # if more than one record.
      IF ma_desc[1] IS NULL THEN     # No? Then just select the first record
         CALL QDchoice(1, 1,FALSE)
      ELSE
         CALL QDclear_desc()
      END IF
   ELSE
      CALL QDclear_desc()
   END IF

   IF ma_desc[1] IS NULL THEN

      IF l_desclen + 2 > 78 THEN     # Truncate long descriptive fields
         LET l_desclen = 78 - 2
      END IF

      LET l_width = l_desclen + 2

      IF l_width < 42 THEN    # This stops an "invalid opcode" error in
         LET l_width = 42     # Informix 4.1 if the Menu list does not
      END IF                  # all fit inside the window.

      IF l_width > 76 THEN    # This keeps the window small enough to
         LET l_width = 76     # fit on the screen!
      END IF
      LET l_depth = 6 + m_lpp

# Open scrolly selection window...

      LET l_wcol = (80 - l_width) / 2
      OPEN WINDOW qdwin AT 6, l_wcol
      WITH l_depth ROWS, l_width COLUMNS
      ATTRIBUTE(BORDER, CYAN, MESSAGE LINE LAST)

      LET l_wcol = 3
      IF l_desclen THEN
         DISPLAY l_heading AT 4, l_wcol ATTRIBUTE(DIM)
      END IF

      IF l_flags NOT MATCHES "*NS*" THEN
         MESSAGE "Enter Line No." ATTRIBUTE (REVERSE)
      END IF

      IF QDshow_page(1, l_desclen) THEN
         LET l_page = 1

         MENU "SELECT"

         BEFORE MENU
            IF l_flags MATCHES "*NQ*" THEN    # If No Query flag is on
               HIDE OPTION "Query"            # then turn off "Query" option
            END IF
            IF l_flags MATCHES "*NS*" THEN    # If No selection flag is on
               HIDE OPTION "1"          # then turn off line selection!
               HIDE OPTION "2"
               HIDE OPTION "3"
               HIDE OPTION "4"
               HIDE OPTION "5"
               HIDE OPTION "6"
               HIDE OPTION "7"
               HIDE OPTION "8"
               HIDE OPTION "9"
            END IF

         COMMAND "Query" "Find a match based on partial information"
            IF l_flags NOT MATCHES "*NS*" THEN
               MESSAGE "Enter Line No." ATTRIBUTE (REVERSE)
            END IF
            LET l_text = QDqbewindow()
            IF NOT check_del("Query cancelled") THEN
               LET l_fixwhere = " WHERE ",l_text CLIPPED," AND "
               LET m_change_text = l_select
               CALL QDchange_text("WHERE", l_fixwhere)
               LET m_select = m_change_text
               CALL QDbuild_cursor()
               LET l_page = 1
               IF NOT QDshow_page(l_page, l_desclen) THEN
                  CALL QDblank_window(1)
                  CALL message_prompt("No details to display","")
               END IF
               MESSAGE "Enter Line No." ATTRIBUTE (REVERSE)
            END IF

         COMMAND "Next" "Display next page"
            IF l_flags NOT MATCHES "*NS*" THEN
               MESSAGE "Enter Line No." ATTRIBUTE (REVERSE)
            END IF
            CALL QDnext_page(l_page, l_desclen) 
            RETURNING l_page

         COMMAND "Previous" "Display previous page"
            IF l_flags NOT MATCHES "*NS*" THEN
               MESSAGE "Enter Line No." ATTRIBUTE (REVERSE)
            END IF
            CALL QDprev_page(l_page, l_desclen) 
            RETURNING l_page

         COMMAND "Exit" "Exit selection window"
            CALL QDclear_desc()
            EXIT MENU

         COMMAND KEY (F3)     # Next Page
            IF l_flags NOT MATCHES "*NS*" THEN
               MESSAGE "Enter Line No." ATTRIBUTE (REVERSE)
            END IF
            CALL QDnext_page(l_page, l_desclen) 
            RETURNING l_page

         COMMAND KEY (F4)     # Prev Page
            IF l_flags NOT MATCHES "*NS*" THEN
               MESSAGE "Enter Line No." ATTRIBUTE (REVERSE)
            END IF
            CALL QDprev_page(l_page, l_desclen) 
            RETURNING l_page

         COMMAND KEY ("1")
            CALL QDchoice(l_page, 1, TRUE)
            IF ma_desc[1] IS NOT NULL THEN EXIT MENU END IF

         COMMAND KEY ("2")
            CALL QDchoice(l_page, 2, TRUE)
            IF ma_desc[1] IS NOT NULL THEN EXIT MENU END IF

         COMMAND KEY ("3")
            CALL QDchoice(l_page, 3, TRUE)
            IF ma_desc[1] IS NOT NULL THEN EXIT MENU END IF

         COMMAND KEY ("4")
            CALL QDchoice(l_page, 4, TRUE)
            IF ma_desc[1] IS NOT NULL THEN EXIT MENU END IF

         COMMAND KEY ("5")
            CALL QDchoice(l_page, 5, TRUE)
            IF ma_desc[1] IS NOT NULL THEN EXIT MENU END IF

         COMMAND KEY ("6")
            CALL QDchoice(l_page, 6, TRUE)
            IF ma_desc[1] IS NOT NULL THEN EXIT MENU END IF

         COMMAND KEY ("7")
            CALL QDchoice(l_page, 7, TRUE)
            IF ma_desc[1] IS NOT NULL THEN EXIT MENU END IF

         COMMAND KEY ("8")
            CALL QDchoice(l_page, 8, TRUE)
            IF ma_desc[1] IS NOT NULL THEN EXIT MENU END IF

         COMMAND KEY ("9")
            CALL QDchoice(l_page, 9, TRUE)
            IF ma_desc[1] IS NOT NULL THEN EXIT MENU END IF

         END MENU
      ELSE
         CALL message_prompt("No details to display","")
      END IF
      
      CLOSE WINDOW qdwin
   END IF

   IF check_del("") THEN
      MESSAGE m_bell,"Query cancelled" ATTRIBUTE(REVERSE)
   END IF

   CASE
   WHEN l_keycnt = 0
      RETURN
   WHEN l_keycnt = 1 
      RETURN ma_desc[1]
   WHEN l_keycnt = 2 
      RETURN ma_desc[1], ma_desc[2]
   WHEN l_keycnt = 3 
      RETURN ma_desc[1], ma_desc[2], ma_desc[3]
   WHEN l_keycnt = 4 
      RETURN ma_desc[1], ma_desc[2], ma_desc[3], ma_desc[4]
   WHEN l_keycnt = 5 
      RETURN ma_desc[1], ma_desc[2], ma_desc[3], ma_desc[4], ma_desc[5]
   WHEN l_keycnt = 6 
      RETURN ma_desc[1], ma_desc[2], ma_desc[3], ma_desc[4], ma_desc[5],
             ma_desc[6]
   WHEN l_keycnt = 7 
      RETURN ma_desc[1], ma_desc[2], ma_desc[3], ma_desc[4], ma_desc[5],
             ma_desc[6], ma_desc[7]
   WHEN l_keycnt = 8 
      RETURN ma_desc[1], ma_desc[2], ma_desc[3], ma_desc[4], ma_desc[5],
             ma_desc[6], ma_desc[7], ma_desc[8]
   WHEN l_keycnt = 9 
      RETURN ma_desc[1], ma_desc[2], ma_desc[3], ma_desc[4], ma_desc[5],
             ma_desc[6], ma_desc[7], ma_desc[8], ma_desc[9]
   WHEN l_keycnt = 10 
      RETURN ma_desc[1], ma_desc[2], ma_desc[3], ma_desc[4], ma_desc[5],
             ma_desc[6], ma_desc[7], ma_desc[8], ma_desc[9], ma_desc[10]
   OTHERWISE
   END CASE
END FUNCTION


FUNCTION QDbuild_cursor() # Builds the cursor, based on m_select string

   MESSAGE "Building list..."

   PREPARE qdprep FROM m_select
   DECLARE qdcurs SCROLL CURSOR FOR qdprep
   OPEN qdcurs
   MESSAGE ""
END FUNCTION


# This function scans thru the SELECT string looking for directives (ie {k5})
# and throws the various bits of information into misc arrays for later use.
#
# Also strips the directive text out of the SELECT string so that it makes
# sense to Informix-SQL
FUNCTION QDget_desc_sizes() 
DEFINE   l_thiscol       LIKE syscolumns.colname,
         l_desclen       SMALLINT,
         l_lth           SMALLINT,
         l_cnt           SMALLINT,  # Count of descriptions
         i, j            SMALLINT

   FOR i = 1 TO 10              # Clean out description length array
      LET ma_desclen[i]=0
      LET ma_number[i]=0
      LET ma_key[i]=0
   END FOR

   LET l_cnt = 1
   LET l_lth = LENGTH(m_select)
   FOR i = 1 TO l_lth          # Scan through desccolumn string  
      CASE
      WHEN m_select[i]="{" # Hit a definition
         FOR j = i-1 TO 1 STEP -1      # Try to work out the name of the column
            IF m_select[j]=" " THEN
               LET j = j + 1
               EXIT FOR
            END IF
         END FOR

         LET ma_column[l_cnt]=m_select[j, i-1]

         FOR j = i+1 TO l_lth # Look for column sizes
            CASE
            WHEN m_select[j]="k"      # It's a QBE key column
               LET ma_key[l_cnt]=TRUE # so remember to display it in the
               LET m_select[j]=" "    # "Query" ring menu
            WHEN m_select[j]="}"      # End of column size definition
               LET ma_desclen[l_cnt] = m_select[i+1,j-1]
               FOR i = i TO j
                  IF m_select[i]="." THEN        # Look for a decimal point
                     LET ma_number[l_cnt] = TRUE # Hey - it's a number
                  END IF
                  LET m_select[i]=" "
               END FOR
               LET i = j
               LET l_cnt = l_cnt + 1
               EXIT FOR
            OTHERWISE
            END CASE
         END FOR  
      OTHERWISE
      END CASE
   END FOR 

# Work out total size of all descriptions bolted together...

   LET l_desclen = 0
   FOR i = 1 TO l_cnt
      LET l_desclen = l_desclen+ma_desclen[i]
      LET l_lth = ma_desclen[i]         # Check for numeric with decimal places
      IF l_lth != ma_desclen[i] THEN    # If found, then add one to account
         LET l_desclen = l_desclen + 1  # for the decimal place marker
      END IF
      IF l_desclen > 76 THEN
         LET ma_desclen[i] = ma_desclen[i] - (l_desclen - 76)
         LET l_desclen = 76
      END IF      
   END FOR
   LET l_desclen = l_desclen + l_cnt - 1

   RETURN l_desclen
END FUNCTION


FUNCTION QDformat_heading(l_heading)
DEFINE   l_heading            CHAR(100),
         l_desc               CHAR(80),
         l_cnt                SMALLINT,
         l_lth                SMALLINT,
         i                    SMALLINT,
         l_s                  SMALLINT,
         l_e                  SMALLINT,
         l_this_name          CHAR(80),
         l_rounded_desclen    SMALLINT

# First work out what headings we've got...

   LET l_desc = m_eighty_spaces
   LET l_cnt = 1
   LET l_lth = LENGTH(l_heading)
   FOR i = 1 TO l_lth 
      IF l_heading[i] = "," THEN
         LET ma_head[l_cnt] = l_this_name
         LET l_cnt = l_cnt + 1
         LET l_this_name = ""
      ELSE
         LET l_this_name = l_this_name CLIPPED, l_heading[i]
      END IF
   END FOR
   LET ma_head[l_cnt] = l_this_name CLIPPED

# Build up description line...
   LET l_e = -1
   FOR i = 1 TO l_cnt
      IF ma_desclen[i] THEN
         LET l_s = l_e + 2
         LET l_e = l_s + ma_desclen[i] -1
         IF ma_number[i] THEN
            LET l_lth = LENGTH(ma_head[i])    # Right justify numbers
            IF l_lth > ma_desclen[i] THEN
               LET l_lth = ma_desclen[i] 
            END IF
            LET l_s = l_e - l_lth + 1
#           LET l_rounded_desclen = ma_desclen[i]
#           IF ma_desclen[i] != l_rounded_desclen THEN
#              LET l_s = l_s + 1
#           END IF
         END IF
         IF ma_head[i] IS NOT NULL THEN
            LET l_desc[l_s, l_e] = ma_head[i]
         END IF
      END IF
   END FOR
   RETURN l_desc
END FUNCTION


FUNCTION QDnext_page(l_page, l_desclen)  # Next page of list
DEFINE   l_page     SMALLINT,
         l_desclen  SMALLINT

   IF QDshow_page(l_page+1, l_desclen) THEN 
      LET l_page = l_page + 1
   ELSE
      MESSAGE m_bell,"No more pages to display" ATTRIBUTE(REVERSE)
   END IF
   RETURN l_page
END FUNCTION


FUNCTION QDprev_page(l_page, l_desclen)  # Previous page of list
DEFINE   l_page     SMALLINT,
         l_desclen  SMALLINT

   IF l_page !=1 THEN
      IF QDshow_page(l_page-1, l_desclen) THEN
         LET l_page = l_page -1
      END IF
   ELSE
      MESSAGE m_bell,"No previous page to display" ATTRIBUTE(REVERSE)
   END IF
   RETURN l_page
END FUNCTION


FUNCTION QDchoice(l_page, l_selline, l_errflag) # Read a chosen line
DEFINE   l_page     SMALLINT,
         l_selline  SMALLINT,
         l_errflag  SMALLINT,
         l_rec      INTEGER
         
   LET l_rec = ((l_page-1) * m_lpp) + l_selline
   FETCH ABSOLUTE l_rec qdcurs
    INTO ma_desc[1], ma_desc[2], ma_desc[3], ma_desc[4], ma_desc[5],
         ma_desc[6], ma_desc[7], ma_desc[8], ma_desc[9], ma_desc[10]
   IF status !=0 THEN
      LET ma_desc[1]= NULL
      IF l_errflag THEN
         MESSAGE m_bell,"Invalid line number"  ATTRIBUTE(REVERSE)
      END IF
   END IF
END FUNCTION


FUNCTION QDshow_page(l_page, l_desclen) # Display a page full of lines
DEFINE   l_page     SMALLINT,
         l_desclen  SMALLINT,
         l_rec      INTEGER,
         i          SMALLINT,
         l_last_ok  SMALLINT

   LET l_rec = (l_page-1) * m_lpp + 1

   FOR i = 1 TO m_lpp
      LET l_last_ok = i - 1
      IF NOT QDshow_line(l_page, l_desclen, l_rec+i-1, i) THEN
         IF i > 1 THEN
            CALL QDblank_window(i)  # Blank reset of window
         END IF
         EXIT FOR
      END IF
   END FOR

   RETURN l_last_ok
END FUNCTION


FUNCTION QDshow_line(l_page, l_desclen, l_curr, l_row) # Display a single line
DEFINE   l_page     SMALLINT,
         l_desclen  SMALLINT,
         l_s        SMALLINT,
         l_e        SMALLINT,
         i          SMALLINT,
         l_rec      INTEGER,
         l_curr     INTEGER,
         l_row      SMALLINT,
         l_desc     CHAR(80),
         l_text     CHAR(80),
         l_using    CHAR(30),
         l_lth      SMALLINT,
         l_decimals SMALLINT,
         l_num      CHAR(1)

   LET l_desc = m_eighty_spaces
   FETCH ABSOLUTE l_curr qdcurs 
    INTO ma_desc[1], ma_desc[2], ma_desc[3], ma_desc[4], ma_desc[5],
         ma_desc[6], ma_desc[7], ma_desc[8], ma_desc[9], ma_desc[10]
   IF status = NOTFOUND THEN
      CALL QDclear_desc()
      RETURN FALSE
   END IF
   IF ma_desc[1] IS NULL THEN
      LET l_num = " "
   ELSE
      LET l_num = l_row 
   END IF

# Build up description line...

   LET l_e = -1
   FOR i = 1 TO 10
      IF ma_desclen[i] THEN
         LET l_using = ""
         IF ma_number[i] THEN               # If this is a numeric column
            LET l_lth = ma_desclen[i]       # then build a "USING" string
            LET l_decimals = (ma_desclen[i]-l_lth) *10 # How many after dpoint?
# Build up left hand side of the using string
            IF l_decimals THEN
               LET l_lth = l_lth - l_decimals - 1
            END IF 
            IF l_lth > 1 THEN 
               LET l_using = m_using[1,l_lth-1],"&"
            ELSE
               LET l_using = "&"
            END IF
# And tack on the right hand side if there are any decimal places
            IF l_decimals THEN
               LET l_using = l_using CLIPPED,".", m_using[1,l_decimals]
            END IF
         END IF
      
         LET l_s = l_e + 2
         LET l_e = l_s + ma_desclen[i] -1
         IF ma_number[i] THEN
            LET l_desc[l_s, l_e] = ma_desc[i] USING l_using
         ELSE
            IF ma_desc[i] IS NOT NULL THEN        # This test required to stop
               LET l_desc[l_s, l_e] = ma_desc[i]  # Informix -4518ing later on
            END IF
         END IF
      END IF
   END FOR

   LET l_text = l_num, " ",l_desc[1,l_desclen]

# And plonk it on the screen...

   LET l_row = l_row + 4
   DISPLAY l_text AT l_row, 1 ATTRIBUTE(NORMAL)   
   RETURN TRUE

END FUNCTION


FUNCTION QDblank_window(l_start_row) # Blank out the rest of the page
DEFINE   i             SMALLINT,
         l_start_row   SMALLINT, 
         l_row         SMALLINT

    FOR i = l_start_row TO m_lpp
       LET l_row = i + 4
       DISPLAY "" AT l_row, 1 ATTRIBUTE(NORMAL)
    END FOR
END FUNCTION


FUNCTION QDqbewindow() # Do the CONSTRUCT...
DEFINE  l_text           CHAR(200),
        l_cnt            SMALLINT,
        l_lth            SMALLINT,
        l_strcnt         CHAR(1),
        l_qdkey          CHAR(10),
        l_form           CHAR(15),
        l_pad            CHAR(15),
        i                SMALLINT 

   LET l_text = " 1=1"

# Find out how many key columns there are, so we know which form to open...

   LET l_cnt = 0
   FOR i = 1 TO 10
      IF ma_key[i] THEN
         LET l_cnt = l_cnt + 1
      END IF
   END FOR

# Open the appropriate form...

   CASE
   WHEN l_cnt = 0
      RETURN l_text
   WHEN l_cnt = 1
      LET l_form = "forms/coxxq01a"
   WHEN l_cnt = 2
      LET l_form = "forms/coxxq01b"
   WHEN l_cnt = 3
      LET l_form = "forms/coxxq01c"
   WHEN l_cnt = 4
      LET l_form = "forms/coxxq01d"
   WHEN l_cnt = 5
      LET l_form = "forms/coxxq01e"
   WHEN l_cnt = 6
      LET l_form = "forms/coxxq01f"
   WHEN l_cnt = 7
      LET l_form = "forms/coxxq01g"
   WHEN l_cnt = 8
      LET l_form = "forms/coxxq01h"
   WHEN l_cnt = 9
      LET l_form = "forms/coxxq01i"
   WHEN l_cnt = 10
      LET l_form = "forms/coxxq01j"
   OTHERWISE
   END CASE

   OPEN WINDOW qbewind at 4, 8
   WITH FORM l_form
   ATTRIBUTE (CYAN, BORDER, MESSAGE LINE LAST, COMMENT LINE LAST-1)

   DISPLAY "Enter data for QBE"         AT 1, 2 ATTRIBUTE(DIM)
   DISPLAY "Esc to accept. Del to exit" AT 2, 2 ATTRIBUTE(DIM)

# Display the column descriptions...

   LET l_cnt = 0
   FOR i = 1 TO 10
      IF ma_key[i] THEN
         LET l_cnt = l_cnt + 1
         LET l_pad = "              :"
         LET l_lth = LENGTH(ma_head[i])
         IF l_lth > 14 THEN 
            LET l_lth = 13
         END IF
         IF ma_head[i] IS NOT NULL THEN 
            LET l_pad[15-l_lth, 14] = ma_head[i]
         END IF
         DISPLAY l_pad TO anyqbe[l_cnt].keyname ATTRIBUTE(DIM)
      END IF
   END FOR

# Do the CONSTRUCT... (If you know a better way to do this, feel free..)

   WHILE l_text = " 1=1" 
      CASE
      WHEN l_cnt = 1
         CONSTRUCT l_text ON qdkey1
         FROM keyqbe1
         ATTRIBUTE(NORMAL)
      WHEN l_cnt = 2
         CONSTRUCT l_text ON qdkey1, qdkey2
         FROM keyqbe1, keyqbe2
         ATTRIBUTE(NORMAL)
      WHEN l_cnt = 3
         CONSTRUCT l_text ON qdkey1, qdkey2, qdkey3
         FROM keyqbe1, keyqbe2, keyqbe3
         ATTRIBUTE(NORMAL)
      WHEN l_cnt = 4
         CONSTRUCT l_text ON qdkey1, qdkey2, qdkey3, qdkey4
         FROM keyqbe1, keyqbe2, keyqbe3, keyqbe4
         ATTRIBUTE(NORMAL)
      WHEN l_cnt = 5
         CONSTRUCT l_text ON qdkey1, qdkey2, qdkey3, qdkey4, qdkey5
         FROM keyqbe1, keyqbe2, keyqbe3, keyqbe4, keyqbe5
         ATTRIBUTE(NORMAL)
      WHEN l_cnt = 6
         CONSTRUCT l_text ON qdkey1, qdkey2, qdkey3, qdkey4, qdkey5,
                             qdkey6
         FROM keyqbe1, keyqbe2, keyqbe3, keyqbe4, keyqbe5,
              keyqbe6
         ATTRIBUTE(NORMAL)
      WHEN l_cnt = 7
         CONSTRUCT l_text ON qdkey1, qdkey2, qdkey3, qdkey4, qdkey5,
                             qdkey6, qdkey7
         FROM keyqbe1, keyqbe2, keyqbe3, keyqbe4, keyqbe5,
              keyqbe6, keyqbe7
         ATTRIBUTE(NORMAL)
      WHEN l_cnt = 8
         CONSTRUCT l_text ON qdkey1, qdkey2, qdkey3, qdkey4, qdkey5,
                             qdkey6, qdkey7, qdkey8
         FROM keyqbe1, keyqbe2, keyqbe3, keyqbe4, keyqbe5,
              keyqbe6, keyqbe7, keyqbe8
         ATTRIBUTE(NORMAL)
      WHEN l_cnt = 9
         CONSTRUCT l_text ON qdkey1, qdkey2, qdkey3, qdkey4, qdkey5,
                             qdkey6, qdkey7, qdkey8, qdkey9
         FROM keyqbe1, keyqbe2, keyqbe3, keyqbe4, keyqbe5,
              keyqbe6, keyqbe7, keyqbe8, keyqbe9
         ATTRIBUTE(NORMAL)
      WHEN l_cnt = 10
         CONSTRUCT l_text ON qdkey1, qdkey2, qdkey3, qdkey4, qdkey5,
                             qdkey6, qdkey7, qdkey8, qdkey9, qdkey10
         FROM keyqbe1, keyqbe2, keyqbe3, keyqbe4, keyqbe5,
              keyqbe6, keyqbe7, keyqbe8, keyqbe9, keyqbe10
         ATTRIBUTE(NORMAL)
      OTHERWISE
      END CASE

# Check everything is OK...
      IF int_flag THEN
         LET l_text = "!CANCEL!"
      END IF
      IF l_text = " 1=1" THEN
         MESSAGE m_bell,"Cannot search for all records" ATTRIBUTE(REVERSE)
      ELSE
# Yep - Then change the select string so it reflects real column names...
         LET l_cnt = 0
         FOR i = 1 TO 10
            IF ma_key[i] THEN
               LET l_cnt = l_cnt + 1
               LET l_strcnt = l_cnt
               LET l_qdkey = "qdkey", l_strcnt
               LET m_change_text = l_text
               CALL QDchange_text(l_qdkey, ma_column[i])
               LET l_text = m_change_text
            END IF
         END FOR
      END IF
   END WHILE

   CLOSE WINDOW qbewind
   RETURN l_text
END FUNCTION


#  Replace l_old with l_new in m_change_text
FUNCTION QDchange_text(l_old, l_new)
DEFINE   l_old            CHAR(300),
         l_new            CHAR(300),
         l_cnt            SMALLINT,
         l_oldlth         SMALLINT,
         i                SMALLINT

   LET l_cnt = LENGTH(m_change_text)
   LET l_oldlth = LENGTH(l_old)
   FOR i = 1 TO l_cnt-l_oldlth
      IF m_change_text[i, i+l_oldlth-1]=l_old CLIPPED THEN
         IF i > 1 THEN
            LET m_change_text = m_change_text[1,i-1],l_new CLIPPED,
                m_change_text[i+l_oldlth,l_cnt] CLIPPED
         ELSE
            LET m_change_text = l_new CLIPPED,
                m_change_text[i+l_oldlth,l_cnt] CLIPPED
         END IF
         EXIT FOR
      END IF
   END FOR
END FUNCTION


FUNCTION QDclear_desc() # Clear out current row details
DEFINE   i      SMALLINT

   FOR i = 1 TO 10
      LET ma_desc[i] = NULL
   END FOR
END FUNCTION


FUNCTION QDgetcollen(l_table, l_column) # Get size of column (from syscolumns)
DEFINE   l_table     LIKE systables.tabname,
         l_column    LIKE syscolumns.colname,
         l_desclen   SMALLINT

   SELECT collength 
     INTO l_desclen
     FROM syscolumns, systables
    WHERE systables.tabname  = l_table
      AND syscolumns.tabid   = systables.tabid
      AND syscolumns.colname = l_column
   IF status = NOTFOUND THEN
      LET l_desclen = 0
   END IF
   RETURN l_desclen
END FUNCTION


FUNCTION QDsystem_error()
DEFINE   l_status    INTEGER 

   LET l_status = status
   LET m_select = err_get(l_status)
   LET m_select = "ERROR in coxxq01.4gl!<",m_select CLIPPED ,"<",
                  "Please quote the above error message to your support company"
   CALL message_prompt(m_select, "")
   LET m_select = 
  "SELECT ROWID FROM syscolumns WHERE ROWID = -6"
   CALL QDbuild_cursor()
END FUNCTION
 
FUNCTION coxxq01_id()
DEFINE    l_id    CHAR(80)
LET l_id = '$Id: coxxq01.4gl,v 1.1 1994/05/08 12:38:44 ver4 Exp $'
END FUNCTION
