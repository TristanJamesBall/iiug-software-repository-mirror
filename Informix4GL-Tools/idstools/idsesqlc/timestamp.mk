###############################################################################
# --------------------------------------------------------------------------- #
#     PROGRAM: timestamp.mk
#     CREATED: Fri Apr 18 13:52:10 EDT 1997
# DESCRIPTION: Makefile for timestamp
#      AUTHOR: Tim Schaefer
#     LOGNAME: informix
# ----------------------------------------------------------------------------
#                              RCS Information
# ----------------------------------------------------------------------------
#        $Id: timestamp.mk,v 1.1 1997-06-01 12:23:02-04 inxutil Exp $
#  $Revision: 1.1 $
#    $Author: inxutil $
#     $State: Exp $
#      $Date: 1997-06-01 12:23:02-04 $
#    $Locker:  $
#       $Log: timestamp.mk,v $
#       Revision 1.1  1997-06-01 12:23:02-04  inxutil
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
  FILE_LIST=timestamp.list
   # MY_INCL=
     MYLIBS=
     CFLAGS=-O 
     ITOOLS=$(INFDIR)/incl/tools
     IESQLC=$(INFDIR)/incl/esql
         CC=cc -I$(INFDIR)/incl -I$(ITOOLS) -I$(IESQLC) $(MY_INCL)

   EC_FLAGS=
  #  EC_LIBS=my libraries
     EC_LIBS=
  #  EC_LOG=-log timestamp.log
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
EXE= timestamp

EC_SRC= timestamp.ec 

ECOBJS= timestamp.o 

all: $(COBJS) $(ECOBJS) $(GLOBALS) $(EXE) 

$(EXE): $(GLOBALS) $(FOBJS) $(COBJS) $(ECOBJS)
	$(EC_COMPILE) 
	$(LS) -l $(EXE)


timestamp.o: timestamp.ec $(GLOBALS)
