###############################################################################
# --------------------------------------------------------------------------- #
#     PROGRAM: db_tab3.mak
#     CREATED: Thu May 29 16:50:02 EDT 1997
# DESCRIPTION: Makefile for 
#      AUTHOR: Tim Schaefer
#     LOGNAME: mks
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#        $Id: db_tab3.mak,v 1.1 1997-06-01 12:22:42-04 inxutil Exp $
#  $Revision: 1.1 $
#    $Author: inxutil $
#     $State: Exp $
#      $Date: 1997-06-01 12:22:42-04 $
#    $Locker:  $
#       $Log: db_tab3.mak,v $
#       Revision 1.1  1997-06-01 12:22:42-04  inxutil
#       Initial revision
#
# --------------------------------------------------------------------------- #
#              Copyright (C) 1997, Tim Schaefer, All rights reserved  :-)
# ----------------------------- All Rights Reserved ------------------------- #
###############################################################################

INFDIR=$(INFORMIXDIR) 

CAT=cat
RM=rm -f
LS=ls
STRIP=strip
CHMOD=chmod
GET=get
EX_PERMS=755
GET_FILES=get_pvcs
DOC_FILES=doc_files
FILE_LIST=.list
MYLIBS=
CFLAGS=-O 
ITOOLS=$(INFDIR)/incl/tools
IESQLC=$(INFDIR)/incl/esql
CC=cc -I$(INFDIR)/incl -I$(ITOOLS) -I$(IESQLC) $(MY_INCL)


# EC_LIBS=my libraries
# EC_LOG=-log .log
# EC_OTC=other c programs
# EC_OTO=other objects 
EC_FLAGS=
EC_LIBS=
EC_LOG=
EC_OTC=$(C_SRC)
EC_OTO=$(COBJS)
ESQL=esql 
EC_COMPILE=$(ESQL) $(ESQL_FLAGS) $(ECOBJS) $(ESQL_LIBS) $(ESQL_LOG) $(EC_OTO) $(EC_OTC) -o $(EXE)


.SUFFIXES:
.SUFFIXES: .ec .obj

.ec.obj:
	@echo "------------------------------------------- .ec.obj"
	@rm -f $*.c
	$(ESQL) $(MY_INCL) -c $*.ec
	@rm -f $*.c
	@rm -f $*.c_



#########################################################################

GLOBALS=cnvt_type.h


EXE= db_tab3.exe



EC_SRC= cnvt_type.ec db_tab3.ec 


MY_INCL= -Icnvt_type.h 


ECOBJS= cnvt_type.obj db_tab3.obj 




all: $(COBJS) $(ECOBJS) $(GLOBALS) $(EXE) 

$(EXE): $(GLOBALS) $(COBJS) $(ECOBJS)
	$(EC_COMPILE) 
	$(LS) -l $(EXE)

$(STRIP): $(EXE)
	$(STRIP) $(EXE)
	$(LS) -l $(EXE)


cnvt_type.obj: cnvt_type.ec $(GLOBALS)
db_tab3.obj: db_tab3.ec $(GLOBALS)
