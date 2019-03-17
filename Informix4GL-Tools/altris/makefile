
LD=/usr2/develop/SCCS/objects
CFLAGS=-s -c

.SUFFIXES:
.SUFFIXES: .msg .hlp .4gl .o .per .frm .ace .arc .c .4go
.c.o:
	cc $(CFLAGS) $< $(SYSLIBS)
.msg.hlp:
	mkmessage $< 
.4gl.o:
	c4gl -nokeep $(CFLAGS) $< $(SYSLIBS)
.per.frm: 
	form4gl $<
.ace.arc: 
	saceprep $<
.4gl.4go:
	fglpc $<

SYSLIBS=\
-lisam


EXE=\
altris.4ge

RDS=\
altris.4gi

EXE: $(EXE)

RDS: $(RDS)

altris.4ge : altris.o key_press.o random.o
	c4gl -o altris.4ge altris.o key_press.o random.o $(SYSLIBS)
