:	"@(#)$Id: ixrstmsg.sh,v 1.1 1993/06/13 11:47:08 jl Exp $"
#
#	Restart the MSGPATH log file

arg0=`basename $0 .sh`

error(){
	echo "$arg0: $*" >&2
	exit 1
}

: ${INFORMIXDIR:=/usr/informix}
MSGPATH=`ixconfig MSGPATH`

[ -n "$MSGPATH" ] || error "cannot determine MSGPATH"
[ -f "$MSGPATH" ] || error "cannot locate MSGPATH file $MSGPATH"
[ -r "$MSGPATH" ] || error "cannot read MSGPATH file $MSGPATH"

# If running with more than one OnLine system on the machine, it is
# suggested that you use subdirectories under $INFORMIXDIR/log based
# on SERVERNAME or SERVERNUM, thus:
# LD=$INFORMIXDIR/log/`ixconfig SERVERNAME'
# LD=$INFORMIXDIR/log/server.`ixconfig SERVERNUM'
# You might want to error check the result of ixconfig.

# Rename MSGPATH file
dt=`date +"%Y.%m.%d"`
tm=`date +"%H:%M:%S"`
LD=$INFORMIXDIR/log
[ -d $LD ]     || mkdir $LD      || error "cannot create $LD directory"
[ -d $LD/$dt ] || mkdir $LD/$dt  || error "cannot create $LD/$dt directory"
mv $MSGPATH $LD/$dt/log.$tm

# Create a new, empty MSGPATH file
cat /dev/null >$MSGPATH
chmod 664 $MSGPATH
chgrp informix $MSGPATH
chown informix $MSGPATH

# Update the MSGPATH log-file for ixmsgpath
# This will ensure that errors are reported

# Ensure there is a MSGPATH log-file
msgpath=$LD/msgpath
if [ ! -f $msgpath ]
then
	cat /dev/null >$msgpath
	chmod 664 $msgpath
	chgrp informix $msgpath
	chown informix $msgpath
fi

# Ensure there is an entry for this configuration
if grep "^$MSGPATH	" $msgpath >/dev/null 2>&1
then : OK
else echo "$MSGPATH	1" >>$msgpath
fi

# Update the entry for this configuration
ed - $msgpath <<!
?$MSGPATH?s/	[0-9][0-9]*/	1/
w
q
!
