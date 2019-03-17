#	@(#)default.mk	8.6 97/04/17
#
#   @(#)Adapted for use by plain Make (no SCCS/RCS rules)
#
#	@(#):RMKVER:
#	Default RMK rules
#	Knows about: C, C++, Yacc, Lex, Perl, Shell, Include, Assembler
#	Also knows:  ISQL, I4GL, I4GL-RDS, RDSLIB and RDSLINK
#	RMK knows about SCCS and RCS
###############################################################################
#	Warning:
#	The order of the suffixes listed in .SUFFIXES is such that if you have a
#	set of rules which include files flex.l, flex.c and flex.o, RMK will always
#	make flex.o from flex.l, without using the intermediate flex.c as MAKE
#	would.  By altering the list of suffixes so that .c precedes .l (and
#	presumably .y), the behaviour can be reverted to that of MAKE.
#   Also, Perl scripts are given precedence over Shell scripts.
###############################################################################

###############################################################################
# Compilers and flags
ACEPREP       = saceprep	# ACE report compiler
ACEFLAGS      = -q			# Flags for ${ACEPREP}
AR            = ar			# Library archiving program
ARFLAGS       = ruv			# Flags for ${AR}
AS            = as			# Assembler
ASFLAGS       = 			# Flags for ${AS}
C4GL          = c4gl		# I4GL compiler
CC            = cc			# C compiler
CFLAGS        = -O			# Flags for ${CC}
CO            = co			# RCS Checkout
COFLAGS       = -q			# Flags for ${CO}
CP            = cp			# Copy command
CXX           = CC			# C++ compiler
CXXFLAGS      = -O			# Flags for ${CXX}
ESQL          = esql		# ESQL/C compiler
FORMBUILD.4GL = form4gl		# I4GL form compiler
FORMBUILD.SQL = sformbld	# ISQL form compiler
FORMFLAGS     = -q			# FLags for ${FORMBUILD.4GL} and ${FORMBUILD.SQL}
GET           = get			# SCCS Checkout
GFLAGS        = -s			# Flags for ${GET}
LD            = ld			# Linker
LDFLAGS       = 			# Flags for ${LD}
LEX           = lex			# Lex
LFLAGS        = 			# Flags for ${LEX}
LN            = ln			# Link command
MKMESSAGE     = mkmessage	# Message file compiler
MSGFLAGS      =				# Flags for ${MKMESSAGE}
MV            = mv		    # Move command
MX            = chmod +x    # Change mode to executable
RDS.COMPILER  = fglpc		# I4GL-RDS compiler
RDS.FLAGS     =				# Flags for ${RDS.COMPILER}
RDSLINK       = rdslink		# I4GL-RDS linker
RDSLINK-      =				# Flags for ${RDSLINK}
RDSLIB        = rdslib		# I4GL-RDS Library Tool
RM            = rm -f		# Delete files
YACC          = yacc		# Yacc
YFLAGS        = 			# FLags for ${YACC}
###############################################################################
# Define suffixes which are recognised.
# Note unusual hierarchy for suffixes:
# -- all high level languages (I4GL, ESQL/C, Yacc, Lex) are preferred to C
# -- C is preferred to assembler
# -- assembler is preferred to an object file
# It would be possible to define a .o: rule if desired.
# NB: there are no ~ suffixes, nor any .a rules

#	Define suffix list
SUFFIXES = .o .4go .4gl .ec .cc .cpp .cxx .C .y .l .c .s .h .pl .sh \
           .arc .ace .4ge .frm .4gf .4pr .per .iem .msg .4gi
.SUFFIXES:	${SUFFIXES}

# Used to force things to happen.  Everything is out of date w.r.t. .FORCE
.FORCE:

# Rule for extracting objects from SCCS
.SCCS_GET:
	cd ${@D} ; ${GET} ${GFLAGS} ${@F}

# Rule for extracting objects from RCS
.RCS_GET:
	cd ${@D} ; ${CO} ${COFLAGS} ${@F}

# Rule for inserting members into library
.LIBRARY:
	${AR} ${ARFLAGS} $@ $?
	-${RM} $?

# Rule for treating library members in same way as Augmented Make
.MEMBER:
	${AR} ${ARFLAGS} $@ $%
	-${RM} $%

# Rules for compiling C
.c:
	${CC} ${CFLAGS} $< -o $@ ${LDFLAGS}
.c.o:
	${CC} ${CFLAGS} -c $<

# Rules for compiling C++ (multiple suffixes complicate this)
.cc:
	${CXX} ${CXXFLAGS} $< -o $@ ${LDFLAGS}
.cc.o:
	${CXX} ${CXXFLAGS} -c $<
.cpp:
	${CXX} ${CXXFLAGS} $< -o $@ ${LDFLAGS}
.cpp.o:
	${CXX} ${CXXFLAGS} -c $<
.cxx:
	${CXX} ${CXXFLAGS} $< -o $@ ${LDFLAGS}
.cxx.o:
	${CXX} ${CXXFLAGS} -c $<
.C:
	${CXX} ${CXXFLAGS} $< -o $@ ${LDFLAGS}
.C.o:
	${CXX} ${CXXFLAGS} -c $<

# Rules for compiling Lex
.l:
	${LEX} ${LFLAGS} $<
	${CC} ${CFLAGS} -o $@ lex.yy.c ${LDFLAGS}
	-${RM} lex.yy.[co]
.l.o:
	${LEX} ${LFLAGS} $<
	${CC} ${CFLAGS} -c lex.yy.c
	${MV} lex.yy.o $@
	-${RM} lex.yy.c
.l.c:
	${LEX} ${LFLAGS} $<
	${MV} lex.yy.c $@

# Rules for compiling Yacc
.y:
	${YACC} ${YFLAGS} $<
	${CC} ${CFLAGS} -o $@ y.tab.c ${LDFLAGS}
	-${RM} y.tab.[co]
.y.o:
	${YACC} ${YFLAGS} $<
	${CC} ${CFLAGS} -c y.tab.c
	${MV} y.tab.o $@
	-${RM} y.tab.c

# Rules for "compiling" shell scripts
.sh:
	-${RM} $@
	${CP} $< $@
	${MX} $@

# Rules for "compiling" Perl scripts
.pl:
	-${RM} $@
	${CP} $< $@
	${MX} $@

# No rules are needed for include files

# Rules for compiling Assembler
.s:
	${AS} ${ASFLAGS} $< -o $@ ${LDFLAGS}
.s.o:
	${AS} ${ASFLAGS} -o $@ $<

# Rules for compiling I4GL (assuming 4.12/6.00 or later)
.4gl:
	${C4GL} ${CFLAGS} $< -o $@ ${LDFLAGS}
.4gl.4ge:
	${C4GL} ${CFLAGS} -o $*.4ge $< ${LDFLAGS}
.4gl.o:
	${C4GL} ${CFLAGS} -c $<
.4gl.ec:
	${C4GL} ${CFLAGS} -e $<
.4gl.a:
	${C4GL} ${CFLAGS} -c $<
	${AR} ${ARFLAGS} $@ $%
	${RM} $*.o

# Rules for compiling ESQL/C
.ec:
	${ESQL} ${CFLAGS} $< -o $@ ${LDFLAGS}
	-${RM} $*.[co]
.ec.o:
	${ESQL} ${CFLAGS} -c $<
	-${RM} $*.c
.ec.c:
	${ESQL} ${CFLAGS} -e $*.ec
.ec.a:
	${ESQL} ${CFLAGS} -c $<
	${AR} ${ARFLAGS} $@ $%
	-${RM} $*.c $*.o

# Rules for compiling SQL report files
.ace.arc:
	${ACEPREP} ${ACEFLAGS} $*

# Rules for compiling SQL form files
.per.frm:
	${FORMBUILD.SQL} ${FORMFLAGS} $*

# Rules for compiling message files
.msg.iem:
	${MKMESSAGE} ${MSGFLAGS} $< $@

# I4GL Forms with .4gf extension
.4gf.frm:
	-${RM} $*.per
	${LN} $*.4gf $*.per
	${FORMBUILD.4GL} ${FORMFLAGS} $*
	-${RM} $*.per

# I4GL Forms with .4pr extension
.4pr.frm:
	-${RM} $*.per
	${LN} $*.4pr $*.per
	${FORMBUILD.4GL} ${FORMFLAGS} $*
	-${RM} $*.per

# I4GL RDS compiling
.4gl.4go:
	${RDS.COMPILER} $<
.4gl.4gi:
	${RDS.COMPILER} $<
	${RDSLINK} -o $*.4gi ${RDSLINK-} $*.4go
	-${RM} $*.4go
