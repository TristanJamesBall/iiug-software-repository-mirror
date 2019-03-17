

###############################################################################
#                                                                             #
#          M O D U L E   W I T H   G L O B A L   V A R I A B L E S            # 
#                                                                             #
###############################################################################


globals
define 
 ga_dsplymsg ARRAY[5] of CHAR(50), #array to be passed to the
				   #functions prompt_window, message_window
 len SMALLINT,			   #for the length of the page
 transtr ARRAY[10] of CHAR(50),    #for setting of criteria for the function
				   # transf
 
 gabs_fl SMALLINT, gabsnum INTEGER, #variables for the popup-menus - absolute positioning
				    
tmpf char(60), #name of temporary file

rstr char(700), 
oparr array[30] of record	#for the term interpratator - operations and priority
			op char(10),
			prior smallint,
			arg smallint
                     end record, 

gfldn array[10] of char(30), #for the levels of consolidation for the reports

gstr char(4200), gs1, gs2, gs3,gs4 char(1800),  #global strings for passing parameters
						#between the functions
orcstr char(300),
gint integer,					#global integer to be passed to the functions
cntfakt, 

SASOC_fl smallint, #flag for associativity by search
sumnum, ifnum, jd, iu, gdbind SMALLINT, 
gBspr, gBobspr smallint,#flag for the report generator - which reports to be produced
gBnprw, gmlook SMALLINT, #for the look of the menus
gitem smallint, gprw char(100), #for the menus with rights
gdeltbl char(30), #table to be deleted from in ss_popup 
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
  gBloop smallint, #for sel_popup - whether to start from the previous line
  ordob array[5] of smallint, #array of flags indicating whether to make totals
  gfsel_col, gfsel_nmb, gfsel_nm char(500), #configuration strings for
						#fsel_popp
  gfsspr_div char(100), #configuration string for the delimiters in sspr 
  gfsspr_jst char(100), #configuration string for the order of the columns in sspr 
  gfsspr_sgn char(500), #configuration string for the consolidations and grouping in sspr
  gfsspr_pwt char(100), #configuration string for the repetitions in sspr 
  gvssph, gvsslr array[30] of record #pairs of of variables and values for sspr()
		     just char(1), #justification "L"/"R"
		     var char(30),
		     val char(50)
		    end record,
  Bobob, Bgrp smallint, #for sspr - flags for consolidations and grouping
  gsstbl smallint, 
  growid integer, #rowid to be returned by sel_popup
  gBrows  smallint, #flag whether to have several rows in ssspr
  gfile_log char(100) 			   #file with errors by execution

end globals
