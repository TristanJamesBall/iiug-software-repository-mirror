#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use OSCmd;
use UI;
use Page;
use msg::mode;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

my $ONMODE = "onmode";
my $ONINIT = "oninit";

&main();

1;

sub main {

    &print_normal_start($mode::MODE_TITLE, "mode.pl");
    
    if (&ifmx_ok) {
        if (&is_NT()) {
  	    if ($Major_Version == 7 and $Minor_Version < 24) {
		$ONINIT = qq(net start "INFORMIX-OnLine Dynamic Server");
	    } else {
		$ONINIT = "starts $ENV{'INFORMIXSERVER'}";
	    }
        } elsif ($Major_Version == 8) {
            $ONMODE = "xctl "    . $ONMODE;
            $ONINIT = "xctl -C " . $ONINIT;
	}
	
	if ($Action eq "") {
	    show_buttons();
	} elsif ($Action eq "on2qg") {
	    &on2qg();
	} elsif ($Action eq "on2qi") {
	    &confirm($mode::CONFIRM_FORCEFUL);
	} elsif ($Action eq "doon2qi") {
	    &on2qi();
	} elsif ($Action eq "on2off") {
	    &confirm($mode::CONFIRM_OFFLINE);
	} elsif ($Action eq "doon2off") {
	    &on2off();
	} elsif ($Action eq "qu2on") {
	    &qu2on();
	} elsif ($Action eq "qu2off") {
	    &qu2off();
	} elsif ($Action eq "mk2off") {
	    &mk2off();
	} elsif ($Action eq "off2on") {
	    &off2on();
	} elsif ($Action eq "off2oninit") {
	    &confirm($mode::CONFIRM_INIT);
	} elsif ($Action eq "dooff2oninit") {
	    &off2oninit();
	} elsif ($Action eq "off2qu") {
	    &off2qu();
	} elsif ($Action eq "off2quinit") {
	    &confirm($mode::CONFIRM_INIT);
	} elsif ($Action eq "dooff2quinit") {
	    &off2quinit();
	} elsif ($Action eq "off2mk") {
	    &off2mk();
	} elsif ($Action eq "off2on_notemp") {
	    &off2on_notemp();
	} elsif ($Action eq "off2qi_notemp") {
	    &off2qi_notemp();
	}
    }
    &print_normal_end($Page::NO_MAGIC);
}
    
## Show the buttons
sub show_buttons {

    my $buttons = "";
    
    if ($In_Online == 1) {
	
	$buttons = table(Tr(td(&std_button('on2qg',  $mode::QUIESCENT_GR)), 
			    td(&std_button('on2qi',  $mode::QUIESCENT_IM)),
			    td(&std_button('on2off', $mode::OFFLINE))));
	
    } elsif ($In_Quiescent == 1) {
	
	$buttons = table(Tr(td(&std_button('qu2on',  $mode::ONLINE)), 
			    td(&std_button('qu2off', $mode::OFFLINE))));
	
    } elsif ($In_Shutdown == 1) {
	
	$buttons = table(Tr(td(&std_button('on2qi',  $mode::QUIESCENT_IM)),
			    td(&std_button('on2off', $mode::OFFLINE))));
	
    } elsif ($In_Microkernel == 1) {
	
	$buttons = table(Tr(td(&std_button('mk2off',  $mode::OFFLINE))));
	
    } elsif ($In_Offline == 1) {
	
	if ($Major_Version == 8) {
	    $buttons = table(Tr(td(&std_button('off2on',     $mode::ONLINE)),
				td(&std_button('off2qu',     $mode::QUIESCENT)), 
				td(&std_button('off2mk',     $mode::MICROKERNEL))),
			     Tr(td({-colspan=>1}, &std_button('off2oninit', $mode::ONLINE_INIT)),
				td({-colspan=>2}, &std_button('off2quinit', $mode::QUIES_INIT))),
			     Tr(td({-colspan=>1}, &std_button('off2on_notemp', $mode::ONLINE_NOTEMP)),
				td({-colspan=>2}, &std_button('off2qi_notemp', $mode::QUIES_NOTEMP))));
	} else {
	    if (&is_NT and $Major_Version == 7 and $Minor_Version < 24) {
		$buttons = table(Tr(td(&std_button('off2on',     $mode::ONLINE))),
				 Tr(td($mode::NT723_WARNING)));
	    } else {
		$buttons = table(Tr(td(&std_button('off2on',     $mode::ONLINE)),
				    td(&std_button('off2qu',     $mode::QUIESCENT))), 
				 Tr(td({-colspan=>1}, &std_button('off2oninit', $mode::ONLINE_INIT)),
				    td({-colspan=>2}, &std_button('off2quinit', $mode::QUIES_INIT))),
				 Tr(td({-colspan=>1}, &std_button('off2on_notemp', $mode::ONLINE_NOTEMP)),
				    td({-colspan=>2}, &std_button('off2qi_notemp', $mode::QUIES_NOTEMP))));
	    }	
	}
    }
    
    if ($In_Transient == 1) {
	print &start_section($mode::MODE);
	&transient();
	print &end_section(1);
    } else {
	print &start_section($mode::CHANGE_MODE),
	Tr(td({-colspan=>4}, $buttons)),
	&end_section;
    }

}

## to on-line
## from quiescent
sub qu2on {

    if (&okchange("On-Line")) {
	&result("$ONMODE -my");
    }
}

## to on-line
## from offline
sub off2on {

    if (&okchange("On-Line")) {
	&result("$ONINIT");
    }
}

## to on-line
## from offline -- don't reclaim temp tables on disk!
sub off2on_notemp {

    if (&okchange("On-Line")) {
	&result("$ONINIT -py");
    }
}

## to quiescent
## from offline -- don't reclaim temp tables on disk!
sub off2qi_notemp {

    if (&okchange("Quiescent")) {
	&result("$ONINIT -psy");
    }
}

## to on-line
## from offline -- initialize disk!
sub off2oninit {

    if (&okchange("On-Line")) {
	&result("$ONINIT -iy");
    }
}


## to quies
## from offline -- initialize disk!
sub off2quinit {

    if (&okchange("Quiescent")) {
	&result("$ONINIT -isy");
    }
}

## to quies (graceful)
## from online
sub on2qg {

    if (&okchange("Quiescent")) {
	&result("$ONMODE -isy");
    }
}

## to quies 
## from offline
sub off2qu {

    if (&okchange("Quiescent")) {
	&result("$ONINIT -sy");
    }
}

## to quies (immediate)
## from online
sub on2qi {

    if (&okchange("Quiescent")) {
	&result("$ONMODE -uy");
    }
}

## to microkernel
## from offline
sub off2mk {

    if (&okchange("Micro Kernel")) {
	&result("$ONINIT -my");
    }
}

## to off-line
## from online
sub on2off {
    
    if (&okchange("Off-Line")) {
	&result("$ONMODE -ky");
    }
}

## to off-line
## from quiescent
sub qu2off {

    &on2off();
}

## to off-line
## from microkernel
sub mk2off {

    &on2off();
}

## Check to see if the server is already
## in the mode, before changing to it;
## pass new candidate mode as first arg
sub okchange {
    my $tomode = $_[0];
    
    if ($Mode eq $tomode) {
	print &start_section($mode::MODE),
	&field_row($mode::STATUS, sprintf($mode::IN_MODE, $Mode)),
	&end_section;
	return 0;
    } elsif ($In_Transient == 0) {
	return 1;
    } else {
	print &start_section($mode::MODE);
	&transient();
	print &end_section(1);
	return 0;
    }
}

# Transient

sub transient {
    
    my $title = sprintf $mode::IN_TRANSIENT_MODE, &refresh("mode.pl");
    
    print &field_row($mode::STATUS, $title);
}

## Display result, return value of system() passed as first arg

sub result {
    my ($cmd) = @_;
    
    my $file = &temp_script();

    my $ret = system("$cmd > $file 2>&1");
    $ret /= 256;
    
    open(FILE, $file) or die(sprintf($mode::CANT_OPEN, $file, $!));

    &show_output($cmd, 
		\*FILE, 
		sprintf($mode::CHANGING_MODE, $ret),
		"mode.pl",
		"mode",
		"");
}

