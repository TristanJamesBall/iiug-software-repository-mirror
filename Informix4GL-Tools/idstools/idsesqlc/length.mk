##########################################################################
#  PROGRAM: length.mk
#   LATEST: Tue May 24 11:28:02 EDT 1994
#   AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
#            Copyright 1991, 1992, 1993, 1994 ALL RIGHTS RESERVED
#            No warranty expressed or implied.  This program remains the
#            property of Tim Schaefer and The Computer Business Company.
#            You are hereby granted a license to use this program.  You
#            may not reproduce, sell, distribute, publish, circulate, or 
#            commercially exploit the program(s), or any portion thereof,
#            without the written consent of Tim Schaefer and/or The Computer
#            Business Company.  This software is being made available to 
#            you "as is", and Tim Schaefer and TCBC are not liable for 
#            any damages or loss from the use of this program.  
#            Use of this program constitutes an agreement with these terms.
#----------------------------------------------------------------------------
#                              RCS Information
#----------------------------------------------------------------------------
#   $Revision: 1.1 $
#     $Author: inxutil $
#      $State: Exp $
#       $Date: 1997-06-01 12:22:54-04 $
#     $Locker:  $
#        $Log: length.mk,v $
#        Revision 1.1  1997-06-01 12:22:54-04  inxutil
#        Initial revision
#
#-----------------------------------------------------------------------------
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
EXE=length 

FILES=length.c  

COBJS=length.o 

all: $(EXE)  

$(EXE): $(COBJS) 
	$(CC) -o $(EXE)  $(COBJS)
	ls -l $(EXE)
	strip $(EXE)
	ls -l $(EXE)

length: length.o

length.o: length.c
