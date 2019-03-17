#	@(#)$Id: test.mk,v 3.4 2006/11/17 01:15:33 jleffler Exp $
#
#	Makefile for testing RDSLIB and RDSLINK
#	Make Version

RDSLIB       = ./rdslib
RDSRUN       = fglgo
RDSLINK      = ./rdslink
RDSDEBUG     = -d
RDSLINKAUX   = -c
RDSLIBAUX    =
RDSLIBFLAGS  = ${RDSDEBUG} ${RDSLIBAUX}
RDSLINKFLAGS = ${RDSDEBUG} ${RDSLINKAUX}

LIBBASE = sys
LIBNAME = lib${LIBBASE}.4ga
# Alternative testing strategies for specifying library name
LIBLINK = -L`pwd` -l${LIBBASE}
LIBLINK = ${LIBNAME}

LIBFILES.4go = \
	test02.4go \
	test03.4go \
	test04.4go \
	test05.4go \
	test06.4go \
	test08.4go \
	test09.4go \
	test12.4go

PROGRAMS.4gi = \
	test01.4gi \
	test07.4gi \
	test10.4gi \
	test11.4gi \
	test13.4gi

LIBMULTI1.4ga = libmulti1.4ga
LIBMULTI2.4ga = libmulti2.4ga
LIBMULTI3.4ga = libmulti3.4ga
LIBMULTI4.4ga = libmulti4.4ga

LIBMULTI1.4go = \
	multi1a.4go \
	multi1b.4go \
	multi1c.4go \
	multi1d.4go

LIBMULTI2.4go = \
	multi2a.4go \
	multi2b.4go \
	multi2c.4go \
	multi2d.4go

LIBMULTI3.4go = \
	multi3a.4go \
	multi3b.4go \
	multi3c.4go \
	multi3d.4go

LIBMULTI4.4go = \
	multi4a.4go \
	multi4b.4go \
	multi4c.4go \
	multi4d.4go

MULTILIBS = \
	${LIBMULTI1.4ga} \
	${LIBMULTI2.4ga} \
	${LIBMULTI3.4ga} \
	${LIBMULTI4.4ga}
MULTILINKFLAG = -M	# Neccessary to pass; unset to fail

test:	${PROGRAMS.4gi}

test07.4go:	test08.4gl

###########################
# MAKE rules for programs #
###########################
test01.4gi:	test01.4go ${LIBNAME} .FORCE
	${RDSLINK} ${RDSLINKFLAGS} -o $@ ${@:.4gi=.4go} ${LIBLINK}
	${RDSRUN} $@
test07.4gi:	test07.4go ${LIBNAME} .FORCE
	${RDSLINK} ${RDSLINKFLAGS} -o $@ ${@:.4gi=.4go} ${LIBLINK}
	${RDSRUN} $@
test10.4gi:	test10.4go ${LIBNAME} .FORCE
	${RDSLINK} ${RDSLINKFLAGS} -o $@ ${@:.4gi=.4go} ${LIBLINK}
	${RDSRUN} $@
test11.4gi:	test11.4go ${LIBNAME} .FORCE
	${RDSLINK} ${RDSLINKFLAGS} -o $@ ${@:.4gi=.4go} ${LIBLINK}
	${RDSRUN} $@
# Multi-pass linking test
test13.4gi: test13.4go ${MULTILIBS} .FORCE
	${RDSLINK} ${RDSLINKFLAGS} ${MULTILINKFLAG} -o $@ ${@:.4gi=.4go} ${MULTILIBS}
	${RDSRUN} $@

#####################################
# MAKE rules for compiling I4GL-RDS #
#####################################
FGLPC      = fglpc
FGLPCFLAGS =

.SUFFIXES: .4go .4gl
.4gl.4go:
	${FGLPC} ${FGLPCFLAGS} $<

.FORCE:

##########################
# MAKE Rules for library #
##########################
${LIBNAME}:	${LIBFILES.4go}
	${AR} ${ARFLAGS} $@ $?
	${RDSLIB} ${RDSLIBFLAGS} $@

${LIBMULTI1.4ga}:	${LIBMULTI1.4go}
	${AR} ${ARFLAGS} $@ $?
	${RDSLIB} ${RDSLIBFLAGS} $@

${LIBMULTI2.4ga}:	${LIBMULTI2.4go}
	${AR} ${ARFLAGS} $@ $?
	${RDSLIB} ${RDSLIBFLAGS} $@

${LIBMULTI3.4ga}:	${LIBMULTI3.4go}
	${AR} ${ARFLAGS} $@ $?
	${RDSLIB} ${RDSLIBFLAGS} $@

${LIBMULTI4.4ga}:	${LIBMULTI4.4go}
	${AR} ${ARFLAGS} $@ $?
	${RDSLIB} ${RDSLIBFLAGS} $@
