#	@(#)Makefile	1.1 93/03/03
#
#	Makefile for Parts Explosion examples

.SUFFIXES: .ace .arc

.ace.arc:
	${ACEPREP} ${AP_FLAGS} $*

.sh:
	rm -f $@
	cp $< $@
	chmod 555 $@

FILES.sql = bom.sql hier.sql
FILES.ace = hier2.ace
FILES.sh  = partexp1.sh partexp2.sh partexp3.sh partexp4.sh hier1.sh hier2.sh
FILES     = ${FILES.sh:.sh=}

all:	${FILES.sql} ${FILES} ${FILES.ace}

dbase:	.dbase

.dbase:	${FILES.sql}
	sqlcmd -e "drop database parts" 2>/dev/null || true
	sqlcmd -e "create database parts"
	sqlcmd -d parts ${FILES.sql}
	touch $@

runit:	dbase all
	partexp1
	partexp2
	partexp3
	partexp4
	hier1
	hier2
