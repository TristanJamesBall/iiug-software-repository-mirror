#! /usr/bin/ksh
#
# Author: Art S. Kagel
# Copyright: 2009-2010 by Art S. Kagel.
#           Permission for all reasonable use is granted without restriction.
#
# A new implementation for IDS 10.00 and later.
#

tempfile=/tmp/ratios.$$.tmp

dbaccess sysmaster - <<EOF 2>/dev/null >$tempfile
execute procedure ratios();
EOF

awk '
BEGIN{
   last = "      ";
   printf "\n";
}
$1 == "which" {
   whichbuf = $2;
   next;
}
$1 == "br" {
   br = $2
   next;
}
$1 == "rau" {
   rau = $2;
   next;
}
$1 == "btr" {
   btr = $2;
   next;
}
$1 == "btr2" {
   btr2 = $2;
}
$1 == "btr3" {
   btr3 = $2;
}
$1 == "ubtr" {
   ubtr = $2;
   next;
}
$1 == "lwr" {
   lwr = $2;
   next;
}
$1 == "ssr" {
   ssr = $2;
   next;
}
$1 == "since_reset" {
   zelapse = $2;
   next;
}
$1 == "reset_time" {
   ztime = $2 " " $3;

   split( zelapse, units, ":" );
   hrs=units[1];
   mins=units[2];
   secs=units[3];

   if (whichbuf == "Total") {
       printf "\n\nMetric Ratio Report Summary For All Caches\n\n";
       printf "\tReadAhead Utilization:      %f%%\n", rau;
   } else {
       printf "\n\nMetric Ratio Report For %s Cache\n\n", whichbuf;
   }
   printf "\tBufwaits Ratio:             %f%%\n", br;
   printf "\tBuffer Turnover Rate:       %6.2f/hr\n", btr;
   printf "\tUsed Buffer Turnover Rate:  %6.2f/hr\n", ubtr;

   printf "\tExperimental BTR #2:        %6.2f/hr\n", btr2;
   printf "\tExperimental BTR #3:        %6.2f/hr\n", btr3;

   last = whichbuf;
   if (whichbuf == "Total") {
       printf "\tLock Wait Ratio:          %9.5f%%\n", lwr;
       printf "\tSequential Scan Ratio:    %9.5f%%\n", ssr;
   }

}
END {
   printf "\n";
   printf "Statistics reset at: %s\n", ztime;
   printf "Elapsed time since reset:       %8s\n", zelapse;
   printf "\n";
   print "----------------------------------------------------------\n";
   print "The RAU should ideally be VERY near 100% - the higher the better.";
   print "The BR should be below 7% - the lower the better.";
   print "The BTR and UBTR should ideally be less than 10.  UBTR is the same";
   print "calculation as BTR but removes any unused buffers from the calculation";
   print "If BTR and UBTR differ, your buffer cache may be too large.  UBTR was";
   print "a unsuccessful attempt a more accurate picture the nature of the ";
   print "cache churning which the BTR reports.\n";
   print "Check CDI archives or the Informix FAQ for more info.\n";
   print "\nBaseline values for Experimental BTR metrics #2 & #3 have not yet ";
   print "been determined.  Any data you can provide back to me that will help";
   print "to determine the acceptable and troublesome value ranges will be greatly";
   print "appreciated.  Please send data to: art.kagel@gmail.com.";
}
' $tempfile
rm $tempfile
