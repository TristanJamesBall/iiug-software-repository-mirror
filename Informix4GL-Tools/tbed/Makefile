#####################################################################
# GMSP

COMPILER = c4gl
COMPILEFLAGS = -c

LINKER = c4gl
LINKFLAGS = -o

CLEANUP = rm -f

NAME = i_tbed.4ge 


SRCFILES = i_globrp.4gl i_rowpop.4gl i_rputil.4gl i_sglob.4gl i_tbedit.4gl i_tbpop.4gl i_tglob.4gl i_tobr.4gl i_util.4gl n_util.4gl 
OBJFILES = i_globrp.o i_rowpop.o i_rputil.o i_sglob.o i_tbedit.o i_tbpop.o i_tglob.o i_tobr.o i_util.o n_util.o 
LIBFILES = /swdev/vlvo.4gm/lib.a

#-----------------------------------------------------------------------------

$(NAME):	$(SRCFILES)
	$(COMPILER) $(SRCFILES) $(LINKFLAGS) $(NAME) 
	$(CLEANUP) *.ec *.c *.4bl 4gl.err
