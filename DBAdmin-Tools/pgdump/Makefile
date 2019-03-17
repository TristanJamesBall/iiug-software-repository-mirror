# Makefile for pgdump
#

TARGET = pgdump

OBJECTS = pgdump.o

SOURCE = $(OBJECTS:.o=.c)

CC = cc
CFLAGS = -Aa +O2 -D_INCLUDE_POSIX_SOURCE

.c.o:
	$(CC) $(CFLAGS) -c $*.c

$(TARGET): $(OBJECTS)
	$(CC) +O2 -o $@ $(OBJECTS)

$(OBJECTS): $(SOURCE)
