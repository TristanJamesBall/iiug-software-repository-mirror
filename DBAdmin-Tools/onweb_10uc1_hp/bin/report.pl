#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::report;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

sub ask_line_count {

    if (param('lines') eq "") {
	param(-name => 'lines', -value => 20);
    }
    my $lines = param('lines');
    my $logfile = "";
    my $onconfigvar = "MSGPATH";
    $logfile = &get_oncfgvar($onconfigvar);
    print &start_section(sprintf($report::ASK_SECTION, $onconfigvar), $logfile);

    print start_form, Tr(td({-align=>'RIGHT'},"Lines to show:"), 
			 td({-colspan=>3}, textfield(-name=>'lines', -size=>16, -value=> $lines), 
			    submit($report::SHOW_BUTTON))), &std_hiddens(), end_form;
    print UI::end_section;
}

sub show_message_log {
    my ($lines) = $_[0];
    my $log = &get_oncfgvar("MSGPATH");
    my $line   = "";

    print &start_section($report::MESSAGE_LOG_SECTION);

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

sub show_msg_log {
    &ask_line_count();
    my $lines = param('lines');

    if ($lines ne "") {
	&show_message_log($lines);
    }
}

sub main {

    &print_normal_start($report::TITLE, "report.pl");

    &show_msg_log();

    &print_normal_end($Page::COSERVER_ONLY_MAGIC);
};




