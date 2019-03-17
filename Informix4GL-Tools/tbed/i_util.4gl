

define FKey     array [10] of char(7)
#============================================================================


#============================================================================
# ---- function fuer titelbild, aufrufbar aus verschiedenen modulen
#      mit uebergabe einer teilueberschrift

function bild_open(text1, text2)

  define text1, text2 char(33)
  define fill   char(79),
         y      integer

  whenever error continue
  whenever warning continue

  let fill  = " "

  open window haupt_win at 2,2
       with 21 rows, 78 columns
       attribute( border, blue, reverse )
  for y = 1 to 21
      display fill at y, 1
  end for
  
  open window shadow1_win at 2,13
       with 8 rows, 60 columns
       attribute( black )

  open window pic1_win at 2,12
       with 6 rows, 58 columns
       attribute( border, white, reverse )

  display "         System zur Behandlung der ÜberKonten               "
          at 1,1
  display "                                                          "
          at 2,1
  display " Version 2.00                        n o a c         GmbH "
          at 3,1
  display " (c) 1994                            Birkenwerder Germany "
          at 4,1
  display "                                     Tel.: (03303) 501634 "
          at 5,1
  display "                                                          "
          at 6,1

  open window shadow2_win at 9,25
       with 4 rows, 35 columns
       attribute( black )

  open window pic2_win at 9,24
       with 2 rows, 33 columns
       attribute( border, cyan, reverse, form line first )

  display "                                 " at 1,1
  display "                                 " at 2,1
  let y = ((33 - length(text1))/2)+1
  display text1 at 1,y
  let y = ((33 - length(text2))/2)+1
  display text2 at 2,y

#  open window shadow3_win at 14,21
#       with 9 rows, 43 columns
#       attribute( black )
#  open window pic3_win at 15,19
#       with 9 rows, 43 columns
#       attribute( reverse, prompt line last, form line first )
#  for y = 1 to 7
#     display "                                           " at y,1
#  end for

end function


# ---- funktion zum schliessen aller fenster des titelbildes

function bild_close()

  whenever error continue
  whenever warning continue

#  close window shadow3_win
#  close window pic3_win
  close window shadow2_win
  close window pic2_win
  close window shadow1_win
  close window pic1_win
  close window haupt_win
  close window haupt_win

end function

function bild_new()

  whenever error continue
  whenever warning continue

  current window is haupt_win
  current window is shadow1_win
  current window is pic1_win
  current window is shadow2_win
  current window is pic2_win
 # current window is shadow3_win
 # current window is pic3_win

end function

#============================================================================

function workwin(flag)
  define fill   char(79),
         y      integer,
         flag   smallint

  whenever error continue
  whenever warning continue

  let fill  = " "

  if flag = 1
  then
     open window work_win at 3,2
          with 20 rows, 78 columns
          attribute( border, blue, reverse )
     for y = 1 to 20
         display fill at y, 1
     end for
  else
     close window work_win
  end if
end function



#***************************************************************************

#***************************************************************************

function FTaste ( i, f )

  define f char (7),
         i smallint

  whenever error continue
  whenever warning continue

  let FKey [i] = f

end function

#***************************************************************************

function SetzeTasten ( f1,f2,f3,f4,f5,f6,f7,f8,f9,f0 )

  define f1,f2,f3,f4,f5,f6,f7,f8,f9,f0     char (7)

  whenever error continue
  whenever warning continue

  let FKey[ 1] = f1 
  let FKey[ 2] = f2 
  let FKey[ 3] = f3 
  let FKey[ 4] = f4 
  let FKey[ 5] = f5 
  let FKey[ 6] = f6 
  let FKey[ 7] = f7 
  let FKey[ 8] = f8 
  let FKey[ 9] = f9 
  let FKey[10] = f0 

end function

#***************************************************************************

function ZeigeTasten ( y )

  define y, i, x      smallint

  whenever error continue
  whenever warning continue

  display "1       2       3       4       5" at y, 1
    attribute ( yellow ) 

  display "6       7       8       9       0" at y, 41
    attribute ( yellow ) 

  let x = 2
  for i = 1 to 10 
    if FKey[i] is null then let FKey[i] = " " end if
    display FKey[i] at y,x attribute ( cyan,reverse )
    let x = x + 8
  end for
 
end function

