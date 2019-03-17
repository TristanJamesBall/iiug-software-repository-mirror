YACC=bison 
YFLAGS=--yacc -g
# YACC=yacc
# YFLAGS=
CC=gcc
CFLAGS=-I$(INFORMIXDIR)/incl/esql 

libmydates.a: mydates.o getdateandtime.o
	ar -rvs libmydates.a $?

getdateandtime.o: getdateandtime.y getdateandtime.h

mydates.o: mydates.c mydates.h getdateandtime.h

