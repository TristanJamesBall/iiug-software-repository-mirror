# @(#)lu_cust.4gl 1.5  13 Mar 1995 15:52:36  25 Sep 1995 08:09:17

DATABASE stores


DEFINE  lu_arrcount SMALLINT
DEFINE  lu_arrcurr SMALLINT
DEFINE  lu_scrline SMALLINT
DEFINE  p_record ARRAY[64] OF RECORD
            customer_num LIKE customer.customer_num,
            company LIKE customer.company
        END RECORD


{*******************************************************************************
* This function validates a record in the customer table.                      *
*******************************************************************************}

FUNCTION val_cust(validation, customer_num)
DEFINE  validation CHAR(1)
DEFINE  customer_num LIKE customer.customer_num

    DEFINE  company LIKE customer.company

    LET company = NULL
    
    SELECT customer.company INTO company
      FROM customer WHERE customer.customer_num = customer_num

    ### Do I <L>ookup ###
    IF validation != "L" THEN
        IF sqlca.sqlcode THEN
            ### Validate... <N>o, <Y>es, <B>lank (validate but allow blanks) ###
            CASE validation
                WHEN "N"
                    ### No validation necessary, always return SUCCESS ###
                    LET sqlca.sqlcode = 0
                WHEN "Y"
                    ### Validation is necessary, always return NOTFOUND ###
                    LET sqlca.sqlcode = 100
                WHEN "B"
                    ### Validation is necessary, except if "customer_num" is null ##
                    IF customer_num IS NULL THEN
                        LET sqlca.sqlcode = 0
                    ELSE
                        LET sqlca.sqlcode = 100
                    END IF
            END CASE
        END IF
    END IF
    
    RETURN sqlca.sqlcode, company
END FUNCTION


{*******************************************************************************
* This function searches through the customer table.                           *
*******************************************************************************}

FUNCTION lu_cust(customer_num, company)
DEFINE  customer_num LIKE customer.customer_num
DEFINE  company LIKE customer.company

    DEFINE  keyhit INTEGER
    DEFINE  scratch CHAR(512)

    OPEN WINDOW ringout_customer AT 1,1 WITH 2 ROWS, 79 COLUMNS
    DISPLAY "LU-QUERY:  ESCAPE queries.  DELETE aborts.  ARROW keys move cursor.", "" AT 1,1 ATTRIBUTE(WHITE)
    DISPLAY "Searches through the customer table.", "" AT 2,1 ATTRIBUTE(WHITE)
    OPEN WINDOW lu_cust AT 6, 30 WITH FORM "lu_cust"
      ATTRIBUTE(BORDER, WHITE, FORM LINE FIRST + 1)

LABEL retry:
    LET int_flag = FALSE
    CONSTRUCT BY NAME scratch ON customer_num, company
    IF int_flag THEN
        CLOSE WINDOW lu_cust
        CLOSE WINDOW ringout_customer
        RETURN customer_num, company
    END IF

    LET scratch = "SELECT customer_num, company FROM customer WHERE ", scratch CLIPPED, " ORDER BY customer_num"
    PREPARE lu_stmt FROM scratch
    DECLARE lu_curs CURSOR FOR lu_stmt

    LET lu_arrcount = 1
    FOREACH lu_curs INTO p_record[lu_arrcount].*
        LET lu_arrcount = lu_arrcount + 1
    END FOREACH
    LET lu_arrcount = lu_arrcount - 1
    IF lu_arrcount = 0 THEN
        ERROR " There are no rows satisfying the conditions  "
        GOTO retry
    END IF
    LET lu_arrcurr = 1
    LET lu_scrline = 1

    CURRENT WINDOW IS ringout_customer
    DISPLAY "LOOKUP:  ESCAPE selects.  DELETE aborts.  ARROW keys move cursor.", "" AT 1,1 ATTRIBUTE(WHITE)
    CURRENT WINDOW IS lu_cust

    CALL lu_dsppage_customer()

    OPTIONS HELP KEY CONTROL-Q
    WHILE (TRUE)
        LET keyhit = fgl_getkey()
        CASE
            WHEN keyhit = fgl_keyval("ACCEPT") OR keyhit = fgl_keyval("INTERRUPT")
                EXIT WHILE
            WHEN keyhit = fgl_keyval("DOWN") OR keyhit = fgl_keyval("RIGHT")
                CALL lu_down_customer()
            WHEN keyhit = fgl_keyval("UP") OR keyhit = fgl_keyval("LEFT")
                CALL lu_up_customer()
            WHEN keyhit = fgl_keyval("CONTROL-F")     # NEXT KEY
                CALL lu_nextpage_customer()
            WHEN keyhit = fgl_keyval("CONTROL-B")     # PREVIOUS KEY
                CALL lu_prevpage_customer()
            WHEN keyhit = fgl_keyval("CONTROL-G")
                CALL fgl_prtscr()
            OTHERWISE
                ERROR ""
        END CASE
    END WHILE
    OPTIONS HELP KEY CONTROL-E

    IF int_flag THEN
        LET p_record[lu_arrcurr].customer_num = customer_num
        LET p_record[lu_arrcurr].company = company
        LET int_flag = FALSE
    END IF

    CLOSE WINDOW lu_cust
    CLOSE WINDOW ringout_customer
    RETURN p_record[lu_arrcurr].*
END FUNCTION


{*******************************************************************************
* This function moves the cursor in the lookup window down one line.           *
*******************************************************************************}

FUNCTION lu_down_customer()
    IF lu_arrcurr + 1 > lu_arrcount THEN
        ERROR " There are no more rows in the direction you are going  "
        RETURN
    END IF

    CALL lu_dspline_customer("NORMAL")
    LET lu_arrcurr = lu_arrcurr + 1

    IF lu_scrline + 1 > 5 THEN
        SCROLL s_record.* UP
    ELSE
        LET lu_scrline = lu_scrline + 1
    END IF
    CALL lu_dspline_customer("REVERSE")
END FUNCTION


{*******************************************************************************
* This function moves the cursor in the lookup window up one line.             *
*******************************************************************************}

FUNCTION lu_up_customer()
    IF lu_arrcurr - 1 < 1 THEN
        ERROR " There are no more rows in the direction you are going  "
        RETURN
    END IF

    CALL lu_dspline_customer("NORMAL")
    LET lu_arrcurr = lu_arrcurr - 1

    IF lu_scrline - 1 < 1 THEN
        SCROLL s_record.* DOWN
    ELSE
        LET lu_scrline = lu_scrline - 1
    END IF
    CALL lu_dspline_customer("REVERSE")
END FUNCTION


{*******************************************************************************
* This function moves the cursor in the lookup window down one page.           *
*******************************************************************************}

FUNCTION lu_nextpage_customer()
    IF (lu_arrcurr - lu_scrline + 1) + 5 > lu_arrcount THEN
        ERROR " There are no more rows in the direction you are going  "
        RETURN
    ELSE
        LET lu_arrcurr = (lu_arrcurr - lu_scrline + 1) + 5
    END IF

    CALL lu_dsppage_customer()
END FUNCTION


{*******************************************************************************
* This function moves the cursor in the lookup window up one page.             *
*******************************************************************************}

FUNCTION lu_prevpage_customer()
    DEFINE  retval SMALLINT

    IF lu_arrcurr = 1 THEN
        ERROR " There are no more rows in the direction you are going  "
        RETURN
    ELSE
        IF (lu_arrcurr - lu_scrline + 1) - 5 < 1 THEN
            LET lu_arrcurr = 1
        ELSE
            LET lu_arrcurr = (lu_arrcurr - lu_scrline + 1) - 5
        END IF
    END IF

    CALL lu_dsppage_customer()
END FUNCTION


{*******************************************************************************
* This function displays a page of data in the lookup window.                  *
*******************************************************************************}

FUNCTION lu_dsppage_customer()
    FOR lu_scrline = 1 TO 5
        IF lu_arrcurr <= lu_arrcount THEN
            CALL lu_dspline_customer("NORMAL")
        ELSE
            CALL lu_dspline_customer("")
        END IF
        LET lu_arrcurr = lu_arrcurr + 1
    END FOR
    LET lu_arrcurr = lu_arrcurr - 5
    LET lu_scrline = 1
    CALL lu_dspline_customer("REVERSE")
END FUNCTION


{*******************************************************************************
* This function displays a line of data in the lookup window.                  *
*******************************************************************************}

FUNCTION lu_dspline_customer(style)
DEFINE  style CHAR(7)

    DEFINE  lu_offset SMALLINT

    CASE
        WHEN style IS NULL
            DISPLAY "", ""
              TO s_record[lu_scrline].customer_num, s_record[lu_scrline].company
        WHEN style = "NORMAL"
            DISPLAY p_record[lu_arrcurr].customer_num, p_record[lu_arrcurr].company
              TO s_record[lu_scrline].customer_num, s_record[lu_scrline].company
        WHEN style = "REVERSE"
            DISPLAY p_record[lu_arrcurr].customer_num, p_record[lu_arrcurr].company
              TO s_record[lu_scrline].customer_num, s_record[lu_scrline].company
                ATTRIBUTE(REVERSE)
    END CASE

    LET lu_offset = lu_scrline + 3
    DISPLAY " " AT lu_offset,1
END FUNCTION


