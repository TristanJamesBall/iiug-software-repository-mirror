#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use OSCmd;
use Cmd;
use UI;
use Page;
use msg::httplogs;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

&main();

1;

sub list_error_logs {

    common_show_logs($httplogs::ERROR_LOGS, 
		     "error_log", 
		     $httplogs::NO_ERRLOG_INFO);

}

sub list_access_logs {

    common_show_logs($httplogs::ACCESS_LOGS, 
		     "access_log", 
		     $httplogs::NO_ACCLOG_INFO);

}

sub common_show_logs {
    
    my ($title, $expr, $err) = @_;

    my $dir = `pwd`;
    chomp $dir;
    $dir =~ s!/bin$!!;

    my $path = sprintf "%s/%s", $dir, "httpd/var/log";

    print
	&start_section($title, "$path/$expr*"),
	&start_list($httplogs::NAME => 'LEFT');

    my @fnames = &get_sorted_files($expr);
    
    my $fname = "";
    
    foreach $fname (@fnames) {
	print &list_row(td(a({-href=>&std_href("httplogs.pl", 
					       "&fname=$fname")},
			     $fname)));
    }
    print &end_list($err),
    &end_section();
}

sub get_sorted_files {
    
    my ($expr) = @_;
    
    opendir LOGS, "../httpd/var/log" 
	or whinge sprintf $httplogs::CANT_OPEN, $!;
    my @names = grep m/$expr/, readdir LOGS;
    closedir LOGS;

    return reverse sort @names;
}

sub show_drill_down {

    my $fname = param('fname');
    my $cmd = "cat ../httpd/var/log/$fname"; # may be different on NT

    open CMD, "$cmd |" 
	or whinge sprintf $httplogs::CANT_RUN, $!;

    # This bit is cloned from show_output -- I need to get a button
    # in there.

    print &start_section($fname), 
    &start_output();
    
    my $i = 0;
    while (<CMD>) {
	next if $i == 0 and $_ eq "\n"; # a single newline at the beginning is like nothing
	print;
	$i++;
    }

    if ($i == 0) {
	print "onweb: $Page::NO_DEF_MSG";
    }
    print &end_output(), 
    Tr(td(&std_button('drop', $httplogs::DROP, "fname=$fname"))),

    &end_section();
}

sub do_drop_file {
    
    my ($fname) = @_;
    
    my $cmd = "rm ../httpd/var/log/$fname 2>&1"; # different on NT
    open CMD, "$cmd |" or whinge(sprintf($httplogs::CANT_RM, $!));
    &show_output("$cmd", \*CMD, "", "httplogs.pl");
}

sub main {
    
    my $action = param('action');
    my $fname  = param('fname');
    
    print htmlhead, start_html({-link=>$LINKCLR, 
				vlink=>$LINKCLR, 
				bgcolor=>$BODYCLR,
				title=>$httplogs::TITLE},
			       $httplogs::TITLE), &ourlogo(), p;

    if ($action eq 'drop') {
	&do_drop_file($fname);
    } elsif ($fname) {
	&show_drill_down;
    } else {
	&list_error_logs;
	&list_access_logs;
    }
    
    &print_end_links($Page::NO_MAGIC);
};

