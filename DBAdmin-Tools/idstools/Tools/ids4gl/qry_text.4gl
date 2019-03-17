{
   -------------------------------------------------------------------
        MODULE: qry_text.4gl

   DESCRIPTION: Use this function to display your SQL strings 
                used to build queries 

        AUTHOR: Tim Schaefer, Data Design Technologies, Inc.
                Copyright 1999 All Rights Reserved.
   -------------------------------------------------------------------
                                RCS LOG
       $Author: informix $
         $Date: 1999/07/24 01:59:47 $
      $Modtime:$
          $Log: qry_text.4gl,v $
          Revision 1.1  1999/07/24 01:59:47  informix
          Initial revision

   -------------------------------------------------------------------
}

FUNCTION disp_qtext( qry_text ) 

DEFINE qry_text CHAR(2000)
DEFINE i SMALLINT
DEFINE j SMALLINT
DEFINE k SMALLINT
DEFINE l SMALLINT
DEFINE m SMALLINT
DEFINE ANS    CHAR(1)
DEFINE q_text_cmp    CHAR(60)
DEFINE str_len SMALLINT

DEFINE q_txt_arr ARRAY[500] OF RECORD
       q_text_row     CHAR(60)
   END RECORD

    FOR i  = 1 to 500
	    LET q_txt_arr[i].q_text_row = ""
    END FOR 

    LET str_len = LENGTH(qry_text) 

   OPEN WINDOW qry_text AT 6,6 WITH FORM "qry_text" 

    LET i = 1
    LET j = 1
    FOR m = 1 TO str_len
        LET q_txt_arr[i].q_text_row[j] = qry_text[m]
        LET j = j + 1
         IF j = 61 THEN 
            LET j = 1 
            LET i = i + 1 
        END IF
        IF i > 500 THEN 
           LET i = 500 
           EXIT FOR 
        END IF
    END FOR

    CALL set_count(i)

	DISPLAY  "String Size [" , str_len , "]" AT 2,1

	DISPLAY ARRAY q_txt_arr TO qtxt_scr_arr.*

     PROMPT "Press RETURN to continue " FOR ANS

      CLOSE WINDOW qry_text

END FUNCTION
