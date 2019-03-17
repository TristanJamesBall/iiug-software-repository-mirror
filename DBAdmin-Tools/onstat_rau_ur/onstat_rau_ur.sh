#!/bin/sh
# 7/27/2000
# The following script will show you the UR (read-ahead utilization
# ratio) and the BR (bufwaits ratio).  Art Kagel gets all the credit
# for the formulas - I just got sick of using my calculator.
# This works with both my 7.31.UC2 and 9.20.UC1 engines,  and will
# probably work with any 7.x or 9.x engine.
# It can be easily extended to chew on whatever onstat output.

# Allen W. Jantzen, Database Administrator
# Ned Davis Research
# allenj@ndr.com

$INFORMIXDIR/bin/onstat -p | awk '
/[a-zA-Z]/ {
         for(i=1; i<=NF; i++){
            name[i] = $i;
         }
      }
/[0-9]/ {
         for(i=1; i<=NF; i++){
            content[name[i]] = $i;
         }
      }
END {
      ixdaRA = content["ixda-RA"];
      idxRA = content["idx-RA"];
      daRA = content["da-RA"];
      RApgsused = content["RA-pgsused"];
      print "Read Utilization (UR): ", (RApgsused / (ixdaRA + idxRA + daRA)) * 100, "%";

      bufwaits = content["bufwaits"];
      bufwrits = content["bufwrits"];
      pagreads = content["pagreads"];
      print "Bufwaits Ratio (BR): ", ((bufwaits/(pagreads + bufwrits)) * 100), "%";
      print "The UR should ideally be very near 100%.  The higher the better." ;
      print "The BR should be below 7%.  The lower the better." ;
}'
