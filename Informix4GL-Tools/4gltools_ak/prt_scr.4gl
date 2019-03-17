################################################################################
# Program  : prt_scr.4gl
# Title    : Print Screen
# Author   : Art S. Kagel
# Date     : 2/19/94 Rewrite
#
# Purpose  : To print the current screen.
#	   : Uses the box_funcs functions.
# 
{ 

RCS Header
----------
$Header: /home/kagel/.mine/RCS/prt_scr.4gl,v 1.2 1994/02/18 15:34:44 kagel Exp kagel $

RCS Log
-------
$Log: prt_scr.4gl,v $
# Revision 1.2  1994/02/18  15:34:44  kagel
# Fixed printer assignment.
# Now allow fgl_prtscr() to handle this.
#
}
################################################################################

DATABASE document

DEFINE rcs_header CHAR(200),
       printer CHAR(18),
       msg CHAR(80)

FUNCTION prt_scr()
 
     LET rcs_header = "$Header: /home/kagel/.mine/RCS/prt_scr.4gl,v 1.2 1994/02/18 15:34:44 kagel Exp kagel $"


    INITIALIZE printer TO NULL

    #####################################################
    # CALL LOW-LEVEL PRINT FUNCTION WITH SELECTED PRINTER
    #####################################################
    CALL fgl_prtscr( )
    IF STATUS = 0 THEN
      LET msg = "Screen Image Sent To `",printer CLIPPED,"' Printer."
      CALL q_warnbox( msg )
    ELSE
      CALL q_warnbeep( "An Error Occurred Printing Screen!" )
    END IF

    RETURN STATUS
END FUNCTION

{
	create table printers (
	pr_id serial,
	pr_name char(30),
	pr_desc char(30)
        );
        create unique index i_printers on printers( pr_id );
        create index i2_printers on printers( pr_name );
}

###############
# Zoom Printers
###############
FUNCTION zoom_printers()
  DEFINE
    entry array[100] of record 
        id LIKE printers.pr_id,
        name LIKE printers.pr_name,
        desc LIKE printers.pr_desc,
    end record,
    curr_row SMALLINT


  DECLARE print_curs CURSOR FOR
    SELECT UNIQUE pr_id, pr_name, pr_desc
        FROM     printers
        ORDER BY pr_id
  IF SQLCA.SQLCODE <> 0 THEN
    CALL q_warnbeep( "Error Occurred Declaring Print Cursor!" )
    RETURN
  END IF

  LET curr_row = 1

  FOREACH print_curs INTO entry[curr_row].*

    IF SQLCA.SQLCODE < 0 THEN
      CALL q_warnbeep( "Error Fetching Print Cursor!" )
      RETURN
    END IF
    LET curr_row = curr_row + 1
  END FOREACH

  IF SQLCA.SQLCODE < 0 THEN
    CALL q_warnbeep( "Error Opening Print Cursor!" )
    RETURN
  END IF
   
  LET curr_row = curr_row - 1

  IF curr_row > 0 THEN
    LET entry = pick_list( entry, curr_row ) # Any handy pick list function
    IF entry[1] != "X" THEN
      LET printer = entry
    END IF
    CLOSE print_curs
  ELSE
    CALL q_warnbeep( "No Printers Currently Exist In Database!" )
  END IF
  
END FUNCTION
