###############################################################################
#     PROGRAM: cr_dev_table.mk
#     CREATED: Thu Dec 26 11:51:21 EST 1996
# DESCRIPTION: Makefile 
#      AUTHOR: Tim Schaefer
#     LOGNAME: tschaefe
#        NOTE: This makefile was generated using grnd_mk
#   MAKE DATA: cr_dev_table.dat
#              grnd_mk cr_dev_table.dat cr_dev_table.mk
#       USAGE: make -f cr_dev_table.mk 
#              - makes all: list
#       USAGE: make -f cr_dev_table.mk file-name
#              - makes a particular binary - see the all: list for file-name
#       USAGE: make -f cr_dev_table.mk bin
#              - makes all: list, then puts binaries in your $HOME/bin
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#   $Revision: 1.1 $
#     $Author: inxutil $
#      $State: Exp $
#       $Date: 1997-06-01 12:22:38-04 $
#     $Locker:  $
#        $Log: cr_dev_table.mk,v $
#        Revision 1.1  1997-06-01 12:22:38-04  inxutil
#        Initial revision
#
#-----------------------------------------------------------------------------
# --------------------------------------------------------------------------- #
#                        Copyright (C) 1996, Tim Schaefer 
# ----------------------------- All Rights Reserved ------------------------- #
###############################################################################
     INFDIR=${INFORMIXDIR}
    FORMFGL=form4gl
   SFORMBLD=sformbld
  FORMFLAGS=-q
 SHLIB_PATH=$INFORMIXDIR/lib:$INFORMIXDIR/lib/esql:$SHLIB_PATH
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

EXE=cr_dev_table

all : $(EXE) 

#################### cnvt_type.o #################### 
cnvt_type.o : cnvt_type.ec    
	$(ESQL) -c cnvt_type.ec  
	$(RM) cnvt_type.c


#################### inx_lib.o #################### 
inx_lib.o : inx_lib.ec  cnvt_type.o  
	$(ESQL) -c inx_lib.ec cnvt_type.o 
	$(RM) inx_lib.c


#################### cr_dev_table #################### 
$(EXE) : cr_dev_table.o  cnvt_type.o inx_lib.o  
	$(ESQL) $(CFLAGS) cr_dev_table.o cnvt_type.o inx_lib.o  -o $(EXE)

cr_dev_table.o : cr_dev_table.ec

