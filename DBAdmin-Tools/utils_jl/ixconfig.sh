:	"@(#)$Id: ixconfig.sh,v 1.2 1995/03/31 11:31:04 johnl Exp $"
#
#	Return value of ONCONFIG or TBCONFIG parameter
#
#	Usage: ixconfig parameter [configfile]
#	Default config file: tbconfig

arg0=`basename $0 .sh`

case $# in
1|2)	: OK;;
*)	echo "Usage: $arg0 parameter [configfile]" >&2
	exit 1;;
esac

parameter=$1
tbconfig=${2:-${ONCONFIG:-${TBCONFIG:-tbconfig}}}
if [ -f $tbconfig ]
then configfile=$tbconfig
else configfile=${INFORMIXDIR:-/usr/informix}/etc/$tbconfig
fi

error(){
echo "$arg0: $*" >&2
exit 1
}

[ -f $configfile ] || error "cannot locate config file $configfile" 
[ -r $configfile ] || error "cannot read config file $configfile"

blanktab=" 	"
tab="	"

# Analysis of SED script
# 1. Strip leading blanks/tabs
# 2. Strip comments
# 3. Strip blank lines
# 4. Delete lines not matching parameter
# 5. Replace blanks/tabs by tab
sed -e "s/^[$blanktab]*//" \
	-e "s/[$blanktab]*#.*//" \
	-e "/^[$blanktab]*$/d" \
	-e "/$parameter[$blanktab]/!d" \
	-e "s/[$blanktab][$blanktab]*/$tab/g" \
	$configfile |
cut -f2
