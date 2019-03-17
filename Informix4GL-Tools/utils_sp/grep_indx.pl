#! /usr/local/bin/perl
# 
# grep_indx.pl
#
# Greps out the CREATE [UNIQUE] INDEX statements from the dbschema output
# file. Ordinary grep does not take care of multi-line CREATE [UNIQUE]
# INDEX statements. Creates 2 output files one with all the CREATE [UNIQUE]
# INDEX statements and the other with DROP INDEX statements for all the 
# indexes in the dbschema output file.
#
# Author: Sujit Pal                     Date: 01/12/97
#
if ($#ARGV < 0)
{
   die "Usage: grep_indx dbschema_file_name\n";
}
open(SQLIN, $ARGV[0]) || die "Cant open dbschema output file $ARGV[0]\n";
open(SQLINDX, ">$ARGV[0]_indx.sql") || die "Can't open $ARGV[0]_indx.sql\n";
open(SQLDROP, ">$ARGV[0]_drop.sql") || die "Can't open $ARGV[0]_drop.sql\n";

while(<SQLIN>) 
{
   if (/\s*create.*index.*/)        #  index statment
   {
      $line = "";
      while (! /;$/)         # read multiple idx stmt
      {
         chop;
         $line = "$line $_";
         $_ = <SQLIN>;
      }
      $line = "$line $_";
      $line =~ s/^ //;         # substitute the leading space
      $_ = $line;         # the make the split command easier
      print (SQLINDX "$_");
      if (/\s*create unique index.*/)    #  unique index statment
      {
         $_ =~ s/unique //;
      }
      ($c,$i,$name,$rest) = split;
      print SQLDROP "drop index $name;\n";
      next;
   }
}
