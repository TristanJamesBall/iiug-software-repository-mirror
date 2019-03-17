#!/bin/sh
# killidle.sh:  Kills idle logins. Run from cron
#       Author: Another Tim Schaefer creation
#       Latest: Wed Nov 30 15:29:46 EST 1994
#
# Notes: set up in root cron to run once every 10 minutes all the time
#
# Annex Servers:  The user gets bumped off back to the Local> prompt without
#                 trauma.
#
# To avoid getting bumped by this script run the idle.sh from your login in
# the background:  $ idle.sh &  
#
# This will keep your idle time current in the ps list.  Adjustable.
#
# Current bump-off time is set for one hour.  A typical user will sometimes
# get an extra 10 minutes depending on how much time they have accumulated
# when this script kicks off.  For example, if you have 58 minutes of idle
# time at kick-off, you won't get bumped.  So 10 minutes later your idle time
# is now over an hour and then you get bumped.
#
# Currently set up for a /admin/adm directory, but you can put it anywhere
# you like.
#
day1=Sun
day2=Mon
day3=Tue
day4=Wed
day5=Thu
day6=Fri
day7=Sat
HR_STR=`date +%H`
MN_STR=`date +%M`
DAY=`date +%a`
DATE_STR=`date`
if [ $HR_STR -eq 23 -a $MN_STR -eq 50 ] ; then
	if [ -f /admin/adm/killed.log ] ; then
		echo "End $DAY kill log: `date`" >> /admin/adm/killed.log
		mv /admin/adm/killed.log /admin/adm/killed.${DAY}
	fi
fi
echo " -------------- `date` -------------- " >> /admin/adm/killed.log
who -HuTt | grep -v root |  nawk ' { printf("%s %s %s %s %s\n", $1, $6, $7, $8, $9 ) } '  | \
sort | \
nawk ' gsub ( ":", " : ", $0 ) ' | nawk ' { printf("%s %s\n", NF, $0 ) } ' | \
nawk ' BEGIN { ps_id=0; run_str="" ;
		}
{ if ( $1 == 6 )
     {
     { if ( $6 ~ "old" )
          {
		  ps_id=$7
		  run_str=""
		  run_str= "ps -fu "$2" >> /admin/adm/killed.log"  
		system( run_str )
		  run_str= "kill -9 "ps_id  
		system( run_str )
		run_str=""
		run_str="'"$DATE_STR"'"
		{ printf( "OLD:%s %s %s %s\n",$2, $6, $7, run_str ) >> "/admin/adm/killed.log" }
          }
     }
     }
}

#
# Check the HOURS of accumulated time:
#

{ if ( $1 == 8 )
     {
     { if ( $6 > 0  ) 
            {
		ps_id=$9
		run_str=""
		run_str= "ps -fu "$2" >> /admin/adm/killed.log"  
		system( run_str )
		run_str=""
		run_str= "kill -9 "ps_id  
		system( run_str )
		run_str=""
		run_str="'"$DATE_STR"'"
		{ printf( "KILLED:%s IDLE:[%s Hours] PS:%s [%s]\n",$2,$6,$9,run_str ) >> "/admin/adm/killed.log" }
		break;
            }
     }
#
# Check the Minutes of accumulated time:
# If you want them off in less than an hour, then adjust here.
#
     { if ( $8 >= 59  ) 
            {
		ps_id=$9
		run_str=""
		run_str= "ps -fu "$2" >> /admin/adm/killed.log"  
		system( run_str )
		run_str=""
		run_str= "kill -9 "ps_id  
		system( run_str )
		run_str="'"$DATE_STR"'"
		{ printf( "KILLED:%s IDLE:[%s Minutes] PS:%s [%s]\n",$2,$8,$9,run_str ) >> "/admin/adm/killed.log" }
		break;
            }
     }
     }
}
'
/admin/adm/diag_fgo > /admin/adm/diag_fgo.log
