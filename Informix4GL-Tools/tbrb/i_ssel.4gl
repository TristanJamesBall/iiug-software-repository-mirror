#database agropo

globals "i_globrp.4gl"
define obobarr array[4] of char(80),
str0 char(1080)
define pa_spop ARRAY[20] OF RECORD #masiw, w kojto se syhranqwat stojnosti ot BD
 rowid integer,
 line      char(1900)
END RECORD
define
  clen array[110] of smallint,
  cllen smallint,
  varr, pvarr array[110] of
	record 
		val char(200)
 	end record,
nord, ncnt smallint,
cstr,ncstr,ordstr,ordinit char(280), constr char(500),
collen smallint,
  wstr char(1000), ostr char(300), cllstr char(600),
  fvrec record
    rowid char(200),
    v1,v2,v3,v4,v5,v6,v7,v8,v9,v10, 
    v11,v12,v13,v14,v15,v16,v17,v18,v19,v20, 
    v21,v22,v23,v24,v25,v26,v27,v28,v29,v30, 
    v31,v32,v33,v34,v35,v36,v37,v38,v39,v40, 
    v41,v42,v43,v44,v45,v46,v47,v48,v49,v50, 
    v51,v52,v53,v54,v55,v56,v57,v58,v59,v60, 
    v61,v62,v63,v64,v65,v66,v67,v68,v69,v70, 
    v71,v72,v73,v74,v75,v76,v77,v78,v79,v80, 
    v81,v82,v83,v84,v85,v86,v87,v88,v89,v90, 
    v91,v92,v93,v94,v95,v96,v97,v98,v99,v100 
	char(200)
	end record,
tfile_fl smallint,
collist char(1900),
snmarr array[3] of char(100),
ss_nmspr char(100)



################################################################################
#									       #
# P R O M E N L I W I   N A   R E P O R T - B U I L D E R		       #
#									       #
################################################################################

define
scfarr, scfarr1 array[51] of record #konfiguraciq na izgleda na sprawkata
		   sign char(10),
		   just char(1),
		   powt char(10),
		   div char(1),
		   col char(30),
		   name char(30)
		  end record,
scfdim  smallint,  #razmernost na scfarr - 51 
grparr array[7]  of record #masiw s poletata za grupirane i syotwetnite im
			   #obob]eniq	
		grpfld array[10] of smallint, #poleta po koito se grupira 
		grpob array[5] of smallint #poleta koito se grupirat
		   end record,


grpdim  smallint,  #razmernost na grparr - 7    
grpfdim, grpobdim smallint, #razmernost na grpfld, grpob - 10, 5    
obarr  array[31] of smallint, #masiw s nomerata na kolonkite, koito ]e
			     #se obob]awat
obind, grpind, grpfind, grpobind smallint,
obdim  smallint,  #razmernost na obarr - 31 
pwtr  record
	pwtfld array[5] of smallint, #poleta za ~ieto powtorenie se sledi 
	pwtnil array[50] of smallint #poleta, koito se za~istwat pri powtorenie
     end record, 
pwtfdim, pwtndim smallint, #razmernost na pwtfld i pwtnil - 5, 50
pwtfind, pwtnind smallint, #dejstwitelen razmer na pwtfld i pwtnil - <=5, <=50
ordfl array[5] of smallint, #flag dali ordval[i] si e promenila stojnostta
prodfl, probfl smallint, #flag dali se e smenil produkta; flag za obrabotka
ordcnt array[5] of smallint, #broj na obrabotkite za edna ordval stojnost 
rrsd   array[5] of    #masiw sys natrupanite stojnosti
	record
	     obflds array[31] of decimal(15,2),
	     grparr array[7] of record #masiw s razli~nite grupi
		    grpval array[21] of #masiw sys stojnostite za grupirane
				record #zapis sys stojnostite za edna grupa
			      grpfld array[10] of char(100), #poletata po koito
							     #se grupira
			      grpob array[5] of decimal(15,2)#natrupanite sumi
							     #za grupiraneto   
				end record
				end record
 	 end record,
grpvdim smallint, #maksimalen broj na grupirani stojnosti grpfld - 20
obrvsum 
     record
	     obflds array[31] of decimal(15,2),
	     grparr array[7] of record #masiw s razli~nite grupi
		    grpval array[21] of #masiw sys stojnostite za grupirane
				record #zapis sys stojnostite za edna grupa
			      grpfld array[10] of char(100), #poletata po koito
							     #se grupira
			      grpob array[5] of decimal(15,2)#natrupanite sumi
							     #za grupiraneto   
				end record
				end record
     end record,
clen1 array[51] of smallint, #podoben na clen no sydyrva otmestwaneto do 
			     #syotwetnata kolona a ne dylvinata i
ordval, pordval array[5] of char(100),
nnmspr char(76),  #ime na sprawkata
gstr1 char(1000),
pharr array[4] of char(80),
gphfl, glrfl smallint, #flag za PAGE HEADER/LAST ROW 
ggind  smallint, #broq~ za get_nxtg()
gpgh_fl smallint,#flag za obrabotka na PAGE HEADER
gvdss array[5] of record #masiw sys stojnosti po podrazbirane ot sspr 
		 just char(1), #justification
		 var char(30),
		 val char(50)
		  end record,
gsstr char(500), gostr char(30), gnmstr char(76),
rdb1 record
	db char (30),
	tbl char(30),
	tabid integer
    end record,
lll smallint #[iro~ina na awtomati~nata sprawka

FUNCTION sel_popup(fl,sstr, ostr,nmstr)
################################################################################
# popup-men¾ za razglevdane izbor i podrevdane na danni ot sled tazi	       #
# funkciq dannite wlizat taka izbrani i podredeni w nqkoq sprawka	       #
#Parametri: (parametrite zadawat nqkakwi na~alni ograni~eniq za fakturite)     #
#sstr - string za ograni~awane						       #
#ostr - string za podredba						       #
# Wry]a: prez globalnite promenliwi gs1, gs2 i gstr syotwetno ograni~itelni    #
#        uslowiq za fakturite, koito trqbwa da se wkl¾~at, fakturite, koito    #
#        trqbwa da se izkl¾~at i prez gstr - priznacite za podredba i obob]enie#
################################################################################

DEFINE fl smallint, sstr char(500), ostr char(30), nmstr char(76)

define
str, str1      char(1080), 
ssynsm,spodsm,spodel,spartida,sstatia  char(15),
zidx        SMALLINT,
fktidx  SMALLINT,
fetch_fkts	SMALLINT,
array_size	SMALLINT,
array_sz,asold,aso        SMALLINT,
cdestnum,fdestnum SMALLINT,
total_fkts, total_fktsold	INTEGER,
absnum          INTEGER,
curr_pa, curr_sa SMALLINT,
Bin             SMALLINT,
B_din           SMALLINT,
Bcnt            SMALLINT,
Bhrsz           SMALLINT,
B_such          SMALLINT,
Bfirst,BF8f     SMALLINT,
Fpr             SMALLINT,
AA, BB          SMALLINT,
F10pr,F8pr,F7pr, F9pr, Fcf   SMALLINT,
cm char(2), gm char(4),
emm DATE
define ncol SMALLINT
define
pa_str ARRAY[20] OF RECORD #niz, kojto se izobrazqwa s DISPLAY ARRAY
 line      char(76) 	
END RECORD,
total_spops, 		  #ob] broj na redowete za sprawkata
total_pages, page INTEGER, #ob] broj stranici na sprawkata i teku]a stranica
idx        SMALLINT,
curidx, 		  #indeks na teku]iq zapis w mnovestwoto za sprawkata
spopidx, 
ciold  SMALLINT,	  #promenliwa za zapazwane na stariq indeks	
i,j       	        SMALLINT,
fetch_spops	SMALLINT,  #flag za kraj na redowete ot sprawkata
			   #	ednowremenno na ekrana
		           #array_size - primerno dostignata e kraq na sprawkata
F5pr    SMALLINT,
otmestw, 		   #otmestwane otlqwo w masiwa pa_spop -
			   #izobrazqwa se na ekrana pa_spop[otmestw,otmestw+76]	
k, l, Bprt, 		   #flag dali e bil otpe~atan fajla
Bfl, Bekr, 		   #flagowe - sprawkata na fajl, ili na ekrana 
Bend, 	                   #flag za predwivwane w kraq po [iro~ina na sprawkata
Bconf
 SMALLINT,
printn, fnm      char(40), errstr, errstr1, runstr char(80),
notm, Bexit smallint

options
accept key RETURN,message line last

LET gnmstr = nmstr
LET curidx = 0
LET ciold = 0
LET F10pr = false
LET B_din = true
LET Bin = true
LET array_size = 15   	-- match size of pa_fktorder array
LET array_sz = array_size
LET Bcnt = false
LET Bhrsz = false
LET F5pr = true
LET F8pr = true
LET F7pr = false
LET constr = NULL
LET cstr = "1=1"
LET ncstr = "1=1"
LET ordstr = ostr 
LET zidx = 0
let BF8f = true
if not rrfkt_ins then
LET gBspr = true
LET gBobspr = false
end if #if not rrfkt_ins then
LET Bend = false
LET array_sz = array_size
LET fetch_spops = FALSE
LET Bfirst = true 
LET otmestw = 1
LET Bprt = false
LET Bconf = false
LET growid = 0

for i = 1 to 20
 let pa_spop[i].line = null
end for


 OPEN WINDOW ww_pop at 4,4
  with form "i_fssra"
  attribute(border,form line 2)
#display " Fakturi " at 1,33 attribute(reverse)
#let gstr = "<Ret>-potwyrvd. <F8>-izbor <F9>-obrabotka <ESC>-izhod" 
let gstr = "<Ret>-confirm <F8>-restrict <F9>-processing <ESC>-exit" 
let gpr.con = true
let gsstbl = 1
if gpr.con then
let gstr = gstr clipped," <Ctrl-T>-config."  
end if
if gpr.pfakt then
#let gstr = gstr clipped," <F2>-select"  
end if
call gnm_spout(74)
display gstr at 20,1 attribute(reverse)

	INITIALIZE gstr, gs1, gs2 to NULL
	{
	INITIALIZE gfsel_col, gfsel_nmb, gfsel_nm, rdb.*,
		   gfsspr_div, gfsspr_jst, gfsspr_sgn, gfsspr_pwt to NULL
        }


call c_init()
call nm_init()
let collist = gstr clipped

let gstr = nmstr
call gnm_center(74)
#let nmstr = gstr clipped 
display gstr to sime 

 let nord = 5
 let gstr = ordstr 
 let gs1 = ","
 call gcnt() returning ncnt #namira broq na powtoreniqta na "," w gstr 
 call gDESC() #premahwa ot gstr niza za DESC i wry]a w gs1 podredbata  
 if gstr is not NULL then let ncnt = ncnt + 1 end if
 call ginit(ncnt,nord) #dopylwa niza gstr s neobhodimite do nord poleta 
 let orcstr = gstr clipped
 let ordinit = gs1 clipped
 let ordstr = gs1 clipped

WHILE F5pr #za cikyl pri natiskane na klawi[a F8, CONTROL-T 
let BB = true
WHILE BB
let BB = false
LET fetch_spops = FALSE
LET array_sz = array_size
LET gsstr = cstr clipped," and ",ncstr clipped 
LET gostr = ordstr
#podgotowka na prepare - niz za popup-men¾to
let str0 = "select ",orcstr clipped,", rowid,",cllstr clipped,
	  " from ",rdb.tbl clipped," where ",sstr clipped
let str = "select ",orcstr clipped,", rowid,",cllstr clipped,
	  " from ",rdb.tbl clipped,
	  " where ", sstr clipped, " and ",cstr clipped," and ",ncstr clipped,
	  " order by ",ordstr clipped
let str1 = "select count(*) from ",rdb.tbl clipped,
	  " where ",sstr clipped, " and ",cstr clipped, " and ", ncstr clipped
WHENEVER ERROR CONTINUE
prepare selAnw00 from str 
let gstr = str
call gfile()
let Fcf = true
while status <> 0 
   if gpr.con and Fcf then
	#error "Pogre[na konfiguraciq! Molq wywedete q otnowo!"
	error "Wrong configuration! Please enter it again!"
	sleep 3
	call pop_config() returning Fcf
	 call c_init()
	 call nm_init()
	 let collist = gstr clipped
let str0 = "select ",orcstr clipped,", rowid,",cllstr clipped,
	  " from ",rdb.tbl clipped, " where ",sstr clipped
let str = "select ",orcstr clipped,", rowid,",cllstr clipped,
	  " from ",rdb.tbl clipped,
	  " where ",sstr clipped," and ",cstr clipped," and ",ncstr clipped,
	  " order by ",ordstr clipped
let str1 = "select count(*) from ",rdb.tbl clipped,
	  " where ", sstr clipped, "and ",cstr clipped, " and ", ncstr clipped
prepare selAnw01 from str 
	      else
	let ga_dsplymsg[1] = "Wrong configuration"
 	let ga_dsplymsg[2] = "Please address the administrator of the system"
	close window ww_pop
	call message_window(10,15)
	INITIALIZE gstr, gs1, gs2 to NULL
	INITIALIZE gfsel_col, gfsel_nmb, gfsel_nm, rdb.*,
		   gfsspr_div, gfsspr_jst, gfsspr_sgn, gfsspr_pwt to NULL
	call when_error()
	RETURN  
   end if
end while #while status <> 0 then
prepare selAnw from str 
prepare selAnw1 from str1 
call when_error()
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
"open cursor - failure!!                                                  "
LET idx = 1
END IF

#IF Bfirst then
IF Bconf or (gBloop and Bfirst) then
  let idx = 1
  FETCH absolute gabsnum c_spop INTO fvrec.*
  call val2_trnsf(idx) 
  let curidx = gabsnum
end if

let Bconf = false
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
 call val2_trnsf(idx)
 let ciold = 0
end if
WHILE (idx < array_sz)    -- still have room in program array
LET idx = idx + 1
--* Fetch next VirSZ row into program array
let curidx = curidx + 1
FETCH c_spop INTO fvrec.* 
 if (status = NOTFOUND) then
     let curidx = curidx - 1
     let idx = idx - 1
     EXIT WHILE
  end if
call val2_trnsf(idx)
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
IF Bfirst then
#let ga_dsplymsg[1] = "Za teku]ata sprawka nqma nikakwi danni!!!"
let ga_dsplymsg[1] = "There is no data For the current report!!!"
call message_window(11,15)
LET idx = 1
INITIALIZE gs1, gs2, gstr TO NULL
INITIALIZE gfsel_col, gfsel_nmb, gfsel_nm, rdb.*, 
		   gfsspr_div, gfsspr_jst, gfsspr_sgn, gfsspr_pwt to NULL
close window ww_pop
RETURN  
else
#error "Nqma powe~e zapisi w tazi posoka!!!"
error "No more records in this direction!"
let idx = 1
let i = -array_size+1
let curidx = curidx + i
FETCH RELATIVE i c_spop INTO fvrec.* 
if status = NOTFOUND then
FETCH FIRST c_spop INTO fvrec.* 
let curidx = 1
end if
call val2_trnsf(idx)
end if #IF Bfirst then
ELSE #IF (idx = 0) THEN

--* Initialize size of program array so ARR_COUNT() can track it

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
if otmestw + 76 > 1900 then
    let otmestw = 1900 - 76
end if
for i=1 to idx
let pa_str[i].line = pa_spop[i].line[otmestw,otmestw+73]
end for  
let gstr = collist[otmestw,otmestw+73]
display gstr to colime

LET F9pr = false

CALL SET_COUNT(idx)
DISPLAY ARRAY pa_str TO sa_far.* #attribute(white)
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
if not(status = NOTFOUND) then 
let curidx = curidx + i
if array_sz < array_size then
let array_sz = array_sz - 1
end if
call val2_trnsf(idx)
	else
#error "Nqma powe~e zapisi w tazi posoka!!!"
error "No more records in this direction!"
end if
exit display

ON KEY(up)  #dwivenie nagore po sprawkata
let Fpr = true
let i = -idx
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
if not(status = NOTFOUND) then 
let curidx = curidx + i
if array_sz < array_size then
let array_sz = array_sz + 1
end if
call val2_trnsf(idx)
else
#error "Nqma powe~e zapisi w tazi posoka!!!"
error "No more records in this direction!"
FETCH FIRST c_spop INTO fvrec.*
call val2_trnsf(idx) 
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
call val2_trnsf(idx)
let curidx = curidx+i
exit display
end if #if otmestw - 1 > 0 then

ON KEY(right) #dwivenie po [iro~ina na sprawkata - nadqsno 30 pozicii 
if otmestw + 30 + 71  > cllen then
   let otmestw = cllen - 71
   if otmestw <=0 then let otmestw = 1 end if
                else
   let otmestw = otmestw + 30
end if
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val2_trnsf(idx)
let curidx = curidx + i
exit display

ON KEY(CONTROL-V) #dwivenie po [iro~ina na sprawkata - w na~aloto 
let otmestw = 1 
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val2_trnsf(idx)
let curidx = curidx + i
exit display

ON KEY(CONTROL-B) #dwivenie po [iro~ina na sprawkata - w kraq
let Fpr = true
let Bend = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val2_trnsf(idx)
let curidx = curidx + i
exit display

ON KEY(F3) #dwivenie po [iro~ina na sprawkata - nalqwo 1 poziciq   
if otmestw - 1 > 0 then
let otmestw = otmestw - 1
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val2_trnsf(idx)
let curidx = curidx + i
exit display
end if #if otmestw - 1 > 0 then

ON KEY(F4)  #dwivenie po [iro~ina na sprawkata - nadqsno 1 kolonka
if otmestw + 1 + 71  > cllen then
   let otmestw = cllen - 71
   if otmestw <=0 then let otmestw = 1 end if
                else
   let otmestw = otmestw + 1
end if
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val2_trnsf(idx)
let curidx = curidx + i
exit display

ON KEY(CONTROL-P) 
call near1_field("l",otmestw) returning notm
if otmestw - notm > 0 then
let otmestw = otmestw - notm
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val2_trnsf(idx)
let curidx = curidx + i
exit display
end if #if otmestw - notm > 0 then

ON KEY(CONTROL-N)  #dwivenie po [iro~ina na sprawkata - nadqsno 1 poziciq
call near1_field("r",otmestw) returning notm
if otmestw + 76 + notm < 1900 then
let otmestw = otmestw + notm 
let Fpr = true
let i = -idx+1 
let idx = 1
FETCH relative i c_spop INTO fvrec.* 
call val2_trnsf(idx)
let curidx = curidx + i
exit display
end if #if otmestw + 76 +notm > 0 then

ON KEY(f28,nextpage) #edna stranica nadolu
let Fpr = true
LET idx = 0
exit display


ON KEY(CONTROL-T)
#if gpr.con then #pri prawo za konfigurirane na sistemata
IF pop_config() then
 call c_init()
 call nm_init()
 let collist = gstr clipped
 let gabsnum = curidx - idx + 1
 let Fpr = true
 let F5pr = true
 let Bconf = true
 let fetch_spops = false
 exit DISPLAY
END IF #IF pop_config() then
#end if #if gpr.con then 

ON KEY(F8)
 if not Bhrsz then
 if pop_select(1) then
  let Fpr = true
  let F5pr = true 
  let cstr = gs1 clipped
  let ncstr = "not (",gs2 clipped,")"
  if gstr is not null then
   let ordstr = gstr clipped
  end if
{
  let gstr = cstr
  call gmatch_ext()
  let cstr = gstr clipped
  let gstr = ncstr
  call gmatch_ext()
  let ncstr = gstr clipped
}
  let Bhrsz = true
  let fetch_spops = false
  let ciold = curidx - idx + 1
  let curidx = 0
  exit display
 end if #if pop_select(1) then
 else #if not Bhrsz then
   let Fpr = true
   let F5pr = true 
   let ordstr = ordinit 
   let Bhrsz = false
   let fetch_spops = false
   let cstr = "1=1"
   exit display
 end if#if not Bhrsz then


ON KEY(f27,prevpage) #dwivenie edna stranica nazad
let Fpr = true
let i = -idx -array_size + 1
LET idx = 1
FETCH RELATIVE i c_spop INTO fvrec.* 
let curidx = curidx + i
IF (status = NOTFOUND) THEN		--* no more orders to see
error "Nqma predi[ni zapisi!!!" 
FETCH FIRST c_spop INTO fvrec.* 
call val2_trnsf(idx)
let curidx = 1
END IF
call val2_trnsf(idx)
exit display


ON KEY (F6,CONTROL-F) #pridwivwane w na~aloto na sprawkata
LET Fpr = true
LET idx = 1
FETCH FIRST c_spop INTO fvrec.* 
call val2_trnsf(idx)
LET curidx = 1
exit display

ON KEY(F7, CONTROL-W) #pridwivwane w kraq na sprawkata
let Fpr = true
let idx = 1
FETCH LAST c_spop into fvrec.* 
call val2_trnsf(idx)
let i = -array_size + 1
FETCH relative i c_spop into fvrec.* 
if status = NOTFOUND then
FETCH FIRST c_spop into fvrec.* 
call val2_trnsf(idx)
let curidx = 1
      else
call val2_trnsf(idx)
let curidx = total_spops +i
end if
exit display 

ON KEY(F2) #zadawane na podredba direktno kato prepare niz
		   #wyzmovna e podredba po wsi~ki poleta na str niza (wv. gore)
		   #prim. po dogowor, po tehnolog i dr.
 if gpr.pfakt then  
  let gstr = ordstr clipped
  let gs1 = cstr clipped
  let gs2 = ncstr clipped
  call grrfktobr() 
  if gs1 is not NULL then	
	let cstr = gs1 clipped
	let ncstr = "1=1"	
  end if
  if gstr is not NULL then let ordstr = gstr clipped end if
  if gstr is not NULL or gs1 is not NULL then
   let Fpr = true
   let F5pr = true
   let Bhrsz = false
   let fetch_spops = false
   let curidx = 0
   exit display
  end if #if gstr is not NULL or gs1 is not NULL then
 end if

ON KEY(F9)
let gs1 = "fl = 0"
#call get_ipop("obrabotki","fsql","fname","rfproc") returning gs3 
#if gs3 is not null then
let gstr = gs3
#call gcatch_cmd(0) returning i
   let Fpr = true
   let F5pr = true 
   let fetch_spops = false
   exit display
#end if #if gs3 is not null then

ON KEY(CONTROL-U) #izlizane w UNIX - prompt
 error 
"                                       Napi[ete exit za wry]ane kym programata!!!"
 run "ksh"

ON KEY(CONTROL-O, ACCEPT, RETURN)
   let Fpr = true
   let F9pr = true 
   exit display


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
close window ww_pop
INITIALIZE gs1, gs2, gstr TO NULL
INITIALIZE gfsel_col, gfsel_nmb, gfsel_nm, rdb.*, 
		   gfsspr_div, gfsspr_jst, gfsspr_sgn, gfsspr_pwt to NULL
RETURN  
END IF
IF F9pr THEN
 if spra_config(sstr,ostr,nmstr) THEN
  if ordstr = ordinit then let gstr = ostr
		      else
	let gstr = ordstr
	call gadd(-nord-1)
	call gchg_number()
  end if
  let gs1 = sstr clipped," and ",cstr
  let gs2 = ncstr
  let rdb1.* = rdb.*
  call spra_proc()

   call sspr(Bobob,Bgrp,nnmspr)

 end if #if spra_config(sstr,ostr,nmstr) THEN
   let i = -idx+1
   let idx = 1
   let curidx = curidx + i
   FETCH relative i c_spop INTO fvrec.* 
   call val2_trnsf(idx)
END IF
  
let Bfirst = false
END IF #IF (idx = 0) THEN
END WHILE --WHILE AA
if BB then exit WHILE end if
END WHILE --WHILE fetch_spops
END WHILE --WHILE BB
END WHILE --WHILE F5pr
	
  close window ww_pop

  let curidx = curidx - idx + 1
  let growid = pa_spop[i].rowid
  if cstr = "1=1" then #and ordstr is null then
   let gabsnum = curidx
  end if
  if ordstr = ordinit then let ordstr = ostr
		      else
	let gstr = ordstr
	call gadd(-nord-1)
	call gchg_number()
	let ordstr = gstr clipped
  end if
  let gs1 = cstr
  let gs2 = ncstr
  let gstr = ordstr
  let rdb1.* = rdb.*
  call spra_proc()
  INITIALIZE gfsel_col, gfsel_nmb, gfsel_nm, rdb.* to NULL
  RETURN 

END FUNCTION  -- sel_popup --

function c_init()
define
 i,j,k,l,m smallint

let nord = 5
for i = 1 to 100
  INITIALIZE scarr[i].*, scvarr[i].*  to NULL
  let clen[i] = 0
end for
let cind = 0

if gsstbl = 0 then #ako stojnostite po podrazbirane se wzimat ottablica sys
if gfsel_col is null then
 select fsel_colstr into gfsel_col from sys
end if
if gfsel_nmb is null then
 select fsel_nmbstr into gfsel_nmb from sys
end if
if gfsel_nm is null then
 select fsel_nmstr into gfsel_nm from sys
end if

else #if #ako stojnostite po podrazbirane se wzimat ottablica rfsspr 


if gfsel_col is null then
 select ssel_col into gfsel_col from rfsspr where sname = gnmstr
end if
if gfsel_nmb is null then
 select ssel_nmb into gfsel_nmb from  rfsspr where sname = gnmstr
end if
if gfsel_nm is null then
 select ssel_nm into gfsel_nm from  rfsspr where sname = gnmstr
end if
if rdb.tbl is null then
 select stbl into rdb.tbl from rfsspr where sname = gnmstr
end if
  

end if#if gsstbl = 0 then #ako stojnostite po podrazbirane... 


while gfsel_col is NULL or gfsel_nmb is NULL or gfsel_nm is NULL 
		#error "Lipswa konfiguraciq za men¾to!"
		error "There is no configuration for the menu!" 
		sleep 3
    let cind = 0
    if gpr.con then 
		call pop_config() returning i
	       else 
 		let gfsel_col = "faknr"
		let gfsel_nmb = "8"
		let gfsel_nm = "dan. N"
    end if
end while #gfsel_col is NULL o gfsel_nmb is NULL o gfsel_nm is NULL 

let gstr = gfsel_col
let j = 0
if gstr is not null then #and gstr <> "" then
  let l = length(gstr)
  let i = 1
  let j = 1
  while true
  while i <=l and gstr[i] = " "
   let i = i+1
  end while
  if i > l then exit while end if
  let k = 1
  while i <=l and gstr[i] <> "|"
   let scarr[j].col[k] = gstr[i]
   let k = k +1
   let i = i+1
  end while
  let i=i+1
  let j = j+1
  end while #while true
  let cind = j-1
end if #if gstr is not null and gstr <> "" then
if j = 0 then 
  let scarr[1].col = "faknr"
  let scarr[2].col = "fdate"
  let scarr[3].col = "kime"
  let scarr[4].col = "pime"
  let scarr[5].col = "rime"
  let scarr[1].name = "dan. N"
  let scarr[2].name = "data"
  let scarr[3].name = "klient"
  let scarr[4].name = "produkt"
  let scarr[5].name = "razfasowka"
  let clen[1] = 7
  let clen[2] = 10
  let clen[3] = 20
  let clen[4] = 15
  let clen[5] = 15
  let cllen = 0
  for i=1 to 5
   let m = length(scarr[i].name) + 1
   let m = maxx(clen[i]+1,m)
   let cllen = cllen + m 
  end for
   let cllstr = "faknr, fdate, kime, pime, rime"
  let cind = 5
for i = 1 to cind
  let scvarr[i].name = scarr[i].name
  let scvarr[i].num = i 
end for
call clen_tr()
return
end if#if j = 0 then 
let cind = j - 1
for i = 1 to cind
 if i = 1 then
 let cllstr = scarr[i].col
	  else
 let cllstr = cllstr clipped,", ",scarr[i].col clipped
 end if
end for #for i = 1 to cind

let gstr = gfsel_nmb
let j = 0
if gstr is not null then#and gstr <> "" then
  let l = length(gstr)
  let i = 1
  let j = 1
  while true
  while i <=l and gstr[i] = " "
   let i = i+1
  end while
  if i > l then exit while end if
  let k = 1
  initialize gs1 to null
  while i <=l and gstr[i] <> "|"
   let gs1[k] = gstr[i]
   let k = k +1
   let i = i+1
  end while
  if is_number(gs1) then
     let clen[j] = gs1
  end if
  let i=i+1
  let j = j+1
  end while #while true
end if #if gstr is not null and gstr <> "" then
if j < cind then
  for i = j+1 to cind
   let clen[i] = 6
  end for
end if
 
let gstr = gfsel_nm
let j = 0
if gstr is not null then #and gstr <> "" then
  let l = length(gstr)
  let i = 1
  let j = 1
  while true
  while i <=l and gstr[i] = " "
   let i = i+1
  end while
  if i > l then exit while end if
  let k = 1
  while i <=l and gstr[i] <> "|"
   let scarr[j].name[k] = gstr[i]
   let k = k +1
   let i = i+1
  end while
  let i=i+1
  let j = j+1
  end while #while true
end if #if gstr is not null and gstr <> "" then

  let cllen = 0
  for i=1 to cind
   let m = length(scarr[i].name) + 1
   let m = maxx(clen[i]+1,m)
   let cllen = cllen + m 
  end for

for i = 1 to cind
  let scvarr[i].name = scarr[i].name
  let scvarr[i].num = i 
end for

call clen_tr()

call spra_init(gnmstr)

end function #function c_init


function len1_calc()
define i smallint, css char(100)

for i = 1 to cind
 call colltype(rdb.tbl,scarr[i].col) 
 let clen[i] = gs1
end for
end function#function len1_calc


function val2_trnsf(idx)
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


let ordval[1] = fvrec.rowid
for i = 2 to nord 
  let ordval[i] = varr[i-1].val
end for 
let fvrec.rowid = varr[nord].val
for i=nord+1 to 100
 let varr[i-nord].val = varr[i].val  
end for

let pa_spop[idx].rowid = fvrec.rowid

let l = 0
INITIALIZE pa_spop[idx].line to NULL
for i = 1 to cind
 let l1 = length(scarr[i].name) + 2
 let k = clen[i] +1
 let m = maxx(k,l1) + l
 let m = minn(m-1,1900)
 if l >= 1900 then exit for end if
 let pa_spop[idx].line[l+1,m-1] = varr[i].val 
 let l = m
end for

end function #val2_trnsf(idx)


function nm_init()
define i,l,l1,m,em smallint

let l = 0
INITIALIZE gstr TO NULL
for i = 1 to cind
 let l1 = length(scarr[i].name) + 2
 let m = maxx(clen[i]+1,l1) + l
 let em = maxx(l+1,m-1) #m-1
 let em = minn(em,2200)
 if l >= 1900 then exit for end if
 let gstr[l+1,em] = scarr[i].name clipped
 let l = em 
end for
let collen = em

end function #function nm_init 

 
function near1_field(fl,otm)
#wry]a dylvinata do naj-blizkoto pole
define otm smallint #otmestwane 
define i, len,l,l1, k,m smallint,
  	fl char(1)

IF fl = "l" then
if otm = 1 then return 0 end if
let len = 1
let i = 1
while len < otm and i <= cind
 let l1 = length(scarr[i].col) + 1
 let k = clen[i] +1
 let m = maxx(k,l1) 
 let len = len + m 
 let i=i+1
end while
let otm = otm - (len - m) 
	     else#IF fl = "l" then
let len = 0
let i = 1
while len <= otm-1 and i <= cind
 let l1 = length(scarr[i].col) + 1
 let k = clen[i] +1
 let m = maxx(k,l1) 
 let len = len + m 
 let i=i+1
end while
if not i > cind  then let otm = len - otm + 1 
		 else let otm = 0
end if
end if #IF fl = "l" then
return otm

end function #function  near1_field()


FUNCTION grrfktobr()
define
    prec record 
		podr char(280),
		usl char(800)
	end record,
	str  char(1080), F10pr, l, Bexec smallint

open window rob_win at 5,20
    with form "i_fssql"
    attribute(border)

let prec.podr = gstr clipped
let prec.usl = gs1 clipped, " and"," ",gs2 clipped

INPUT by name prec.podr, prec.usl without defaults 

before field podr
 let str = gstr clipped 

after field podr
if prec.podr is NULL then
    let prec.podr = str clipped
    display by name prec.podr
		     else 
let str= str0 clipped," where 1=1 order by ",prec.podr clipped
#WHENEVER ERROR CONTINUE
 prepare rsanw1 from str
if status <> 0 then
	#error	"Neprawilno wywedena podredba! Molq wywedete q pak!"
	error "Incorrect order! Please enter it again!"
	next field podr
end if
end if #if prec.podr is NULL then


before field usl
 let str = gs1 clipped, " and"," ",gs2 clipped

after field usl
if prec.usl is NULL then
    let prec.usl = str clipped
    display by name prec.usl
		     else 
let str= str0 clipped,
	" where ",prec.usl clipped," order by", " ",
	prec.podr clipped 
#WHENEVER ERROR CONTINUE
 prepare rsanw2 from str
if status <> 0 then
        #error	"Neprawilno wywedeno uslowie! Molq wywedete go pak!"
	error "Incorrect where clause! Please enter it again!"
	next field usl
end if
end if #if prec.usl is NULL then

ON KEY(CONTROL-O)
let gstr= str0 clipped, " where ",prec.usl clipped," order by ",
	prec.podr clipped 
call sdispl(0) returning Bexec


ON KEY(ESC, CONTROL-E)
 let F10pr = true
 exit INPUT

END INPUT #INPUT by name without defaults prec.podr, prec.usl

let str = gs1 clipped, " and"," ",gs2 clipped
#let l = length(prec.usl)
if F10pr or ((prec.podr = gstr) and (prec.usl = str)) then
   let gstr = ""
   let gs1 = ""
						      else
   if prec.podr <> gstr then
    let gstr = prec.podr clipped
			else
    let gstr = "" 
   end if
   let gstr = prec.podr clipped 
   if prec.usl <> str then
    let gs1 = prec.usl clipped
			else
    let gs1 = "" 
   end if
end if
close window rob_win

end function #function grrfktobr




function ginit(vc,n)
# dopylwa globalniq string gstr s neobhodimite do n simwola
define vc, n smallint
define
i smallint

if vc = 0 then 
	let gstr ="0" 
	let vc = 1
end if
for i = vc+1 to n 
    let gstr = gstr clipped, ",0"
end for

end function #function ginit

function gsep()
#zapylwa masiwa gfldn s poletata za sortirane ot niza gstr

define i,j,l,k smallint

for i = 1 to 10 let gfldn[i] = NULL end for
let l = length(gstr)
let i = 1
let k = 1
while ((gstr[i] = " ") or (gstr[i] = ",")) and i<=l let i=i+1 end while
while i <= l
 let j = 1	
 while not((gstr[i] = " ") or (gstr[i] =",")) and i<=l
	 let gfldn[k][j] = gstr[i]
	 let i=i+1 
	 let j = j+1
 end while
 let gfldn[k] = gnfind(gfldn[k]) 
while gstr[i] <> "," and i<=l let i = i+1 end while
 let k=k+1
 let i =i+1
while ((gstr[i] = " ") or (gstr[i] = ",")) and i<=l let i=i+1 end while
end while #while i <= l

end function #function gsep

function gnfind(fldnm)
define fldnm, rstr char(50),
	i smallint

let rstr = NULL
for i = 1 to gdbind
  if gdbn[i].dbfld = fldnm then	
	let rstr = gdbn[i].dbname clipped
	exit for
  end if
end for
if rstr is not NULL then
	let rstr = " za"," ",rstr clipped
end if
return rstr

end function #gnfind


function gDESC()
#premahwa DESC ot globalniq niz gstr i zapiswa w gs1 niza za podredba   
define i, j, k smallint,
	oarr array[5] of char(10)

for i=1 to 5
 let oarr[i] = i
end for

let i = 1
let gs1 = "DESC"
let k = grelpos(i)
while k<>0
 let gstr[k,k+3] = "    "
 let gs1 = ","
 let j = grelcnt(k)
 let oarr[j+1] = oarr[j+1] clipped," ","DESC"
 let gs1 = "DESC"
 let i = k+1
 let k = grelpos(i)
end while

 let gs1 = oarr[1] clipped
for i=2 to 5
 let gs1 = gs1 clipped,", ", oarr[i] clipped
end for

call gunspace()
end function #function gDESC


function obsel(obw)
################################################################################
#sluvi za izbor na wida na sprawkata ot spisyk				       #
#				   (spisyka e w globalniq masiw obobarr)       #
# izboryt stawa kato se natiskat klawi[ite PgUp ili PgDn za dwivenie napred    #
# ili nazad; oswen towa se prihwa]at i klawi[ite strelki nadolu i nagore       #
# koito sled towa se emulirat ot INPUT, w kojto se izpylnqwa funkciqta         #
# whoden parametyr: sw - nomera po podrazbirane na wida pla]ane ot spisyka     #
# wry]a:  i - nomera na wida pla]ane ot spisyka; n - klawi[a za emulaciq       #
################################################################################
define obw smallint
define
 i, n smallint,
 wsrec array[1] of char(60)

CALL SET_COUNT(3)
let i = obw
let wsrec[1] = obobarr[obw]
let n = 0
DISPLAY ARRAY wsrec to sa_obw.*

  ON KEY(up)
   let n = FGL_KEYVAL("up")
   exit display

  ON KEY(down, tab)
   let n = FGL_KEYVAL("down") 
   exit display

  ON KEY(F3, prevpage, f27)
   if i > 1 then
     let i = i - 1
     display obobarr[i] to sa_obw.*
   end if

  ON KEY(F4, nextpage, f28)
   if i < 3 then
     let i = i + 1
     display obobarr[i] to sa_obw.*
   end if

  END DISPLAY
  return i, n
  end function #function obsel

function phsel(obw)
################################################################################
#sluvi za izbor na wida sprawka ot spisyk (spisyka e w globalniq masiw pharr)  #
# izboryt stawa kato se natiskat klawi[ite PgUp ili PgDn za dwivenie napred    #
# ili nazad; oswen towa se prihwa]at i klawi[ite strelki nadolu i nagore       #
# koito sled towa se emulirat ot INPUT, w kojto se izpylnqwa funkciqta         #
# whoden parametyr: sw - nomera po podrazbirane na wida pla]ane ot spisyka     #
# wry]a:  i - nomera na elementa ot spisyka; n - klawi[a za emulaciq           #
################################################################################
define obw smallint
define
 i, n smallint,
 wsrec array[1] of char(60)

CALL SET_COUNT(4)
let i = obw
let wsrec[1] = pharr[obw]
let n = 0
DISPLAY ARRAY wsrec to sa_ph.*

  ON KEY(up)
   let n = FGL_KEYVAL("up")
   exit display

  ON KEY(down, tab)
   let n = FGL_KEYVAL("down") 
   exit display

  ON KEY(F3, prevpage, f27)
   if i > 1 then
     let i = i - 1
     display pharr[i] to sa_ph.*
   end if

  ON KEY(F4, nextpage, f28)
   if i < 4 then
     let i = i + 1
     display pharr[i] to sa_ph.*
   end if

  END DISPLAY
  return i, n
  end function #function phsel


  function pop_config()
define
      nmspr char(76)
  define ppr array[100] of
	record
	      dime char(50),
	      sime char(50),
	      len smallint
	end record,
   i, F10pr, Bexec, F6pr, ll, ss, pind,m smallint,
   str char(400), 
    Bsave smallint
 

 let F10pr = false 
 open window pp_win at 3,3
   with form "i_fsscon"
   attributes(border)  


 display 
#"            Konfigurirane na popup-menuto             " to nadp
 "            Configuration of the popup-menu           " to nadp
attribute(reverse)

#let snmarr[1] = "Konfiguraciqta ne se zapazwa po podrazbirane"
 let snmarr[1] = "The configuration is not saved by default"
#let snmarr[2] = "Konfiguraciqta se zapazwa po podrazbirane"
 let snmarr[2] = "The configuration is saved by default"
#let snmarr[3] = "Konfiguraciqta se zapazwa po podrazbirane ob]o"
 let snmarr[3] = "The configuration is saved by default globally"

if gpr.con then #pri prawo za konfigurirane na sistemata
call snmsel(1) returning Bsave, i
end if


INPUT rdb.db, rdb.tbl WITHOUT DEFAULTS from db,tbl
ON KEY(ESC, CONTROL-E)
 let F10pr = true
 exit INPUT
END INPUT

IF F10pr then 
close window pp_win
return false
END IF

error 
#"<RET>-potwyrvdawane  <F6>-inicial. <F7>-za~istwane <Ctrl-O>-izbor <ESC>-izhod!"
"<RET>-confirm    <F6>-initial.    <F7>-clear     <Ctrl-O>-select    <ESC>-exit!"

for i = 1 to 100
  INITIALIZE ppr[i].* to  NULL
end for
for i = 1 to cind
 let ppr[i].dime = scarr[i].col
 let ppr[i].sime = scarr[i].name
 let ppr[i].len = clen[i] 
end for
let pind = cind

let F6pr = true
WHILE F6pr
let F6pr = false
 
OPTIONS INSERT KEY CONTROL-V, DELETE KEY CONTROL-T
call SET_COUNT(pind)
error pind
let F10pr = false
INPUT ARRAY ppr WITHOUT DEFAULTS from sa_scon.*

BEFORE ROW
 let ll = ARR_COUNT()
 let ss = 0
 for i = 1 to ll
  if ppr[i].len is not NULL then
   let m = length(ppr[i].sime) + 1
   let m = maxx(ppr[i].len+1,m)
     let ss = ss + m 
  end if
 end for
  display ss to suma attribute(reverse)
  

ON KEY(F6)
let F6pr = true
for i = 1 to 100
 INITIALIZE ppr[i].* to NULL
end for
  let ppr[1].dime = "faknr"
  let ppr[2].dime = "fdate"
  let ppr[3].dime = "kime"
  let ppr[4].dime = "pime"
  let ppr[5].dime = "rime"
  let ppr[1].sime = "dan. N"
  let ppr[2].sime = "data"
  let ppr[3].sime = "klient"
  let ppr[4].sime = "produkt"
  let ppr[5].sime = "razfasowka"
  let ppr[1].len = 7
  let ppr[2].len = 10
  let ppr[3].len = 20
  let ppr[4].len = 15
  let ppr[5].len = 15
  let pind = 5
  exit INPUT

ON KEY(F7)
let F6pr = true
for i = 1 to 100
 INITIALIZE ppr[i].* to NULL
end for
let pind = 0
exit INPUT

ON KEY(CONTROL-O)
let gstr= str0 clipped
call sdispl(0) returning Bexec

ON KEY(ESC,CONTROL-E)
 let F10pr = true
 exit INPUT

END INPUT #INPUT ARRAY ppr.* WITHOUT DEFAULTS from sa_scon

END WHILE #WHILE F6pr

close window pp_win
if F10pr then RETURN false end if
let ll = ARR_COUNT()
INITIALIZE gs1, gs2, gstr to NULL
for i = 1 to ll
 if i = 1 then
  let gs1 = ppr[1].dime
  let gs2 = ppr[1].sime
  let gstr = ppr[1].len
	  else
  let gs1 = gs1 clipped, "|",ppr[i].dime
  let gs2 = gs2 clipped,"|",ppr[i].sime
  let gstr = gstr clipped,"|",ppr[i].len
 end if
end for

let gfsel_col = gs1 clipped
let gfsel_nmb = gstr clipped
let gfsel_nm = gs2 clipped
if Bsave = 2 then
 call cfg_save(gsstr, gostr,gnmstr)
end if
if Bsave = 3 then
 update sys set(fsel_colstr, fsel_nmbstr, fsel_nmstr) = 
               (gfsel_col, gfsel_nmb, gfsel_nm)
end if

RETURN true

end function #function pop_config
  

FUNCTION pop_select(sfl)
define sfl smallint #flag dali da tyrsi zapisa
define fcstr, fncstr, fordstr char(780),
        F10pr smallint,
	i,j, stat smallint


  INITIALIZE fcstr, fncstr, fordstr to NULL

  open window find_win at 4,10 
   with form "i_fssel"
   attribute(border,form line 1) 


  for i = 1 to cind
   INITIALIZE scvarr[i].val to NULL
  end for
  call SET_COUNT(cind)
  let F10pr = false
  INPUT ARRAY scvarr WITHOUT DEFAULTS from sa_cv.*

   ON KEY(ESC,CONTROL-E)
  	let F10pr = true
	exit INPUT

   ON KEY(ACCEPT)
    let fcstr = "1=1"
    for i=1 to cind
	if scvarr[i].val is not NULL then
	  let gs2 = scarr[i].col clipped
	  let gstr = scvarr[i].val      
	  call trnsf_op()
	  let fcstr = fcstr clipped," and ",gstr clipped
	end if
    end for
	  let gstr = "select ",orcstr clipped,", rowid,",cllstr clipped,
	  " from ",rdb.tbl clipped,
	  " where ",fcstr clipped
	  call gmatch_ext()
        WHENEVER ERROR CONTINUE
	prepare test_anw from gstr
	let stat = status
	declare cctest cursor with hold for test_anw
	if stat = 0 then
	   open cctest 
	   fetch cctest into fvrec.*
	   let stat = status
	   if stat = NOTFOUND then
		if sfl = 1 then
		error "Ne sa namereni nikakwi zapisi po tezi kriterii!"
		continue input
			   else
		let stat = 0
		end if
	   end if
	end if
	call when_error()
	if stat <> 0 then
		error "Gre[ka pri zadawane na kriteriite!"
		continue INPUT
	end if
	exit INPUT
  
    END INPUT#INPUT ARRAY scvarr WITHOUT DEFAULTS from sa_cv.*
	
    if F10pr then
	INITIALIZE gstr, gs1, gs2 to NULL
	close window find_win
	RETURN false
    end if

  for i = 1 to cind
   INITIALIZE scvarr[i].val to NULL
  end for
  call SET_COUNT(cind)
  let F10pr = false
  INPUT ARRAY scvarr WITHOUT DEFAULTS from sa_ncv.*

   ON KEY(ESC,CONTROL-E)
  	let F10pr = true
	exit INPUT

   ON KEY(ACCEPT)
    let fncstr = "1<>1"
    for i=1 to cind
	if scvarr[i].val is not NULL then
	  let gs2 = scarr[i].col clipped
	  let gstr = scvarr[i].val      
	  call trnsf_op()
	  let fncstr = fncstr clipped," or ",gstr clipped
	end if
    end for
	let gstr = "select ",orcstr clipped,", rowid,",cllstr clipped,
	  " from ",rdb.tbl clipped,
	  " where ",fcstr clipped," and not(",fncstr clipped,")" 
	call gmatch_ext()
        WHENEVER ERROR CONTINUE
	prepare test_anw1 from gstr
	declare cctest1 cursor with hold for test_anw1
	let stat = status
	if stat = 0 then
	   open cctest1 
	   fetch cctest1 into fvrec.*
	   let stat = status
	   if stat = NOTFOUND then
		if sfl = 1 then
		error "Ne sa namereni nikakwi fakturi po tezi kriterii!"
		continue input
			   else
		let stat = 0
		end if
	   end if
	end if
	call when_error()
	if stat <> 0 then
		#error "Gre[ka pri zadawane na kriteriite!"
		error "Error by the setting of criteria!"
		continue INPUT
	end if
	exit INPUT
  
    END INPUT#INPUT ARRAY scvarr WITHOUT DEFAULTS from sa_cv.*
  
    if F10pr then
	INITIALIZE gstr, gs1, gs2 to NULL
	close window find_win
	RETURN false
    end if
  
     let fordstr = NULL
     INPUT fordstr WITHOUT DEFAULTS from podr 

      ON KEY(ACCEPT)
	call get_fldbuf(podr) returning fordstr 
	if fordstr is null then exit input end if
	let gstr = fordstr
	call gadd(nord+1)
        let fordstr = gstr clipped
	let gstr = "select ",orcstr clipped,", rowid,",cllstr clipped,
	  " from ",rdb.tbl clipped,
	  " where ",fcstr clipped," and ",fncstr clipped,
	  " order by ",fordstr clipped
        WHENEVER ERROR CONTINUE
	prepare test_anw2 from gstr
	call when_error()
	if status <> 0 then
		error "Error by the setting of order!"
		#error "Gre[ka pri zadawane na podredbata!"
		continue INPUT
	end if
	exit INPUT

	AFTER INPUT
	 if FGL_LASTKEY() = FGL_KEYVAL("down") or
	  FGL_LASTKEY() = FGL_KEYVAL("right") or
	  FGL_LASTKEY() = FGL_KEYVAL("left") or
	  FGL_LASTKEY() = FGL_KEYVAL("tab") or
		FGL_LASTKEY() = FGL_KEYVAL("up") then
	#error "Natisnete <RET> ili <ESC> za izlizane ot poleto!" 
	error "Press <RET> or <ESC> for exit from the filesd!"
	continue INPUT
	 end if
	
      ON KEY(ESC, CONTROL-E)
     let F10pr = true
     exit input
     END INPUT

    if F10pr then
	INITIALIZE gstr, gs1, gs2 to NULL
	close window find_win
	RETURN false
    end if
   

   #let obobarr[1] = "Prigotwqne na sprawkata"
   let obobarr[1] = "Starting the report"
   #let obobarr[2] = "wqne na obob]enie na sprawkata"
   let obobarr[2] = "Starting of the totals report"
   #let obobarr[3] = "Prigotwqne na sprawkata i na obob]enieto i"
   let obobarr[3] = "Starting of the report and the totals report"
   call obsel(1) returning i, j
   if i = 1 or i=3 then let gBspr = true 
		   else let gBspr = false
   end if
   if i = 2 or i=3 then let gBobspr = true 
		   else let gBobspr = false
   end if

    if gpr.con then 
	call grpby_pr() 
    end if

    let gstr = fcstr
    call gmatch_ext()
    let fcstr = gstr clipped 
    let gstr = fncstr
    call gmatch_ext()
    let fncstr = gstr clipped 
    let gs1 = fcstr
    let gs2 = fncstr
    let gstr = fordstr clipped 

close window find_win
RETURN true

END FUNCTION #FUNCTION pop_select(sfl)

function gchg_number()
#smenq w niza gstr poqwite na ~isla sys syotwetnite im poleta ot scarr
define n smallint

define l,l1, k,b,e,i,s,ind smallint

if gstr is null then return end if
 let i = 1
 let ind = 1
while true
 let l= length(gstr)
 while i <= l and not is_digit(gstr[i]) 
  let i = i + 1
 end while
 if i>l then exit while end if
 let b = i
 while i <= l and is_digit(gstr[i]) 
  let i = i + 1
 end while
 let e = i-1
 let s = gstr[b,e]
 let gs1 = scarr[s].col
 let k = length(gs1) - (e-b+1) 
 let l=length(gstr)
 if e+1 <= l then
 let gstr[b,l+k] = gs1 clipped, gstr[e+1,l] clipped 
	     else
 let gstr[b,l+k] = gs1 clipped
 end if
 let i = e+k+1
end while #while true

end function #function gchg_number 

function check_ob(castr)
define
 castr char(100)

#za fakturi ne se prawi obob]enie
if castr = "faknr" or castr = "faktura" then return false
					else return true
end if

end function  #function check_ob(castr)





function snmsel(sw)
################################################################################
#sluvi za izbor dali da se zapiswa zadadenata konfiguraciq po podrazbirane     #
# izboryt stawa kato se natiskat klawi[ite PgUp ili PgDn za dwivenie napred    #
# ili nazad; oswen towa se prihwa]at i klawi[ite strelki nadolu i nagore       #
# koito sled towa se emulirat ot INPUT, w kojto se izpylnqwa funkciqta         #
# whoden parametyr: sw - nomera po podrazbirane na wida sdelka ot spisyka      #
# wry]a:  i - nomera na wida sdelka ot spisyka; n - klawi[a za emulaciq        #
################################################################################

define sw smallint
define
 i, n smallint,
 wsrec array[1] of char(60)

CALL SET_COUNT(3)
let i = sw
let wsrec[1] = snmarr[sw]
let n = 0
DISPLAY ARRAY wsrec to sa_snm.*

  ON KEY(up)
   let n = FGL_KEYVAL("up")
   exit display

  ON KEY(down, tab)
   let n = FGL_KEYVAL("down") 
   exit display

  ON KEY(F3, prevpage, f27)
   if i > 1 then
     let i = i - 1
     display snmarr[i] to sa_snm.*
   end if

  ON KEY(F4, nextpage, f28)
   if i < 3 then
     let i = i + 1
     display snmarr[i] to sa_snm.*
   end if

  END DISPLAY
  return i, n
  end function #function  snmsel

################################################################################
#									       #
# 			R E P O R T - B U I L D E R		       	       #
#									       #
################################################################################

function sspr(obob_fl,grp_fl,spr_name) 
#
#obob_fl - flag dali ]e se prawi obob]enie 
#grp_fl - flag dali ]e se prawqt grupiraniq- ako grp_fl = 1 -> obob_fl = 1 
#spr_name - ime na sprawkata
#
define obob_fl, grp_fl  smallint
define spr_name char(100)
define 
	cstr, ncstr, ordstr char(280),
	Bfirst, ifro, while_fl,i smallint
 

WHENEVER ERROR CONTINUE

if gfsspr_jst is NULL then call gjst_init() end if
if gfsspr_div is NULL then call gdiv_init() end if
if gfsspr_jst[1] <> "R" and gfsspr_jst[1] <> "L" then call gjst_init() end if

let nord = 5 #maksimalen broj na kriteriite za podredba - wv. definiciite
call clen_tr()

#polzwane na kriteriite za izbor zadadeni predwaritelno ot 
#sel_popup 
let cstr = gs1 clipped
let ncstr = gs2 clipped
let ordstr = gstr clipped
#if cstr is NULL and ncstr is NULL then

if gBobspr then
if not sprob_fl then
 CREATE TEMP TABLE sprtbl
 (
  rednr serial,
  red char(300)
 )
 let sprob_fl =1
		else
 delete from sprtbl
end if
end if #if gBobspr then

call gsep() #zapylwane na masiwa gfldn s poletata za sortirane ot gstr

let gs1 = ","
call gcnt() returning ncnt #namira broq na powtoreniqta na "," w gstr 
call gDESC() #premahwa ot gstr niza za DESC i wry]a w gs1 podredbata  
if gstr is not NULL then let ncnt = ncnt + 1 end if
call ginit(ncnt,nord) #dopylwa niza gstr s neobhodimite do nord poleta 

let str = "select ",gstr clipped,", rowid,",cllstr clipped,
	  " from ",rdb1.tbl clipped,
	  " where 1=1 and ",cstr clipped," and ",ncstr clipped,
	  " order by ",gs1 clipped

  prepare stanw from str
  declare ccf cursor for stanw

  let tmpf = GetTempFile()
  START REPORT ss to tmpf
  START REPORT sspr_rpt to tmpf
   #error " Obrabotka na danni! Molq po~akajte! " #at 11,20 attribute(reverse)
   error " Data processing! Please wait! " #at 11,20 attribute(reverse)

if obob_fl then
   for i = 1 to ncnt
	let  ordfl[i] = 0
	let  ordcnt[i] = 0
	call ss_rinit(i) #inicializira rrsd[i]
   end for
	call ss_obinit() #inicializira orvsum 
end if #if obob_fl then

 for i = 1 to 20
   let pa_spop[i].line = null
 end for

 INITIALIZE pvarr to NULL

 let Bfirst  = true
 FOREACH ccf into fvrec.*	
		 	
 call val2_trnsf(1)

 if pwtr.pwtfld[1] is not NULL then #ako ]e se obrabotwat powtoreniq
    if not pwtobr() then #pri powtoreniq zanulqwane na poletata 
      for i=1 to 110 
 	let pvarr[i].val = varr[i].val #zapazwane na predi[nite stojnosti
      end for
    end if
 end if


 if Bfirst then
	for i = 1 to ncnt let pordval[i] = ordval[i] end for
	let Bfirst = false
 end if

IF obob_fl then
  for i = 1 to ncnt 
  if not EQ(ordval[i], pordval[i]) then
      let ordfl[i] = true #pri nerawenstwo s predi[nata stojnost se wdiga flaga
			       else
	if i = 1 then
	let ordfl[i] = false
		    else
	let ordfl[i] = ordfl[i-1] #ako e wdignat flaga za predi[no niwo se wdiga
				  #i za towa niwo
	end if
	if not ordfl[i] then let ordcnt[i] = ordcnt[i] + 1 end if
  end if
  end for
END IF #IF obob_fl then

#poema globalnata promenliwa pa_spop[1].line
  OUTPUT to REPORT sspr_rpt(0,spr_name,obob_fl,grp_fl)

IF obob_fl THEN
  for i = 1 to ncnt
   let pordval[i] = ordval[i] #zapazwa predi[nite stojnosti
  end for

 for i = 1 to ncnt	#inizializaciq na rrsd ili natrupwane w rrsd 
   if ordfl[i] then
   call ss_rinit(i) #inicializira masiwa za natrupwane rrsd[i]
#pribawq kym stojnostite na rrsd[i] nowite stojnosti ot rrfr i rrop 
  call ss_rcom(i) 
        let ordfl[i] = false
	let ordcnt[i] = 1
	       else
#pribawq kym stojnostite na rrsd[i] nowite stojnosti ot rrfr i rrop 
  call ss_rcom(i) 
   end if
 end for

call ss_obcom()
END IF #IF obob_fl THEN
END FOREACH #FOREACH ccf into fvrec.*	

 OUTPUT to REPORT sspr_rpt(1,spr_name,obob_fl,grp_fl)
 FINISH REPORT sspr_rpt 
 #FINISH REPORT ss 
 #display "" at 11,1
IF gBspr THEN
 call rptview(tmpf,spr_name)  
 call DeleteFile(tmpf)
END IF

if gBobspr then #pri izgotwqne na sprawka za obob]eniqta
  let tmpf = GetTempFile()
  START REPORT sspob_rpt to tmpf
  declare sssprcc cursor for
    select red, rednr from sprtbl
	order by rednr
  FOREACH sssprcc INTO gstr1
    OUTPUT TO REPORT sspob_rpt(spr_name)
  END FOREACH
FINISH REPORT sspob_rpt
 call rptview(tmpf,"Obob]ena sprawka: Wedomost 12 - wytr. pazar") 
end if #if gBobspr

call when_error()

INITIALIZE gfsspr_div, gfsspr_jst, gfsspr_sgn, gfsspr_pwt  to  NULL
		   
end function #function sspr 


REPORT sspr_rpt(lrow_fl,snm,obfl,grpfl)

################################################################################
#  dejstwie:                                                                   #
#   izpe~atwa podgotwenata sprawka 				       	       #
#                                                                              #
################################################################################
define
	 lrow_fl smallint, #flag dali e dostignat posleden red
	 snm char(100),
         obfl, grpfl smallint
define
i, i1, j, j1, l, l1,  m, k, vk, gi smallint,
	 grpfind, grpobind, grpvind smallint,
	 Bnnull smallint, vrazdel char(1),
	 tmpf char(30) #fajl wyw kojto se paza PAGE HEADER


     OUTPUT
       #PAGE LENGTH 66 
       LEFT MARGIN 1 
       RIGHT MARGIN 1 
       TOP MARGIN 1
       BOTTOM MARGIN 3

    FORMAT


 FIRST PAGE HEADER
	print ASCII(15)
	let lll = clen1[cind] + clen[cind]+1 #[iro~ina na sprawkata
	#inicializaciq na promenliwite
	let gvdss[1].var = "PAGENO" 
	let gvdss[1].val = PAGENO
  	let gvdss[1].just = "L" 
	let gvdss[2].var = "TODAY" 
	let gvdss[2].val = TODAY
	let gvdss[2].just = "L" 
	let gvdss[3].var = "" 
  	let gpgh_fl = 1 #FIRST PAGE HEADER - 
	let gstr1 = gs2 clipped
	let gs2 = null


 PAGE HEADER
	let gpgh_fl = 2 #PAGE HEADER - obrabotwa se ot EVERY ROW -
			#zaradi promenliw broj redowe
	let gvdss[1].val = PAGENO
	let gstr1 = gs2 clipped
	let gs2 = null


 ON EVERY ROW

 #PAGE HEADER
 if gpgh_fl  = 1 or gpgh_fl = 2 then #ako trqbwa da se obrabotwa PAGE HEADER
 if gphfl = 1 then #ako se prawi awtomati~en PAGE HEADER
   call apg_head(snm) #awtomati~no zadawane na glawata na sprawkata
   print gs1
   print gs2
   print gs3
   print gs4
	     else #pri obrabotka na wywedeni PAGE HEADER
   INITIALIZE gstr to NULL
   let ggind = 1 #na~alo na obhovdaneto
   while gget_nxtg(snm,0) #obhovdane na redowete na PAGE HEADER
     print gs1
   end while
 end if#if gphfl = 1 then #ako se prawi awtomati~en PAGE HEADER
  if gpgh_fl = 2 then #ako e samo PAGE HEADER
    print gstr1
  end if
  let gpgh_fl = 0
 end if#if gpgh_fl then #ako trqbwa da se obrabotwa PAGE HEADER

#IZPE—ETWANE NA OBOB]ENIQTA - AFTER GROUP OF
IF obfl then
  for i = ncnt to 1 step -1 #ot naj-wytre[noto niwo po wsi~ki obob]eniq
    #ako ima izmenenie i sa obrabotwani powe~e ot 1
    if (lrow_fl = 0 and 
	  ((gBspr and ordfl[i] and ordcnt[i] > 1) or
	  (gBobspr and ordfl[i]))) or
       (lrow_fl = 1 and 
	   ((gBspr and ordcnt[i] > 1) or gBobspr)) then

	INITIALIZE gstr1 to NULL
	let gstr1[1] = ""
	let gstr1[2+(i-1)*3,lll] = 
	     " Total ", gfldn[i] clipped," ",pordval[i] clipped,":"
	for j = 1 to obind
	  let gs1 = rrsd[i].obflds[j]
	  let vk = obarr[j] 
	  let l1 = clen[vk]+1
	  let l = length(gs1)
	  #prirawnqwane w dqsno
	  let i1 = l1-l 
	  for k = 1 to i1
	   let gs1 = " ",gs1 clipped
	  end for
	 let l = clen1[vk]
	 let gstr1[l,l+l1] = gs1 clipped
	end for
	let gstr1[lll] = " "

if gBspr and (lrow_fl = 1 or (lrow_fl = 0 and ordfl[i] and ordcnt[i] > 1)) then
	let gs2 = gstr1
	print gs2  clipped
end if

if gBobspr and (lrow_fl = 1 or (lrow_fl = 0 and ordfl[i])) then
        insert into sprtbl(red) values(gstr1)
end if

IF grpfl THEN
	 let grpvind = get_vgrp(i) #wry]a maks. broj na stojnosti w grupa
	 NEED grpvind lines #da pobere wsi~ki obob]eniq na edna stranica
			#grp_isn(i,j) #pokazwa dali ima o]e stojnosti na grupi 
	 let j = 1
	 WHILE (j<grpvind) #obhovdane na stojnostite na grupite
	 INITIALIZE gstr1 to NULL
	 let gstr1 = "|"
	 for gi = 1 to grpind #obhovdane na grupite
		let grpfind = get_ffind(gi)
		let grpobind = get_obfind(gi)
	  for k = 1 to grpfind #obhovdane na poletata na grupata
	  let gs1 = rrsd[i].grparr[gi].grpval[j].grpfld[k] clipped
	  let vk = grparr[gi].grpfld[k]
	  let l1 = clen[vk]+1
	  let l = length(gs1)
	  #prirawnqwane w dqsno
	  let i1 = l1-l 
	  for m = 1 to i1
	   let gs1 = " ",gs1 clipped
	  end for #for k = 1 to grpfind #obhovdane na poletata na grupata
	 let l = clen1[vk]
	 let gstr1[l,l+l1] = gs1 clipped
	  end for
	  for k = 1 to grpobind #obhovdadne na poletata na obob]eniqta
	  let gs1 = rrsd[i].grparr[gi].grpval[j].grpob[k] clipped
	  let vk = grparr[gi].grpob[k]
	  let l1 = clen[vk]+1
	  let l = length(gs1)
	  #prirawnqwane w dqsno
	  let i1 = l1-l 
	  for m = 1 to i1
	   let gs1 = " ",gs1 clipped
	  end for #for k = 1 to grpobind #obhovdadne na poletata na obob]eniqta
	 let l = clen1[vk]
	 let gstr1[l,l+l1] = gs1 clipped
	  end for
	 end for #for gi = 1 to grpind
	  let gstr1[lll] = "|"
if gBspr and (lrow_fl = 1 or (lrow_fl = 0 and ordfl[i] and ordcnt[i] > 1)) then
	let gs2 = gstr1
	print gs2  clipped
end if

if gBobspr and (lrow_fl =1 or (lrow_fl = 0 and ordfl[i])) then
        insert into sprtbl(red) values(gstr1)
end if
	 let j = j+1
	 #let Bnnull = grp_isn(i,j) #pokazwa dali ima o]e stojnosti za grupi 
	 END WHILE #WHILE (j<grpfdim) and Bnnull
END IF #IF grpfl THEN

end if #if (lrow_fl = 0 and ....
	 INITIALIZE gs2 to NULL
	 let gs2[1] = "|"
	 let gs2[lll] = "|"
if gpgh_fl = 0 and gBspr and (lrow_fl = 1 or (lrow_fl = 0 and ordfl[i])) then
	print gs2  clipped
end if

if gBobspr and (lrow_fl = 1 or (lrow_fl = 0 and ordfl[i])) then
        insert into sprtbl(red) values(gstr1)
end if

  end for #for i = ncnt to 1 step -1 #ot naj-wytre[noto niwo po wsi~ki obob]eniq
END IF #IF obfl then


#NA WSEKI RED - ON EVERY ROW
if gpgh_fl = 0 and not lrow_fl then #ako ne e posleden red
INITIALIZE gstr1 to NULL
let gstr1[1] = "|"
for i=1 to cind
 let vrazdel = gfsspr_div[1+(i-1)*2]
 let gs1 = varr[i].val clipped 
 let j = length(gs1)
 let l = clen[i]
 if l = 0 then let l = 1 end if
 if j > clen[i] then let gs1 = gs1[1,l], vrazdel #"|" 
 end if
if gfsspr_jst[1+(i-1)*2] = "R" then
  #prirawnqwane w dqsno
  let l = clen[i]-j
  for k = 1 to l
   let gs1 = " ",gs1 clipped
  end for
end if #if gfsspr_jst[i+(i-1)*2] = "R" then
  let l = clen[i]+1
  if i < cind then
   let gs1[l] = vrazdel #"|"
	      else
   let gs1[l] = "|"
  end if
  let j = clen1[i]
  let gstr1[1+j,j+l+1] = gs1 clipped
end for #for i=1 to cind

let gs2 = gstr1 clipped
if gBspr and gpgh_fl = 0 then
 print gs2 clipped
end if
end if #if gpgh_fl = 0 and not lrow_fl then #ako ne e posleden red


#POSLEDEN RED -  ON LAST ROW
if lrow_fl then #ako e wdignat flaga za posleden red

#globalni sumi

IF glrfl = 1 then #ako se prawi awtomati~en LAST ROW

 IF obfl then #ako se prawqt obob]eniq
	call alrow_tot() #wry]a w gstr reda za obob]enie

if gBspr then
	print gstr  clipped
end if

if gBobspr then
        insert into sprtbl(red) values(gstr)
end if

IF grpfl THEN
	 let grpvind = get_vgrp1() #wry]a maks. broj na stojnosti w grupa
	 NEED grpvind lines #da pobere wsi~ki obob]eniq na edna stranica
			#grp_isn(i,j) #pokazwa dali ima o]e stojnosti na grupi 
	 let j = 1
	 WHILE (j<grpvind) #obhovdane na stojnostite na grupite
	 call alrow_grp(j) #wry]a w gstr reda s j-tata grupa

if gBspr then
	print gstr  clipped
end if

if gBobspr then
        insert into sprtbl(red) values(gstr)
end if
	 let j = j+1
	 #let Bnnull = grp_isn1(j) #pokazwa dali ima o]e grupi 
	 end WHILE #WHILE (j<grpfdim) and Bnnull
END IF #IF grpfl THEN

	 INITIALIZE gstr to NULL
	 let gstr[1] = "|"
	 let gstr[lll] = "|"
if gBspr then
	print gstr  clipped
end if

if gBobspr then
        insert into sprtbl(red) values(gstr)
end if
	 print gstr clipped
END IF#IF obfl then

call alrow_line(obfl) #wry]a w gstr poslednata liniq
if gBspr then
	print gstr  clipped
end if

if gBobspr then
        insert into sprtbl(red) values(gstr)
end if

 else #if glrfl = 1 then #ako se prawi awtomati~en LAST ROW

   INITIALIZE gstr to NULL
   let ggind = 1 #na~alo na obhovdaneto
   WHILE gget_nxtg(snm,1) #obhovdane na redowete na LAST ROW 
     CASE gs1
      WHEN "include auto last line"
	call alrow_line(obfl) #wry]a w gstr poslednata liniq
	if gBspr then
		print gstr clipped
	end if
	if gBobspr then
		insert into sprtbl(red) values(gstr)
	end if
		

      WHEN "include auto totals"

 IF obfl then #ako se prawqt obob]eniq
	call alrow_tot() #wry]a w gstr reda za obob]enie

if gBspr then
	print gstr  clipped
end if

if gBobspr then
        insert into sprtbl(red) values(gstr)
end if

IF grpfl THEN
	 let grpvind = get_vgrp1() #wry]a maks. broj na stojnosti w grupa
	 NEED grpvind lines #da pobere wsi~ki obob]eniq na edna stranica
			#grp_isn(i,j) #pokazwa dali ima o]e stojnosti na grupi 
	 let j = 1
	 WHILE (j<grpvind) #obhovdane na stojnostite na grupite
	 call alrow_grp(j) #wry]a w gstr reda s j-tata grupa

if gBspr then
	print gstr  clipped
end if

if gBobspr then
        insert into sprtbl(red) values(gstr)
end if
	 let j = j+1
	 #let Bnnull = grp_isn1(j) #pokazwa dali ima o]e grupi 
	 end WHILE #WHILE (j<grpfdim) and Bnnull
END IF #IF grpfl THEN

	 INITIALIZE gstr to NULL
	 let gstr[1] = "|"
	 let gstr[lll] = "|"
if gBspr then
	print gstr  clipped
end if

if gBobspr then
        insert into sprtbl(red) values(gstr)
end if
END IF#IF obfl then

 		  
     OTHERWISE #case gs1
if gBspr then
	print gs1  clipped
end if

if gBobspr then
        insert into sprtbl(red) values(gs1)
end if

END CASE
   
   END WHILE #WHILE gget_nxtg(snm,1) #obhovdane na redowete na LAST ROW 
   
END IF#if glrfl = 1 then #ako se prawi awtomati~en LAST ROW

END IF #if lrow_fl then #ako e wdignat flaga za posleden red


END REPORT



FUNCTION ss_rinit(j)
###############################################################################
#inicializira masiwa rrsd[j]						      #
###############################################################################

define j smallint
define i,k,l smallint

 for i = 1 to obdim
  let rrsd[j].obflds[i] = 0 
 end for
 for i = 1 to grpdim
  for k = 1 to grpvdim
   for l = 1 to grpfdim
   let rrsd[j].grparr[i].grpval[k].grpfld[l] = null
   end for
  for l = 1 to grpobdim
   let rrsd[j].grparr[i].grpval[k].grpob[l] = 0
  end for
 end for#for i = 1 to grpdim
 end for #for i = 1 to grpvdim

end function #function ss_rinit


FUNCTION ss_rcom(ind)
###############################################################################
#pribawq kym syotwetnite elementi na zapisa rrsd[ind] stojnostite na          #
#masiwa varr								      #	
###############################################################################


define ind smallint
define i,i1,j,k,l,m smallint
define Brazl smallint

let i = 1
WHILE i < obdim and obarr[i] is not NULL
 let k = obarr[i]
 let rrsd[ind].obflds[i] = add_null1(rrsd[ind].obflds[i],varr[k].val)     
 let i = i+1
END WHILE 

let i = 1
WHILE i < grpdim and grparr[i].grpfld[1] is not NULL #obhovdane na grupite
let grpfind = get_ffind(i)
let grpobind = get_obfind(i)
let Brazl = get_diff(ind,i,1)
let j = 1
while (j <= grpvdim) and Brazl
 let j = j+1
 let Brazl = get_diff(ind,i,j)
end while #while (j <= grpvdim) and Brazl
if j > grpvdim then
  #error "Ne mogat da se obrabotwat powe~e ot ",grpvdim," obob]eni stojnosti!"
  error "It is not possible to process more than ",grpvdim," totals!"
  sleep 5
	       else
  if rrsd[ind].grparr[i].grpval[j].grpfld[1] is NULL then
	for k = 1 to grpfind
	  let m = grparr[i].grpfld[k]
	  let rrsd[ind].grparr[i].grpval[j].grpfld[k] = varr[m].val
	end for
	for k = 1 to grpobind
  	  let m = grparr[i].grpob[k] 
	  let rrsd[ind].grparr[i].grpval[j].grpob[k] = varr[m].val
	end for
					   else
	for k = 1 to grpobind
  	  let m = grparr[i].grpob[k] 
	  let rrsd[ind].grparr[i].grpval[j].grpob[k] = 
    	      add_null1(rrsd[ind].grparr[i].grpval[j].grpob[k] , varr[m].val)
	end for
  end if #if rrsd[ind].grparr[j].grpfld[1] is NULL then
end if #if j > grpvdim then
let i = i + 1
END WHILE#WHILE i < grpdim and grparr[i].grpfld[1] is not NULL

END FUNCTION #FUNCTION ss_rcom


function ss_obinit()
###############################################################################
#inicializira masiwa obrvsum						      #
###############################################################################
define i,j,k smallint

 for i = 1 to obdim
  let obrvsum.obflds[i] = 0 
 end for
 for i = 1 to grpdim
 for j = 1 to grpvdim
  for k = 1 to grpfdim
   let obrvsum.grparr[i].grpval[j].grpfld[k] = null
  end for
  for k = 1 to grpobdim
   let obrvsum.grparr[i].grpval[j].grpob[k] = 0
  end for
 end for #for j = 1 to grpvdim
 end for#for i = 1 to grpdim
end function # function ss_obinit


FUNCTION ss_obcom()
#
#natrupwa obob]eniq w masiwa obrvsum
#

define ind smallint
define i,j,k,l,m smallint
define Brazl smallint

let i = 1
WHILE i < obdim and obarr[i] is not NULL
 let k = obarr[i]
 let obrvsum.obflds[i] = add_null1(obrvsum.obflds[i],varr[k].val)     
 let i = i+1
END WHILE 

let i = 1
WHILE i < grpdim and grparr[i].grpfld[1] is not NULL
let grpfind=get_ffind(i)#namira broq na poletata po koito ]e se prawi obob]enie
let grpobind = get_obfind(i)#namira broq na poletata koito ]e se grupirat
let Brazl = get_diff1(i,1)
let j = 1
while (j <= grpvdim) and Brazl
 let j = j+1
 let Brazl = get_diff1(i,j)
end while #while (j <= grpvdim) and Brazl
if j > grpvdim then
  #error "Ne mogat da se obrabotwat powe~e ot ",grpvdim," obob]eni stojnosti!"
  error "It is not possible to process more than ",grpvdim," totals!"
  sleep 5
	       else
  if obrvsum.grparr[i].grpval[j].grpfld[1] is NULL then
	for k = 1 to grpfind
	  let m = grparr[i].grpfld[k]
	  let obrvsum.grparr[i].grpval[j].grpfld[k] = varr[m].val
	end for
	for k = 1 to grpobind
  	  let m = grparr[i].grpob[k] 
	  let obrvsum.grparr[i].grpval[j].grpob[k] = varr[m].val
	end for
					   else
	for k = 1 to grpobind
  	  let m = grparr[i].grpob[k] 
	  let obrvsum.grparr[i].grpval[j].grpob[k] = 
		add_null1(obrvsum.grparr[i].grpval[j].grpob[k], varr[m].val)
	end for
  end if #if obrvsum.grparr[j].grpfld[1] is NULL then
end if #if j > grpvdim then
let i = i + 1
END WHILE#WHILE i < grpdim and grparr[i].grpfld[1] is not NULL

END FUNCTION #FUNCTION ss_obcom


function spra_init(snm)
define snm char(76)
define i,j,k,l smallint


let scfdim = 51
for i = 1 to scfdim
 if i<=cind then
 INITIALIZE scfarr[i].sign to NULL
 let scfarr[i].col = scarr[i].col
 let scfarr[i].name = scarr[i].name
 let scfarr[i].div = "|" 
 let scfarr[i].just = "L" 
 let scfarr[i].powt = "" 
	   else
 INITIALIZE scfarr[i].* to NULL
 end if
end for

let grpdim = 7
let grpfdim = 10
let grpobdim = 5
let grpvdim = 20
for i = 1 to grpdim
  INITIALIZE grparr[i].* to NULL
end for

let obdim = 31
for i = 1 to obdim
  INITIALIZE obarr[i] to NULL
end for

let pwtfdim = 5
let pwtndim = 50
INITIALIZE pwtr.* to NULL

if gfsspr_jst is NULL then
   select sspr_div, sspr_jst,  sspr_sgn,  sspr_pwt, phop, lrop  
	 into gfsspr_div, gfsspr_jst,gfsspr_sgn,gfsspr_pwt,gphfl, glrfl
	 from rfsspr
	 where sname = snm
end if

if gphfl is null or gphfl = 0 then let gphfl = 1 end if #awtomati~en PAGE HEADER

if glrfl is null or glrfl = 0 then let glrfl = 1 end if #awtomati~en LAST ROW 

  let gstr = gfsspr_div
  let l = length(gstr)
  let i = 1
  let j = 1
  while i <=l and gstr[i] = " "
   let i = i+1
  end while
  while true
  if i > l then exit while end if
  let k = 1
  while i <=l and gstr[i] <> "|"
   let scfarr[j].div = gstr[i]
   let k = k +1
   let i = i+1
  end while
  let i=i+1
  let j = j+1
  end while #while true

  let gstr = gfsspr_jst
  let l = length(gstr)
  let i = 1
  let j = 1
  while true
  while i <=l and gstr[i] = " "
   let i = i+1
  end while
  if i > l then exit while end if
  let k = 1
  while i <=l and gstr[i] <> "|"
   let scfarr[j].just = gstr[i]
   let k = k +1
   let i = i+1
  end while
  let i=i+1
  let j = j+1
  end while #while true
{
if gfsspr_jst is not NULL then
   for i=1 to 2*cind step 2
     let scfarr[(i+1)/2].just = gfsspr_jst[i]
   end for
end if 
}

  let gstr = gfsspr_sgn
  let l = length(gstr)
  let i = 1
  let j = 1
  while true
  while i <=l and gstr[i] = " "
   let i = i+1
  end while
  if i > l then exit while end if
  let k = 1
  while i <=l and gstr[i] <> "|"
   let scfarr[j].sign[k] = gstr[i]
   let k = k +1
   let i = i+1
  end while
  let i=i+1
  let j = j+1
  end while #while true

  let gstr = gfsspr_pwt
  let l = length(gstr)
  let i = 1
  let j = 1
  while true
  while i <=l and gstr[i] = " "
   let i = i+1
  end while
  if i > l then exit while end if
  let k = 1
  while i <=l and gstr[i] <> "|"
   let scfarr[j].powt[k] = gstr[i]
   let k = k +1
   let i = i+1
  end while
  let i=i+1
  let j = j+1
  end while #while true


end function #function spra_init()


function spra_config(sstr,ostr,snnm)
#
#wywevda informaciqta za kolonite po koito ]e se prawqt obob]eniq
#i grupirane, kakto i justification i koloni, po koito
#nqma da se prawqt powtoreniq
#
DEFINE sstr char(500), ostr char(30)
DEFINE snnm char(76)
define
   F10pr smallint,
   curr_pa, curr_sa, j smallint
   

options INSERT KEY f60, DELETE KEY f61
open window sspr_win at 5,6
  with form "i_fsspr"
  attributes(form line 1, border)

#let gstr = "Konfigurirane na sprawkata"
let gstr = "Configuration of the report"
call gnm_center(66)
display gstr to nadp attribute(reverse)

let F10pr = false
if ss_nmspr is null or ss_nmspr = " " then
let nnmspr = snnm
				      else
let nnmspr = ss_nmspr
end if
INPUT nnmspr WITHOUT DEFAULTS from sname
ON KEY(ESC, CONTROL-E)
 let F10pr = true
 exit INPUT
END INPUT

IF F10pr then 
close window sspr_win
return false
END IF


let ss_nmspr = nnmspr
error 
#"<F1>-pomo]  <F2>-zapazawane <F5>-PgHeader <F6>-PgTrail <RET>-potw. <ESC>-izhod"
" <F1>-help   <F2>-save  <F5>-PgHeader  <F6>-PgTrail  <RET>-confirm  <ESC>-exit "
call SET_COUNT(cind)
let F10pr = false
INPUT ARRAY scfarr WITHOUT DEFAULTS from sa_scf.*


ON KEY(F2, CONTROL-T)
call cfg_save(sstr, ostr,snnm)

ON KEY(F3,F4, prevpage,nextpage, f27,f28)
#prewkl¾~wane na stojnosti w inwersnite poleta - s 0 i 1
  if infield(just) then
    LET curr_pa = ARR_CURR()  -- current index in program array
    LET curr_sa = SCR_LINE()  -- current index in screen array
       if scfarr[curr_pa].just = "L" then let scfarr[curr_pa].just = "R" 
		      		     else let scfarr[curr_pa].just = "L" 
       end if
       display scfarr[curr_pa].just to sa_scf[curr_sa].just 
		    else
  if infield(powt) then
    LET curr_pa = ARR_CURR()  -- current index in program array
    LET curr_sa = SCR_LINE()  -- current index in screen array
       if scfarr[curr_pa].powt is null then let scfarr[curr_pa].powt = "*" 
		      		     else let scfarr[curr_pa].powt = "" 
       end if
       display scfarr[curr_pa].powt to sa_scf[curr_sa].powt 
  end if #if infield(just) then
  end if #if infield(powt) then

ON KEY(F5,CONTROL-B)
call phins(0,snnm)

ON KEY(F6)
call phins(1,snnm)

ON KEY(ESC, CONTROL-E)
 let F10pr = true
 exit INPUT
END INPUT

close window sspr_win
IF F10pr then return false
	 else   #call spra_proc()
		return true
END IF

end function #function spra_config


function spra_proc()
#
#inicializira masiwite obarr i grparr sydyrva]i informaciq za nomerata
#na kolonite po koito ]e se prawqt obob]eniq i grupiraniq
#
define i, j, k, l smallint,
	grpnm, grpnm1 char(10)



for i = 1 to cind
  let scfarr1[i].* = scfarr[i].*
end for


let i = 1
let obind = 1
let grpind = 1
let grpnm = NULL
WHILE i<= cind

if scfarr[i].sign is NULL then
		let i = i + 1
		CONTINUE WHILE
end if

#obrabotka na obob]eniq
if scfarr[i].sign = "*" then
	if obind > obdim then 
		#error "Mogat da se konstruirat samo ",obdim," obob]eniq!"	
		error "It's possible to construct only ",obdim," totals!"
		sleep 5
		let obind = obind - 1
	end if
	let obarr[obind] = i
	let obind = obind+1
let i = i +1
CONTINUE WHILE
end if

#obrabotka na grupi
if grpind > grpdim then 
	#error "Mogat da se konstruirat samo ",grpdim," grupi!"	
	error "It's possible to construct only ",obdim," groups!"
	sleep 5
	let grpind = grpind - 1
end if
let l = length(scfarr[i].sign)
let grpfind = 1
let grpobind = 1
if scfarr[i].sign[l] = "*" 
		then
		  let grpnm = scfarr[i].sign[1,l-1]
		  let grparr[grpind].grpob[grpobind] = i
		  let grpobind = grpobind + 1
		else 
		  let grpnm = scfarr[i].sign
		  let grparr[grpind].grpfld[grpfind] = i
		  let grpfind = grpfind + 1
end if
let scfarr[i].sign = NULL
let j = i+1
#tyrsene na drugite elementi na grupata
WHILE j <= cind
if scfarr[j].sign is NULL or scfarr[j].sign = "*" then
	let j = j+1
	CONTINUE WHILE
end if
let l = length(scfarr[j].sign)
if scfarr[j].sign[l] = "*"  
		then
		  let grpnm1 = scfarr[j].sign[1,l-1]
		else 
		  let grpnm1 = scfarr[j].sign
end if
if grpnm <> grpnm1 then #ako poleto ne e ot sy]ata grupa
	let j = j+1
	CONTINUE WHILE
end if

#ako poleto e ot sy]ata grupa
if scfarr[j].sign[l] = "*" 
		then
		if grpobind > grpobdim then 
	                error "It's possible to group only ",grpobdim," fields!"
			#error "Mogat da se grupira samo ",grpobdim," poleta!"	
			sleep 5
			let grpobind = grpobind - 1
		end if
		  let grparr[grpind].grpob[grpobind] = j
		  let grpobind = grpobind+1
		else #if scfarr[j].sign[l] = "*" 
		if grpfind > grpfdim then 
			error 
#"Mogat da se prawqt obob]eniq samo po ",grpfdim," poleta w grupa!"	
"There can be only ", grpfdim," fields in group!"
			sleep 5
			let grpfind = grpfind - 1
		end if
		  let grparr[grpind].grpfld[grpfind] = j
		  let grpfind = grpfind+1
end if #if scfarr[j].sign[l] = "*" 
let scfarr[j].sign = NULL
let j = j + 1
END WHILE #WHILE j < cind
let grpind = grpind + 1
let i = i+1
END WHILE #WHILE i<= cind

let obind = obind - 1
if obind > 0 THEN let Bobob = true
	     ELSE let Bobob = false
end if

let grpind = grpind - 1
if grpind > 0 THEN let Bgrp = true
	      ELSE let Bgrp = false
end if

if Bgrp THEN let Bobob = true end if
 
#obrabotka na razdeliteli
let gfsspr_div = ""
for i=1 to cind
 if scfarr[i].div is NULL or scfarr[i].div = " " then
  let gfsspr_div = gfsspr_div clipped, " |"
		       else
 let gfsspr_div = gfsspr_div clipped, scfarr[i].div clipped,"|"
 end if
end for

#obrabotka na justification
let gfsspr_jst = ""
for i=1 to cind
 let gfsspr_jst = gfsspr_jst clipped, scfarr[i].just clipped,"|"
end for

#obrabotka na powtoreniq
let pwtfind = 0
let pwtnind = 0
for i=1 to cind
 if scfarr[i].powt is null then continue for end if
 if scfarr[i].powt = "R" then
     let pwtfind = pwtfind + 1
     let pwtr.pwtfld[pwtfind] = i
			 else
     let pwtnind = pwtnind + 1
     let pwtr.pwtnil[pwtnind] = i
 end if #if scfarr[i].powt = "R" then
end for
if pwtfind = 0 then 
	let pwtnind = 0
	INITIALIZE pwtr.* to NULL
	       else
	for i = pwtnind+1 to pwtnind+pwtfind
	 #popylwane na poletata za zanulqwane i s poletata, po koito
	 #se sledi zanulqwaneto
	 let pwtr.pwtnil[i] = pwtr.pwtfld[i-pwtnind] 
	end for

end if #if pwtfind = 0 then 
INITIALIZE gfsspr_pwt to NULL
for i = 1 to cind
 let gfsspr_pwt = gfsspr_pwt,scfarr[i].powt clipped,"|"
end for 

for i = 1 to cind
  let scfarr[i].* = scfarr1[i].*
end for

end function #function spra_proc()


function cfg_convert()
define
   i smallint

#obrabotka na priznak za obob]enie i grupirane  
INITIALIZE gfsspr_sgn to NULL
for i = 1 to cind
 let gfsspr_sgn = gfsspr_sgn clipped,scfarr[i].sign clipped,"|"
end for

#obrabotka na razdeliteli
INITIALIZE gfsspr_div to NULL
for i=1 to cind
 if scfarr[i].div is NULL or scfarr[i].div = " " then
  let gfsspr_div = gfsspr_div clipped, " |"
		       else
 let gfsspr_div = gfsspr_div clipped, scfarr[i].div clipped,"|"
 end if
end for

#obrabotka na justification
let gfsspr_jst = ""
for i=1 to cind
 let gfsspr_jst = gfsspr_jst clipped, scfarr[i].just clipped,"|"
end for

#obrabotka na powtoreniq 
INITIALIZE gfsspr_pwt to NULL
for i = 1 to cind
 let gfsspr_pwt = gfsspr_pwt clipped,scfarr[i].powt clipped,"|"
end for 

if gphfl is null or gphfl = 0 then let gphfl = 1 end if
if glrfl is null or gphfl = 0 then let glrfl = 1 end if


end function #function cfg_convert


function cfg_tbl()

WHENEVER ERROR CONTINUE
select count(*) from rfsspr
if status <> 0 then
  CREATE TABLE rfsspr
   (
    sprs serial,
    sname 	char(100),
    ssel_col    char(500),
    ssel_nmb    char(500),
    ssel_nm     char(500),
    sspr_div    char(100),
    sspr_jst    char(100),
    sspr_sgn    char(500),
    sspr_pwt    char(100),
    stbl	char(30),
    ssstr	char(500),	#string za ograni~awane 
    sostr	char(30),	#string za podredba
    phop	smallint,	#opciq za PAGE HEADER
    lrop	smallint	#opciq za LAST ROW
   )
end if#if status <> 0 then
     
select count(*) from rfsshd
if status <> 0 then
  CREATE TABLE rfsshd
   (
    rser serial,
    sprs integer,
    ptfl smallint, 
    rhead	char(500)
   )
end if#if status <> 0 then

call when_error()

end function #function cfg_tbl()
 

function cfg_save(sstr,ostr,nmspr)
#
#nmstr - ime na sprawkata
#w gstr - ograni~enieto, w gs1 - podredbata
#
DEFINE sstr char(500), ostr char(30)
define
      nmspr char(76)

call cfg_tbl()
call cfg_convert()

update rfsspr
 set(ssel_col, ssel_nmb, ssel_nm, sspr_div,sspr_jst, sspr_sgn, sspr_pwt,
     stbl,  ssstr, sostr, phop, lrop) = 
 (gfsel_col, gfsel_nmb, gfsel_nm, gfsspr_div,gfsspr_jst,gfsspr_sgn,gfsspr_pwt,  
	rdb.tbl, sstr, sostr, gphfl, glrfl) 
 where sname = nmspr
 if sqlca.sqlerrd[3] = 0 then
insert into rfsspr
     (sname,ssel_col, ssel_nmb, ssel_nm, sspr_div,sspr_jst, sspr_sgn, sspr_pwt,
     stbl,  ssstr, sostr, phop, lrop) values 
     (nmspr,gfsel_col, gfsel_nmb, gfsel_nm,  gfsspr_div,
     gfsspr_jst,  gfsspr_sgn,  gfsspr_pwt,  
	rdb.tbl, sstr, ostr, gphfl, glrfl) 
 end if
if status = 0 then
 #error "Konfiguraciqta na sprawkata e zapazena!"
 error "The configuration of the report is saved!"
  	      else
 error "Error ",status," by the saving of the configuration!"
end if

end function #function cfg_save(sstr,sostr,nmspr)


function get_ffind(ind)
#namira broq na poletata po koito ]e se prawi grupirane
define ind smallint
define i smallint

let i = 1
while i <= grpfdim and grparr[ind].grpfld[i] is not NULL
 let i = i+1
end while  
let i = i-1
return i
end function#function get_ffind(ind)

function get_obfind(ind)
#namira broq na poletata koito ]e se grupirat
define ind smallint
define i smallint

let i = 1
while i <= grpobdim and grparr[ind].grpob[i] is not NULL
 let i = i+1
end while  
let i = i-1
return i
end function#function get_obfind(ind)


function get_diff(rind,rgind,rvind)
define rind, rgind, rvind smallint
define i,m smallint
define Bdiff smallint

let Bdiff = false
let i = 1
while i <= grpfdim and rrsd[rind].grparr[rgind].grpval[rvind].grpfld[i] 
					is not NULL
   let m = grparr[rgind].grpfld[i]
   if rrsd[rind].grparr[rgind].grpval[rvind].grpfld[i] <> varr[m].val then
		let Bdiff = true
		exit while
   end if
   let i = i+1
end while #while i <= grpfdim and rrsd[rind].grparr[rgind].grpfld[i] is not NULL

return Bdiff
end function#function get_diff(rind,rgind,gaind)


function get_diff1(rgind,rvind)
define rgind, gind, rvind smallint
define i,m smallint
define Bdiff smallint

let Bdiff = false
let i = 1
while i <= grpfdim and obrvsum.grparr[rgind].grpval[rvind].grpfld[i] is not NULL
   let m = grparr[rgind].grpfld[i]
   if obrvsum.grparr[rgind].grpval[rvind].grpfld[i] <> varr[m].val then
		let Bdiff = true
		exit while
   end if
   let i = i+1
end while #while i <= grpfdim and obrvsum.grparr[rgind].grpfld[i] is not NULL

return Bdiff
end function#function get_diff1(rgind,gaind )     


function clen_tr()
define i smallint

let clen1[1] = 1
for i=2 to cind
 let clen1[i] = clen1[i-1]+clen[i-1]+1
end for

end function #function clen_tr()

function grp_isn(ind,vi)
define
 ind,vi smallint
define
   i, Bn smallint

let Bn = false
for i=1 to grpdim
 if rrsd[ind].grparr[i].grpval[vi].grpfld[1] is not NULL then
	let Bn = true
	exit for
 end if
end for

RETURN Bn

end function   #function grp_isn(ind,vi)

function grp_isn1(vi)
define
 vi smallint
define
   i, Bn smallint

let Bn = false
for i=1 to grpdim
 if obrvsum.grparr[i].grpval[vi].grpfld[1] is not NULL then
	let Bn = true
	exit for
 end if
end for

RETURN Bn

end function   #function grp_isn1(vi)
 
function get_vgrp(ind)
define 
	ind smallint
define
       i,k,Bn,gvind smallint


 for k = 1 to grpvdim
   let Bn = false
  for i = 1 to grpind
    if rrsd[ind].grparr[i].grpval[k].grpfld[1] is not NULL then 
	let Bn = true
	exit for
    end if
   end for
   if not Bn or k = grpvdim then 
		let gvind = k 
		exit for
   end if 
  end for

  return gvind
  	
end function #function get_vgrp(ind)


function get_vgrp1()
define 
	ind smallint
define
       i,k,Bn,gvind smallint


 for k = 1 to grpvdim
  let Bn = false
  for i = 1 to grpind
    if obrvsum.grparr[i].grpval[k].grpfld[1] is not NULL then 
	let Bn = true
	exit for
    end if
   end for
   if not Bn or k = grpvdim then 
	let gvind = k 
	exit for
	end if 
  end for

  return gvind
  	
end function #function get_vgrp1()

function gjst_init()
define i smallint

initialize gfsspr_jst to NULL
for i = 1 to 50
 let gfsspr_jst = gfsspr_jst clipped,"R|"
end for

end function


function gdiv_init()
define i smallint

for i = 1 to 50
 let gfsspr_div = gfsspr_div clipped,"|"
end for


end function #function gdiv_init()



REPORT sspob_rpt(snm)
define snm char(100)
define
i, i1, j, j1, l, l1, lll, m, k, vk, gi smallint,
	 grpfind, grpobind, grpvind smallint,
	 Bnnull smallint,
	 tmpf char(30), gs5 char(500)

     OUTPUT
       PAGE LENGTH 66
       LEFT MARGIN 1 
       RIGHT MARGIN 1 
       TOP MARGIN 1
       BOTTOM MARGIN 3

    FORMAT

    FIRST PAGE HEADER
	print ASCII(15)
	let gpgh_fl = 1 #FIRST PAGE HEADER - obrabotwa se ot EVERY ROW -
			#zaradi promenliw broj redowe
	let lll = clen1[cind] + clen[cind]+1
	let gvdss[1].var = "PAGENO" 
	let gvdss[1].val = PAGENO 
	let gvdss[1].just = "L" 
	let gvdss[2].var = "TODAY" 
	let gvdss[2].val = TODAY
	let gvdss[2].just = "L"
	let gvdss[3].var = "" 

    PAGE HEADER
	let gvdss[1].val = PAGENO 
	let gpgh_fl = 2 #PAGE HEADER - obrabotwa se ot EVERY ROW -
			#zaradi promenliw broj redowe
	let gs5 = gstr1 clipped
	let gstr1 = null


 ON EVERY ROW

 if gpgh_fl = 1 or gpgh_fl = 2 then #ako trqbwa da se obrabotwa PAGE HEADER
 if gphfl = 1 then #ako se prawi awtomati~en PAGE HEADER
   call apg_head(snm) #awtomati~no zadawane na glawata na sprawkata
   print gs1
   print gs2
   print gs3
   print gs4
	     else #pri obrabotka na wywedeni PAGE HEADER
   INITIALIZE gstr to NULL
   let ggind = 1 #na~alo na obhovdaneto
   while gget_nxtg(snm,0) #obhovdane na redowete na PAGE HEADER
     print gs1
   end while
 end if#if gphfl = 1 then #ako se prawi awtomati~en PAGE HEADER
  if gpgh_fl = 2 then #ako e samo PAGE HEADER
    print gs5
  end if
  let gpgh_fl = 0
 end if#if gpgh_fl then #ako trqbwa da se obrabotwa PAGE HEADER

#na wseki red
print gstr1 clipped

{
ON LAST ROW
 call DeleteFile(tmpf)
}

END REPORT #REPORT sspob_rpt()


function apg_head(snm)
define snm char(100)
#
#awtomati~no generira glawa na sprawkata 
#
define
i, i1, j, j1, l, l1, lll, m, k, vk, gi smallint

	call clen_tr()
	let lll = clen1[cind] + clen[cind]+1
	INITIALIZE gstr to NULL
	let gstr = snm clipped
	call gnm_center(lll)
	let gstr = gstr
	let prec.dname = " Visual Services Inc"
  	let l = length(prec.dname)
	let gstr[1,l] = prec.dname
	let l = lll - 9
	let gstr[l,lll] = TODAY
	let gs1 = gstr clipped

	INITIALIZE gstr to NULL
	let gstr = "-"
	for j1 = 2 to clen[1]+1
	 let gstr = gstr clipped,"-"
	end for
	for i1 = 2 to cind-1
 	 let gstr = gstr clipped,"-"	
	 for j1 = 2 to clen[i1]+1
	  let gstr = gstr clipped,"-"
	 end for
	end for # for i1 = 2 to cind-1
 	 let gstr = gstr clipped,"-"	
	 for j1 = 2 to clen[i1]+1
	  let gstr = gstr clipped,"-"
	 end for
	 let gstr = gstr clipped,"-"
	 let gs2 = gstr clipped
	   

	 INITIALIZE gs3 TO NULL
	 let gs3 = "|"
	 for i1 = 1 to cind
	  let l = length(scarr[i1].name)
	 if l + 3 <= clen[i1]+1 then
	  let gstr = " ",scarr[i1].name clipped," |"
				else
	  if l + 1 = clen[i1] then
	  let gstr = scarr[i1].name clipped," |"
			      else
	  let gstr = scarr[i1].name clipped,"|"
	  end if
	 end if
	  call gnm_spout(clen[i1]+1)
	  let gs3 = gs3 clipped,gstr clipped
	 end for
	 #let gs3 = gstr clipped


	INITIALIZE gstr to NULL 
	let gstr = "-"
	for j1 = 2 to clen[1]+1
	 let gstr = gstr clipped,"-"
	end for
	for i1 = 2 to cind-1
 	 let gstr = gstr clipped,"-"	
	 for j1 = 2 to clen[i1]+1
	  let gstr = gstr clipped,"-"
	 end for
	end for # for i1 = 2 to cind-1
 	 let gstr = gstr clipped,"-"	
	 for j1 = 2 to clen[i1]+1
	  let gstr = gstr clipped,"-"
	 end for
	 let gstr = gstr clipped,"-"
	 let gs4 = gstr clipped

end function #function apg_head()


function phins(pfl,snnm)
#
#pfl = 0 wywevdane na PAGE HEADER
#pfl = 1 wywevdane na LAST ROW
#
define  pfl smallint, #PAGE HEADER/LAST ROW
	snnm char(76)
define
	ssprs integer,
	flnm char(30),
	i,j smallint


open window pt_win at 10,17
 with form "i_fsspt"
 attributes(border)

if pfl = 0 then #pri wywevdane na PAGE HEADER
let gstr = "Konfigurirane na PAGE HEADER"
call gnm_center(39)
display gstr to nadp attribute(reverse)
#let pharr[1] = "Awtomati~no generirane na PAGE HEADER" 
let pharr[1] = "Automatic generation of the PAGE HEADER"
#let pharr[2] = "Izwli~ane na zapazen PAGE HEADER"
let pharr[2] = "Extrcting of saved PAGE HEADER"
#let pharr[3] = "Wywevdane na PAGE HEADER wyw vi"
let pharr[3] = "Inserting of PAGE HEADER in vi"
#let pharr[4] = "Zarevdane na PAGE HEADER ot fajl"
let pharr[4] = "Loading of PAGE HEADER from file"

call phsel(gphfl) returning gphfl,j

	    else #pri wywevdane na LAST ROW

#let gstr = "Konfigurirane na LAST ROW"
let gstr = "Configuration of LAST ROW"
call gnm_center(39)
display gstr to nadp attribute(reverse)
#let pharr[1] = "Awtomati~no generirane na LAST ROW" 
let pharr[1] = "Generation of LAST ROW"
#let pharr[2] = "Izwli~ane na zapazen LAST ROW"
let pharr[2] = "Extracting an saved LAST ROW"
#let pharr[3] = "Wywevdane na LAST ROW wyw vi"
let pharr[3] = "Entering the LAST ROW in vi"
#let pharr[4] = "Zarevdane na LAST ROW ot fajl"
let pharr[4] = "Loading the LAST ROW from file"

call phsel(glrfl) returning glrfl,j
end if #if pfl = 0 then

if (j = FGL_KEYVAL("ESC")) 				 #pri izhod s ESC 
or (pfl = 0 and gphfl = 1) or (pfl = 1 and glrfl = 1) or #pri awtomati~no gener.
(pfl = 0 and gphfl = 2) or (pfl = 1 and glrfl = 2) then  #pri izwli~ane 
 close window pt_win
 return 
end if

let ssprs = 0
select sprs into ssprs from rfsspr where sname = snnm
if ssprs = 0 then
  #error "Teku]ata sprawka ne e zapazena! Molq syhranete q pyrwo s <F2>!"
  error "The current report is not saved! Please save it first by pressing <F2>!"
  close window pt_win
  return
end if 


if (pfl = 0 and gphfl = 4) or (pfl = 1 and glrfl = 4) then#pri zarevdane ot fajl
   INITIALIZE flnm TO NULL
   INPUT flnm from fnm

    ON KEY(ESC,CONTROL-E)
	INITIALIZE flnm to NULL
	exit input	
   END INPUT

   if flnm is null then
    close window pt_win
    return 
   end if
	
   delete from rfsshd where sprs = ssprs and ptfl = pfl
   call trfl(1,flnm,"rfsshd","rhead")
   update rfsshd set (sprs,ptfl) = (ssprs,pfl) where sprs is null
   if pfl = 0 then
   #error "Page Header na sprawkata e wyweden!"
   error "The Page Header of the report is inserted!" 
	      else
   #error "Page 	TRAILER na sprawkata e wyweden!"
   error "The Page TRAILER of the report is inserted!" 
   end if
   close window pt_win
   return
end if #if (pfl = 0 and phfl = 4) or (pfl = 1 and ptrl = 4) then 


#wywevdane na PAGE HEADER/ LAST ROW wyw vi redaktora

if pfl = 0 then #ako se wywevda PAGE HEADER
let i = 0
select count(*) into i from rfsshd where sprs = ssprs and ptfl = 0
if i <> 0 then 		#generirane na PAGE HEADER (pri nali~ie na takyw
			#atomati~niq PAGE HEADER e komentar	

  call get_del() #wry]a razdelitelite mevdu kolonite, koito move da se promenqt 
  insert into rfsshd(rser,sprs, ptfl,rhead) values(0, ssprs, pfl, gs1)

  call apg_head(snnm)
  let gs1 = "#", gs1 clipped 
  let gs2 = "#", gs2 clipped 
  let gs3 = "#", gs3 clipped 
  let gs4 = "#", gs4 clipped 
	   else
  call apg_head(snnm)
end if
  insert into rfsshd(rser,sprs, ptfl,rhead) values(0, ssprs, pfl, gs1)
  insert into rfsshd(rser,sprs, ptfl,rhead) values(0, ssprs, pfl,gs2)
  insert into rfsshd(rser,sprs, ptfl,rhead) values(0, ssprs, pfl, gs3)
  insert into rfsshd(rser,sprs, ptfl,rhead) values(0, ssprs, pfl, gs4)


	else #if pfl = 0 then #ako se wywevda PAGE HEADER

call alrow_line(0)
let i = 0
select count(*) into i from rfsshd where sprs = ssprs and ptfl = 1
if i <> 0 then 		#generirane na LAST ROW (pri nali~ie na takyw
  let gstr = "#", gstr clipped
end if
  insert into rfsshd(rser,sprs, ptfl,rhead) values(0, ssprs, pfl, gstr)

end if #if pfl = 0 then #ako se wywevda PAGE HEADER
let gs1 = "rhead"
let gs2 = "rser"
let gs3 = "rfsshd"
let gstr = "sprs = ",ssprs," and ptfl = ",pfl
call ggetvi(79,1) returning flnm
delete from rfsshd where sprs = ssprs and ptfl = pfl
call trfl(0,flnm,"rfsshd","rhead")
update rfsshd set (sprs,ptfl) = (ssprs,pfl) where sprs is null
call get_par(ssprs) #promenq [iro~inite na kolonite
delete from rfsshd where rhead[1] = "%"
   if pfl = 0 then
   error "The Page Header of the report is inserted!" 
   #error "Page Header na sprawkata e wyweden!"
	      else
   error "The Last Row of the report is inserted!" 
   #error "LAST ROW na sprawkata e wyweden!"
   end if
 close window pt_win

end function #function phins(pfl,snnm)


function gget_nxtg(ssname,vplfl)
#
#wry]a w niza gs1 sledwa]iq red ot PAGE HEADER/LAST ROW
#
define 
   ssname char(76), vplfl smallint
define
   vsprs,i smallint

if ggind = 1 then #ako e izwikana za pyrwi pyt
   let vsprs = 0
   select sprs into vsprs from rfsspr where sname = ssname 
   if vsprs = 0 then
	error "Ne sy]estwuwa sprawka ", ssname clipped,"!"
	return false
   end if
   declare csshd cursor with hold for
	select rhead, rser from rfsshd where sprs = vsprs and ptfl = vplfl
			   order by rser 
   open csshd

 end if #if gind = 1 then #ako e wikana za pyrwi pyt

 let ggind = ggind + 1
 FETCH csshd INTO gs1, i
 if status = NOTFOUND then
    close csshd
    INITIALIZE gs1 to NULL
    return false
 end if

 let gstr = gs1 clipped
 call gvar_chg(vplfl) #smqna na promenliwite ot reda sys stojnostite im
 let gs1 = gstr clipped

 return true

end function #function gget_nxtg(ssname)


function gvar_chg(fl)
#
#w stringa gstr zamestwa wsi~ki poqwi na 'promenliwi'-gvssph[].var/gvsslr[].var
# sys 'stojnostite im' gvssph[].val/gvsslr[].val
#

define fl smallint
define
   i smallint

let i = 1 #zamestwane sys stojnosti ot sspr
#stojnosti po podrazbirane za wsi~ki sprawki PAGENO, TODAY
while i < 5 and gvdss[i].var is not null
 let gs1 = gvdss[i].var
 let gs2 = gvdss[i].val
 call ggrepll(gvdss[i].just)
 let i = i+1
end while

if fl = 0 then
let i = 1 #zamestwane sys stojnosti zadadeni dopylnitelno 
while i < 30 and gvssph[i].var is not null
 let gs1 = gvssph[i].var
 let gs2 = gvssph[i].val
 call ggrepll(gvssph[i].just)
 let i = i+1
end while
	else#if fl = 0 then 
let i = 1 #zamestwane sys stojnosti zadadeni dopylnitelno 
while i < 30 and gvsslr[i].var is not null
 let gs1 = gvsslr[i].var
 let gs2 = gvsslr[i].val
 call ggrepll(gvsslr[i].just)
 let i = i+1
end while
end if#if fl = 0 then

end function #function gvar_chg()

function alrow_tot()
#wry]a awtomati~no obob]enie na posleden red
define
	j,k,vk,i1, l1, l smallint

	INITIALIZE gstr to NULL
	let gstr = "| Total:"
	for j = 1 to obind
	  let vk = obarr[j] 
	  let gs1 = obrvsum.obflds[j]
	  let l1 = clen[vk]+1
	  let l = length(gs1)
	  #prirawnqwane w dqsno
	  let i1 = l1-l
	  for k = 1 to i1
	   let gs1 = " ",gs1 clipped
	  end for
	 let l = clen1[vk]
	 let gstr[l,l+l1] = gs1 clipped
	end for
	let gstr[lll] = "|"

end function #function alrow_tot()


function alrow_grp(j)
#
#wry]a reda s j-tata grupa za posledniq red na awtomati~nata sprawka 
#
define j smallint
define
 	gi, k, l1, l,m, vk, i1 smallint
 	

	 INITIALIZE gstr to NULL
	 let gstr = "|"
	 for gi = 1 to grpind
		let grpfind = get_ffind(gi)
		let grpobind = get_obfind(gi)
	  for k = 1 to grpfind #obhovdadne na poletata na grupata
	  let gs1 = obrvsum.grparr[gi].grpval[j].grpfld[k] clipped 
	  let vk = grparr[gi].grpfld[k]
	  let l1 = clen[vk]+1
	  let l = length(gs1)
	  #prirawnqwane w dqsno
	  let i1 = l1-l 
	  for m = 1 to i1
	   let gs1 = " ",gs1 clipped
	  end for
	 let l = clen1[vk]
	 let gstr[l,l+l1] = gs1 clipped
	  end for
	  for k = 1 to grpobind #obhovdadne na poletata na obob]eniqta
	  let gs1 = obrvsum.grparr[gi].grpval[j].grpob[k] clipped
	  let vk = grparr[gi].grpob[k]
	  let l1 = clen[vk]+1
	  let l = length(gs1)
	  #prirawnqwane w dqsno
	  let i1 = l1-l 
	  for m = 1 to i1
	   let gs1 = " ",gs1 clipped
	  end for
	 let l = clen1[vk]
	 let gstr[l,l+l1] = gs1 clipped
	  end for
	 end for #for gi = 1 to grpind
	  let gstr[lll] = "|"


end function #function alrow_grp(j)


function alrow_line(obfl)
#
#wry]a w gstr poslednata liniq
#
define obfl smallint
define j,i smallint

	INITIALIZE gstr to NULL 
	let gstr = "-"
	for j = 2 to clen[1]+1
	 let gstr = gstr clipped,"-"
	end for
	for i = 2 to cind-1
 	 if obfl then
 	 let gstr = gstr clipped,"-"	
		    else
 	 let gstr = gstr clipped,"-"	
	 end if
	 for j = 2 to clen[i]+1
	  let gstr = gstr clipped,"-"
	 end for
	end for # for i = 2 to cind-1
	if obfl then
 	 let gstr = gstr clipped,"-"	
		   else
 	 let gstr = gstr clipped,"-"	
	end if
	 for j = 2 to clen[i]+1
	  let gstr = gstr clipped,"-"
	 end for
	 let gstr = gstr clipped,"-"

end function #function alrow_line()


function get_del()
#
#wry]a red - gs1 s delimiteri za sprawkata, koito mogat da se promenqt
#

define
    i,k smallint


let gs1 = null 
for i = 1 to cind
 let k = clen1[i]
 let gs1[k] = "|"
end for
let k = clen1[cind] + clen[cind] + 1
let gs1[k] = "|"
let gs1 = "%",gs1 clipped

end function #function get_del()


function get_par(vspr)
#
#promenq [iro~inite na kolonite w zawisimost ot reda,
# zapo~wa] s %
#
define
	vspr integer

define i,j,k,l smallint

let i = 0
INITIALIZE gfsel_nmb to NULL
select count(*) into i from rfsshd where sprs = vspr and rhead[1] = "%"

if i = 0 then return end if

if i > 1 then
	#error "Komandniq red za [iro~inite trqbwa da e edin!"
	error "The command line for the widths shold be 1!"
	sleep 3
	return
end if

let gstr = null
select rhead into gstr from rfsshd where sprs = vspr and rhead[1] = "%"
let i = 3
let j = 2
let l = length(gstr)
while i <= l
 while i<= l and gstr[i] <> "|" 
   let i = i+1
 end while
 let k = i-j-1
 let j = i
 let gfsel_nmb = gfsel_nmb clipped, k USING "<<<<<<","|"
 let i=i+1
end while #while i <= l

call c_init()
call nm_init()
let collist = gstr clipped

end function # function get_par

function pwtobr()
#
#za~istwa ukazanite w pwtr.pwtnil poleta pri powtorenie na wsi~ki
# poleta ot pwtr.pwtfld
#

define
	i,j, Bpowt smallint


let Bpowt = true
let i = 1
while i < pwtfdim and pwtr.pwtfld[i] is not null
 let j = pwtr.pwtfld[i]
 if pvarr[j].val is NULL or varr[j].val <> pvarr[j].val then
		let Bpowt = false
		exit while
  end if 
  let i = i+1
 end while
 if Bpowt then
  let i = 1
  while i < pwtndim and pwtr.pwtnil[i] is not null
   let j = pwtr.pwtnil[i]
   INITIALIZE varr[j].val to NULL
   let i = i+1
  end while
 end if #if Bpowt then

return Bpowt

end function #function pwtobr()
   



REPORT ss()
define i smallint

 OUTPUT
  PAGE LENGTH 66
  LEFT MARGIN 1 
  RIGHT MARGIN 1 
  TOP MARGIN 1
  BOTTOM MARGIN 3

 FORMAT

ON EVERY ROW

 print gs2


END REPORT

