{ box_funcs.4gl - Source depository for library functions to display pop-up
    message and prompt boxes.  

    WARNBOX->    Written by: ASK       Written: 8/23/92

RCS Header
----------
$Header: /home/kagel/.mine/RCS/box_funcs.4gl,v 1.9 2002/12/04 15:06:16 kagel Exp $

RCS Log
-------
$Log: box_funcs.4gl,v $
Revision 1.9  2002/12/04 15:06:16  kagel
Fixed a couple of the p_ & pt_ funcs that were incomplete and added some
comments.

Revision 1.7  2002/09/13 15:22:36  kagel
*** empty log message ***

Revision 1.6  2002/09/13 15:07:20  kagel
Looks like I added some functions.

}


DEFINE  warntext ARRAY[22] OF CHAR(70),
    warnidx, warncols INTEGER,
    warnxpos, warnypos INTEGER,
    warn_is_open INTEGER


{ Quick Functions - Functions beginning with a 'q_' are quick versions of }
{   the similarly named warnbox functions.  They allow the programmer }
{   to display a one line message box with a single function call.    }
{   For example: CALL q_warnyn( text ) is equivalent to:              }
{       CALL warninit()                                           }
{       CALL warnput( text )                                      }
{       CALL warnyn()                                             }

FUNCTION q_warnyn( script )
    DEFINE script CHAR(70)

    CALL warninit()
    CALL warnput( script )

    RETURN warnyn()
END FUNCTION

FUNCTION q_warnny( script )
    DEFINE script CHAR(70)

    CALL warninit()
    CALL warnput( script )

    RETURN warnny()
END FUNCTION

FUNCTION q_warnbox( script )
    DEFINE script CHAR(70)

    CALL warninit()
    CALL warnput( script )
    CALL warnbox()
END FUNCTION

FUNCTION q_warnbeep( script )
    DEFINE script CHAR(70)

    CALL warninit()
    CALL warnput( script )
    CALL warnsleep( 0 )
END FUNCTION

FUNCTION q_warnsleep( script, waiting )
    DEFINE script CHAR(70), waiting integer

    CALL warninit()
    CALL warnput( script )
    CALL warnsleep( waiting )
END FUNCTION

{  Pos and Pos-to Functions - Functions beginning with a 'p_' or 'pt_'}
{   are positioning versions of the similarly named warnbox functions.}
{   They allow the programmer to display a one line message box in a  }
{   positioned box with a single function call.                       }
{   For example: CALL p_warnyn( text, "T" ) is equivalent to:         }
{       CALL warninit()                                           }
{       CALL warnpostop()                                         }
{       CALL warnput( text )                                      }
{       CALL warnyn()                                             }
{   While: CALL pt_warnyn( text, 60, 5 ) is equivalent to:            }
{       CALL warninit()                                           }
{       CALL warnposx( 60 )                                        }
{       CALL warnposy( 5 )                                       }
{       CALL warnput( text )                                      }
{       CALL warnyn()                                             }

{  Pos functions. }
FUNCTION p_warnyn( script, pos )
    DEFINE script CHAR(70), pos CHAR(1)
    CALL warninit()
    IF pos = "T" THEN
        CALL warnpostop()
    ELSE
        CALL warnposbot()
    END IF
    CALL warnput( script )

    RETURN warnyn()
END FUNCTION

FUNCTION p_warnny( script, pos )
    DEFINE script CHAR(70), pos CHAR(1)
    CALL warninit()
    IF pos = "T" THEN
        CALL warnpostop()
    ELSE
        CALL warnposbot()
    END IF
    CALL warnput( script )

    RETURN warnny()
END FUNCTION

FUNCTION p_warnbox( script, pos )
    DEFINE script CHAR(70), pos CHAR(1)
    CALL warninit()
    IF pos = "T" THEN
        CALL warnpostop()
    ELSE
        CALL warnposbot()
    END IF
    CALL warnput( script )
    CALL warnbox()
END FUNCTION

FUNCTION p_warnbeep( script, pos )
    DEFINE script CHAR(70), pos CHAR(1)
    CALL warninit()
    IF pos = "T" THEN
        CALL warnpostop()
    ELSE
        CALL warnposbot()
    END IF
    CALL warnput( script )
    CALL warnsleep( 0 )
END FUNCTION

FUNCTION p_warnsleep( script, waiting, pos )
    DEFINE script CHAR(70), waiting integer, pos CHAR(1)
    CALL warninit()
    IF pos = "T" THEN
        CALL warnpostop()
    ELSE
        CALL warnposbot()
    END IF
    CALL warnput( script )
    CALL warnsleep( waiting )
END FUNCTION

{  Pos-to functions. }
FUNCTION pt_warnyn( script, xpos, ypos )
    DEFINE script CHAR(70), xpos, ypos INTEGER
    CALL warninit()
    CALL warnposxy( xpos, ypos )
    CALL warnput( script )

    RETURN warnyn()
END FUNCTION

FUNCTION pt_warnny( script, xpos, ypos )
    DEFINE script CHAR(70), xpos, ypos INTEGER
    CALL warninit()
    CALL warnposxy( xpos, ypos )
    CALL warnput( script )

    RETURN warnny()
END FUNCTION

FUNCTION pt_warnbox( script, xpos, ypos )
    DEFINE script CHAR(70), xpos, ypos INTEGER
    CALL warninit()
    CALL warnposxy( xpos, ypos )
    CALL warnput( script )
    CALL warnbox()
END FUNCTION

FUNCTION pt_warnbeep( script, xpos, ypos )
    DEFINE script CHAR(70), xpos, ypos INTEGER
    CALL warninit()
    CALL warnposxy( xpos, ypos )
    CALL warnput( script )
    CALL warnsleep( 0 )
END FUNCTION

FUNCTION pt_warnsleep( script, waiting, xpos, ypos )
    DEFINE script CHAR(70), waiting integer, xpos, ypos INTEGER
    CALL warninit()
    CALL warnposxy( xpos, ypos )
    CALL warnput( script )
    CALL warnsleep( waiting )
END FUNCTION


{ Below here are the basis functions for those above.  No more short cuts! }
{ To use the basis functions to craft other types of boxes or for full     }
{ flexibility, one must call warninit, some positioning function(s) (ie:   }
{ warntop, warnbot, warnposxy, or warnposx and warnposy), warnput to write }
{ strings to the box, and a box management function (ie: warnyn, warnny,   }
{ warnbox, warnbeep, warnsleep, or warnopen and warnclose)                 }

{ Warnbox setup function.  MUST be called before the warnput() calls for  }
{ a new warnbox.  Sets defaults needed by warnyn().                       }
FUNCTION warninit()
    IF warn_is_open THEN
        CLOSE WINDOW warning
    END IF
    LET warn_is_open = FALSE
    LET warnidx = 1
    LET warncols = 1
    LET warnxpos = 38
    LET warnypos = 11
END FUNCTION

FUNCTION warnpostop()
    CALL warnposy( 7 )
END FUNCTION

FUNCTION warnposbot()
    CALL warnposy( 18 )
END FUNCTION

FUNCTION warnposxy( x, y )
    DEFINE x, y integer

    CALL warnposx( x )
    CALL warnposy( y )
END FUNCTION

FUNCTION warnposx( x )
    DEFINE x integer

    LET warnxpos = x
END FUNCTION

FUNCTION warnposy( y )
    DEFINE y integer

    LET warnypos = y
END FUNCTION

{ Call warnput() for each line of text to display in the warning box.     }
{ The warnbox can handle up to 22 lines of text up to 70 chars each.      }
FUNCTION warnput( script )
    DEFINE script CHAR(70)

    LET warntext[ warnidx ] = script
    LET warnidx = warnidx + 1
    IF length(script) > warncols THEN
        LET warncols = length(script)
    END IF
END FUNCTION

{ Call warnyn() to display the warnbox with a menu offering "YES" & "NO"  }
{ as the only choices.  Warnyn() returns TRUE or FALSE based on the user's}
{ selection of YES or NO, or entry of "Y" or "N", respectively.  Pressing }
{ ACCEPT or return selects "Y", interrupt (^C), escape or N selects "N" and   }
{ sets int_flag to TRUE.  If you are giving the user an abort on Escape,  }
{ check and clear int_flag before checking the return value.  Otherwise   }
{ Escape can be a synonym for "N".  Obviously if escape is your accept 	  }
{ key you will want to alter the menu command key equivalents for Y & N.  }
FUNCTION warnyn()
    DEFINE  ret INTEGER,
        i, wrows, wcols, ypos, xpos INTEGER

    IF warncols < 35 THEN
        LET warncols = 35
    END IF
    LET wrows = warnidx + 4
    LET wcols = 4 + warncols
    LET ypos = warnypos - wrows / 2
    LET xpos = warnxpos - wcols / 2
    OPEN WINDOW warning 
        AT ypos, xpos
        WITH wrows ROWS, wcols COLUMNS 
        ATTRIBUTE (BORDER)

    CLEAR WINDOW warning
    FOR i = 1 TO warnidx - 1
        LET ypos = 2 + i
        DISPLAY warntext[i] CLIPPED AT ypos, 1
    END FOR

    LET int_flag = FALSE
    MENU "SELECT"
        COMMAND KEY(ACCEPT, Y) "    YES    "
            LET ret = TRUE
            EXIT MENU
        COMMAND KEY(N) "    NO    "
            LET ret = FALSE
            EXIT MENU
        COMMAND KEY(INTERRUPT, ESCAPE)
            LET int_flag = TRUE
            LET ret = FALSE
            EXIT MENU
        COMMAND KEY( F11 )
            CALL fgl_prtscr()
    END MENU
    CLOSE WINDOW warning

    RETURN ret
END FUNCTION


{ Warnny() is the same as warnyn() but NO is the first choice and default. }
FUNCTION warnny()
    DEFINE  ret INTEGER,
        i, wrows, wcols, ypos, xpos INTEGER

    IF warncols < 35 THEN
        LET warncols = 35
    END IF
    LET wrows = warnidx + 4
    LET wcols = 4 + warncols
    LET ypos = warnypos - wrows / 2
    LET xpos = warnxpos - wcols / 2
    OPEN WINDOW warning 
        AT ypos, xpos
        WITH wrows ROWS, wcols COLUMNS 
        ATTRIBUTE (BORDER)

    CLEAR WINDOW warning
    FOR i = 1 TO warnidx - 1
        LET ypos = 2 + i
        DISPLAY warntext[i] CLIPPED AT ypos, 1
    END FOR

    LET int_flag = FALSE
    MENU "SELECT"
        COMMAND KEY(N) "    NO    "
            LET ret = FALSE
            EXIT MENU
        COMMAND KEY(ACCEPT, Y) "    YES    "
            LET ret = TRUE
            EXIT MENU
        COMMAND KEY(INTERRUPT, ESCAPE)
            LET int_flag = TRUE
            LET ret = FALSE
            EXIT MENU
        COMMAND KEY( F11 )
            CALL fgl_prtscr()
    END MENU
    CLOSE WINDOW warning

    RETURN ret
END FUNCTION

{ Open & display a box that waits for the user to press a key before closing }
FUNCTION warnbox()
    DEFINE  ret CHAR(1),
        i, wrows, wcols, ypos, xpos INTEGER

    IF warncols < 35 THEN
        LET warncols = 35
    END IF
    LET wrows = warnidx + 2
    LET wcols = 4 + warncols
    LET ypos = warnypos - wrows / 2
    LET xpos = warnxpos - wcols / 2
    OPEN WINDOW warning 
        AT ypos, xpos
        WITH wrows ROWS, wcols COLUMNS 
        ATTRIBUTE (BORDER)

    CLEAR WINDOW warning
    FOR i = 1 TO warnidx - 1
        LET ypos = i
        DISPLAY warntext[i] CLIPPED AT ypos, 1
    END FOR

    PROMPT "<RETURN> to Exit" FOR CHAR ret
    CLOSE WINDOW warning

END FUNCTION

{ Open and display a box and leave it there until warnclose() is called }
FUNCTION warnopen()
    DEFINE  ret CHAR(1),
        i, wrows, wcols, ypos, xpos INTEGER

    IF warncols < 35 THEN
        LET warncols = 35
    END IF
    LET wrows = warnidx + 2
    LET wcols = 4 + warncols
    LET ypos = warnypos - wrows / 2
    LET xpos = warnxpos - wcols / 2
    OPEN WINDOW warning 
        AT ypos, xpos
        WITH wrows ROWS, wcols COLUMNS 
        ATTRIBUTE (BORDER)

    CLEAR WINDOW warning
    FOR i = 1 TO warnidx - 1
        LET ypos = i
        DISPLAY warntext[i] CLIPPED AT ypos, 1
    END FOR
    LET warn_is_open = TRUE

END FUNCTION

{ Close a box if one is open }
FUNCTION warnclose()
    IF warn_is_open THEN
        CLOSE WINDOW warning
    END IF
    LET warn_is_open = FALSE
END FUNCTION

{ Open and display a box, sounding a chime, and wait for <RETURN> before }
{ closing the box }
FUNCTION warnbeep()
    CALL warnsleep( 0 )
END FUNCTION

{ Open and display a box, sounding a chime, and wait for specified seconds }
{ before closing.  Wait for <RETURN> forever if 0 seconds specified.       }
FUNCTION warnsleep( waiting )
    DEFINE  ret CHAR(70),
        waiting integer,
                errmsg CHAR(20),
        i, wrows, wcols, ypos, xpos INTEGER

    IF warncols < 35 THEN
        LET warncols = 35
    END IF
    LET wrows = warnidx + 2
    LET wcols = 4 + warncols
    LET ypos = warnypos - wrows / 2
    LET xpos = warnxpos - wcols / 2
    OPEN WINDOW warning 
        AT ypos, xpos
        WITH wrows ROWS, wcols COLUMNS 
        ATTRIBUTE (BORDER)

    CLEAR WINDOW warning
    FOR i = 1 TO warnidx - 1
        LET ypos = i
        DISPLAY warntext[i] CLIPPED AT ypos, 1
    END FOR

    LET errmsg = ASCII 7
    IF waiting > 0 THEN
        MESSAGE errmsg
        SLEEP waiting
    ELSE
        LET errmsg = ASCII 7,"<RETURN> to Exit"
        PROMPT errmsg FOR ret
    END IF
    CLOSE WINDOW warning

END FUNCTION
