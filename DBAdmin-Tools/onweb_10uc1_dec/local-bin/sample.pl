#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;

use lib "../bin";
use Cmd;
use UI;
use Page;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# This page isn't internationalized, because we don't expect
# on-site customizations to be internationalized, and
# this page should be as much like the "real thing" as
# possible

# "Sample" is the title of the page;
# "custom.pl" is used here as key to indicate
# which menu item to highlight--you probably
# shouldn't change this

&print_normal_start("Sample", "custom.pl");

# This is a simple section, referencing
# an environment variable and an ONWeb
# package global (from Cmd):

print &start_section("Simple Section"),
    &field_row("INFORMIXSERVER", $ENV{'INFORMIXSERVER'}, 
	       "Mode", $Mode),
    &end_section;

# This section runs onstat -u and does some output
# parsing. The output appears in a list with two 
# columns

print &start_section('List Section'),
    &start_list('Sessid' => 'LEFT',
		'User'   => 'LEFT');

# Run onstat -u and skip first 5 lines
my $onstat = &onstat('-u', 5);

# Read each remaining line 
my $line   = '';
while ($line = <$onstat>) {

    # Skip over the last summary line from onstat
    next if $line =~ /active,/;
    
    # Split into columns along whitespace
    my ($addr, $flags, $sessid, $user, $tty, 
	$wait, $tout, $locks, $nreads, $nwrites) = 
	    split(' ', $line);
    
    # Put into the list
    print &list_row(td($sessid),
		    td($user));
}

print &end_list('No items from onstat'),
    &end_section;

# This section runs an onstat command and
# just passes it to show_output (which makes
# its own section

$onstat = &onstat('-g sch', 3);

&show_output('onstat -g sch',
	     $onstat,
	     'onweb: no output');

# NO_MAGIC = No refresh button and no coserver switcher
&print_normal_end($Page::NO_MAGIC);

