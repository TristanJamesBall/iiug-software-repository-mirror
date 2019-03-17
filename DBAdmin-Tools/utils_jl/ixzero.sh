:	"@(#)$Id: ixzero.sh,v 1.1 1995/03/31 11:29:43 johnl Exp $"
#
#	Reset statistics to zero

ixb=${INFORMIXDIR:-/usr/informix}/bin
tbstat=$ixb/onstat
if [ ! -f $tbstat ]
then tbstat=$ixb/tbstat
fi
if [ ! -f $tbstat ]
then
	echo "`basename $0 .sh`: cannot locate onstat or tbstat" >&2
	exit 1
fi

$tbstat -z
