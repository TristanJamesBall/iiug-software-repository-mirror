#######################################################################
# Make file for dbdiff2  
#######################################################################

INCLUDE_DIR = -I$(INFORMIXDIR)/incl -I$(<D) 
CFLAGS      = -c $(INCLUDE_DIR)

.SUFFIXES : .4gl .o .per .frm  .4gl .4go

.4gl.o :; c4gl $(CFLAGS) -o $@ $<        		    ;\
	rm -f  $(*F).c $(*F).ec 

# implied anyway
#.c.o :; cc $(CFLAGS) $< 

.per.frm :; - form4gl $< 

.4gl.4go :; $(INFORMIXDIR)/bin/fglpc $<

all		:	dbdiff2 server.frm w_log.frm

rds_all		:	dbdiff2.4gi server.frm w_log.frm

dbdiff2		:	dbdiff2.o dialg_lib.o lib_c.o
			c4gl -o $@ dbdiff2.o dialg_lib.o lib_c.o

dbdiff2.4gi	:	dbdiff2.4go dialg_lib.4go rds_lib.4go
			cat dbdiff2.4go dialg_lib.4go rds_lib.4go > $@

sharfile	:	READ.ME dbdiff2.4gl
			shar READ.ME history Makefile dialg_lib.4gl \
			dbdiff2.4gl server.per w_log.per lib_c.c rds_lib.4gl \
			> dbdiff2.sh

dbdiff2.o	:	dbdiff2.4gl

dialg_lib.o	:	dialg_lib.4gl

dialg_lib.4go	:	dialg_lib.4gl

rds_lib.4go	:	rds_lib.4gl
