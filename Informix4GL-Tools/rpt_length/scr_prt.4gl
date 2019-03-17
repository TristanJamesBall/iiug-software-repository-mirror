###########     #   INFORMIX PROFESSIONAL SERVICES
#######     #  ##   Denver, Colorado
######     #  ###   ==================================================
#####     #  ####   File: %M%  SCCS: %I% %P%
####     #  #####   Program: scr_prt.4go
###     #  ######   Client: Example
##     #  #######   Author: Dennis J Pimple
#     ###########   Date: %G% %U%
# Example of how to use the same REPORT function to run to either
# screen or printer, with appropriate page breaks.
# The general approach we take is to handle PAGE HEADERs & TRAILERs
# in the ON EVERY ROW section of the REPORT, to avoid any forced page
# breaks. This example will output 60-line pages to a printer,
# or 23-line pages to a screen (70 lines of report output)

MAIN
DEFINE outpt    CHAR(1)     # Screen/Printer
DEFINE x        SMALLINT    # Loop counter
DEFINE y        SMALLINT    # Loop counter

CLEAR SCREEN

LET outpt = NULL
WHILE outpt IS NULL
    PROMPT "Run to Screen or Printer (S/P)? " FOR CHAR outpt
    LET outpt = UPSHIFT(outpt)
    IF outpt IS NULL OR outpt NOT MATCHES "[SP]" THEN
        ERROR "Type S, P, or INTERRUPT to quit"
        LET outpt = NULL
    END IF
END WHILE

IF outpt = "P" THEN
    START REPORT rpt_scr_ptr TO PRINTER
ELSE
    START REPORT rpt_scr_ptr TO PIPE " pg"
END IF

FOR x = 1 TO 10
    FOR y = 1 TO 7
        OUTPUT TO REPORT rpt_scr_ptr(outpt, x, y)
    END FOR
END FOR

FINISH REPORT rpt_scr_ptr

END MAIN

REPORT rpt_scr_ptr(outpt, x, y)
DEFINE outpt    CHAR(1)     # File or Printer
DEFINE x        SMALLINT
DEFINE y        SMALLINT
DEFINE pglgth   SMALLINT    # Page Length
DEFINE pgno     SMALLINT    # Page Number (instead of PAGENO)
DEFINE lnno     SMALLINT    # Line Number (instead of LINENO)
DEFINE tm       SMALLINT    # Top Margin
DEFINE bm       SMALLINT    # Bottom Margin
DEFINE pt       SMALLINT    # Number of lines for Page Trailer
DEFINE lastln   SMALLINT    # Last line to print on each page:
                            # pglgth - bm - pt

# set the margins and page length to minimum,
# because we'll handle all that in the body of the report
OUTPUT
    TOP MARGIN 0
    BOTTOM MARGIN 0
    PAGE LENGTH 1
    # for my purposes, I'm going to control the LEFT MARGIN
    # in the PRINT statements as well, but this isn't required
    LEFT MARGIN 0

# we're going to break by group on x, so inform the report that
# x is already sorted.
ORDER EXTERNAL BY x

FORMAT
FIRST PAGE HEADER
# use this control block to initialize variables
IF outpt = "S" THEN
    # need to check your machine's implementation of "pg" command,
    # if you're using it. I found that on some machines/termtypes
    # it outputs 23/lines/screen, and on others it's 24.
    # Whatever it is, set pglgth to 1 less than it displays,
    # because "pg" displays bottom line of one screen as the top
    # line of the next, so we really have 1 line less than what's
    # available in your implementation of "pg" for display.
    LET pglgth = 22
    # Also, since on the first page of the report the 1st line is
    # displayed only once (no previous screen shown), we'll print
    # an extra blank line at the top of page 1 to align everything
    # properly (see code below).
ELSE
    # I'm testing on a laser printer that prints 60 lines/page
    LET pglgth = 60
END IF
# set the top & bottom margin
# they, too can be different for screen/printer,
# although of course they don't have to be
IF outpt = "S" THEN
    LET tm = 0
    # WARNING: Make your bm at least 1,
    # because "pg" gets confused if not.
    LET bm = 1
ELSE
    LET tm = 3
    LET bm = 3
END IF
# set the number of lines in your page trailer
LET pt = 2
# calculate the page line we're going to print the body of the report on
LET lastln = pglgth - bm - pt
LET pgno = 0
LET lnno = 0

BEFORE GROUP OF x
# a lot of the code in BEFORE GROUP OF and AFTER GROUP OF are cloned
# from the ON EVERY ROW. This is a pain, but necessary. We can't just
# CALL functions for the duplicate code, because a PRINT statement has
# to be in the REPORT function itself.
IF lnno = 0 THEN
    # print the top margin
    IF tm > 0 THEN
        FOR lnno = 1 TO tm
            PRINT ""
        END FOR
    END IF
    LET lnno = tm
# NOTICE: if using "more" in your "OUTPUT TO PIPE" command,
# remove the IF block below. "more" doesn't require the extra
# line on the first page.
    IF outpt = "S" AND pgno = 0 THEN
        # this is the first page, so we need to print the extra
        # blank line referred to in the FIRST PAGE HEADER
        PRINT ""
    END IF
    # increment the page counter
    LET pgno = pgno + 1
    # print the page header
    PRINT "PAGE HEADER OF REPORT: ", TODAY USING "mm/dd/yyyy"
    PRINT ""
    LET lnno = lnno + 2
END IF
# make sure we have room for the group header
# + at least 2 lines of data + 3 lines for group trailer
IF lnno > (lastln - 2 - 3) THEN
    # close off this page
    WHILE lnno < lastln
        PRINT ""
        LET lnno = lnno + 1
    END WHILE
    # print the page trailer
    PRINT ""
    PRINT "                                     - ",
          pgno USING "<&", " -"
    IF bm > 0 THEN
        FOR lnno = 1 TO bm
            PRINT ""
        END FOR
    END IF
    # print the top margin
    IF tm > 0 THEN
        FOR lnno = 1 TO tm
            PRINT ""
        END FOR
    END IF
    LET lnno = tm
    # increment the page counter
    LET pgno = pgno + 1
    # print the page header
    PRINT "PAGE HEADER OF REPORT: ", TODAY USING "mm/dd/yyyy"
    PRINT ""
    LET lnno = lnno + 2
END IF
# print the group header
PRINT "GROUP HEADER: ", x USING "#&"
PRINT "----------------"
LET lnno = lnno + 2

ON EVERY ROW
# if we're at the top of a page ...
IF lnno = 0 THEN
    # print the top margin
    IF tm > 0 THEN
        FOR lnno = 1 TO tm
            PRINT ""
        END FOR
    END IF
    LET lnno = tm
    # increment the page counter
    LET pgno = pgno + 1
    # print the page header
    PRINT "PAGE HEADER OF REPORT: ", TODAY USING "mm/dd/yyyy"
    PRINT ""
    LET lnno = lnno + 2
    # print the continued group header
    PRINT "GROUP HEADER: ", x USING "#&", " (cont)"
    PRINT "-----------------------"
    LET lnno = lnno + 2
END IF
# do we have room to print this line, as well as any necessary
# 3-line group trailer?
IF lnno > lastln - 4 THEN
    # close off this page
    # let the user know this group continues next page
    PRINT "(cont)"
    LET lnno = lnno + 1
    WHILE lnno < lastln
        PRINT ""
        LET lnno = lnno + 1
    END WHILE
    # print the page trailer
    PRINT ""
    PRINT "                                     - ",
          pgno USING "<&", " -"
    IF bm > 0 THEN
        FOR lnno = 1 TO bm
            PRINT ""
        END FOR
    END IF
    # print the top margin
    IF tm > 0 THEN
        FOR lnno = 1 TO tm
            PRINT ""
        END FOR
    END IF
    LET lnno = tm
    # increment the page counter
    LET pgno = pgno + 1
    # print the page header
    PRINT "PAGE HEADER OF REPORT: ", TODAY USING "mm/dd/yyyy"
    PRINT ""
    LET lnno = lnno + 2
    # print the continued group header
    PRINT "GROUP HEADER: ", x USING "#&", " (cont)"
    PRINT "-----------------------"
    LET lnno = lnno + 2
END IF
PRINT "Line ", y USING "#&"
LET lnno = lnno + 1

AFTER GROUP OF x
# we can't be at the top of a page, because in the ON EVERY ROW
# block we made sure at least one row was printed on the same page
# as the group trailer
PRINT "-----------------"
PRINT "GROUP TRAILER: ", x USING "#&"
PRINT ""
LET lnno = lnno + 3
IF lnno >= lastln THEN
    # bottom of the page
    # print the page trailer
    PRINT ""
    PRINT "                                     - ",
          pgno USING "<&", " -"
    IF bm > 0 THEN
        FOR lnno = 1 TO bm
            PRINT ""
        END FOR
    END IF
    LET lnno = 0
END IF

ON LAST ROW
# if we're at the top of a page,
# or there isn't room to print the 3 end of page lines ...
IF lnno = 0 OR lnno > lastln - 3 THEN
    IF lnno > lastln - 3 THEN
        # print blanks down to the bottom of page,
        WHILE lnno < lastln
            PRINT ""
            LET lnno = lnno + 1
        END WHILE
        # print the page trailer
        PRINT ""
        PRINT "                                     - ",
              pgno USING "<&", " -"
        IF bm > 0 THEN
            FOR lnno = 1 TO bm
                PRINT ""
            END FOR
        END IF
    END IF
    # print the top margin
    IF tm > 0 THEN
        FOR lnno = 1 TO tm
            PRINT ""
        END FOR
    END IF
    LET lnno = tm
    # increment the page counter
    LET pgno = pgno + 1
    # print the page header
    PRINT "PAGE HEADER OF REPORT: ", TODAY USING "mm/dd/yyyy"
    PRINT ""
    LET lnno = lnno + 2
    # no need to print group header; there is none
END IF
# finish up the last page
# print blanks down to the bottom of page,
# except for 3 lines for ON LAST ROW stuff
WHILE lnno < lastln - 3
    PRINT ""
    LET lnno = lnno + 1
END WHILE
# print the end of report stuff
PRINT "                    ----------------------------------------"
PRINT "                               - END OF REPORT -"
PRINT "                    ----------------------------------------"
# print the page trailer
PRINT ""
PRINT "LAST PAGE                            - ",
      pgno USING "<&", " -"
IF bm > 0 THEN
    FOR lnno = 1 TO bm
        PRINT ""
    END FOR
END IF

END REPORT
# rpt_scr_ptr(outpt, x, y)


