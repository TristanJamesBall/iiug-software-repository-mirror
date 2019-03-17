# @(#)$Id: dbldfmt.mk,v 1.4 1997/09/03 20:49:18 johnl Exp $
#
# Makefile for dbldfmt

CCFLAGS   = -O
CFLAGS    = ${CPPFLAGS} ${CCFLAGS}
CPPFLAGS  =
LDFLAGS   =
LIBRARIES =
MAKEFILE  = dbldfmt.mk
MKDEP     = mkdep -f${MAKEFILE}
PROGRAM   = dbldfmt
RM        = rm -f

FILES_C = \
	dbldfmt.c \
	emalloc.c \
	filter.c \
	range.c \
	stderr.c

FILES_O = ${FILES_C:.c=.o}

FILES_H = \
	debug.h \
	emalloc.h \
	filter.h \
	getopt.h \
	range.h \
	stderr.h

all:	${PROGRAM}

${PROGRAM}:	${FILES_O}
	${CC} ${CFLAGS} -o $@ ${LDFLAGS} ${FILES_O} ${LIBRARIES}

depend:	${FILES_C}
	${MKDEP} ${CPPFLAGS} ${FILES_C}

clean:
	${RM} ${FILES_O} ${PROGRAM}

# DO NOT DELETE THIS LINE -- makedep depends on it

dbldfmt.o: dbldfmt.c emalloc.h filter.h getopt.h stderr.h range.h
emalloc.o: debug.h emalloc.c emalloc.h stderr.h
filter.o: filter.c filter.h stderr.h
range.o: range.c range.h
stderr.o: stderr.c stderr.h
