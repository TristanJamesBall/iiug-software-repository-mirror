LIBS = -lm
EXECS = clien bench
EXPRESS=1
#EXPLAIN=
DOPREPARE=1
#
VARDIR=$(shell perl -lane ' if (/VARDIR=(.*)\b/) { printf "%s",$$1; } ' ifmx_db_layout.dat )
EXECDIR=$(shell perl -lane ' if (/EXECDIR=(.*)\b/) { printf "%s",$$1; } ' ifmx_db_layout.dat )

DEBUG=-g -pg
#DEBUG=

## regles pour compiler les esql C

%.o: %.ec
	esql -c $? $(DEBUG) -DEXPRESS=$(EXPRESS)


all: $(EXECS) Makefile
	echo $(EXECDIR) " " $(VARDIR)
	mkdir -p $(EXECDIR)
	mkdir -p $(VARDIR)
	cp $(EXECS) $(EXECDIR)
	cp ifmx_db_layout.dat $(EXECDIR)

extra.o: extra.c ../include/tpcc-BenchPace.h ../include/tpcc-structures.h
	cc -c $?

clien : client.o extra.o ../include/tpcc-BenchPace.h ../include/tpcc-structures.h
	esql -o $@ $? $(LIBS) $(DEBUG) -DDOPREPARE=$(DOPREPARE)

bench : bench.o extra.o ../include/tpcc-BenchPace.h ../include/tpcc-structures.h
	esql -o $@ $? $(LIBS) $(DEBUG) -DEXPRESS=$(EXPRESS)

cleantemp:
	rm -rf bench.c  check.c

cleanobj:
	rm -rf *.o
cleanexec:
	rm $(EXECS)

cleanall: cleantemp cleanobj cleanexec
