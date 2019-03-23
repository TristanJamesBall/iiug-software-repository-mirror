{
       PROGRAM: showkeys.4gl

        MODULE: showkeys.4gl

   DESCRIPTION: Main 4GL Program - Contains Menus

        AUTHOR: Tim Schaefer, Data Design Technologies, Inc.
                Copyright 1999 All Rights Reserved.
  
   -------------------------------------------------------------------
                                RCS LOG
       $Author: informix $
         $Date: 1999/08/11 17:38:04 $
      $Modtime:$
          $Log: showkeys.4gl,v $
          Revision 1.2  1999/08/11 17:38:04  informix
          a few last minute changes

          Revision 1.1  1999/07/24 01:13:35  informix
          Initial revision

   -------------------------------------------------------------------
}
FUNCTION show_keys()

 DEFINE ANSWER  CHAR(1)
 DEFINE fnc_ptr SMALLINT  

 OPTIONS PROMPT LINE LAST

 LET int_flag = 0
 LET ANSWER   = "Z"
 LET fnc_ptr = 0

 OPEN window w1 AT 4, 5 WITH 17 ROWS, 70 COLUMNS 
 ATTRIBUTE ( BORDER )

 # MESSAGE "ANSWER: [",ANSWER,"]"
 # SLEEP 1
 # MESSAGE ""

 WHILE ANSWER
       CASE
           WHEN ANSWER = "e"
                CLOSE WINDOW W1
                RETURN
           WHEN ANSWER = "E"
                CLOSE WINDOW W1
                RETURN
           WHEN ANSWER = "Q"
                CLOSE WINDOW W1
                RETURN
           WHEN ANSWER = "q"
                CLOSE WINDOW W1
                RETURN
           WHEN ANSWER = "P"
                LET fnc_ptr = fnc_ptr - 1 
                CALL func_mgr( fnc_ptr ) RETURNING ANSWER
           WHEN ANSWER = "p"
                LET fnc_ptr = fnc_ptr - 1 
                IF fnc_ptr <= 0 THEN LET fnc_ptr = 9 END IF
                CALL func_mgr( fnc_ptr ) RETURNING ANSWER
           WHEN ANSWER = "Z"
                LET fnc_ptr = fnc_ptr + 1 
                IF fnc_ptr > 9 THEN LET fnc_ptr = 1 END IF
                CALL func_mgr( fnc_ptr ) RETURNING ANSWER
           WHEN ANSWER = ""
                LET ANSWER = "Z"
{
		If you want to add a quick reference card to
		email to someone this is stub code for it.

           WHEN ANSWER = "M"
                CALL quick_ref_card()
                LET fnc_ptr =  1 
                IF fnc_ptr > 9 THEN LET fnc_ptr = 1 END IF
                CALL func_mgr( fnc_ptr ) RETURNING ANSWER
           WHEN ANSWER = "m"
                CALL quick_ref_card()
                LET fnc_ptr =  1 
                IF fnc_ptr > 9 THEN LET fnc_ptr = 1 END IF
                CALL func_mgr( fnc_ptr ) RETURNING ANSWER
}
           OTHERWISE 
                LET ANSWER = "Z"
       END CASE
 END WHILE

END FUNCTION

FUNCTION func_mgr( fnc_ptr )

 DEFINE fnc_ptr SMALLINT
 DEFINE ANSWER  CHAR(1)

 LET ANSWER = ""

 CASE 
      WHEN fnc_ptr = 1
           CALL scr_1()
      WHEN fnc_ptr = 2
           CALL scr_2()
      WHEN fnc_ptr = 3
           CALL scr_3()
      WHEN fnc_ptr = 4
           CALL scr_4()
      WHEN fnc_ptr = 5
           CALL scr_5()
      WHEN fnc_ptr = 6
           CALL scr_6()
      WHEN fnc_ptr = 7
           CALL scr_7()
      WHEN fnc_ptr = 8
           CALL scr_8()
      WHEN fnc_ptr = 9
           CALL scr_9()
 END CASE

 # PROMPT  "RETURN KEY - more   E/Q - Quit  P - Previous  M - Mail it"

 PROMPT  "RETURN KEY - more   E/Q - Quit  P - Previous  "
 ATTRIBUTE (REVERSE) 
 FOR ANSWER

 # MESSAGE "func_mgr: ANSWER: [",ANSWER,"]"
 # SLEEP 1
 # MESSAGE ""

 CASE
     WHEN ANSWER IS NULL
          LET ANSWER = "Z"
     WHEN ANSWER = ""
          LET ANSWER = "Z"
 END CASE

 RETURN ANSWER

END FUNCTION

FUNCTION clear_help()
 DEFINE i smallint
   FOR i = 1 to 14
       DISPLAY "                                                                      " AT i,1
   END FOR 
END FUNCTION

FUNCTION scr_1()
 CALL clear_help()
 DISPLAY "               INFORMIX Quick Reference Card                       "
          AT 1,1
 DISPLAY "                       Screen Navigation                           "
          AT 2,1
 DISPLAY "CTRL-A - Toggle INSERT/TYPEOVER MODE                               "
          AT 3,1
 DISPLAY "CTRL-D - Delete text from cursor to end of line                    "
          AT 4,1
 DISPLAY "CTRL-H - Moves cursor one space to the LEFT inside a field.        "
          AT 5,1
 DISPLAY "CTRL-L - Moves cursor one space to the RIGHT inside a field.       "
          AT 6,1
 DISPLAY "CTRL-R - Refreshes and redisplays the screen.                      "
         AT 7,1
 DISPLAY "CTRL-X - Deletes text at cursor pulling towards cursor.            "
         AT 8,1
 DISPLAY "CTRL-G - Ends Input, and tells system to QUERY, INSERT or UPDATE.  "
         AT 9,1
 DISPLAY "CTRL-T - This General Help window                                  "
         AT 10,1
 DISPLAY "CTRL-O - Context-sensitive help when in a screen field             "
         AT 11,1
 DISPLAY "CTRL-C - Abort input processing and return to menu                 "
         AT 12,1
 DISPLAY "DELETE - If keyboard mapped same as CTRL-C                         "
         AT 13,1
 DISPLAY "CTRL-E - CLEAR FORM                                                "
         AT 14,1
 DISPLAY "CTRL-F / CTRL-B  - Page forward and backward in scroll windows     "
         AT 15,1
END FUNCTION

FUNCTION scr_2()
 CALL clear_help()
 DISPLAY "               INFORMIX Quick Reference Card                       "
          AT 1,1
 DISPLAY "                       Screen Navigation                           "
          AT 2,1
 DISPLAY "                                                                   "
          AT 3,1
 DISPLAY "ARROW KEYS - Move you through the screen form back or forward      "
          AT 4,1
 DISPLAY "             through the fields.                                   "
          AT 5,1
 DISPLAY "TAB KEY    - Works the same as the arrow keys.                     "
          AT 6,1
 DISPLAY "BACKSPACE  - Should be mapped to CTRL-H.                           "
         AT 7,1
 DISPLAY "RETURN KEY - Works in \"NEXT FIELD\" Mode on INPUT, Accept on Menus"
         AT 8,1
 DISPLAY "                                                                   "
         AT 9,1
 DISPLAY "INSERT, HOME, PAGE-UP, PAGE-DOWN, DELETE, END and FUNCTION KEYS:   "
         AT 10,1
 DISPLAY "    Are not enabled, but the Delete Key may be mapped to the       "
         AT 11,1
 DISPLAY "    Interrupt Key in your stty setup, and allow the same action    "
         AT 12,1
 DISPLAY "    as the CTRL-C Key combination.                                 "
         AT 13,1
 DISPLAY "                                                                   "
         AT 14,1
 DISPLAY "    The CONTROL-G KEY IS USED IN PLACE OF THE ESC KEY              "
         AT 15,1

END FUNCTION

FUNCTION scr_3()
 CALL clear_help()
 DISPLAY "               INFORMIX Quick Reference Card                       "
         AT 1,1
 DISPLAY "                       Query Operators                            "
         AT 2,1
 DISPLAY "                                                                   "
         AT 3,1
 DISPLAY "Query - Symbol   Description           Data Types    Pattern     " 
         AT 4,1
 DISPLAY "          =      equal to                   ALL        =x        " 
         AT 5,1
 DISPLAY "          >      greater than               ALL        >x        " 
         AT 6,1
 DISPLAY "          <      less than                  ALL        <x        " 
         AT 7,1
 DISPLAY "          >=     greater than or equal to   ALL        >=x       " 
         AT 8,1
 DISPLAY "          <=        less than or equal to   ALL        <=x       " 
         AT 9,1
 DISPLAY "          <>     not equal to               ALL        <>x       " 
         AT 10,1
 DISPLAY "          :      range                      ALL        x:y       " 
         AT 11,1
 DISPLAY "          *      wildcard for any string    CHAR     *x x* * *X* " 
         AT 12,1
 DISPLAY "          ?      single character wildcard  CHAR   ?x x? ?x? x?? "
         AT 13,1
 DISPLAY "          |      or                         ALL        a|b...    " 
         AT 14,1
 DISPLAY "                                                                   "
         AT 15,1

END FUNCTION

FUNCTION scr_4()
 CALL clear_help()
 DISPLAY "Query - Gather information from the data base with filters         "
         AT 1,1
 DISPLAY "                                                                   "
         AT 2,1
 DISPLAY "   INFORMIX software will create a \"query\" input-line at the     "
         AT 3,1
 DISPLAY "   bottom of the screen if your query takes up more space than the "
         AT 4,1
 DISPLAY "   field you are in will allow.  This is a built-in feature.    "
         AT 5,1
 DISPLAY "                                                                   "
         AT 6,1
 DISPLAY "   Simply enter a range  ( 08/09/93:08/23/93  13..43  Aur*..Theo* )"
         AT 7,1
 DISPLAY "   if you like, or a wildcard , i.e Johns* for Johnson, Johnston,  "
         AT 8,1
 DISPLAY "   when you see the \"[\" appear at the bottom of the screen. You  "
         AT 9,1
 DISPLAY "   can create ranges and filters on as many fields as you like and "
         AT 10,1
 DISPLAY "   or an absolute value, then press the ESC key.  The query is then"
         AT 11,1
 DISPLAY "   processed by the software and data then searched for.           "
         AT 12,1
 DISPLAY "                                                                   "
         AT 13,1
 DISPLAY "NOTE: The \"[\" may not appear with the query at the bottom of the "
         AT 14,1
 DISPLAY "      if the field delimiters in your screen are hidden.           "
         AT 15,1

END FUNCTION

FUNCTION scr_5()
 CALL clear_help()
 DISPLAY "Next/Prior - Get the  Next or Prior row of data in a SELECTed set  "
         AT 1,1
 DISPLAY "                                                                   "
         AT 2,1
 DISPLAY "        When you search for a \'set\' of data, or information, the "
         AT 3,1
 DISPLAY "        system pulls up data into what\'s known as the \'active\'  "
         AT 4,1
 DISPLAY "        or SELECTed set\'.                                         "
         AT 5,1
 DISPLAY "                                                                   "
         AT 6,1
 DISPLAY "        Next - Get the next row in the data base matching the query"
         AT 7,1
 DISPLAY "               you made.                                           "
         AT 8,1
 DISPLAY "        Prior - Get the previous or prior row in the data base that"
         AT 9,1
 DISPLAY "                matches the query you made.                        "
         AT 10,1
 DISPLAY "                                                                   "
         AT 11,1
 DISPLAY "                                                                   "
         AT 12,1
 DISPLAY "                                                                   "
         AT 13,1
 DISPLAY "                                                                   "
         AT 14,1
 DISPLAY "                                                                   "
         AT 15,1
END FUNCTION

FUNCTION scr_6()
 CALL clear_help()
 DISPLAY "Add/Input  -  Add data to the data base                            "
         AT 1,1
 DISPLAY "                                                                   "
         AT 2,1
 DISPLAY "     Adding data to the data base is done by pressing the ESC key  "
         AT 3,1
 DISPLAY "     after entering data when you have selected the \"Add\" option "
         AT 4,1
 DISPLAY "     or \"Input\" option from the menu.                            "
         AT 5,1
 DISPLAY "                                                                   "
         AT 6,1
 DISPLAY "     This is also known as \"INSERTing\" data INTO the data base.  "
         AT 7,1
 DISPLAY "                                                                   "
         AT 8,1
 DISPLAY "     To ABORT inputting data, and restore the screen, simply press "
         AT 9,1
 DISPLAY "     the DELETE key, if your keyboard allows it, or the CTRL-C key "
         AT 10,1
 DISPLAY "     combination, and you will return to the menu.                 "
         AT 11,1
 DISPLAY "                                                                   "
         AT 12,1
 DISPLAY "                                                                   "
         AT 13,1
 DISPLAY "                                                                   "
         AT 14,1
 DISPLAY "                                                                   "
         AT 15,1

END FUNCTION

FUNCTION scr_7()
 CALL clear_help()
 DISPLAY "Update - Update data in the data base                            "
         AT 1,1
 DISPLAY "                                                                   "
         AT 2,1
 DISPLAY "     Updating data means you are CHANGING data that is already in  "
         AT 3,1
 DISPLAY "     the data base.  Query for the record(s) you want to change,   "
         AT 4,1
 DISPLAY "     then choose this option from the menu.  The screen will then  "
         AT 5,1
 DISPLAY "     be in \"INPUT\" mode, allowing you to edit and change the     "
         AT 6,1
 DISPLAY "     record.  Press the ESC key to submit the changes, or the      "
         AT 7,1
 DISPLAY "     DELETE key, or CTRL-C to ABORT.  On ABORT, the record is left "
         AT 8,1
 DISPLAY "     the way it was.   If you try to UPDATE a record you have just "
         AT 9,1
 DISPLAY "     ADDed you won\'t be able to find it because it is NOT a part  "
         AT 10,1
 DISPLAY "     of the SELECTed SET.  Query first for the record you just add-"
         AT 11,1
 DISPLAY "     ed, and then go into UPDATE mode.                             "
         AT 12,1
 DISPLAY "                                                                   "
         AT 13,1
 DISPLAY "                                                                   "
         AT 14,1
 DISPLAY "                                                                   "
         AT 15,1

END FUNCTION

FUNCTION scr_8()
 CALL clear_help()
 DISPLAY "Delete - Delete data from the data base                            "
         AT 1,1
 DISPLAY "                                                                   "
         AT 2,1
 DISPLAY "       If you have permission from the data base, you can delete   "
         AT 3,1
 DISPLAY "       data you have queried.  At certain specific times you may or"
         AT 4,1
 DISPLAY "       may not have the ability to delete a record in the data base"
         AT 5,1
 DISPLAY "       because of either data base permissions or because the soft-"
         AT 6,1
 DISPLAY "       ware has been programmed a certain way for the business     "
         AT 7,1
 DISPLAY "       rules in effect.  Data that has been deleted CANNOT be re-  "
         AT 8,1
 DISPLAY "       covered, so use special care when deciding to use this      "
         AT 9,1
 DISPLAY "       option.                                                     "
         AT 10,1
 DISPLAY "            Deleting or Adding data after you\'ve made a query does "
         AT 11,1
 DISPLAY "        not disappear or reappear unless you re-query the data."
         AT 12,1
 DISPLAY "        Updates will show their changes though, because you are   "
         AT 13,1
 DISPLAY "        working with an \'active\' set of data.    "
         AT 14,1
 DISPLAY "                                                                   "
         AT 15,1

END FUNCTION

FUNCTION scr_9()
 CALL clear_help()
 DISPLAY "View   - View TEXT data type fields                                "
         AT 1,1
 DISPLAY "                                                                   "
         AT 2,1
 DISPLAY "  A menu with the option \"View\" will be present only if you are "
         AT 3,1
 DISPLAY "  using fields that are known as \"BLOB\" data-types.  BLOB stands "
         AT 4,1
 DISPLAY "  for Binary Large OBject, and allows you to store virtually an un-"
         AT 5,1
 DISPLAY "  limited amount of ASCII text in this field.  Consequently, this  "
         AT 6,1
 DISPLAY "  field has to be treated differently than the rest.  You couldn\'t"
         AT 7,1
 DISPLAY "  show ALL the data stored in this field under normal viewing, so  "
         AT 8,1
 DISPLAY "  the \"View\" option is used to let you \"!\" and display the data. "
         AT 9,1
 DISPLAY "                                                                   "
         AT 10,1
 DISPLAY "  Keep in mind you are only viewing the data and not able to save it"
         AT 11,1
 DISPLAY "  unless you \":w file\" to a UNIX file.  This data is in the data "
         AT 12,1
 DISPLAY "  base, and can only be changed with the \"Update\" option.  When  "
         AT 13,1
 DISPLAY "  you are finished viewing the data, press the CTRL-C key to return"
         AT 14,1
 DISPLAY "  to the control menu.                                             "
         AT 15,1

END FUNCTION

{
  emailing the quick_ref_card:

  you have to modify a few things here, but this works
  quite well if you set it up.

}
FUNCTION quick_ref_card() 

    DEFINE asgn_file_nm char(120)
    DEFINE mail_nm        char(125)
    DEFINE i                smallint
    DEFINE j                smallint
    DEFINE ans1             char(1)
    DEFINE usr_id           char(8)
    DEFINE numargs          smallint
    DEFINE runstring            CHAR(125)
    DEFINE home_dir             CHAR(125)

    INITIALIZE asgn_file_nm, runstring, usr_id TO NULL
    LET numargs = 0
{
    CALL get_usr_id( numargs ) RETURNING usr_id
}
    LET home_dir = "/place where my quick reference card exists"
    LET asgn_file_nm = home_dir clipped,"/quickref.card"
    LABEL mail_2_you:
    INITIALIZE mail_nm TO NULL
    PROMPT "UNIX E-Mail Quick Reference Card to: " for mail_nm
    ATTRIBUTE ( REVERSE )
    PROMPT "Is this correct ? Y/N/Q :" for ans1
    CASE
           when ans1 matches "[Yy]"
                exit case
           when ans1 matches "[Nn]"
                goto mail_2_you
           when ans1 matches "[Qq]"
                return
           otherwise
                goto mail_2_you
    END CASE

    IF mail_nm IS NULL THEN
       MESSAGE "Quick Reference Card is coming to YOU, ", usr_id
       LET runstring = "mailx -s \"INFORMIX Quick Reference Card \" < ",
                       asgn_file_nm clipped, " ", usr_id
       RUN runstring WITHOUT WAITING   
    ELSE
       LET runstring = "mailx -s \"INFORMIX Quick Reference Card \" < ",
                       asgn_file_nm clipped, " ", mail_nm clipped
       RUN runstring WITHOUT WAITING  
    END IF
   
END FUNCTION

