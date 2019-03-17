:	"@(#)$Id: ixcheck.sh,v 1.2 1995/03/31 11:30:12 johnl Exp $"
#
#	Run tbcheck on OnLine system (and its databases), reporting oddities

arg0=`basename $0 .sh`

if [ $# -eq 0 ]
then

	# Do the full set of checks
	$0 -cr					# Reserved pages
	$0 -ce					# Extents
	dbnames |
	while read dbnum dbase
	do
		$0 -cc $dbase		# Catalogue
		$0 -cD $dbase		# Data pages
		$0 -cI $dbase		# Index pages
	done

else

	ixd=${INFORMIXDIR:-/usr/informix}
	ixb=$ixd/bin
	tbcheck=$ixb/oncheck
	if [ ! -f $tbcheck ]
	then tbcheck=$ixb/tbcheck
	fi
	if [ ! -f $tbcheck ]
	then
		echo "$arg0: cannot locate oncheck or tbcheck" >&2
		exit 1
	fi

	# Do one specific check
	tmp=${TMPDIR:-/tmp}/ixck.$$
	trap "rm -f $tmp.* ; exit 1" 1 2 3 13 15
	admfile=$arg0$1
	if [ ! -f $admfile ] 
	then
		if [ -f $ixd/etc/$admfile ]
		then admfile=$ixd/etc/$admfile
		elif [ -f $ixd/adm/$admfile ]
		then admfile=$ixd/adm/$admfile
		else echo "$arg0: cannot locate filter file $admfile" >&2
			 exit 1
		fi
	fi

	# tbcheck -cc succeeds with status 0
	# tbcheck -cI succeeds with status 0
	# tbcheck -cD succeeds with status 1	-- damn bugs!
	tbconfig=${ONCONFIG:-${TBCONFIG:-tbconfig}}
	$tbcheck $* >$tmp.1
	if [ $? -gt 128 ]
	then
		ixmail -s "$tbconfig: `basename $tbcheck` $* core dumped" <$tmp.1
	elif [ $? -ne 0 -a $? -ne 1 ]
	then
		ixmail -s "$tbconfig: `basename $tbcheck` $* failed" <$tmp.1
	elif sed -f $admfile $tmp.1 >$tmp.2 && [ -s $tmp.2 ]
	then
		ixmail -s "$tbconfig: `basename $tbcheck` $* errors" <$tmp.1
	fi
	rm -f $tmp.*

fi
