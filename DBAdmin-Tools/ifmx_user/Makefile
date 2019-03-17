# Makefile "ifmx_user" (ANSI-C necessary)

CC = cc
CFLAGS = 
ESQL = esql
ESQLFLAGS = -static -nowarn -c
#ESQLFLAGS = -c
PACK_FILES = ifmx_user.ec ifmx_user.html Makefile 
SRC = ifmx_user.ec
OBJ = ifmx_user.o
PACK_NAME = ./ifmx_user.tar

ifmx_user:	$(OBJ)
	$(ESQL) $(OBJ) -o $@

$(OBJ): $(SRC)
	$(ESQL) $(ESQLFLAGS) $(CFLAGS) $(SRC)

package:
	pod2html ifmx_user.pod > ifmx_user.html
	tar cvfh $(PACK_NAME) $(PACK_FILES) 
	gzip -f $(PACK_NAME)

clean:
	rm ifmx_user.o
	rm ifmx_user.c
	rm ifmx_user.html
