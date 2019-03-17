###############################################################################
# --------------------------------------------------------------------------- #
#     PROGRAM: db_indexes.mak
#     CREATED: Sat May 31 10:02:48 EDT 1997
# DESCRIPTION: Makefile for 
#      AUTHOR: Tim Schaefer
#     LOGNAME: mks
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#        $Id: db_indexes.mak,v 1.2 1997-06-02 08:25:40-04 inxutil Exp inxutil $
#  $Revision: 1.2 $
#    $Author: inxutil $
#     $State: Exp $
#      $Date: 1997-06-02 08:25:40-04 $
#    $Locker: inxutil $
#       $Log: db_indexes.mak,v $
#       Revision 1.2  1997-06-02 08:25:40-04  inxutil
#       corrected dependency on inx_lib.obj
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


EXE= db_indexes.exe 



EC_SRC= db_indexes.ec cnvt_type.ec inx_lib.ec 


ECOBJS= db_indexes.obj cnvt_type.obj inx_lib.obj 




all: $(COBJS) $(ECOBJS) $(GLOBALS) $(EXE) 

$(EXE): $(GLOBALS) $(COBJS) $(ECOBJS)
	$(EC_COMPILE) 
	$(LS) -l $(EXE)

$(STRIP): $(EXE)
	$(STRIP) $(EXE)
	$(LS) -l $(EXE)


db_indexes.obj: db_indexes.ec $(GLOBALS)
cnvt_type.obj: cnvt_type.ec $(GLOBALS)
inx_lib.obj: inx_lib.ec $(GLOBALS)
