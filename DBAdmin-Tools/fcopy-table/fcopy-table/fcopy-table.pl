#!/usr/bin/perl -w
#+---------------------------------------------------------------------------+
#| Copyright (C) Jacob Salomon - All Rights Reserved                         |
#| Unauthorized use of this file is strictly prohibited                      |
#| Unauthorized copying of this file, via any medium, is strictly prohibited |
#| Proprietary and confidential                                              |
#| Written by Jacob Salomon <jakesalomon@yahoo.com>                          |
#+---------------------------------------------------------------------------+
# fcopy-table.pl - Copy rows from one table to another, provided that other
#                  is identical to the source table.
# This is functionally identical to copy-table.pl except that the copy is
# done using unload and dbload commands and transfers the data via a FIFO.
#
# Author:   Jacob Salomon
#           Axiom Technology Group
# Date:     2016-10-31
#
# Release History:
# 2019-05-11    1.03    - Minor addition to the help text
# 2019-07-04    1.02:   - Clean up and clarify some comments and help text
#                       - Copied function ifmx_data_source from another home-
#                         grown project so that this utility can stand on its
#                         own.
# 2016-10-20    1.01:   Added --lock option to lock the source file for the
#                       duration of the copy job.  See help text for advice
# 2016-09-16    1.00:   Initial release.
#
# To do:
#   - Convert the help text to a decent POD.
#
# Preconditions:
# - The target table MUST exist already
# - The target table must have the identical (or at least compatible) column
#   layout as the source table.
#
# Command line parameters:
# --from   database@server:[owner.]table    (Required)
# --lock   Lock the source table for the duration (shared mode)
# --into   database@server:[owner.]table    (Required)
# --commit How often to commit - how many rows per transaction
# --skip   Number of [from] rows to skip before starting to insert into the
#          target table
# --count  Number of rows to copy, once the specified rows have been skipped
# --where  An optional WHERER clause, to filter the rows to copy to the
#          target table
# --help   DIsplay help text, quite similar to this heading
#
use strict;
use Carp;
use Pod::Usage;
use Getopt::Long;
use Scalar::Util qw(looks_like_number); # Validate --skip and --count options
use File::Basename;
use DBI;
use DBD::Informix;
use Data::Dumper;
use Time::HiRes;
#use FragmentList qw(ifmx_data_source);
#
# Main function
#
$| = 1;                         # Enable immediate flush of stdio
my $me = basename($0);          # Name of running script w/o directory stuff

my ($skip_count, $insert_count) = (0, 0);   # Though 0's will have different
                                            # meanings for each variable
my ($from_tab, $into_tab);      # Fully qualified names of source & target table
my ($from_db,  $into_db);       # Source & target databases
my ($def_commit_count, $commit_count) = (100000, undef);
my $lock_source;                # Flag to lock the source table shared
my $want_help;
my $where_clause;
my @table_columns = ();         # Array to receive values from the SELECT
#
GetOptions('help'     => \$want_help,
           'from=s'   => \$from_tab,
           'lock'     => \$lock_source,
           'into=s'   => \$into_tab,
           'commit=i' => \$commit_count,
           'skip=i'   => \$skip_count,
           'where=s'  => \$where_clause,
           'count=i'  => \$insert_count)
  or die "Syntax error in command line options";
if ($want_help)                 # Just wants the quick "how-to"
{
  usage();
  exit(0);
}

# Parse & process parameters
#
die "The from-table and into-table options are required"
  unless ($from_tab && $into_tab);

# FROM table must be fully qualified with database and server; owner is
# optional.  But I need to account for both with & without owner name
#
my $db_pat     = qr([a-z][a-z0-9_]*);   # Database name permitted characters
my $server_pat = $db_pat;               # Same for syntax of a server name
my $owner_pat  = $db_pat;               # Same for name of table owner
my $table_pat  = $db_pat;               # and let's not forget table name

# So the source table specification must match one of these patterns:
# - database@server:owner.table
# - database@server:table
# - database:owner.table    These are similar to the above but without
# - database:table          the @server qualification
# Table alone is not acceptable for the source; we MUST have at least a
# database.
#
my $qual_tab_pat       = qr/^$db_pat\@$server_pat:$table_pat$/;
my $qual_owner_tab_pat = qr/^$db_pat\@$server_pat:$owner_pat\.$table_pat$/;
my $db_owner_tab_pat   = qr/^$db_pat:$owner_pat\.$table_pat$/;
my $db_tab_pat         = qr/^$db_pat:$table_pat$/;
my $owner_tab_pat      = qr/^$owner_pat\.$table_pat$/;
my $tab_pat            = qr/^$table_pat$/;
my $no_quals_pat       = qr/$tab_pat|$owner_tab_pat/;

my $qual_choice_pat = qr/$qual_tab_pat|$qual_owner_tab_pat/;
my $db_choice_pat   = qr/$db_owner_tab_pat|$db_tab_pat/;
my $all_from_patterns = qr/$qual_choice_pat|$db_choice_pat/;

die "FROM table name must be qualified ae database\@server:[owner.].table"
  unless ($from_tab =~ $qual_choice_pat);
my $source_tab;             # Table name sans the database@server
($from_db, $source_tab) = split(":", $from_tab); # Separate database@server part
my ($db, $server) = split("@", $from_db);       # Separate db name from server
#
# Now a similar parse of the into-table, except that a naked table is
# acceptable as a target, since we can make some assumptions based on the
# from-table specification.
#
if ($into_tab =~ $no_quals_pat) # If user specified a naked file name, we must
{                               # assume that the target database@server is the
  $into_db = $from_db;          # same as the source database@server
}
elsif ($into_tab =~ $all_from_patterns) # If user did qualify the into-table
{                                       # we need to separate the database
  ($into_db, my $owner_tab) = split(":", $into_tab);
  $into_tab = $owner_tab;       #(For easier debugging, I did not want to
                                # split from the source string to a target)
  # Note: If the database spec has a @server or not, it's perfectly OK.
  # Similarly, if the table name has the owner. or not, OK either way.
}

$ENV{PDQPRIORITY} = 25;     # Tweak: Set for light scans and maybe better
my $db_connector = ifmx_data_source($db, $server);  # Obtain connection string
my $dbh = DBI->connect($db_connector)           #(Took out {AutoCommit => 0 })
  or die "Error: <DBI::errstr> trying to connect to $db_connector";
#
# Still here? YAY! I am connected to the database.  It's worthwhile to
# parse the remaining parameters
#
$dbh->{AutoCommit} = 0;     # First disable AutoCommit so I can bunch inserts
$commit_count = $def_commit_count unless (defined($commit_count));
my $skip_clause = $skip_count > 0 ? sprintf("skip %d", $skip_count) : "";

# If user asked for only the first nnnn rows, add that into the SELECT stmt
#
my $first_clause = (defined($insert_count) && ($insert_count > 0)) 
                 ? sprintf("first %d", $insert_count)
                 : "";
my $select_sql = sprintf("select %s %s * from %s",
                         $skip_clause, $first_clause, $source_tab);

if (defined($where_clause)) # If user supplied a WHERE clause,
{                           # add that to the otherwise generic SELECT
  $where_clause = "where $where_clause";    # Make it look like a WHERE clause
  $select_sql = sprintf("%s %s", $select_sql, $where_clause);
}
else { $where_clause = ""; }    # Even an empty where-clause will have use
$select_sql =~ s/\s+/ /;    #(Reduce any multiple space to 1 space.)

# Show user the SELECT statement we are using.
#
printf ("\n%s: Select query = \n<%s>\n", micro_time(4), $select_sql);

#
# Now set up a few template "files" that comprise the components of the
# unload/dbload interplay.
# 1. The FIFO that is in the center of all this
# 2. The .sql file with the UNLOAD command
# 3. The .dbload file with the insert statement, reading lines from the FIFO
# 4. A 1-liner shell script that I can run and whose output I can capture.
# 5. The error/log file where dbload writes its stuff
#
my $fbase = sprintf("/tmp/%s-%d", $me, $$);     # Base name for all the files
                                                # I create for this exercise
my $fifo = sprintf("%s.fifo", $fbase);          # Name of the FIFO
my $sql_file = sprintf("%s.sql", $fbase);       # Name of SQL script file
my $dbload_file = sprintf("%s.dbload", $fbase); # Name dbload command file
my $shell_file  = sprintf("%s.sh", $fbase);     # Finally, the shell script file
my $error_file = sprintf("%s.error", $fbase);

# 1. Create the FIFO
#
my $mkfifo_cmd = sprintf("mkfifo %s", $fifo);   # Formulate command to create it
system($mkfifo_cmd);                            # Run that command
die "Error <$!> running command <$mkfifo_cmd>" if ($!);

# 2. Create the SQL file with the UNLOAD command.
#
open (my $sql_fd, ">", $sql_file)
  or die "Error <$!> opening file <$sql_file>";
if (defined($lock_source))
{ # Prepend a "lock table" command to the "unload"
  #
  printf $sql_fd ("begin work;\n");     # Must be in a transaction to lock table
  my $lock_cmd = sprintf("lock table %s in share mode", $source_tab);
  printf $sql_fd ("%s;\n", $lock_cmd);  # The command to lock the table
}
my $unload_cmd = sprintf("unload to %s %s", $fifo, $select_sql);    # The SQL
printf $sql_fd ("%s;\n", $unload_cmd);
printf $sql_fd ("rollback work;\n")     # I know I didn't do anything to the
    if (defined($lock_source));         # table, but just the same, rollback
close ($sql_fd);

# 3. Create the dbload directive file..  One little snag: We need to know
#    how many columns there are in the source (and presumably target) table.
#    To get that, we will open a cursor in the source table and read one
#    row so that we can count the columns.
#

my $select_p = $dbh->prepare($select_sql,
                             {"ix_CursorWithHold" => 1})
  or die "Error <$DBI::errstr> preparing query:\n<$select_sql>";
$select_p->execute();       # Open the cusor
@table_columns = $select_p->fetchrow_array();
$select_p->finish();        # Effectively close the cursor for now
$dbh->disconnect();         # and disconnect from the database entirely
my $n_columns = @table_columns; # How many columns were fetched?
if ($n_columns == 0)
{
  printf("0 rows retrieved from table %s\nExiting\n", $from_tab);
  exit(0);                  # No reason to believe it was in error
}
#
# Ah, so $n_columns has the column count.
# We are now ready to create the .dbload command file
#
open(my $dbload_fd, ">", $dbload_file)
  or die "Error <$!> opening file <$dbload_file>";

printf $dbload_fd ("file \"%s\" delimiter '|' %d;\n",
                   $fifo, $n_columns);              # First dbload directive
printf $dbload_fd ("insert into %s;\n", $into_tab);
close($dbload_fd);

# We've taken the easy way out with defaults:
# - The default delimiter '|' on the select, which propagates to the load
#   command.
# - We are copying all columns so no need for a values clause on the insert
#
# 4. The shell script to tie the above 3 files together
#
open (my $shell_fd, ">", $shell_file)
  or die "Error <$!> opening file <$shell_file>";

# We start the dbload to run in background so that we cat then start
# feeding it data from the SQL
#
printf $shell_fd ("time dbload -d %s -c %s -n %d -l %s -e 0 &\n",
                   $into_db, $dbload_file, $commit_count, $error_file);
printf $shell_fd ("dbaccess %s %s\n",
                   $from_db, $fbase);       # Without the .sql suffix
close $shell_fd;
system ("chmod +x $shell_file");            # Make the shell script runnable

# Finally, the shell command to run all of the above.  I do plan to capture
# the output.
#
my $run_fd;
open($run_fd, "$shell_file |")
  or die "Error <$!> running command <$shell_file>";

# Run the shell script and capture the output lines
#
my $running_status;             # Get the lines output by the dbload
while ($running_status = <$run_fd>)
{
  chomp($running_status);
  next unless $running_status;  # Skip empty lines
  my $out_line;                 # Line buffer to output
  my $tstamp = micro_time();    # Get the current time pretty precisely

  # If it starts with a number like: "1000 Row(s) loaded so far", or if it
  # is dbload's finale "Table ... had nnn rows loaded",  enhance the
  # message with a time stamp and a repeat of the WHERE clause.
  #
  if ( ($running_status =~ /^\d+\s/ ) || ($running_status =~ /^Table /) )
  {
    $running_status =~ s/\.$//;     # (Lose the period)

    # Prepend time stamp and append where clause to the output line
    #
    $out_line = sprintf("%s %s %s", $tstamp, $running_status, $where_clause);
  }
  else                              # A different message from dbload
  {                                 # Leave the period but do add time stamp
    $out_line = sprintf("%s %s", $tstamp, $running_status);
  }
  printf("%s\n", $out_line);
  1 == 1;                       # Stop-point for debuging
}
close($run_fd);                 #(put away my toys)
#
# And remove the files from /tmp
#
for my $fname ($fifo, $sql_file, $dbload_file, $shell_file, $error_file)
{
  unlink($fname) or carp "Error <$!> unlinking file <$fname>";
}

exit(0);
#
# micro_time(): Calculate the current data/time to a fraction of a second
# Parameters:
# - (Optional) Number of decimal places for the fraction of the second.
#   Default: 3
sub micro_time
{
  my $dec_places = (defined($_)) ? $_ : 3;  # Decimal places for fraction
  my $sec_places = $dec_places + 3;         # Total places for second
  my $sec_format = sprintf("%%0%d.%df", $sec_places, $dec_places);
                                            # Format for seconds.fraction
  my $date_format = "%4d-%02d-%02d";
  my $time_format = "%02d:%02d:$sec_format";
  my $dtime_format = "$date_format $time_format";   # Combine above 2 with space

  # Now that we're done fussing with appearances, let's do some real work:
  #
  my $ftime = Time::HiRes::time();  #(That's High Resolution time)
  my $itime = int($ftime);          # Isolate time without the microseconds
  my $mic_secs = $ftime - $itime;   # Now isolate just the microseonds

  # Get the standard local time in year-to-second structure
  #
  my ($sec,$min,$hour,$mday,$mon,$year,$wday,$yday,$isdst) = localtime($itime);
  $year += 1900;                    # Get the century right!
  $mon++;                           # Jan = 0, Dec = 11; fix this
  $sec += .0 + $mic_secs;           # Add microseconds to back to seconds
                                    # Now format time-stamp with microseconds
  my $time_stamp = sprintf($dtime_format,
                           $year, $mon, $mday, $hour, $min, $sec);
  return $time_stamp;
}
#
#======================================================================
# Utility function for database access
#======================================================================
# Function: ifmx_data_source()
#           Pieces together a data source string for an informix database
#           connection.
# Parameters:
# - Name of the database
# - Name of the server
# Returns:
# - A data source string appropriate for an Informix database, that is, in
#   the form: dbi:Informix:<database>@<server>
# (That's a lotta documentation for 1 line of code. :-)
#
sub ifmx_data_source
{
  my ($dbname, $server) = @_;   # Get my parameters
  my $ds_string = sprintf("dbi:Informix:%s@%s", $dbname, $server);
  return $ds_string;
}

#
sub usage
{
  print <<EOH

Author: Jacob Salomon
        jakesalomon\@yahoo.com

Usage:
$me --help  Prints this help message and exits
$me --from <table> --into <table> [--commit n] [--skip n] [--count n] [--lock]

Command line parameters:
--from   database\@server:[owner.]{table | view}    (Required)
         Note 1: The --from table MUST be fully qualified as shown, with
                 database, server, and the name of the table or view.
                 This is so that $me knows with which server and
                 database to connect.  (The owner name is optional, however.)
         Note 2: The --from object can be a view rather than a table.

--into   [database\@server]:[owner.]table           (Required)
         Obviously, the name of the target --into table must be specified
         as well.  However, if the target table is in a database on the
         same server, you can omit the server name.  Similarly, if the
         target table is in the same database, you can omit that as well.

         Note 1: The target table *MUST* already exist, with columns corres-
                 ponding to those in the source object and of compatible
                 types.
         Note 2: The target table must *not* be a view.  $me will not
                 check for this so if you created the  view WITH CHECK OPTION
                 you may get away with it.  But it is not recommended.

--where  Filter which rows to copy to the target table by specifying a WHERE
         clause enclosed in quotes.  Note that if you make this too complicated
         you may have to deal with the shell and escaped quotes.  So try to
         keep this reasonably simple. Example:
         --where "start_date >= '01/01/2011' and start_date <= '12/31/2011'"
         Note: There is nothing to stop you from throwing an ORDER BY clause
         into the --where parameter. This can be combined with the --skip
         option.

--commit How often to commit - how many rows per transaction.
         Default: 100,000 rows

--skip   Number of [from] rows to skip before starting to insert into the
         target table.  This is useful if a previous run had failed after
         committing a certain number of rows.
         WARNING: If you use the WHERE option in the case of continuing a
         failed copy and an index has been modified/added/dropped, the order
         of the retrieved rows might not be the same as is was in the
         previous run; it may skip rows other than those it has already
         copied. 

         Thus, the --skip option can give guaranteed results only if the data
         is being sorted with the ORDER BY.  (See notes on the --where option.)

--count  Number of rows to copy, once the specified rows have been skipped

--lock   Flag to lock the source file for the duration of the copy job.
         WARNING! Use this only for smallish copy jobs.  This is because
         the select phase must be in a transaction in order to lock the
         table.  Although $me is not modifying the table, for a very
         large copy job the transaction is still spanning log space and
         may find itself aborted in a long transaction rollback.
EOH
}
