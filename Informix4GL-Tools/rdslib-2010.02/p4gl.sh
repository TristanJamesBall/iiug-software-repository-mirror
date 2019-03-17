#!/bin/ksh
#
# @(#)$Id: p4gl.sh,v 1.5 2010/02/28 22:01:19 jleffler Exp $
#
# I4GL p-code compiler - roughly analogous to c4gl
#
# This code is not safe when file names or path names contain white space.

: ${PC_COMPILER:=fglpc}
: ${PC_LINKER:=rdslink}

arg0=$(basename $0 .sh)
usestr="Usage: $arg0 [-chV] [-o output] file.4gl [... file.4go ...] [-L libdir] [-l lib]"

usage()
{
    echo $usestr 1>&2
    exit 1
}
help()
{
    echo $usestr
    echo
    echo "  -V          Print version information and exit"
    echo "  -c          Compile to object (.4go) file only"
    echo "  -h          Print this help message and exit"
    echo "  -L libdir   Search for libraries in named directory"
    echo "  -l libname  Search for liblibname.4ga and link code from it"
    echo "  -o output   Generate output to given file name (default: p4gl.4gi)"
    exit 0
}

set -- $(getopt chVo:l:L: "$@")

link=yes
output=p4gl.4gi
object=""
libdirs=""
libnames=""

while [ $# -gt 0 ]
do
    case "$1" in
    (-h)    help;;
    (-c)    link=no;;
    (-o)    output=$2; shift;;
    (-V)    echo $arg0 '- P4GL version $Revision: 1.5 $ ($Date: 2010/02/28 22:01:19 $)'; exit 0;;
    (-L?*)  libdirs="$libdirs -L $(expr $1 : '-L\(.*\)')";;
    (-L)    libdirs="$libdirs -L $2"; shift;;
    (-l?*)  libnames="$libnames -l $(expr $1 : '-l\(.*\)')";;
    (-l)    libnames="$libnames -l $2"; shift;;
    (--)    : OK;;
    (-*)    echo "Unrecognized option $1" 1>&2; usage;;
    (*.4gl) if ${PC_COMPILER} $1
            then object="$object $(basename $1 .4gl).4go"
            else link=no
            fi;;
    (*.4go) object="$object $1";;
    (*.4ga) libnames="$libnames $1";;
    (*)     echo "Unrecognized file name $1" 1>&2; usage;;
    esac
    shift
done

if [ $link = yes ]
then $PC_LINKER -o $output $object $libdirs $libnames
fi
