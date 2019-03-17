################################################################################
# On line browser, izobrazqwa na ekrana dadena sprawka, zadadena kato          #
# parametyr - fajl kym browsera						       #
# (sy]estwuwat 2 wersii:						       #
#   1)rptview() - razglevdane na we~e gotowa sprawka			       #
#   2)rptrun()  - wersiq, pri koqto izgotwq]ata se w momenta sprawka se	       #
#     razglevda na ekrana, taka kakto e gotowa do momenta  		       #
# parametri: 								       #
# 1) ime na fajl, kojto se wizualizira					       #
# 2) Zaglawie na sprawkata						       #
################################################################################

globals
define 
 ga_dsplymsg ARRAY[5] of CHAR(50),	#globalen masiw sys syob]eniq
 len SMALLINT,
gtmpf char(130),
rstr char(700), 
gstr char(4200), gs1, gs2, gs3 char(1800), #globalni promenliwi za predawane na
					 # stojnosti mevdu funkcii
gGetTempc integer,
g_pwd     char(140),
call_cnt smallint,
g_flcnt  smallint,
g_fmask  char(200)
end globals

define Bnew  smallint #flag whether a new vieww file has been generated
define Brefr SMALLINT, #promenliwata se izpolzwa ot RUN-time wersiqta - rptrun
absnum, absnum1,absold,  #za zapazwane na absol¾tnata poziciq na kursor	
rptnum, 	       #za Run-time wersiqta - nomera na sprawkata, pod kojto
		        #se pazqt redowete i w tablicata rpt	
rptsnum, 	       #za serialniq nomer na reda za syob]eniq na Run-time
			#sprawka		
narg INTEGER	       #narg - broj na argumentite	
define ttmp, ttmp_old char(130), 
nstr char(70)
define
  menu_arr   array[99] of char (60), #za men¾tata
  dbs	     char(20),
  tpath      char(100),
  first_vis  smallint,
  curr       smallint,
  rpt_fl smallint,	#flag dali e syzdadena wremennata tablica rpt
  rpttmpf, rpttmpf_old,	#fajl w kojto se prigotwq za load reporta
  rpttmpf1,		#fajl w kojto se prigotwq za load klipnat report
  cuttmpf, cuttmpf_old, #fajl w kojto se klipwa daden report
  tmpf1 char(180),	#fajl za razglevdane na ~asti ot report
  irptno smallint,
  otmestw, ot, 		   #otmestwane otlqwo w masiwa pa_spop -
			   #izobrazqwa se na ekrana pa_spop[otmestw,otmestw+76]	
  total_spops, 		  #ob] broj na redowete za sprawkata
  nlines INTEGER, #broj na redowete wyw fajla
  maxlines INTEGER, #konstanta pokazwa]a maksimalniq broj redowe za razglevdane
  Bpart  SMALLINT, #flag dali fajla ]e se razglevda na ~asti
  lbeg, lend INTEGER, #red na~alo, red kraj
  Bfile			smallint, #flag koj fajl ]e se kopira i pe~ati
  scr_fl     smallint,
  Bsrch      smallint,
  Bgrep      smallint,
  Bgrall     smallint,
  Bpaste     smallint,
  rr record #record for the search and absolute positioning
    sname char(100),
    mfl char(1),
    pos integer,
    afl char(1)
  end record,
  nlines_old integer,
  psttmpf char(120),
  rvtmpf char(50),
  glbeg, glend integer, #lbeg and lend to set by start of rptview
  g_allf       smallint

MAIN
 
 WHENEVER ERROR STOP 
 #DEFER INTERRUPT
 call startlog("rv.errlog")
 let g_pwd = fgl_getenv("PWD1")
 let MAXlines =fgl_getenv("MAXL") 
 if MAXlines = " " or MAXlines is null then
   let MAxlines = 300
 end if
 let scr_fl =fgl_getenv("SCRDISP") 
 if scr_fl = " " or scr_fl is null then
   let scr_fl = 0 
 end if
 let Bfile = fgl_getenv("BFR_PROCESS") 
 if Bfile = " " or Bfile is null then
   let Bfile = true 
 end if
 let narg = num_args()
 if narg = 0 then
      display "\nUSAGE:"
      display "rv <file name> [<report name>] [max lines]\n"
      exit program
 end if
 #WHENEVER ERROR CONTINUE #inizializirane na BD
   let dbs = fgl_getenv("DBS")

   if dbs = " " or dbs is null then
      database onsts001
   else
      database dbs
   end if

   let tpath = fgl_getenv("TPATH")

   if tpath = " " or tpath is null then
      let tpath = "/home/itodorov/aa"
   end if

   {
 if status <> 0 then
   create database ivorpt
   create temp table rpt
   ( 
    rptser serial, #serialen nomer na zapisa - za podrevdane posledowatelno 
		   #na redowete
    rptno integer, #za nomer na sprawkata - pri powe~e ot edna 
		   #sprawka w tablicata (naj-we~e za sywmestimost s RUN-time
		   #wersiqta)
    line char(900) #redowe na sprawkata
   )
   let rpt_fl = 1
 grant connect to public
 end if #if status <> 0
# WHENEVER ERROR STOP
}
   if rpt_fl = 0 then
   create temp table rpt
   ( 
    rptser serial,
    rptno integer,
    line char(900)
   )
   let rpt_fl = 1
   create temp table srch_tmp
   (
   line_no integer
   )
		 else
   delete from rpt
   end if
   LET otmestw = 1
   let ttmp = arg_val(1)
   let ttmp_old = ttmp
   let gtmpf = arg_val(1)
   if arg_val(3) is not NULL and is_number(arg_val(3)) then
		let MAXLINES = arg_val(3)
						      else
		if is_number(arg_val(2)) then let MAXLINES = arg_val(2) end if
   end if
   let nstr = arg_val(2)
   if is_number(arg_val(2)) 
		then let nstr = arg_val(1) clipped," frames: ",
				nstr clipped," lines"
   end if
   if nstr is NULL or nstr = " " then
    let nstr = arg_val(1)
   end if

   let Bnew = true

   let cuttmpf_old = null
   #let rpttmpf_old = null
   let glbeg = null
   let glend = null
   let call_cnt = 0 #cnt for calls for rptview
   while Bnew
    let Bnew = false
    
    {
    if call_cnt > 1 and ttmp_old <> arg_val(1) then
     let rstr = "rm ",ttmp_old clipped
     run rstr
    end if
    let ttmp_old = ttmp
    }
    
    if not g_allf then
    let rvtmpf = ttmp
     call rptview(ttmp,nstr)
		  else
    let rvtmpf = gtmpf 
     let g_allf = false
     call rptview(gtmpf,nstr)
    end if

   end while

   let gstr = "rm ",tpath clipped,"/aaa",g_fmask clipped,"* 2>/dev/null"
   run gstr clipped

END MAIN

  
 


FUNCTION rptview(tmpf,nstr)

################################################################################
# sluvi za razglevdane na gotowa sprawka na ekrana			       #
# parametri:								       #
#  tmpf - fajl, kojto se izobrazqwa; 					       #
#  nstr - niz - ime na sprawkata, koqto se poqwqwa kato ime na sprawkata       #
#funkcii: dawa wyzmovnost za:						       #
# dwivenie po sprawkata nazad i napred sys kllawi[ite - strelki nagore, nadolu,#
# PgUp, PgDn, F6, F7							       #
# dwivenie nalqwo i nadqsno po [iro~inata na sprawkata - strelkite nalqwo i    #
# nadqsno, Ctrl-P, Ctrl-N     						       #
#razpe~atwane na sprawkata - Ctrl-O					       #
#kopirane na sprawkata wyw fajl - Ctrl-W				       #
#markirane na ~ast ot sprawkata - Ctrl-T, Ctrl-F			       #
################################################################################



define
 nstr char(70), runstr char(400),
 Brpt, i, Bprt SMALLINT,
 tmpf, ntmpf  char(120)

let call_cnt = call_cnt + 1
let rpttmpf = GetTempFile()
let rpttmpf1 = GetTempFile()
let ntmpf = GetTempFile()
#if call_cnt = 1 then
 let cuttmpf = GetTempFile()
 let cuttmpf = cuttmpf clipped,"rpt" 
#end if
let rpttmpf = rpttmpf clipped,"rpt" 
let rpttmpf1 = rpttmpf1 clipped,"rpt" 
let nlines = getf_lines(tmpf,ntmpf)
if nlines = 0 then
  #let ga_dsplymsg[1] = "Ukazaniqt fajl ne sy]estwuwa ili"
  #let ga_dsplymsg[2] = "e s nulewa dylvina!"
  let ga_dsplymsg[1] = "The specified file does not exist"
  let ga_dsplymsg[2] = "or has 0 size!"
  call message_window(10,15)
  return
end if

let tmpf1 = GetTempFile()
if nlines > MAXlines then 
	let Bpart = true
	if glbeg is not NULL then
	 let lbeg = glbeg
	 let lend = glend
			     else
	let lbeg = 1
	let lend = lbeg + MAXlines - 1
	end if
		     else 
		let lbeg = 1
		let lend = 0
		let Bpart = false
end if
let Bsrch = false
let Bgrep = false
let Bgrall = false
let Bpaste = false

WHILE TRUE

{
IF Bgrep then 
call fgrep() returning absnum
if absnum = 0 then
   error "The search pattern was not found"
   let Bgrep  = 0 
   let Bgrall = true
   let nlines = nlines_old
   let absnum = absold
end if
end if
}
IF (not Bgrep or Bgrall) then
  if Bpart then
   if Bpaste then 
    let tmpf = psttmpf 
    let gtmpf = psttmpf 
   end if
   call file_cut(tmpf,tmpf1,lbeg,lend)
	   else
   let runstr = "cp ",tmpf clipped," ",tmpf1 clipped
   run runstr
  end if
 let runstr = "sed -e ""s/^/ /; s/@//g"" ",tmpf1 clipped," > ",rpttmpf clipped
 RUN runstr
END IF 

let Bgrall = false
#pyrwi~na obrabotka na fajla - sprawka: za wmykwane na interwal na wseki red
# (w protiwen slu~aj ima prazni redowe, koito ne mogat da se obrabotqt s load)
  load from rpttmpf delimiter "@" insert into rpt(line)
  let i = 0
  select max(rptser) into rptsnum from rpt
  if rptsnum is NULL then let rptsnum = 1 end if
  select max(rptno) + 1 into i from rpt
  if (i is NULL) or (i = 0) then
     let i = 1
  end if
  update rpt set rptno = i where rptno is NULL
  let irptno = i
#  update sys set rpt = 0
#izwikwane na popup-men¾ za raglevdane na redowete na sprawkata 
  call rpt_popup(i,nstr,tmpf1,0)
  if not Bpart or Bnew then exit while end if
END WHILE #WHILE TRUE
  CALL DeleteFile(rpttmpf)
  let runstr = "rm ",rpttmpf1 clipped, " 2>/dev/null"
  RUN runstr
  if not Bnew then
  
   if cuttmpf_old is not null then
    let runstr = "rm ",cuttmpf_old clipped, " 2>/dev/null"
    RUN runstr
   end if
   
    let runstr = "rm ",cuttmpf clipped, " 2>/dev/null"
    RUN runstr
    let runstr = "rm ",ntmpf clipped, " 2>/dev/null"
    RUN runstr
	      else
    let cuttmpf_old = cuttmpf 
  end if
if tmpf <> tmpf1 then
  let runstr = "rm ",tmpf1 clipped, " 2>/dev/null"
  RUN runstr
end if #if tmpf <> tmpf1 then
  delete from rpt where rptno = i
  delete from rpt where rptno = 100
  if Bpaste then CALL DeleteFile(psttmpf) end if

END FUNCTION #function rptview()


#########################################################
FUNCTION rpt_popup(nrpt, nmstr,tmpf,Brun)
#########################################################

################################################################################
# popup - men¾ za sprawkata pod nomer nrpt w tablicata rpt  		       #
# parametri:								       #
# nrpt - nomer na sprawkata w tablica rpt (za izbqgwane na koliziq, w slu~aj na#
#        postoqnna tablica rpt i nqkolko ednowremenni reporta)		       #
# tmpf - ime na originalniq fajl na sprawkata - pri izpe~atwane se izpolzwa toj#
# 	 a ne negowa modifikaciq	 				       #
# Brun - flag, dali popup - men¾to se izpolzwa s rptrun ili rptview	       #
################################################################################

define nrpt SMALLINT, nmstr char(76), tmpf  char(50), Brun SMALLINT
define pa_spop ARRAY[20] OF RECORD #masiw, w kojto se syhranqwat stojnosti ot BD
 line      char(900),
 rptser    smallint 	
END RECORD,
pa_str ARRAY[20] OF RECORD #niz, kojto se izobrazqwa s DISPLAY ARRAY
 line      char(76) 	
END RECORD,
str,str1      char(480),  #nizowe, w kojto se podgotwqt prepare -zaqwki 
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
F10pr,Bfirst, F5pr    SMALLINT,
k, l, Bprt, 		   #flag dali e bil otpe~atan fajla
Bfl, Bekr, 		   #flagowe - sprawkata na fajl, ili na ekrana 
Bend, 	                   #flag za predwivwane w kraq po [iro~ina na sprawkata
otmlft, otmrgt, olft, orgt, #za markirane na granica wyrhu sprawkata otlqwo i
			    # otdqsno
maxl,			   #maksimalna [iro~ina na sprawkata
rpt_wdt			   #za fiksirane na [iro~ina na fajla pri nacepwane 
			   #na fajla
 SMALLINT,
printn, fnm      char(40), errstr, errstr1, runstr char(480),
Fdel, Fdel1		smallint,
Bcutup, Bcutdown	smallint, #flagowe za kliopwane otgore i otdolu
Fdisp			smallint,
abs_pos			integer,
cut_l, cut_r,
cut_d, cut_u            integer

options
accept key RETURN,message line last

LET curidx = 0
LET ciold = 0
LET F10pr = false
LET Bend = false
LET array_size = 19  	-- match size of pa_spoporder array
LET array_sz = array_size
LET fetch_spops = FALSE
LEt F5pr = true
LET otmlft = 0
LET otmrgt = 0
LET Bprt = false
LET Fdel = false
LET Fdel1 = true
let Bcutup = false
let Bcutdown = false

OPEN WINDOW w_pop at 2,2
with form "i_frpt"
attribute(border,blue,reverse,form line 2)
let l = length(nmstr)
let k = (76 - l) / 2
for i = l to 1 step -1
 let nmstr[i+k] = nmstr[i]
end for
for i = 1 to k
 let nmstr[i] = " "
end for
display nmstr to sime 
if not Brun then
display 
"              <F1>- help      <CTRL-O>-print       <ESC>- exit               "
at 22,1 attribute(reverse)
           else
display 
"    <F1> - pomo]      <CTRL-O>-pe~at     <ESC>-izhod     <F9>-obnowqwane     "
at 22,1 attribute(reverse)
 select line into errstr from rpt where rptser = rptsnum 
 error  errstr attribute(reverse)
 let errstr1 = errstr
end if
let Bfirst = true
WHILE F5pr #za cikyl pri natiskane na klawi[a F5 - wlizane wyw vi - redaktora  
let BB = true
WHILE BB
let BB = false
LET fetch_spops = FALSE
LET array_sz = array_size
#podgotowka na prepare - niz za popup-men¾to
if Brun then
let str = "select line, rptser from rpt where rptno = ",nrpt,
          " and rptser <> ",rptsnum," order by rptser" 
let str1 = "select count(*) from rpt where rptno = ",nrpt,
        " and rptser <> ",rptsnum 
else #if Brun then
let str = "select line, rptser from rpt where rptno = ",nrpt,
          " order by rptser" 
let str1 = "select count(*) from rpt where rptno = ",nrpt
end if
prepare selAnw from str 
prepare selAnw1 from str1 
#WHENEVER ERROR CONTINUE 
declare c_spop SCROLL CURSOR WITH HOLD for selAnw
declare c_spop1 SCROLL CURSOR WITH HOLD for selAnw1
OPEN c_spop
OPEN c_spop1
#WHENEVER ERROR STOP 
if Bpart then let total_spops = nlines
	 else
fetch c_spop1 into total_spops #zarevdane w total_spops na borq na redowete 
end if
IF (status = 0) THEN
LET fetch_spops = TRUE
LET idx = 0
ELSE
--* If unable to open cursor, return NULL values
#error 
#"open cursor - newyzmovno!                                                  "
error 
"open cursor failure!                                                  "
LET idx = 1
END IF


if Brun or (Bpart and Bfirst and absnum > 0) or Bsrch or call_cnt > 1 then
  let idx = 1
  FETCH absolute absnum c_spop INTO pa_spop[idx].*
  let curidx = absnum
  let Bsrch = false
end if
WHILE fetch_spops		-- still have rows to see
let AA = true
WHILE AA
let AA = false
if not Fdel and (ciold <> 0) then 
	#wyzstanowqwane na predi[ni stojnosti sled natiskane na F5
 let idx = 1
 let array_sz = asold
 let curidx = ciold
 FETCH absolute curidx c_spop INTO pa_spop[idx].*
 if Fdel1 then let ciold = 0 end if
 let Fdel = true 
 let Fdel1 = true 
 
end if
WHILE (idx < array_sz)    -- still have room in program array
LET idx = idx + 1
--* Fetch next VirSZ row into program array
let curidx = curidx + 1
FETCH c_spop INTO pa_spop[idx].*
 if (status = NOTFOUND) then
     let curidx = curidx - 1
     let idx = idx - 1
     EXIT WHILE
  end if
END WHILE #WHILE (idx < array_sz)  
LET asold = array_sz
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
let page = ((lbeg+curidx+array_size-idx) / array_size) 
if scr_fl then
  call poppage(77,total_pages,page)
	  else
  call popline(77,total_spops,lbeg+curidx-idx)
end if

--* No more rows to see
IF (idx = 0) THEN
IF not Brun and Bfirst then
#let ga_dsplymsg[1] = "Za teku]ata sprawka nqma nikakwi danni!"
let ga_dsplymsg[1] = "There is no data for the current report!"
call message_window(11,15)
LET idx = 1
close window w_pop
close c_spop
RETURN 
else
#error "Nqma powe~e zapisi w tazi posoka!"
error "No more records in this direction!"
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

--* Display contents of pa_spop program array in sa_ screen
------------------------
LET int_flag = FALSE
LET Fpr = false
if Bend then 
 let otmestw = 2
 for i = 1 to idx
   let l = length(pa_spop[i].line)
   if l > otmestw then let otmestw = l end if
 end for
 let otmestw = otmestw - 60
 if otmestw <= 0 then let otmestw = 0 end if
end if 
LET Bend = false
if otmestw + 76 > 900 then
    let otmestw = 900 - 76
end if
if otmestw = 1 then let otmestw = 2 end if
for i=1 to idx
let pa_str[i].line = pa_spop[i].line[otmestw,otmestw+76]
end for  
#izobrazqwane na otmestwaneto

let ot = otmestw - 1
display ot USING "##&" at 1,1
let l  = otmestw + 75
let ot = l-1*(not Bgrep)
display ot USING "##&" at 1, 76
CALL SET_COUNT(idx)
DISPLAY ARRAY pa_str TO sa_rpt.* attribute(white)
#pokazwat se array_sz  elementi - pri wsqko natiskane na klawi[ za
# dwivenie - strelki, PgUp, PgDn ... se prawi Fetch na pyrwiq element
# ot sledwa]ite array_sz (spored dwivenieto) elementi, izliza se ot 
# DISPLAY ARRAY i w cikyl se zarevdat sledwa]ite elementi i otnowo se
# wliza w DISPLAY ARRAY

#ON KEY(F1, CONTROL-I)

#call fhelp()


ON KEY(down) #dwivenie nadolu po sprawkata
if Bpart and not Bcutdown and lend < nlines and lbeg+curidx = lend then
 let F10pr = true
 call get_frame("down",0,1,array_sz)
 exit display
end if#if Bpart then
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
#error "Nqma powe~e zapisi w tazi posoka!"
error "No more records in this direction!"
end if
exit display

ON KEY(up)  #dwivenie nagore po sprawkata
if Bpart and not Bcutup and lbeg > 1 and 1 = curidx - idx then
 let F10pr = true
 call get_frame("up",0,-1,array_sz)
 exit display
end if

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
#error "Nqma powe~e zapisi w tazi posoka!"
error "No more records in this direction!"
FETCH FIRST c_spop INTO pa_spop[idx].*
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
FETCH relative i c_spop INTO pa_spop[idx].*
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
FETCH relative i c_spop INTO pa_spop[idx].*
let curidx = curidx + i
exit display
end if #if otmestw + 76 +1 > 0 then

ON KEY(CONTROL-V) #dwivenie po [iro~ina na sprawkata - w na~aloto 
let otmestw = 1 
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO pa_spop[idx].*
let curidx = curidx + i
exit display


ON KEY(CONTROL-M) #dwivenie po [iro~ina na sprawkata - w kraq
let Fpr = true
let Bend = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO pa_spop[idx].*
let curidx = curidx + i
exit display


ON KEY(CONTROL-P) #dwivenie po [iro~ina na sprawkata - nalqwo 1 poziciq   
if otmestw - 1 > 0 then
let otmestw = otmestw - 1
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO pa_spop[idx].*
let curidx = curidx + i
exit display
end if #if otmestw - 1 > 0 then

ON KEY(CONTROL-N)  #dwivenie po [iro~ina na sprawkata - nadqsno 1 poziciq
if otmestw + 76 + 1 < 900 then
let otmestw = otmestw + 1
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO pa_spop[idx].*
let curidx = curidx + i
exit display
end if #if otmestw + 76 +1 > 0 then

ON KEY(F2,F10)
IF Bfile then let Bfile = false
	 else let Bfile = true
END IF
if Bfile then 
	#error "]e se kopirat i pe~atqt samo obrabotwanite ~asti na sprawkata!" 
	error "Only the frame part of the report will be processed and printed!"
	 else
	#error "]e se kopira i pe~ati cqlata sprawka!" 
	error "The whole report will be processed and printed!"
end if


ON KEY(CONTROL-B,F27,prevpage) #dwivenie edna stranica nazad
if Bpart and not Bcutup and lbeg > 1 and 1 >= curidx - idx - array_size then
 let F10pr = true
 call get_frame("up",curidx-idx+1,array_sz,array_sz)
 exit display
end if #if Bpart then

let Fpr = true
let i = -idx -array_size + 1
LET idx = 1
FETCH RELATIVE i c_spop INTO pa_spop[idx].*
let curidx = curidx + i
IF (status = NOTFOUND) THEN		--* no more orders to see
#error "Nqma predi[ni zapisi!" 
error "No more records in this direction!"
FETCH FIRST c_spop INTO pa_spop[idx].*
let curidx = 1
END IF
exit display

ON KEY(Control-F,F28,nextpage,F4) #edna stranica nadolu
if Bpart and not Bcutdown and 
	lend < nlines and lbeg+curidx+array_sz >= lend then
 let F10pr = true
 call get_frame("down",lend-lbeg-curidx,array_sz,array_sz)
 exit display
end if #if Bpart then


let Fpr = true
LET idx = 0
exit display

ON KEY (F6) #pridwivwane w na~aloto na sprawkata
if Bpart and not Bcutup and lbeg > 1 then
 let F10pr = true
 call get_frame("begin",0,0,array_sz)
 exit display
end if

LET Fpr = true
LET idx = 1
FETCH FIRST c_spop INTO pa_spop[idx].*
LET curidx = 1
exit display

ON KEY(F7) #pridwivwane w kraq na sprawkata
if Bpart and not Bcutdown and lend < nlines then
 let F10pr = true
 call get_frame("end",0,0,array_sz)
 exit display
end if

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


ON KEY(CONTROL-T) #triene na wsi~ki zapisi ot gornata granica na ekrana


let Fdisp = true

MENU "Cut"

 command "Up" "Cut to the up of the screen"

if Bfile then

delete from rpt where rptser < pa_spop[1].rptser
let Bcutup = true
let F5pr = true
LET Fdel = true
let Fpr = true
let fetch_spops = false
let ciold = curidx - idx + 1
let idx = 1
let curidx = 0

	 else


initialize cut_l, cut_r, cut_u, cut_d to NULL
let cut_u = lbeg + curidx - idx 
let cut_d = total_spops
let Bnew = true

end if

#error "Zapisite do gornata granica sa iztriti!" 
error "The records to the upper screen limit were deleted!"
exit menu


command "Down" "Cut to the bottom of the screen"

if Bfile then

delete from rpt where rptser > pa_spop[idx].rptser
let Bcutdown = true
let F5pr = true
LET Fdel = false
LET Fdel1 = false
let Fpr = true
let fetch_spops = false
let ciold = curidx - idx + 1
let idx = 1
let curidx = 0

	 else

initialize cut_l, cut_r, cut_u, cut_d to NULL
let cut_u = 1
let cut_d = lbeg + curidx - 1
let Bnew = true

end if

#error "Zapisite sled dolnata granica sa iztriti! Wyzstanowqwane - <Ctrl-Y>!"
error "The records after the down screen limit were deleted!"
exit menu


command "Left" "Cut to the left of the screeen"


IF Bfile then

let cuttmpf = cutrpt(tmpf,irptno,otmestw-1,900)
let runstr = "sed -e ""s/^/ /; s/@//g"" ",cuttmpf clipped," > ",rpttmpf1 clipped
RUN runstr
delete from rpt
load from rpttmpf1 delimiter "@" insert into rpt(line)
update rpt set rptno = irptno where rptno is NULL
let otmestw = 1 
let F5pr = true
let Fdel = false
let Fdel1 = false
let Fpr = true
let fetch_spops = false
let ciold = curidx - idx + 1
let idx = 1
let curidx = 0
#error "Zapisite predi lqwata granica sa iztriti! Wyzstanowqwane - <Ctrl-Y>!"

			else #if Bfile

initialize cut_l, cut_r, cut_u, cut_d to NULL
let cut_l = otmestw-1
let cut_r = 900
let otmestw = 1
let Bnew = true

end if

error "The records to the left screen limit were deleted!"
exit menu

command "Right" "Cut to the right of the screen"

if Bfile then

let cuttmpf = cutrpt(tmpf,irptno,1,otmestw+75)

let runstr = "sed -e ""s/^/ /; s/@//g"" ",cuttmpf clipped," > ",rpttmpf1 clipped
RUN runstr
delete from rpt
load from rpttmpf1 delimiter "@" insert into rpt(line)
update rpt set rptno = irptno where rptno is NULL
let F5pr = true
LET Fdel = false
LET Fdel1 = false
let Fpr = true
let fetch_spops = false
let ciold = curidx - idx + 1
let idx = 1
let curidx = 0

	  else

initialize cut_l, cut_r, cut_u, cut_d to NULL
let cut_l = 1
let cut_r = otmestw+79
let Bnew = true

end if #if Bfile then

error "The records after the right screen limit were deleted!"
exit menu


command "Initialize" "Recover initial file"

if Bfile then

 delete from rpt
 load from rpttmpf delimiter "@" insert into rpt(line)
 update rpt set rptno = irptno where rptno is NULL
 let Bcutup = false
 let Bcutdown = false
 let F5pr = true
 let Fdel = false
 let Fpr = true
 let fetch_spops = false
 #error "Zapisite sa wyzstanoweni!" 
 error "The report was recovered!"
exit menu

	else

initialize cut_l, cut_r, cut_u, cut_d to NULL
let Bnew = true
let g_allf = true
exit menu

end if

command "Exit" "Exit Cut menu"

 let Fdisp = false
  exit menu


end menu

message "                                                                               "
display "                                                                               " at 1,1
display "                                                                               " at 2,1
display "                                                                               " at 3,1

if Fdisp then exit DISPLAY end if
if Bnew then exit DISPLAY end if

ON KEY(CONTROL-G)

call ssearch(lbeg+curidx-idx,array_size) returning abs_pos


if abs_pos > 0 then

if Bgrep or Bgrall then
 let Bnew = true
 let Bpart = true
 let F10pr = true
 exit display
end if

let absnum = abs_pos
let absnum1 = abs_pos
let curidx = abs_pos

if Bpart and not Bcutdown and lend <= nlines and 
   (lbeg+curidx+idx > lend or lbeg > curidx) then

 let F10pr = true
 call get_frame("pos",0,1,array_sz)
 exit display
end if#if Bpart then

	let F5pr = true
	let Fpr = true
	let Bsrch = true
	let fetch_spops = false
	exit display
		       else #if abs_pos > 0 then
 if abs_pos = 0 then
	 error "The search pattern was not found"
 end if
end if

ON KEY(CONTROL-Y)
call get_sno(lbeg+curidx-idx,absnum1) returning abs_pos

if abs_pos > 0 then

let absnum = abs_pos
let absnum1 = abs_pos
let curidx = abs_pos

if Bpart and not Bcutdown and lend <= nlines and 
   (lbeg+curidx+idx > lend or lbeg > curidx) then

 let F10pr = true
 call get_frame("pos",0,1,array_sz)
 exit display
end if#if Bpart then

	let F5pr = true
	let Fpr = true
	let Bsrch = true
	let fetch_spops = false
	exit display
		       else
	 error "The search pattern was not found"
end if

ON KEY(F5, CONTROL-Z) #prehwyrlqne na razglevdaneto w vi redaktora
		      #fajlyt se razglevda na ~asti s [iro~ina 79,
		      #(prehodyt mevdu ~astite e s komandata next - :n)
		      #koito mogat da se izmenqt i sled towa da se zapazi
		      #izmenenata sprawka

 call getvi(nrpt, rptsnum, otmestw, 79, curidx - idx +1) returning fnm
#fnm - na~alno ime na fajlowete koito sa syzdadeni za razglevdane s vi

# if prompt_window("Velaete li da zapazite promenite",10,15) then
 if prompt_window("Do You want to save the changes",10,15) then
	if Bpart then
	   if not Bpaste then let psttmpf = GetTempFile() end if
	   let Bpaste = true
           call trfl(fnm,nrpt,rptsnum)
	   let F10pr = true
		 else
	   let F5pr = true
	   let Fpr = true
	   let fetch_spops = false
	   let ciold = curidx - idx + 1
	   let curidx = 0
           call trfl(fnm,nrpt,rptsnum)
	end if

	let fnm = fnm clipped,"*"
	call DeleteFile(fnm)
	exit display
 end if
	let fnm = fnm clipped,"*"
	call DeleteFile(fnm)
	    


 ON KEY(CONTROL-O) #pe~at na sprawkata (samo na markiranata oblast)
 let Bprt = true
 let printn = IzberiPrinter()
if Bfile then
 unload to cuttmpf delimiter "@" select line from rpt where rptser <> 1 
 let runstr = "sed -e ""s/@//g"" ",cuttmpf clipped
 let l = length(runstr)
 let runstr[l+2,200] = ">",rpttmpf1 clipped
  RUN runstr
  CALL PecatNaFile(rpttmpf1, printn)
else #if Bfile then
  CALL PecatNaFile(gtmpf, printn)
end if
{
 if otmrgt > 0 then
  let cuttmpf = cutrpt(nrpt,otmlft,otmrgt)
  CALL PecatNaFile(cuttmpf, printn)
               else
  CALL PecatNaFile(tmpf, printn)
 end if
}

ON KEY(CONTROL-W) #kopirane na sprawkata wyw fajl (samo na markiranata oblast)
if Bfile then
 unload to cuttmpf delimiter "@" select line from rpt
 let runstr = "sed -e ""s/^/ /; s/@//g"" ",cuttmpf clipped
 let l = length(runstr)
 let runstr[l+2,200] = ">",rpttmpf1 clipped
 let gstr = runstr
 call gfile()
 RUN runstr
 call flcopy(rpttmpf1)
	 else #if Bfile
 if call_cnt = 1 then
 call flcopy(gtmpf)
		 else
 call flcopy(cuttmpf_old)
 end if
end if
{
 if otmrgt > 0 then
  let cuttmpf = cutrpt(nrpt,otmlft,otmrgt)
  call flcopy(cuttmpf)
               else
  call flcopy(tmpf)
end if
}

ON KEY(F8) #razcepwane na sprawkata s [iro~ina rpt_wdt, i izprsa]aneto i
	   #na pe~at (Brpt = 1) na fajl (Bfl = 1) i/ili na ekrana (Bekr = 1)

 call opt_ret() returning rpt_wdt, Bprt, Bfl, Bekr
 if rpt_wdt is not NULL then
 select max(length(line)) into maxl from rpt where rptno = nrpt 
 let olft = 1
 let orgt = rpt_wdt
 while olft <= maxl
  let cuttmpf = cutrpt(tmpf,nrpt,olft,orgt)
  if Bprt then
  let printn = IzberiPrinter()
  call PecatNaFile(cuttmpf, printn)
  end if
  if Bfl then
  call flcopy(cuttmpf)
  end if
  if Bekr then 
    call rptout(cuttmpf,olft,orgt)
  end if 
  let olft = olft + rpt_wdt  
  let orgt = orgt + rpt_wdt  
 end while
end if #if rpt_wdt is not NULL then            
  
ON KEY(CONTROL-U) #izlizane w UNIX - prompt
 #error 
#"                                       Napi[ete exit za wry]ane kym programata!"
 run "ksh"

{
ON KEY(F9) #za refresh na sprawkata pri Run-wersiqta - zarevda se 
	   #otnowo fajla na sprawkata, takyw kakywto e w posledniq moment
if Brun then
 let F10pr = true
 let Brefr = true
 exit display
end if

ON KEY(CONTROL-P, F11) #komunikaciq mevdu procesa na sprawkata i 
		       #procesa na report - browsera - primerno
		       #w rpt line move da se zarevda syob]enie
		       #kolko procenta ot sprawkata sa gotowi
if Brun then
  select line into errstr from rpt where rptser = rptsnum
  error errstr attribute(reverse)
end if

}

ON KEY(ESC,CONTROL-E) #izhod ot razglevdane
if Bprt then
let F10pr = true
let F5pr = true
let Bpart = false
exit display
        else
#let ga_dsplymsg[1] = "Sprawkata wse o]e ne e otpe~atana!"
#if prompt_window("Velaete li da izlezete bez da ste q otpe~atali",10,15)
     #then
let F10pr = true
let Bpart = false
exit display
#end if
end if

END DISPLAY


if Bnew then #if there is a new file for viewing
close window w_pop
IF Bgrep then 
call fgrep() returning absnum
if cuttmpf_old is not null then
   let rstr = "rm ", cuttmpf_old clipped
   run rstr
end if
let cuttmpf_old = cuttmpf
if absnum = 0 then
   error "The search pattern was not found - returning to the initial file"
   let Bgrep  = 0 
   let Bgrall = true
   let nlines = nlines_old
   let absnum = absold
   let g_allf = true
	      else
  if lend <> 0 then
  let glbeg = lbeg
  let glend = lend
	       else
  initialize glbeg, glend to null
  end if
end if
	 else #IF Bgrep then 
  if cut_l is not NULL then
  let cuttmpf = cutrpt(rvtmpf,irptno,cut_l,cut_r)
  if cuttmpf_old is not null then
   let rstr = "rm ", cuttmpf_old clipped
   run rstr
  end if
  let cuttmpf_old = cuttmpf
  #let rstr = "rm ",cuttmpf_old
  #run rstr
  let absnum =  curidx - idx + 1
		       else
  if cut_u is not NULL then
  call file_cut(rvtmpf, cuttmpf,cut_u,cut_d)
  if cut_u = 1 then let absnum = curidx - idx + 1
	       else let absnum = 1
  end if
  end if
  end if
 end if #IF Bgrep then 
  if lend <> 0 then
  let glbeg = lbeg
  let glend = lend
	       else
  initialize glbeg, glend to null
end if
  let ttmp_old = ttmp
  let ttmp = cuttmpf
  if Bnew then RETURN end if
end if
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
#LET absnum = curidx
LET int_flag = FALSE
LET F5pr = false
INITIALIZE pa_spop[i].* to NULL
close window w_pop
RETURN 
END IF
{#da se razkomentira ako syob]eniqta ot procesa-sprawka
 #trqbwa da se polu~awat postoqnno (pri wsqko izlizane ot DISPLAY ARRAY
if Brun then
  select line into errstr from rpt where rptser = rptsnum
  if errstr <> errstr1 then
      error errstr attribute(reverse)
      let errstr1 = errstr
  end if
end if
}
let Bfirst = false
END IF #IF (idx = 0) THEN
END WHILE --WHILE AA
if BB then exit WHILE end if
END WHILE --WHILE fetch_spops
END WHILE --WHILE BB
END WHILE --WHILE F5pr
	
  close window w_pop

  let curidx = curidx - idx + 1
  #let absnum = curidx
  #let obprnum = curidx
  #let obklnum = curidx

END FUNCTION  -- spop_popup --




function flcopy(tmpf)
################################################################################
#kopirane na fajla na sprawkata - tmpf w fajl zadaden ot potrebitelq -	       #
# syob]enie za gre[ka pri neuspeh - primerno ne sy]estwuwa direktoriqta        #
# za kopirane								       #
################################################################################

 define tmpf char(180)
 define fname char(180), F10pr, ecode SMALLINT,
        runstr char(400)

 open window f_win at 8,20
  with form "i_frptf"
  attribute(border, reverse)

 let F10pr = false

input fname from sa_fn.*
  ON KEY(ESC,CONTROl-E)
    let F10pr = true 
    exit input
 END INPUT  
 if not F10pr then
  if pos(fname,"/") = 0 then
     let fname = g_pwd clipped,"/",fname clipped
  end if
  let runstr = " ",fname clipped 
  let runstr =  "cp ",tmpf clipped, runstr clipped 
  RUN runstr returning ecode
  if ecode = 0 then
    error "The file ",fname clipped," was succesfully copied!"
    sleep 1
               else
    error "Failure by copying the file!"
    sleep 3
  end if
  end if #if not F10pr
  close window f_win

  end function #flcopy


FUNCTION rptrun(rname,nstr)
################################################################################
#startira sprawkata s 4GL ime rname i naimenowanie nstr 		       #
#kato i predawa nomer na zapis ot tablicata rpt za komunikaciq;		       #
################################################################################

define
 rname, tmpf, rpttmpf char(50), nstr char(70), runstr char(100),
 Brpt, i, ecode SMALLINT

let rptnum = 0
let rptsnum = 0
select max(rptno) + 1 into rptnum from rpt
if (rptnum is NULL) or (rptnum = 0) then
     let rptnum = 1
  end if
insert into rpt(rptno) values(rptnum)
let rptsnum = sqlca.sqlerrd[2]
if sqlca.sqlerrd[2] > 1000000 then
  call init_table()
  let rptnum = 1
  insert into rpt(rptno) values(rptnum)
  let rptsnum = sqlca.sqlerrd[2]
end if
let tmpf = GetTempFile()
{
let runstr = "fglcp ",rname clipped
run runstr  returning ecode 
if ecode <> 0 then
  error "Gre[ka pri kompilaciq na sprawkata! Obyrnete se kym programista!"
  return
end if
}
let runstr = "test -r ", rname clipped,".4gi"
run runstr clipped returning ecode
if ecode <> 0 then
let ga_dsplymsg[1] = "Ukazanata sprawka lipswa!"
let ga_dsplymsg[2] = "Obyrnete se kym programista!"
call message_window(10,15)
return
end if
let runstr = "fglgo ",rname clipped," ",tmpf clipped ," ",rptsnum
run runstr clipped without waiting 
display " Sprawkata wse o]e se podgotwq! Molq po~akajte! " at 11,15 attribute(reverse)
sleep 12
let runstr = "test -r ",tmpf
run runstr clipped returning ecode
while ecode <> 0
 sleep 10
let runstr = "test -r ",tmpf
run runstr clipped returning ecode
if ecode <> 0 then
display " Sprawkata wse o]e se podgotwq! Molq po~akajte! " at 11,15 attribute(reverse)
              else
sleep 8
end if
end while
display "" at 11,1 
 
#sleep 10

let Brefr = true
let absnum = 1
WHILE Brefr
let i = 0
select rpt into Brpt from sys 
if Brpt is NULL then let Brpt = 0 end if
while (Brpt = 1) and (i<10)
 sleep 3
 select rpt into Brpt from sys 
 if Brpt is NULL then let Brpt = 0 end if
 let i = i+1
end while
if Brpt = 1 then
     let Brpt = 0
end if
update sys set rpt = 1  
let rpttmpf = GetTempFile()
let rpttmpf = rpttmpf clipped,"rpt" 
let runstr = "sed -e ""s/^/ /; s/@//g"" ",tmpf clipped," > ",rpttmpf clipped
RUN runstr
  load from rpttmpf delimiter "@" insert into rpt(line)
{
  let i = 0
  select max(rptno) + 1 into i from rpt
  if (i is NULL) or (i = 0) then
     let i = 1
  end if
}
  update rpt set rptno = rptnum where rptno is NULL
  CALL DeleteFile(rpttmpf)
  update sys set rpt = 0
  let Brefr = false
  call rpt_popup(rptnum,nstr,tmpf,true)
  delete from rpt where rptno = rptnum and rptser <> rptsnum
 END WHILE #WHILE Brefr
 delete from rpt where rptser = rptsnum
 call DeleteFile(tmpf)

END FUNCTION #function rptrun()


function init_table()
################################################################################
# za inizicializirane na tablicata rpt					       #
################################################################################

DROP TABLE rpt
CREATE TABLE rpt
(
rptno integer,
rptser serial,
line char(900)
)

end function


function cutrpt(tmpf,nn,ilft,irgt)
################################################################################
#za otrqzwane na sprawkata po [iro~ina markirna ot markerite ilft, irgt	       #
################################################################################

define tmpf char(50)

define
sf,ff char(50), nn integer, ilft,irgt,l,l1 SMALLINT
define runstr, selstr char(900)


let sf = GetTempFile()
if Bfile then

let ff = GetTempFile()
if ilft = 0 then let ilft = 1 end if
let selstr="select rptser, line[",
   ilft USING "<<<",",",irgt USING "<<<","] ",
  " from rpt where",
" rptno =", nn USING "<<<<<<<", " order by rptser"

#niz za izpylnenie - iztriwat se rptser, kojto e bil swalen s unload
let runstr = "sed -e ""s/^.@//;s/^..@//;s/^...@//;s/^....@//;s/^.....@//;s/^......@//;s/^.......@//;s/^..........@//;s/@//g"" ",  ff clipped," > ", sf clipped

unload to ff delimiter "@" selstr

run runstr

call DeleteFile(ff)

	 else

let runstr = "cut -c",ilft using "<<<<<","-",irgt using "<<<<<"," ",tmpf clipped,
	     " > ", sf

run runstr

end if #if Bfile then


return sf 
   

end function #function cutrpt(tmpf,nn,ilft,irgt)

function opt_ret()
################################################################################
#za wywevdane na opciite pri razcepwane na fajl:		               #
# [iro~ina na razcepwane, kyde da se izprati fajla - na printer, ekran i/ili   #
# w drug fajl								       #
################################################################################

define
  wdt, Bp, Bf, Be, F10pr smallint 

 open window opt_win at 8,26
  with form "i_frptop"
  attribute(border)
 let wdt = 78
 let Bp = 0
 let Bf = 0
 let Be = 0
 let F10pr = false
 input wdt, Bp, Bf, Be without defaults from sa_opt.*
  after field width
    if wdt is NULL then
      error "[iro~inata trqbwa da se wywede!"
      next field width
    end if
  after field prt
    if Bp is NULL then
      error "Opciqta trqbwa da se wywede!"
      next field prt
    end if
  after field fl
    if Bf is NULL then
      error "Opciqta trqbwa da se wywede!"
      next field fl
    end if
  after field ekr
    if Be is NULL then
      error "Opciqta trqbwa da se wywede!"
      next field ekr
    end if
  ON KEY(ESC,CONTROL-E)
    let F10pr = true
    let wdt = NULL
    exit input
 end input

  close window opt_win
  return wdt, Bp, Bf, Be

  end function #function opt_ret
  

function rptout(ff,lft,rgt)
################################################################################
# za izwevdane na fajla ff na ekrana					       #
################################################################################

 define ff char(50), lft, rgt smallint

    START REPORT ekr_rpt 
    OUTPUT TO REPORT ekr_rpt(ff,lft,rgt)
    FINISH REPORT ekr_rpt

end function


REPORT ekr_rpt(ff,lft,rgt)
define ff  char(40), lft, rgt smallint


OUTPUT
       PAGE LENGTH 24
       LEFT MARGIN 1 
       RIGHT MARGIN 80 
       TOP MARGIN 0
       BOTTOM MARGIN 0

FORMAT


    PAGE HEADER
     print column 1,"str. ", PAGENO USING "<<<", "               obhwat: ",lft USING "<<<",
            " - ",rgt USING "<<<"
     skip 1 line

 

   ON EVERY ROW
    print file ff

PAGE TRAILER
 skip 1 lines
 pause "RETURN - za sledwa]i redowe"

end report


function getvi(rnum,rsnum,otm,leng,sline)
################################################################################
# za razglevdane na sprawkata s nomer rnum bez reda za komunikaciq rsnum       #
# wyw vi - redaktora na par~eta s [iro~ina leng i pozicionirane na kursora     #
# wyrhu red s nomer sline (teku]iq zapis, kojto se razglevda w browsera);      #
# par~etata se kopirat na otdelni fajlowe i vi - redaktora se startira za      #
# wsi~kite par~eta taka ~e s komandite next(:n) i rewind (:rew)                #
# ot komandniq red move da se smenqt ~astite½ sy]o taka te mogat da bydat      #
# redaktirani i sled towa za pazaeni za sprawkata		   	       #
# wry]a grupowoto ime na fajlowete fnm - s fnm* se polu~awat wsi~ki fajlowe    #
################################################################################

define
  rnum, rsnum integer,
  otm, leng, sline smallint

define
  tmpf, tmpf1, ufl, ufl1 char(50), 
  runstr, ustr char(220),
  flnum, maxl, i smallint


let tmpf = GetTempFile()
let flnum = 0
select max(length(line)) into maxl from rpt where rptno = rnum  

if Bfile then

let tmpf1 = GetTempFile()
let ustr = " select rptser, line",
            " from rpt where rptno =  ",
            rnum USING "<<<<&"," and rptser <> ", rsnum USING "<<<<<<<<<<&",
            " order by rptser" 
let rstr = "sed -e ""s/^.@//;s/^..@//;s/^...@//;s/^....@//;s/^.....@//;s/^......@//;s/^.......@//;s/^..........@//;s/@//g"" "  
let rstr = rstr clipped," ", tmpf1 clipped," > ", tmpf clipped
unload to tmpf1 delimiter "@" ustr
run rstr

	  else #if Bfile then

let rstr = "cp ",gtmpf clipped," ",tmpf
run rstr

end if #if Bfile then

let i = 1 
while i<=maxl
 let ufl = tmpf clipped, flnum USING "&<<"
 let rstr = "cut -c",i USING "<<<<","-",i+leng USING "<<<<"," ",tmpf clipped,
            " > ",ufl clipped
 run rstr
                   
 let i = i+leng+1
 let flnum = flnum+1
 if flnum > 9 then
     #error "Ne mogat da se razglevdat powe~e ot 10 fajla!"
     error "There cannot be more than 10 files!" 
     exit while
 end if

end while

let rstr = "vi +",sline USING "<<<<<<"," ",tmpf clipped,"*"

 call DeleteFile(tmpf)
if Bfile then
 call DeleteFile(tmpf1)
end if
run rstr
return tmpf

end function #function getvi

REPORT rpt(str)
define str char(500)


FORMAT
 ON EVERY ROW
 print column 1, str clipped

END REPORT

function gfile()
define str char(80)
define i, l, p smallint

START REPORT rpt to "/home/itodorov/gstr.sql"
let i = 1
let l = length(gstr)
while i < l
if i+60 > l then
    let str = gstr[i,l]
            else
    let p = 60
    while (gstr[i+p] <> " ") and (gstr[i+p] <> "=") and (gstr[i+p] <> "+") and 
          (gstr[i+p] <> "-") and (gstr[i+p] <> "*") and (gstr[i+p] <> "/")
          and (i+p < l) and (p<80)
        let p = p+1
    end while
    let str = gstr[i,i+p]
end if
output to report rpt(str)
let i = i+p+1
end while
FINISH REPORT rpt
end function

function trfl(flnm,nrpt,rptsnum)
################################################################################
# zalepwa fajlowete 'flnm'* i gi ka~wa s load w tablicata rpt na mqstoto       #
# na predi[nite redowe na sprawkata s nomer nrpt			       #
################################################################################

define
  flnm char(30),
  nrpt, rptsnum integer 
define
  rstr char(120), tmpfl, rpttmpf char(30)

if Bfile then

let tmpfl = GetTempFile()
let rpttmpf = GetTempFile()
let rstr = "paste -d\\\\\\0"," ",flnm clipped,"* >"," ",tmpfl clipped
run rstr
let rstr = "sed -e ""s/^/ /; s/@//g"" ",tmpfl clipped," > ",rpttmpf clipped
run rstr
delete from rpt where rptno = nrpt and rptser <> rptsnum
load from rpttmpf delimiter "@" insert into rpt(line)
update rpt set rptno = nrpt where rptno is NULL
call DeleteFile(tmpfl)
call DeleteFile(rpttmpf)

	 else

let rstr = "paste -d\\\\\\0"," ",flnm clipped,"* >"," ",psttmpf clipped
run rstr

end if

let rstr = flnm clipped,"*"
call DeleteFile(rstr)

end function #function trfl
      

function CCmdR ( cmd )
  define  cmd   char(500),
          tmpfl char(60),
          num   integer

  create temp table cmd_rez ( lnr serial, line char(256) ) #with no log

  let tmpfl = GetTempFile ()
  let cmd = cmd clipped, " >", tmpfl
  run cmd

  load from tmpfl delimiter "|" insert into cmd_rez ( line )
  select min(line) into num from cmd_rez

  drop table cmd_rez

  call DeleteFile ( tmpfl )

  return num
end function

function CatchCmdOutput ( cmd )
  define  cmd   char(500),
          tmpfl char(60),
          num   integer

  create temp table cmd_output ( lnr serial, line char(256) ) #with no log

  let tmpfl = GetTempFile ()
  let cmd = cmd clipped, " >", tmpfl
  run cmd

  load from tmpfl delimiter "|" insert into cmd_output ( line )
  let num = sqlca.sqlerrd[3]

  call DeleteFile ( tmpfl )

  return num
end function


#*********************************************************************
# Izbor na printer: bez koordinati i s twxrdo zaglawie:
#*********************************************************************

function IzberiPrinter ()

  return SelectPrinter ( 5, 10, "Please select printer:" )

end function

#*********************************************************************
# Razpecatka na fajl: bez wxrnat resultat, no izwevda sxobstenia !
#*********************************************************************

function PecatNaFile ( file, prtr )

  define prres, file, prtr  char(60)

  let prres = PrintFile ( file, prtr )
  call CyrPrtResultat ( prres )

end function

function PecatNaFileOpt ( file, prtr, opt )

  define prres, file, prtr  char(60),
         opt                char(60)

  let prres = PrintFileOpt ( file, prtr, opt )
  call CyrPrtResultat ( prres )

end function

#*********************************************************************
# Izwevda prawilni bxlgarski sxobstenia za pecat na fajl:
#*********************************************************************

function CyrPrtResultat ( prres )

  define prres char(60)

  case
    when prres <> " "
      error "Your printout is started ! ", prres clipped
    when prres = " "
      error "Error by printing! "
    when prres is null
      error "The printout has been cancelled ! "
  end case

end function



#*********************************************************************

function ItemName ( i )
  define i integer,
         s char(60)

  if i <= 99 and i >= 1 then
    let s = menu_arr[i]
    let s = s [ 5,60 ]
  else
    let s = null
  end if
  return s
end function

#*********************************************************************

function MenuItem ( i, text )

  define
    i      smallint,
    text   char(56)

  if i > 99 or i < 1 then return end if

  let menu_arr[i] = i using "#&", ". ", text

end function

#*********************************************************************

function MenuSelect ( y,x, title, cnt )

  define
    y      smallint,
    x      smallint,
    title  char(56),
    cnt    smallint,
    i      smallint,
    key    integer

  if cnt = 0 then return 0 end if

  open window wmenu at y,x with form "n_menu"
    attribute ( cyan, border, form line 3 )

  display title at 1,2 attribute ( cyan )

  let  first_vis = 0
  call DisplayMenu ( 1,1, cnt )

  let i = 1
  input i without defaults from izbor
    on key ( escape, interrupt )
      let i = 0
      exit input
    on key ( up )
      if curr = 1 then let i = cnt else let i = curr - 1 end if
      call DisplayMenu ( 0, i, cnt )
      display i to izbor
    on key ( down )
      if curr = cnt then let i = 1 else let i = curr + 1 end if
      call DisplayMenu ( 0, i, cnt )
      display i to izbor
    on key ( control-B, F27, prevpage )
      if curr > 10 then let i = curr - 10 else let i = 1 end if
      call DisplayMenu ( 0, i, cnt )
      display i to izbor
    on key ( control-F, F28, nextpage )
      if curr < cnt - 9 then let i = curr + 10 else let i = cnt end if
      call DisplayMenu ( 0, i, cnt )
      display i to izbor

    after field izbor
      let key = fgl_lastkey()
      if key <> fgl_keyval ("ACCEPT") and key <> fgl_keyval ("RETURN") then
        next field izbor
      end if

      if i > cnt then
        error "Invalid choice, pleace select again!"#
		#"NEWALIDEN IZBOR, IZBERETE PAK !"
        next field izbor
      end if
  end input

  if i is null then let i = 0 end if
  close window wmenu
  return i
end function

#*********************************************************************

function DisplayMenu ( first, c, cnt )

  define
    line, first, c, cnt, i  smallint

  if first = 0 then
    let line = c - first_vis
    if line < 0 or line > 9 then
      let first = c - 5
      if  first > cnt - 9 then let first = cnt - 9 end if
      if  first < 1       then let first = 1       end if
    else
      let first = first_vis
    end if
  end if

  if first <> first_vis then     # Array must scroll
    let first_vis = first
    let curr = c

    let line = first
    for i=1 to 10
      if line = curr then
        display menu_arr[line] to menu_scr_arr[i].text
          attribute (reverse, yellow)
      else
        display menu_arr[line] to menu_scr_arr[i].text
          attribute (green)
      end if
      let line = line + 1
      if line > cnt then return end if
    end for
  else
    let line = curr - first + 1
    display menu_arr[curr] to menu_scr_arr[line].text
      attribute (green)
    let curr = c
    let line = curr - first + 1
    display menu_arr[curr] to menu_scr_arr[line].text
      attribute(reverse, yellow)
  end if

end function

#---------------------------------------------------------------------
# GetTempFile ()
#
# NOTE: This is a 4GL implementation, needed only with RDS, because
#       a C function will require a new runner. If you use a compiler,
#       simply link the C object code of GetTempFile's C version into
#       your program !
#
#   Expects:
#     No arguments, but requires the 'tmpfl' UNIX command to be found
#     in the path !
#   Returns:
#     char(60) - name of temporary file
#---------------------------------------------------------------------

function GetTempFile ()

  define
    tmpfl1, tmpfl2 char(60),
    cmd            char(100),
    ss             datetime hour to fraction,
    ch 	            char(20)

{
  let tmpfl1 = fgl_getenv ( "HOME" ), "/.~tmpfl"
  let cmd = "tmpfl >", tmpfl1 clipped
  run cmd

  create temp table tmpfl_name ( lnr serial, line char(60) ) #with no log
  load from tmpfl1 delimiter "|" insert into tmpfl_name(line)
  select line into tmpfl2 from tmpfl_name where lnr = 1
  drop table tmpfl_name
  call DeleteFile ( tmpfl1 )
 }
  
  
  if g_flcnt = 0 then
  let gstr =  CURRENT hour to fraction 
  let gs1 = ":"
  call gdel_str()
  call gdel_str()
  let gs1 = "."
  call gdel_str()
  let g_fmask = gstr clipped
  end if
  let g_flcnt = g_flcnt + 1
  
  let tmpfl1 = tpath clipped,"/aaa",g_fmask clipped,g_flcnt using "<<<<<<<<<"

  return tmpfl1

end function

#---------------------------------------------------------------------
# SelectPrinter ( y, x, title )
#   Expects:
#     y, x    - absolute coordinates of upper left edge of menu to use
#     title   - title of printer selection menu to use, max. 60 chars
#   Returns:
#     char(60) - system name of the selected printer or
#                NULL if escaped from menu !
#---------------------------------------------------------------------

function SelectPrinter ( y, x, title )
  define
    y, x, i, j  smallint,
    title       char(60),
    prname      char(60)

  let prname = null
  #let i = CatchCmdOutput ( "lslp -l" )
  let i = CatchCmdOutput ( "lslp " )
  if  i then
    let i = 0
    declare prcur cursor with hold for select line from cmd_output 
    foreach prcur into prname
      let i = i + 1
      call MenuItem ( i, prname )
    end foreach

    call MenuItem ( i+1, "local" )

    let j = MenuSelect ( y,x, title, i+1 )
    if  j then
      if j > i then
        let prname = "local"
      else
        select line into prname from cmd_output where lnr = j
        let prname = StrApart ( prname )
      end if
    else
      let prname = null
    end if
  end if
  drop table cmd_output
  return prname
end function

#---------------------------------------------------------------------
# PrintFile ( file, prtr )
#   Expects:
#     file    - name of file to print, max. 60 chars
#     prtr    - name of printer to use for printing, max. 60 chars
#               If this is " ", the default system printer is used !
#               If this is null, printing is not done and NULL is
#               returned !
#   Returns:
#     char(60): " " - printing in UNIX failed, administrator for help !
#               "request..." - success in sending request number...
#               NULL - no printer was selected !
#---------------------------------------------------------------------

function PrintFile ( file, prtr )

  define
    file, prtr     char(160),
    cmd            char(400),
    i              smallint

  if prtr = "local" then                # Pecat wxrhu lokalen printer
    let cmd = "localp ", file clipped
    run cmd
    let prtr = "request is local."
    return prtr
  end if

  if prtr is not null then
    #let cmd = "lp -o cyr"
    let cmd = "lp -d ",prtr clipped," -ofp17 -olandscape -onobanner"
    {
    if prtr <> " " then
      let cmd = cmd clipped, " -d ", prtr
    end if
    }

    let cmd = cmd clipped, " ", file
    let i = CatchCmdOutput ( cmd )
    select line into prtr from cmd_output where lnr = 1
    if prtr not matches "request*" then
      let prtr = " "
    end if
    drop table cmd_output
  else
    let prtr = null
  end if

  return prtr
end function

#---------------------------------------------------------------------

function PrintFileOpt ( file, prtr, opt )

  define
    file, prtr     char(60),
    cmd            char(200),
    i              smallint,
    opt            char(60)

  if prtr = "local" then                # Pecat wxrhu lokalen printer
    let cmd = "localp ", file clipped
    run cmd
    let prtr = "request is local."
    return prtr
  end if

  if prtr is not null then
    #let cmd = "lp -o cyr"

    if opt is not null then
      let cmd = cmd clipped," -d ",prtr clipped, " -o ", opt clipped, '"'
    end if

{
    if prtr <> " " then
      let cmd = cmd clipped, " -d ", prtr
    end if
 }

    let cmd = cmd clipped, " ", file
    let i = CatchCmdOutput ( cmd )
    select line into prtr from cmd_output where lnr = 1
    if prtr not matches "request*" then
      let prtr = " "
    end if
    drop table cmd_output
  else
    let prtr = null
  end if

  return prtr
end function

#.....................................................................

function StrApart ( str )
  define
    str   char(60),
    i     integer

  let i = 1
  while str[i] <> " " and i < 60
    let i = i + 1
  end while

  let str = str [1,i]
  return str
end function

#---------------------------------------------------------------------
# DeleteFile ( file )
#   Expects:
#     file    - name of file to delete, max. 60 chars
#   Returns:
#     nothing
#---------------------------------------------------------------------

function DeleteFile ( file )

  define
    file     char(160),
    cmd      char(300)

  let cmd = "rm ", file clipped
  run cmd
end function

#---------------------------------------------------------------------
# StartPrint ( file )
#   Expects:
#     file     - name of file to use for printing. You can use
#                GetTempFile() to get a temporary file name
#   Returns:
#     nothing
#---------------------------------------------------------------------

function StartPrint ( tmpfl )
  define
    tmpfl   char(60)

  if tmpfl <> " " then
    start report StandardStrings to tmpfl
  end if
end function

#---------------------------------------------------------------------
# PrintLine ( str )
#   Expects:
#     str     - line to print, max. 256 chars !
#   Returns:
#     nothing
#---------------------------------------------------------------------

function PrintLine ( str )
  define  str  char(256)
  output to report StandardStrings ( str )
end function

#---------------------------------------------------------------------
# EndPrint ( tmpfile, prtr )
#   Expects:
#     tmpfile - name of temporary file, returned by StartPrint(), max. 60
#               chars
#     prtr    - name of printer to use for printing, max. 60 chars
#               If this is " ", the default system printer is used !
#               If this is null, printing is not done and NULL is
#               returned !
#   Returns:
#     char(60): " " - printing in UNIX failed, administrator for help !
#               "request..." - success in sending request number...
#               NULL - no printer was selected !
#---------------------------------------------------------------------

function EndPrint ( tmpfl, prtr )
  define
    tmpfl   char(100),
    cmd     char(256),
    i       integer,
    prtr    char(60)         # printer: " "(default) or name

  finish report StandardStrings

  let prtr = PrintFile  ( tmpfl, prtr )

  return prtr
end function

#*********************************************************************

report StandardStrings ( str )
  define
    str char(256)

  output
    left   margin 0
    right  margin 70
    top    margin 0
    bottom margin 0
    page   length 70

  format
    on every row
      print str clipped

end report



	function pos(str,substr)
	 
	define str char(300),
	       substr char(300),
	       B      smallint,
	       i      smallint,
	       j      smallint
	  
	 for i=1 to length(str)-length(substr)+1
	  let B=true
	  for j=i to i+length(substr)-1
	   if not str[j]=substr[j-i+1] then 
	       let B=false
	       exit for
	   end if
	  end for
	  if B then return i end if
	 end for
	 return 0

	 end function --pos


	function relpos(str,substr,ps)
	 
	define str char(300),
	       substr char(300),
               ps     smallint, 
	       B      smallint,
	       i      smallint,
	       j      smallint
	  
	 for i=ps to length(str)-length(substr)+1
	  let B=true
	  for j=i to i+length(substr)-1
	   if not str[j]=substr[j-i+1] then 
	       let B=false
	       exit for
	   end if
	  end for
	  if B then return i end if
	 end for
	 return 0

	 end function --relpos

	function del_str(str,substr)

	 define str char(300),
		substr char(300),
		ps    smallint,
		i      smallint,
		ls     smallint,
		l      smallint
	let ps=pos(str,substr)
	if ps = 0 then return str end if
	let l=length(substr)
	let ls = length(str)
	for i=ps to ls-l
	 let str[i]=str[i+l]
	end for
        for i = ls-l+1 to ls
	let str[i]=""
        end for
	return str

	end function

	function maxx(a,b)
	define
	a,b decimal(15,2)

	if a > b then return a
		else return b
	end if
	end function

	function minn(a,b)
	define
	a,b decimal(15,2)

	if a < b then return a
		else return b
	end if
	end function

		function gpos()
	################################################################################
	#zadawa poziciqta na gs1 w gstr	 					       #
	################################################################################
		define 
		       B      smallint,
		       i      smallint,
		       j      smallint
		  
		 for i=1 to length(gstr)-length(gs1)+1
		  let B=true
		  for j=i to i+length(gs1)-1
		   if not gstr[j]=gs1[j-i+1] then 
		       let B=false
		       exit for
		   end if
		  end for
		  if B then return i end if
		 end for
		 return 0

	 end function --pos

	function gdel_str()
################################################################################
#iztriwa podniza gs1 ot niza gstr					       #
################################################################################
	 define 
		ps    smallint,
		i      smallint,
		ls     smallint,
		l      smallint
	let ps=gpos()
	if ps = 0 then return  end if
	let l=length(gs1)
	let ls = length(gstr)
	for i=ps to ls-l
	 let gstr[i]=gstr[i+l]
	end for
        for i = ls-l+1 to ls
	let gstr[i]=""
        end for

	end function

	function del_num(str,pos,num)

	define str char(300),
	       pos smallint,
	       num smallint,
	       i   smallint,
	       l   smallint
	let l=length(str)
	for i=pos to l-num
	 let str[i]=str[i+num]
	end for
       for i =l-num+1 to l
        let str[i] =""
      end for
	return str

	end function

        function insert(str,s,pos)
         define str char(300),
                s char(300),
                pos smallint,
                i   smallint,
                j   smallint
        let j = length(s)
          if not pos > length(str) then
        for i = length(str) to pos step -1
          let str[i+j] = str[i]  
        end for
          end if
        for i = pos to pos+j-1
          let str[i] = s[i-pos+1]
        end for
        return str
        end function 
       

       function replace(str,s1,s2)
        define str char(300),
               s1  char(300),
               s2  char(300),
               i smallint,
               j smallint
         let i=pos(str,s1)
         if i=0 then return str end if
         let str = del_str(str,s1)
         let str = insert(str,s2,i)
         return str
        end function 

       function relrepl(str,s1,s2,ps)
        define str char(300),
               s1  char(300),
               s2  char(300),
               ps smallint,
               i smallint,
               j smallint
         let i=relpos(str,s1,ps)
         if i=0 then return str end if
         let str = del_str(str,s1)
         let str = insert(str,s2,i)
         return str
        end function 

function dauer(bz,ez)

 define bz  datetime minute to second,
        ez  datetime minute to second,
        i    char(10),
        j    integer ,
        k    integer,
        t1   integer,
        t0   integer
  let i = bz 
  for j =1 to length(i)
   if i[j] = ":" then
      for k=j to length(i)-1
        let i[k]=i[k+1]
      end for
      let k = length(i)
      let i[k] = ""
   end if 
  end for
  let t0=i
  let i = ez 
  for j =1 to length(i)
   if i[j] = ":" then
      for k=j to length(i)-1
        let i[k]=i[k+1]
      end for
      let k = length(i)
      let i[k] = ""
   end if 
  end for
  let t1=i
  if t1<t0 then let t1 = t1+10000 end if
  let j = t1/100
  let k = t0/100 
  if j > k then let t1 = t1 - (j-k)*40 end if
  let t1 = t1 - t0
  return t1

  end function -- dauer

#######################################
FUNCTION message_window(x,y)
#######################################
--* Purpose: Displays a window containing user-defined dxrzawa.
--*            The global array ga_dsplymsg contains this dxrzawa.
--* Argument(s): x - x coordinate (column) of window's position
--*              y - y coordinate (row) of window's position
--* Return Value(s): NONE
---------------------------------------
  DEFINE numrows	SMALLINT,
	 x,y		SMALLINT,

  	 rownum,i	SMALLINT,
	 answer		CHAR(1),
	 array_sz	SMALLINT  -- size of the ga_dsplymsg array


--* The array_sz variable contains the size of the global message
--*   array, ga_dsplymsg. If the size of this array needs to be
--*   changed in the future, the developer only needs to change
--*   the value of array_sz to update the message_window() function 
------------------------
  LET array_sz = 5
  LET numrows = 4		-- numrows value:
				--        1 (for the window header)
				--        1 (for the window border)
				--        1 (for the empty line before
				--            the first line of message)
				--        1 (for the empty line after
				--            the last line of message)
--* Count the number of non-null (non-blank) lines currently
--*   stored in ga_dsplymsg
------------------------
  FOR i = 1 TO array_sz
    IF ga_dsplymsg[i] IS NOT NULL THEN
      LET numrows = numrows + 1
    END IF
  END FOR

--* Open the message window at the coordinates passed in as function
--*   arguments.
------------------------
  OPEN WINDOW w_msg AT x, y
    WITH numrows ROWS, 52 COLUMNS
    ATTRIBUTE (BORDER, PROMPT LINE LAST)

  #DISPLAY " Programno syob]enie " AT 1, 15
  DISPLAY " Program message " AT 1, 15
   ATTRIBUTE (REVERSE, BLUE)

  LET rownum = 3		-- * start text display at third line

--* Display non-null lines of ga_dsplymsg in the message window.
  FOR i = 1 TO array_sz
    IF ga_dsplymsg[i] IS NOT NULL THEN
      DISPLAY ga_dsplymsg[i] CLIPPED AT rownum, 2
      LET rownum = rownum + 1
    END IF
  END FOR

  #PROMPT " Natisnete RETURN za prodylvawane na rabotata " FOR CHAR answer
  PROMPT " Press RETURN to continue" FOR CHAR answer
   on key(accept)
  CLOSE WINDOW w_msg
  CALL init_msgs()
  RETURN
  END PROMPT

  CLOSE WINDOW w_msg
  CALL init_msgs()

--* Clear out ga_dsplymsg array so it is ready for the next user call

END FUNCTION  -- message_window --

########################################
FUNCTION init_msgs()
########################################
--* Purpose: Clears out the global message array ga_dsplymsg.
--*    It is called in the message_window() and prompt_window() 
--*    functions after each of these functions display the contents 
--*    of the ga_dsplymsg array.
--* Argument(s): NONE
--* Return Value(s): NONE
---------------------------------------
  DEFINE	i	SMALLINT

  FOR i = 1 TO 5
    LET ga_dsplymsg[i] = NULL
  END FOR

END FUNCTION  -- init_msgs --


#######################################
FUNCTION prompt_window(question, x,y)
#######################################
--* Purpose: Displays a window containing user-defined text
--*            and a user-defined prompt which can be answered
--*            Yes or No.
--* Argument(s): question - text of prompt for user
--*              x - x coordinate (column) of window's position
--*              y - y coordinate (row) of window's position
--* Return Value(s): NONE
---------------------------------------
  DEFINE question	CHAR(48),
	 x,y		SMALLINT,

	 numrows	SMALLINT,
  	 rownum,i	SMALLINT,
	 answer		CHAR(1),
	 yes_ans	SMALLINT,
	 invalid_resp	SMALLINT,
	 ques_lngth	SMALLINT,
	 unopen		SMALLINT,
	 array_sz	SMALLINT,
	 local_stat	SMALLINT,
          F10pr         SMALLINT

--* The array_sz variable contains the size of the global message
--*   array, ga_dsplymsg. If the size of this array needs to be
--*   changed in the future, the developer only needs to change
--*   the value of array_sz to update the prompt_window() function 
------------------------
  LET array_sz = 5
  LET numrows = 4		-- numrows value:
				--        1 (for the window header)
				--        1 (for the window border)
				--        1 (for the empty line before
				--            the first line of message)
				--        1 (for the empty line after
				--            the last line of message)

--* Count the number of non-null (non-blank) lines currently
--*   stored in ga_dsplymsg
  FOR i = 1 TO array_sz
    IF ga_dsplymsg[i] IS NOT NULL THEN
      LET numrows = numrows + 1
    END IF
  END FOR

--* Repeat attempt to open window until it is successful
  LET unopen = TRUE
  WHILE unopen

let i = numrows
let numrows = numrows + 1
--* Set compiler flag so that runtime error checking is turned off
#WHENEVER ERROR CONTINUE

--* Open the prompt window at the coordinates passed in as function
--*   arguments. 
------------------------
    OPEN WINDOW w_prompt AT x, y
      WITH numrows  ROWS, 52 COLUMNS
      ATTRIBUTE (BORDER, PROMPT LINE LAST, FORM LINE i)

--* Set compiler flag so that runtime error checking is turned back on
#WHENEVER ERROR STOP

OPEN FORM ff FROM "i_fpw" 
DISPLAY FORM ff

--* If OPEN WINDOW was not successful, find out why.
    LET local_stat = status
    IF (local_stat < 0) THEN

--* If status is -1138 or -1144, window coordinates don't fit
--*   on current screen. Change window coordinates to 3,3
------------------------
      IF (local_stat = -1138) OR (local_stat = -1144) THEN
	MESSAGE "prompt_window() Gre[ka: promqna na koordinatite na 3,3."
	SLEEP 2
	LET x = 3
	LET y = 3
      ELSE

--* If status is any other error, cannot recover

	MESSAGE "prompt_window() gre[ka: ", local_stat USING "-<<<<<<<<<<<"
	SLEEP 2
	EXIT PROGRAM 
      END IF
    ELSE
      LET unopen = FALSE
    END IF
  END WHILE

  DISPLAY " Programno ukazanie " AT 1, 16
   ATTRIBUTE (REVERSE, BLUE)

--* Display non-null lines of ga_dsplymsg in the message window.
  LET rownum = 3		-- start text display at third line
  FOR i = 1 TO array_sz
    IF ga_dsplymsg[i] IS NOT NULL THEN
      DISPLAY ga_dsplymsg[i] CLIPPED AT rownum, 2
      LET rownum = rownum + 1
    END IF
  END FOR

--* Create prompt message using "question" argument and appending
------------------------
  LET yes_ans = FALSE
  LET ques_lngth = LENGTH(question)
  IF ques_lngth <= 41 THEN 	-- room enough to add "(n/j): " string
    LET question [ques_lngth + 2, ques_lngth + 7] = "(d/n):" 
  END IF

--* Repeat prompt until user answers either "Y", "y", "N", or "n".
--*   Set yes_ans to TRUE is user answers YES and to FALSE for NO.
------------------------
  LET invalid_resp = TRUE
  display question to sa_qr.* 

  WHILE invalid_resp 
    #PROMPT question CLIPPED, " " FOR CHAR answer
    let F10pr = false
    INPUT answer from sa_ar.*
      ON KEY(ESC, CONTROL-E)
       let F10pr = true
       exit input
    END INPUT
    if F10pr then
       CALL init_msgs()
       CLOSE WINDOW w_prompt
       CLOSE FORM ff
       RETURN false 
    end if
    #IF answer MATCHES "[nNhHdDaAnNdD]" THEN
    IF answer MATCHES "[nNYy]" THEN
      LET invalid_resp = FALSE
      IF answer MATCHES "[yY]" THEN
	LET yes_ans = TRUE
      END IF
    END IF
  END WHILE

--* Clear out ga_dsplymsg array so it is ready for the next user call
  CALL init_msgs()
  CLOSE WINDOW w_prompt
  CLOSE FORM ff

--* Return user's response: TRUE = Yes, FALSE = No
  RETURN (yes_ans)

END FUNCTION  -- prompt_window --

####################################################################
FUNCTION clear_lines(numlines,mrow)
####################################################################
DEFINE numlines              SMALLINT,
       mrow                  SMALLINT,

       i                     SMALLINT

FOR i = 1 TO numlines
 DISPLAY 
    "                                                                  "
 at mrow,1
 LET mrow = mrow + 1
END FOR

END FUNCTION --clear_lines-- 

  function msg(str)

  define str char(86)
  message str
  sleep 5
  message""

  end function

      function unspace(str)
       define str char(200),
              B   smallint,
              i   smallint,
              j   smallint
       for i=1 to length(str) 
        if str[i] = " " then let B=true
                        else let B=false 
        end if
        if B then
         let j=1
         while str[i+j] = " "
          let j=j+1
         end while
        let j=j-1
        let str = resh(str,i+1,j,"d")
        end if
        end for
        return str clipped
       end function

       function resh(str,pos,l,flag)
        define str char(400),
               pos smallint,
               l smallint,
               flag char(1),
               i smallint
            if flag = "i" then
       for i=length(str) to pos step -1
        let str[i+l] = str[i]
       end for
            end if
            if flag = "d" then
        for i=pos to length(str)-l
         let str[i] = str[i+l]
        end for
        for i=length(str)-l+1 to length(str)
         let str[i] = ""
        end for
           end if
       return str
       end function 


function perc(a,b)
define a,b smallint
define i smallint

let i = (a/b)*100
return i

end function

function poppage(fl,tp,p)
 define tp INTEGER,
         p INTEGER,
         fl smallint,
         str char(80),
         i SMALLINT,
         j SMALLINT

let i =16
if tp < 10 then let i = i+1
   else if tp <100 then let i=i+2
      else if tp <1000 then let i=i+3
         else if tp<10000 then let i=i+4
           else if tp <100000 then let i=i+5
             else let i=i+7
end if
end if
end if
end if
end if
if p < 10 then let i = i+1
   else if p <100 then let i=i+2
      else if p <1000 then let i=i+3
         else if p<10000 then let i=i+4
           else if p <100000 then let i=i+5
             else let i=i+7
end if
end if
end if
end if
end if
let j=(fl-i) / 2 
let str ="screen:",p USING "<<<<<<"  ," (of ",tp USING "<<<<<<"," scr.)" 
let i = length(str)
if len <> i then
   let len = i
   display
"                                                                    "
at 1,1 attribute(black)
end if
display str clipped at 1,j 

end function

function popline(fl,tp,p)
 define tp INTEGER,
         p INTEGER,
         fl smallint,
         str char(80),
         i SMALLINT,
         j SMALLINT

let i =16
if tp < 10 then let i = i+1
   else if tp <100 then let i=i+2
      else if tp <1000 then let i=i+3
         else if tp<10000 then let i=i+4
           else if tp <100000 then let i=i+5
             else let i=i+7
end if
end if
end if
end if
end if
if p < 10 then let i = i+1
   else if p <100 then let i=i+2
      else if p <1000 then let i=i+3
         else if p<10000 then let i=i+4
           else if p <100000 then let i=i+5
             else let i=i+7
end if
end if
end if
end if
end if
let j=(fl-i) / 2 
let str ="line:",p USING "<<<<<<"  ," (of ",tp USING "<<<<<<"," lines)" 
let i = length(str)
if len <> i then
   let len = i
   display
"                                                                    "
at 1,1 attribute(black)
end if
display str clipped at 1,j 

end function

function cclip(str1,str2)
define str1, str2 char(300)
define l,l1,i smallint


let l = length(str1)
let l1 = length(str2)

for i = 1 to l1
 let str1[i+l] = str2[i]
end for

return str1

end function #function cclip


function getf_lines(ff,ff1)
define ff, ff1 char(100)
define str char(900),
	err_val, llen integer


let str = "wc ",ff clipped," 2>/dev/null |",
	  " awk '{print \"0|100|\"$1}' 2>/dev/null > ", ff1 clipped
RUN str RETURNING err_val
if err_val <> 0 then return 0 end if 
load from ff1 insert into rpt
select line INTO llen from rpt where rptno = 100
RETURN llen

end function #function getf_lines


function file_cut(ff,ff1,lb,le)
define
ff, ff1 char(300),
lb, le integer, 
str char(200)
define llen integer


let llen = le - lb + 1
let str = "tail +",lb USING "<<<<<<<<<<"," ",ff clipped,
	  " | head -",llen USING "<<<<<<<<<<<<"," > ",ff1 clipped
RUN str


end function #function file_cut(ff, ff1,lb,le)


function get_frame(direct,cidx,sstep,asz)
define direct char(10), cidx,sstep, asz smallint
define lcnt, lmv, lmv1 INTEGER

if direct = "up" then
  let lcnt = lend - lbeg + 1
  let lcnt = lcnt/2
  if lbeg - lcnt > 0 then
	let lmv = lcnt
		     else
	let lmv = lbeg - 1
  end if

 let lbeg = lbeg - lmv
 let lend = lend - lmv
 let absnum = lmv + cidx - sstep
 return
end if #if direrct = "up" then
		  
if direct = "down" then
  let lcnt = lend - lbeg + 1
  let lcnt = lcnt/2
  if nlines < lcnt or lend + lcnt <= nlines  then
	let lmv = lcnt
		     else
	let lmv = nlines - lend 
	let lmv1 = nlines - lend
  end if

 let lmv = lmv  

 let lbeg = lbeg + lmv
 let lend = lend + lmv 
 if nlines < lcnt or lend + lcnt <= nlines  then
 let absnum = lmv - cidx - asz + sstep
			   else
 let absnum = 2*lcnt - lmv1 - cidx - asz  + sstep 
 end if
 return
end if #if direrct = "down" then

if direct = "begin" then
 let lcnt = lend - lbeg + 1
 let lbeg = 1 
 let lend = lbeg + lcnt 
 let absnum = 1 
 return
end if #if direrct = "begin" then

if direct = "end" then
 let lcnt = lend - lbeg + 1
 let lend = nlines
 let lbeg = lend - lcnt 
 let absnum = lcnt - asz + 2
end if #if direrct = "end" then

if direct = "pos" then
 let lcnt = lend - lbeg + 1
 if absnum + lcnt/2 > nlines then
    let lend = nlines
			 else
    let lend = absnum+lcnt/2
 end if
 let lbeg = lend - lcnt
 if lbeg < 1 then let lbeg = 1 end if
 let absnum = absnum - lbeg + 1
 return
end if #if direrct = "pos" then

end function #function get_frame


function fhelp()
define ch char(100)


open window h_win at 2,2
 with form "i_frpth"
 attributes(form line first, border)

#let ch = "Programa-brauzer Opisanie                          " 
let ch =  "File previewer - Description                       " 
INPUT ch WITHOUT DEFAULTS from nadp ATTRIBUTE(REVERSE)
ON KEY(ESC)
exit input
end input
close window h_win

end function #fhelp

function is_number(tt)
#wry]a true ili false w zawisimost dali tt e ~islo
define
 tt char(60)
define
 i,b,l smallint

if tt is NULL or tt ="" or tt= " " then
 return false
end if
let l = length(tt)
for i = 1 to l 
 let b = is_digit(tt[i]) 
 if not b then exit for end if
end for
return b

end function


function is_digit(c)
define c char(1)

case c

when " "
 return true
when "0"
 return true
when "1"
 return true
when "2"
 return true
when "3"
 return true
when "4"
 return true
when "5"
 return true
when "6"
 return true
when "7"
 return true
when "8"
 return true
when "9"
 return true

otherwise
 return false

end case

end function #function is_digit


function ssearch(curidx,asz)


 define 
	curidx, asz smallint,
	str char(500)

 define 
	F10pr, ecode SMALLINT,
        runstr char(400),
	tt     char(100),
	abs_pos integer

if Bgrep then
   let Bgrall = true
   let Bgrep = false
   let nlines = nlines_old
   let absnum = absold
   let abs_pos = absold
   return abs_pos
end if

 open window s_win at 8,20
  with form "i_frpts"
  attribute(border, reverse)

 let F10pr = false

initialize rr.* to NULL


input rr.* from sa_fs.*

  after field mfl
   if rr.sname is not null then
     exit input
   end if

  ON KEY(ESC,CONTROl-E)
    let F10pr = true 
    exit input

 END INPUT  

 close window s_win

 delete from srch_tmp

 if not F10pr then
 if rr.sname is not NULL then
  if rr.mfl = "y" then
  let tt = GetTempFile()
  if not Bgrep then
  let runstr = "grep -n '", rr.sname clipped,"' ",gtmpf clipped,
	       " | awk -F: '{printf  \"%s\\n\",$1}' ",
               " > ",tt clipped 
	       else
  let runstr = "grep -n '", rr.sname clipped,"' ",tmpf1 clipped,
	       " | awk -F: '{printf  \"%s\\n\",$1}' ",
               " > ",tt clipped 
  end if
  RUN runstr returning ecode
  load from tt insert into srch_tmp
  call DeleteFile(tt)
  call get_sno(curidx,0) returning abs_pos
		  else #if rr.mfl = "y" then
   let Bgrep = true
   let nlines_old = nlines
   let absold = curidx
   let abs_pos = 1

  end if #if rr.mfl = "y" then

 			  else #if rr.sname is not NULL then

  if rr.afl = "y"  then
  if scr_fl then let rr.pos = asz * (rr.pos - 1) end if
  if rr.pos < 1 then let rr.pos = 1 end if
  let abs_pos = rr.pos
	     else
  if scr_fl then let rr.pos = asz * rr.pos end if
  let abs_pos = minn(nlines,curidx+rr.pos)
  end if

end if #if rr.sname is not NULL then

		else #if not F10pr then

   let abs_pos =  -1

  
end if #if not F10pr then

  let abs_pos = minn(nlines,abs_pos)

  return abs_pos

  end function #function ssearch


  function get_sno(curidx,spos)

  define curidx smallint

  define spos integer
  define ss integer

  if rr.sname is not null then
  let ss = 0
  select min(line_no) into ss 
   from srch_tmp
   where line_no > spos
  			   else #if rr.sname is not null then
  if rr.afl = "y" then
     let ss = rr.pos
		  else
     let ss = minn(nlines-3,curidx + rr.pos)
  end if

  end if #if rr.sname is not null then

  if ss is null or ss = " " then
   let ss = 0 
  end if
  return ss

  end function


  function fgrep() 

  define 
        runstr char(200),
	abs_pos integer,
	ecode smallint

   #let runstr = "grep '",rr.sname clipped,"' ",gtmpf clipped," > ",rpttmpf
   let runstr = "grep '",rr.sname clipped,"' ",gtmpf clipped," > ",cuttmpf
   RUN runstr returning ecode
   let gstr = "wc ",rpttmpf clipped," 2>/dev/null |",
	  " awk '{print \$1}' 2>/dev/null "
   let nlines = CCmdR( gstr )
   if ecode = 0 then
    let abs_pos = 1
		else
    let abs_pos = 0
   end if
    return abs_pos


    end function #function fgrep() 

