#!/usr/bin/ksh

########################################################################################
#
# topdb.sh: like top command in Unix
# Author: Vagner Pontes
# Company: Yoshitec Informatica Ltda - www.yoshitec.com.br
#
########################################################################################


ARQAUX=topdb.aux

if [ -r $ARQAUX ]
    then
       rm topdb.aux
fi

echo "Wait ... (20 Interactions | onstat -g act)"

date

CONT=1
while true
do

  if [ $CONT -gt 20 ]
     then
	break
  fi

  onstat -g act | tail +6 | grep sqlexec | awk ' { print substr($1,1,8),"|",$6,"|" } ' >> $ARQAUX

  CONT=` expr $CONT + 1 `


done;


echo "create temp table tmp_topdb (col1 char(10), col2 char(10)) with no log ; \
      load from $ARQAUX insert into tmp_topdb; \
      select trunc(count(*)) Exec,a.sid,a.username as user,a.pid,a.hostname as host \
	from tmp_topdb x, sysscblst a, sysrstcb b \
	  where a.address = b.scb and a.addresspad = b.scbpad \
	    and bitval(b.flags, '0x80000') = 1 \
	    and b.tid = x.col1 \
	     group by 2,3,4,5 having count(*)>1 order by 1 desc " | \
	     dbaccess sysmaster  2> /dev/null


date
