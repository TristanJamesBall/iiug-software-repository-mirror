###############################################################################
#     PROGRAM: html_ec.mak
#     CREATED: Mon Jan 20 15:00:47 EST 1997
# DESCRIPTION: Makefile 
#      AUTHOR: Tim Schaefer
#     LOGNAME: tschaefe
#        NOTE: This makefile was generated using grnd_mk
#              This file was modified for Win95/WinNT nmake
#   MAKE DATA: html_ec.dat
#              grnd_mk html_ec.dat html_ec.mk
#       USAGE: make -f html_ec.mk 
#              - makes all: list
#       USAGE: make -f html_ec.mk file-name
#              - makes a particular binary - see the all: list for file-name
#       USAGE: make -f html_ec.mk bin
#              - makes all: list, then puts binaries in your $HOME/bin
# ----------------------------------------------------------------------------
#                              RCS Information
# ----------------------------------------------------------------------------
#   $Revision: 1.1 $
#     $Author: informix $
#      $State: Exp $
#       $Date: 1999/07/09 16:43:10 $
#     $Locker:  $
#        $Log: html_ec.mak,v $
#        Revision 1.1  1999/07/09 16:43:10  informix
#        Initial revision
#
# ---------------------------------------------------------------------------
#                        Copyright (C) 1996, Tim Schaefer 
# ----------------------------- All Rights Reserved ------------------------- #
###############################################################################
INFDIR=$(INFORMIXDIR)
FORMFGL=form4gl
SFORMBLD=sformbld
FORMFLAGS=-q
C4GL=c4gl
FGLGO=fglgo
FGLDB=fgldb
FGLPC=fglpc
CFGLGO=cfglgo
CFGLDB=cfgldb
MK_LISTS=mk_lists
CAT=cat
RM=rm -f
LS=/bin/ls
STRIP=strip
CHMOD=chmod
GET=get
EX_PERMS=755
GET_FILES=get_pvcs
DOC_FILES=doc_files
MYINCL=
MYLIBS=
#    MYLIBS=$(S4)/lib/libists.a $(S4)/lib/libtpscsm.a
#    MYLIBS=$(MS)/lib/libmain4gl.a $(MS)/lib/libms.a
CFLAGS=
ITOOLS=$(INFDIR)/incl/tools
IESQLC=$(INFDIR)/incl/esql
CC=cc -I$(INFDIR)/incl -I$(ITOOLS) -I$(IESQLC) $(MYINCL)
#   ANSIFLG=-ansi
ANSIFLG=
#    ANYFLG=-anyerr
ANYFLG=
#  CURSCOPE=-globcurs
CURSCOPE=
#      AFLG=-a
AFLG=
#      ZFLG=-z
ZFLG=
# SHAREDFLG=-shared
SHAREDFLG=
#   KEEPFLG=-keep
#   KEEPFLG=-nokeep
KEEPFLG=
#   LINEFLG=-nolinenos        # 6.02 and later or 4.14 and later only
LINEFLG=
ESQL=esql
OTHERARGS=$(CFLAGS)
C4GLFLAGS=$(ANSIFLG) $(ANYFLG) $(OTHERARGS) $(CURSCOPE) $(AFLG) $(ZFLG) $(SHAREDFLG) $(KEEPFLG) $(LINEFLG) 

COMPILE=$(C4GL) $(C4GLFLAGS) $(GLOBALS) $(FOBJS) $(COBJS) -o $(EXE) $(MYLIBS)
#############################################################################
.SUFFIXES:
.SUFFIXES:  .ec .obj  

.ec.obj:
	@echo "------------------------------------------- .ec.obj"
	$(ESQL) -c $(CFLAGS) $*.ec 
	$(RM) $*.c 
	$(RM) $*.c_

###############################################################################

all : html_ccx.exe html_constr.exe html_index.exe html_table.exe html_idx_ccx.exe html_sub_ccx.exe  


#################### html_lib.obj #################### 
html_lib.obj : html_lib.ec  
	$(ESQL) -c html_lib.ec 
	$(RM) html_lib.c


#################### html_ccx #################### 
html_ccx.exe : html_ccx.obj  html_lib.obj  
	$(ESQL) $(CFLAGS) html_ccx.obj html_lib.obj  -o html_ccx.exe

html_ccx.obj : html_ccx.ec


#################### html_constr #################### 
html_constr.exe : html_constr.obj  html_lib.obj  
	$(ESQL) $(CFLAGS) html_constr.obj html_lib.obj  -o html_constr.exe

html_constr.obj : html_constr.ec


#################### html_index #################### 
html_index.exe : html_index.obj  html_lib.obj  
	$(ESQL) $(CFLAGS) html_index.obj html_lib.obj  -o html_index.exe

html_index.obj : html_index.ec


#################### html_table #################### 
html_table.exe : html_table.obj  html_lib.obj  
	$(ESQL) $(CFLAGS) html_table.obj html_lib.obj  -o html_table.exe

html_table.obj : html_table.ec


#################### html_idx_ccx #################### 
html_idx_ccx.exe : html_idx_ccx.obj  html_lib.obj  
	$(ESQL) $(CFLAGS) html_idx_ccx.obj html_lib.obj  -o html_idx_ccx.exe

html_idx_ccx.obj : html_idx_ccx.ec


#################### html_sub_ccx #################### 
html_sub_ccx.exe : html_sub_ccx.obj  html_lib.obj  
	$(ESQL) $(CFLAGS) html_sub_ccx.obj html_lib.obj  -o html_sub_ccx.exe

html_sub_ccx.obj : html_sub_ccx.ec

