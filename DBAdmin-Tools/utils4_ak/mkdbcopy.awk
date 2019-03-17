# Assumes that input is a file named <mydatabase>.sql and uses the filename
# as the database name in the dbcopy commands that it generates.
#
# Also remember that one of the connections that dbcopy uses MUST be a 
# non-shared memory connection.  Our convention is that every server has 
# a TCP/IP alias that is the same as it's DBSERVERNAME but with an 's' for 
# sockets appended.  Therefore at execution time the script that this generates 
# will append an 's' to the source hostname.  If your conventions for hostnames 
# differs then modify this awk script to generate different dbcopy command 
# lines (usually just remove or change the 's' following ${SOURCE}.

BEGIN{
	blocking=10000
	delim=";"
	print "#!/usr/bin/ksh";
	print "if [[ $# -eq 0 && -z $REMOTE ]]; then echo \"$0  TARGET <SOURCE> <DATABASE>\"; exit 22; fi";
	print "if [[ $# -ge 1 ]]; then ";
	print "   export TARGET=$1";
	print "else";
	print "   export TARGET=$REMOTE";
	print "fi";
	print "if [[ $# -ge 2 ]]; then ";
	print "   export SOURCE=$2";
	print "else";
	print "   export SOURCE=$INFORMIXSERVER";
	print "fi";
	print "if [[ $# -ge 3 ]]; then";
	print "   export DBASE=$3";
	print "else";
	print "   export DBASE=${DBASE}";
	print "   if [[ -z $DBASE ]]; then";
	pos=index(FILENAME, "." );
	printf "        export DBASE=%s\n", substr( FILENAME, 1, (pos - 1) );
	print "   fi";
	print "fi";
}
# FNR==1{
	# pos=index(FILENAME, "." );
	# printf "export DBASE=%s\n", substr( FILENAME, 1, (pos - 1) );
# }
/create table/{ 
	if (split($3, a, ".") == 2)
	    printf  " dbcopy -f 1000 -F -w 10 -p 2 -h ${SOURCE}s -H $TARGET -t %s -f %d -l %s.unl -d $DBASE %s\n", a[2], blocking, a[2], delim; 
	else
	    printf  " dbcopy -f 1000 -F -w 10 -p 2 -h ${SOURCE}s -H $TARGET -t %s -f %d -l %s.unl -d $DBASE %s\n", a[1], blocking, a[1], delim; 
}
/CREATE TABLE/{ 
	printf  " dbcopy -f 1000 -F -w 10 -p 2 -h ${SOURCE}s -H $TARGET -t %s -f %d -l %s.unl -d $DBASE %s\n", $3, blocking, $3, delim; 
}
