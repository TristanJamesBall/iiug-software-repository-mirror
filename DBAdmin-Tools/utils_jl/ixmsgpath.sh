:	"@(#)$Id: ixmsgpath.sh,v 1.2 1993/06/13 11:48:04 jl Exp $"
#
#	Report on new, significant messages in MSGPATH file

arg0=`basename $0 .sh`

error(){
echo "$arg0: $*" >&2
exit 1
}

ixd=${INFORMIXDIR:-/usr/informix}
msg=`ixconfig MSGPATH`

[ -n "$msg" ] || error "cannot determine value for MSGPATH"
[ -f "$msg" ] || error "cannot locate MSGPATH file $msg"
[ -r "$msg" ] || error "cannot read MSGPATH file $msg"

logdir=$ixd/log
[ -d $logdir ] || error "cannot locate log directory $logdir"

msgpath=$logdir/msgpath
owc=`grep "^$msg	" $msgpath 2>/dev/null | cut -f2`
if [ -z "$owc" ]
then
	owc=1
	echo "$msg	$owc" >>$msgpath
fi
nwc=`wc -l <$msg`
nwc=`echo $nwc`

tmp=${TMPDIR:-/tmp}/msg.$$
trap "rm -f $tmp.*; exit 1" 1 2 3 13 15

# Collect new information
sed -n "${owc},${nwc}p" $msg >$tmp.1

# Update log record
ed - $msgpath <<!
?$msg?s/	[0-9][0-9]*/	$nwc/
w
q
!

# Report "Logical Log Files are Full" errors
if [ `grep -c 'Logical Log Files are Full' $tmp.1` -gt 0 ]
then
	grep -c 'Logical Log Files are Full' $tmp.1 |
	ixmail -s "$msg: Full Logical Logs"
fi

# Report on any other unexpected messages
# Sed script 1 deletes expected messages of no significance
# Sed script 2 deletes the date lines.  These are important,
# but should not trigger sending a message.
n=`
sed -e '/Logical Log Files are Full/d' \
	-e '/Logical Log [0-9][0-9]* Complete/d' \
	-e '/Logical Log [0-9][0-9]* Backed Up/d' \
	-e '/Checkpoint Complete/d' \
	$tmp.1 |
	tee $tmp.2 |
sed -e '/^Mon /d' \
	-e '/^Tue /d' \
	-e '/^Wed /d' \
	-e '/^Thu /d' \
	-e '/^Fri /d' \
	-e '/^Sat /d' \
	-e '/^Sun /d' \
	-e '/^[ 	]*$/d' |
wc -l`
if [ "$n" -gt 0 ]
then
	ixmail -s "Oddities in $msg" <$tmp.2
fi

rm -f $tmp.*
exit 0
