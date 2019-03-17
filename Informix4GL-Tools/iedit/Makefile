SHELL=/bin/sh
RUNNERCSRC = fgiusr.c fglutil.c dl.c regexif.c stdio.c qlist.c q2list.ec \
	tssbug.c
REGEXOBJ = re/regerror.o re/regexp.o re/regsub.o

EDIT4SRC = globals.4gl iedit.4gl
EDIT4OBJ = globals.4go iedit.4go
EDITFORMS = iedit.frm

CPP = /usr/lib/gcc/gcc-cpp

.SUFFIXES: .4 .4go .4gl .4gi .frm .per
.4gl.4go:
	fglpc $<

.per.frm:
	form4gl $<

.4.4gl:
	sed -e 's/\([^\]\)#.*/\1/' -e 's/^#.*//' -e 's/\\#/#/g' -e 's/^@/#/' -e 's/~/#/g' $< | $(CPP) > $@

.4go.4gi:
	cat $< > $@

.4.4go:
	sed -e 's/\([^\]\)#.*/\1/' -e 's/^#.*//' -e 's/\\#/#/g' -e 's/^@/#/' -e 's/~/#/g' $< | $(CPP) > $<gl
	fglpc $<gl

all: iedit.4gi ngo

iedit.4gi: globals.4go iedit.4go iedit.frm
	cat iedit.4go globals.4go > iedit.4gi

# This may fail!  If so, you may need to hack cfglgo/cfgldb to work
# with the .ec file.
# You can just delete it, and remove the functions from fgiusr.c, no loss.
ngo: $(RUNNERCSRC) regex
	cfglgo $(RUNNERCSRC) $(REGEXOBJ) -o ngo

ndb: $(RUNNERCSRC) regex
	cfgldb $(RUNNERCSRC) $(REGEXOBJ) -o ndb

fglutil.o dl.o : dl.h

regex:
	cd re && make

clean:
	rm -f *.o *.4gl *.4go re/*.o *.frm q2list.c
