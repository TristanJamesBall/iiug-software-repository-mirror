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
#               and the terms of the software agreement, license and warranty#------------------------------------------------------------------------------ 
# 

globals "i_tglob.4gl"
{
globals
define
 ga_dsplymsg ARRAY[5] of CHAR(50)
end globals
}

MAIN

call startlog("terror.log") 
WHENEVER ERROR CONTINUE 
#SET LOCK MODE TO WAIT 
SET isolation TO DIRTY READ
OPTIONS DELETE KEY CONTROL-T, INSERT KEY CONTROL-V, accept key RETURN, form line 2,
			NEXT KEY CONTROL-N, PREVIOUS KEY CONTROL-P
let FLINES = 15
let topt.typ = 1
let tparr[1] = "columns no type"
let tparr[2] = "columns with type"

INITIALIZE rdb.* to NULL

call tedit()

END MAIN


function tedit()
define
  i,j, Bagain, Bpr, 
  F10pr smallint,
  curr_pa, curr_sa smallint


call clear_lines(1,1)
call setzetasten("","SetUp","Search","Insert","","","SQL","","Options","Exit")
call zeigetasten(24)
open window hw1 at 2,2
  with 21 rows, 78 columns
  attribute(border,magenta,reverse)
open window te_win at 2,3
 with form "i_ftbed"
 attributes(border)
display 
"                          Table editor version 3.1                             "
at 1,1 
attribute(magenta,reverse)  

for i = 1 to 200
 INITIALIZE carr[i].* to NULL
end for
let cind = 1

let Bagain = false
let sizb = NULL
WHILE not Bagain

let F10pr = false
INPUT sizb without defaults from izbor

ON KEY(F2,Control-Z)
 call fset()
 if rdb.db is not NULL and rdb.tbl is not NULL then
  let sizb = 3
 end if

ON KEY(F3,Control-C)
 call tsearch() returning Bpr
 if Bpr then
	call tbrowse()
 end if

ON KEY(F4)
 call tins()

ON KEY(F7)
if rdb.db is null then
  error "Please enter first the DB name!"
  continue input
end if
open window grp_win at 3,3
 with form "i_fgrp"
 attributes(border,reverse)
call grpby_pr()
close window grp_win

ON KEY(F9, CONTROL-V)
 call toption()

ON KEY(CONTROL-W)

let ga_dsplymsg[1] = "This program was created by"
let ga_dsplymsg[2] = "Ivaylo Kaltchev Todorov"
let ga_dsplymsg[3] = "Comments welcomed - ivokt@hotmail.com"
call message_window(10,15)


ON KEY(F10,CONTROL-E)
 let F10pr = true 
 let Bagain = true
 exit input

END INPUT #INPUT ss from izbor

if F10pr then
 exit program
end if

case sizb
 when "2"
  call fset()
 if rdb.db is not NULL and rdb.tbl is not NULL then
  let sizb = 3
 end if

 when "3"
 call tsearch() returning Bpr
 if Bpr then
	call tbrowse()
 end if

 when "4"
  call tins()

 when "7"
if rdb.db is null then
  error "Please enter first the DB name!"
  exit case 
end if
open window grp_win at 3,3
 with form "i_fgrp"
 attributes(border,reverse)
call grpby_pr()
close window grp_win

 when "9"
  call toption()
end case

END WHILE #WHILE not Bagain


end function #function tedit()


function dbcheck()
#checks and sets the database


database rdb.db
if status <> 0 then return false
	       else return true
end if

end function #function dbcheck


function tbcheck()
#checks for the table rdb.table and sets rdb.tabid to the tabid of the table

let gstr = "select * from ",rdb.tbl clipped
prepare ssss from gstr
if status <> 0 then return false end if

let rdb.tabid = 0
select tabid into rdb.tabid from systables
	where tabid >= 100 and tabname = rdb.tbl

return true

end function #function tbcheck()

	
function fldcheck()
#checks for the existence of the fileds in carr array for the table rdb.tbl
define i smallint


let gstr = null
for i = 1 to cind
 let gs1 = "select ",carr[i].col clipped," from ",rdb.tbl clipped
 prepare ssssd from gs1
 if status <> 0 then
  if gstr is null then let gstr = carr[i].col clipped 
		  else let gstr = gstr clipped,", ", carr[i].col clipped
  end if
 end if
{
 select * from syscolumns where tabid = rdb.tabid and colname = carr[i].col 
  if status = notfound then 
  if gstr is null then let gstr = carr[i].col clipped 
		  else let gstr = gstr clipped,", ", carr[i].col clipped
  end if
  end if
}
end for#for i = 1 to cind

end function #function fldcheck()


function tbinit()
#fills the array carr with all the columns of the table rdb.tbl

define i smallint

DECLARE ccol CURSOR WITH HOLD FOR
 select colname, colno from syscolumns where tabid = rdb.tabid order by colno


let cind = 1
FOREACH ccol INTO carr[cind].col
let cind = cind + 1
if cind > 200 then
 error "There can not be more than 200 columns!"
 sleep 5
 exit FOREACH
end if
END FOREACH #FOREACH ccol INTO carr[i].col
let cind = cind - 1

end function#function tbinit()

function fset()
#sets the values for the database, table and column names
define
  F10pr,i,j smallint,
  curr_pa, curr_sa smallint

 let F10pr = false
 let gs1 = rdb.db
 INPUT rdb.db WITHOUT DEFAULTS from db ATTRIBUTE(reverse)

 after field db
   if gs1 is null or rdb.db <> gs1 then
   call dbcheck() returning i
   if  not i then
	error "The specified DB doesn't exist! Please enter its name again!"
	next field db
   end if
   end if#if rdb.db <> gs1 then

  ON KEY(ESC,CONTROL-E)
   display by name rdb.db
   if rdb.db is not NULL and rdb.db <> " " then
   if gs1 is null or rdb.db <> gs1 then
   call dbcheck() returning i
   if  not i then
	error "The specified DB doesn't exist! Please enter its name again!"
	next field db
   end if
   end if
   END IF#if rdb.db is not NULL and rdb.db <> " " then
    let F10pr = true
    exit INPUT
 END INPUT

IF not F10pr then
 INPUT rdb.tbl WITHOUT DEFAULTS from tbl ATTRIBUTE(reverse)

 after field tbl
 let rdb.tbl = get_fldbuf(tbl)
 if rdb.tbl is not null then
   call tbcheck() returning i
   if  i = 0  then
	error "The specified table doesn't exist! Please enter its name again!"
	next field tbl
   end if
 end if

  ON KEY(CONTROL-O)
   call tbl_pop(4,20,19,"tables","tabid","tabname","SYSTABLES") 
		returning i 
  if i is not NULL then 
    select tabname into rdb.tbl from SYSTABLES where tabid  = i
  end if
  display rdb.tbl to tbl 

  ON KEY(ESC,CONTROL-E)
  let rdb.tbl = NULL
   display by name rdb.tbl
  {
   let rdb.tbl = get_fldbuf(tbl)
   display by name rdb.tbl
   if rdb.tbl is not NULL and rdb.tbl <> " " then
   call tbcheck() returning i
   if  not i then
	error "The specified table doesn't exist! Please enter its name again!"
	#error "Dadenata tablica ne sy]estwuwa! Molq wywedete q otnowo!"
	next field tbl
   end if
   END IF #if rdb.tbl is not NULL and rdb.tbl <> " " then
   }
    let F10pr = true
    exit INPUT
 END INPUT
END IF #IF not F10pr then
 
 IF not F10pr then
   OPTIONS
   INSERT KEY CONTROL-V , DELETE key CONTROL-T 
   for i=1 to 14 
    display "" to sa_col[i].*
   end for
   call SET_COUNT(cind) 
#   INPUT ARRAY carr WITHOUT DEFAULTS from sa_col.* attribute(reverse)
   INPUT ARRAY carr from sa_col.* attribute(reverse)

  BEFORE ROW
    let curr_pa = ARR_CURR()
    let curr_sa = SCR_LINE()

ON KEY(CONTROL-O)
  select tabid into i from SYSTABLES where tabname = rdb.tbl
  let gs1 = "tabid = ",i USING "<<<<<<<<<<"
   call tbl_pop(4,20,19,"columns","colno","colname","SYSCOLUMNS") 
		returning j 
  if j is not NULL then 
    select colname into carr[curr_pa].col from SYSCOLUMNS where colno  = j and
				tabid = i
  end if
  display carr[curr_pa].col to sa_col[curr_sa].col 

ON KEY(F8,CONTROL-V)
IF carr[1].col is not NULL and carr[1].col <> " " then
 if prompt_window("Do You want to empty the field list",10,15) 
			then
	for i = 1 to 200
	 INITIALIZE carr[i].* to NULL
	end for
	for i = 1 to FLINES
	display "" to sa_col[i].col
	end for
	let cind = 1
  end if#if prompt window("Velaete li naistina za~istwane na poletata",10,15)
END IF#IF carr[1].col is not NULL and carr[1].col <> " " then

   ON KEY(ESC, CONTROL-E)
IF carr[1].col is NULL or carr[1].col = " " then
	for i = 1 to 200
	 INITIALIZE carr[i].* to NULL
	end for
	for i = 1 to FLINES
	display "" to sa_col.col
	end for
	let cind = 1
	let F10pr = true
 	exit INPUT
END IF #IF carr[1].col is NULL or carr[1].col = " " then
 if prompt_window("Do You want to empty the field list",10,15) 
			then
	for i = 1 to 200
	 INITIALIZE carr[i].* to NULL
	end for
	for i = 1 to FLINES
	display "" to sa_col.col
	end for
	let cind = 1
	let F10pr = true
 	exit INPUT
END IF#IF carr[1].col is not NULL and carr[1].col <> " " then

  ON KEY(ACCEPT)
   let cind = ARR_COUNT()
   while cind > 1 and (carr[cind].col is null or carr[cind].col = " ")
	let cind = cind - 1
   end while 
   call fldcheck() 
   if gstr is not null or gstr <> " " then
	#error "Za zadadenata tablica ne sy]estwuwat poletata: ",gstr clipped 
	error "For the specified table do not exist the fields: ",gstr clipped 
	continue INPUT 
   end if
   exit INPUT

   END INPUT #INPUT ARRAY carr WITHOUT DEFUALTS from sa_col

   
   IF carr[1].col is NULL or carr[1].col = " " then
	call tbinit()
	for i = 1 to FLINES
	 display carr[i].col to sa_col[i].col attribute(reverse)
	end for
   END IF 
   if topt.typ = 2 then call typ_init()
		else
   for i = 1 to cind
    let cvarr[i].col = carr[i].col
   end for
   end if
  END IF#IF not F10pr then

  end function #fset


  function tsearch()
define
  F10pr,i smallint,
  curr_pa, curr_sa smallint

 
   if rdb.db is NULL or rdb.db = " " or 
   rdb.tbl is NULL or rdb.tbl = " " or 
   carr[1].col is NULL or carr[1].col = " " then
	error "Enter first the name of the DB, table and the columns!"
	return false
   end if 

   OPTIONS
   INSERT KEY f30, DELETE key f31 
   call SET_COUNT(cind) 
   let F10pr = false
   INPUT ARRAY cvarr WITHOUT DEFAULTS from sa_cv.* attribute(reverse)


   BEFORE ROW
    let curr_pa = ARR_CURR()
    let curr_sa = SCR_LINE()
    IF curr_pa >= cind then
	error "The number of values cannot exceed the number of columns!"
	continue INPUT
    END IF	

    BEFORE FIELD col
     next field val
   

ON KEY(F8,CONTROL-O)
IF cvarr[1].val is not NULL and cvarr[1].val <> " " then
 if prompt_window("Do You want to empty the field list",10,15) 
			then
	for i = 1 to 200
	 INITIALIZE cvarr[i].val to NULL
	end for
	for i = 1 to FLINES
	display "" to sa_val[i].val
	end for
	let vind = 1
  end if#if prompt window
END IF#IF cvarr[1].val is not NULL and cvarr[1].val <> " " then

   ON KEY(ESC, CONTROL-E)
#IF cvarr[1].val is NULL or cvarr[1].val = " " then
	for i = 1 to 200
	 INITIALIZE cvarr[i].val to NULL
	end for
	for i = 1 to FLINES
	display "" to sa_val[i].val
	end for
	let vind = 1
	let F10pr = true
 	exit INPUT
#END IF #IF cvarr[1].val is NULL or cvarr[1].val = " " then

 if prompt_window("Do You want to empty the field list",10,15) 
			then
	for i = 1 to 200
	 INITIALIZE cvarr[i].val to NULL
	end for
	for i = 1 to FLINES
	display "" to sa_val[i].val
	end for
	let vind = 1
	let F10pr = true
 	exit INPUT
END IF#IF cvarr[1].val is not NULL and cvarr[1].val <> " " then
}

  ON KEY(ACCEPT)
  let i = ARR_CURR()
   if get_fldbuf(val) IS NOT null AND get_fldbuf(val) <> " " then 
     let cvarr[i].val = get_fldbuf(val)
   end if
   let vind = ARR_COUNT()
   while vind > 1 and (cvarr[vind].val is null or cvarr[vind].val = " ")
	let vind = vind - 1
   end while 
   for i = 1 to vind
    let varr[i].val = cvarr[i].val
   end for 
   call valcheck() returning i
   if gstr is null or gstr = " " then
	error 
"Error ",i USING "<<<<<<"," by the search criteria! Please enter the values again!" 
	continue INPUT 
   end if
   if i = NOTFOUND then
	error "No rows were found for the specified criteria!"
	continue INPUT 
   end if
   exit INPUT

   END INPUT #INPUT ARRAY cvarr WITHOUT DEFUALTS from sa_val

    
   return not F10pr
   

  end function #function tsearch()

  
{
  function is_op(ind)
  #shows whether the operation in varr contains operation

  define ind smallint
  define i smallint

  let i = 1
  while varr[ind].val[i] = " " and i < 200
	let i = i+1
  end while
  if i = 200 then return false end if
  if varr[ind].val[i] = "<" or varr[ind].val[i] = ">" or varr[ind].val[i] = "="
		then return true
  end if
  if varr[ind].val[i] = "m" and i < 190 then
	if varr[ind].val[i,i+6] = "matches" then return true end if
  end if
  if varr[ind].val[i] = "b" and i < 190 then
	if varr[ind].val[i,i+6] = "between" then return true end if
  end if
  return false

  end function #function is_op
}


  function val_trnsf()
  define i smallint

  let varr[1].val = fvrec.v1 let varr[2].val = fvrec.v2 
  let varr[3].val = fvrec.v3 let varr[4].val = fvrec.v4 
  let varr[5].val = fvrec.v5 let varr[6].val = fvrec.v6 
  let varr[7].val = fvrec.v7 let varr[8].val = fvrec.v8 
  let varr[9].val = fvrec.v9 let varr[10].val = fvrec.v10 
  let varr[11].val = fvrec.v11 let varr[12].val = fvrec.v12 
  let varr[13].val = fvrec.v13 let varr[14].val = fvrec.v14 
  let varr[15].val = fvrec.v15 let varr[16].val = fvrec.v16 
  let varr[17].val = fvrec.v17 let varr[18].val = fvrec.v18 
  let varr[19].val = fvrec.v19 let varr[20].val = fvrec.v20 
  let varr[21].val = fvrec.v21 let varr[22].val = fvrec.v22 
  let varr[23].val = fvrec.v23 let varr[24].val = fvrec.v24 
  let varr[25].val = fvrec.v25 let varr[26].val = fvrec.v26 
  let varr[27].val = fvrec.v27 let varr[28].val = fvrec.v28 
  let varr[29].val = fvrec.v29 let varr[30].val = fvrec.v30 
  let varr[31].val = fvrec.v31 let varr[32].val = fvrec.v32 
  let varr[33].val = fvrec.v33 let varr[34].val = fvrec.v34 
  let varr[35].val = fvrec.v35 let varr[36].val = fvrec.v36 
  let varr[37].val = fvrec.v37 let varr[38].val = fvrec.v38 
  let varr[39].val = fvrec.v39 let varr[40].val = fvrec.v40 
  let varr[41].val = fvrec.v41 let varr[42].val = fvrec.v42 
  let varr[43].val = fvrec.v43 let varr[44].val = fvrec.v44 
  let varr[45].val = fvrec.v45 let varr[46].val = fvrec.v46 
  let varr[47].val = fvrec.v47 let varr[48].val = fvrec.v48 
  let varr[49].val = fvrec.v49 let varr[50].val = fvrec.v50 
  let varr[51].val = fvrec.v51 let varr[52].val = fvrec.v52 
  let varr[53].val = fvrec.v53 let varr[54].val = fvrec.v54 
  let varr[55].val = fvrec.v55 let varr[56].val = fvrec.v56 
  let varr[57].val = fvrec.v57 let varr[58].val = fvrec.v58 
  let varr[59].val = fvrec.v59 let varr[60].val = fvrec.v60 
  let varr[61].val = fvrec.v61 let varr[62].val = fvrec.v62 
  let varr[63].val = fvrec.v63 let varr[64].val = fvrec.v64 
  let varr[65].val = fvrec.v65 let varr[66].val = fvrec.v66 
  let varr[67].val = fvrec.v67 let varr[68].val = fvrec.v68 
  let varr[69].val = fvrec.v69 let varr[70].val = fvrec.v70 
  let varr[71].val = fvrec.v71 let varr[72].val = fvrec.v72 
  let varr[73].val = fvrec.v73 let varr[74].val = fvrec.v74 
  let varr[75].val = fvrec.v75 let varr[76].val = fvrec.v76 
  let varr[77].val = fvrec.v77 let varr[78].val = fvrec.v78 
  let varr[79].val = fvrec.v79 let varr[80].val = fvrec.v80 
  let varr[81].val = fvrec.v81 let varr[82].val = fvrec.v82 
  let varr[83].val = fvrec.v83 let varr[84].val = fvrec.v84 
  let varr[85].val = fvrec.v85 let varr[86].val = fvrec.v86 
  let varr[87].val = fvrec.v87 let varr[88].val = fvrec.v88 
  let varr[89].val = fvrec.v89 let varr[90].val = fvrec.v90 
  let varr[91].val = fvrec.v91 let varr[92].val = fvrec.v92 
  let varr[93].val = fvrec.v93 let varr[94].val = fvrec.v94 
  let varr[95].val = fvrec.v95 let varr[96].val = fvrec.v96 
  let varr[97].val = fvrec.v97 let varr[98].val = fvrec.v98 
  let varr[99].val = fvrec.v99 let varr[100].val = fvrec.v100 
  let varr[101].val = fvrec.v101 let varr[102].val = fvrec.v102 
  let varr[103].val = fvrec.v103 let varr[104].val = fvrec.v104 
  let varr[105].val = fvrec.v105 let varr[106].val = fvrec.v106 
  let varr[107].val = fvrec.v107 let varr[108].val = fvrec.v108 
  let varr[109].val = fvrec.v109 let varr[110].val = fvrec.v10 
  let varr[111].val = fvrec.v111 let varr[112].val = fvrec.v112 
  let varr[113].val = fvrec.v113 let varr[114].val = fvrec.v114 
  let varr[115].val = fvrec.v115 let varr[116].val = fvrec.v116 
  let varr[117].val = fvrec.v117 let varr[118].val = fvrec.v118 
  let varr[119].val = fvrec.v119 let varr[120].val = fvrec.v120 
  let varr[121].val = fvrec.v121 let varr[122].val = fvrec.v122 
  let varr[123].val = fvrec.v123 let varr[124].val = fvrec.v124 
  let varr[125].val = fvrec.v125 let varr[126].val = fvrec.v126 
  let varr[127].val = fvrec.v127 let varr[128].val = fvrec.v128 
  let varr[129].val = fvrec.v129 let varr[130].val = fvrec.v130 
  let varr[131].val = fvrec.v131 let varr[132].val = fvrec.v132 
  let varr[133].val = fvrec.v133 let varr[134].val = fvrec.v134 
  let varr[135].val = fvrec.v135 let varr[136].val = fvrec.v136 
  let varr[137].val = fvrec.v137 let varr[138].val = fvrec.v138 
  let varr[139].val = fvrec.v139 let varr[140].val = fvrec.v140 
  let varr[141].val = fvrec.v141 let varr[142].val = fvrec.v142 
  let varr[143].val = fvrec.v143 let varr[144].val = fvrec.v144 
  let varr[145].val = fvrec.v145 let varr[146].val = fvrec.v146 
  let varr[147].val = fvrec.v147 let varr[148].val = fvrec.v148 
  let varr[149].val = fvrec.v149 let varr[150].val = fvrec.v150 
  let varr[151].val = fvrec.v151 let varr[152].val = fvrec.v152 
  let varr[153].val = fvrec.v153 let varr[154].val = fvrec.v154 
  let varr[155].val = fvrec.v155 let varr[156].val = fvrec.v156 
  let varr[157].val = fvrec.v157 let varr[158].val = fvrec.v158 
  let varr[159].val = fvrec.v159 let varr[160].val = fvrec.v160 
  let varr[161].val = fvrec.v161 let varr[162].val = fvrec.v162 
  let varr[163].val = fvrec.v163 let varr[164].val = fvrec.v164 
  let varr[165].val = fvrec.v165 let varr[166].val = fvrec.v166 
  let varr[167].val = fvrec.v167 let varr[168].val = fvrec.v168 
  let varr[169].val = fvrec.v169 let varr[170].val = fvrec.v170 
  let varr[171].val = fvrec.v171 let varr[172].val = fvrec.v172 
  let varr[173].val = fvrec.v173 let varr[174].val = fvrec.v174 
  let varr[175].val = fvrec.v175 let varr[176].val = fvrec.v176 
  let varr[177].val = fvrec.v177 let varr[178].val = fvrec.v178 
  let varr[179].val = fvrec.v179 let varr[180].val = fvrec.v180 
  let varr[181].val = fvrec.v181 let varr[182].val = fvrec.v182 
  let varr[183].val = fvrec.v183 let varr[184].val = fvrec.v184 
  let varr[185].val = fvrec.v185 let varr[186].val = fvrec.v186 
  let varr[187].val = fvrec.v187 let varr[188].val = fvrec.v188 
  let varr[189].val = fvrec.v189 let varr[190].val = fvrec.v190 
  let varr[191].val = fvrec.v191 let varr[192].val = fvrec.v192 
  let varr[193].val = fvrec.v193 let varr[194].val = fvrec.v194 
  let varr[195].val = fvrec.v195 let varr[196].val = fvrec.v196 
  let varr[197].val = fvrec.v197 let varr[198].val = fvrec.v198 
  let varr[199].val = fvrec.v199 let varr[200].val = fvrec.v200 

  for i =1 to cind
   let cvarr[i].val = varr[i].val
  end for

  end function #function val_trnsf()

  function typ_init()
  define i smallint

   for i=1 to cind
     call colltype(rdb.tbl,carr[i].col)
     let cvarr[i].col = gstr clipped
     if i <= FLINES then
     display cvarr[i].col to sa_col[i].col attribute(reverse)
     end if
   end for

   end function #typ_init()

function when_error()

WHENEVER ERROR STOP

end function
