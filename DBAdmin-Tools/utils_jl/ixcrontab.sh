:	"@(#)$Id: ixcrontab.sh,v 1.1 1993/06/13 00:32:08 jl Exp $"
#
#	Run crontab, but only if real UID is "informix"

usr=`id | sed 's/uid=[0-9][0-9]*(\([^)]*\)).*/\1/'`
if [ "$usr" != "informix" ]
then echo "Not informix: crontab unchanged" >&2 && exit 1
else crontab ${@:+"$@"}
fi
