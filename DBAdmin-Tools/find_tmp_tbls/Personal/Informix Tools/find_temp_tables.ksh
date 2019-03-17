#!/bin/ksh
#############################################################################
# Shell Script to print which Temp Tables belong to which session
#
# Author: Rajib Sarkar
#         Advisory Support Engineer
#         IBM Data Management Group
#
#
# Inputs: 
# Argument 1 -- -b[rief]  -- To print the name of Temp Tables and num rows
#            -- -d[etail] -- To print the name, columns and num rows of each
#			     temp table
# Argument 2 -- -f <filename> -- To log the output, default is screen
# (optional)
#
# Version 1.2 -- Prints the correct nrows and npused for the temp table.
#
# Version 1.3 -- Made the script compatible to Linux OS as well.
#
# Version 1.4 -- Takes care of nrows/npused for Fragmented tables
#
# Version 1.5 -- Prints out the DBSPACE and DATABASE information for TEMP
#                TABLES as well
##############################################################################
set +x
osname=`uname -s`
if [ $osname = "SunOS" ];then
   AWK=nawk
   GREP=/usr/xpg4/bin/grep
else
   AWK=awk
   GREP=grep
fi

log_statement()
{
  if [ "x$LOGFILE" != "x" ];then
    echo $* >> $LOGFILE 
    echo $*
  else
    echo $*
  fi
}

process_fragments()
{

 set +x
 fraglist=$1
 frag_start=`onstat -g dmp $fraglist ddlfraglist_t|$GREP "lf_frag "|awk '{print $NF;}'`
 frag_start=`strip_address $frag_start`
 onstat -g dmp $frag_start 'ddlfrag_t,LL(lf_next)'|$GREP -e "lf_fragid" |awk '{print $NF;}' > tmp_fragment

 nrows=0
 npused=0
 for partn in `cat tmp_fragment`
 do 
    dbaccess sysmaster - <<EOF 1>/dev/null 2>&1
      unload to tmp_now
      select npused, nrows
	from sysptnhdr
       where partnum = $partn;
EOF
    rows=`cat tmp_now|cut -d"|" -f2`
    pused=`cat tmp_now|cut -d"|" -f1`
    nrows=`expr $nrows + $rows`
    npused=`expr $npused + $pused`
    rm tmp_now
 done
 echo "$nrows.$npused"
 set +x
}

process_dbspace_fragments()
{

 fraglist=$1
 frag_start=`onstat -g dmp $fraglist ddlfraglist_t|$GREP "lf_frag "|awk '{print $NF;}'`
 frag_start=`strip_address $frag_start`
 onstat -g dmp $frag_start 'ddlfrag_t,LL(lf_next)'|$GREP -e "lf_fragid" |awk '{print $NF;}' > tmp_fragment

 ctr2=1
 for partn in `cat tmp_fragment`
 do 
    dbaccess sysmaster - <<EOF 1>/dev/null 2>&1
      unload to tmp_now
	 select "Fragment#$ctr2:",name
	   from sysdbspaces
	  where dbsnum = TRUNC((($partn - MOD($partn,1048576))/1048576),0);
EOF
    set +x
    field1=`cat tmp_now|cut -d"|" -f1`
    field2=`cat tmp_now|cut -d"|" -f2`
    echo "$field1 $field2" >> tmp_dbspace
    rm tmp_now
    ctr2=`expr $ctr2 + 1`
    set +x
 done
}

process_dbspace(){
  set +x
  CTR=$1
  ## Get partnum infomation
partinfo=`ex +$CTR tmp_partnum <<EOF | tail -1
p
q!
EOF`

  >tmp_dbspace
  partn=`echo $partinfo|cut -d"." -f1`
  fraglist=`echo $partinfo|cut -d"." -f2`
  fraglist=`strip_address $fraglist`

  if [ "$partn" != "0" ];then
    dbaccess sysmaster - <<EOF 1>/dev/null 2>&1
      unload to tmp_now
	 select "Table is in: ",name
	   from sysdbspaces
	  where dbsnum = TRUNC((($partn - MOD($partn,1048576))/1048576),0);
EOF
    field1=`cat tmp_now|cut -d"|" -f1`
    field2=`cat tmp_now|cut -d"|" -f2`
    echo "$field1 $field2" >> tmp_dbspace
    rm tmp_now
  else
    process_dbspace_fragments $fraglist
  fi
  set +x
}


print_column_info() 
{
  COLUMN_T=$1 
  onstat -g dmp $COLUMN_T 'ddcol_t,LL(ddc_next)'|$GREP -e "ddc_name" -e "ddc_type" -e "ddc_len"|$AWK '{i++; print i" "$NF;}'|sed "s/\"//g"|while read record
  do
   field1=`echo $record|cut -d" " -f1`
   field2=`echo $record|cut -d" " -f2`
   val=`echo $field1%3|bc`
   if [ val -eq 0 ];then
     echo "$value$field2"
     value=`echo`
   else
     value=`echo "$value$field2"`
     value=`echo "$value."`
   fi
  done > colinfo

  num=1
  for record in `cat colinfo`
  do
   colname=`echo $record|cut -d"." -f1`
   col_type=`echo $record|cut -d"." -f2`
   col_length=`echo $record|cut -d"." -f3`

   print_stmt=`echo "Name: $colname Type: ${coltype[$col_type]}   Column#: $num"`
   log_statement $print_stmt
   num=`expr $num + 1`
  done
}

print_index_info()
{
  INDEX_T=$1
  onstat -g dmp $INDEX_T 'ddidx_t,LL(ddil_next)'|$GREP -e "ddil_name" -e "ddil_colno" > tempfile

  $AWK 'BEGIN{flag=0}
  {
  if ($1 == "ddil_name")
    index_name=$NF;
  else
   {
    if(flag == 0)
    {
    index_columns=substr($0,index($0,"=")+1);
    indexes0=substr(index_columns,1,index(index_columns,"0,")-3);
    flag=1;
    }
    else
    {
    index_columns1=substr($0,index($0,"=")+1);
    indexes1=substr(index_columns1,1,index(index_columns1,"0,")-3);
    print index_name"|"indexes0 indexes1;
    flag=0;
    }
   }

  }' < tempfile | sed "s/\"//g" |while read record
  do
  index_name=`echo $record|cut -d"|" -f1`
  colnums=`echo $record|cut -d"|" -f2`
  print_stmt=`echo Index Name: $index_name   Indexed Column#: $colnums`
  log_statement $print_stmt
  done

}

print_temp()
{
 SESSION_ID=$1
 DICTTAB=$2
 DATABASE_NAME=$3
 print_stmt=`echo "Session ID: $SESSION_ID"`
 log_statement $print_stmt
 print_stmt=`echo "-----------------------"`
 log_statement $print_stmt
 log_statement
  set +x
  onstat -g dmp $DICTTAB "ddtab_t,LL(ddt_next)"|$GREP -e "fn_owner" -e "fn_name" -e "partnum" -e "realnrows" -e "realnpused" -e "ddt_cols" -e "ddt_index"|$AWK '{print $NF;}'|sed "s/\"//g"> tmp_tabinfo
  onstat -g dmp $DICTTAB "ddtab_t,LL(ddt_next)"|$GREP -e "partnum" -e "ddt_frags"|$AWK '{print $NF;}'> tmp_partnum

  >stage_partnum
  num=1
  for name in `cat tmp_partnum`
  do
   val=`echo "$num%2"|bc`
   if [ $val -eq 0 ];then
     echo "$value$name" >> stage_partnum
     value=
   else
     value=`echo "$value$name"`
     value=`echo "$value."`
   fi
   num=`expr $num + 1`
  done
  mv stage_partnum tmp_partnum

  >tabinfo
  num=1
  for name in `cat tmp_tabinfo`
  do
  val=`echo "$num%7"|bc`
  name=`strip_address $name`
  if [ $val -eq 0 ];then
     echo "$value$name" >> tabinfo
     value=
  else
     value=`echo "$value$name"`
     value=`echo "$value."`
  fi
  num=`expr $num + 1`
  done

  >tmp_rows
  for record in `cat tmp_partnum`
  do
  partn=`echo $record|cut -d"." -f1`
  fraglist=`echo $record|cut -d"." -f2`
  fraglist=`strip_address $fraglist`

  if [ "$partn" != "0" ];then
    nrows=`oncheck -pt $partn|awk '/Number of rows/ {print $NF;}'`
    npused=`oncheck -pt $partn|awk '/Number of pages used/ {print $NF;}'`
    output_str=`echo $nrows.$npused`
  else
    output_str=`process_fragments $fraglist`
  fi
  set +x

  echo $output_str >> tmp_rows
  done

  ctr=1
  >stage_tabinfo
  for rec in `cat tabinfo`
  do
  field1=`echo $rec|cut -d"." -f1`
  field2=`echo $rec|cut -d"." -f2`
  field3=`echo $rec|cut -d"." -f3`
  field6=`echo $rec|cut -d"." -f6`
  field7=`echo $rec|cut -d"." -f7`

rows=`ex +$ctr tmp_rows <<EOF | tail -1
p
q!
EOF`
  field4=`echo $rows|cut -d"." -f1`
  field5=`echo $rows|cut -d"." -f2`

  output_str=`echo $field1.$field2.$field3.$field4.$field5.$field6.$field7`
  echo $output_str >> stage_tabinfo
  ctr=`expr $ctr + 1`
  done
  mv stage_tabinfo tabinfo
  cat tabinfo | $AWK -F"." '{if(substr($NF,1,3) == "0x0") print $1"."$2"."$3"."$4"."$5"."$6".0x0"; else print $0;}' > now;mv now tabinfo

  if [ $BRIEF -eq 1 ];then
    ctr=1
    for record in `cat tabinfo`
     do
      tabname=`echo $record|cut -d"." -f1,2`
      nrows=`echo $record|cut -d"." -f4`
      print_stmt=`echo "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@"`
      log_statement $print_stmt
      print_stmt=`echo "Temp Table: $tabname    Number of Rows: $nrows"`
      log_statement $print_stmt
      print_stmt=`echo "Database: $DATABASE_NAME"`
      log_statement $print_stmt
      ## Create a dbspace list
      process_dbspace $ctr
      print_stmt=`echo "DBSpace Information:`
      log_statement $print_stmt
      if [ "x$LOGFILE" != "x" ];then
        cat tmp_dbspace >> $LOGFILE
	cat tmp_dbspace
      else
	cat tmp_dbspace
      fi
      print_stmt=`echo "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@"`
      log_statement $print_stmt
      log_statement
      ctr=`expr $ctr + 1`
     done
  fi # end of BRIEF output

  if [ $BRIEF -ne 1 ];then
    ctr=1
    for record in `cat tabinfo`
    do
      tabname=`echo $record|cut -d"." -f1,2`
      partnum=`echo $record|cut -d"." -f3`
      nrows=`echo $record|cut -d"." -f4`
      npused=`echo $record|cut -d"." -f5`
      col_t=`echo $record|cut -d"." -f6`
      index_t=`echo $record|cut -d"." -f7`

      print_stmt=`echo "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@"`
      log_statement $print_stmt
      print_stmt=`echo "Temp Table: $tabname, Number of Rows:$nrows, Number of Pages Used: $npused"`
      log_statement $print_stmt
      print_stmt=`echo "Database: $DATABASE_NAME"`
      log_statement $print_stmt
      log_statement
      print_stmt=`echo "DBSpace Information:"`
      log_statement $print_stmt
      process_dbspace $ctr
      if [ "x$LOGFILE" != "x" ];then
        cat tmp_dbspace >> $LOGFILE
	cat tmp_dbspace
      else
	cat tmp_dbspace
      fi
      print_stmt=`echo "@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@"`
      log_statement $print_stmt
      log_statement
      print_stmt=`echo "Column Information"`
      log_statement $print_stmt
      print_stmt=`echo "------------------"`
      log_statement $print_stmt
      print_column_info $col_t
      log_statement
      if [ $index_t != "0x0" ];then
	print_stmt=`echo "Index Information"`
	log_statement $print_stmt
	print_stmt=`echo "-----------------"`
	print_index_info $index_t
	log_statement 
      fi
      print_stmt=`echo "####################################################"`
      log_statement $print_stmt
      ctr=`expr $ctr + 1`
    done
  fi
  set +x
}

## Function to strip the extra 0x in addresses for Linux platforms
strip_address(){
 address=$1
 if [ "$osname" = "Linux" ];then
    addr=`echo $address|cut -c1-2`
    if [ "$addr" = "0x" ];then
       address=`echo $address|cut -c3-`
    fi
 fi
 echo $address
}

set -A coltype
coltype[0]="Char       "
coltype[1]="SmallInt   "
coltype[2]="Integer    "
coltype[3]="Float      "
coltype[4]="Smallfloat "
coltype[5]="Decimal    "
coltype[6]="Serial     "
coltype[7]="Date       "
coltype[8]="Money      "
coltype[9]="Null       "
coltype[10]="Datetime  "
coltype[11]="Byte      "
coltype[12]="Text      "
coltype[13]="Varchar   "
coltype[14]="Interval  "
coltype[15]="Nchar     "
coltype[16]="NVchar    "
coltype[17]="Int8      "
coltype[18]="Serial8   "
coltype[19]="Set       "
coltype[20]="Multiset  "
coltype[21]="List      "
coltype[22]="Row       "
coltype[23]="Collection"
coltype[24]="Rowref    "
coltype[40]="UDTVar    "
coltype[41]="UDTFixed  "
coltype[42]="Refser8   "
coltype[43]="Lvarchar  "

### The main program starts here ####
###
###
########################################

set -- `getopt bdf: $*`

if [ $? -ne 0 ];then
   echo "Usage: `basename $0` -[bd] [-f filename]"
   echo "	 -b[rief]    -- To print brief description of Temp Tables"
   echo "        -d[etail]   -- To print detail description of Temp Tables"
   echo "        -f filename -- To log output to a file [default=screen]"   
   exit 1
fi

if [ $# -eq 1 ];then
   echo "Usage: `basename $0` -[bd] [-f filename]"
   echo "        -b[rief]    -- To print brief description of Temp Tables"
   echo "        -d[etail]   -- To print detail description of Temp Tables"
   echo "        -f filename -- To log output to a file [default=screen]"   
   exit 1
fi

for i in $*
do
  case $i in
   -b|-d) FLAG=$1
	  shift;;
    -f) LOGFILE=$2
	shift 2;;
    --) shift
	break;;
   esac
done

if [ "x$FLAG" != "x-b" -a "x$FLAG" != "x-d" ];then
   echo "Usage: `basename $0`  -[bd] [-f filename]"
   echo "        -b[rief]    -- To print brief description of Temp Tables"
   echo "        -d[etail]   -- To print detail description of Temp Tables"
   echo "        -f filename -- To log output to a file [default=screen]"   
   exit 1
fi

if [ $FLAG = "-b" ];then
   BRIEF=1
else
   BRIEF=0
fi
online=`onstat -|$GREP "Up"|wc -l`
if [ $online -ne 1 ];then
  echo "Engine is not up ... please run this after restarting the engine"
  exit 2
fi

print_flag=0
onstat -u|$GREP -v "[B|D|F|M]"|$GREP "P"|$AWK '{print $1"|"$3}'|while read rec
do
rstcb_t=`echo $rec|cut -d"|" -f1`
session_id=`echo $rec|cut -d"|" -f2`
scb_address=`onstat -g dmp 0x$rstcb_t rstcb_t|$GREP scb|awk '{print $NF;}'`
scb_address=`strip_address $scb_address`
sqscb_address=`onstat -g dmp $scb_address scb_t|$GREP sqscb|head -1|awk '{print $NF;}'`
sqscb_address=`strip_address $sqscb_address`
if [ "$sqscb_address" = "(nil)" ];then
   continue;
fi
cut_address=`echo $sqscb_address|cut -c1-3`
if [ $cut_address = "0x0" ];then
  continue;
fi
dicttab=`onstat -g dmp $sqscb_address sqscb_t|$GREP dicttab|awk '{print $NF;}'`
dicttab=`strip_address $dicttab`

if [ "$dicttab" = "(nil)" ];then
   continue;
fi
cut_address=`echo $dicttab|cut -c1-3`
if [ $cut_address = "0x0" ];then
   continue;
fi
## Get Database Information
database_name=`onstat -g dmp  $sqscb_address sqscb_t |grep databasename|awk '{if(length($4) > 2) print $4;}'|sed "s/\"//g"`

## Print Temp Table information for Session
print_temp $session_id $dicttab $database_name
print_flag=1
print_stmt="~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
log_statement $print_stmt
rm -f tmp_rows tabinfo tmp_partnum tmp_fragments tmp_dbspace
done
