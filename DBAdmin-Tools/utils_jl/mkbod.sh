:   "$Id: mkbod.sh,v 1.3 1992/05/10 17:43:32 jl Exp $"
#
#	@(#)JLSS Informix Administration Tools Version 2 (1997-05-12)
#
#   Make Binary-Only Distribution

arg0=`basename $0 .sh`

if [ $# -ne 3 ]
then
	echo "Usage: $arg0 source object bod-file" >&2
	exit 1
fi

SOURCEDIR=${1}
OBJECTDIR=${2}

sed -e 's/[     ]*#.*//' -e '/^[    ]*$/d' ${3} |
{
status=0
while read dist comp
do

	case $dist in	# Handle variable setting lines
	*=*)	eval $dist $comp
			continue;;
	esac

	eval target=$OBJECTDIR/$dist
	if [ ! -f $target ]
	then
		tgtdir=`dirname $target`
		[ -d $tgtdir ] || mkpath $tgtdir
		echo $target
		eval comp=$comp
		case $comp in
		/*) # Absolute
			if [ ! -f $comp ]
			then
				echo "$arg0: cannot find $comp" >&2
				status=1
				continue
			fi
			cp $comp $target
			;;
		*)  # Relative
			eval source=$SOURCEDIR/$comp
			if [ ! -f $source ]
			then
				echo "$0: cannot find $source" >&2
				status=1
				continue
			fi
			if [ $source != $target ]
			then
				cp $source $target
			fi
			;;
		esac
	fi

done
exit $status
}
