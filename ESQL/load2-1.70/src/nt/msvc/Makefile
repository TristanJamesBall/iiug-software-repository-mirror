# src/Makefile.  Generated from Makefile.in by configure.
#
.SUFFIXES: .ec .obj .c

CFLAGS= /W3 /D_X86_ /D_CONSOLE /MD /DWIN32  /D_REENTRANT /DIFX_THREAD /D_CRT_SECURE_NO_WARNINGS /D_CRT_NONSTDC_NO_WARNINGS
CC=cl
ESQL=esql
ESQL_FLAGS= -thread
LDFLAGS=  /MD 
LDFLAGSDLL= /LD /MD 
CPPFLAGS= 
DESTDIR2=$(DESTDIR)\informix
SHELL=cmd


.ec.obj:
	$(ESQL) $(ESQL_FLAGS) -e $<
	$(CC) $(CPPFLAGS) $(CFLAGS)  /I"d:\informix\incl\esql"  /c $*.c /Fo$*.obj
	-@del $*.c $*.c_

.c.obj:
	$(CC) $(CPPFLAGS) $(CFLAGS)  /I"d:\informix\incl\esql"  /c $*.c /Fo$*.obj

#all: load.exe loadx.exe unload.exe unloadx.exe loadinc.exe load2.dll tbcopy.exe dbdiff.exe
all: load.exe unload.exe unloadx.exe loadinc.exe load2.dll tbcopy.exe dbdiff.exe

clean: 
	-@del *.obj *.lnk *.map load.exe loadx.exe unload.exe unloadx.exe loadinc.exe load2.lib libload2.a load2.dll load2.exp tbcopy.exe dbdiff.exe *.c_ dbdiff.c load.c load2.c load2gz.c load2h.c loadinc.c loadx.c tbcopy.c tempfile.c unload.c unload2.c unload2gz.c unload2gzx.c unload2h.c unload2x.c unloadx.c  *.tds *.pdb unload2gzx.c *.manifest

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
	copy load2.dll $(DESTDIR2)/lib
	copy load2.lib $(DESTDIR2)/lib

uninstall: all
	del $(DESTDIR2)/bin/load.exe
	-@del $(DESTDIR2)/bin/loadx.exe
	del $(DESTDIR2)/bin/unload.exe
	del $(DESTDIR2)/bin/unloadx.exe
	del $(DESTDIR2)/bin/loadinc.exe
	del $(DESTDIR2)/bin/tbcopy.exe
	del $(DESTDIR2)/bin/dbdiff.exe
	del $(DESTDIR2)/lib/load2.dll
	del $(DESTDIR2)/lib/load2.lib

load.exe: load2.obj load2h.obj tempfile.obj load.obj getopt.obj
	$(CC) $(LDFLAGS) load.obj load2.obj load2h.obj tempfile.obj getopt.obj "d:\informix\lib\isqlt09a.lib" "d:\informix\lib\igl4n304.lib" "d:\informix\lib\iglxn304.lib" "d:\informix\lib\igo4n304.lib" "netapi32.lib" "wsock32.lib" "user32.lib" "winmm.lib" "advapi32.lib" /Feload.exe
	-@mt.exe -manifest load.exe.manifest -outputresource:load.exe;1
	-@del load.exe.manifest

unload.exe: unload2.obj unload2h.obj tempfile.obj unload.obj getopt.obj
	$(CC) $(LDFLAGS) unload.obj unload2.obj unload2h.obj tempfile.obj  getopt.obj    "d:\informix\lib\isqlt09a.lib"  "d:\informix\lib\igl4n304.lib"  "d:\informix\lib\iglxn304.lib"  "d:\informix\lib\igo4n304.lib"  "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  /Feunload.exe
	-@mt.exe -manifest unload.exe.manifest -outputresource:unload.exe;1
	-@del unload.exe.manifest
dbdiff.exe: load2.obj load2h.obj unload2.obj unload2h.obj tempfile.obj getopt.obj dbdiff.obj
	$(CC) $(LDFLAGS) load2.obj load2h.obj  unload2.obj unload2h.obj tempfile.obj  dbdiff.obj getopt.obj    "d:\informix\lib\isqlt09a.lib"  "d:\informix\lib\igl4n304.lib"  "d:\informix\lib\iglxn304.lib"  "d:\informix\lib\igo4n304.lib"  "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  /Fedbdiff.exe
	-@mt.exe -manifest dbdiff.exe.manifest -outputresource:dbdiff.exe;1
	-@del dbdiff.exe.manifest
tbcopy.exe: load2.obj load2h.obj unload2.obj unload2h.obj tempfile.obj getopt.obj tbcopy.obj
	$(CC) $(LDFLAGS) tbcopy.obj load2.obj load2h.obj  unload2.obj unload2h.obj tempfile.obj  getopt.obj    "d:\informix\lib\isqlt09a.lib"  "d:\informix\lib\igl4n304.lib"  "d:\informix\lib\iglxn304.lib"  "d:\informix\lib\igo4n304.lib"  "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  /Fetbcopy.exe
	-@mt.exe -manifest tbcopy.exe.manifest -outputresource:tbcopy.exe;1
	-@del tbcopy.exe.manifest
unloadx.exe: unload2.obj unload2x.obj unloadx.obj unload2h.obj tempfile.obj getopt.obj
	$(CC) $(LDFLAGS) unloadx.obj unload2.obj unload2x.obj unload2h.obj tempfile.obj  getopt.obj    "d:\informix\lib\isqlt09a.lib"  "d:\informix\lib\igl4n304.lib"  "d:\informix\lib\iglxn304.lib"  "d:\informix\lib\igo4n304.lib"  "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  /Feunloadx.exe
	-@mt.exe -manifest unloadx.exe.manifest -outputresource:unloadx.exe;1
	-@del unloadx.exe.manifest
loadinc.exe: load2.obj load2h.obj loadinc.obj tempfile.obj getopt.obj
	$(CC) $(LDFLAGS) loadinc.obj load2.obj load2h.obj tempfile.obj  getopt.obj    "d:\informix\lib\isqlt09a.lib"  "d:\informix\lib\igl4n304.lib"  "d:\informix\lib\iglxn304.lib"  "d:\informix\lib\igo4n304.lib"  "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  /Feloadinc.exe
	-@mt.exe -manifest loadinc.exe.manifest -outputresource:loadinc.exe;1
	-@del loadinc.exe.manifest
#loadx.exe: load2.obj load2h.obj  loadx.obj tempfile.obj getopt.obj
#	$(CC) $(LDFLAGS) loadx.obj load2.obj load2h.obj tempfile.obj getopt.obj    "d:\informix\lib\isqlt09a.lib"  "d:\informix\lib\igl4n304.lib"  "d:\informix\lib\iglxn304.lib"  "d:\informix\lib\igo4n304.lib"  "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  /Feloadx.exe
#load2.dll: load2.obj load2h.obj load2gz.obj tempfile.obj getopt.obj unload2.obj unload2gzx.obj unload2x.obj unload2h.obj unload2gz.obj
#	$(CC) $(LDFLAGSDLL) load2.obj load2h.obj load2gz.obj tempfile.obj getopt.obj unload2.obj unload2gzx.obj unload2x.obj unload2h.obj unload2gz.obj    "d:\informix\lib\isqlt09a.lib"  "d:\informix\lib\igl4n304.lib"  "d:\informix\lib\iglxn304.lib"  "d:\informix\lib\igo4n304.lib"  "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  /Feload2.dll /link /def:load2gz.def

load2.dll: load2.obj load2h.obj tempfile.obj getopt.obj unload2.obj unload2x.obj unload2h.obj
	$(CC) $(LDFLAGSDLL) load2.obj load2h.obj tempfile.obj getopt.obj unload2.obj unload2x.obj unload2h.obj    "d:\informix\lib\isqlt09a.lib"  "d:\informix\lib\igl4n304.lib"  "d:\informix\lib\iglxn304.lib"  "d:\informix\lib\igo4n304.lib"  "netapi32.lib"  "wsock32.lib"  "user32.lib"  "winmm.lib"  "advapi32.lib"  /Feload2.dll /link /def:load2.def
	-@mt.exe -manifest load2.dll.manifest -outputresource:load2.dll;2
	-@del load2.dll.manifest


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
