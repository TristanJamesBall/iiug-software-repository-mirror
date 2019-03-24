# $Id: Makefile,v 1.19 1993/12/08 18:54:30 bill Exp $
#
# Makefile config for isqlperl
#
#   This file is part of the isqlperl system
#   Copyright (C) 1993  William Hails
#
#   This program is free software; you can redistribute it and/or modify
#   it under the terms of the GNU General Public License as published by
#   the Free Software Foundation; either version 2 of the License, or
#   (at your option) any later version.
#
#   This program is distributed in the hope that it will be useful,
#   but WITHOUT ANY WARRANTY; without even the implied warranty of
#   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#   GNU General Public License for more details.
#
#   You should have received a copy of the GNU General Public License
#   along with this program; if not, write to the Free Software
#   Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, USA.
#
# You can email me as bill@tardis.co.uk, or write to Bill Hails, CLI
# connect Ltd., 19, Quarry Street, Guildford, Surrey, GU1 3UY. England.
#
# $Log: Makefile,v $
# Revision 1.19  1993/12/08  18:54:30  bill
# added -DNOSTRDUP option
#
# Revision 1.18  1993/12/08  17:40:11  bill
# clean removes sqldone
#
# Revision 1.17  1993/12/08  17:13:48  bill
# clean removes *.bak
#
# Revision 1.16  1993/12/08  16:37:14  bill
# also installs finderr
#
# Revision 1.15  1993/12/08  16:04:05  bill
# made much more configurable, and added an install target.
#
# Revision 1.14  1993/11/23  18:33:58  bill
# does RCSCLEAN if -d RCS
#
# Revision 1.13  1993/11/23  17:19:51  bill
# made more cofigured/configurable
#
# Revision 1.12  1993/11/18  18:14:29  bill
# added comments to config and added NOGETDBS variable
#
# Revision 1.11  1993/11/17  18:28:10  bill
# replaced with old makefile
#
# Revision 1.9  1993/10/28  11:43:37  bill
# 1.2 alpha release
#
# Revision 1.8  1993/10/06  18:32:43  bill
# new DEFINE_V4PLUS macro
#
# Revision 1.7  1993/09/16  20:27:05  bill
# explicitly give perl the mus script in case it doesn't point
# to the right perl in its #! line
#
# Revision 1.6  1993/09/16  18:19:30  bill
# applied wchan's patch
#
# Revision 1.5  1993/09/13  19:15:35  bill
# applied wchan's patches
#
# Revision 1.4  1993/09/05  22:55:46  bill
# clean target wasn't quite right
#
# Revision 1.3  1993/09/05  22:11:09  bill
# added license
#
# Revision 1.2  1993/09/05  20:32:39  bill
# tidied up
#
# Revision 1.1  1993/09/05  19:52:21  bill
# Initial revision
#

#################################
# what C compiler you want to use
#################################

CC=gcc
#CC=cc


#################################
# where your perl headers (*.h) are
#################################

PERLDIR=/usr/sysop/perl


#################################
# where your uperl.o file is
#################################

UPERLOBJ=$(PERLDIR)/uperl.o


#################################
# where your mus script is
#################################

MUS=$(PERLDIR)/usub/mus


#################################
# the informix root directory
#################################

INFORMIXDIR=/usr/informix


#################################
# the library informix uses to
# link its esql/c binaries,
# plus a library to resolve
# unresolved references from
# the (undocumented) Informix
# sqgetdbs() function to
# compact() and frmcmpr() (also
# undocumented).  You can look
# in your $INFORMIXDIR/bin/esqlc
# script to see which library it
# uses
#################################

ILIBS=-lsql4 -lsace
#ILIBS=-lsql -l4gl -lforms


#################################
# *UN* comment this if you can't
# get around the unresolved
# references from the esql/c library
#################################

# NOGETDBS=-DNOGETDBS


#################################
# other libraries needed by perl
#################################

OTHERLIBS=-lX11 -lyp -lrpc -linet -lnsl_s -ldbm -lPW -lmalloc -lm -lx -lc_s


#################################
# other include directories needed by perl
#################################

OTHERINC=-I/usr/include/rpcsvc -I/usr/include/X11


#################################
# ENGINE should be one of SE, TURBO
# or ONLINE. This actually specifies
# the kind of Informix *library* you
# are linking.
# TURBO provides the least functionality
#   (early Informix versions),
# ONLINE the most.
#################################

ENGINE=ONLINE


#################################
# Any additional flags you want to use
#################################

FLAGS=-g -DDEBUGGING -Disc386


#################################
# Comment this out if you *don't*
# have esql/c version 4.10 or higher
# (this has no effect if your engine
# library is TURBO)
#################################

DEFINE_V410PLUS=-DHAS_V410PLUS


#################################
# the maximum number of cursors and statement ids
# that can be open at any one time. I believe that
# Informix imposes a limit of around 64, but I may be
# mistaken.
#################################

MAXCURSORS=20


#################################
# What you want to call the final executable
# isqlperl is recommended
#################################

TARGET=isqlperl


#################################
# What you want to use to produce
# .c files from .ec files
#################################

ESQL=$(INFORMIXDIR)/bin/esql
# ESQL=$(INFORMIXDIR)/bin/c4gl


#################################
# *UN* comment this if you don't
# have the bzero(3) function
#################################

# NOBZERO=-DNOBZERO


#################################
# *UN* comment this if you don't
# have the strdup(3) function
#################################

# NOSTRDUP=-DNOSTRDUP


#################################
# where you want isqlperl
# installed
#################################

INSTALLBIN=/usr/local/bin


#################################
# where you want the man page
# installed
#################################

INSTALLMAN=/usr/local/catman/u_man/man1


#################################
# what suffix you want for the
# man page
#################################

MANSUFFIX=1


#################################
# whether you want to install the
# pre-formatted manual (isqlperl.doc)
# or the [tn]roff source (isqlperl.man)
#################################

MANPAGE=isqlperl.doc


#################################
# where your perl library (of .pl
# files) is
#################################

PERLLIB=/usr/local/lib/perl


#################################
# set this to `cp' if you want
# to install the `sql' interpreter
# and the super-fast :-) finderr
# script,
# or to `true' if you do not
#################################

MAYINSTALL=cp


###################################################################
# END OF CONFIG
###################################################################

INFOINC=$(INFORMIXDIR)/incl

INFOLIB=$(INFORMIXDIR)/lib

INC=-I$(PERLDIR) $(OTHERINC) -I$(INFOINC)

CPPFLAGS=$(FLAGS) -D$(ENGINE) $(NOGETDBS) $(NOBZERO) $(NOSTRDUP) \
$(DEFINE_V410PLUS) $(INC)

LIBS=$(ILIBS) $(OTHERLIBS)

OBJS=usersub.o isqlperl.o

# If your make objects, you can remove this line, which is for GNU Make:
.PHONY: all install clean

all: $(TARGET) sqldone

$(TARGET): $(UPERLOBJ) $(OBJS)
	$(CC) -g $(UPERLOBJ) $(OBJS) -L$(INFOLIB) $(LIBS) -o $(TARGET)

usersub.o: usersub.c
	$(CC) -c $(CPPFLAGS) usersub.c

isqlperl.o: isqlperl.c isqlmus.c sqlstype.c isqlperl.h
	$(CC) -c $(CPPFLAGS) isqlperl.c

isqlperl.c: isqlperl.ec
	esql -e isqlperl.ec

isqlperl.ec: isqlperl.pec pec2ec
	rm -f $@
	perl ./pec2ec $(MAXCURSORS) isqlperl.pec > $@

isqlmus.c: isqlmus.mus $(MUS)
	rm -f $@
	perl $(MUS) isqlmus.mus > $@

sqlstype.c: $(INFOINC)/sqlstype.h mkstype
	rm -f $@
	perl mkstype $(INFOINC)/sqlstype.h > $@

sqldone: sql finderr
	mv sql sql.bak
	sed 's,^#!.*,#!$(INSTALLBIN)/$(TARGET),' sql.bak > sql
	mv finderr finderr.bak
	sed 's,^#!.*,#!$(INSTALLBIN)/$(TARGET),' finderr.bak > finderr
	touch sqldone

install: all
	cp $(TARGET) $(INSTALLBIN)/$(TARGET)
	chmod 755 $(INSTALLBIN)/$(TARGET)
	cp $(MANPAGE) $(INSTALLMAN)/$(TARGET).$(MANSUFFIX)
	chmod 744 $(INSTALLMAN)/$(TARGET).$(MANSUFFIX)
	$(MAYINSTALL) sql $(INSTALLBIN)/sql
	-chmod 755 $(INSTALLBIN)/sql
	$(MAYINSTALL) finderr $(INSTALLBIN)/finderr
	-chmod 755 $(INSTALLBIN)/finderr
	$(MAYINSTALL) finderr.pl $(PERLLIB)/finderr.pl
	-chmod 744 $(PERLLIB)/finderr.pl

clean:
	rm -f *.o *.bak core isqlperl.c isqlperl.ec isqlmus.c \
	    sqlstype.c $(TARGET) sqldone
	if [ -d RCS ] ; then rcsclean ; fi
