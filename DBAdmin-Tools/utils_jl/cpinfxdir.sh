:	"@(#)$Id: cpinfxdir.sh,v 1.3 1997/05/12 08:45:35 johnl Exp $"
#
#	Create Copy of Informix Directory

# Purpose:
#   Create a copy of some pre-existing Informix directory by creating
#   as few symlinks as possible, subject to the constraint that the
#   directories listed in the argument list are actually created as
#   local directories, and not as symlinks.  This allows, for example,
#   the msg/en_us/0333 or etc directories to be created as local
#   directories (which can, therefore, be modified), whereas the other
#   directories (eg bin or release) are created as symlinks which will
#   not, in general, be modifiable.
#
#   For use in projects like NewEra.
#
# Usage:
#
#   cpinfxdir [-vf] [-L local] [-R remote] [directory ...]
#
#   -L specifies the (local) Informix directory to be created
#   -R specifies the (remote) Informix directory to be copied
#   -f specifies that the existing local directory should be removed
#   -v specifies verbose output of what is happening
#
#   All directory names specified are relative to $INFORMIXDIR, and
#   the default list is "msg/en_us/0333 etc".  For many users, a more
#   appropriate default would be just etc.  The primary default for
#   the local directory is $INFORMIXDIR, and the primary default for
#   the remote directory is $ESQLCDIR.  The secondary defaults are
#   weird (because they are specific to NewEra and Anubis) and their
#   use is discouraged.

: ${LOCAL:=${INFORMIXDIR:-${MAKITA:-/vobs/makita}/esqlc}}
: ${REMOTE:=${ESQLCDIR:-/anubis1/informix/7.21.UC1}}
: ${MKPATH:="mkdir -p"}

arg0=`basename $0 .sh`
error(){
	echo "$arg0: $*" 1>&2
	exit 1
}

verbose=no
force=no
set -- `getopt fvL:R: ${@:+"$@"}`

while [ $# -gt 0 ]
do
    case "$1" in
    --) shift; break;;
    -f) force=yes;;
    -v) verbose=yes;;
    -L) LOCAL=$2; shift;;
    -R) REMOTE=$2; shift;;
    *)  usage;;
    esac
    shift
done

# Validate $REMOTE and $LOCAL
case "$REMOTE" in
/*) : OK;;
*)	error "$REMOTE is not an absolute pathname!";;
esac
if [ ! -d $REMOTE ]
then error "$REMOTE is not a directory"
elif [ -f $LOCAL ]
then error "$LOCAL is a file!"
fi

# Verify required directories under $REMOTE
dirlist="${*:-msg/en_us/0333 etc}"
for dir in $dirlist
do
	if [ ! -d $REMOTE/$dir ]
	then error "$dir does not exist under $REMOTE"
	fi
	case "$dir" in
	/*)	error "$dir is not a relative pathname";;
	esac
done

# Remove (and recreate) the existing $LOCAL
if [ $force = yes ] && [ -d ${LOCAL} ]
then
	[ $verbose = yes ] && echo Remove $LOCAL
	rm -fr ${LOCAL}
	${MKPATH} ${LOCAL}
elif [ ! -d ${LOCAL} ] && [ -h ${LOCAL} ]
then
	[ $verbose = yes ] && echo "Remove $LOCAL (unattached symlink)"
	rm -fr ${LOCAL}
	${MKPATH} ${LOCAL}
fi

# Create required directories under $LOCAL
pathlist=""
for dir in $dirlist
do
	[ $verbose = yes ] && echo Mkdir $LOCAL/$dir
	${MKPATH} ${LOCAL}/$dir
	pathlist="$pathlist $dir"
	x=`dirname $dir`
	while [ "$x" != "." ]
	do pathlist="$pathlist $x"
		x=`dirname $x`
	done
done

# Link all files and directories not already under $LOCAL to $REMOTE
cd ${LOCAL}
dirlist=`echo "."; find . -type d -print | sed 's%^\./%%' | sort -u`
for dir in $dirlist
do
	(
	cd $dir
	if [ $dir = "." ]
	then x=$REMOTE
	else x=$REMOTE/$dir
	fi
	for file in `ls $x`
	do
		if [ -d $file ]
		then : OK
		elif [ -f $file ]
		then : OK
		else
			if [ -h $file ]
			then
				echo "Remove $dir/$file (unattached symlink)"
				rm -f $file
			fi
			[ $verbose = yes ] && echo SymLink $dir/$file
			ln -s $x/$file $file
		fi
	done
	)
done
