MAIN

    DEFINE i INTEGER
    DEFINE j INTEGER
    DEFINE n1 CHAR(2)
    DEFINE n2 CHAR(2)
    DEFINE c1 CHAR(18)
    DEFINE c2 CHAR(18)

    FOR i = 0 TO (26 * 26 - 1)
        LET n1 = basic_name(i)
        LET c1 = CURSOR_NAME(n1)
        FOR j = i + 1 TO (26 * 26 - 1)
            LET n2 = basic_name(j)
            LET c2 = CURSOR_NAME(n2)
            IF c1 = c2 THEN
                DISPLAY n1, " & ", n2
            END IF
        END FOR
    END FOR

END MAIN

FUNCTION basic_name(i)

    DEFINE i INTEGER
--  DEFINE j INTEGER
--  DEFINE k INTEGER
--  DEFINE c1 CHAR(1)
--  DEFINE c2 CHAR(1)
    DEFINE s CHAR(2)

--  LET j = (i / 26) + ORD("a")
--  LET k = (i MOD 26) + ORD("a")
--  LET c1 = ASCII(j)
--  LET c2 = ASCII(k)
--  LET s = c1, c2
    LET s = ASCII((i / 26) + ORD("a")), ASCII((i MOD 26) + ORD("a"))

    RETURN s

END FUNCTION

