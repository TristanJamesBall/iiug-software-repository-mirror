:	"$Id: instfile.sh,v 1.2 1992/05/10 17:43:36 jl Exp $"
#
#	@(#)JLSS Informix Administration Tools Version 2 (1997-05-12)
#
#	Install file
#	Put in named directory belonging to owner, group and with permissions set

case $# in
5)	if [ ! -f $1 ]
	then
		echo "$0: $1 not found"
		exit 1
	fi
	dname=$2/`dirname $1`
	if [ ! -d $dname ]
	then
		echo "$0: $dname is not a directory"
		exit 1
	fi
	mv $1 tmp.$$    # Save new file (just in case it is in correct place)
	rm -f $2/$1     # Remove existing destination file
	mv tmp.$$ $2/$1 # Store new file in correct place
	set -e
	chmod $5 $2/$1
	chgrp $4 $2/$1
	chown $3 $2/$1
	;;
*)	echo "Usage: $0 file dir owner group perms" >&2
	exit 1;;
esac
