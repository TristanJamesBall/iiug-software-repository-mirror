#!/bin/ksh
database=${2:-stores}

rm a1 a2 2>/dev/null

case $1
in

1)
   . dbpipe.sh LOAD .
   echo LOAD channel, result: $?
   . dbpipe.sh OPEN .
   echo OPEN thread, result: $?
   dbpSQL "DATABASE $database;"
   echo "dbpSQL \"DATABASE $database;\", result: $?"
   if ! dbpSQL "SELECT field FROM Non_existent;" a2; then
      echo "dbpSQL \"SELECT field FROM Non_existent;\", result: not 0"
      cat a2
      rm a2
   fi
   dbpSQL "SELECT tabname FROM Systables
      WHERE tabid=1;"
   echo "dbpSQL \"SELECT tabname FROM Systables WHERE tabid=1;\", result: $?"
   . dbpipe.sh CLOSE .
   echo CLOSE thread, result: $?
   . dbpipe.sh UNLOAD .
   echo UNLOAD channel, result: $?
   ;;
2)
   . dbpipe.sh LOAD .
   . dbpipe.sh OPEN .
   dbpSQL "DATABASE $database;"
   echo "250 selections, wait please..."
   integer i=0
   time while [ $((i+=1)) -le 250 ]; do
      dbpSQL "SELECT tabname FROM Systables WHERE tabid=1;" /dev/null a1
   done
   . dbpipe.sh CLOSE .
   . dbpipe.sh UNLOAD .
   grep -c systables a1
   echo "Look at file a1"
   ;;
3)
   . dbpipe.sh LOAD .
   . dbpipe.sh OPEN .
   dbpSQL "DATABASE $database;"
   echo "(250 selections)& (250 selections)&, wait please..."
   (  integer i=0
      time while [ $((i+=1)) -le 250 ]; do
         dbpSQL "SELECT tabname FROM Systables WHERE tabid=1;" /dev/null a1
      done
   )&
   pid1=$!
   (  . dbpipe.sh OPEN .
      integer i=0
      time while [ $((i+=1)) -le 250 ]; do
         dbpSQL "SELECT owner FROM Systables WHERE tabid=1;" /dev/null a2
      done
      . dbpipe.sh CLOSE .
   )&
   pid2=$!
   wait $pid1 $pid2
   . dbpipe.sh CLOSE .
   . dbpipe.sh UNLOAD .
   grep -c systables a1
   grep -c informix a2
   echo "Look at files a1 a2"
   ;;
*)
   echo "usage:
$0 1|2|3 [database_name]
   default database_name - stores"
   ;;
esac
