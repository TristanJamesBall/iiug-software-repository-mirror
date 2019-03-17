#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

sub main {

    my $file = "";

    print UI::htmlhead, 
    start_html({-link=>'#0000FF', 
		vlink=>'#0000FF', 
		bgcolor=>'#FFFFFF',
		title=>"Supportability"},
	       "Supportability");

    opendir FILES, "." or whinge "Can't open directory: $!";

    print table({-width=>'100%'}), 
    Tr(th({-align=>'left'}, "File"),
       th({-align=>'right'}, "Size"),
       th({-align=>'right'}, "Sum"),
       th({-align=>'right'}, "Date"));

    foreach $file (sort readdir FILES) {
	
	# for file in 'echo *.p[ml]' ...
	if ($file =~ m/.p[lm]$/) { # i18n safe
	    my @ary = stat $file;
	    my $sum = "";
	    
	    open FILE, $file or whinge "can't open file: $!";

	    undef $/;
	    $sum = unpack("%32C*", <FILE>) % 32767;
	    
	    print Tr(td($file),
		     td({-align=>'right'}, $ary[7]),
		     td({-align=>'right'}, $sum),
		     td({-align=>'right'}, scalar gmtime($ary[9])));
	}
    }
    
    print "</TABLE>", end_html;
};

