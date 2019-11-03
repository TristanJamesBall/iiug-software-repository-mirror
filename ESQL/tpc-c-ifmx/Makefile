
# Configuration variables 
# =======================

# If you change anything of these, please run "make; make install" to 
# apply the changes to the code.

# VARDIR stores where the auxiliary files will be stored during the
# benchmark execution. Do not forget the last slash!
VARDIR = /home/StagingArea/tpcc/vardir/

# EXECDIR stores where the executable files will be stored during the
# installation. Do not forget the last slash!
EXECDIR = /home/StagingArea/tpcc/bin/

# BENCHPACE will configure the pace of execution of the client scenarios
# Possible values:
# Human: user work at a quiet pace, with long think time and typing slowly
# Stress: 0 second think time, 0 second typing
# each file include/tpcc.h.$BENCHPACE contains fixed values of Benchmark pace + all the C structures definitions
# Make will copy those values to the 'valid' tpcc.h file before compile
BENCHPACE=Human

# INCLUDEPATH stores the location of PostgreSQL include files.
#export INCLUDEPATH = $(HOME)/tpcc-uva/pgsql/include/

# LIBSPATH stores the location of PostgreSQL library files.
#export LIBSPATH = $(HOME)/tpcc-uva/pgsql/lib/

# USERNAME stores the user name under which PostgreSQL will run. The
# most common options are to run PostgreSQL in our user account or to 
# run PostgreSQL under user "postgres". By default we choose the first
# option: modify USERNAME if you choose another one.
# export BENCH_USERNAME = $(USER)
export BENCH_USERNAME = "informix"
export BENCH_PASSWD = "informix"

# Do not touch anything after this point.
# ---------------------------------------------------------------------

EXECS = bench clien 

all: Makefile 
	cd include; ./configure-variables $(VARDIR) $(EXECDIR) $(BENCHPACE)
	cd src; make

install: all
	install -d $(VARDIR)
	install -d $(EXECDIR)
	cd bin; install $(EXECS) $(EXECDIR)


uninstall:
	rm -rf $(EXECDIR)/clien 
	rm -rf $(EXECDIR)bench

clean:
	rm -f include/tpcc.h
	cd src; make cleanall
	cd bin; rm -rf $(EXECS) 

