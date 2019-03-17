:	"@(#)$Id: mkixcpio.sh,v 1.2 1997/02/10 14:36:41 johnl Exp $"
#
#	(Re)Create CPIO file from Informix Installation
#
#	CPIO file written to stdout

# cpio must be made follow any symbolic links, not just copy the
# contents of the link itself.  Default correct for SVR4.
: ${MKIXCPIO_FOLLOWSYMLINKS='L'}

arg0=`basename $0 .sh`
usage="Usage: $arg0 [-I informixdir] [-F filelist] [-adnsvV]"
: ${INFORMIXDIR:=/usr/informix}

cpioflags="-ocB${MKIXCPIO_FOLLOWSYMLINKS}"
removedemo=""
execute=yes
silent=no

error(){
	echo "$*" >&2
	exit 1
}

usage(){
	error "$usage"
}

set -- `getopt adnsvVF:I: ${@:+"$@"}`

while [ $# -gt 0 ]
do
	case "$1" in
	--) shift; break;;
	-a) cpioflags="${cpioflags}a";;
	-d) removedemo="-e /demo/d";;
	-n) execute=no;;
	-s) silent=yes;;
	-v) cpioflags="${cpioflags}v";;
	-V) cpioflags="${cpioflags}V";;
	-F) filelist="$filelist $2"; shift;;
	-I) INFORMIXDIR=$2; shift;;
	*)  usage;;
	esac
	shift
done

if [ $# -gt 0 ]
then usage
fi

# On Solaris, in both Bourne and Korn shell, the -d operator will follow
# any symlinks and check the real file at the far end.  This also applies
# to almost all the other test operators that check the file type, except
# for the test operators -h or -L which explicitly test for symlinks.
if [ ! -d $INFORMIXDIR ]
then error "$arg0: 'directory' $INFORMIXDIR isn't a directory"
fi

if [ -z "$filelist" ]
then filelist=`cd $INFORMIXDIR/etc; ls *files 2>/dev/null`
fi

files=""
for file in $filelist
do
	case $file in
	/*) nfile=$file;;
	*)  nfile=$INFORMIXDIR/etc/$file;;
	esac
	if [ -r $nfile ]
	then files="$files $nfile"
	else error "$arg0: cannot locate $nfile"
	fi
done

if [ -z "$files" ]
then error "$arg0: $INFORMIXDIR/etc does not contain any files lists"
fi

if [ $silent = no ]
then
	{
	rmd=${removedemo-' -- demo files omitted'}
	echo "Creating CPIO file with options $cpioflags$rmd"
	echo "Reference INFORMIXDIR is $INFORMIXDIR"
	sed -n '/^PRODUCT/s/PRODUCT[ 	]*//p' $files
	} 1>&2
fi

# Select all file/directory entries and sort uniquely
sed -e 's/#.*//' -e '/^[    ]*$/d' -e '/^PRODUCT/d' -e '/^NAME/d' \
	-e 's/[ 	].*//' $removedemo $files |
sort -u |

if [ $execute = yes ]
then cd $INFORMIXDIR; cpio $cpioflags
else cat -
fi
