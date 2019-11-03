LIBS = -lm
EXECS = clien bench 
EXPRESS=1
#EXPLAIN=
DOPREPARE=1
#
VARDIR=$(shell awk -F"=" ' $$1 == "VARDIR" { print $$2 } ' ifmx_db_layout.dat)
EXECDIR=$(shell awk -F"=" ' $$1 == "EXECDIR" { print $$2 } ' ifmx_db_layout.dat)

DEBUG=#-g -pg

## regles pour compiler les esql C

%.o: %.ec
	esql -c $? $(DEBUG) -D EXPRESS=$(EXPRESS)


all: $(EXECS) Makefile
	echo $(EXECDIR)
	cp $(EXECS) $(EXECDIR)
	cp ifmx_db_layout.dat $(EXECDIR)

extra.o: extra.c ../include/tpcc.h
	cc -c $?

clien : client.o extra.o ../include/tpcc.h
	esql -o $@ $? $(LIBS) $(DEBUG) -D DOPREPARE=$(DOPREPARE)
 
bench : bench.o extra.o ../include/tpcc.h
	esql -o $@ $? $(LIBS) $(DEBUG) -D EXPRESS=$(EXPRESS) 


cleantemp:
	rm -rf bench.c  check.c  

cleanobj:
	rm -rf *.o
cleanexec:
	rm $(EXECS)

cleanall: cleantemp cleanobj cleanexec
