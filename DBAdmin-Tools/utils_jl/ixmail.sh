:	"@(#)$Id: ixmail.sh,v 1.1 1993/06/13 00:25:05 jl Exp $"
#
#	Conditionally send mail to user informix

tmp=${TMPDIR:-/tmp}/ixm.$$
trap "rm -f $tmp; exit 1" 1 2 3 13 15

# Filter out trailing blanks and tabs
# Remove multiple, identical lines
sed -e 's/[ 	][ 	]*$//' |
uniq >$tmp

# Is there anything left?
nc=`wc -c <$tmp`
if [ $nc -gt 1 ]
then
	# Yes -- send it
	users=
	title=
	flags=
	while [ $# -gt 0 ]
	do
		case "$1" in
		-s)	title="$2"; shift;;
		-?) flags="$flags $1";;
		*)  users="$users $1";;
		esac
		shift
	done
	: ${MAILER:=mailx}
	: ${users:=informix}
	: ${title='Informix Mail'}
	MAILRC=/dev/null ${MAILER} $flags -s "$title" ${users} <$tmp
fi

# Clean up
rm -f $tmp
exit 0
