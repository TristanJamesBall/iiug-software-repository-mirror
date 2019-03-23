# Makefile.  Generated from Makefile.in by configure.
#
.SUFFIXES: .ec .obj .c

CFLAGS=-g -D_REENTRANT -DIFX_THREAD
CC=lc
ESQL=esql
ESQL_FLAGS= -thread
LDFLAGS=
LDFLAGSDLL=
CPPFLAGS=
DESTDIR2=$(DESTDIR)\informix\
SHELL=cmd
 
.ec.obj:
	$(ESQL) $(ESQL_FLAGS) -e $<
	$(CC) $(CPPFLAGS) $(CFLAGS) -I"d:\informix\incl\esql"  -c $*.c -o $*.obj
	-@del $*.c $*.c_

.c.obj:
	$(CC) $(CPPFLAGS) $(CFLAGS) -I"d:\informix\incl\esql"  -c $*.c -o $*.obj

#all: load.exe loadx.exe unload.exe unloadx.exe loadinc.exe  tbcopy.exe dbdiff.exe
all: load.exe unload.exe unloadx.exe loadinc.exe  tbcopy.exe dbdiff.exe

clean: 
	-@del *.obj *.lnk *.map load.exe loadx.exe unload.exe unloadx.exe loadinc.exe load2.lib libload2.a  load2.exp tbcopy.exe dbdiff.exe *.c_ dbdiff.c load.c load2.c load2gz.c load2h.c loadinc.c loadx.c tbcopy.c tempfile.c unload.c unload2.c unload2gz.c unload2gzx.c unload2h.c unload2x.c unloadx.c  *.tds *.pdb unload2gzx.c *.manifest

install: all
	-@mkdir $(DESTDIR2)
	-@mkdir $(DESTDIR2)/bin
	-@mkdir $(DESTDIR2)/lib
	copy load.exe $(DESTDIR2)/bin
	-@copy loadx.exe $(DESTDIR2)/bin
	copy unload.exe $(DESTDIR2)/bin
	copy unloadx.exe $(DESTDIR2)/bin
	copy loadinc.exe $(DESTDIR2)/bin
	copy tbcopy.exe $(DESTDIR2)/bin
	copy dbdiff.exe $(DESTDIR2)/bin
	copy load2.lib $(DESTDIR2)/lib

uninstall: all
	del $(DESTDIR2)/bin/load.exe
	-@del $(DESTDIR2)/bin/loadx.exe
	del $(DESTDIR2)/bin/unload.exe
	del $(DESTDIR2)/bin/unloadx.exe
	del $(DESTDIR2)/bin/loadinc.exe
	del $(DESTDIR2)/bin/tbcopy.exe
	del $(DESTDIR2)/bin/dbdiff.exe
	del $(DESTDIR2)/lib/load2.lib

load.exe: load2.obj load2h.obj tempfile.obj load.obj getopt.obj isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib
	$(CC) $(LDFLAGS) load.obj load2.obj load2h.obj tempfile.obj getopt.obj   isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  -o load.exe
unload.exe: unload2.obj unload2h.obj tempfile.obj unload.obj getopt.obj isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib
	$(CC) $(LDFLAGS) unload.obj unload2.obj unload2h.obj tempfile.obj getopt.obj   isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  -o unload.exe
dbdiff.exe: load2.obj load2h.obj unload2.obj unload2h.obj tempfile.obj getopt.obj dbdiff.obj isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib
	$(CC) $(LDFLAGS) load2.obj load2h.obj unload2.obj unload2h.obj tempfile.obj dbdiff.obj getopt.obj   isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  -o dbdiff.exe
tbcopy.exe: load2.obj load2h.obj unload2.obj unload2h.obj tempfile.obj getopt.obj tbcopy.obj isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib
	$(CC) $(LDFLAGS) tbcopy.obj load2.obj load2h.obj unload2.obj unload2h.obj tempfile.obj getopt.obj   isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  -o tbcopy.exe
#unloadx.exe: unload2.obj unload2x.obj unloadx.obj unload2h.obj unload2gz.obj tempfile.obj getopt.obj isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib
#	$(CC) $(LDFLAGS) unloadx.obj unload2.obj unload2x.obj unload2h.obj tempfile.obj unload2gz.obj getopt.obj zlib.lib   isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  -o unloadx.exe
unloadx.exe: unload2.obj unload2x.obj unloadx.obj unload2h.obj tempfile.obj getopt.obj isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib
	$(CC) $(LDFLAGS) unloadx.obj unload2.obj unload2x.obj unload2h.obj tempfile.obj getopt.obj   isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  -o unloadx.exe
loadinc.exe: load2.obj load2h.obj loadinc.obj tempfile.obj getopt.obj isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib
	$(CC) $(LDFLAGS) loadinc.obj load2.obj load2h.obj tempfile.obj getopt.obj   isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  -o loadinc.exe
#loadx.exe: load2.obj load2h.obj load2gz.obj loadx.obj tempfile.obj getopt.obj isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib
##	$(CC) $(LDFLAGS) loadx.obj load2.obj load2h.obj tempfile.obj getopt.obj    isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  -o loadx.exe
#	$(CC) $(LDFLAGS) loadx.obj load2.obj load2h.obj tempfile.obj load2gz.obj getopt.obj  zlib.lib   isqlt09a.lib igl4n304.lib iglxn304.lib igo4n304.lib "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  -o loadx.exe


getopt.obj: getopt.c

load2h.obj: load2h.ec load2.h load2cfg.h
load.obj: load.ec load2.h load2cfg.h
load2.obj: load2.ec load2.h load2cfg.h tempfile.h
unload2.obj: unload2.ec unload2.h load2cfg.h tempfile.h
unload.obj: unload.ec unload2.h load2cfg.h
unload2h.obj: unload2h.ec unload2.h load2cfg.h
loadinc.obj: loadinc.ec load2.h load2cfg.h

unloadx.obj: unloadx.ec unload2.h load2cfg.h
unload2x.obj: unload2x.ec unload2.h load2cfg.h
#loadx.obj: loadx.ec load2.h load2cfg.h
tempfile.obj: tempfile.ec tempfile.h load2cfg.h
#unload2gz.obj: unload2gz.ec load2cfg.h
#load2gz.obj: load2gz.ec load2cfg.h
#unload2gzx.obj: unload2gzx.ec unload2.h
dbdiff.obj: dbdiff.ec unload2.h load2.h load2cfg.h
tbcopy.obj: tbcopy.ec unload2.h load2.h load2cfg.h
##impgen.exe: impgen.c
##	gcc impgen.c -o impgen.exe
isqlt09a.lib: "d:\informix\bin\isqlt09a.dll"
	copy "d:\informix\bin\isqlt09a.dll" .
	implib isqlt09a.dll
	-@del isqlt09a.dll
igl4n304.lib: "d:\informix\bin\igl4n304.dll"
	copy "d:\informix\bin\igl4n304.dll" .
	implib igl4n304.dll
	-@del igl4n304.dll
iglxn304.lib: "d:\informix\bin\iglxn304.dll"
	copy "d:\informix\bin\iglxn304.dll" .
	implib iglxn304.dll
	-@del iglxn304.dll
igo4n304.lib: "d:\informix\bin\igo4n304.dll"
	copy "d:\informix\bin\igo4n304.dll" .
	implib igo4n304.dll
	-@del igo4n304.dll
