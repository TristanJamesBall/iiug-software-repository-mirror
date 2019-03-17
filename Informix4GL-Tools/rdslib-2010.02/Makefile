#	@(#)$Id: Makefile,v 3.19 2010/09/05 01:44:49 jleffler Exp $
#
#	Semi-portable Makefile for RDSLIB Version 2010.02 (2010-09-04)

# Configuration information
SYSTEM     = SOLARIS_2x				# Name from config.h
STR_SYSTEM = Solaris 10				# Actual platform
AR_CMD     = /usr/ccs/bin/ar		# Actual 'ar' executable (/bin/ar, /usr/bin/ar)

DEBUG     = -DDEBUG					# To enable  extra diagnostic trace
DEBUG     = #						# To disable extra diagnostic trace
INC       = .
IFLAGS    = -I${INC}
OFLAGS    =	#						# "Other CFLAGS"
DEFINE1   = -DAR_CMD='"${AR_CMD}"'
DEFINE2   = -DSTR_SYSTEM='"(${STR_SYSTEM})"'
DEFINES   = ${DEBUG} -DSYSTEM=${SYSTEM} ${DEFINE1} ${DEFINE2}
OPTIMIZE  = -O
WFLAGS    = -Wall -Wstrict-prototypes -Wmissing-prototypes -pedantic -std=c99 -Werror
CFLAGS    = ${OPTIMIZE} ${IFLAGS} ${DEFINES} ${OFLAGS} ${WFLAGS}
LIBDIR    = .
LIB1      = ${LIBDIR}/librds.a
LIB2      = #-lmalloc					# Omit if not using libmalloc.a
LIBC      = #-lc_s						# Shared C library under I386_IX
LDFLAGS   = ${STRIP} ${LIB1} ${LIB2} ${LIBC}
STRIP     = #-s
LINT      = lint
LINTFLAGS = -DDEBUG
RANLIB    = : ranlib

MULTILINKFLAG = -M  # -M to pass; empty to fail

all:	${LIB1} rdsscan rdslib rdslink rdssplit p4gl # archive

test:	all
	${MAKE} -f test.mk MULTILINKFLAG=${MULTILINKFLAG} 2>&1 | tee test.log

# Add any files which should be in a standard library but aren't to MISSING.o
# Known examples: memmove() is not available on Pyramid boxes
# Provision is made for mkstemp() not being available - see source in Missing sub-directory
MISSING.o =

LIB1.o = \
		archive.o \
		bitmap.o \
		debug.o \
		dirname.o \
		efopen.o \
		emalloc.o \
		errerr1.o \
		errerr2.o \
		errhelp.o \
		estrdup.o \
		filterio.o \
		getopt.o \
		imageprt.o \
		ldint.o \
		ldlong.o \
		mkpath.o \
		pcode.o \
		rdsblock.o \
		signal.o \
		stderr.o \
		stdfilter.o \
		stint.o \
		stlong.o \
		symbol.o \
		vstrcpy.o \
		xdefs.o

LIB1.c = ${LIB1.o:.o=.c}

FILES.h = \
		archive.h \
		config.h \
		jlss.h \
		rdslib.h \
		rdsscan.h

inc:		${FILES.h}

lib:		${LIB1}

#########################
# RMK rules for library #
#########################
#${LIB1}:	${LIB1}(${LIB1.o})

##########################
# MAKE rules for library #
##########################
${LIB1}:	${LIB1.o}
	${AR} ${ARFLAGS} $@ $?
	${RANLIB} $@

RDSSCAN.o = \
		rdsscan.o \
		${MISSING.o}

RDSSCAN.c = ${RDSSCAN.o:.o=.c}

RDSLIB.o = \
		rdslib.o \
		${MISSING.o}

RDSLIB.c = ${RDSLIB.o:.o=.c}

RDSLINK.o = \
		rdslink.o \
		${MISSING.o}

RDSLINK.c = ${RDSLINK.o:.o=.c}

RDSSPLIT.o = \
		rdssplit.o \
		${MISSING.o}

RDSSPLIT.c = ${RDSSPLIT.o:.o=.c}

rdslib:	${RDSLIB.o} ${LIB1}
	${CC} ${CFLAGS} -o $@ ${RDSLIB.o} ${LDFLAGS}

rdslink:	${RDSLINK.o} ${LIB1}
	${CC} ${CFLAGS} -o $@ ${RDSLINK.o} ${LDFLAGS}

rdsscan:	${RDSSCAN.o} ${LIB1}
	${CC} ${CFLAGS} -o $@ ${RDSSCAN.o} ${LDFLAGS}

rdssplit:	${RDSSPLIT.o} ${LIB1}
	${CC} ${CFLAGS} -o $@ ${RDSSPLIT.o} ${LDFLAGS}

archive:	archive.c ${LIB1}
	${CC} ${CFLAGS} -DTEST -o $@ archive.c ${LDFLAGS}

################################################################
# Include file dependencies

rdslib.o:	${INC}/archive.h
rdslib.o:	${INC}/bitmap.h
rdslib.o:	${INC}/config.h
rdslib.o:	${INC}/debug.h
rdslib.o:	${INC}/emalloc.h
rdslib.o:	${INC}/rdslib.h
rdslib.o:	${INC}/rdsscan.h
rdslib.o:	${INC}/stderr.h
rdslib.o:	${INC}/stldint.h
rdslib.o:	${INC}/getopt.h
rdslib.o:	${INC}/jlss.h

rdslink.o:	${INC}/archive.h
rdslink.o:	${INC}/bitmap.h
rdslink.o:	${INC}/config.h
rdslink.o:	${INC}/debug.h
rdslink.o:	${INC}/emalloc.h
rdslink.o:	${INC}/rdslib.h
rdslink.o:	${INC}/rdsscan.h
rdslink.o:	${INC}/stderr.h
rdslink.o:	${INC}/stldint.h
rdslink.o:	${INC}/getopt.h
rdslink.o:	${INC}/jlss.h

rdsscan.o:	${INC}/archive.h
rdsscan.o:	${INC}/config.h
rdsscan.o:	${INC}/debug.h
rdsscan.o:	${INC}/emalloc.h
rdsscan.o:	${INC}/rdslib.h
rdsscan.o:	${INC}/rdsscan.h
rdsscan.o:	${INC}/stderr.h

getopt.o:	${INC}/getopt.h

ldint.o:	${INC}/stldint.h

archive.o	${LIB1}(archive.o):		${INC}/archive.h
archive.o	${LIB1}(archive.o):		${INC}/config.h
archive.o	${LIB1}(archive.o):		${INC}/stderr.h
archive.o	${LIB1}(archive.o):		${INC}/system.h
bitmap.o	${LIB1}(bitmap.o):		${INC}/bitmap.h
bitmap.o	${LIB1}(bitmap.o):		${INC}/debug.h
emalloc.o	${LIB1}(emalloc.o):		${INC}/config.h
emalloc.o	${LIB1}(emalloc.o):		${INC}/debug.h
emalloc.o	${LIB1}(emalloc.o):		${INC}/emalloc.h
emalloc.o	${LIB1}(emalloc.o):		${INC}/stderr.h
filter.o	${LIB1}(filter.o):		${INC}/stderr.h
filter.o	${LIB1}(filter.o):		${INC}/filter.h
rdsblock.o	${LIB1}(rdsblock.o):	${INC}/bitmap.h
rdsblock.o	${LIB1}(rdsblock.o):	${INC}/config.h
rdsblock.o	${LIB1}(rdsblock.o):	${INC}/debug.h
rdsblock.o	${LIB1}(rdsblock.o):	${INC}/emalloc.h
rdsblock.o	${LIB1}(rdsblock.o):	${INC}/rdslib.h
rdsblock.o	${LIB1}(rdsblock.o):	${INC}/rdsscan.h
rdsblock.o	${LIB1}(rdsblock.o):	${INC}/stderr.h
rdsblock.o	${LIB1}(rdsblock.o):	${INC}/jlss.h
signal.o	${LIB1}(signal.o):		${INC}/config.h
signal.o	${LIB1}(signal.o):		${INC}/debug.h
signal.o	${LIB1}(signal.o):		${INC}/rdslib.h
stderr.o	${LIB1}(stderr.o):		${INC}/stderr.h
symbol.o	${LIB1}(symbol.o):		${INC}/config.h
symbol.o	${LIB1}(symbol.o):		${INC}/debug.h
symbol.o	${LIB1}(symbol.o):		${INC}/emalloc.h
symbol.o	${LIB1}(symbol.o):		${INC}/rdslib.h
vstrcpy.o	${LIB1}(vstrcpy.o):		${INC}/jlss.h
xdefs.o		${LIB1}(xdefs.o):		${INC}/config.h
xdefs.o		${LIB1}(xdefs.o):		${INC}/debug.h
xdefs.o		${LIB1}(xdefs.o):		${INC}/emalloc.h
xdefs.o		${LIB1}(xdefs.o):		${INC}/rdslib.h
xdefs.o		${LIB1}(xdefs.o):		${INC}/rdsscan.h

###########################
# Distribution System
###########################

FILES.nmd = \
	mkversion \
	rdslib.nmd

FILES.bod = \
	jlss \
	rdslib.bod \
	rdslib.ins \
	rdslib.lst

NMD.directory = NMD
BOD.directory = BOD

NMD:	${FILES.nmd} .FORCE
	mknmd . ${NMD.directory} rdslib.nmd

BOD:	${FILES.bod} .FORCE
	mkbod . ${BOD.directory} rdslib.bod

.FORCE:

mkversion:	mkversion.sh
	rm -f $@
	sh $? $? >$@
	chmod 555 $@
