globals "i_tglob.4gl"
{
globals
define
ga_dsplymsg ARRAY[5] of CHAR(50) #izpolzwa se za predawane na syob]eniq kym
end globals
}
define Brefr SMALLINT
define pa_spop ARRAY[20] OF RECORD #masiw, w kojto se syhranqwat stojnosti ot BD
 line      char(900)
END RECORD,
collen smallint 	


#########################################################
FUNCTION col_popup()
#########################################################

################################################################################
# popup - men¾ za sprawkata pod nomer ncol w tablicata col  		       #
# parametri:								       #
# ncol - nomer na sprawkata w tablica col (za izbqgwane na koliziq, w slu~aj na#
#        postoqnna tablica col i nqkolko ednowremenni reporta)		       #
# tmpf - ime na originalniq fajl na sprawkata - pri izpe~atwane se izpolzwa toj#
# 	 a ne negowa modifikaciq	 				       #
# Brun - flag, dali popup - men¾to se izpolzwa s colrun ili colview	       #
################################################################################

define ncol SMALLINT, nmstr char(76), tmpf, cuttmpf char(50), Brun SMALLINT
define
collist char(900), cstr char(400), ordstr char(100),
pa_str ARRAY[20] OF RECORD #niz, kojto se izobrazqwa s DISPLAY ARRAY
 line      char(76) 	
END RECORD,
str,str1      char(480),  #nizowe, w kojto se podgotwqt prepare -zaqwki 
total_spops, 		  #ob] broj na redowete za sprawkata
total_pages, page INTEGER, #ob] broj stranici na sprawkata i teku]a stranica
idx        SMALLINT,
curidx, 		  #indeks na teku]iq zapis w mnovestwoto za sprawkata
spopidx, 
ciold  SMALLINT,	  #promenliwa za zapazwane na stariq indeks	
i,j       	        SMALLINT,
fetch_spops	SMALLINT,  #flag za kraj na redowete ot sprawkata
array_size	SMALLINT,  #broj na elementite, koito ]e se izobrazqwat 
			   #	ednowremenno na ekrana
array_sz, 		   #za slu~aq, kogato broq na redowete e po-malyk ot
		           #array_size - primerno dostignata e kraq na sprawkata
asold SMALLINT,
curr_pa, curr_sa SMALLINT,
Bin             SMALLINT,
B_din           SMALLINT,
Fpr             SMALLINT,
AA, BB          SMALLINT,
F10pr,Bfirst, F5pr,Bhrsz    SMALLINT,
otmestw, 		   #otmestwane otlqwo w masiwa pa_spop -
			   #izobrazqwa se na ekrana pa_spop[otmestw,otmestw+76]	
k, l, Bprt, 		   #flag dali e bil otpe~atan fajla
Bfl, Bekr, 		   #flagowe - sprawkata na fajl, ili na ekrana 
Bend, 	                   #flag za predwivwane w kraq po [iro~ina na sprawkata
otmlft, otmrgt, olft, orgt, #za markirane na granica wyrhu sprawkata otlqwo i
			    # otdqsno
maxl,			   #maksimalna [iro~ina na sprawkata
col_wdt			   #za fiksirane na [iro~ina na fajla pri nacepwane 
			   #na fajla
 SMALLINT,
printn, fnm      char(40), errstr, errstr1, runstr char(80),
notm smallint

options
accept key RETURN,message line last
WHENEVER ERROR CONTINUE

LET curidx = 0
LET ciold = 0
LET F10pr = false
LET Bend = false
LET array_size = 16 
LET array_sz = array_size
LET fetch_spops = FALSE
LET F5pr = true
LET Bhrsz = false 
LET Bfirst = true 
LET otmestw = 1
LET otmlft = 0
LET otmrgt = 0
LET cstr = "1=1"
LET ordstr = ""
LET Bprt = false
for i = 1 to 20
 let pa_spop[i].line = null
end for
call len_calc()
call nm_trnsf()
let collist = gstr clipped

OPEN WINDOW w_pop at 3,2
with form "i_fclpop"
attribute(border,blue,reverse,form line 2)
let nmstr = "DB: ",rdb.db clipped,"  Table: ",rdb.tbl clipped
let l = length(nmstr)
let k = (76 - l) / 2
for i = l to 1 step -1
 let nmstr[i+k] = nmstr[i]
end for
for i = 1 to k
 let nmstr[i] = " "
end for
display nmstr to sime 
{
display 
"CONTROL-O - pe~at  CONTROL-W - wyw fajl  F5 - vi  F8 - razcepwane  ESC - izhod"
at 21,1 attribute(reverse)
}
WHILE F5pr #za cikyl pri natiskane na klawi[a F5 - wlizane wyw vi - redaktora  
let BB = true
WHILE BB
let BB = false
LET fetch_spops = FALSE
LET array_sz = array_size
#podgotowka na prepare - niz za popup-men¾to
let str = "select ",cllstr clipped," from ",rdb.tbl clipped,
	  " where ",wstr clipped," and ",cstr clipped
if ordstr <> "" 
	then let str = str clipped," order by ",ordstr clipped 
		else
if ostr is not null and ostr <> " " 
	then let str = str clipped," order by ",ostr clipped 
end if
end if
let str1 = "select count(*) from ",rdb.tbl clipped,
	  " where ",wstr clipped
prepare selAnw from str 
prepare selAnw1 from str1 
declare c_spop SCROLL CURSOR WITH HOLD for selAnw
declare c_spop1 SCROLL CURSOR WITH HOLD for selAnw1
OPEN c_spop
OPEN c_spop1
fetch c_spop1 into total_spops #zarevdane w total_spops na borq na redowete 
IF (status = 0) THEN
LET fetch_spops = TRUE
LET idx = 0
ELSE
--* If unable to open cursor, return NULL values
error 
#"open cursor - newyzmovno!!!                                                  "
"open cursor - failure!!!"
LET idx = 1
END IF

IF Bfirst then
  let idx = 1
  FETCH absolute gabsnum c_spop INTO fvrec.*
  call val1_trnsf(idx) 
  let curidx = gabsnum
end if
let Bfirst = true
WHILE fetch_spops		-- still have rows to see
let AA = true
WHILE AA
let AA = false
if (not Bhrsz) and (ciold <> 0) then 
		#wyzstanowqwane na predi[ni stojnosti sled natiskane na F8
 let idx = 1
 let array_sz = asold
 let curidx = ciold
 FETCH relative curidx c_spop INTO fvrec.*
 call val1_trnsf(idx)
 let ciold = 0
end if
WHILE (idx < array_sz)    -- still have room in program array
LET idx = idx + 1
--* Fetch next VirSZ row into program array
FETCH c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx + 1
 if (status = NOTFOUND) then
     let curidx = curidx - 1
     let idx = idx - 1
     EXIT WHILE
  end if
END WHILE #WHILE (idx < array_sz)  
if not Bhrsz then LET asold = array_sz end if
LET array_sz = array_size
if BB then exit WHILE end if
--* If there are still more to see (after array is full), notify
--*   user of special key sequence to see more orders.
------------------------
#iz~islqwane i izobrazqwane na teku]ata stranica na ekrana
let total_pages = (total_spops / array_size) 
if (total_spops mod array_size) > 0 then let total_pages = total_pages + 1
end if
if curidx < 0 then let curidx = total_spops + curidx end if
let page = ((curidx+array_size-idx) / array_size) 
call poppage(77,total_pages,page)

--* No more rows to see
IF (idx = 0) THEN
IF not Brun and Bfirst then
#let ga_dsplymsg[1] = "Za teku]ata popup-sprawka nqma nikakwi danni!!!"
let ga_dsplymsg[1] = "For the current popup-report there is no data!"
call message_window(11,15)
LET idx = 1
close window w_pop
close c_spop
RETURN  false
else
#error "Nqma powe~e zapisi w tazi posoka!!!"
error "There are no records in this direction!!!"
let idx = 1
let i = -array_size+1
FETCH RELATIVE i c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx + i
if status = NOTFOUND then
FETCH FIRST c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = 1
end if
end if #IF Bfirst then
ELSE #IF (idx = 0) THEN

--* Initialize size of program array so ARR_COUNT() can track it
CALL SET_COUNT(idx)

--* Display contents of pa_spop program array in sa_ screen
------------------------
LET int_flag = FALSE
LET Fpr = false
if Bend then 
 let otmestw = collen
 let otmestw = otmestw - 60
 if otmestw <= 0 then let otmestw = 0 end if
end if 
LET Bend = false
if otmestw + 76 > 900 then
    let otmestw = 900 - 76
end if
for i=1 to idx
let pa_str[i].line = pa_spop[i].line[otmestw,otmestw+76]
end for  
let gstr = collist[otmestw,otmestw+76]
display gstr to colime
{
#izobrazqwane na otmestwaneto

display otmestw USING "###" at 1,1
let l  = otmestw + 75
display l USING "###" at 1, 76
}
DISPLAY ARRAY pa_str TO sa_col.* attribute(white)
#pokazwat se array_sz  elementi - pri wsqko natiskane na klawi[ za
# dwivenie - strelki, PgUp, PgDn ... se prawi Fetch na pyrwiq element
# ot sledwa]ite array_sz (spored dwivenieto) elementi, izliza se ot 
# DISPLAY ARRAY i w cikyl se zarevdat sledwa]ite elementi i otnowo se
# wliza w DISPLAY ARRAY

ON KEY(down) #dwivenie nadolu po sprawkata
let Fpr = true
let i = -idx+2 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val1_trnsf(idx)
if not(status = NOTFOUND) then 
let curidx = curidx + i
if array_sz < array_size then
let array_sz = array_sz - 1
end if
	else
#error "Nqma powe~e zapisi w tazi posoka!!!"
error "There are no records in this direction!!!"
end if
exit display

ON KEY(up)  #dwivenie nagore po sprawkata
let Fpr = true
let i = -idx
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val1_trnsf(idx)
if not(status = NOTFOUND) then 
let curidx = curidx + i
if array_sz < array_size then
let array_sz = array_sz + 1
end if
else
#error "Nqma powe~e zapisi w tazi posoka!!!"
error "There are no records in this direction!!!"
FETCH FIRST c_spop INTO fvrec.*
call val1_trnsf(idx) 
let curidx = 1
end if
exit display

ON KEY(left) #dwivenie po [iro~ina na sprawkata - nalqwo 30 pozicii 
if otmestw - 1 > 0 then
let i = otmestw - 30
if i < 0 then
  let otmestw = 1
         else
let otmestw = otmestw - 30
end if
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx+i
exit display
end if #if otmestw - 1 > 0 then

ON KEY(right) #dwivenie po [iro~ina na sprawkata - nadqsno 30 pozicii 
if otmestw + 1 + 76  < 900 then
let i = otmestw + 30
if i + 76 > 900 then
    let otmestw = 900 - 76
                else
let otmestw = otmestw + 30
end if
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx + i
exit display
end if #if otmestw + 76 +1 > 0 then

ON KEY(CONTROL-V) #dwivenie po [iro~ina na sprawkata - w na~aloto 
let otmestw = 1 
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx + i
exit display

ON KEY(CONTROL-B) #dwivenie po [iro~ina na sprawkata - w kraq
let Fpr = true
let Bend = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx + i
exit display

ON KEY(F3) #dwivenie po [iro~ina na sprawkata - nalqwo 1 poziciq   
if otmestw - 1 > 0 then
let otmestw = otmestw - 1
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx + i
exit display
end if #if otmestw - 1 > 0 then

ON KEY(F4,CONTROL-G)  #dwivenie po [iro~ina na sprawkata - nadqsno 1 kolonka
if otmestw + 76 + 1 < 900 then
let otmestw = otmestw + 1
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx + i
exit display
end if #if otmestw + 76 +1 > 0 then

ON KEY(CONTROL-Z) #dwivenie po [iro~ina na sprawkata - nalqwo 1 kolonka   
call near_field("l",otmestw) returning notm
if otmestw - notm > 0 then
let otmestw = otmestw - notm
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx + i
exit display
end if #if otmestw - notm > 0 then

ON KEY(CONTROL-T)  #dwivenie po [iro~ina na sprawkata - nadqsno 1 poziciq
call near_field("r",otmestw) returning notm
if otmestw + 76 + notm < 1900 then
let otmestw = otmestw + notm 
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx + i
exit display
end if #if otmestw + 76 +notm > 0 then

ON KEY(f28,nextpage,CONTROl-N) #edna stranica nadolu
let Fpr = true
LET idx = 0
exit display

ON KEY(F8, CONTROL-O)
  let Fpr = true
  let F5pr = true 
 if not Bhrsz then
  open window ffind_win at 10,22 
   with form "i_fttcon"
   attribute(cyan,border,form line 2) 
  let F10pr = false
  let cstr = null
  INPUT BY NAME cstr 
   on key(ESC, control-E)
    let F10pr = true
    let cstr = "1=1"
    exit input
   AFTER INPUT
   if cstr is null or cstr = " " then let cstr = "1=1" end if
   let str = "select ",cllstr clipped," from ",rdb.tbl clipped,
	  " where ",wstr clipped," and ",cstr clipped
   prepare cprob from str
   if status <> 0 then
	#error "Gre[ka pri zadawane na kriteriite!"
	error "Error by the setting of criteria!"
	continue input
   end if
  end input
if cstr is null then let cstr = "1=1" end  if
if not F10pr then
  let ordstr = null
  INPUT BY NAME ordstr 
   on key(ESC, control-E)
    let F10pr = true
    let ordstr = null
    exit input
   AFTER INPUT
    if ordstr is not null then
   let str = "select ",cllstr clipped," from ",rdb.tbl clipped,
	  " where ",wstr clipped," and ",cstr clipped, " order by ",ordstr
   prepare cprob1 from str
   if status <> 0 then
	#error "Gre[ka pri zadawane na podredbata!"
	error "Error by the setting of the order!"
	continue input
   end if
    end if#if ordstr is not null then
  END INPUT
  end if#if not F10pr then
  close window ffind_win
  let Bhrsz = true
  let fetch_spops = false
  let ciold = curidx - idx + 1
  let curidx = 0
  clear form
  exit display

 else #if not Bhrsz then
   let ordstr = ""
   let Bhrsz = false
   let fetch_spops = false
   let cstr = "1=1"
   exit display
 end if

 


ON KEY(f27,prevpage, Control-P) #dwivenie edna stranica nazad
let Fpr = true
let i = -idx -array_size + 1
LET idx = 1
FETCH RELATIVE i c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = curidx + i
IF (status = NOTFOUND) THEN		--* no more orders to see
error "Nqma predi[ni zapisi!!!" 
FETCH FIRST c_spop INTO fvrec.* 
call val1_trnsf(idx)
let curidx = 1
END IF
exit display


ON KEY (F6,CONTROl-F) #pridwivwane w na~aloto na sprawkata
LET Fpr = true
LET idx = 1
FETCH FIRST c_spop INTO fvrec.* 
call val1_trnsf(idx)
LET curidx = 1
exit display

ON KEY(F7,CONTROl-W) #pridwivwane w kraq na sprawkata
let Fpr = true
let idx = 1
FETCH LAST c_spop into fvrec.* 
call val1_trnsf(idx)
let i = -array_size + 1
FETCH relative i c_spop into fvrec.* 
call val1_trnsf(idx)
if status = NOTFOUND then
FETCH FIRST c_spop into fvrec.* 
call val1_trnsf(idx)
let curidx = 1
      else
let curidx = total_spops +i
end if
exit display 

ON KEY(CONTROL-U) #izlizane w UNIX - prompt
 error 
"                                       Napi[ete exit za wry]ane kym programata!!!"
 run "ksh"


ON KEY(ESC,CONTROL-E) #izhod ot razglevdane
let F10pr = true
let F5pr = true
exit display

END DISPLAY

--* If user pressed either Accept or Cancel (not F or CONTROL-B), 
--*   exit WHILE loop that fetches more rows
------------------------
IF (not Fpr) and (idx <> 0) THEN
LET i = ARR_CURR()
LET fetch_spops = FALSE
LET F5pr = false
END IF

IF (not Fpr) and (int_flag or F10pr) THEN		--* user pressed Cancel
LET fetch_spops = false
LET curidx = curidx - idx + 1
LET gabsnum = curidx
LET int_flag = FALSE
LET F5pr = false
INITIALIZE pa_spop[i].* to NULL
close window w_pop
RETURN  false
END IF
let Bfirst = false
END IF #IF (idx = 0) THEN
END WHILE --WHILE AA
if BB then exit WHILE end if
END WHILE --WHILE fetch_spops
END WHILE --WHILE BB
END WHILE --WHILE F5pr
	
  close window w_pop

  let curidx = curidx - idx + 1
  if cstr = "1=1" and ordstr is null then
   let gabsnum = curidx
  end if
  RETURN true

END FUNCTION  -- col_popup --


function len_calc()
define i smallint, css char(100)

for i = 1 to cind
 call colltype(rdb.tbl,carr[i].col) 
 let clen[i] = gs1
end for
end function#function len_calc

function val1_trnsf(idx)
define idx smallint
define i,l,m,l1,k smallint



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

let l = 1
for i = 1 to cind
 let l1 = length(carr[i].col) + 1
 let k = clen[i] +1
 let m = maxx(k,l1) + l
 let pa_spop[idx].line[l,m-1] = varr[i].val 
 let l = m+1
 #if l >= 900 then exit for end if
 if m-1 >= 800 then exit for end if
end for

end function

function nm_trnsf()
define i,l,l1,m smallint

let gstr = NULL
let l = 1
for i = 1 to cind
 let l1 = length(carr[i].col) + 1
 let m = maxx(clen[i]+1,l1) + l
 let gstr[l,m] = carr[i].col clipped
 let l = m+1 
 #if l >= 900 then exit for end if
 if m >= 900 then exit for end if
end for
let collen = m

end function #function nm_trnsf 

 
function near_field(fl,otm)
#wry]a dylvinata do naj-blizkoto pole
define otm smallint #otmestwane 
define i, len,l,l1, k,m smallint,
  	fl char(1)

IF fl = "l" then
if otm = 1 then return 0 end if
let len = 1
let i = 1
while len < otm and i <= cind
 let l1 = length(carr[i].col) + 1
 let k = clen[i] +1
 let m = maxx(k,l1) + 1
 let len = len + m 
 let i=i+1
end while
let otm = otm - (len - m) 
	     else#IF fl = "l" then
let len = 0
let i = 1
while len <= otm-1 and i <= cind
 let l1 = length(carr[i].col) + 1
 let k = clen[i] +1
 let m = maxx(k,l1) + 1
 let len = len + m 
 let i=i+1
end while
if not i > cind  then let otm = len - otm + 1 
		 else let otm = 0
end if
end if #IF fl = "l" then
return otm

end function #function  near_filed()



