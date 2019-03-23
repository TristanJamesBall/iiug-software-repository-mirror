###############################################################################
#     PROGRAM: mk_flat_sql.mk
#     CREATED: Thu Dec 26 13:55:03 EST 1996
# DESCRIPTION: Makefile 
#      AUTHOR: Tim Schaefer
#     LOGNAME: tschaefe
#        NOTE: This makefile was generated using grnd_mk
#   MAKE DATA: mk_flat_sqls.dat
#              grnd_mk mk_flat_sqls.dat mk_flat_sqls.mk
#       USAGE: make -f mk_flat_sqls.mk 
#              - makes all: list
#       USAGE: make -f mk_flat_sqls.mk file-name
#              - makes a particular binary - see the all: list for file-name
#       USAGE: make -f mk_flat_sqls.mk bin
#              - makes all: list, then puts binaries in your $HOME/bin
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#   $Revision: 1.1 $
#     $Author: inxutil $
#      $State: Exp $
#       $Date: 1997-06-01 12:22:45-04 $
#     $Locker:  $
#        $Log: mk_flat_sqls.mk,v $
#        Revision 1.1  1997-06-01 12:22:45-04  inxutil
#        Initial revision
#
#-----------------------------------------------------------------------------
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
.SUFFIXES:  .a .o .c .c~ .ec 

.ec.o:
	@echo "------------------------------------------- .ec.o"
	$(ESQL) -c $(CFLAGS) $*.ec 2>&1
	$(RM) $*.c 

.c.o:
	@echo "------------------------------------------- .c.o"
	$(CC) -c $(CFLAGS) $*.c 2>&1

###############################################################################

all : mk_flat_sql

LIBS=cnvt_type.o

#################### mk_flat_sqls #################### 
mk_flat_sql : mk_flat_sql.o  cnvt_type.o
	$(ESQL) $(CFLAGS) mk_flat_sql.o cnvt_type.o -o mk_flat_sql

mk_flat_sql.o : mk_flat_sql.ec $(LIBS)
cnvt_type.o : cnvt_type.ec

