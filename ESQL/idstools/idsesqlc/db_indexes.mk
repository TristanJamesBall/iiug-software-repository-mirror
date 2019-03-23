###############################################################################
# --------------------------------------------------------------------------- #
#     PROGRAM: db_indexes.mk
#     CREATED: Sat May 31 12:45:56 EDT 1997
# DESCRIPTION: Makefile for db_indexes.exe 
#      AUTHOR: Tim Schaefer
#     LOGNAME: mks
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#        $Id: db_indexes.mk,v 1.2 1997-06-02 08:27:15-04 inxutil Exp $
#  $Revision: 1.2 $
#    $Author: inxutil $
#     $State: Exp $
#      $Date: 1997-06-02 08:27:15-04 $
#    $Locker:  $
#       $Log: db_indexes.mk,v $
#       Revision 1.2  1997-06-02 08:27:15-04  inxutil
#       corrected dependency on inx_lib.o
#
#       Revision 1.1  1997-06-01 12:22:40-04  inxutil
#       Initial revision
#
# --------------------------------------------------------------------------- #
#              Copyright (C) 1995, Tim Schaefer, All rights reserved  :-)
# ----------------------------- All Rights Reserved ------------------------- #
###############################################################################
     INFDIR=${INFORMIXDIR}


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
  FILE_LIST=db_indexes.exe .list
   # MY_INCL=
     MYLIBS=
     CFLAGS=-O 
     ITOOLS=$(INFDIR)/incl/tools
     IESQLC=$(INFDIR)/incl/esql
         CC=cc -I$(INFDIR)/incl -I$(ITOOLS) -I$(IESQLC) $(MY_INCL)

   EC_FLAGS=
  #  EC_LIBS=my libraries
     EC_LIBS=
  #  EC_LOG=-log db_indexes.exe .log
     EC_LOG=
  #  EC_OTC=other c programs
     EC_OTC=$(C_SRC)
  #  EC_OTO=other objects 
     EC_OTO=$(COBJS)
     ESQL=esql -s
 EC_COMPILE=$(ESQL) $(ESQL_FLAGS) $(ECOBJS) $(ESQL_LIBS) $(ESQL_LOG) $(EC_OTO) $(EC_OTC) -o $(EXE)


.SUFFIXES:
.SUFFIXES: .ec .o

.ec.o:
	@echo "------------------------------------------- .ec.o"
	@rm -f $*.c
	$(ESQL) $(MY_INCL) -c $*.ec 2>&1
	@rm -f $*.c

#########################################################################
EXE= db_indexes

EC_SRC=db_indexes.ec cnvt_type.ec inx_lib.ec 

ECOBJS=db_indexes.o cnvt_type.o inx_lib.o 

all: $(COBJS) $(ECOBJS) $(GLOBALS) $(EXE) 

$(EXE): $(GLOBALS) $(COBJS) $(ECOBJS)
	$(EC_COMPILE) 
	$(LS) -l $(EXE)

db_indexes.o: db_indexes.ec $(GLOBALS)
cnvt_type.o: cnvt_type.ec $(GLOBALS)
inx_lib.o: inx_lib.ec $(GLOBALS)
