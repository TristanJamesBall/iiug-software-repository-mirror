##########################################################################
#  PROGRAM: length.mk
#   LATEST: Tue May 24 11:28:02 EDT 1994
#   AUTHOR:  Tim Schaefer, 
#
#  -------------------------------------------------------------------
#      $Author: informix $
#        $Date: 1999/07/24 00:21:33 $
#     $Modtime:$
#         $Log: length.mk,v $
#         Revision 1.1  1999/07/24 00:21:33  informix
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

EXE= length 

FILES= length.c  

COBJS= length.o 

all: $(EXE)  install

install: $(EXE)
	mv $(EXE) $(INX_UTIL)

$(EXE): $(COBJS) 
	$(CC) -o $(EXE)  $(COBJS)
	ls -l $(EXE)
	strip $(EXE)
	ls -l $(EXE)

