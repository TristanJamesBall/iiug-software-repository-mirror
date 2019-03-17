
COMPILER = c4gl
COMPILEFLAGS = -c

LINKER = c4gl
LINKFLAGS = -o

CLEANUP = rm -f

SRCFILES = i_globrp.4gl i_rowpop.4gl i_rputil.4gl i_sglob.4gl i_ssel.4gl i_tbedit.4gl i_tbpop.4gl i_tglob.4gl i_tobr.4gl i_util.4gl n_util.4gl 

#-----------------------------------------------------------------------------

i_tbed:	$(SRCFILES)
	$(COMPILER) $(SRCFILES) $(LINKFLAGS) i_tbed.4ge
	$(CLEANUP) *.ec *.c *.4bl 4gl.err

i_rptmn: i_rptmn.4gl	
	$(COMPILER) i_rptmn.4gl $(LINKFLAGS) i_rptmn.4ge
	$(CLEANUP) *.ec *.c *.4bl 4gl.err

all: i_tbed i_rptmn
