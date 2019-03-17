#------------------------------------------------------------------------------#
 
# Informix directory
IDIR = /usr/informix

# AT&T compiler ( preferred by Informix )
CC   = rcc

# Preprocessor to produce 4gl from 4gp files.
PREP = m4

# 4GL to ESQL/C compiler
FGLE = $(IDIR)/lib/fglc

# ESQL/C to C compiler
SQLC = $(IDIR)/lib/fglc2

# Our libraries and standard libraries
LIB  = # -lintl -lcurses

# Included because of Informix recommendation
FLG  = -Dunix -Di386

# Directory for Informix include files
INCL = -I$(IDIR)/incl

# Informix FORM compiler.
FRMC = form4gl

# Libraries to build Informix executables
LIB4 = $(IDIR)/lib/lib4gl.a $(IDIR)/lib/libnforms.a $(IDIR)/lib/libfesql.a

#------------------------------------------------------------------------------#

# FGPSRC, FGLSRC, SQLSRC, CSRC, FRMSRC, LIB1, LIB2, LIB3, CFL, LINKFL, EXENAME
# may be defined, if any, in makefile.prj file
include makefile.prj

FGPOBJ = $(FGPSRC:.4gp=.o)
FGLOBJ = $(FGLSRC:.4gl=.o)
SQLOBJ = $(SQLSRC:.ec=.o)
COBJ   = $(CSRC:.c=.o)
FRMOBJ = $(FRMSRC:.per=.frm)

#------------------------------------------------------------------------------#

.SUFFIXES : .4gp .4gh .4gl .ec .c .h .o .a .per .frm

.4gp.o :
	@echo -n "Producing: $(<:.4gp=.4gl) "
	@$(PREP) $<	> $(<:.4gp=.4gl)
	@echo -n "$(<:.4gp=.ec) "
	@$(FGLE) $(<:.4gp=.4gl)
	@echo "$(<:.4gp=.c)"
	@$(SQLC) -4GL $(<:.4gp=.ec)
	@echo -n "Compiling ...   "
	@$(CC) -c $(INCL) $(<:.4gp=.c)
	@echo "Removing unnecessary files ..."
	@rm $(<:.4gp=.c) $(<:.4gp=.ec) $(<:.4gp=.4gl)

.4gl.o :
	@echo "Producing $(<:.4gl=.ec) ..."
	@$(FGLE) $<
	@echo "Producing $(<:.4gl=.c) ..."
	@$(SQLC) -4GL $(<:.4gl=.ec)
	@echo "Compiling ..."
	@$(CC) -c $(INCL) $(<:.4gl=.c)
	@echo "Removing unnecessary files ..."
	@rm $(<:.4gl=.c) $(<:.4gl=.ec)

.ec.o :
	$(SQLC) -4GL $<
	@echo "Compiling ..."
	$(CC) -c $(INCL) $(<:.ec=.c)
	@echo "Removing unnecessary files ..."
	@rm $(<:.ec=.c)

.c.o :
	@echo "Compiling ..."
	$(CC) -c $<

.per.frm :
	@echo "Compiling forms ..."
	$(FRMC) $<

#------------------------------------------------------------------------------#

$(EXENAME): $(FGPOBJ) $(FGLOBJ) $(SQLOBJ) $(COBJ) $(FRMOBJ)
	@echo "Assembling executable file '$(EXENAME)' ..."
	@c4gl $(CFL) $(FGPOBJ) $(FGLOBJ) $(SQLOBJ) $(COBJ) -o $(EXENAME) $(LINKFL) \
				$(LIB1) $(LIB4) $(LIB2) $(LIB) $(LIB3)
	@echo "Done."

include makefile.depend

#------------------------------------------------------------------------------#
