#	@(#)$Id: Makefile,v 1.9 1997/05/12 09:57:06 johnl Exp $
#
#   @(#)JLSS Informix Administration Tools Version 2 (1997-05-12)
#
#   Makefile for JLSS Informix Adminstration Tools

CFLAGS = -O -DUSG_DIRENT

SCRIPTS = \
	cpinfxdir \
	fl \
	ixcheck   \
	ixchkperm \
	ixclean   \
	ixcomp    \
	ixconfig  \
	ixcreate  \
	ixcrontab \
	ixdaily   \
	ixhourly  \
	ixmail    \
	ixmsgpath \
	ixremove  \
	ixrestart \
	ixrstmsg  \
	ixsetperm \
	ixstats   \
	ixwarn    \
	ixweekly  \
	ixzero    \
	mkinfxdir \
	mkixcpio \
	unixwarn

DATAFILES = \
	crontab    \
	ixcheck-cD \
	ixcheck-cI \
	ixcheck-cc \
	ixcheck-ce \
	ixcheck-cr

DOCFILES = \
	cpinfxdir.1 \
	informix.1 \
	ixcreate.1 \
	ixremove.1 \
	mkinfxdir.1

FILES.o = \
	fl.o \
	basename.o \
	clnpath.o \
	dirname.o \
	getpwd.o \
	stderr.o \
	tokenise.o \
	vstrcpy.o

all:    ${SCRIPTS} ${DATAFILES} ${DOCFILES}

fl:		${FILES.o}
	${CC} -o $@ ${FILES.o}

include Install.mk
