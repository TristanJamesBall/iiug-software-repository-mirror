# Makefile "movetab" for HP/UX 10.20
# ANSI/C-Compiler is necessary

CC = cc
CFLAGS =  -static
#CFLAGS = -g -Ae -static
ESQL = esql
ESQLFLAGS = -nowarn -c
SRC = movetab.ec dblib.ec dblib.h movetab.per movetab.html Makefile
OBJ = movetab.o dblib.o
PACKAGE = ./mt.tar

movetab:	$(OBJ)
	$(ESQL) $(CFLAGS) movetab.o dblib.o -o movetab

movetab.o: movetab.ec dblib.h
	$(ESQL) $(ESQLFLAGS) $(CFLAGS) movetab.ec 

dblib.o: dblib.ec  dblib.h
	$(ESQL) $(ESQLFLAGS) $(CFLAGS) dblib.ec

package:
	tar cvfh $(PACKAGE) $(SRC) 
	gzip -f $(PACKAGE)

clean:
	rm movetab.o
	rm dblib.o
	rm movetab.c
	rm dblib.c
