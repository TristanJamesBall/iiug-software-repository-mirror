#################################################################################
#!/usr/bin/ksh
#
# Author.: Vagner Pontes - vagnerpontes@ig.com.br
# Created: 17/Jan/2002
# Company: Yoshitec Informatica Ltda
#
#################################################################################

ARQRES="onstat_p.tmp"
ARQSYS="systables.tmp"
ARQUSR="onstat_t.tmp"
ARQWRK="work_join.tmp"

date
uname -a

echo "############################################################"
echo "                                                            "
echo "   Report - Buffer Utilization                              "
echo "                                                            "
echo "############################################################"

onstat -P | tail +4 > $ARQRES

echo "set isolation to dirty read; \
      unload to $ARQSYS delimiter ' ' \
       select partnum,tabname,substr(lower(hex(partnum)),5,6) \
	 from systabnames " | dbaccess sysmaster 2> /dev/null

onstat -t | tail +6 | awk ' { print $5,$4 } ' > $ARQUSR

TOTBUF=` grep Total $ARQRES | awk ' { print $2 } ' `

echo "Total Buffers: $TOTBUF\n"


join -e 0 -a 1 -j1 3 -j2 1 -o 1.1,1.2,1.3,2.2 $ARQSYS $ARQUSR > $ARQWRK

join -o 1.1,1.2,2.2,2.4 $ARQRES $ARQWRK | \
       sort -n -r -k 2 | awk -v TOT=$TOTBUF \
      ' BEGIN { \
	       printf "%10s" "%-21s" "%10s" "%6s" "%10s\n", \
	      "PARTNUM"," TABLE/INDEX","BUFFERS"," USERS","% TOT" \
	      } \
     	      { \
	      printf "%10s" " %-20s" "%10d" "%6d" "%10.2f\n", \
                       $1, $3, $2, $4, (($2/TOT)*100) } '


rm $ARQRES
rm $ARQSYS
rm $ARQUSR
rm $ARQWRK

