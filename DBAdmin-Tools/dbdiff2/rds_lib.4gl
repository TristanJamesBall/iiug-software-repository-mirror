# lib_4gl.4gl
# 4GL-RDS routines which emulate the lib_c.c routines.
# Kerry Sainsbury 1994.

FUNCTION translate(l_old, l_new, l_in)
DEFINE   l_old            CHAR(256),
         l_new            CHAR(256),
         l_in             CHAR(512),
         l_cnt            SMALLINT,
         l_oldlth         SMALLINT,
         l_difflth        SMALLINT,
         l_for            SMALLINT,
         i                SMALLINT

   LET l_cnt = LENGTH(l_in)
   LET l_oldlth = LENGTH(l_old)
   LET l_difflth = l_old - LENGTH(l_new)
   LET l_for = l_cnt - l_oldlth
   FOR i = 1 TO l_for
      IF l_in[i, i+l_oldlth-1]=l_old CLIPPED THEN
         IF i > 1 THEN
            LET l_in = l_in[1,i-1],l_new CLIPPED,
                l_in[i+l_oldlth,l_cnt] CLIPPED
         ELSE
            LET l_in = l_new CLIPPED,
                l_in[i+l_oldlth,l_cnt] CLIPPED
         END IF
         LET l_for = l_for - l_difflth
         LET l_cnt = l_cnt - l_difflth
         LET i = i - l_difflth
      END IF
   END FOR
   RETURN l_in
END FUNCTION


FUNCTION fle_acc(serverfle, dummy) 
DEFINE   serverfle        CHAR(80),     # dbdiff2 compatability parameters
         dummy            INTEGER

DEFINE   l_unix_cmd       CHAR(300)

DEFINE   l_text           CHAR(300),
         l_tempfile       CHAR(100),
         l_delimiters     CHAR(6),
         l_delim          CHAR(1),
         i                INTEGER

   LET l_unix_cmd = "cat ", serverfle CLIPPED," 2>&1 > /dev/null | grep shutup"
   RUN l_unix_cmd RETURNING i
   IF i !=0 THEN
      RETURN 1
   END IF

   LET l_unix_cmd = "cat ", serverfle CLIPPED

   WHENEVER ANY ERROR CONTINUE  # It's a bit ugly I know..
   DROP TABLE picklist
   CREATE TEMP TABLE picklist
         (ptext   char(300),
          pline   serial) WITH NO LOG
   WHENEVER ANY ERROR STOP

   LET l_tempfile = "/tmp/",fgl_getenv("LOGNAME") CLIPPED, TIME,".tmp"

   LET l_delimiters = ASCII(94),ASCII(92),ASCII(96),ASCII(124),ASCII(126),
                      ASCII(95)
   FOR i = 1 TO 6
      LET l_delim = l_delimiters[i]
      LET l_text = l_unix_cmd CLIPPED,
                 " | sed -e 's/$/",l_delim,"0",l_delim,"/' > ", l_tempfile
      RUN l_text
      WHENEVER ANY ERROR CONTINUE
      LOAD FROM l_tempfile DELIMITER l_delim
      INSERT INTO picklist 
      WHENEVER ANY ERROR STOP
      IF status =0 THEN
         LET i = 999
         EXIT FOR
      END IF
   END FOR

   IF i != 999 THEN
      ERROR "ERROR: open_flat() is unable to process ASCII file ", l_tempfile CLIPPED
      SLEEP 5
#     LET l_unix_cmd = "ERROR: open_flat() is unable to process an ASCII file ",
#                      "which contains all of the following characters: ",
#                       l_delimiters CLIPPED,". Please advise your support ",
#                       "company of this error and suggest they look in the ",
#                       "file ",l_tempfile CLIPPED,"."
#     CALL message_prompt(l_unix_cmd, "")
      RETURN 1
   END IF

   DECLARE flat_curs CURSOR FOR
    SELECT ptext, pline FROM picklist
     ORDER BY pline
   OPEN flat_curs
   IF status !=0 THEN
      RETURN 1
   END IF

   LET l_text = "rm -f ",l_tempfile
   RUN l_text WITHOUT WAITING
   RETURN 1

END FUNCTION


FUNCTION read_line(dummy1, dummy2)
DEFINE   dummy1           CHAR(80),
         dummy2           INTEGER
DEFINE   l_text           CHAR(300),
         l_retcode        SMALLINT

   FETCH flat_curs INTO l_text
   IF status !=0 THEN
      LET l_text = ""
      LET l_retcode = 0
   ELSE
      LET l_retcode = 1
   END IF
   IF l_text IS NULL THEN LET l_text = " " END IF

   RETURN l_text, l_retcode
END FUNCTION
