# Makefile for the tclsql library
SHELL=/bin/sh

MAKEDIR = /usr5/src/Make

include $(MAKEDIR)/global-vars.mk


LIB = libtclsql.a
TCLLIBS = tclsql.tlib
CFILES = init.c tclFuncs.c tclDecimal.c misc.c
ECFILES = sqlFuncs.ec sqlFuncsP.ec
HFILES = tclsql.h tclsqlP.h sqlFuncs.h sqlFuncsP.h
SQLFILES = 
MKFILES = rules.mk	\
	symbols.mk
LIBOBJS = $(LIB)(tclFuncs.o) $(LIB)(sqlFuncs.o) $(LIB)(sqlFuncsP.o) $(LIB)(init.o) $(LIB)(tclDecimal.o) $(LIB)(misc.o)
PRJINCLDIR = .
INCLDIR = /usr5/local/include
ADDCFLAGS = -I/usr/informix/incl

include $(MAKEDIR)/lib.mk
CC = cc -O
CFLAGS = -I/usr/informix/incl -I/usr5/local/include
LDFLAGS=-s

$(LIB)(sqlFuncs.o) :	sqlFuncs.ec $(PRJINCLDIR)/tclsql.h $(INCLDIR)/tcl.h
$(LIB)(sqlFuncsP.o) :	sqlFuncsP.ec $(PRJINCLDIR)/tclsql.h $(INCLDIR)/tcl.h
$(LIB)(init.o) :	init.c $(PRJINCLDIR)/tclsql.h $(INCLDIR)/tcl.h


install:
	cp $(LIB) /usr/local/lib
	chmod 664 /usr/local/lib/libtclsql.a
	cp tclsql.h /usr/local/include
	chmod 444 /usr/local/include/tclsql.h
	cp tclsql.tlib /usr/local/tcl
	chmod 444 /usr/local/tcl/tclsql.tlib
