{
      PROGRAM: Generic help pop_up routine.
       MODULE: pop_help.4gl
      GLOBALS: NONE
       LATEST: Thu Aug  5 09:27:21 EDT 1993
  DESCRIPTION: Help pop-ups.
    DATA BASE: NONE.
       TABLES: help_system
      SCREENS: gen_hlp.per
         MAKE: include with program source code.
       AUTHOR: Tim Schaefer, 
               Copyright 1991, 1992, 1993, 1994, 1999 ALL RIGHTS RESERVED

        NOTES: Allows context-sensitive help through-out your application.
               The code generator has already mapped each field for help.
               You can still use the default help system included with 
               INFORMIX 4GL in addition to this help system.  

               To create the table necessary for this help system to work:

               create table "informix".help_system 
                 (
                   line_num smallint,
                   table_name char(20),
                   column_name char(20),
                   help_mesg char(480)
                 );

               Create the maintenance screen to use with this table, then 
               generate the 4gl source code with the mk_4gl1 code generator.  
               In the pop-up functions, select the table_name and column_name 
               from the systables and syscolumns tables.

   -------------------------------------------------------------------
                                RCS LOG
       $Author: informix $
         $Date: 1999/07/24 01:10:35 $
      $Modtime:$
          $Log: pop_help.4gl,v $
          Revision 1.1  1999/07/24 01:10:35  informix
          Initial revision

   -------------------------------------------------------------------
}

FUNCTION pop_help(tbl_name, col_name )
  DEFINE tbl_name char(20)
  DEFINE col_name char(20)
  DEFINE help_arr RECORD 
         line_num        smallint,
         help_mesg       char(480)
     END RECORD

  DEFINE i SMALLINT
  DEFINE help_avail SMALLINT
         
  DEFINE qry_txt char(500)

  WHENEVER ERROR CONTINUE

  INITIALIZE qry_txt TO NULL

  LET tbl_name = tbl_name clipped
  LET col_name = col_name clipped

  LET help_avail = 0
  LET qry_txt = "SELECT line_num, help_mesg FROM help_system ",
                " WHERE table_name  = ?  AND column_name = ? ",
                " ORDER BY line_num "

         PREPARE srch_1 FROM qry_txt
         DECLARE help_curs_1 SCROLL CURSOR FOR srch_1

            OPEN help_curs_1 USING tbl_name, col_name 
           FETCH help_curs_1 INTO help_arr.*
              IF STATUS != 0 THEN
                 LET help_avail = 1
              ELSE
                 LET help_avail = 0
              END IF

      IF help_avail = 0 THEN
         MESSAGE "ON LINE HELP FOR: ", tbl_name clipped,".",col_name clipped
                 ATTRIBUTE (REVERSE)
          OPEN WINDOW gen_hlp AT 10,10 WITH FORM "gen_hlp"  ATTRIBUTE (BORDER)
               DISPLAY help_arr.* TO hlp_msg_scr.*
               MENU "HELP "
                   COMMAND "Next" "More help on this topic"
                           FETCH NEXT help_curs_1 INTO help_arr.*
                           DISPLAY help_arr.* TO hlp_msg_scr.*
                   COMMAND "Previous" "Previous help on this topic"
                           FETCH PRIOR help_curs_1 INTO help_arr.*
                           DISPLAY help_arr.* TO hlp_msg_scr.*
                   COMMAND "Exit" "Return to Main Screen"
                           EXIT MENU
               END MENU
          CLOSE WINDOW gen_hlp
          CLOSE help_curs_1 
          MESSAGE "" 
      ELSE
          ERROR "No help available for the ",tbl_name clipped,".",
                  col_name clipped," field"
      END IF

END FUNCTION 

