#! /usr/bin/ksh

if [[ -x $INFORMIXDIR/bin/onstat ]]
then STAT=onstat
     Name=${ONCONFIG##onconfig.}
else STAT=tbstat
     Name=${TBCONFIG##tbconfig.}
fi
if [[ -z $Name ]]; then Name=out; fi
$STAT -d | tee ~informix/${STAT}.d.$Name | cut -c10-15,14-16,26-34,35-43,64-,45-51 |/bb/bin/dbsavail.p2
