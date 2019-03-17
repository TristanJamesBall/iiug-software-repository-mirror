#   Makefile   Makefile for appstart.c
#
#
#                        (c) Copyright 1992 by
#
#              Yerkes Research Center of Emory University
#                        Atlanta, Georgia, U.S.A.
#
#                          All Rights Reserved.
#


#
#   Set directory where start-up program should be installed.
#

STARTDIR = /usr/local/lib


#
#   Set application environment variables.
#

APPBASEDIR = /user/app

APPBIN = $(APPBASEDIR)/bin

APPPATH = /usr/ucb:/bin:/usr/bin/:/usr/local/informix/bin:$(APPBIN)

APPSHELL = /bin/sh


#
#   Build the define's for the compile
#

DBPATH = $(APPBASEDIR):$(APPBASEDIR)/frm:$(APPBASEDIR)/help

ENVDEF = -DPREFIX=\"a_\" \
         -DSETPATH=\"PATH=$(APPPATH)\" \
         -DSETDBPATH=\"DBPATH=$(DBPATH)\" \
         -DSETSHELL=\"SHELL=$(APPSHELL)\" \
         -DAPPBINDIR=\"$(APPBIN)\"

CFLAGS = -O

appstart : appstart.c Makefile
	$(CC) $(CFLAGS) $(ENVDEF) $(SYSDEF) appstart.c -o $@

install : appstart
	install -o root -g appgrp -m 4110 appstart $(STARTDIR)
