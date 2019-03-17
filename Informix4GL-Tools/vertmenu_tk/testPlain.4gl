MAIN
DEFINE i       INTEGER
DEFINE menuItems     ARRAY [50] OF RECORD
  menuItem     CHAR(40),
  hotKey       CHAR(1)
END RECORD
DEFINE hotVal  INTEGER
DEFINE title   CHAR(30)
DEFINE sMsg    CHAR(30)
DEFINE notDone INTEGER
DEFINE dflt    INTEGER

DEFER INTERRUPT
DEFER QUIT

LET title = "NO HotKeys test menu"
LET sMsg = "Please select one >"

call mnv_start(title, sMsg, 0)
FOR I = 1 TO 20
  LET menuItems[i].menuItem = "menuItem with some size to it", i USING "##"
  LET hotVal = 64 + I
  LET menuItems[i].Hotkey = ASCII hotVal
  LET i=mnv_opt(menuItems[i].*)
END FOR

LET dflt = mnv_dflt(6)
LET notDone = true
WHILE notDone
let i=mnv_get()
CASE i 
  WHEN 0
    DISPLAY "ESCAPED"
    LET notDone = false
  WHEN -1
    DISPLAY "CONTROL_B"
  WHEN -2
    DISPLAY "CONTROL-C"
  WHEN -9
    DISPLAY "CONTROL-I"
  OTHERWISE
    DISPLAY "i = ", i, " > = ", menuItems[i].menuItem CLIPPED
    LET notDone = false
END CASE
END WHILE

#DISPLAY "the default Item is ", dflt USING "<<<<<&", " HK = ", menuItems[i].Hotkey
END MAIN
