#	@(#)makefile	7.1 90/08/23
#
#   @(#)Manually hacked 1997-10-07
#
#	@(#)Built by: FGLBLD Version 6.08 (01/12/1989) (Makefile)
#
#	Program: spi

######################
# Definitions
######################

include informix.mk

ESQL = $(C4GL)

RANLIB=ranlib
LIBDIR=.
LIBRARY=${LIBDIR}/libdlist.a
LDFLAGS=${LIBRARY} -s

# Add popstr.o to the library object files if using an old (pre-4.12)
# version of I4GL.
#	${LIBRARY}(popstr.o)\
#

LIBOBJECT=\
	${LIBRARY}(basedir.o)\
	${LIBRARY}(checkint.o)\
	${LIBRARY}(dbexpln.o)\
	${LIBRARY}(dbtype.o)\
	${LIBRARY}(dlist.o)\
	${LIBRARY}(dliststr.o)\
	${LIBRARY}(helpfile.o)\
	${LIBRARY}(incdec.o)\
	${LIBRARY}(interr.o)\
	${LIBRARY}(ldint.o)\
	${LIBRARY}(mkfile.o)\
	${LIBRARY}(msgtext.o)\
	${LIBRARY}(nxtfield.o)\
	${LIBRARY}(openlog.o)\
	${LIBRARY}(repdest.o)\
	${LIBRARY}(report.o)\
	${LIBRARY}(reptype.o)\
	${LIBRARY}(scrdump.o)\
	${LIBRARY}(scrndump.o)\
	${LIBRARY}(security.o)\
	${LIBRARY}(shell.o)\
	${LIBRARY}(stdopt.o)\
	${LIBRARY}(translog.o)\
	${LIBRARY}(uname.o)

#
# The complete D-list library would contain the following 4 object
# files instead of just the one listed above.
#	${LIBRARY}(dlistint.o)\
#	${LIBRARY}(dliststr.o)\
#	${LIBRARY}(dlistdec.o)\
#	${LIBRARY}(dlistdbl.o)\
#	This comment is necessary on Xenix -- do not ask why

FILES.o=\
	spig.o\
	spic.o\
	spii.o\
	spi1.o\
	spi2.o\
	spi3.o\
	spim.o\
	spir.o\
	spiw.o

FILES.4go=${FILES.o:.o=.4go}

STDFILES.4go=\
	incdec.4go\
	interr.4go\
	nxtfield.4go\
	reptype.4go\
	shell.4go\
	checkint.4go\
	translog.4go\
	repdest.4go\
	scrndump.4go\
	security.4go\
	stdopt.4go

FILES.frm=\
	spi1.frm\
	spi2.frm\
	spi3.frm\
	repdest.frm\
	scrndump.frm

FILES.iem=\
	spi.iem

######################
# Rules
######################

.PRECIOUS:	${LIBRARY}

null:	rds

all:
	@echo "Use: make -f spi.mk rds    for I4GL-RDS"
	@echo "Use: make -f spi.mk c4gl   for I4GL-C"

rds:	spi.4gi ${FILES.iem} ${FILES.frm}
	@echo "You must use a custom runner with the D-List code etc. in it"

c4gl:	${LIBRARY} spi ${FILES.iem} ${FILES.frm}

spi.4gi:	${FILES.4go} ${STDFILES.4go}
	cat ${FILES.4go} ${STDFILES.4go} >$@

spi:	${FILES.o} ${LIBRARY}
	${C4GL} -o $@ ${FILES.o} ${LDFLAGS}

spic.4go spic.o:	spig.4gl
spii.4go spii.o:	spig.4gl
spim.4go spim.o:	spig.4gl
spir.4go spir.o:	spig.4gl
spi1.4go spi1.o:	spig.4gl
spi2.4go spi2.o:	spig.4gl
spi3.4go spi3.o:	spig.4gl

${LIBRARY}:	${LIBOBJECT}
	-${RANLIB} ${LIBRARY}

dlist.o		${LIBRARY}(dlist.o):	dlist.h
dliststr.o	${LIBRARY}(dliststr.o):	dlist.h
#	${LIBRARY}(dlistint.o):	dlist.h
#	${LIBRARY}(dliststr.o):	dlist.h
#	${LIBRARY}(dlistdec.o):	dlist.h
#	${LIBRARY}(dlistdbl.o):	dlist.h
