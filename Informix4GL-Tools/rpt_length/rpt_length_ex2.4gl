REPORT rpt_module(lcol1, lcol2)
# Arguments: GROUP BY variables
# Purpose:   Report format
# Returns:   N/A
#---------------------------------------------------------------------#
DEFINE lcol1        LIKE table.col1
DEFINE lcol2        LIKE table.col2
DEFINE lstr         CHAR(80)    # long string
DEFINE sp1          CHAR(1)     # " "
DEFINE str4         CHAR(4)     # "###&"
DEFINE col          SMALLINT    # column counter
DEFINE x            SMALLINT

OUTPUT
    LEFT MARGIN 0
    # this report sometimes prints on legal paper
    PAGE LENGTH 78
    TOP OF PAGE "^L"

ORDER EXTERNAL BY lcol1, lcol2

FORMAT

PAGE HEADER
# set up psuedo-symbolic constants used to save string space
IF PAGENO = 1 THEN
    LET str4 = "###&"
    LET sp1 = " "
END IF

LET hstr = "PAGE HEADER STRING"
IF PAGENO = 1 AND m_module.paper_size = "L"
AND LENGTH(m_printdef.p_upper_tray) > 0 THEN
    # put the escape sequence to set in legal mode in front
    # this was the HP laserjet printer definitions tableized
    LET hstr = ASCII 027, m_printdef.p_upper_tray CLIPPED, hstr CLIPPED
END IF
PRINT hstr CLIPPED, " Page ", PAGENO USING "#&"

# center the next string
LET col = (80 - LENGTH(g_table.column))/2
PRINT COLUMN col, g_table.column CLIPPED
SKIP 1 LINE

# END PAGE HEADER

BEFORE GROUP OF lcol1
# page break for each facility
# this is how I assure a page break at col1,
# without using SKIP TO TOP OF PAGE
# I dislike SKIP TO TOP OF PAGE in a BEFORE GROUP block because
# is wastes a sheet of paper before the first group
NEED 75 LINES

BEFORE GROUP OF lcol2
# Make sure there's room to print the whole group on one page
# assume the most rows in a group is 21
LET x = 21
IF m_module.paper_size = "S" THEN
    # HERE'S THE TRICK: If printing to standard size (60 lines/page)
    # instead of legal size, (78 lines/page), I incread the NEED LINES
    # count by 18, because I want to break 18 lines earlier than before
    # By having TOP OF PAGE "^L", extra lines are not padded in.
    LET x = x + 18
END IF
NEED x LINES

ON EVERY ROW
IF m_module.paper_size = "S" AND LINENO > 59 THEN
    # we have our page length set for Legal size;
    # if we're printing on standard need to page break NOW
    NEED 75 LINES
END IF
PRINT ...

AFTER GROUP OF lcol1
LET x = 2
IF m_module.paper_size = "S" THEN
    LET x = x + 18
END IF
NEED x LINES
SKIP 1 LINE
PRINT ...

ON LAST ROW
IF m_module.paper_size = "L"
AND LENGTH(m_printdef.p_upper_tray) > 0 THEN
    # print the escape sequence to reset to letter mode
    PRINT ASCII 027, m_printdef.p_lower_tray CLIPPED
END IF


END REPORT
# rpt_module()


