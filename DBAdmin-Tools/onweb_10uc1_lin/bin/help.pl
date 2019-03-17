#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::help;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

sub main {

    &print_normal_start($help::TITLE, "help.pl");

    my $stub = param('stub');
    my $sub = param('sub');

    open HELP, "../html/help/help_${stub}_${sub}.html" or
	open HELP, "../html/help/help_${stub}.html" or whinge(sprintf($help::NO_HELP, $!));

    my $line = "";
    
    while ($line = <HELP>) {
	print $line;
    }
    close HELP;

    if ($stub eq 'custom') {
	my $url = &url({-full=>1, -query=>1});
	$url =~ s/stub=\w+/stub=custom_details/g;
	print "&nbsp;",
	a({-href => $url},
	  $help::CUSTOMIZE),
	p;
    }

    if ($stub ne 'over') {
	my $url = &url({-full=>1, -query=>1});
	$url =~ s/stub=\w+/stub=over/g;
	print "&nbsp;",
	a({-href => $url},
	  $help::OVERVIEW),
	p;
    }

    &print_normal_end($Page::NO_MAGIC);
};




