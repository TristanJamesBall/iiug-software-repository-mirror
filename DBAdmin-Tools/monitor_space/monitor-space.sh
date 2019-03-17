#!/usr/bin/ksh
# monitor-space.sh - Guard for dbspace getting too full.
# This script runs the script "dbspace-pagtes.sh" and filters for the
# dbspace names and percentage of used pages.  If any dbspace is full by
# more than a certain (admittedly arbitrary) percentage, it generates a
# mail to the dba group.
#
# Author:       Jacob Salomon
#               JakeSalomon@netscape.net
# Release 1.0:  September 10, 1999
# Release 1.1:  December   7, 1999
# Release 1.2:  December  23, 1999
#
# Of course, some dbspaces are expected to be nearly full - like those
# containing the physical and logical logs. Those need to be ignored.
#
# Release 1.1:
#   Rather than require ignored dbspaces to be hard-coded, use para-
#   meters.  Also, start logic to parametetrize spaces to monitor
#   (rather than ignore) dbspaces.
#
# Release 1.2:
#   Parametrize the percent-full cutoff, rather than hard-coding it.
# --------------------------------------------------------------------

# Usage help:
#
proc_name=$0
usage()
{
cat <<%%
Usage: $proc_name [-h] [-c integer] [-i dbspace [dbspace...]]
A space between an option and its parameter is mandatory
  -----            ------                      ---------
-h : Print this help text and exit. (Ignores all other parameters)
-c : Cutoff point for percent full: Generate a warning if
     dbspaces are more than <integer>% full
-i : List of dbspaces to ignore. eg: Name of dbspace dedicated
     to logical logs, which is usually nearly full but will not
     fill further.
%%
}
# Arbitrarily, I am setting 98% as the default cutoff point to generate
# a warning of dbspace too full.  Change this by using the -c option.
#
PCT_CUTOFF=98
# --------------------------------------------------------------------
#
# Define function to handle command-line parameters
#
parse_params()  # 1-use function to parse the parameters, if any.
{
  # Set up list of dbspaces to ignore based on the parameters following
  # the -i option.
  #
  full_cutoff=$PCT_CUTOFF   # Set with default value
  ign_count=0           # Initial counter for non-counted dbspaces
  ign_list=""           # Ignore list starts empty
  mon_list=""           # Monitor list starts empty
  cur_list=""           # Not in any particular list now
  while [ $# -gt 0 ]
  do
    case $1 in
    -h)             # Asking for help
        usage
        exit 0
    ;;
    -i)             # Begin an ignore list
       cur_list=ign_space
    ;;
    -m)             # Begin a monitor list
       cur_list=mon_space
       echo The -m option is not yet implemented
       exit 3
    ;;
    -c)             # Preface to a cutoff value
       cur_list=cutoff_value
    ;;
    *)
       cur_param=$1 # Current dbspace in list - On what list does it go?
       case $cur_list in
       ign_space)
         ign_count=$((ign_count+1))         # Tally up array counter
         ign_space[$ign_count]=$cur_param   # Save dbspace in array
       ;;
       mon_space)
         mon_count=$((mon_count+1))         # Tally up array counter
         mon_space[$mon_count]=$dsp         # Save dbspace in array
       ;;
       cutoff_value)
         full_cutoff=$cur_param             # Reset cutoff factor
       ;;
       esac
    ;;
    esac
    shift
  done
  
  # Now piece together the grep command to ignore some lines
  # Note that the dbspace-pages.sh command also produces a header line;
  # might as well filter this out as well.
  #
  grep_cmd="grep -v -e DB-Space"
  lc=1                            # Prep a loop counter/array index
  while [ $lc -le $ign_count ]
  do                              # Append another ingorable to command
    grep_cmd=${grep_cmd}" -e ${ign_space[$lc]}"
    lc=$((lc + 1))                # Set for next round
  done
  #echo $grep_cmd
}
# --------------------------------------------------------------------
#
# Set up the grep command to filter out the dbspaces to be ignored
#
parse_params $*

TFILE=/tmp/dbspace-warnings.$$

#
# We are now ready to execute a command to display dbspace information
# and filter it through the ignore-list
#
dbspace-pages.sh | $grep_cmd |
awk -v cutoff=$full_cutoff -F'|' '
$6 >= cutoff {
  warn_count += 1               # Count up warnings; array index
  warning[warn_count] = sprintf("Warning: DBSpace %s is %6.2f%% full\n",
                                $1, $6)
}
END {
  if (warn_count > 0)           # If I generated any warnings
  {
    for (lc = 1; lc <= warn_count; lc++)
      print warning[lc]
  }
}
' >$TFILE                       # Get the warnings into the file
#
# Now, was there any warning generated?
# If file size is 0, it's a sure bet the above generated no warning.
#
if [ -s $TFILE ]
then                            # The file has substance
  cat $TFILE
#else
fi

rm $TFILE                       # Get rid of the temp file clutter
#----
