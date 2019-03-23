#	@(#)$Id: Makefile,v 1.5 1999/03/16 19:16:29 jleffler Exp $
#
#	Makefile for ESQL++ Test Application

CPLUSPLUS = g++
CPP_FLAGS = # -DISO_HEADERS
CPP_OBJ   = ${CPP_SRC:.cc=.o}
CPP_SRC   = testcpp.cc
C_OBJ     = ${C_SRC:.c=.o}
C_SRC     = testc.c
DEBRIS    = a.out core *.rej *.orig
ESQL      = INFORMIXC="${CPLUSPLUS}" ${ESQL_CMD}
ESQLJUNK  = ${ESQLSRC:.ec=.c} ${ESQLSRC:.ec=.cc}
ESQLOBJ   = ${ESQLSRC:.ec=.o}
ESQLSRC   = testmain.ec testsub.ec
ESQL_CMD  = esql++
RM        = rm -f
TESTAPP   = testapp

.SUFFIXES:
.SUFFIXES: .ec .cc .c .o

.cc.o:
	${CC} -c $*.c

.cc.o:
	${CPLUSPLUS} ${CPP_FLAGS} -c $*.cc

.ec.o:
	${ESQL} ${CPP_FLAGS} -c $*.ec
	${RM} $*.c $*.cc

all: ${TESTAPP}

${TESTAPP}:	${ESQLOBJ} ${CPP_OBJ} ${C_OBJ}
	${ESQL} -o $@ ${ESQLOBJ} ${CPP_OBJ} ${C_OBJ}

clean:
	${RM} ${TESTAPP} ${ESQLOBJ} ${ESQLJUNK} ${DEBRIS} ${CPP_OBJ} ${C_OBJ}
