# rules.mk
#
#  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
#
# Program   :    TclSql library
# File      :    Rules for the Makefile
#
# Written   :    Bradley M. Kuhn        Computer Systems Development, Inc.
#   By                                  5916 Glenoak Ave.
#                                       Baltimore, MD 21214-2009
#                                       410-254-7060
#
# Written   :    BALTIMORE RH TYPING Laboratory, Inc.
#   For          400 West Franklin Street
#                Baltimore, MD 21201
#                410-225-9595
#
# RCS        :
# $Source: /usr5/src/tclsql/lib/RCS/rules.mk $
# $Revision: 0.3 $
# $Date: 1993/08/23 18:53:26 $
#
# $Log: rules.mk $
# Revision 0.3  1993/08/23  18:53:26  bkuhn
#   added tclsql.h to the install target
#   added a header
#
#
#	-----	START 4GL GLOBALS					-----
#
#
#	-----	STOP 4GL GLOBALS					-----
#

#
#	-----	rules for software control, i.e. rcs.mk or sccs.mk	-----
#
#include $(SCS).mk

install:
	cp $(LIBRARY) /usr/local/lib
	chmod 644 /usr/local/lib/$(LIBRARY)
#	chmod 644 $(TCLLIBS)
#	cp $(TCLLIBS) /usr/local/tcl
	cp tclsql.h /usr/local/include
	chmod 644 /usr/local/include/tclsql.h
ci:
	ci -d -M $(CFILES) $(ECFILES) $(HFILES) $(TCLLIBS)

co:
	co -M $(CFILES) $(ECFILES) $(HFILES) $(TCLLIBS)
cico:
	ci -d -M -u $(CFILES) $(ECFILES) $(HFILES) $(TCLLIBS)
tags:
	etags -t $(CFILES) $(ECFILES) $(HFILES) $(TCLLIBS)
