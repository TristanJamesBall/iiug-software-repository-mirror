
# Configuration variables 
# =======================

# If you change anything of these, please run "make; make install" to 
# apply the changes to the code.
#
#the following values are found in the src/ifmx_db_layout.dat
# VARDIR is the directory where the sessions results are written
VARDIR=$(shell perl -lane 'if (/VARDIR=([\w\/\-\.]+)\s+/) { printf "%s",$$1;}' src/ifmx_db_layout.dat)
#
# EXECDIR stores where the executable files will be stored during the
EXECDIR=$(shell perl -lane ' if (/EXECDIR=([\w\/\-\.]+)\s+/) { printf "%s",$$1; } ' src/ifmx_db_layout.dat )

# BENCHPACE will configure the pace of execution of the client scenarios
# Possible values:
# Lazy: user work at a quiet pace, with long think time and typing slowly
# Human: user work at a normal pace, with moderate think time and typing normally
# Stress: 0 second think time, 0 second typing
# each file include/tpcc.h.$BENCHPACE contains fixed values of Benchmark pace + all the C structures definitions
# Make will copy those values to the 'valid' tpcc.h file before compile
BENCHPACE=$(shell perl -lane ' if (/BENCHPACE=([\w\/\-\.]+)\s+/) { printf "%s",$$1; } ' src/ifmx_db_layout.dat )

# INCLUDEPATH stores the location of PostgreSQL include files.
#export INCLUDEPATH = $(HOME)/tpcc-uva/pgsql/include/

# LIBSPATH stores the location of PostgreSQL library files.
#export LIBSPATH = $(HOME)/tpcc-uva/pgsql/lib/

# USERNAME stores the user name under which PostgreSQL will run. The
# most common options are to run PostgreSQL in our user account or to 
# run PostgreSQL under user "postgres". By default we choose the first
# option: modify USERNAME if you choose another one.
# export BENCH_USERNAME = $(USER)
#export BENCH_USERNAME = "informix"
#export BENCH_PASSWD = "informix"

# Do not touch anything after this point.
# ---------------------------------------------------------------------

EXECS = bench clien 

all: Makefile 
	echo $(VARDIR) $(EXECDIR) $(BENCHPACE)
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

