#	@(#)$Id: isextract.mk,v 1.1 2000/05/30 19:19:45 jleffler Exp $
#
#	Makefile for ISEXTRACT program

include esql.mk

FILES.h	= \
	debug.h \
	decsci.h \
	emalloc.h \
	esql4_00.h \
	esql4_10.h \
	esql5_00.h \
	esql7_20.h \
	esql_ius.h \
	esqlc.h \
	esqllib.h \
	filter.h \
	getopt.h \
	range.h \
	stderr.h \
	stldint.h

FILES.c =  \
	decsci.c \
	ldsint1.c \
	ldsint2.c \
	ldsint4.c \
	lduint1.c \
	lduint2.c \
	lduint4.c \
	ldchar.c \
	lddouble.c \
	ldfloat.c \
	ldstdec.c \
	ldsint8.c \
	lduint8.c \
	emalloc.c \
	filter.c \
	range.c \
	stderr.c

FILES.ec = isextract.ec

FILES.o = ${FILES.c:.c=.o} ${FILES.ec:.ec=.o}

PROGRAM = isextract

UFLAGS =
OFLAGS = -O
DFLAGS = # -DNO_EIGHTBYTE_INTEGERS
IFLAGS = -I${INFORMIXDIR}/incl/esql

CFLAGS = ${UFLAGS} ${OFLAGS} ${IFLAGS}

all:	${PROGRAM}

${PROGRAM}:	${FILES.o}
	${ESQL} -o $@ ${FILES.o}
