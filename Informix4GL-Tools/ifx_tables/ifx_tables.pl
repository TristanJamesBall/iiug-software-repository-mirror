#!/usr/bin/perl -w
# Copyright (C) 1992-2001 Sanderson Australia Pty. Limited
# Author: Andrew Hamm
# Sccsid: @(#) .../bin/ifx.tables 1.7 2001/04/24
$0 =~ s:.*/::;          # tidy up the program name

use strict;

use constant SELECT => 1 << 0;
use constant INSERT => 1 << 1;
use constant DELETE => 1 << 2;
use constant UPDATE => 1 << 3;

# printing codes
# keep them ordered inline with above
my @CODES = ("S", "I", "D", "U");


sub usage {
    die <<USAGE;
usage: $0 [-fls] [-F] fname.4gi ...
where   -f  list individual 4gl files
	-l  list by locale - ie library, local
	-s  summary by table
	-F  no warning about missing filelist.RDS

default is -f
USAGE
}   # usage


my ($Fflag, $fflag, $lflag, $sflag);
while(defined $ARGV[0] and $ARGV[0] =~ /^[-+].*/)    # -Ffls
{
    $_ = shift;
    last if $_ eq "--";

    my $op = substr $_, 0, 1;
    my $val = $op eq "-" ? 1 : 0;

    for my $i (1 .. length($_) - 1)
    {
	my $ch = substr $_, $i, 1;

	usage if $ch eq "?";

	$fflag = $val, next if $ch eq "f";   # list .4gl files
	$lflag = $val, next if $ch eq "l";   # list locales - ie libs
	$sflag = $val, next if $ch eq "s";   # summary by table

	# no warn missing filelist.RDS
	$Fflag = $val, next if $ch eq "F";

	die "$0: unknown flag: $op$ch\n";
    }
}

# default flags is all by-file listing
$fflag = 1 unless $fflag || $lflag || $sflag;
## die "usage: $0 [-fls] fname.4gi ...\n" unless @ARGV;


my %filelist;
# filelist.RDS is a linker file which comes out of a FourGen based
# case tool. If you don't use FourGen, comment this out or always
# use the -F flag.
# If you have a different linker file, write your own code to cut
# it up. What we are looking for is lines that contain:
#       LIBRARYPATH file.4go
# If you can extract that from somewhere, you are on the way.
#
unless(open FFD, "filelist.RDS")
    { $Fflag or warn "Cannot open filelist.RDS for reading: $!\n" }
else
{
    # The .4gi file only contains the short name of the member object
    # files we are attempting here to convert them back to an actual
    # library member by mapping the short name to its full name via
    # the filelist.RDS
    # If you have two objects of the same name from different
    # libraries, you will never quite know which one it is.
    #
    while(<FFD>)
    {
	chomp;

	# our filelist.RDS is slightly different from original FourGen
	# but I think (from memory) this should still work for FourGen
	#
	s:\)$::;        # kicks in for Sanderson file format only
	s:\(:/:;        # kicks in for Sanderson file format only

	next unless m!(.*)/([^/]*)\.(4go)$!;
	$filelist{$2} = "$1/$2.4gl";
    }
    close FFD;
}


######################################################################
sub process ($*) {
######################################################################
#
    my ($iname, $INPUT) = @_;
    my (%file, %location, %summary);
    my ($file, $location, $action, $table);
    my $state = 0;

    $iname .= ": " if $iname;

    STRING: while(<$INPUT>)
    {
	chomp;
	next STRING if /@\(#\)/;        # reject SCCS strings

	if(/(.*)\.4gl$/)        # detect a member .4gl file
	{
	    # attempt to convert file name to actual location
	    $file = $filelist{$1} || $_;

	    # get separate components of filename
	    ($location = $file) =~ s:[^/]*$::;

	    # trim trailing slash
	    $location =~ s:/$::;

	    # must be local if not in a lib... (duh!)
	    $location = "LOCAL" unless $location;

	    next STRING;
	}

	$action = 0;
	if(/\binsert\s+into\s+(\w+)/i)  # detect insert statement
	{
	    $action = INSERT;
	    $table = $1;
	}

	if(/\bupdate\s+(\w+)\s+set\b/i) # detect update statement
	{
	    $action = UPDATE;
	    $table = $1;
	}

	if(/\bdelete\s+from\s+(\w+)/i)  # detect delete statement
	{
	    $action = DELETE;
	    $table = $1;
	}

	if($action)
	{
	    # clear "select" state if found other statement
	    # occasionally this means we may miss the odd select
	    # statement. Perhaps that is being too conservative?
	    $state = 0;
	}
	else
	{
	    # bit of hard work detecting select statements, because
	    # they may be broken up. This can be due to programmers
	    # building strings over several expressions, so the
	    # results of this detection will never be perfect, but
	    # this is not a bad effort...
	    #
	    my $worked = 0;     # in the beginning

	    # detect (and remove) the select keyword
	    $worked = $state = 1
		if s:.*\bselect\b::i;

	    # detect (and remove) FROM TABLE iff just seen a SELECT
	    # keyword
	    $worked = $state = 2
		if $state == 1 && s:.*\bfrom\s+(\w+).*::i;

	    # bail out if nothing interesting found
	    # NOTE: the $state is NOT reset, because there may be
	    # interceding strings between the SELECT and the FROM.
	    next STRING
		if ! $worked;

	    if($state == 2)
	    {
		$action = SELECT;
		$table = $1;
		$state = 0;
	    }
	}

	if(defined $table)
	{
	    # map table name 'cos it is case insensitive, but
	    # programmers aren't
	    $table =~ tr/A-Z/a-z/;

	    $file{"$file $table"}         |= $action if $action;
	    $location{"$location $table"} |= $action if $action;
	    $summary{"$table"}            |= $action if $action;
	}
    }
    # end of input loop

    if($fflag)  # print file-level details?
    {
	foreach my $i (sort keys %file)
	{
	    my $buf = "";
	    $action = $file{$i};

	    foreach my $j (0, 1, 2, 3)
		{ $buf .= $CODES[$j] if $action & (1 << $j) }

	    my ($f, $t) = ($i =~ m/(.*) (.*)/);
	    print $iname, $f, " " x (35 - length $f),
		     " ", $t, " " x (19 - length $t),
		  $buf, "\n";
	}
    }

    if($lflag)  # print locale-level details?
    {
	foreach my $i (sort keys %location)
	{
	    my $buf = "";
	    $action = $location{$i};

	    foreach my $j (0, 1, 2, 3)
		{ $buf .= $CODES[$j] if $action & (1 << $j) }

	    my ($f, $t) = ($i =~ m/(.*) (.*)/);
	    print $iname, $f, " " x (23 - length $f),
		     " ", $t, " " x (19 - length $t),
		  $buf, "\n";
	}
    }

    if($sflag)  # print summary info only?
    {
	foreach my $i (sort keys %summary)
	{
	    my $buf = "";
	    $action = $summary{$i};

	    foreach my $j (0, 1, 2, 3)
		{ $buf .= $CODES[$j] if $action & (1 << $j) }

	    print $iname, $i, " " x (19 - length $i), $buf, "\n";
	}
    }
}   # process


# Sanderson has a multi-pcode environment - see below
my $PCODE = $ENV{"PCODE"};
use vars qw(*STDIN *INPUT);

# NOTE: you must pipe from strings if you want to filter!
process "", \*STDIN unless @ARGV;

foreach my $iname (@ARGV)       # spin over all named executables
{
    # Sanderson special treatment: we have a multi-version PCODE
    # environment, which relies on scripts and special cheats
    #
    $iname = "$iname/$PCODE.4gi"
	if defined $PCODE && -d $iname;

    if(open INPUT, "strings $iname |")
    {
	process $iname, \*INPUT;
	close INPUT;
    }
    else
	{ warn "cannot execute strings $iname: $!\n" }
}
