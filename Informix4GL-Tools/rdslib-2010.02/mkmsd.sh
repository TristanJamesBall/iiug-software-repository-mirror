#!/bin/ksh
#
#   @(#)$Id: mkmsd.sh,v 2.8 2010/03/09 22:45:32 jleffler Exp $
#
#   @(#)RDSLIB Version 2010.02 (2010-09-04)
#
#   Make Modifiable Source Distribution
#   POSIX shells only: uses test operator -nt (newer than)

arg0=`basename $0 .sh`

qflag=no
switch=x
while getopts qst opt
do
    case "$opt" in
    q)  qflag=yes;;
    t)  switch=t;;
    s)  switch=s;;
    *)  echo "Usage: $arg0 [-qst] source object msd-file" >&2
        exit 1;;
    esac
done
shift `expr $OPTIND - 1`

if [ $# -ne 3 ]
then
    echo "Usage: $arg0 [-qst] source object msd-file" >&2
    exit 1
fi

SOURCEDIR=${1}
OBJECTDIR=${2}

: ${CP:=cp -p}  # POSIX.2

sed -e 's/[     ]*#.*//' -e '/^[    ]*$/d' ${3} |
{
status=0
while read msdfile master
do

    case $msdfile in    # Handle variable setting lines
    *=*)    eval $msdfile $master
            continue;;
    esac

    eval target=$OBJECTDIR/$msdfile
    eval master=$master
    case $master in
    /*) source=$master;;
    *)  eval source=$SOURCEDIR/$master;;
    esac

    case "$switch" in
    s)  echo "$source"
        [ -f "$source" ] || echo "$arg0: $source not found" 1>&2
        status=1;;
    t)  echo "$target";;
    *)  if [ ! -f $target -o $source -nt $target ]
        then
            tgtdir=`dirname $target`
            [ -d $tgtdir ] || mkpath $tgtdir
            [ $qflag = yes ] || echo $target
            rm -f $target   # It might exist but it's out of date
            case $master in
            /*) # Absolute
                if [ ! -f $master ]
                then
                    echo "$arg0: cannot find $master" >&2
                    status=1
                    continue
                fi
                ${CP} $master $target
                ;;
            *)  # Relative
                if [ ! -f $source ]
                then
                    echo "$0: cannot find $source" >&2
                    status=1
                    continue
                fi
                if [ $source != $target ]
                then ${CP} $source $target
                fi
                ;;
            esac
        fi
        ;;
    esac

done
exit $status
}
