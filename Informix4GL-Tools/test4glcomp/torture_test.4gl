-- @(#)Torture test for I4GL compilers
-- @(#)Also a torture test for people reading the C code
-- @(#)Also a torture test for C code reformatting programs

MAIN

    CALL f()

END MAIN

FUNCTION f()

  DEFINE s CHAR(300)
  DEFINE y INTEGER
  DEFINE i INTEGER
  DEFINE t INTEGER
  DEFINE a ARRAY[10] OF INTEGER

  DECLARE c CURSOR FOR
    SELECT Tabid FROM Systables

  OPEN WINDOW w AT 1, 1 WITH FORM "xxx"
  LET y = 0

  FOREACH c INTO t
    FOR i = 1 TO 10
       WHILE y < 1000
        MENU "ABCDEF"
        BEFORE MENU
          HIDE OPTION "B"
        COMMAND "A" "Absolutely"
          SHOW OPTION "B"
          IF a[1] THEN EXIT     MENU END IF
          IF a[1] THEN CONTINUE MENU END IF
          NEXT OPTION "E"
        COMMAND "B" "Beautiful"
          MESSAGE "Thank you"
        COMMAND "C" "Colourful"
          MESSAGE "Thank you"
        COMMAND "D" "Delicious"
          MESSAGE "Thank you"
        COMMAND "E" "Exit"
          EXIT MENU
        COMMAND "F"
          MENU "XYZ"
          COMMAND "X"
            EXIT MENU
          COMMAND "Y"
            INPUT BY NAME y WITHOUT DEFAULTS
            AFTER FIELD y
              IF a[1] THEN EXIT     FOR       END IF
              IF a[1] THEN CONTINUE FOR       END IF
              IF a[1] THEN EXIT     FOREACH   END IF
              IF a[1] THEN CONTINUE FOREACH   END IF
              IF a[1] THEN EXIT     WHILE     END IF
              IF a[1] THEN CONTINUE WHILE     END IF
              IF a[1] THEN RETURN             END IF
              IF a[1] THEN EXIT     MENU      END IF
              IF a[1] THEN CONTINUE MENU      END IF
              IF a[1] THEN EXIT     INPUT     END IF
              IF a[1] THEN CONTINUE INPUT     END IF
              IF a[1] THEN GOTO End_Label     END IF
              IF a[1] THEN GOTO Mid_Label     END IF
              CONSTRUCT BY NAME s ON y
              AFTER FIELD y
                IF a[1] THEN EXIT     FOR       END IF
                IF a[1] THEN CONTINUE FOR       END IF
                IF a[1] THEN EXIT     FOREACH   END IF
                IF a[1] THEN CONTINUE FOREACH   END IF
                IF a[1] THEN EXIT     WHILE     END IF
                IF a[1] THEN CONTINUE WHILE     END IF
                IF a[1] THEN RETURN             END IF
                IF a[1] THEN EXIT     MENU      END IF
                IF a[1] THEN CONTINUE MENU      END IF
  -- EXIT INPUT is not allowed by the compiler (error 4488)
  --            IF a[1] THEN EXIT     INPUT     END IF
  -- CONTINUE INPUT is not allowed by the compiler (error 4488)
  --            IF a[1] THEN CONTINUE INPUT     END IF
                IF a[1] THEN EXIT     CONSTRUCT END IF
                IF a[1] THEN CONTINUE CONSTRUCT END IF
                IF a[1] THEN GOTO End_Label     END IF
                IF a[1] THEN GOTO Mid_Label     END IF
                 CALL SET_COUNT(3)
                DISPLAY ARRAY a TO a.*
                ON KEY (F3)
                  IF a[1] THEN EXIT     FOR       END IF
                  IF a[1] THEN CONTINUE FOR       END IF
                  IF a[1] THEN EXIT     FOREACH   END IF
                  IF a[1] THEN CONTINUE FOREACH   END IF
                  IF a[1] THEN EXIT     WHILE     END IF
                  IF a[1] THEN CONTINUE WHILE     END IF
                  IF a[1] THEN RETURN             END IF
                  IF a[1] THEN EXIT     MENU      END IF
                  IF a[1] THEN CONTINUE MENU      END IF
                  IF a[1] THEN EXIT     DISPLAY   END IF
-- CONTINUE DISPLAY is not allowed by the compiler
--                IF a[1] THEN CONTINUE DISPLAY   END IF
-- EXIT INPUT is not allowed by the compiler (error 4488)
--                IF a[1] THEN EXIT     INPUT     END IF
-- CONTINUE INPUT is not allowed by the compiler (error 4488)
--                IF a[1] THEN CONTINUE INPUT     END IF
-- EXIT CONSTRUCT is not allowed by the compiler (error 4488)
--                IF a[1] THEN EXIT     CONSTRUCT END IF
-- CONTINUE CONSTRUCT is not allowed by the compiler (error 4488)
--                IF a[1] THEN CONTINUE CONSTRUCT END IF
                  IF a[1] THEN GOTO End_Label     END IF
                  IF a[1] THEN GOTO Mid_Label     END IF
                  INPUT ARRAY a FROM a.*
                  AFTER FIELD y
                    IF a[1] THEN EXIT     FOR       END IF
                    IF a[1] THEN CONTINUE FOR       END IF
                    IF a[1] THEN EXIT     FOREACH   END IF
                    IF a[1] THEN CONTINUE FOREACH   END IF
                    IF a[1] THEN EXIT     WHILE     END IF
                    IF a[1] THEN CONTINUE WHILE     END IF
                    IF a[1] THEN RETURN             END IF
                    IF a[1] THEN EXIT     MENU      END IF
                    IF a[1] THEN CONTINUE MENU      END IF
                    IF a[1] THEN EXIT     INPUT     END IF
                    IF a[1] THEN CONTINUE INPUT     END IF
-- EXIT DISPLAY *is* allowed by the compiler (despite error 4488)
                    IF a[1] THEN EXIT     DISPLAY   END IF
-- CONTINUE DISPLAY is not allowed by the compiler
--                  IF a[1] THEN CONTINUE DISPLAY   END IF
-- EXIT CONSTRUCT is not allowed by the compiler (error 4488)
--                  IF a[1] THEN EXIT     CONSTRUCT END IF
-- CONTINUE CONSTRUCT is not allowed by the compiler (error 4488)
--                  IF a[1] THEN CONTINUE CONSTRUCT END IF
                    IF a[1] THEN GOTO End_Label     END IF
                    IF a[1] THEN GOTO Mid_Label     END IF
LABEL Mid_label:
                    MESSAGE "You got here?  How?"
            NEXT FIELD y
                  END INPUT
                END DISPLAY
              END CONSTRUCT
            END INPUT
          COMMAND "Z"
             MESSAGE "Sucker!"
            CONTINUE MENU
          END MENU
        END MENU
      END WHILE
    END FOR
  END FOREACH
  LET y = 0

LABEL End_label:
  CLOSE WINDOW w

END FUNCTION

