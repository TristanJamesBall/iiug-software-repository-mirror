CC=gcc
CCOPT=-O -s
CFLAGS=$(CCOPT)
CHMOD=/bin/chmod
CP=/bin/cp
RM=/bin/rm

OBJS = 4tags.o
SRCS = 4tags.c

all: 4gltags
export : install clean
4gltags: $(OBJS)
	$(CC) $(CCOPT) -o 4gltags $(OBJS)
	
#install: 4gltags
#	-$(CHMOD) 666 /Sys/Bin/4gltags
#	$(CP) 4gltags /Sys/Bin/4gltags
#	-$(CHMOD) 511 /Sys/Bin/4gltags

clean:
	$(RM) -f $(OBJS)
	$(RM) -f 4gltags
