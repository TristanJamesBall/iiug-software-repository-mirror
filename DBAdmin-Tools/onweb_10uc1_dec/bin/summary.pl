#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use OSCmd;
use Cmd;
use UI;
use Page;
use msg::summary;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

# Do the summary section of the summary page
sub summary_section {

    my $onstat  = ();
    my $numsess = $UI::NBSP;
    my $cacher  = $UI::NBSP;
    my $cachew  = $UI::NBSP;
    my @ary     = ();
    my $line    = "";
    
    # Only do these things if the server is up

    
    if ($Server_Up == 1) {

	# Get number of sessions
	$numsess = &num_sessions();

	# Determine cache r & w % from onstat -p

	$onstat = &onstat("-p", 5);

	$line = <$onstat>;
	&cvt_in($line);
	@ary = split(" ", $line);  # cvt called
	&cvt_out(@ary);
	$cacher = $ary[3];
	$cachew = $ary[7];
	close $onstat;

	# Print out the summary section
	
	print &start_section($summary::SUMMARY_SECTION),
	&field_row($summary::NUMSESS_FIELD, $numsess),
	
	&field_row($summary::CACHE_R_FIELD, $cacher,
		   $summary::CACHE_W_FIELD, $cachew),
	&end_section;
    } else {
	print &start_section($summary::SUMMARY_SECTION),
	Tr(td({-colspan=>4, -bgcolor=>$DATACLR}, $summary::WRONG_MODE)), 
	&end_section;
    }
}

# Print out onstat -m. Works for 7, 8, 9. Assumes
# server is online
sub message_log_section {

    my $onstat = "";
    my $line   = "";

    print &start_continuation_section($summary::MESSAGE_LOG_SECTION);
    
    # Get entries from onstat -m
    $onstat = &onstat("-m", 5);
    
    if ($Major_Version == 8) {

	# On 8, there's a coserver column on many entries
	print &start_list($summary::COSERVER => 'LEFT',
			  $summary::TIME     => 'LEFT',
			  $summary::MESSAGE  => 'LEFT');
	
	while ($line = <$onstat>) {
	    &cvt_in($line);
	    my ($coserver, $time, $message) = 
		split(" ", $line, 3); # cvt called
	    
	    if ($line eq "\n") {
		
		# treat blank lines specially
		print &list_row(td({-colspan=>3}, $UI::NBSP));
		
	    } elsif ($coserver =~ /^\[/ and $time =~ m/:/) { # cvt called
		
		&cvt_out($coserver, $time, $message);

		# if valid coserver (begins with '[') and
		# valid time (has ':'), then print all 3 out:
		print &list_row(td(b($coserver)),
				td(b($time)),
				td($message));
		
	    } elsif ($coserver =~ /^\[/) {  # cvt called
		
		&cvt_out($coserver, $time, $message);

		# Else if the coserver is good but time is bad
		# use a blank instead for time
		print &list_row(td(b($coserver)),
			 td($UI::NBSP),
			 td("$time $message"));
		
	    } else {

		&cvt_out($line);
		
		# If nothing else, print out whole line
		# in 3rd column; this is a continued comment,
		# probably
		print &list_row(td($UI::NBSP),
			 td($UI::NBSP),
			 td($line));
		
	    }
	}
	print &end_list;
    } else {
	print &start_list($summary::TIME,     'LEFT',
			  $summary::MESSAGE,  'LEFT');
	while ($line = <$onstat>) {
	    &cvt_in($line);
	    my ($time, $message) = split(" ", $line, 2); # cvt called
	    
	    if ($line eq "\n") {
		
		# treat blank lines specially
		print &list_row(td({-colspan=>2}, $UI::NBSP));
		
	    } elsif ($time =~ m/\d+:/) {  # cvt called

		&cvt_out($time, $message);

		# if valid time (has ':'), then print both out:
		print &list_row(td(b($time)),
				td($message));

	    } else {
		
		&cvt_out($line);

		# If nothing else, print out whole line
		# in 2nd column; this is a continued comment,
		# probably
		print &list_row(td($UI::NBSP),
				td($line));
		
	    }
	}
	print &end_list;
    }
    print &end_section;
}

sub message_log_section_offline {
    my $log    = &get_oncfgvar("MSGPATH");
    my $lines  = 20;
    my $line   = "";

    print &start_continuation_section($summary::MESSAGE_LOG_SECTION_2, $log);
    
    my @lines = ();
    
    if ($Major_Version == 8) {
	# We have to use &run() here because on 
	# multinode systems we need xctl to
	# access a file on a (possibly remote)
	# filesystem
	my $output = &run("cat $log | tail -$lines");
	@lines = <$output>;
    } else {
	@lines = &tail($log, $lines);
    }
    
    if ($Cmd::Major_Version == 8) {
	
	# On 8, there's a coserver column on many entries
	print &start_list($report::COSERVER => 'LEFT',
			  $report::TIME     => 'LEFT',
			  $report::MESSAGE  => 'LEFT');
	
	foreach $line (@lines) {
	    &cvt_in($line);
	    my ($coserver, $time, $message) = split(" ", $line, 3); # cvt called
	    
	    $message = "&nbsp;" if $message eq "";
	    
	    if ($line eq "\n") {
		
		# treat blank lines specially
		print &list_row(td({-colspan=>3}, $UI::NBSP));
		
	    } elsif ($coserver =~ /^\[/ and $time =~ m/:/) { # cvt called
		
		&cvt_out($coserver, $time, $message);
		
		# if valid coserver (begins with '[') and
		# valid time (has ':'), then print all 3 out:
		print &list_row(td(b($coserver)),
				td(b($time)),
				td($message));
		
	    } elsif ($coserver =~ /^\[/) { # cvt called
		
		&cvt_out($coserver, $time, $message);
		
		# Else if the coserver is good but time is bad
		# use a blank instead for time
		print &list_row(td(b($coserver)),
				td($UI::NBSP),
				td("$time $message"));
		
	    } else {
		
		&cvt_out($line);
		
		# If nothing else, print out whole line
		# in 3rd column; this is a continued comment,
		# probably
		print &list_row(td($UI::NBSP),
				td($UI::NBSP),
				td($line));
		
	    }
	}
	print &end_list($report::NO_ITEMS);
    } else {
	print &start_list($report::TIME,     'LEFT',
			  $report::MESSAGE,  'LEFT');
	foreach $line (@lines) {
	    &cvt_in($line);
	    my ($time, $message) = split(" ", $line, 2); # cvt called
	    
	    if ($line eq "\n") {
		
		# treat blank lines specially
		print &list_row(td({-colspan=>2}, $UI::NBSP));
		
	    } elsif ($time =~ m/:/) {                    # cvt called
		
		&cvt_out($time, $message);
		
		# if valid time (has ':'), then print both out:
		print &list_row(td(b($time)),
				td($message));
		
	    } else {
		
		&cvt_out($line);  
		# If nothing else, print out whole line
		# in 2nd column; this is a continued comment,
		# probably
		print &list_row(td($UI::NBSP),
				td($line));
		
	    }
	}
	print &end_list($report::NO_ITEMS);
    }
    print &end_section;
    
}

sub main {
    
    &print_normal_start($summary::SUMMARY_TITLE, "summary.pl");
    
    # First the summary section
    &summary_section();
    
    # Now do the message log (only if on-line)
    if ($Server_Up == 1) {
	&message_log_section();
    } else {
	&message_log_section_offline();
    }

    &print_normal_end();
};

