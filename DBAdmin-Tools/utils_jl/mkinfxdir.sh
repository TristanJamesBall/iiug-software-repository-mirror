:	"@(#)$Id: mkinfxdir.sh,v 1.3 1996/06/20 15:47:34 johnl Exp $"
#
#   Create a new INFORMIXDIR from pre-installed software.
#
# * Should be run by root as ixcreate uses chown to set permissions.
# * The software is assumed to be installed in the remote directories with
#   the correct permissions if symbolic links (the default) are used.
# * If invoked with no filelist arguments, it installs I4GL, I4GL-RDS,
#   I4GL-ID, ISQL, OnLine, SE, ESQL/C (and I-Star and I-Net if available).

arg0=`basename $0 .sh`
usage="Usage: $arg0 [-I informixdir] [-T toolsdir] [-E enginedir] [-F filelist] [-cdfglnopsv]"

: ${IXCREATE:=ixcreate}
: ${MKDIR:="mkdir -p"}
ENGINES=${INFORMIXDIR:-/usr/informix}
TOOLS=${INFORMIXDIR:-/usr/informix}
INFX=.
SFLAGS=
filelist=

set -- `getopt cdfglnopsvE:T:I:F: ${@:+"$@"}`

while [ $# -gt 0 ]
do
    case "$1" in
    --)	shift
		break;;
    -c)	SFLAGS="${SFLAGS}c";;
    -d) SFLAGS="${SFLAGS}d";;
    -f) SFLAGS="${SFLAGS}f";;
    -g) SFLAGS="${SFLAGS}g";;
    -l)	SFLAGS="${SFLAGS}l";;
    -n)	SFLAGS="${SFLAGS}n";;
    -o) SFLAGS="${SFLAGS}o";;
    -p) SFLAGS="${SFLAGS}p";;
    -s)	SFLAGS="${SFLAGS}s";;
    -v)	SFLAGS="${SFLAGS}v";;
    -I)	INFX=$2
		shift;;
    -E)	ENGINES=$2
		shift;;
    -T)	TOOLS=$2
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

if [ ! -d $ENGINES ]
then
    echo "$arg0: engines 'directory' $ENGINES isn't a directory" >&2
    exit 1
elif [ ! -d $TOOLS ]
then
    echo "$arg0: tools 'directory' $TOOLS isn't a directory" >&2
    exit 1
fi

if [ -d $INFX ]
then : OK
elif $MKDIR $INFX
then : OK
else error "$arg0: unable to create new INFORMIXDIR $INFX"
fi

if [ -z "$filelist" ]
then
	filelist="nefiles fglfiles fgpfiles fgldbfiles sqlfiles
			  onlinefiles sefiles esqlfiles
			  netfiles starfiles"
fi

if [ -z "$SFLAGS" ]
then SFLAGS=ldv
fi

for file in $filelist
do
	case $file in
	fglfiles)		r=$TOOLS;;
	fgpfiles)		r=$TOOLS;;
	fgldbfiles)		r=$TOOLS;;
	sqlfiles)		r=$TOOLS;;
	nefiles)		r=$TOOLS;;
	onlinefiles)	r=$ENGINES;;
	sefiles)		r=$ENGINES;;
	esqlfiles)		r=$ENGINES;;
	netfiles|starfiles)
			if [ -f $ENGINES/etc/$file ]
			then r=$ENGINES
			else
				# Suppress -- 6.0x installation assumed
				continue
			fi;;
	*)		if [ -f $ENGINES/etc/$file ]
			then r=$ENGINES
			elif [ -f $TOOLS/etc/$file ]
			then r=$TOOLS
			else
				echo "$arg0: unknown product file $file" >&2
				continue
			fi;;
	esac
	echo "$IXCREATE -$SFLAGS -L $INFX -R $r -F $file"
done |
awk '{ if ($6 == oldsrc) { cmd = cmd " -F " $8; }
		else { print cmd; oldsrc = $6; cmd = $0; }
	}
END	{	print cmd; }' |
sh -x
