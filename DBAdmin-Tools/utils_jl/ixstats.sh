:	"@(#)$Id: ixstats.sh,v 1.2 1995/03/31 11:30:01 johnl Exp $"
#
#	Run TBSTAT and PS and record results in a log file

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

dt=`date +"%Y.%m.%d"`
tm=`date +"%H:%M:%S"`
LD=$INFORMIXDIR/log
if [ ! -d $LD/$dt ]
then
	mkdir $LD/$dt
fi

{
echo TBSTAT:
$tbstat -plu
echo
echo PS:
ps -ef
} >$LD/$dt/ts.$tm 
