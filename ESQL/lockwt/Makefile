# Makefile "lock-wt" for HP/UX 10.20
# ANSI/C-Compiler is necessary

CC = cc
CFLAGS = -static
#CFLAGS = -g -Ae -p -static
ESQL = esql
ESQLFLAGS = -nowarn -c
SRC = lockwt.ec dblib.ec dblib.h Makefile lockwt.html
OBJ = lockwt.o dblib.o
PACKAGE = ./lockwt.tar

lockwt:	$(OBJ)
	$(ESQL) $(CFLAGS) lockwt.o dblib.o -o lockwt

lockwt.o: lockwt.ec dblib.h
	$(ESQL) $(ESQLFLAGS) $(CFLAGS) lockwt.ec 

dblib.o: dblib.ec  dblib.h
	$(ESQL) $(ESQLFLAGS) $(CFLAGS) dblib.ec

package:
	tar cvfh $(PACKAGE) $(SRC) 
	gzip -f $(PACKAGE)

clean:
	rm lockwt.o
	rm dblib.o
	rm lockwt.c
	rm dblib.c
