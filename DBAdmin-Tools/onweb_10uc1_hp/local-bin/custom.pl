#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use lib "../bin";

use Cmd;
use UI;
use Page;
use msg::custom;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

sub main {
    my $href = "";
    my $extras = "";
    my $name = "";

    &print_normal_start($custom::CUSTOM_TITLE, "custom.pl", "/local-bin/");

    print &start_section($custom::CUSTOM_SECTION),
    &start_list($custom::LINKS => 'LEFT');

    # Repeat these lines of code here as many times as you need
    # for each item you want.

    # $href is the basic path to the script, relative to local-bin
    # $extras is extra arguments to pass; script will automatically
    # get the standard arguments (see Page.pm)
    # $name is the text to display to the user. We put this in
    # a strings module, but customer sites probably wouldn't
    # (unless they're multilingual)

    $href   = "sample.pl"; 
    $extras = "&foo=bar";         
    $name   = $custom::SAMPLE; 
    print &list_row(td(a({-href=>&custom_href($href, $extras)},
	    $name)));

    print &end_list, &end_section;

    &print_normal_end("custom");
};

