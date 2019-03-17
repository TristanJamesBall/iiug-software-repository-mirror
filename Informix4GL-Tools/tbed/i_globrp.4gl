

###############################################################################
#                                                                             #
#          M O D U L   S   G L O B A L N I    P R O M E N L I W I             # 
#                                                                             #
###############################################################################


globals
define 
 ga_dsplymsg ARRAY[5] of CHAR(50), #izpolzwa se za predawane na syob]eniq kym
				   #funkciite prompt_window, message_window
 len SMALLINT,			   #za dylvinata na syob]enieto za stranica
 transtr ARRAY[10] of CHAR(50),    #za zadawane na kriterii za podredba kym
				   #funkciqta transf

 lastline, NWP,niznos SMALLINT,    #konstanti za fakturite
 wid0, wid1, wid2 , wid3, wid4 smallint, #widowe redowe
 TECHNLGNR, BGLNR  SMALLINT, 
 BGL,USD  char(3),
 unlpath char(60),
 RPdefssm,DRPdefssm char(3), RPdefpsm, DRPdefpsm char(1),#smetki na realizaciqta
 Ddefsynsm char(3), Ddefpodsm char(1), Ddefpodel char(3), 
  Ddefpartida char(11), Ddefstatia char(2), Ddefname char(30), 
 gabs_fl SMALLINT, gabsnum INTEGER, #flagowe za popup-men¾ - pozicionirane na
				    #elementa gabsnum 
 AGROPOdkod char(6),  #kod na Agropilihim
 prec record	      
      modname char(30), #ime na modula ot tablica podsys
      dname char(30)    #ime na Agropolihim - ot tablica dostaw s kod AGROPOdkod
     end record,
tmpf char(60), #ime na wremenen fajl
ga_smp  ARRAY[7] of #grupi ot smetki, izpolzwani ot popup-men¾tata
           record
             synsm char(3),
             podsm char(1),
             podel char(3),
             partida char(11),
             statia char(2)
           end record,
rstr char(700), TOLER decimal(15,2), #tolerans za saldoto na fakturite 
FNMAX  smallint,#za maksimalniq broj dany~ni nomera, koito mogat da se presko~at
faktwid, redwid SMALLINT,  #wid faktura i wid red - izpolzwa se za
			   #asociirane na syotwetnite smetki kym popup-men¾tata
str char(1080),
oparr array[30] of record	#za zadawane na operacii i prioritetite im
			op char(10),
			prior smallint,
			arg smallint
                     end record, 
mkrarr array[30] of record #za definirane na makrosi w "Shemi za os~etowodqwane"
          mkrname char(20),
          mkrstr char(300)
                     end record,
mkrind SMALLINT,
wrdarr array[300] of record #za definirane na imena na poletata ot BD za
			    # "Shemi za os~etowodqwane"
          wrddb char(30),
          wrdname char(30)
                  end record,
 gpr record		   #za definirane na prawa po men¾tata	
       fakt char(1),	  #prawo za fakturirane
       kont char(1),	  #prawo za kontirane na fakturite
       fev char(1),	  #prawo za razglevdane na fakturite na wsi~ki operatori
       mev char(1),       #prawo za rabota s wsi~ki saldowi fakturi
       pr char(1),	  #prawo za rabota s wsi~ki printeri	
       nom char(1),	  #prawo za rabota s nomenklaturite
       pfakt char(1),     #prawo za poddryvka na fakturite
       obor char(1),      
       spr char(1),
       con char(1),
       fnum char(1),
       prkl char(1)	   #prawo za prikl¾~wane na sistemata
      end record, 
gdbn array[50] of #za ustanowqwane na syotwetstwie mevdu ime na pole ot BD 
		  #i imeto mu
	record
	 dbfld char(30),
	 dbname char(30)
	end record,
gfrec record	   #za zadawane na parametri za olihwqwaneto
	 wlih smallint,
	 ndate date,
	 kdate date
        end record,
gprec record	   #za na~alnata i krajna data na izdawane na fakturite
		   #pri olihwqwane na prosro~eni fakturi
	 ndate date,
 	 kdate date
      end record,
gfldn array[10] of char(30), #za niwata na obob]awane pri sprawkite
wsdarr array[4] of char(30), #za wida sdelka na fakturite
wparr array[8] of char(30),  #za wida pla]ane na fakturite 
fwarr array[6] of char(30),  #wida faktura - dany~na, oprostena, kr. izwestie.. 
rp ARRAY[20] of record prodnr INTEGER end record, #za serialnite nomera na
				#produktite ot dadeno obob]eno niwo produkt
wrdind, wrdfkt, wrdred, wrdprd, wrdfmain, wrdsmain, wrdmain, wrdpmain SMALLINT,
gstr char(4200), gs1, gs2, gs3,gs4 char(1800),  #NIZOWe za predawane na informaciq
				#mevdu funkciite
orcstr char(300),
gint integer,			#cqla stojnost za predawane mevdu f-iite
cntfakt, 
lrfkt_fl, plopnr_fl, plopnr1_fl, kllhw_fl, rrfkt_fl, rrfkt_ins, 
	prfaknr_fl, prfaknr1_fl, 
	prfaknr2_fl, dtfak_fl, prfr_fl, ofkt_fl, rpt_fl, lkl_fl, kllib_fl,
	st703_fl, lkur_fl, flist_fl, rrfk_fl, sprob_fl, rfvnar_fl, plrf_fl,
	lhwt_fl, redop_fl SMALLINT, 
		#flagowe za syzdawane na opredeleni wremenni tablici 
POBOB_fl smallint, #flag dali se polzwa obob]ena struktura na produktite
SASOC_fl smallint, #flag za asociatiwnost pri tyrsene
sumnum, ifnum, jd, iu, gdbind SMALLINT, 
nak_lihw decimal(15,2),    #za procenta nakazatelna lihwa 
gdrec    record		   #za dannite za AGROPOLIHIM
                   dostkod char(6),
		   dostekf char(10),
                   dostname, dostgrad char(30),
                   dostadres char(15),
                   dostbanka char(30),
                   dostbgrad char(30),
                   dostsmetka char(20),
                   dostddsnr  char(10)
	 end record,
gBspr, gBobspr smallint,#flagowe za sled generatora kakwi sprawki da se pe~atat
gBnprw, gmlook SMALLINT, #za izgleda na men¾tata
gitem smallint, gprw char(100), #za men¾tata s prawa
gdeltbl char(30), #tablica, ot koqto se trie w ss_popup 
  rdb record
    db char(30),
    tbl char(30),
    tabid integer
      end record,
  scvarr, scvarr1 array[210] of
	record  num smallint,
		name char(30),
		val char(200)
 	end record,
  scarr, scarr1 array[210] of
	record 
		col char(30),
		name char(30)
 	end record,
  cind, vind smallint,
  gBloop smallint, #za sel_popup - dali da startira ot predwaritelen nomer
  ordob array[5] of smallint, #dali po dadeno niwo move da se prawi obob]enie
  gfsel_col, gfsel_nmb, gfsel_nm char(500), #konfiguracionni nizowe za 
						#fsel_popp
  gfsspr_div char(100), #konfiguracionen niz za razdelitelite w sspr 
  gfsspr_jst char(100), #konfiguracionen niz za podrevdane na kolonite w sspr 
  gfsspr_sgn char(500), #konfiracionen niz za obob]eniq i grupiraniq w sspr
  gfsspr_pwt char(100), #konfiracionen niz za powtoreniq w sspr 
  gvssph, gvsslr array[30] of record #dwojki ot promenliwi i stojnosti za sspr()
		     just char(1), #justification "L"/"R"
		     var char(30),
		     val char(50)
		    end record,
  Bobob, Bgrp smallint, #za sspr - flagowe za obob]enie i grupirane
  gsstbl smallint, #flag za sel_popup pri gfsel_col,.. = NULL dali da gi wzima
		   #ot tablica sys ili ot tablica rfsspr 
  growid integer, #wry]ano rowid
  gBrows  smallint, #flag dali za edna faktura da ima nqkolko reda w sprawkite
  gfile_log char(100) 			   #fajl s ge[kite pri izpylnenie

end globals
