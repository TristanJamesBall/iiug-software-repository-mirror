#!/bin/sh
#
#   idle.sh
#

while true
do
idle_min=`who -HuTt | grep $LOGNAME | awk ' { print $7  } ' | awk -F":" ' { gsub( 0,"",$2); print $2 }' `
if [ "$idle_min" = "" ] ; then
     idle_min=0
fi
if [ $idle_min -ge 2 ] ; then
   echo "Hello World: $LOGNAME [$idle_min]  `date`"
   echo "\07 \07 \07"
fi
sleep 60
done
