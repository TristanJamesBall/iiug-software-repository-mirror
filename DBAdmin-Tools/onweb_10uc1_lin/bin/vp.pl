#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use OSCmd;
use Cmd;
use UI;
use Page;
use msg::vp;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

sub do_add_vp {
    my $class = param('class');
    my $count = param('count');

    &trim($count);

    my $cmd = "onmode -p +$count $class";
    my $onmode = &run($cmd);
    &show_output($cmd, $onmode, $vp::ADD_MSG, "vp.pl");
    close($onmode);
}

sub do_remove_vp {
    my $class = param('class');
    my $count = param('count');

    &trim($count);

    my $cmd = "onmode -p -$count $class";
    my $onmode = &run($cmd);
    &show_output($cmd, $onmode, $vp::REMOVE_MSG, "vp.pl");
    close($onmode);
}

sub get_vpclasses {
    my @vpclasses = ();

    if ($Major_Version == 8) {
	@vpclasses = ("aio", "shm", "tli", "soc", "fif");
    } else {
	@vpclasses = ("cpu", "aio", "shm", "tli", "soc");
    }

    # Could be some in the onconfig file
    my ($var) = @_;
    my $value = "";
    my $line  = "";

    my $onconfig = open(ONCONFIG, "$Dir/etc/$ENV{'ONCONFIG'}");
    
    while ($line = <ONCONFIG>) {
        my ($ovar, $oval, $comment) = split(" ", $line); # i18n safe
        if ($ovar eq "VPCLASS") {
	    my ($name, $stuff) = split(",", $oval, 2);
	    my @ary = grep m/$name/, @vpclasses;
	    if ($#ary == -1) {
		push @vpclasses, $name;
	    }
        }
    }

    return @vpclasses;
}

sub show_add_vp_dialog {
    my @vpclasses = &get_vpclasses();
    print &start_dialog($vp::ADD_VP);

    print start_form,

    Tr(td({-align=>'RIGHT'}, $vp::ADD), 
       td(textfield('count', "", 8)), 
       td({-colspan=>2}, popup_menu(-name=>'class', -values=>[&get_vpclasses()]), $vp::VPS));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($vp::ADD_VP),
	  &std_hiddens(),
	  &action("doadd"))),

    end_form;

    print &end_dialog();
    
}

sub show_remove_vp_dialog {
    my @vpclasses = &get_vpclasses();
    print &start_dialog($vp::REMOVE_VP);

    print start_form,

    Tr(td({-align=>'RIGHT'}, $vp::REMOVE), 
       td(textfield('count', "", 8)), 
       td({-colspan=>2}, popup_menu(-name=>'class', -values=>[&get_vpclasses()]), $vp::VPS));
    
    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($vp::REMOVE_VP),
	  &std_hiddens(),
	  &action("doremove"))),

    end_form;

    print &end_dialog();
}

sub show_buttons {

    if (&is_NT) {
	# Not allowed to remove VPs on NT per Admin Guide
	print Tr(td(&std_button('add', $vp::ADD_BUTTON)));
    } else {
	print Tr(td(&std_button('add', $vp::ADD_BUTTON)),
		 td(&std_button('remove', $vp::REMOVE_BUTTON)));
    }
}

sub show_scheduler {
    my $onstat = &onstat("-g sch");
    my @vpstats = &extract($onstat, "vp", "Thread");
    my $i = 0;
    print &start_section($vp::STATISTICS_SECTION);
    print &start_list($vp::VP=>'LEFT',
		      $vp::PID=>'LEFT',
		      $vp::CLASS=>'LEFT',
		      $vp::SEMAPHORE=>'RIGHT',
		      $vp::BUSY_WAITS=>'RIGHT',
		      $vp::SPINSWAIT=>'RIGHT');
    for ($i = 0; $i < @vpstats; $i++) {
	&cvt_in($vpstats[$i]);
	next if $vpstats[$i] eq "\n";
	my ($vp, $pid, $class, $semops, $waits, $spins) = split(" ", $vpstats[$i]); # cvt called
	&cvt_out($vp, $pid, $class, $semops, $waits, $spins);
	print &list_row(td($vp),
			td($pid),
			td($class),
			td({-align=>'RIGHT'}, $semops),
			td({-align=>'RIGHT'}, $waits),
			td({-align=>'RIGHT'}, $spins));
    }
    print &end_list();

    if (($Major_Version == 9) or ($Major_Version == 8 and $Minor_Version > 21)) {
	my @vpmigs = &extract($onstat, "vp");
	
	print &end_section();
	print &start_continuation_section($vp::MIGRATION_SECTION);
	if ($Major_Version == 8) {
	    print &start_list($vp::VP=>'LEFT',
			  $vp::PID=>'LEFT',
			  $vp::CLASS=>'LEFT',
			  $vp::STEALAT=>'RIGHT',
			  $vp::STEALSC=>'RIGHT',
			  $vp::IDLEAT=>'RIGHT',
			  $vp::IDLESC=>'RIGHT',
			  $vp::QLN=>'RIGHT',
			  $vp::POLLS=>'RIGHT',
			  $vp::IDLES=>'RIGHT',
			  $vp::IDLESEC=>'RIGHT');
	} else {
	    print &start_list($vp::VP=>'LEFT',
                          $vp::PID=>'LEFT',
                          $vp::CLASS=>'LEFT',
                          $vp::STEALAT=>'RIGHT',
                          $vp::STEALSC=>'RIGHT',
                          $vp::IDLEAT=>'RIGHT',
                          $vp::IDLESC=>'RIGHT',
                          $vp::INLPOLLS=>'RIGHT',
                          $vp::QLN=>'RIGHT');
	}
	for ($i = 0; $i < @vpmigs; $i++) {
	    &cvt_in($vpmigs[$i]);
	    next if $vpmigs[$i] eq "\n";

	    if ($Major_Version == 8) {
	    	my ($vp, $pid, $class, $stealat, $stealsc, $idlat, $idlsc, $qln, $polls, $idles, $idlesec) = split(" ", $vpmigs[$i]); # cvt called
	    	&cvt_out($vp, $pid, $class, $stealat, $stealsc, $idlat, $idlsc, $qln, $polls, $idles, $idlesec);
	    	print &list_row(td($vp),
			    td($pid),
			    td($class),
			    td({-align=>'RIGHT'}, $stealat),
			    td({-align=>'RIGHT'}, $stealsc),
			    td({-align=>'RIGHT'}, $idlat),
			    td({-align=>'RIGHT'}, $idlsc),
			    td({-align=>'RIGHT'}, $qln),
			    td({-align=>'RIGHT'}, $polls),
			    td({-align=>'RIGHT'}, $idles),
			    td({-align=>'RIGHT'}, $idlesec));
	    } else {
	   	my ($vp, $pid, $class, $stealat, $stealsc, $idlat, $idlsc,$polls, $qln) = split(" ", $vpmigs[$i]); # cvt called
		&cvt_out($vp, $pid, $class, $stealat, $stealsc, $idlat, $idlsc, $polls, $qln);
		print &list_row(td($vp),
                            td($pid),
                            td($class),
                            td({-align=>'RIGHT'}, $stealat),
                            td({-align=>'RIGHT'}, $stealsc),
                            td({-align=>'RIGHT'}, $idlat),
                            td({-align=>'RIGHT'}, $idlsc),
			    td({-align=>'RIGHT'}, $polls),
			    td({-align=>'RIGHT'}, $qln));
	    }
	}
	print &end_list();
    }
    &show_buttons();
    print &end_section();
}

sub show_global {

    my $onstat = &onstat("-g glo", 5);
    my $line = <$onstat>;
    &cvt_in($line);
    my ($sessions, $threads, $vps, $lngspins) = split(" ", $line); # cvt called
    &cvt_out($sessions, $threads, $vps, $lngspins);

    print &start_section($vp::GLOBAL_SECTION);
    print &field_row($vp::SESSIONS, $sessions, $vp::THREADS, $threads);
    print &field_row($vp::VPS, $vps, $vp::LONGSPINS, $lngspins);
    print &end_section();

    &skip($onstat, 2);
    $line = <$onstat>;
    &cvt_in($line);
    my ($stuff, $schedcalls, $threadswitches, $yield0, $yieldn, $yieldforever) = split(" ", $line);
    &cvt_out($stuff, $schedcalls, $threadswitches, $yield0, $yieldn, $yieldforever);

    print &start_continuation_section($vp::PERFORMANCE_SECTION);
    print &start_list($UI::NBSP=>'LEFT',
		      $vp::SCHEDULER_CALLS=>'LEFT',
		      $vp::THREAD_SWITCHES=>'LEFT',
		      $vp::YIELD0=>'LEFT',
		      $vp::YIELDN=>'LEFT',
		      $vp::YIELDFOREVER=>'LEFT');
    print &list_row(td({-align=>'RIGHT', -bgcolor=>$HEADCLR}, font({-color=>'#FFFFFF'}, b($vp::TOTAL))),
		    td({-align=>'RIGHT'},$schedcalls),
		    td({-align=>'RIGHT'},$threadswitches),
		    td({-align=>'RIGHT'},$yield0),
		    td({-align=>'RIGHT'},$yieldn),
		    td({-align=>'RIGHT'},$yieldforever));
    $line = <$onstat>;
    &cvt_in($line);
    my $stuff2 = "";
    ($stuff, $stuff2, $schedcalls, $threadswitches, $yield0, $yieldn, $yieldforever) = split(" ", $line);
    &cvt_out($stuff, $stuff2, $schedcalls, $threadswitches, $yield0, $yieldn, $yieldforever);
    print &list_row(td({-align=>'RIGHT', -bgcolor=>$HEADCLR}, font({-color=>'#FFFFFF'}, b($vp::PERSEC))),
		    td({-align=>'RIGHT'},$schedcalls),
		    td({-align=>'RIGHT'},$threadswitches),
		    td({-align=>'RIGHT'},$yield0),
		    td({-align=>'RIGHT'},$yieldn),
		    td({-align=>'RIGHT'},$yieldforever));
    print &end_list(), &end_section();

    my @vpclasses = &extract($onstat, "usercpu", "Individual");
    my $i = 0;
    print &start_continuation_section($vp::VPCLASSES_SECTION);
    print &start_list($vp::CLASS=>'LEFT',
		      $vp::NUMBER=>'RIGHT',
		      $vp::USERCPU=>'RIGHT',
		      $vp::SYSTEMCPU=>'RIGHT',
		      $vp::TOTALCPU=>'RIGHT');
    for ($i = 0; $i < @vpclasses; $i++) {
	&cvt_in($vpclasses[$i]);
	my ($class, $number, $user, $system, $total) = split(" ", $vpclasses[$i]); # cvt called
	&cvt_out($class, $number, $user, $system, $total);
	next if $class eq "";
	print &list_row(td($class),
			td({-align=>'RIGHT'}, $number),
			td({-align=>'RIGHT'}, $user),
			td({-align=>'RIGHT'}, $system),
			td({-align=>'RIGHT'}, $total));
    }
    print &end_list(), &end_section();

    my @vpprocessors = &extract($onstat, "usercpu");
    print &start_continuation_section($vp::PROCESSORS_SECTION);
    print &start_list($vp::VP=>'LEFT',
		      $vp::PID=>'LEFT',
		      $vp::CLASS=>'LEFT',
		      $vp::USERCPU=>'RIGHT',
		      $vp::SYSTEMCPU=>'RIGHT',
		      $vp::TOTALCPU=>'RIGHT');
    for ($i = 0; $i < @vpprocessors; $i++) {
	&cvt_in($vpprocessors[$i]);
	if ($i < (@vpprocessors - 2)) {
	    my ($vpid, $pid, $class, $user, $system, $total) = split(" ", $vpprocessors[$i]); # cvt called
	    &cvt_out($vpid, $pid, $class, $user, $system, $total);
	    print &list_row(td($vpid),
			    td($pid),
			    td($class),
			    td({-align=>'RIGHT'}, $user),
			    td({-align=>'RIGHT'}, $system),
			    td({-align=>'RIGHT'}, $total));
	} else {
	    my ($vpid, $user, $system, $total) = split(" ", $vpprocessors[$i]); # cvt called
	    &cvt_out($vpid, $user, $system, $total);
	    if (defined $vpid) {
		print &list_row(td($vpid),
				td($UI::NBSP),
				td($UI::NBSP),
				td({-align=>'RIGHT'}, $user),
				td({-align=>'RIGHT'}, $system),
				td({-align=>'RIGHT'}, $total));
	    }
	}

    }
    print &end_list();
    &show_buttons();
    print &end_section();
}

sub main {

    &print_normal_start($vp::TITLE, "vp.pl");

    if (&shm_ok()) {
	my $action = param('action');
	if ($action eq "add") {
	    &show_add_vp_dialog();
	} elsif ($action eq "remove") {
	    &show_remove_vp_dialog();
	} elsif ($action eq "doadd") {
	    &do_add_vp();
	} elsif ($action eq "doremove") {
	    &do_remove_vp();
	} elsif ($Submenu eq "sched") {
	    &show_scheduler();
	} elsif ($Submenu eq "global") {
	    &show_global();
	}
    }

    &print_normal_end();
};




