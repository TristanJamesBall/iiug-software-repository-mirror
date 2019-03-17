#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::command;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

# Do the shell command section
sub shell_section {
    my $command = $_[0];
    print &start_section($command::SHELL_SECTION, sprintf($command::PWD, $ENV{'INFORMIXDIR'}));
    print start_form, Tr(td({-colspan=>4}, textfield(-name=>'command', -size=>32), 
			    submit_button($command::EXECUTE_BUTTON))), &std_hiddens(), end_form;
    print UI::end_section();
}

sub output_section {

    my $command = param('command');

# execute the command from $INFORMIXDIR

    chdir($ENV{'INFORMIXDIR'});
    my $output = &run($command);
    
    print p;

    &show_output($command, $output);
}

sub main {

    my $command = param('command');

    &print_normal_start($command::TITLE, "command.pl");

    if (&ifmx_ok) {
	&shell_section();
	
	if ($command ne "") {
	    &output_section();
	}
    }

    &print_normal_end($Page::COSERVER_ONLY_MAGIC);
};




