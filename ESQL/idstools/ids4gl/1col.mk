###############################################################################
#     PROGRAM: 1col.mk
#      Latest: Fri Jul 23 19:56:10 EDT 1999
# DESCRIPTION: Makefile for 1col.4ge
#      AUTHOR: Tim Schaefer
# --------------------------- RCS LOG ---------------------------------------  
#     $Author: informix $
#       $Date: 1999/07/23 23:59:08 $
#    $Modtime:$
#        $Log: 1col.mk,v $
#        Revision 1.1  1999/07/23 23:59:08  informix
#        Initial revision
#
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
  FILE_LIST=$(EXE).list
     MYINCL=
     MYLIBS=
     CFLAGS=-O 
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
    KEEPFLG=-nokeep
#   LINEFLG=-nolinenos        # 6.02 and later or 4.14 and later only
    LINEFLG=
  OTHERARGS=$(CFLAGS)
  C4GLFLAGS=$(ANSIFLG) $(ANYFLG) $(OTHERARGS) $(CURSCOPE) $(AFLG) $(ZFLG) $(SHAREDFLG) $(KEEPFLG) $(LINEFLG) 

COMPILE=$(C4GL) $(C4GLFLAGS) $(GLOBALS) $(FOBJS) $(COBJS) -o $(EXE) $(MYLIBS)
#############################################################################


.SUFFIXES:
.SUFFIXES:  .per .per~ .frm .a .o .c .c~ .ec .4gl~ .4gl .4go

.per.frm:
	$(FORMFGL) $(FORMFLAGS) $<

.c.o:
	$(CC) -c $(CFLAGS) $*.c 2>&1

.4gl.o:
	$(C4GL) $(C4GLFLAGS) -c $<

.4gl.4go:
	$(FGLPC) $*.4gl


#########################################################################


    SFGI=S1col.4gi
    RUN_SH=R1col.sh
    DBG_SH=D1col.sh

    NFGO=R1col
    NFDB=D1col 
EXE= 1col.4ge
FILES= 1col.4gl  
C_SRC= fgiusr.c get_uid.c 

FOBJS= 1col.o 

FGOS = 1col.4go 


# COBJS= fgiusr.o get_uid.o 
COBJS= 
SFGOBJS = $(COBJS)



FRMS = 
all: $(COBJS) $(GLOBALS) $(FOBJS) $(EXE) $(FRMS) 

rds: $(FGOS) $(SFGI) $(RUN_SH) $(NFGO) $(NFDB) $(DBG_SH)

$(GET_FILES): $(FILES) $(PERS) $(C_SRC) $(GLOB_SRC)
	$(GET) $(FILES) $(PERS) $(C_SRC) $(GLOB_SRC)

$(DOC_FILES): $(FILES) $(PERS) $(C_SRC) $(GLOB_SRC)
	@echo $(FILES) $(PERS) $(C_SRC) $(GLOB_SRC) > $(FILE_LIST)

$(EXE): $(GLOBALS) $(FOBJS) $(COBJS)
	$(COMPILE) 
	$(LS) -l $(EXE)
	$(STRIP) $(EXE)
	$(LS) -l $(EXE)


$(FGOS): $(GLOB_SRC) $(FILES) 

$(SFGI): $(FGOS)
	$(CAT) $(FGOS) > $(SFGI)


$(NFGO): $(SFGOBJS)
	$(CFGLGO) $(SFGOBJS) -o $(NFGO) -s

$(NFDB): $(SFGOBJS)
	$(CFGLDB) $(SFGOBJS) -o $(NFDB) -s 

# Use this to re-create a new makefile with make_mk

$(MK_LISTS):   $(FILES) $(PERS) $(GLOB_SRC)
	@echo $(FILES) > fl.lst
	@echo $(PERS) > pl.lst
	@echo $(EXE) > ex.lst
	@echo $(GLOB_SRC) > gl.lst
	@echo $(C_SRC) > cl.lst


1col.o: 1col.4gl $(GLOBALS)

$(RUN_SH): $(NFGO) $(SFGI) 
	@echo "echo \" \" | awk ' { printf(\"%s %c%c%c\",\"$(NFGO) $(SFGI)\",36,64,10 ) > \"$(RUN_SH)\" } ' " > make_run.sh
	chmod 755  make_run.sh
	make_run.sh
	chmod 755  $(RUN_SH)
	rm make_run.sh

$(DBG_SH): $(NFDB) $(SFGI) 
	@echo "echo \" \" | awk ' { printf(\"%s %c%c%c\",\"$(NFDB) $(SFGI)\",36,64,10 ) > \"$(DBG_SH)\" } ' " > make_dbg.sh
	chmod 755  make_dbg.sh
	make_dbg.sh
	chmod 755  $(DBG_SH)
	rm make_dbg.sh


