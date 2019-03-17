

all: customfglgo customfgldb

customfglgo: fgiusr.c file_io.o
	cfglgo fgiusr.c $(LDFLAGS) $(LIBS) -o customfglgo

customfgldb: fgiusr.c file_io.o
	cfgldb fgiusr.c $(LDFLAGS) $(LIBS) -o customfgldb

file_io.o:file_io.c
	cc -c file_io.c

