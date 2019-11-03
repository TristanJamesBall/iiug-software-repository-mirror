echo "Archive tpcc results for further analysis"
echo
echo
SOURCEDIR=`awk -F"=" ' $1 == "VARDIR" { print $2 } ' ifmx_db_layout.dat`
TARGETDIR=/home/StagingArea/tpcc_archive
this_date=`awk ' $0 ~ /^TEST PERFORMED ON / { gsub(":","",$5);printf ("%s_%s",$4,$5) }' $SOURCEDIR/medida.log`
this_dateDT=`awk ' $0 ~ /^TEST PERFORMED ON / { printf ("%s at %s",$4,$5) }' $SOURCEDIR/medida.log`
whnbr=`awk ' $0 ~ /^Number of warehouses/ { printf ("%03dw",$4) }' $SOURCEDIR/medida.log`
trmnbr=`awk ' $0 ~ /^Number of terminals for each warehouse/ { printf ("%02dt",$7) }' $SOURCEDIR/medida.log`
tpcfile=`grep -l "$this_dateDT" *.tpc`

TARGET=${TARGETDIR}/${this_date}_${whnbr}_${trmnbr}
if [ -d $TARGET ]
then
	echo "Directory $TARGET exists, exiting"
	exit 1
else
	echo -n "archiving tpcc results to $TARGET"
	cp -r $SOURCEDIR $TARGET
	cp $INFORMIXDIR/etc/$ONCONFIG $TARGET
	cp ifmx_db_layout.dat $TARGET
	onstat -g glo > $TARGET/onstat_g_glo.out
	onstat -R  > $TARGET/onstat_R.out
	env | sort > $TARGET/env.out

	if [ "$tpcfile" != "" ]
	then
		cp $tpcfile $TARGET
		perl tpc_summary.pl -res $tpcfile  -app TPCC-results.xls
	fi
	echo "  OK"
fi
