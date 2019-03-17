:	"@(#)$Id: ixremove.sh,v 1.7 1997/05/02 15:56:18 johnl Exp $"
#
#   Remove an Informix product from $INFORMIXDIR.
#   Does not remove any files used by products still installed.

arg0=`basename $0 .sh`
usage="Usage: $arg0 [-F filelist] [-I informixdir] [-nvq]"

# Verbose means report on the files removed
# Quiet means do not report on missing files
# The Verbose and Quiet options are not mutually exclusive
filelist=""
verbose=no
execute=yes
prodlist=""
quiet=no

set -- `getopt -fnqvF:I: ${@:+"$@"}`

while [ $# -gt 0 ]
do
    case "$1" in
    --)	shift
		break;;
	-q) quiet=yes;;
    -v)	verbose=yes;;
    -n)	execute=no;;
    -I) INFORMIXDIR="$2"
		shift;;
    -F) filelist="$filelist $2"
		shift;;
    *)	echo "$usage" >&2
		exit 1;;
    esac
    shift
done

if [ $# -gt 0 ]
then
    echo "$usage" >&2
    exit 1
fi

if [ ! -d ${INFORMIXDIR:=/usr/informix} ]
then
    echo "$arg0: The INFORMIXDIR 'directory' $INFORMIXDIR isn't a directory" >&2
    exit 1
fi

xflag=-u
if [ $verbose = yes ]
then xflag=${xflag}v
fi
if [ $execute = no ]
then xflag=${xflag}n
fi

if [ -z "$filelist" ]
then
    echo "$usage" >&2
    exit 1
fi

files=""
names=""
for file in $filelist
do
    case "$file" in
    /*) nfile=$file;;
    *)  nfile=$INFORMIXDIR/etc/`basename $file`;;
    esac
    if [ ! -r $nfile ]
    then echo "$arg0: cannot locate $nfile" >&2; exit 1
    else
        files="$files $nfile"
        names="$names -e `basename $nfile`"
    fi
done
echo "$arg0: removing files listed solely in $filelist from $INFORMIXDIR"

tmp=${TMPDIR:-/tmp}/unix.$$
trap "rm -f $tmp.?; exit 1" 1 2 3 13 15

ls $INFORMIXDIR/etc/*files >$tmp.1 2>/dev/null
fgrep $names $tmp.1 > $tmp.2 2>/dev/null
if [ -s $tmp.2 ]
then
    echo "These file lists will be ignored:"
    sed 's/^/   /' $tmp.2
fi
fgrep -v $names $tmp.1 > $tmp.2 2>/dev/null

ls $files > $tmp.1
# Add /dev/null to allow the remainder to be empty.
remainder="`comm -13 $tmp.1 $tmp.2` /dev/null"

streamline(){
sed -e 's/#.*//' \
	-e '/^[ 	]*$/d' \
	-e '/^PRODUCT/d' \
	-e '/^NAME/d' \
	-e 's/[ 	][ 	]*/ /g' $*
}

streamline $files     | sort -u >$tmp.1
streamline $remainder | sort -u >$tmp.2

# Set TEST_SYMLINK_OPTION in the environment if '-h' is not the correct option
H=${TEST_SYMLINK_OPTION:-'-h'}

comm -23 $tmp.1 $tmp.2 |
{
dirlist=""
while read file owner group perms link linkfile junk
do
	# Allow for absolute path names (probably shared libraries)
	case $file in
	/*) echo "echo Not removing absolute file name $file"; continue;;
	*)  ixfile=$INFORMIXDIR/$file;;
	esac
	if [ "$link" = REMOVE ]
	then : Ignore REMOVE files -- should not exist anyway!
    elif [ $H $ixfile ]
    then echo "rm -f $ixfile"
	elif [ -f $ixfile ]
    then echo "rm -f $ixfile"
    elif [ -d $ixfile ]
    then dirlist="$ixfile $dirlist"
    elif [ $quiet = no ]
	then echo "$arg0: warning $ixfile not found" >&2
    fi
done
# Remove directories (ignoring errors)
if [ -n "$dirlist" ]
then echo "rmdir $dirlist >/dev/null 2>&1"
fi
} |
sh ${xflag}

rm -f $tmp.?
