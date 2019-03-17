################################################################################
# TBED 3.0
#
# Author:	Ivaylo Todorov
#		Copyright 1998 All rights reserved.#
#		e-mail:ivokt@hotmail.com; ivokt@usa.net
#
#               No warranty expressed or implied.  This program remains the
#               property of Ivaylo Todorov.
#               You are hereby granted a license to use this program.  You
#               may not reproduce, sell, distribute, publish, circulate, or 
#               commercially exploit the program(s), or any portion thereof,
#               without the written consent of Ivaylo Todorov.
#               This software is being made available to 
#               you as is, and Ivaylo Todorov is not liable for 
#               any damages or loss from the use of this program.  
#               Use of this program constitutes an agreement with these terms
#               and the terms of the software agreement, license and warranty
globals "i_tglob.4gl"
{
globals
define
 ga_dsplymsg ARRAY[5] of CHAR(50) #for passing parameters to prompt_window, message_window
end globals
}
define
str,str1      char(480), #strings for constructing select clause
prid      char(40)

#########################################################
FUNCTION tbl_pop(xcor,ycor,flen,headn,fldnk,fldni,tbl)
#########################################################

################################################################################
#popup-menu for nomenclatures (2 column menu)				       # 		 						       #
#parameters:								       #
# xcor, ycor - coordinates for posing the window			       #
# flen       - length of the form			 		       #
# headn      - title of the menu					       #
# fldnk      - name of the first field - the code from the nomenclature	       #
# fldni      - name of the second field - the name from the nomenclature       #
# tbl        - table to derive the data from	  			       #
#									       #
# usage: enables navigation using the navigation keys:			       #
#	    ->, <-, PgUp, PgDn, F6 - beginning of the list, F7-end of the list #
#  F8 - restricting, order of the list / back to the unrestricted list         #
#									       #							       #
#									       #
# returns:  the code of the selected row / NULL if no row was selected	       #
################################################################################

DEFINE        xcor,ycor,flen  SMALLINT, 
      fldnk,fldni,headn,tbl char(30),
pa_spop ARRAY[24] OF RECORD #masiw za zapylwane ot BD i za pokazwane na ekrana
 kod      char(6),
 ime      char(30) 	
END RECORD,
cstr ,  cstr1, 		 #strings for  restricting the set for visualization
ordstr char(300),	 #string for the order of the set 
total_spops INTEGER,     #total number of the found rows
idx        SMALLINT,
curidx, 		 #the current position in the list
			 #of the popup-menu
ciold, 			 #variable to save the old position by
			 #restricting the set using F8	
i,j       	SMALLINT,
fetch_spops	SMALLINT, #flag for the end of the list for the popup-menu
array_size	SMALLINT, #number of the elements to be shown by the DISPLAY ARRAY statemnt
array_sz       SMALLINT, #the real number of the elements shown by the DISPLAY ARRAY statemnt
			 # - i.e. by the end of the set they can be < array_size
asold,			   #variable to save array_sz after restricting by pressing F8
spopidx  SMALLINT,
curr_pa, 		#the current record from the array pa_spop
curr_sa SMALLINT,       #the current row to be shown
page, 			#current page
total_pages SMALLINT,   #total number of pages
Bin, Bhrsz      SMALLINT,
B_din           SMALLINT,
Fpr             SMALLINT,
AA, BB          SMALLINT,
F10pr,Bfirst, F8pr      SMALLINT

options
accept key RETURN,message line last

LET curidx = 0
LET ciold = 0
LET F10pr = false
LET F8pr = true
LET array_size = 15  	
LET array_sz = array_size
LET fetch_spops = FALSE
let Bhrsz = false
let cstr = "1=1"
let ordstr = "1"
let flen = flen+1
OPEN WINDOW w_pop at xcor,ycor 
with form "i_ftbl"
attribute(border,form line 2)
if tbl <> "lkur" then
let str = " LIST of ",headn clipped," "
		 else
let str = headn clipped
end if
let i = (44 - length(str)) / 2
display str clipped, " " at 2,i attribute(reverse) 
display 
"RET-select      F8-restrict         ESC-exit" 
at flen,1 attribute(reverse)
WHILE F8pr #cikyl pri natiskane na klawi[a F8
let BB = true
WHILE BB
let BB = false
LET fetch_spops = FALSE
LET array_sz = array_size

#constructing th string for search in the set
if tbl = "SYSTABLES" then
let str = "select UNIQUE ",fldnk clipped,", ",fldni clipped," from ",tbl,
          " where tabid >= 100 and ",cstr clipped," order by tabname" 
let str1 = "select count(UNIQUE ",fldnk clipped,") from ",tbl,
          " where tabid >= 100 and ",cstr clipped
                  else
if tbl = "SYSCOLUMNS" then
let str = "select UNIQUE ",fldnk clipped,",",fldni clipped," from ",tbl clipped,
          " where ",gs1 clipped," and ",cstr clipped," order by colno" 
let str1 = "select count(UNIQUE ",fldnk clipped,") from ",tbl,
          " where ",gs1 clipped," and ",cstr clipped
		     else
let str = "select UNIQUE ",fldnk clipped,", ",fldni clipped," from ",tbl,
	  " where"," ",cstr clipped," order by"," ",ordstr clipped
let str1 = "select count(UNIQUE ",fldnk clipped,") from ",tbl clipped," where"," ",cstr clipped
end if
end if
prepare selAnw from str 
prepare selAnw1 from str1 
WHENEVER ERROR CONTINUE 
declare c_spop SCROLL CURSOR WITH HOLD for selAnw
declare c_spop1 SCROLL CURSOR WITH HOLD for selAnw1
OPEN c_spop
OPEN c_spop1
WHENEVER ERROR STOP 
fetch c_spop1 into total_spops
IF (status = 0) THEN
LET fetch_spops = TRUE
LET idx = 0
ELSE
--* If unable to open cursor, return NULL values
error                                               "
"open cursor - impossible!!!                                                  "
LET idx = 1
LET pa_spop[idx].kod = NULL
END IF

let Bfirst = true
WHILE fetch_spops		-- still have rows to see
let AA = true
WHILE AA
let AA = false
if (not Bhrsz) and (ciold <> 0) then #recovering old parameters by
				     #return using F8
let idx = 1
let array_sz = asold
let curidx = ciold
FETCH relative curidx c_spop INTO pa_spop[idx].*
let ciold = 0
end if
#label AA:
# if Bfirst then let idx = 0 end if
WHILE (idx < array_sz)    -- still have room in program array
LET idx = idx + 1

FETCH c_spop INTO pa_spop[idx].*
let curidx = curidx + 1
 if (status = NOTFOUND) then
     let curidx = curidx - 1
     let idx = idx - 1
     EXIT WHILE
  end if
END WHILE #WHILE (idx < array_sz)  
if not Bhrsz then let asold = array_sz end if
LET array_sz = array_size
if BB then exit WHILE end if

let total_pages = (total_spops / array_size) #total number pages
if (total_spops mod array_size) > 0 then let total_pages = total_pages + 1
end if
if curidx < 0 then let curidx = total_spops + curidx end if
let page = ((curidx+array_size-idx) / array_size) #current page 
call poppage(42,total_pages,page)    #visualization of the page number at the first row

--* No more rows to see
IF (idx = 0) THEN
IF Bfirst then
IF not Bhrsz then
  let ga_dsplymsg[1] = "There are no matches"
call message_window(11,15)
LET idx = 1
INITIALIZE pa_spop[idx].kod to NULL
close window w_pop
close c_spop
RETURN pa_spop[idx].kod 
	else #if not Bhrsz
  let ga_dsplymsg[1] = "There are no matching tables"
  let ga_dsplymsg[2] = "in the database"
call message_window(11,15)
 let BB =true
 let Bhrsz = false
 let cstr = "1=1"
 let fetch_spops = false
 EXIT WHILE
end if
else #if Bfirst
error "No more rows in this direction"
let idx = 1
let i = -array_size+1
FETCH RELATIVE i c_spop INTO pa_spop[idx].*
let curidx = curidx + i
if status = NOTFOUND then
FETCH FIRST c_spop INTO pa_spop[idx].*
let curidx = 1
end if
end if #IF Bfirst then
ELSE #IF (idx = 0) THEN

--* Initialize size of program array so ARR_COUNT() can track it
CALL SET_COUNT(idx)

--* Display contents of pa_spop program array in sa_izb
------------------------
LET int_flag = FALSE
LET Fpr = false
for i=1 to idx #for null names - visualization with '*'
if pa_spop[i].ime is NULL then let pa_spop[i].ime="*"
end if
end for  
DISPLAY ARRAY pa_spop TO sa_izb.* 
#this DISPLAY ARRAY statement is used only to show the rows
# and to intercept key strokes:
# only array_sz rows are shown; by any pressing of functional key -
# arrows, PgUp, PgDn ... is done fetch of the first row to be displayed
# next (different depending on the key) then the DISPLAY ARRAY is exited a loop is entered
# all the next array_sz rows are fetched an the DISPLAY ARRAY is entered again
# this is till ESC or <CTRL-E> is processed

ON KEY(down) #navigation one position to the down

let Fpr = true
let i = -idx+2 
let idx = 1
FETCH relative i c_spop INTO pa_spop[idx].*
if not(status = NOTFOUND) then 
let curidx = curidx + i
if array_sz < array_size then
let array_sz = array_sz - 1
end if
	else
error "No more rows in this direction"
end if
exit display

ON KEY(up)#navigation one position to the up

let Fpr = true
let i = -idx
let idx = 1
FETCH relative i c_spop INTO pa_spop[idx].*
if not(status = NOTFOUND) then 
let curidx = curidx + i
if array_sz < array_size then
let array_sz = array_sz + 1
end if
else
error "No more rows in this direction"
FETCH FIRST c_spop INTO pa_spop[idx].*
let curidx = 1
end if
exit display

ON KEY(f28,F3,nextpage,CONTROL-N) #navigation one page to the bottom

let Fpr = true
LET idx = 0
exit display

ON KEY(f27,F4,prevpage,CONTROL-P)  #navigation one page to the up

let Fpr = true
let i = -idx -array_size + 1
LET idx = 1
FETCH RELATIVE i c_spop INTO pa_spop[idx].*
let curidx = curidx + i
IF (status = NOTFOUND) THEN		--* no more orders to see
error "No more rows in this direction"
FETCH FIRST c_spop INTO pa_spop[idx].*
let curidx = 1
END IF
exit display

ON KEY (F6,CONTROL-F) #navigation to the beginning of the report
 
LET Fpr = true
LET idx = 1
FETCH FIRST c_spop INTO pa_spop[idx].*
LET curidx = 1
exit display

ON KEY(F7, CONTROL-W) #navigation to the end of the report

let Fpr = true
let idx = 1
FETCH LAST c_spop into pa_spop[idx].*
let i = -array_size + 1
FETCH relative i c_spop into pa_spop[idx].* 
if status = NOTFOUND then
FETCH FIRST c_spop into pa_spop[idx].*
let curidx = 1
      else
let curidx = total_spops +i
end if
exit display 

 ON KEY(F8,CONTROL-O) #restricting of the set
		      #through entering of criteria from the form i_ftcon

  if not tbl = "SYSCOLUMNS" then
  let Fpr = true
  let F8pr = true 
 if not Bhrsz then
  open window ffind_win at 10,22 
   with form "i_ftcon"
   attribute(reverse,border,form line 2) 
  let F10pr = false
  let cstr = null
  construct by name cstr on tablett 
   on key(ESC, control-E)
    let F10pr = true
    exit construct
  end construct
if cstr is null then let cstr = "1=1" end  if
if not F10pr then
  let cstr1 = null
  construct by name cstr1 on colcc 
   on key(ESC, control-E)
    let F10pr = true
    exit construct
  end construct
  if cstr1 is not null and cstr1 <> " 1=1" then
   let cstr1 = "EXISTS(select * from SYSCOLUMNS C where C.tabid = ",
	       "SYSTABLES.tabid and ",cstr1 clipped,")"
					else
   let cstr1 = "1=1"
  end if
let cstr =  cstr clipped," and ",cstr1 clipped
end if#if not F10pr then

  
  close window ffind_win
  if F10pr then 
                 let F10pr = false
                 let F8pr = false
           else
	     let gstr = cstr
	     let gs1 = "tablett"
	     if tbl = "SYSTABLES" then
		let gs2 = "tabname"
				else
	     	let gs2  = fldnk clipped   
	     end if
	     call ggreplace() #replacing the tablett ketword with the particular name fldnk
	     let gs1 = "colcc"
	     let gs2  = "colname" 
	     call ggreplace() #replasing the collcc with the particular name - colname
	     #call gmatch_ext()  #for looking up both small and capital
	     let cstr = gstr clipped
                let Bhrsz = true
                let fetch_spops = false
                let ciold = curidx - idx + 1
                #display "" at 1,1 attribute(black)
                let curidx = 0
                clear form
                exit display
  end if
 else #if not Bhrsz then
   let ordstr = "1"
   let Bhrsz = false
   let fetch_spops = false
   let cstr = "1=1"
   exit display
 end if

 end if #if not tbl = "SYSCOLUMNS" then
{
ON KEY(CONTROL-O)
call nprint(headn,fldnk,fldni,tbl)
}

ON KEY(ESC,CONTROL-E) #exit without select
let F10pr = true
let F8pr = false
exit display
END DISPLAY

--* If user pressed either Accept or Cancel 
------------------------
IF (not Fpr) and (idx <> 0) THEN
LET i = ARR_CURR()
LET fetch_spops = FALSE
LET F8pr = false
END IF

IF (not Fpr) and (int_flag or F10pr) THEN		--* user pressed Cancel
LET fetch_spops = false
LET int_flag = FALSE
LET F8pr = false
INITIALIZE pa_spop[i].* to NULL
close window w_pop
return pa_spop[i].kod
END IF
let Bfirst = false
END IF #IF (idx = 0) THEN
END WHILE --WHILE AA
if BB then exit WHILE end if
END WHILE --WHILE fetch_spops
END WHILE --WHILE BB
END WHILE --WHILE F8pr
	
  close window w_pop
  let curidx = curidx - idx + 1
  RETURN pa_spop[i].kod 
END FUNCTION  -- tbl_pop --


