default : ddhash_stats

CC = gcc
CFLAGS = -W -Wall -ansi -pedantic -O2

#CFLAGS = -W -Wall -ansi -pedantic -Wcast-align \
#        -Wpointer-arith -Wbad-function-cast -Wmissing-prototypes \
#        -Wstrict-prototypes -Wmissing-declarations -Winline -Wundef \
#        -Wnested-externs -Wcast-qual -Wshadow -Wconversion -Wwrite-strings \
#        -Wno-conversion -O2

#CFLAGS = -W -Wall -Wextra -ansi -pedantic -Wformat-nonliteral -Wcast-align \
#        -Wpointer-arith -Wbad-function-cast -Wmissing-prototypes \
#        -Wstrict-prototypes -Wmissing-declarations -Winline -Wundef \
#        -Wnested-externs -Wcast-qual -Wshadow -Wconversion -Wwrite-strings \
#        -Wno-conversion -O2

ddhash_stats_FILES.c = main.c hash.c dd_hash.c prime.c
ddhash_stats_FILES.o = ${ddhash_stats_FILES.c:.c=.o}

ddhash_stats : ${ddhash_stats_FILES.o}
	${CC} ${CFLAGS} ${ddhash_stats_FILES.o} -lm -o ddhash_stats

clean:
	rm ${ddhash_stats_FILES.o} ddhash_stats

dd_hash.o: dd_hash.c dd_hash.h hash.h prime.h
hash.o: hash.c hash.h
main.o: main.c dd_hash.h hash.h prime.h
prime.o: prime.c prime.h

# @(#) $Id: Makefile,v 1.1 2007/12/07 15:40:08 richard Exp $
