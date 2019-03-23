# Makefile "cmp_row" for HP/UX 10.20
# ANSI/C-Compiler is necessary

CC = cc
CFLAGS = -static
#CFLAGS = -g -Ae -static
ESQL = esql
ESQLFLAGS = -nowarn -c
SRC = cmp_row.ec cmp_row.h dblib.ec dblib.h Makefile cmp_row.html
OBJ = cmp_row.o dblib.o
PACKAGE = ./cmp_row.tar

cmp_row:	$(OBJ)
	$(ESQL) $(CFLAGS) cmp_row.o dblib.o -o cmp_row

cmp_row.o: cmp_row.ec cmp_row.h dblib.h
	$(ESQL) $(ESQLFLAGS) $(CFLAGS) cmp_row.ec 

dblib.o: dblib.ec  dblib.h
	$(ESQL) $(ESQLFLAGS) $(CFLAGS) dblib.ec

package:
	pod2html cmp_row.pod > cmp_row.html 2> /dev/null
	tar cvfh $(PACKAGE) $(SRC) 
	gzip -f $(PACKAGE)

clean:
	rm cmp_row.o
	rm dblib.o
	rm cmp_row.c
	rm dblib.c
