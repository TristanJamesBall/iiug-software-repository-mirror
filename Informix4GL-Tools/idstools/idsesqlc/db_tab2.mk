###############################################################################
# --------------------------------------------------------------------------- #
#     PROGRAM: db_tab2.mk
#     CREATED: Tue Nov 28 15:03:54 EST 1995
# DESCRIPTION: Makefile for db_tab2
#      AUTHOR: Tim Schaefer
#     LOGNAME: tschaefe
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#        $Id: db_tab2.mk,v 1.1 1997-06-01 12:22:41-04 inxutil Exp $
#  $Revision: 1.1 $
#    $Author: inxutil $
#     $State: Exp $
#      $Date: 1997-06-01 12:22:41-04 $
#    $Locker:  $
#       $Log: db_tab2.mk,v $
#       Revision 1.1  1997-06-01 12:22:41-04  inxutil
#       Initial revision
#
#---------------------------------------------------------------------------- #
#              Copyright (C) 1995, Tim Schaefer, All rights reserved  :-)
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
  FILE_LIST=db_tab2.list
   # MY_INCL=
     MYLIBS=
     CFLAGS=-O 
     ITOOLS=$(INFDIR)/incl/tools
     IESQLC=$(INFDIR)/incl/esql
         CC=cc -I$(INFDIR)/incl -I$(ITOOLS) -I$(IESQLC) $(MY_INCL)

   EC_FLAGS=
  #  EC_LIBS=my libraries
     EC_LIBS=
  #  EC_LOG=-log db_tab2.log
     EC_LOG=
  #  EC_OTC=other c programs
     EC_OTC=$(C_SRC)
  #  EC_OTO=other objects 
     EC_OTO=$(COBJS)
     ESQL=esql
 EC_COMPILE=$(ESQL) $(ESQL_FLAGS) $(ECOBJS) $(ESQL_LIBS) $(ESQL_LOG) $(EC_OTO) $(EC_OTC) -o $(EXE)


.SUFFIXES:
.SUFFIXES: .ec .o

.ec.o:
	@echo "------------------------------------------- .ec.o"
	@rm -f $*.c
	$(ESQL) $(MY_INCL) -c $*.ec 2>&1
	@rm -f $*.c



#########################################################################

EXE= db_tab2

EC_SRC= cnvt_type.ec db_tab2.ec 

ECOBJS= cnvt_type.o db_tab2.o 

all: $(COBJS) $(ECOBJS) $(GLOBALS) $(EXE) 

$(EXE): $(GLOBALS) $(FOBJS) $(COBJS) $(ECOBJS)
	$(EC_COMPILE) 
	$(LS) -l $(EXE)


cnvt_type.o: cnvt_type.ec $(GLOBALS)
db_tab2.o: db_tab2.ec $(GLOBALS)
