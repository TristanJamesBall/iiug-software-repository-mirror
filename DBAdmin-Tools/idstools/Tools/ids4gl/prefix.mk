##########################################################################
#  PROGRAM: prefix.mk
#   LATEST: Tue May 24 11:32:43 EDT 1994
#   AUTHOR:  Tim Schaefer, 
#            Copyright 1991, 1992, 1993, 1994 ALL RIGHTS RESERVED
#  -------------------------------------------------------------------
#      $Author: informix $
#        $Date: 1999/07/24 00:21:47 $
#     $Modtime:$
#         $Log: prefix.mk,v $
#         Revision 1.1  1999/07/24 00:21:47  informix
#         Initial revision
#
#  -------------------------------------------------------------------
#############################################################################
.SUFFIXES:   .a .o .c .c~ 

.c~.c:
	${GET} ${GFLAGS} $<

.c.o:
	@echo "--------------------------------- .c.o"
	$(CC) -c $(CFLAGS) $*.c 2>&1

.c.a:
	@echo "--------------------------------- .c.a"
	$(CC) -c $(CFLAGS) $*.c 2>&1
	$(AR) $(ARFLAGS) $@ $*.o
	rm -f $*.o

#########################################################################
     CC=cc -O 
     RM=/bin/rm 
#########################################################################

EXE= prefix 

FILES= prefix.c  

COBJS= prefix.o 

all: $(EXE) install

install: $(EXE)
	mv $(EXE) $(INX_UTIL)

$(EXE): $(COBJS) 
	$(CC) -o $(EXE)  $(COBJS)
	ls -l $(EXE)
	strip $(EXE)
	ls -l $(EXE)

