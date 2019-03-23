###############################################################################
# --------------------------------------------------------------------------- #
#     PROGRAM: db_ccx.mak
#     CREATED: Thu May 29 22:37:40 EDT 1997
# DESCRIPTION: Makefile for 
#      AUTHOR: Tim Schaefer
#     LOGNAME: mks
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#        $Id: db_ccx.mak,v 1.2 1997-06-02 08:25:13-04 inxutil Exp $
#  $Revision: 1.2 $
#    $Author: inxutil $
#     $State: Exp $
#      $Date: 1997-06-02 08:25:13-04 $
#    $Locker:  $
#       $Log: db_ccx.mak,v $
#       Revision 1.2  1997-06-02 08:25:13-04  inxutil
#       corrected dependency on inx_lib.o
#
#       Revision 1.1  1997-06-01 12:22:39-04  inxutil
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
# EC_OTO=other oects 
EC_FLAGS=
EC_LIBS=
EC_LOG=
EC_OTC=$(C_SRC)
EC_OTO=$(COBJS)
ESQL=esql 
EC_COMPILE=$(ESQL) $(ESQL_FLAGS) $(ECOBJS) $(ESQL_LIBS) $(ESQL_LOG) $(EC_OTO) $(EC_OTC) -o $(EXE)


.SUFFIXES:
.SUFFIXES: .ec .o

.ec.o:
	@echo "------------------------------------------- .ec.o"
	@rm -f $*.c
	$(ESQL) $(MY_INCL) -c $*.ec
	@rm -f $*.c
	@rm -f $*.c_

#########################################################################
EXE= db_ccx

EC_SRC= db_ccx.ec inx_lib.ec cnvt_type.ec 

ECOBJS= db_ccx.o inx_lib.o cnvt_type.o 

all: $(COBJS) $(ECOBJS) $(GLOBALS) $(EXE) 

$(EXE): $(GLOBALS) $(COBJS) $(ECOBJS)
	$(EC_COMPILE) 
	$(LS) -l $(EXE)
	$(STRIP) $(EXE)

$(STRIP): $(EXE)
	$(STRIP) $(EXE)
	$(LS) -l $(EXE)

db_ccx.o: db_ccx.ec $(GLOBALS)
inx_lib.o: inx_lib.ec $(GLOBALS)
cnvt_type.o: cnvt_type.ec $(GLOBALS)
