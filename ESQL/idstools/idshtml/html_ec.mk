###############################################################################
#     PROGRAM: html_ec.mk
#     CREATED: Mon Jan 20 15:00:47 EST 1997
# DESCRIPTION: Makefile 
#      AUTHOR: Tim Schaefer
#     LOGNAME: tschaefe
#        NOTE: This makefile was generated using grnd_mk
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
#   $Revision: 1.2 $
#     $Author: informix $
#      $State: Exp $
#       $Date: 1999/09/10 00:53:11 $
#     $Locker:  $
#        $Log: html_ec.mk,v $
#        Revision 1.2  1999/09/10 00:53:11  informix
#        Minor changes for release.
#
#        Revision 1.1  1999/07/09 16:41:36  informix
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

all : html_ccx html_constr html_index html_table html_idx_ccx html_sub_ccx  

bin: html_ccx html_constr html_index html_table html_idx_ccx html_sub_ccx  
	mv html_ccx html_constr html_index html_table html_idx_ccx html_sub_ccx   $(HOME)/bin

#################### html_lib.o #################### 
html_lib.o : html_lib.ec  
	$(ESQL) -c html_lib.ec 
	$(RM) html_lib.c


#################### html_ccx #################### 
html_ccx : html_ccx.o  html_lib.o  
	$(ESQL) $(CFLAGS) html_ccx.o html_lib.o  -o html_ccx
	$(STRIP) html_ccx

html_ccx.o : html_ccx.ec


#################### html_constr #################### 
html_constr : html_constr.o  html_lib.o  
	$(ESQL) $(CFLAGS) html_constr.o html_lib.o  -o html_constr
	$(STRIP) html_constr

html_constr.o : html_constr.ec


#################### html_index #################### 
html_index : html_index.o  html_lib.o  
	$(ESQL) $(CFLAGS) html_index.o html_lib.o  -o html_index
	$(STRIP) html_index

html_index.o : html_index.ec


#################### html_table #################### 
html_table : html_table.o  html_lib.o  
	$(ESQL) $(CFLAGS) html_table.o html_lib.o  -o html_table
	$(STRIP) html_table

html_table.o : html_table.ec


#################### html_idx_ccx #################### 
html_idx_ccx : html_idx_ccx.o  html_lib.o  
	$(ESQL) $(CFLAGS) html_idx_ccx.o html_lib.o  -o html_idx_ccx
	$(STRIP) html_idx_ccx

html_idx_ccx.o : html_idx_ccx.ec


#################### html_sub_ccx #################### 
html_sub_ccx : html_sub_ccx.o  html_lib.o  
	$(ESQL) $(CFLAGS) html_sub_ccx.o html_lib.o  -o html_sub_ccx
	$(STRIP) html_sub_ccx

html_sub_ccx.o : html_sub_ccx.ec

