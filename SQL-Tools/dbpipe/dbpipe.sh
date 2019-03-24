#!/bin/ksh
# Channel to Informix OnLine DS through one dbaccess for use in several
# ksh scripts at the same time.
#
#  17.12.99
#  Julian Zalutsky
#  julian@cis.belpak.brest.by
#
# Loading:
#     . dbpipe.sh LOAD workdir
#        workdir  -channel work directory
#
# Open channel thread:
#     . dbpipe.sh OPEN workdir
#
# Execute SQL command:
#     dbpSQL "single_SQL_command;" [ferr [fout]]
#        ferr     -dbaccess stderr log file
#        fout     -dbaccess stdout log file
#
# Close thread:
#     . dbpipe.sh CLOSE workdir
#
# Unloading:
#     . dbpipe.sh UNLOAD workdir
#
# Exit status $?:
#  0  -OK
#  1  -runtime error or SQL error from dbpSQL()
# After dbpSQL() the SQLcmd variable contains a "single_SQL_command;", you can
#  write it to a log file.
#
# Before dbpSQL() you can set the trap_handler variable for trap you script, for
# example:
#  trap_handler="
#    trap 'was_trap=yes; exit_function' 15
#    trap 'was_trap=yes; external_statistics_function SQLcount SQLerrcount' 1"


dbin=$2/dbin.dbp
dbout=$2/dbout.dbp
dberr=$2/dberr.dbp

case $1
in

LOAD)

   rm $2/*.dbp 2>/dev/null
   if mkfifo -m 660 $dbin $dbout $dberr; then

      # awk1 +dbaccess. Execute commands from $dbin (dbpSQL), send log file
      # names to awk2 and awk3, wait of SQL exit code, send it to dbpSQL
      # Input strings:
      # UNLOAD    -exit
      # <fout> <ferr> <pipe1> <pipe2> <SQL> -switcs the awk2,3 log files to
      #        <fout>,<ferr>; send <SQL> to dbaccess;
      #        receive SQL status code from <pipe1>;
      #        send status code to dbpSQL() through <pipe2>.
      # <pipe1>   -response from awk3: switch OK
      # <N>       -response from awk3: SQL exit status 0|1
      # Note:
      # [ sorry, "while ( ! getline pline <pfile ) {}" don't work with some awk
      #   where getline() hasn't exit status code ]
      awk -v finput=$dbin -v dbout=$dbout '
         function Next_line ( pfile, close_flag ) {
            $0 = ""
            while ( $0 == "" ) { getline <pfile }
            if ( close_flag ) close( pfile )
         }
         END {
            while ( 1 ) {
               Next_line( finput, 0 )        # take next parameters
               gsub( "\r", "" )
               if ( $1 == "UNLOAD" ) break
               print "_nEw_",$1,$2,$3 >dbout # send to awk2,3: switch output
               close(dbout)
               pipe1 = $3; pipe2 = $4; SQL = ""
               if ( $NF !~ /.*;$/ ) $NF = $NF ";"
               for ( i=5; i<=NF; i++ ) { SQL = SQL $i " " }
               Next_line( pipe1, 1 )         # take response from awk3
               print SQL                     # send SQL command to dbaccess
               Next_line( pipe1, 1 )         # take SQL status code from awk3
               print $0 >pipe2               # give SQL status code to dbpSQL()
               close(pip2)
            }
         }' /dev/null | dbaccess - - >$dbout 2>$dberr&


      # awk2. dbaccess stdout logging, transfer log file name from awk1 to awk3
      # Input strings:
      # _nEw_ <fout> <ferr> <pipe>  -start log to <fout>;
      #                              resend <ferr> and <pipe> to awk3
      # other     -log it if not empty
      awk -v dberr=$dberr 'BEGIN { fout = "/dev/null" }
         $0 !~ /(^$)|(^Error in line)|(^Near character position)/ {
            if ( $1 == "_nEw_" ) {
               close (fout); fout = $2; print $1,$3,$4 >dberr; close(dberr) }
            else print >>fout
         }' $dbout&


      # awk3. dbaccess stderr logging, reply to awk1
      # Input strings:
      # _nEw_ <ferr> <pipe>   -start log to <ferr>, reply to <pipe>
      # <N>: <not ISAM> ...   -SQL error code N.
      # second_empty -SQL error code = 0
      # other        -log it if not empty
      awk 'BEGIN { ferr=pipe="/dev/null"; empty_count=0 }
         function SQLexited(code) {
            print code >>pipe; close(pipe); empty_count=0 }
         {  if ( NF > 0 ) {
               if ( $1 == "_nEw_" ) {
                  close (ferr); ferr = $2; pipe = $3
                  print SQL_id, ferr >pipe; close(pipe)
               }
               else {
                  print >ferr
                  if ( $1 ~ /[0-9]+:/ ) if ( $2 != "ISAM" ) SQLexited( 1 )
                                        else empty_count = 0
               }
            }
            else if ( ++empty_count > 1 ) SQLexited( 0 )
         }' $dberr&
      pidawk3=$!

   else
      (exit 1)
   fi;;

OPEN)
   if [ -p $dbin ]; then

      # create 2 pipes for thread
      # $Thread_start   -for awk1,3 interchange
      # $Thread_stop    -for receive of SQL exit code from awk1 by dbpSQL()
      Thread_start=$2/$RANDOM
      while [ -e $Thread_start* ]; do
         Thread_start=$2/$RANDOM
      done
      Thread_stop=${Thread_start}stop.dbp
      Thread_start=${Thread_start}start.dbp
      if ! mkfifo -m 660 $Thread_start $Thread_stop; then
         (exit 1)
      fi

      # Function. Send commands to awk1 and wait response
      # $1     -SQL command
      # [$2]   -dbaccess stderr log file
      # [$3]   -dbaccess stdout log file
      # After execution the SQLcmd variable contains a "single_SQL_command;"
      dbpSQL() {
         eval "$trap_handler"
         while ! print -- ${3:-/dev/null} ${2:-/dev/null} \
                     $Thread_start $Thread_stop $1 >$dbin; do
            echo "dbpSQL() warning: awk1 isn't ready, retrying..." >&2
            sleep 1
         done
         while ! read return_code <$Thread_stop 2>/dev/null ||
            [ -n "$was_trap" ]; do
            was_trap=      # dbaccess is not ready or trapped, repeat...
         done 2>/dev/null
         SQLcmd="$1"
         return $return_code
      }

   else
      (exit 1)
   fi;;

CLOSE)
   if rm $Thread_start $Thread_stop; then
      unset Thread_start Thread_stop
      unset -f dbpSQL
      unset dbin dbout dberr
   else
      (exit 1)
   fi;;

UNLOAD)
   echo $1 >$dbin
   kill -9 $pidawk3 2>/dev/null
   unset dbin dbout dberr pidawk3
   sleep 1        # else files $Thread* will appears
   rm $2/*.dbp
   ;;

*)
   echo "dbipie.sh: wrong parameter"
   exit 1;;

esac
