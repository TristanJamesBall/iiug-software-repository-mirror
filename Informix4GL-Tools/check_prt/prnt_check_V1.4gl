DATABASE accounting


DEFINE  w_record RECORD LIKE aptrn.*             # working record
DEFINE  gv_chk_number LIKE apchk.chk_number


{*******************************************************************************
* This program drives the aptrn screen.
*******************************************************************************}

MAIN
    DEFER INTERRUPT
    CALL menu_aptrn()
END MAIN


{*******************************************************************************
* This function handles the main ring menu.                                    *
*******************************************************************************}

FUNCTION menu_aptrn()
    CALL init_aptrn()

    OPEN FORM o_chkp FROM "o_chkp"
    DISPLAY FORM o_chkp ATTRIBUTE(BLUE)

    CALL qry_aptrn()
    IF NOT int_flag THEN
        CALL out_aptrn()
    END IF

    CLOSE FORM o_chkp
END FUNCTION


{*******************************************************************************
* This function initializes options and variables.                             *
*******************************************************************************}

FUNCTION init_aptrn()
    OPTIONS HELP FILE "o_chkp.msg"
    OPTIONS MESSAGE LINE LAST

    SELECT MAX(chk_number) INTO gv_chk_number FROM apchk
    LET gv_chk_number = gv_chk_number + 1 USING "&&&&"
END FUNCTION


{*******************************************************************************
* This function will query the database table.                                 *
*******************************************************************************}

FUNCTION qry_aptrn()
    DISPLAY "OUTPUT:  ESCAPE outputs.  CTRL-C discards output.  ARROW keys move cursor.", "" AT 1,1 ATTRIBUTE(WHITE)
    DISPLAY "Output select rows in report format.", "" AT 2,1 ATTRIBUTE(WHITE)
    MESSAGE ""

    LET int_flag = FALSE
    INPUT BY NAME gv_chk_number WITHOUT DEFAULTS HELP 2

    RETURN
END FUNCTION


{*******************************************************************************
* This function outputs the current list to the printer.
*******************************************************************************}

FUNCTION out_aptrn()
    DEFINE  w_apinv RECORD LIKE apinv.*
    DEFINE  inv_deduction LIKE apinv.inv_amount

    DECLARE out_curs CURSOR FOR
      SELECT * FROM aptrn ORDER BY ven_code, inv_number, inv_sequence

    START REPORT rpt_aptrn TO PIPE "lp -s -onlq -onoformfeed"
    FOREACH out_curs INTO w_record.*
        LET w_record.chk_date = TODAY
        SELECT inv_date,inv_amount INTO w_apinv.inv_date,w_apinv.inv_amount
          FROM apinv WHERE ven_code = w_record.ven_code
            AND inv_number = w_record.inv_number AND inv_sequence = 1
        SELECT SUM(inv_amount) INTO inv_deduction
          FROM apinv WHERE ven_code = w_record.ven_code
            AND inv_number = w_record.inv_number AND inv_sequence > 1
        IF inv_deduction IS NULL THEN
            LET inv_deduction = 0
        END IF

        OUTPUT TO REPORT rpt_aptrn(w_record.*, w_apinv.*, inv_deduction)
        UPDATE aptrn SET (chk_number, chk_date) = (gv_chk_number, w_record.chk_date)
          WHERE trn_number = w_record.trn_number
    END FOREACH
    FINISH REPORT rpt_aptrn
END FUNCTION


{*******************************************************************************
* This function does the actual formating and printing.                        *
*******************************************************************************}

REPORT rpt_aptrn(w_aptrn, w_apinv, inv_deduction)
DEFINE  w_aptrn RECORD LIKE aptrn.*
DEFINE  w_apinv RECORD LIKE apinv.*
DEFINE  inv_deduction LIKE apinv.inv_amount

    DEFINE  v_record RECORD LIKE apven.*
    DEFINE  sentence CHAR(256)
    DEFINE  i SMALLINT
    DEFINE  details SMALLINT

    OUTPUT
        TOP MARGIN 0
        BOTTOM MARGIN 0
        LEFT MARGIN 0
        PAGE LENGTH 42

    ORDER EXTERNAL BY w_aptrn.ven_code, w_aptrn.inv_number, w_aptrn.inv_sequence

    FORMAT
        PAGE HEADER
            PRINT "XXX"
            PRINT
            LET details = 0

        ON EVERY ROW
            NEED 12 LINES

            PRINT w_apinv.inv_date USING "mm/dd/yy",
              COLUMN 16, w_aptrn.inv_description,
              COLUMN 47, w_apinv.inv_amount USING "#####&.&&",
              COLUMN 59, inv_deduction USING "#####&.&&",
              COLUMN 70, w_aptrn.inv_amount USING "#####&.&&"
            LET details = details + 1

        AFTER GROUP OF w_aptrn.ven_code
            SELECT * INTO v_record.* FROM apven
              WHERE ven_code = w_aptrn.ven_code

            FOR i = 1 TO (13 - details)
                SKIP 1 LINE
            END FOR

            PRINT
            PRINT w_aptrn.chk_date USING "mm/dd/yy",
              COLUMN 13, gv_chk_number,
              COLUMN 46, GROUP SUM(w_apinv.inv_amount) USING "$$$$$$&.&&",
              COLUMN 59, GROUP SUM(inv_deduction) USING "$$$$$$&.&&",
              COLUMN 69, GROUP SUM(w_aptrn.inv_amount) USING "$$$$$$&.&&"
            PRINT
            PRINT "Paid to:  ", v_record.ven_name
            PRINT
            PRINT
            PRINT
            PRINT
            PRINT
            PRINT
            PRINT
            PRINT
            LET sentence = dol2word(GROUP SUM(w_aptrn.inv_amount))
            PRINT COLUMN 5, sentence CLIPPED
            PRINT
            LET sentence = "**$", GROUP SUM(w_aptrn.inv_amount) USING "<<<<<&.&&", "**"
            PRINT COLUMN 41, w_aptrn.chk_date USING "mm/dd/yy",
              COLUMN 54, gv_chk_number,
              COLUMN 64, 14 - LENGTH(sentence CLIPPED) SPACES, sentence CLIPPED
            PRINT
            PRINT
            PRINT COLUMN 10, v_record.ven_name
            PRINT COLUMN 10, v_record.ven_addr1
            IF v_record.ven_addr2 IS NOT NULL THEN
                PRINT COLUMN 10, v_record.ven_addr2
            END IF
            PRINT COLUMN 10, v_record.ven_city CLIPPED,
              ", ",v_record.ven_state, "  ", v_record.ven_zip
            IF v_record.ven_addr2 IS NULL THEN
                PRINT
            END IF
            LET gv_chk_number = gv_chk_number + 1 USING "&&&&"

END REPORT


FUNCTION dol2word(num_dollars)
DEFINE  num_dollars MONEY(8,2)

    DEFINE  str_dollars CHAR(9)
    DEFINE  three_digit_words CHAR(128)
    DEFINE  sentence CHAR(256)

    LET str_dollars = num_dollars USING "&&&&&&.&&"
    INITIALIZE sentence TO NULL

    IF str_dollars[1,3] != "000" THEN
        CALL three_digit_parse(str_dollars[1,3]) RETURNING three_digit_words
        LET sentence = three_digit_words CLIPPED, " THOUSAND"
    END IF

    IF str_dollars[4,6] != "000" THEN
        CALL three_digit_parse(str_dollars[4,6]) RETURNING three_digit_words
        LET sentence = sentence CLIPPED, three_digit_words CLIPPED
    END IF

    IF sentence IS NULL THEN
        LET sentence = " ZERO"
    END IF
    LET sentence = sentence CLIPPED, " AND ", str_dollars[8,9], "/100 DOLLARS"

    IF LENGTH(sentence) > 70 THEN
        LET sentence = num_dollars USING "$<<<,<<&", " AND ", str_dollars[8,9], "/100 DOLLARS"
    END IF

    RETURN sentence
END FUNCTION


FUNCTION three_digit_parse(the_number)
DEFINE  the_number CHAR(3)

    DEFINE  three_digit_words CHAR(128)
    DEFINE  tmp_words CHAR(10)

    INITIALIZE three_digit_words TO NULL

    LET tmp_words = get_hun_nits(the_number, 1)
    IF tmp_words != " ZERO" THEN
        LET three_digit_words = tmp_words CLIPPED, " HUNDRED"
    END IF

    LET tmp_words = get_tens(the_number)
    IF tmp_words != " ZERO" THEN
        LET three_digit_words = three_digit_words CLIPPED, tmp_words CLIPPED
    END IF

    IF the_number[2,2] != "1" THEN
        LET tmp_words = get_hun_nits(the_number, 3)
        IF tmp_words != " ZERO" THEN
            LET three_digit_words = three_digit_words CLIPPED, tmp_words CLIPPED
        END IF
    END IF

    RETURN three_digit_words
END FUNCTION


FUNCTION get_hun_nits(the_number, idx)
DEFINE the_number CHAR(3)
DEFINE idx SMALLINT

    CASE the_number[idx,idx]
        WHEN "0"
            RETURN " ZERO"
        WHEN "1"
            RETURN " ONE"
        WHEN "2"
            RETURN " TWO"
        WHEN "3"
            RETURN " THREE"
        WHEN "4"
            RETURN " FOUR"
        WHEN "5"
            RETURN " FIVE"
        WHEN "6"
            RETURN " SIX"
        WHEN "7"
            RETURN " SEVEN"
        WHEN "8"
            RETURN " EIGHT"
        WHEN "9"
            RETURN " NINE"
    END CASE
END FUNCTION


FUNCTION get_tens(the_number)
DEFINE the_number CHAR(3)

    DEFINE teen_words CHAR(10)

    CASE the_number[2,2]
        WHEN "0"
            RETURN " ZERO"
        WHEN "1"
            CALL get_teens(the_number) RETURNING teen_words
            RETURN teen_words
        WHEN "2"
            RETURN " TWENTY"
        WHEN "3"
            RETURN " THIRTY"
        WHEN "4"
            RETURN " FORTY"
        WHEN "5"
            RETURN " FIFTY"
        WHEN "6"
            RETURN " SIXTY"
        WHEN "7"
            RETURN " SEVENTY"
        WHEN "8"
            RETURN " EIGHTY"
        WHEN "9"
            RETURN " NINETY"
    END CASE
END FUNCTION


FUNCTION get_teens(the_number)
DEFINE the_number CHAR(3)

    CASE
        WHEN the_number[2,3] = "10"
            RETURN " TEN"
        WHEN the_number[2,3] = "11"
            RETURN " ELEVEN"
        WHEN the_number[2,3] = "12"
            RETURN " TWELVE"
        WHEN the_number[2,3] = "13"
            RETURN " THIRTEEN"
        WHEN the_number[2,3] = "14"
            RETURN " FOURTEEN"
        WHEN the_number[2,3] = "15"
            RETURN " FIFTEEN"
        WHEN the_number[2,3] = "16"
            RETURN " SIXTEEN"
        WHEN the_number[2,3] = "17"
            RETURN " SEVENTEEN"
        WHEN the_number[2,3] = "18"
            RETURN " EIGHTEEN"
        WHEN the_number[2,3] = "19"
            RETURN " NINETEEN"
    END CASE
END FUNCTION
