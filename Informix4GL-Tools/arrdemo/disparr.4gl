DATABASE stores

GLOBALS "d4_globals.4gl"

FUNCTION statehelp(s_posn)
#
#  This function controls the state array pop-up help screen.
#  It use a WHILE statement to keep the user in the array until
#  the ACCEPT or INTERRUPT is pressed.  The users key strokes are
#  captured using the fgl_getkey FUNCTION that is included in the
#  usr_funcs.c module from Dave Snyder.  Note: if you are using 
#  release 4.1 of 4GL, do not include usr_funcs.c in the compile.
#  The captured key stroke is stored in the variable key_pressed.
#  The value of key_pressed is than compared to value for various
#  function keys and arrow keys using the fgl_keyval function
#  that returns the value for a key name such as 'DOWN', 'UP', etc.
#  When a key stroke is matched to a key, the appropriate function 
#  is called to perform the display array like action on screen.
#

    DEFINE s_posn SMALLINT,
           key_pressed INTEGER,
           goto_strg CHAR(1),
           exit_xref SMALLINT

    LET scrsize = 7
    LET arr_pntr = s_posn
    LET exit_xref = FALSE

    DISPLAY "Move cursor using F3, F4, and arrow keys; press ESC to select state" AT 1,1

    OPEN WINDOW w_state AT 8,37 
       WITH FORM "state_list" 
       ATTRIBUTE (BORDER, RED, FORM LINE 2)

    CALL show_page()
   
    WHILE TRUE

        LET key_pressed = fgl_getkey()

        CASE
           WHEN key_pressed = fgl_keyval("DOWN") OR
                key_pressed = fgl_keyval("CONTROL-M")
                CALL line_down()
           WHEN key_pressed = fgl_keyval("UP")
                CALL line_up()
           WHEN key_pressed = fgl_keyval("F4")
                CALL page_down()
           WHEN key_pressed = fgl_keyval("F3")
                CALL page_up()
           WHEN key_pressed = fgl_keyval("ACCEPT")
                LET exit_xref = TRUE
                EXIT CASE
           #
           #  These two when clauses handle the user pressing
           #  'a-z' or 'A-Z', allowing the array pointer to
           #  jump to the appropriate starting position in the
           #  array for that letter.
           #
           WHEN key_pressed > 96 AND key_pressed < 123
                LET goto_strg = ASCII key_pressed
                LET goto_strg = UPSHIFT(goto_strg)
                CALL get_pos(goto_strg) RETURNING s_posn
                IF s_posn > 0 THEN
                   LET arr_pntr = s_posn
                   CALL show_page()
                END IF
           WHEN key_pressed > 64 AND key_pressed < 91
                LET goto_strg = ASCII key_pressed
                CALL get_pos(goto_strg) RETURNING s_posn
                IF s_posn > 0 THEN
                   LET arr_pntr = s_posn
                   CALL show_page()
                END IF
           WHEN key_pressed = fgl_keyval("INTERRUPT")
                MESSAGE "Aborting..."
                LET exit_xref = TRUE
                EXIT CASE
           OTHERWISE
                ERROR ""
        END CASE

        IF exit_xref THEN
           LET p_customer.state = p_state[arr_pntr].code
           EXIT WHILE
        END IF
     
    END WHILE

    CLOSE WINDOW w_state
    DISPLAY BY NAME p_customer.state ATTRIBUTE (MAGENTA)

END FUNCTION


FUNCTION line_down()
#
#  This function handles downward movement in the screen array
#  a line at a time.  It also provides the visual display of 
#  movement by setting the display attribute of the current line
#  to normal, and that of the next to reverse.  In the case where
#  the next line is not on the current screen page, the screen array
#  is pushed up one line using SCROLL statement.  If the user is on
#  last line of the screen array when down arrow or return is pressed,
#  the screen array is returned to the first page.                  
#

    IF arr_pntr + 1 > state_cnt THEN
       LET arr_pntr = 1 
       CALL show_page()
       RETURN
    END IF

    DISPLAY p_state[arr_pntr].code, p_state[arr_pntr].sname
         TO s_state[scrline].code, s_state[scrline].sname 
       ATTRIBUTE (NORMAL)

    LET arr_pntr = arr_pntr + 1

    IF scrline + 1 > scrsize THEN
       SCROLL s_state.* UP
    ELSE
       LET scrline = scrline + 1
    END IF

    DISPLAY p_state[arr_pntr].code, p_state[arr_pntr].sname
         TO s_state[scrline].code, s_state[scrline].sname 
       ATTRIBUTE (REVERSE)

END FUNCTION


FUNCTION line_up()
#
#  This function handles upward movement in the screen array
#  a line at a time.  It also provides the visual display of 
#  movement by setting the display attribute of the current line
#  to normal, and that of the previous to reverse.  In the case where
#  the next line is not on the current screen page, the screen array
#  is pushed down one line using SCROLL statement.  If the user is on
#  first line of the screen array when up arrow is pressed, the screen 
#  array is postioned on the last page.                  
#
    IF arr_pntr - 1 < 1 THEN
       IF state_cnt < scrsize THEN
          LET arr_pntr = 1
       ELSE
          LET arr_pntr = state_cnt - (scrsize - 1)
       END IF
       CALL show_page()
       RETURN
    END IF

    DISPLAY p_state[arr_pntr].code, p_state[arr_pntr].sname
         TO s_state[scrline].code, s_state[scrline].sname 
       ATTRIBUTE (NORMAL)

    LET arr_pntr = arr_pntr - 1

    IF scrline - 1 < 1 THEN
       SCROLL s_state.* DOWN
    ELSE
       LET scrline = scrline - 1
    END IF

    DISPLAY p_state[arr_pntr].code, p_state[arr_pntr].sname
         TO s_state[scrline].code, s_state[scrline].sname 
       ATTRIBUTE (REVERSE)

END FUNCTION


FUNCTION show_page()
#
#  This fuction displays a full screen of array records with the attribute
#  set to normal.  The first line on screen is then displayed in reverse.
#

    DEFINE n,s SMALLINT

    CLEAR FORM 
    LET n = arr_pntr

    FOR s = 1 TO scrsize
        DISPLAY p_state[n].code, p_state[n].sname
             TO s_state[s].code, s_state[s].sname ATTRIBUTE (NORMAL)
        LET n = n + 1
        IF n > state_cnt THEN
           EXIT FOR
        END IF
    END FOR

    DISPLAY p_state[arr_pntr].code, p_state[arr_pntr].sname
         TO s_state[1].code, s_state[1].sname ATTRIBUTE (REVERSE)

    LET scrline = 1

END FUNCTION


FUNCTION page_down()
#
#  This function emulates the Informix page down capibility for screen
#  arrays.  It first determines if the next page will exceed the number
#  of elements in the array and returns to the first page if this is
#  true.  Otherwise, the starting postion of the next page is determined
#  and the show_page() function is used to display the next page.
#

    IF (arr_pntr - scrline + 1) + scrsize > state_cnt THEN
       LET arr_pntr = 1
    ELSE
       LET arr_pntr = (arr_pntr - scrline + 1) + scrsize
    END IF

    CALL show_page()
 
END FUNCTION


FUNCTION page_up()
#
#  This function emulates the Informix page up capibility for screen
#  arrays.  It first determines if the previous page is outside of the     
#  array bounds, the last page is displayed.  Otherwise, the starting 
#  postion of the previous page is determined and the show_page() 
#  function is used to display the previous page.
#
    IF arr_pntr = 1 THEN
       IF state_cnt < scrsize THEN
          LET arr_pntr = 1
       ELSE
          LET arr_pntr = state_cnt - (scrsize - 1)
       END IF
    ELSE
       IF (arr_pntr - scrline + 1) - scrsize < 1 THEN
          LET arr_pntr = 1
       ELSE
          LET arr_pntr = (arr_pntr - scrline + 1) - scrsize
       END IF
    END IF

    CALL show_page()

END FUNCTION


FUNCTION get_pos(match_chars)
#
#  This function used to determine the postion in the array of a users
#  selection.  It checks the first two characters of a string for a match
#  in the array.  After the first character is matched it continues matching
#  for the second character until a match is found or the value of the first
#  character changes.  After the second match, the position is returned.
#  Visually, what occurs is that if a user types 'AS' and there is no value
#  matching 'AS' in the array, the pointer is set to the position for the
#  last row of the array that has 'A' as it's initial letter.
#

    DEFINE match_chars CHAR(2),
           x SMALLINT,
           hold_pos SMALLINT,
           first_char CHAR(1),
           second_char CHAR(1)

    LET hold_pos = 0

    FOR x = 1 TO state_cnt
  
        LET first_char = p_state[x].code[1,1]
        LET second_char = p_state[x].code[2,2]
        IF match_chars[1,1] = first_char THEN
           IF hold_pos = 0 THEN
              LET hold_pos = x
           END IF
           IF match_chars[2,2] = second_char THEN 
              RETURN x
           ELSE
              LET hold_pos = x
           END IF
        END IF

    END FOR

    IF hold_pos > 0 THEN
       RETURN hold_pos
    ELSE
       RETURN 0
    END IF

END FUNCTION


FUNCTION state_not_valid()
#
#  This function queries the state table to determine if the state code
#  the user entered is valid.  If the state code is not found or the
#  user left the field blank or null, the function returns TRUE, indicating
#  that the statehelp() function should be called.
#

    DEFINE state_test SMALLINT

    LET state_test = 0

    IF p_customer.state IS NULL OR p_customer.state = "  " THEN
       RETURN FALSE
    END IF

    SELECT COUNT(*) INTO state_test FROM state
     WHERE code = p_customer.state

    IF state_test THEN
       RETURN FALSE
    ELSE
       RETURN TRUE
    END IF

END FUNCTION
