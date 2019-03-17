:	"@(#)$Id: ixrestart.sh,v 1.4 1995/03/31 11:30:03 johnl Exp $"
#
#	Shutdown Informix-OnLine and then restart it.

arg0=`basename $0 .sh`

ixb=${INFORMIXDIR:-/usr/informix}/bin
tbstat=$ixb/onstat
tbmode=$ixb/onmode
tbinit=$ixb/oninit

if [ ! -f $tbstat ]
then
	tbstat=$ixb/tbstat
	tbmode=$ixb/tbmode
	tbinit=$ixb/tbinit
fi

if [ ! -f $tbstat ]
then
	echo "$arg0: cannot locate onstat or tbstat" >&2
	exit 1
fi

# If OnLine is running, shut it down
if $tbstat >/dev/null 2>&1
then
	# OnLine is running
	$tbmode -ky
	if $tbstat >/dev/null 2>&1
	then
		echo "$arg0: cannot shut down Online" >&2
		exit 1
	fi
fi

# Reset MSGPATH logfile
ixrstmsg

# Log is changed; restart OnLine
$tbinit
