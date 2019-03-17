########################
# MODULE :  progress.4gl
# PURPOSE:  to provide a progress bar in 4GL
# AUTHOR :  Jan Kaluza <jetckalz@bigfoot.com>
# HISTORY:  Version 1.00 .............. 20 November 1997
#           Release 1.01 .............. 17 February 1998
########################

#----------------#
# pseudo globals #
#----------------#
DEFINE st_tim, cr_tim DATETIME DAY TO SECOND
DEFINE el_tim, et_tim INTERVAL DAY TO SECOND
DEFINE mx_bar, barx, bary INTEGER
DEFINE bartxt CHAR(80)

{
#------------------------------------------------------------#
# This is a TEST main function -- comment out for live usage #
#------------------------------------------------------------#
MAIN
  DEFINE rw,x,big,j,stp INTEGER
  DEFINE cchar   CHAR
  DEFINE progstr CHAR(30)

  WHENEVER ERROR CONTINUE
  IF NUM_ARGS() < 2 THEN
    LET progstr = ARG_VAL(0)
    DISPLAY "Usage: ", progstr CLIPPED, " big_number step"
    EXIT PROGRAM
  ELSE
    LET big = ARG_VAL(1)
    LET stp = ARG_VAL(2)
    IF big < 2000 THEN LET big = 2000 END IF
    IF big > 2000000 THEN LET big = 2000000 END IF
    IF stp < 1 THEN LET stp = 1 END IF
    IF stp > 200 THEN LET stp = 200 END IF
  END IF
  DISPLAY "This sample program illustrates the usage of the progress" AT 3,2
  DISPLAY "bar functions in tracking a large task. The purpose of the" AT 4,2
  DISPLAY "functions is to allow the programmer to show the user how" AT 5,2
  DISPLAY "far the task has progressed and also how long the process" AT 6,2
  DISPLAY "has an will still take in terms of time." AT 7,2
  DISPLAY "Required info: current counter, maximum counter value" AT 8,2
  DISPLAY "               two open lines on the screen" AT 9,2
  DISPLAY "Usage in your INFORMIX 4GL code:" AT 14,2
  DISPLAY "DEFINE currnt, t_total, done_percent INTEGER" AT 15,2
  DISPLAY "  SELECT COUNT(*) INTO t_total FROM xxx" AT 16,2
  DISPLAY "  CALL bar_init(row, column, bar_length)" AT 17,2
  DISPLAY "  FOREACH xyz INTO xxyyzz" AT 18,2
  DISPLAY "    LET currnt = currnt + 1" AT 19,2
  DISPLAY "    LET done_percent = bar_work(currnt,t_total,'#')" AT 20,2
  DISPLAY "  END FOREACH" AT 21,2
  DISPLAY "  CALL bar_term()" AT 22,2
  DISPLAY "...and don't forget to compile in progress.4go !!" AT 23,2
  LET progstr = "0123456789!" -- just being fancy!
  CALL bar_init(11,10,50) -- initialize the bar at 15,10 length 50
  LET j = 0
  LET cchar = progstr[j+1]
  FOR x = 1 TO big
    IF (x MOD stp)=0 THEN  -- this example only displays every 'stp'
      LET j = bar_work(x,big,cchar)
      LET cchar = progstr[(j/10)+1]
      SLEEP 1
    END IF
  END FOR
  CALL bar_term() -- close down the progress bar
END MAIN
}

#------------------------------------------------------------------#
# bar_init(r,c,l) - should be called first to initialize variables #
#------------------------------------------------------------------#
FUNCTION bar_init(r,c,l)
  DEFINE r,c,l,z INTEGER
  LET mx_bar = l
  IF mx_bar < 35 THEN LET mx_bar = 35 END IF
  IF mx_bar > 70 THEN LET mx_bar = 70 END IF
  LET barx = c
  IF (barx+mx_bar+8) > 79 THEN LET barx = 72 - mx_bar END IF
  IF (barx < 1) THEN LET barx = 1 END IF
  LET bary = r
  IF bary < 1 THEN LET bary = 1 END IF
  IF bary > 22 THEN LET bary = 22 END IF
  LET st_tim = EXTEND(CURRENT, DAY TO SECOND)
  LET z = bar_work(0,100,'*')
END FUNCTION -- bar_init(r,c,l)

#------------------------------------------------------------------#
# bar_work(cr,mx,ch) - called regularly with current, max and char #
#------------------------------------------------------------------#
FUNCTION bar_work(cr,mx,ch)
  DEFINE cr,mx    INTEGER
  DEFINE ch       CHAR
  DEFINE pcb,pc FLOAT
  DEFINE i INTEGER
  LET pcb =  (cr * 100.0) / mx
  LET pc = (cr * mx_bar) / mx
  LET bartxt = pcb USING "##&.&%"," :"
  LET cr_tim = EXTEND(CURRENT, DAY TO SECOND)
  LET el_tim = cr_tim - st_tim
  # now the tricky bit: projection!
  IF pcb = 0 THEN
    LET et_tim = el_tim * 100.0
  ELSE
    LET et_tim = (el_tim * 100.0) / pcb
  END IF
  LET i = bary + 1
  DISPLAY cr,"/",mx," Run:",el_tim," Est:",et_tim," " AT i,barx
  LET i = 0
  WHILE (i < pc) 
    LET bartxt = bartxt CLIPPED, ch
    LET i = i + 1
  END WHILE
  WHILE (i < mx_bar)
    LET bartxt = bartxt CLIPPED, "_"
    LET i = i + 1
  END WHILE
  DISPLAY bartxt CLIPPED AT bary,barx
  RETURN pcb
END FUNCTION -- bar_work(cr,mx,ch)

#--------------------------------------------------------------#
# bar_term() - terminates the bar, call optionally to clean up #
#--------------------------------------------------------------#
FUNCTION bar_term()
  DEFINE jj,cc,r1,r2 INTEGER
  FOR jj = 0 TO (mx_bar+8)
    LET cc = barx + jj
    LET r1 = bary
    LET r2 = bary + 1
    DISPLAY " " AT r1,cc
    DISPLAY " " AT r2,cc
  END FOR
END FUNCTION -- bar_term()
