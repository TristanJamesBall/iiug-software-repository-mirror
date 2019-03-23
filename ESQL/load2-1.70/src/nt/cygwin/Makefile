# src/Makefile.  Generated from Makefile.in by configure.
#
.SUFFIXES: .ec .o .c

CFLAGS=-g -O2 -Wall -D_REENTRANT -DIFX_THREAD
CC=gcc
ESQL=esql
ESQL_FLAGS= -thread
LDFLAGS= 
LDFLAGSDLL=
CPPFLAGS= 
DESTDIR2=$(DESTDIR)\informix
SHELL=/bin/bash


.ec.o:
	$(ESQL) $(ESQL_FLAGS) -e $<
	$(CC) $(CPPFLAGS) $(CFLAGS)  -I"d:\informix\incl\esql"  -c $*.c -o $*.o
	-@rm $*.c $*.c_*

.c.o:
	$(CC) $(CPPFLAGS) $(CFLAGS)  -I"d:\informix\incl\esql"  -c $*.c -o $*.o

all: load.exe loadx.exe unload.exe unloadx.exe loadinc.exe load2.dll tbcopy.exe dbdiff.exe
#all: load.exe unload.exe unloadx.exe loadinc.exe load2.dll tbcopy.exe dbdiff.exe

clean: 
	-@rm *.o *.lnk *.map load.exe loadx.exe unload.exe unloadx.exe loadinc.exe load2.lib libload2.a load2.dll load2.exp tbcopy.exe dbdiff.exe *.c_ dbdiff.c load.c load2.c load2gz.c load2h.c loadinc.c loadx.c tbcopy.c tempfile.c unload.c unload2.c unload2gz.c unload2gzx.c unload2h.c unload2x.c unloadx.c impgen.exe *.tds *.pdb unload2gzx.c *.manifest

install: all
	-@../mkinstalldirs -m 777 $(DESTDIR2)
	-@../mkinstalldirs -m 777 $(DESTDIR2)/bin
	-@../mkinstalldirs -m 777 $(DESTDIR2)/lib
	/usr/bin/install -c -g informix -o informix -m 755 -s load.exe $(DESTDIR2)/bin
	/usr/bin/install -c -g informix -o informix -m 755 -s loadx.exe $(DESTDIR2)/bin
	/usr/bin/install -c -g informix -o informix -m 755 -s unload.exe $(DESTDIR2)/bin
	/usr/bin/install -c -g informix -o informix -m 755 -s unloadx.exe $(DESTDIR2)/bin
	/usr/bin/install -c -g informix -o informix -m 755 -s loadinc.exe $(DESTDIR2)/bin
	/usr/bin/install -c -g informix -o informix -m 755 -s tbcopy.exe $(DESTDIR2)/bin
	/usr/bin/install -c -g informix -o informix -m 755 -s dbdiff.exe $(DESTDIR2)/bin
	-@/usr/bin/install -c -g informix -o informix -m 755 -s load2.dll $(DESTDIR2)/lib
	-@/usr/bin/install -c -g informix -o informix -m 755 -s libload2.a $(DESTDIR2)/lib
	-@/usr/bin/install -c -g informix -o informix -m 755 -s load2.lib $(DESTDIR2)/lib

uninstall: all
	rm -f $(DESTDIR2)/bin/load.exe
	rm -f $(DESTDIR2)/bin/loadx.exe
	rm -f $(DESTDIR2)/bin/unload.exe
	rm -f $(DESTDIR2)/bin/unloadx.exe
	rm -f $(DESTDIR2)/bin/loadinc.exe
	rm -f $(DESTDIR2)/bin/tbcopy.exe
	rm -f $(DESTDIR2)/bin/dbdiff.exe
	-@rm -f $(DESTDIR2)/lib/load2.dll
	-@rm -f $(DESTDIR2)/lib/libload2.a
	-@rm -f $(DESTDIR2)/lib/load2.lib

load.exe: load2.o load2h.o tempfile.o load2gz.o load.o 
	$(CC) $(LDFLAGS) load.o load2.o load2h.o tempfile.o load2gz.o  -lz   "d:\informix\bin\isqlt09a.dll"  "d:\informix\bin\igl4n304.dll"  "d:\informix\bin\iglxn304.dll"  "d:\informix\bin\igo4n304.dll"  -o load.exe
unload.exe: unload2.o unload2h.o tempfile.o unload2gz.o unload.o 
	$(CC) $(LDFLAGS) unload.o unload2.o unload2h.o tempfile.o unload2gz.o  -lz   "d:\informix\bin\isqlt09a.dll"  "d:\informix\bin\igl4n304.dll"  "d:\informix\bin\iglxn304.dll"  "d:\informix\bin\igo4n304.dll"  -o unload.exe
dbdiff.exe: load2.o load2h.o load2gz.o unload2.o unload2h.o tempfile.o unload2gz.o  dbdiff.o
	$(CC) $(LDFLAGS) load2.o load2h.o load2gz.o unload2.o unload2h.o tempfile.o unload2gz.o dbdiff.o  -lz   "d:\informix\bin\isqlt09a.dll"  "d:\informix\bin\igl4n304.dll"  "d:\informix\bin\iglxn304.dll"  "d:\informix\bin\igo4n304.dll"  -o dbdiff.exe
tbcopy.exe: load2.o load2h.o load2gz.o unload2.o unload2h.o tempfile.o unload2gz.o  tbcopy.o
	$(CC) $(LDFLAGS) tbcopy.o load2.o load2h.o load2gz.o unload2.o unload2h.o tempfile.o unload2gz.o  -lz   "d:\informix\bin\isqlt09a.dll"  "d:\informix\bin\igl4n304.dll"  "d:\informix\bin\iglxn304.dll"  "d:\informix\bin\igo4n304.dll"  -o tbcopy.exe
unloadx.exe: unload2.o unload2gzx.o unload2x.o unloadx.o unload2h.o unload2gz.o tempfile.o 
	$(CC) $(LDFLAGS) unloadx.o unload2.o unload2gzx.o unload2x.o unload2h.o tempfile.o unload2gz.o  -lz   "d:\informix\bin\isqlt09a.dll"  "d:\informix\bin\igl4n304.dll"  "d:\informix\bin\iglxn304.dll"  "d:\informix\bin\igo4n304.dll"  -o unloadx.exe
loadinc.exe: load2.o load2h.o loadinc.o load2gz.o tempfile.o 
	$(CC) $(LDFLAGS) loadinc.o load2.o load2h.o tempfile.o load2gz.o  -lz   "d:\informix\bin\isqlt09a.dll"  "d:\informix\bin\igl4n304.dll"  "d:\informix\bin\iglxn304.dll"  "d:\informix\bin\igo4n304.dll"  -o loadinc.exe
loadx.exe: load2.o load2h.o load2gz.o loadx.o tempfile.o 
	$(CC) $(LDFLAGS) loadx.o load2.o load2h.o tempfile.o load2gz.o  -lexpat -lz   "d:\informix\bin\isqlt09a.dll"  "d:\informix\bin\igl4n304.dll"  "d:\informix\bin\iglxn304.dll"  "d:\informix\bin\igo4n304.dll"  -o loadx.exe
load2.dll: load2.o load2h.o load2gz.o tempfile.o  unload2.o unload2gzx.o unload2x.o unload2h.o unload2gz.o
	$(CC) $(LDFLAGSDLL) -shared -Wl,--out-implib,libload2.a load2.o load2h.o load2gz.o tempfile.o  unload2.o unload2gzx.o unload2x.o unload2h.o unload2gz.o -lz   "d:\informix\bin\isqlt09a.dll"  "d:\informix\bin\igl4n304.dll"  "d:\informix\bin\iglxn304.dll"  "d:\informix\bin\igo4n304.dll"  -o load2.dll


#getopt.o: getopt.c

load2h.o: load2h.ec load2.h load2cfg.h
load.o: load.ec load2.h load2cfg.h
load2.o: load2.ec load2.h load2cfg.h tempfile.h
unload2.o: unload2.ec unload2.h load2cfg.h tempfile.h
unload.o: unload.ec unload2.h load2cfg.h
unload2h.o: unload2h.ec unload2.h load2cfg.h
loadinc.o: loadinc.ec load2.h load2cfg.h

unloadx.o: unloadx.ec unload2.h load2cfg.h
unload2x.o: unload2x.ec unload2.h load2cfg.h
loadx.o: loadx.ec load2.h load2cfg.h
tempfile.o: tempfile.ec tempfile.h load2cfg.h
unload2gz.o: unload2gz.ec load2cfg.h
load2gz.o: load2gz.ec load2cfg.h
unload2gzx.o: unload2gzx.ec unload2.h
dbdiff.o: dbdiff.ec unload2.h load2.h load2cfg.h
tbcopy.o: tbcopy.ec unload2.h load2.h load2cfg.h
#impgen.exe: impgen.c
#	gcc impgen.c -o impgen.exe
