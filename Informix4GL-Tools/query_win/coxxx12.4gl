# $Id: coxxx12.4gl,v 1.1 1994/05/08 12:39:05 ver4 Exp $
{******************************************************************************
*    Filename: coxxx12.4gl                                                    *
*    System  : Eunice 4GL - Library Module                                    *
*    Purpose : check if the interrupt key has been pressed                    *
*    Returns : TRUE/FALSE                                                     *
*    Author  : Unknown                                                        *
*                                                                             *
******************************************************************************}

#! check_del(message) RETURNs TRUE/FALSE
#!               - Checks if the interrupt key (usually DEL, but
#!                 possibly CONTROL-C) has been pressed. 
#!               - Displays "message" if true, and returns TRUE/FALSE
#!

FUNCTION check_del(str)

   DEFINE str CHAR(80)
	
   IF int_flag <> 0 OR quit_flag <> 0 THEN
      MESSAGE str CLIPPED
      LET int_flag = 0
      LET quit_flag = 0
      RETURN TRUE
   END IF
   RETURN FALSE

END FUNCTION
 
FUNCTION coxxx12_id()
DEFINE    l_id    CHAR(80)
LET l_id = '$Id: coxxx12.4gl,v 1.1 1994/05/08 12:39:05 ver4 Exp $'
END FUNCTION
