#!/bin/sh
## Script: logcheck.sh
## Date: February 13, 2002
## Modified:
##
## Author: AO-OIT-SDSD
## Maintained by: Tom Garner
## Version: 1.0
## Purpose: To establish what logs are contained on a logical
## log tape. This has been written to read tape's only and
## not a file. This will come later.

tput clear
echo "Enter tape id (0,1,2) \c"
read resp
echo "This process will take 5 to 10 minutes"
echo "Please be patient...thanks"
mt -f /dev/rmt/${resp}n rewind
sleep 300
echo ""
onlog -d /dev/rmt/${resp}n < /app01/informix/current/keystroke 1> /tmp/dumplog
grep BEGIN /tmp/dumplog | nawk ' { print $5 } ' | sort -u
echo ""
echo "Done...these are the logs on this tape."
echo "Please label the tape."
