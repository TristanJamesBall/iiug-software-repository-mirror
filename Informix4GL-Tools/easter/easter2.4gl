DEFINE YR, a, b, c, d, e, x, y, t INTEGER

PROMPT "Which year (Enter 0 to stop) ? " FOR YR 

WHILE YR != 0

   LET a = YR MOD 19
   LET b = YR MOD 4
   LET c = YR MOD 7
   
   CASE 
      WHEN YR < 1700
	 ERROR "Year to small"
      WHEN YR < 1800
	 LET x = 23
	 LET y = 3
      WHEN YR < 1900
	 LET x = 23
	 LET y = 4
      WHEN YR < 2100
	 LET x = 24
	 LET y = 5
      WHEN YR < 2200
	 LET x = 24
	 LET y = 6
      WHEN YR < 2300
	 LET x = 25
	 LET y = 0
      OTHERWISE
	 error "Annee trop grande"
	 #error "Year to big"
   END CASE
   LET d = (19 * a + x) MOD 30
   LET e = (2 * b + 4 * c + 6 * d + y) MOD 7
   LET t = d + e + 22
   DISPLAY "In ", YR
   IF t < 31 THEN
      DISPLAY "Easter is on March ", t
   ELSE
      LET t = t - 31
      IF t = 26 THEN 
	 LET t = 19
      END IF
      IF t = 25 AND d = 28 AND e = 6 AND a > 10 THEN
         LET t = 18
      END IF
      DISPLAY "Easter is on April ", t
   END IF

   PROMPT "Which year (Enter 0 to stop) ? " FOR YR

END WHILE


