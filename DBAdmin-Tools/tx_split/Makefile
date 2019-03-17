# Makefile "tx_split" for HP/UX 10.20
# ANSI/C-Compiler is necessary

CC = cc
CFLAGS = -static
#CFLAGS = -g -Ae -p -static
ESQL = esql
ESQLFLAGS = -nowarn -c
SRC = tx_split.ec dblib.ec dblib.h Makefile tx_split.html
OBJ = tx_split.o dblib.o
PACKAGE = ./tx_split.tar

tx_split:	$(OBJ)
	$(ESQL) $(CFLAGS) tx_split.o dblib.o -o tx_split

tx_split.o: tx_split.ec dblib.h
	$(ESQL) $(ESQLFLAGS) $(CFLAGS) tx_split.ec 

dblib.o: dblib.ec  dblib.h
	$(ESQL) $(ESQLFLAGS) $(CFLAGS) dblib.ec

package:
	pod2html tx_split.pod > tx_split.html 
	tar cvfh $(PACKAGE) $(SRC) 
	gzip -f $(PACKAGE)

clean:
	rm tx_split.o
	rm dblib.o
	rm tx_split.c
	rm dblib.c
