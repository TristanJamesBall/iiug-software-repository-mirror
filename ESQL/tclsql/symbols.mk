#
#	-----	default CFLAGS						-----
#
EsqlC = ${INFORMIXDIR}/lib/esqlc
CC = gcc -O2 -traditional -nostdinc -I/usr/include
CFLAGS = $(EsqlIncludeDir) -I/usr/local/include
LDFLAGS=-s

#
#       -----   FILES MACROS                                            -----
#
TCLLIBS = tclsql.tlib
CFILES = init.c tclFuncs.c tclDecimal.c misc.c
ECFILES = sqlFuncs.ec sqlFuncsP.ec
HFILES = tclsql.h tclsqlP.h sqlFuncs.h sqlFuncsP.h
SQLFILES = 
MKFILES = rules.mk	\
	symbols.mk

#
#       -----   list of files to put in the library			-----
#
LIBFILES = $(LIBRARY)(misc.o) \
        $(LIBRARY)(tclDecimal.o)	\
	$(LIBRARY)(init.o)	\
	$(LIBRARY)(sqlFuncs.o) \
	$(LIBRARY)(sqlFuncsP.o) \
        $(LIBRARY)(tclFuncs.o)

#
#	-----	required for uucp					-----
#
UUDIR	= /usr5/src/tclsql
UUFILE	= lib.prg.cpz

