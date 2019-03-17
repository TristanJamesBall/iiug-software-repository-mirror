#	@(#)$Id: chklock.mk,v 1.2 2000/09/27 22:03:08 jleffler Exp $
#
#	Makefile for CHKLOCK program

DEBRIS = a.out core

RM = rm -f

CHKLOCK.o = chklock.o
SETLOCK.o = setlock.o

FILES.o = \
	filter.o \
	getopt.o \
	stderr.o

PROGRAM1 = chklock
PROGRAM2 = setlock
PROGRAMS = ${PROGRAM1} ${PROGRAM2}

all:	${PROGRAMS}

${PROGRAM1}:	${CHKLOCK.o} ${FILES.o}
	${CC} -o $@ ${CHKLOCK.o} ${FILES.o}

${PROGRAM2}:	${SETLOCK.o} ${FILES.o}
	${CC} -o $@ ${SETLOCK.o} ${FILES.o}

clean:
	${RM} ${PROGRAMS} ${CHKLOCK.o} ${SETLOCK.o} ${FILES.o} ${DEBRIS}
