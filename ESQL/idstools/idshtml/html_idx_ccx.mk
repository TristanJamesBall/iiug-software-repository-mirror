###############################################################################
#     PROGRAM: html_idx_ccx.mk
#     CREATED: Mon Jan 13 21:28:18 EST 1997
# DESCRIPTION: Makefile 
#      AUTHOR: Tim Schaefer
#     LOGNAME: tschaefe
#        NOTE: This makefile was generated using grnd_mk
#   MAKE DATA: html_idx_ccx.dat
#              grnd_mk html_idx_ccx.dat html_idx_ccx.mk
#       USAGE: make -f html_idx_ccx.mk 
#              - makes all: list
#       USAGE: make -f html_idx_ccx.mk file-name
#              - makes a particular binary - see the all: list for file-name
#       USAGE: make -f html_idx_ccx.mk bin
#              - makes all: list, then puts binaries in your $HOME/bin
# ----------------------------------------------------------------------------
#                              RCS Information
# ----------------------------------------------------------------------------
#   $Revision: 1.1 $
#     $Author: informix $
#      $State: Exp $
#       $Date: 1999/07/09 16:41:43 $
#     $Locker:  $
#        $Log: html_idx_ccx.mk,v $
#        Revision 1.1  1999/07/09 16:41:43  informix
#        Initial revision
#
# ---------------------------------------------------------------------------
#                        Copyright (C) 1996, Tim Schaefer 
# ----------------------------- All Rights Reserved ------------------------- #
###############################################################################
     INFDIR=${INFORMIXDIR}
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
.SUFFIXES:  .per .per~ .frm .a .o .c .c~ .ec .4gl~ .4gl .4go

.per.frm:
	@echo "------------------------------------------- .per.frm"
	$(FORMFGL) $(FORMFLAGS) $<

.ec.o:
	@echo "------------------------------------------- .ec.o"
	$(ESQL) -c $(CFLAGS) $*.ec 2>&1
	$(RM) $*.c 

.c.o:
	@echo "------------------------------------------- .c.o"
	$(CC) -c $(CFLAGS) $*.c 2>&1

.4gl.o:
	@echo "------------------------------------------- .4gl.o"
	$(C4GL) $(C4GLFLAGS) -c $<
	$(RM) $*.c $*.ec

.4gl.4go:
	@echo "------------------------------------------- .4gl.4go"
	$(FGLPC) $< 
###############################################################################

all : html_idx_ccx  

${HOME}/bin: ${HOME}
	mkdir ${HOME}/bin

bin: ${HOME}/bin html_idx_ccx  
	mv html_idx_ccx   ${HOME}/bin

rds :  

#################### html_lib.o #################### 
html_lib.o : html_lib.ec  
	$(ESQL) -c html_lib.ec 
	$(RM) html_lib.c


#################### html_idx_ccx #################### 
html_idx_ccx : html_idx_ccx.o  html_lib.o  
	$(ESQL) $(CFLAGS) html_idx_ccx.o html_lib.o  -o html_idx_ccx

html_idx_ccx.o : html_idx_ccx.ec

