#	$Id: mkproc.mk,v 1.1 1998/05/14 20:56:42 jleffler Exp $
#
#	Makefile for MKPROC command

CC        = gcc
XFLAGS    = -Wall -Wshadow -Wstrict-prototypes -Wmissing-prototypes

#CC        = cc -g
#XFLAGS    =

ESQL       = INFORMIXC="${CC}" ${ESQL_CMD}
ESQL_CMD   = esql
ECFLAGS    =

RM        = rm -f
OFLAGS    = -O
PFLAGS    = -D_POSIX_SOURCE -D_POSIX_C_SOURCE=199309
INC1      = ${INFORMIXDIR}/incl/esql
INC2      = ${INFORMIXDIR}/incl
INCDIRS   = -I${INC1} -I${INC2}
STRIP     = -s
LDFLAGS   = ${STRIP}
CFLAGS    = ${SFLAGS} ${INCDIRS} ${OFLAGS} ${XFLAGS} ${PFLAGS}

.SUFFIXES:
.SUFFIXES: .ec .c .o

.ec.o:
	${ESQL} -c ${ECFLAGS} ${CFLAGS} $*.ec
	${RM} $*.c

PROGRAM = mkproc
FILES.o = mkproc.o stderr.o

all:	${PROGRAM}

${PROGRAM}:	${FILES.o}
	${ESQL} -o $@ ${FILES.o} ${LDFLAGS}

clean:
	${RM} ${PROGRAM} ${FILES.o}
