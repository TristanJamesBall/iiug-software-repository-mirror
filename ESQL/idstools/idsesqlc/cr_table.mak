###############################################################################
# --------------------------------------------------------------------------- #
#     PROGRAM: cr_table.mak
#     CREATED: Fri May 30 07:29:13 EDT 1997
# DESCRIPTION: Makefile for 
#      AUTHOR: Tim Schaefer
#     LOGNAME: mks
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#        $Id: cr_table.mak,v 1.2 1997-06-02 23:38:18-04 inxutil Exp $
#  $Revision: 1.2 $
#    $Author: inxutil $
#     $State: Exp $
#      $Date: 1997-06-02 23:38:18-04 $
#    $Locker:  $
#       $Log: cr_table.mak,v $
#       Revision 1.2  1997-06-02 23:38:18-04  inxutil
#       corrected dependency errors
#
#       Revision 1.1  1997-06-01 12:22:38-04  inxutil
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

EXE= cr_table.exe

EC_SRC= cr_table.ec inx_lib.ec cnvt_type.ec 

ECOBJS= cr_table.obj inx_lib.obj cnvt_type.obj 

all: $(COBJS) $(ECOBJS) $(GLOBALS) $(EXE) 

$(EXE): $(GLOBALS) $(COBJS) $(ECOBJS) $(GLOBALS)
	$(EC_COMPILE) 
	$(LS) -l $(EXE)

$(STRIP): $(EXE)
	$(STRIP) $(EXE)
	$(LS) -l $(EXE)


cr_table.obj: cr_table.ec $(GLOBALS)
inx_lib.obj: inx_lib.ec $(GLOBALS)
cnvt_type.obj: cnvt_type.ec $(GLOBALS)
