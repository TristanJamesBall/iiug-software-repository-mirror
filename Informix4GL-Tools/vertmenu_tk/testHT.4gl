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

LET title = "HyperText test menu"
LET sMsg = "Please select one >"

call mnv_start(title, sMsg, 2)
LET i = 1
LET menuItems[i].menuItem = "a test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "aab test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "aba test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "abb test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "abbc test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "a test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "aad test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "abe test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "abj test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "abic test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "ac test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "acab test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "cba test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "cbb test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)
LET i = i + 1
LET menuItems[i].menuItem = "cbbc test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)

LET i = i + 1
LET menuItems[i].menuItem = "cbbc test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)

LET i = i + 1
LET menuItems[i].menuItem = "dbbc test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)

LET i = i + 1
LET menuItems[i].menuItem = "dabc test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)

LET i = i + 1
LET menuItems[i].menuItem = "dacc test of hyperText"
LET menuItems[i].Hotkey = 'A'
LET i=mnv_opt(menuItems[i].*)

LET dflt = mnv_dflt(6)
LET notDone = true
WHILE notDone
let i=mnv_get()
CASE i 
  WHEN 0
    #DISPLAY "ESCAPED"
    LET notDone = false
  WHEN -1
    #DISPLAY "CONTROL_B"
  WHEN -2
    #DISPLAY "CONTROL-C"
  WHEN -9
    #DISPLAY "CONTROL-I"
  OTHERWISE
    DISPLAY "i = ", i, " > = ", menuItems[i].menuItem CLIPPED
    LET notDone = false
END CASE
END WHILE

DISPLAY "the default Item is ", dflt USING "<<<<<&", " HK = ", menuItems[i].Hotkey
END MAIN
