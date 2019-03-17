#==========================================================================
#
#  Project:     DBREF utility design
#
#  Version:     @(#)Makefile	2.1 9/12/95
#
#  Title:       Makefile
#
#  Abstract:    Make command file
#
#  Functional Description:
#               Makefile used to compile DBREF utility
#
#  Environment: Informix SQL/4GL
#
#  Author:      Pavel Kazenin (pavel@cso.spb.su) , 18-MAR-1995
#
#  Revision History:
#
#  --------Name-------- -----Revision Date-----
#  --------------------------Revision Description--------------------------
#  Pavel Kazenin        11-SEP-1995
#  - Turned to version 2.1
#  - Added command line parsing module - getopt, written by John Leffler
#==========================================================================

.SUFFIXES:
.SUFFIXES:	.o .4go .4gl .4gl~ .frm .per .per~

GET	=	get
GFLAGS	=	-p

SOURCES	=	READ.ME \
		theory.txt \
		dbref.man \
		Makefile \
		globals.4gl \
		dbref.4gl \
		input.4gl \
		omega.4gl \
		output.4gl \
		getopt.4gl

GL4	=	globals.4go \
		dbref.4go \
		input.4go \
		omega.4go \
		output.4go \
		getopt.4go

GO4	=	globals.o \
		dbref.o \
		input.o \
		omega.o \
		output.o \
		getopt.o

PERS	=

GLOBALS	=	globals.4gl

GI4	=	dbref.4gi

GL4EXEC	=	dbref

# RDS IS DEFAULT 
rds:		$(GI4)
exe:		$(GL4EXEC)
pack:		dbref.sh

$(GI4):		$(GL4) $(PERS)
		cat $(GL4) > $@

$(GL4EXEC):	$(GO4) $(PERS)
		c4gl -o $@ $(GO4)
		strip $@

dbref.sh:	$(SOURCES)
		@grep '^#%' Makefile | sed 's/^#%//' > packer
		@chmod +x packer
		@grep '^#!' Makefile | sed 's/^#!//' > dbref.sh
		@packer $(SOURCES) >> dbref.sh
		@chmod +x dbref.sh
		@rm -f packer

# precompile
.4gl~.4gl:
	$(GET) $(GFLAGS) s.$*.4gl > $*.4gl

# precompile
.4gl.4go:
	fglpc -s -a $<

# precompile
.4gl.o:
	c4gl -c $<

# precompile
.per~.per:
	$(GET) $(GFLAGS) s.$*.per > $*.per

# precompile
.per.frm:
	form4gl -s $*

#
clean:
	rm -f *.err
	rm -f *.4ge
	rm -f *.4go
	rm -f *.4gi
	rm -f *.frm

cclean:
	rm -f *.ec
	rm -f *.ic
	rm -f *.c
	rm -f *.o
	rm -f *.a

#
#  Specific source-file dependencies
#
$(GL4): $(GLOBALS)
$(GO4): $(GLOBALS)

#
# This is dbref.sh header to be executed
#
#!:
#!#!/bin/sh
#!#
#!#  This shell script unpacks itself and creates DBREF utility sources.
#!#  Give this file permissions executable and type in its name.
#!#

#
# This is packer script ( Extraction from shar routine )
#
#%:
#%#!/bin/sh
#%for file in $*
#%do
#%   echo "sed -e 's/^X//' >$file <<'SHAR-EOF'"
#%   sed -e 's/^/X/' $file
#%   echo "SHAR-EOF"
#%done
