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

define absnum integer #absolute number for the cursor
#patch
define rdb2  record
		db char(30),
		tbl char(30)
             end record

function ins_order()
#preparing and checking the order string for the fetch in valcheck()
#in gstr - the string without the ordering

WHENEVER ERROR CONTINUE
#Inserting the ordering
let gs3 = null
display "Order " to nn attribute(cyan,reverse)
INPUT gs3 from nadp
 ON KEY(ESC,CONTROL-E)
 let gs3 = null
 exit INPUT
 #ON KEY(ACCEPT)
AFTER INPUT
 if gs3 is null or gs3 = " " then exit input end if
 let gstr = gstr clipped," order by ",gs3 clipped
 prepare sord from gstr
 if status <> 0 then
   error "Incorrect order! Please enter it again!"
   continue INPUT
  end if#if status <> 0 then
 let ostr = gs3 clipped
END INPUT#INPUT gs3 from nadp
{
if gs3 is not NULL and gs3 <> " "  then
 let gstr = gstr clipped," order by ",gs3 clipped
				   else
 let gstr = gstr
end if
}
prepare scoc from gstr
 
display "" to nn attribute(black)

end function #function ins_order


  function valcheck()
#checks the criteria for search and fetches the first row

  define
   i smallint 

  WHENEVER ERROR CONTINUE

  INITIALIZE gstr, gs1, gs2, gs3 to null
  if vind = 0 then  return 5 end if


  for i = 1 to cind 
   if i = 1 then
    let gs1 = "ROWID,",carr[i].col clipped
	    else
    let gs1 = gs1 clipped,", ",carr[i].col clipped
   end if
  end for #for i = 1 to cind

   let cllstr = gs1 clipped

  let wstr = "1=1"
  for i=1 to vind
  if varr[i].val is not null or varr[i].val <> " " then 
   let gs2 = carr[i].col clipped
   let gstr = varr[i].val clipped
   call trnsf_op()
   let wstr = wstr clipped," and ",gstr clipped
  end if
  
{
if is_op(i) then let gs2 = carr[i].col clipped," ", varr[i].val clipped
		    else let gs2 = carr[i].col clipped," = ", 
			varr[i].val clipped
	end if	
	if gstr is null then let gstr = gs2 clipped
			else let gstr = gstr clipped," and ",gs2 clipped
	end if
   end if #if varr[i].val is not null or varr[i].val <> " " then
}
  end for #for i=1 to vind

#  if gstr is null or gstr = " " then let gstr = "1=1" end if
     
  
#  let wstr = gstr clipped
  let gs2 = "select count(*) from ",rdb.tbl clipped,
	     " where ", wstr clipped
  let gstr = "select ",cllstr clipped," from ",rdb.tbl clipped,
	     " where ", wstr clipped

  call gfile0("_tbed")
   
  prepare ssci from gstr

  if status <> 0 then
    let gstr = NULL
    return status
  end if

  call ins_order() #prepares the scoc prepared string

  declare src_c scroll cursor with hold 
	 for scoc 
  
  open src_c
  if status <> 0 then
    let gstr = NULL
    return status
  end if

  FETCH src_c into fvrec.*
  
  if status <> 0 then
    return status
  end if

  let curidx = 1
  call val_trnsf()

  prepare stot from gs2
  declare ccnt CURSOR WITH HOLD for stot 
  OPEN ccnt
  FETCH ccnt into total_r

  return 0

  end function #function valcheck()


  function tbrowse()
#browses the selected rows; in sarr the first row is contained
define 
  i, sizb, F10pr smallint,
  snadp char(100)


current window is screen
call setzetasten("Report","Delete","Update","popup","dbaccess","","","Gdelete","Gupdate","")
call zeigetasten(24)
current window is hw1
current window is te_win

{
for i = 1 to cind
 let cvarr[i].col = carr[i].col
end for
}

let F10pr = false
WHILE not F10pr
let snadp = "Record ",curidx USING "<<<<<<<<"," (of ",total_r USING "<<<<<<<<", 
		" records)" 
display snadp to nadp
call SET_COUNT(cind)
DISPLAY ARRAY cvarr to sa_cv.*

ON KEY(F2,CONTROL-Y)
let absnum = curidx
call tdel() returning F10pr
exit DISPLAY 

ON KEY(F3, CONTROL-Z)
let absnum = curidx
call tizmen()
exit DISPLAY

ON KEY(F4, CONTROL-O)
 let gabsnum = curidx
 call col_popup() returning i
 if i <> 0 then
 let curidx = gabsnum
 FETCH absolute gabsnum src_c into fvrec.*
 call val_trnsf()
 exit display
 end if  #if i <> 0 then

ON KEY(F1, CONTROL-T)
 call build_rpt()

ON KEY(F5, CONTROl-V)
 call dbcs()

ON KEY(F8)
let absnum = curidx
call gdel() returning F10pr
exit DISPLAY 

ON KEY(F9)
let absnum = curidx
call gizmen()
exit DISPLAY


ON KEY(LEFT)
if curidx > 1 then
 FETCH previous src_c into fvrec.*
 let curidx = curidx - 1
 call val_trnsf()
 exit display
	      else
 error "No rows in this direction!"
end if

ON KEY(RIGHT)
if curidx < total_r then
 FETCH next src_c into fvrec.*
 let curidx = curidx + 1
 call val_trnsf()
 exit display
	      else
 error "No rows in this direction!"
end if

ON KEY(F6,CONTROL-F)
 FETCH FIRST src_c into fvrec.*
 let curidx = 1
 call val_trnsf()
 exit display

ON KEY(F7, CONTROL-W)
 FETCH LAST src_c into fvrec.*
 let curidx = total_r
 call val_trnsf()
 exit display

ON KEY(ESC,CONTROL-E)
 let F10pr = true
 exit display


END DISPLAY #DISPLAY ARRAY varr to sa_val

END WHILE #WHILE not F10pr

display "" to nadp attribute(black)

for i = 1 to cind
 INITIALIZE cvarr[i].val, varr[i].val to null
end for  
for i = 1 to FLINES
 display "" to sa_val[i].val
end for

current window is screen
call setzetasten("","SetUp","Search","Insert","","","SQL","","Options","Exit")
call zeigetasten(24)
current window is hw1
current window is te_win

end function #function tbrowse


function tins()
#inserts rows in the specified table

define
  curr_pa, curr_sa, i, ind,  F10pr, Bpotw smallint


WHENEVER ERROR CONTINUE
let F10pr = false
let ind  = 1

WHILE not F10pr

for i = 1 to cind
 INITIALIZE cvarr[i].val to NULL
end for

OPTIONS
INSERT KEY f30, DELETE KEY f31

call SET_COUNT(cind)
INPUT ARRAY cvarr WITHOUT DEFAULTS from sa_cv.* attribute(reverse)

BEFORE ROW
 let curr_pa = ARR_CURR()
 let curr_sa = SCR_LINE()

BEFORE FIELD col
 next field val

ON KEY(ESC,CONTROL-E)
let F10pr = true
exit input

END INPUT
if not F10pr then
let Bpotw = true
if ind = 1 then 

  call prompt_window("Please, confirm the insertion of the values",4,15) returning Bpotw 
  #call prompt_window("Potwyrdete wywevdaneto na stojnostite",4,15) returning Bpotw 
end if
if Bpotw then
 let ind = ind + 1
 for i = 1 to cind
  if i = 1 then let gstr = "(",cvarr[i].col clipped 
	   else let gstr = gstr clipped,",",cvarr[i].col clipped
  end if
 end for #for i = 1 to cind
 let gstr = gstr clipped,")"

 for i = 1 to cind
  if i = 1 then let gs1 = " values(","""",cvarr[i].val clipped,"""" 
	   else let gs1 = gs1 clipped,",""",cvarr[i].val clipped,""""
  end if
 end for #for i = 1 to cind
 let gs1 = gs1 clipped,")"

 let gstr = "insert into ",rdb.tbl clipped, gstr clipped, gs1 clipped
 call gfile0("_tbed")

  prepare sins from gstr
  if status <> 0 then
   let ga_dsplymsg[1] =  "The record wasn't inserted! Error ", status," by the insertion!"
   if prompt_window(" Do You want to skip to dbaccess",10,15) then
      call dbcs()
   end if
   continue WHILE
  end if
  
  execute sins
  if status <> 0 then
   let ga_dsplymsg[1] =  "The record wasn't inserted! Error ", status," by the insertion!"
   if prompt_window(" Do You want to skip to dbaccess",10,15) then
      call dbcs()
   end if
   continue WHILE
		 else
    error "The record was inserted!"
  end if

end if #if Bpotw then
end if #if not F10pr then 

 
  
END WHILE #WHILE not F10pr

end function #tins


function tdel()
#deletes the current record

define Bret,i smallint


if not prompt_window("Please, confirm the deletion ",4,15) then
   return false
end if


let gstr = "delete from ",rdb.tbl clipped," where ROWID = ",fvrec.rowid 
prepare delstmt from gstr
execute delstmt

if status <> 0 then
   error "The record wasn't deleted! Error ",status," by the deletion of the record!" 
   return true
		else
   error " The record is deleted!"
end if #if status <> 0 then

call crs_chg("d") returning Bret
return Bret

end function #function tdel

 
function crs_chg(fl)
#closes and opens again the cursor to reflect the changes
define fl char(1)

close src_c
open src_c

if fl = "d" then
if absnum > 1 then
 let curidx = absnum - 1
	      else
 let curidx = 1
end if
	    else
 let curidx = absnum
end if#if fl = "d" then

FETCH absolute curidx src_c into fvrec.*
  
if status <> 0 then
    return true
 end if

  CLOSE ccnt
  OPEN ccnt
  FETCH ccnt into total_r

  call val_trnsf()

return false

end function #function tdel

function tizmen()
#updates rows in the specified table

define
  curr_pa, curr_sa, i, ind,  F10pr, Bpotw smallint


WHENEVER ERROR CONTINUE
let F10pr = false
let ind  = 1


OPTIONS
INSERT KEY f30, DELETE KEY f31

for i = 1 to cind 
 let varr[i].val = cvarr[i].val
end for
call SET_COUNT(cind)
INPUT ARRAY cvarr WITHOUT DEFAULTS from sa_cv.* attribute(reverse)

BEFORE ROW
 let curr_pa = ARR_CURR()
 let curr_sa = SCR_LINE()

BEFORE FIELD col
 next field val

ON KEY(ESC,CONTROL-E)
let F10pr = true
exit input

END INPUT
if not F10pr then
  call prompt_window("Please confirm the update of the values",4,15) returning Bpotw 

if Bpotw then
 INITIALIZE gstr, gs1 to NULL
 for i = 1 to cind
  if not EQ(cvarr[i].val, varr[i].val) then
  if gstr is null or gstr = " " then let gstr = " set(",carr[i].col clipped 
	   else let gstr = gstr clipped,",",carr[i].col clipped
  end if
  if gs1 is null or gs1 = " " then let gs1=" (","""",cvarr[i].val clipped,"""" 
	   else let gs1 = gs1 clipped,",""",cvarr[i].val clipped,""""
  end if
  end if #if not EQ(cvarr[i].val, varr[i].val) then
 end for #for i = 1 to cind

 if gstr is null then
   #error "Zapisyt ne e izmenen!Ne e promeneno nito edno pole ot nego!" 
   error "The record wasn't updated! There is no change in its values!"
   return
 end if
   
 let gstr = gstr clipped,") = "
 let gs1 = gs1 clipped,") "

  let gstr = "update ",rdb.tbl clipped, gstr clipped, gs1 clipped,
	    " WHERE ROWID = ",fvrec.rowid USING "<<<<<<<<<<<"

  prepare supd from gstr
  if status <> 0 then
   error "The record wasn't updated! Error ", status," by the update!"
   return
  end if
  
  execute supd
  if status <> 0 then
   error "The record wasn't updated! Error ", status," by the update!"
   return
		 else
    error "The record was updated!"
  end if

call crs_chg("u") returning i
end if #if Bpotw then
end if #if not F10pr then 


end function #tizmen


function gdel()
#deletes the selected rows

define Bret,i smallint


let gstr = "delete from ",rdb.tbl clipped," where ",wstr clipped
call gclip()
if not prompt_window("Please confirm the deletion ",4,15) then
   return false
end if


prepare delstmt1 from gstr
execute delstmt1

if status <> 0 then
   error "The records weren't deleted! Error ", status," by the deletion!"
   return false
		else
   error " The records are deleted!"
   return true
end if #if status <> 0 then


end function #function gdel

function gizmen()
#updates the changed rows in the selected set 

define
  curr_pa, curr_sa, i, ind,  F10pr, Bpotw smallint


WHENEVER ERROR CONTINUE
let F10pr = false
let ind  = 1


OPTIONS
INSERT KEY f30, DELETE KEY f31

for i = 1 to cind 
 let varr[i].val = cvarr[i].val
end for
call SET_COUNT(cind)
INPUT ARRAY cvarr WITHOUT DEFAULTS from sa_cv.* attribute(reverse)

BEFORE ROW
 let curr_pa = ARR_CURR()
 let curr_sa = SCR_LINE()

BEFORE FIELD col
 next field val

ON KEY(ESC,CONTROL-E)
let F10pr = true
exit input

END INPUT
if not F10pr then

 INITIALIZE gstr, gs1 to NULL
 for i = 1 to cind
  if not EQ(cvarr[i].val, varr[i].val) then
  if gstr is null or gstr = " " then let gstr = " set(",carr[i].col clipped 
	   else let gstr = gstr clipped,",",carr[i].col clipped
  end if
  if gs1 is null or gs1 = " " then let gs1=" (","""",cvarr[i].val clipped,"""" 
	   else let gs1 = gs1 clipped,",""",cvarr[i].val clipped,""""
  end if
  end if #if not EQ(cvarr[i].val, varr[i].val) then
 end for #for i = 1 to cind

 if gstr is null then
   error "The records weren't updated! There is no change in their values!" 
   return
 end if
   
 let gstr = gstr clipped,") = "
 let gs1 = gs1 clipped,") "

  let gstr = "update ",rdb.tbl clipped, gstr clipped, gs1 clipped,
	    " WHERE ",wstr clipped 

  prepare supd1 from gstr
  if status <> 0 then
   error "The records weren't updated! Error ", status," by the update!"
   return
  end if

call gclip()
if not prompt_window("Please confirm the update according to the sample",4,15) 
 
	then return 
end if
  
  execute supd1
  if status <> 0 then
   error "The records weren't updated! Error ", status," by the update!"
   return
		 else
   error "The records were updated!"
  end if

call crs_chg("u") returning i
end if #if not F10pr then 


end function #tizmen

function tpsel(tp)
################################################################################
#selects the type from a list (the list is in the global array tparr)	       #
# the selection is done by pressing hte PgUp or PgDn keys                      #
# moreover the keys arrow donw arrow up are inercepted which sequently can be  #
# emulated by the INPUT, in which the function has been called                 #
# parameters: tp - the number by default for the type from the list            #
# returns: i - the number from the list; n- key for emulation                  #
################################################################################
define tp smallint
define
 i, n smallint,
 wsrec array[1] of char(60)

CALL SET_COUNT(2)
if tp = 0 then let tp = 1 end if
let i = tp
let wsrec[1] = tparr[tp]
let n = 0
DISPLAY ARRAY wsrec to sa_tp.*

  ON KEY(up)
   let n = FGL_KEYVAL("up")
   exit display

  ON KEY(ESC,ACCEPT)
   let n = FGL_LASTKEY()
   exit display

  ON KEY(down, tab)
   let n = FGL_KEYVAL("down") 
   exit display

  ON KEY(F3, prevpage, f27,Control-P)
   if i > 1 then
     let i = i - 1
     display tparr[i] to sa_tp.*
   end if

  ON KEY(F4, nextpage, f28, control-N)
   if i < 2 then
     let i = i + 1
     display tparr[i] to sa_tp.*
   end if

  END DISPLAY
  return i, n
  end function #function tpsel


  function toption()
#gets the options for the columns
  define i,j,n smallint


  open window opt_win at 4,4
	with form "i_fopt"
	attributes(reverse,border)

  call tpsel(topt.typ) returning i, n
  close window opt_win
  if n = FGL_KEYVAL("ESC") then return end if
	let topt.typ = i 
  if cvarr[1].col is null or cvarr[1].col = " " then return end if

	if i = 1 then
		for j = 1 to cind
		   let cvarr[j].col = carr[j].col
		   if j <= FLINES then
			display cvarr[j].col to sa_col[j].col
		   end if
	         end for
		  else#if i = 1 then	
			call typ_init()
 	end if#if i = 1 then	
		   
  end function#function toption
 

  function build_rpt()

  call car_trn()
  let gfsel_col = gstr
  let gfsel_nmb = gs1
  let gfsel_nm = gs2
  initialize gs3 to null
  if ostr is null then let gs3 = carr[1].col
 		  else let gstr = ostr
  end if
  open window hhw at 4,3
   with 21 rows, 76 columns
   attribute(border,blue,reverse) 

#patch
let rdb2.db= rdb.db
let rdb2.tbl= rdb.tbl
  call sel_popup(0,wstr,gs3,"REPORT BUILDER")
#patch
let rdb.db= rdb2.db
let rdb.tbl= rdb2.tbl

 
  close window hhw

  end function #function build_rpt()
 

  function car_trn()
  define i smallint,
	 l,ll smallint
  
   call len_calc()
   initialize gstr, gs1, gs2, gs3 to NULL
   for i = 1 to cind
    #call colltype(rdb.tbl, carr[i].col)
    let l = length(carr[i].col)+1
    let ll = maxx(clen[i],l)
    if i = cind and i <> 1 then
    let gstr = gstr clipped,carr[i].col clipped
    let gs3 = gs3 clipped, ll using "<<<<"
		else
    let gstr = gstr clipped,carr[i].col clipped,"|"
    let gs3 = gs3 clipped,ll using "<<<<<","|" 
    end if
   end for
   let gs1 = gs3 clipped
   let gs2 = gstr clipped

 end function  #function car_trn()
     
function tbunl(tbl)
define tbl, str, selstr char(100) 

let selstr = "select * from"," ",tbl clipped
let str = tbl clipped,".out"
unload to str selstr 
end function

function dbcs()
define
  rstr char(100)

let rstr = "dbaccess ",rdb.db clipped," -qc"
RUN rstr

end function
