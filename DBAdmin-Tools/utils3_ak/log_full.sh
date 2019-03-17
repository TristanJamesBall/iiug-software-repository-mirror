#!/usr/bin/ksh
(

PROG=`basename $0`
USER_LIST=informix
# BACKUP_CMD="onbar -l"
BACKUP_CMD="ontape -a"
EXIT_STATUS=0

EVENT_SEVERITY=$1
EVENT_CLASS=$2
EVENT_MSG="$3"
EVENT_ADD_TEXT="$4"
EVENT_FILE="$5"

case "$EVENT_CLASS" in
	23)	
		# onbar assumes no operator is present,
		# so all messages are written to the activity

		# log and there shouldn't be any output, but
		echo $* 
		# send everything to /dev/null just in case
		c=1
		for b in $3; do
		   if [[ $c -eq 3 ]]; then logno=$b; fi
		   c=$(( c + 1 ))
		done
		$BACKUP_CMD <<EOF 2>&1 >> /dev/null

n
EOF
		EXIT_STATUS=$?
		mv $INFORMIXDIR/archives/logfile $INFORMIXDIR/archives/logfile.$logno
		touch $INFORMIXDIR/archives/logfile
		chmod 660 $INFORMIXDIR/archives/logfile
		compress $INFORMIXDIR/archives/logfile.$logno &
		;;

# One program is shared by all event alarms.  If this ever gets expanded to
# handle more than just archive events, uncomment the following:
	*)
#		EXIT_STATUS=1
	;;
esac
) >>$INFORMIXDIR/archives/log_sh.log 2>&1

exit $EXIT_STATUS
