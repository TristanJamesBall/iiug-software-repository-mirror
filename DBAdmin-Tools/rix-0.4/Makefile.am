# $Id: Makefile.am,v 1.1 2002/10/31 19:36:57 rix Exp $

rixetcdir=${sysconfdir}

bin_PROGRAMS=ronstat wotsup
sbin_PROGRAMS=rixd
lib_LTLIBRARIES=librix.la
libexec_SCRIPTS=runrix
sysconf_DATA=example.rix onstat_perms.rix onstat.rix
rixetc_DATA=@rix_confs@
man_MANS=ronstat.1 wotsup.1 rix.3 vector.3 rixd.5 rixd.8

AC_M4S=acix.m4 acrix.m4 ac_define_dir.m4

EXTRA_DIST=${libexec_SCRIPTS} ${sysconf_DATA} ${man_MANS} ${AC_M4S}

DISTCLEANFILES=@rix_confs@

ronstat_SOURCES=ronstat.c
wotsup_SOURCES=wotsup.c
rixd_SOURCES=rixd.c rix_config.c commands.c
librix_la_SOURCES=rix.c rixnet.c vector.c token.c

include_HEADERS=rix.h vector.h token.h
noinst_HEADERS=commands.h rix_config.h rixd.h rixnet.h 

ronstat_LDADD=librix.la
wotsup_LDADD=librix.la
rixd_LDADD=librix.la

librix_la_LDFLAGS=-version-info "1:0:0"

