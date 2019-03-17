#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::log;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

&main();

1;

sub fix_dbspace_flags {
    my $dbspace = $_[0];

    &cvt_in($dbspace);
    my ($address, $number, $flags1, $fchunk, $nchunks, $rest) = split(" ", $dbspace, 6); # cvt called

    my (@variable_fields) = split(" ", $rest);
    # get the last two fields because these are fixed;
    my $name = pop @variable_fields;
    my $owner = pop @variable_fields;

    my $flags = "---";
    if (@variable_fields > 1) {
        $flags = @variable_fields[0] . "-" . @variable_fields[1];
    } else {        my (@chars) = split("", @variable_fields[0]);
        if (@chars < 2) {
            $flags = @variable_fields[0] . "--";
        } elsif (@chars < 3) {
            $flags = @variable_fields[0] . "-";
        } else {
            $flags = @variable_fields[0];
        }
    }
    &cvt_out($name, $flags);
    return ($name, $flags);
}

sub get_dbspaces_no_blobs {
    my $onstat = &run("onstat -d");
    my @dbspaces = &extract($onstat,
                            $log::START_DBSPACE_TAG,
                            $log::END_DBSPACE_TAG);
    close($onstat);
    my @names = ();

    my $i = 0;
    for ($i = 0; $i < @dbspaces; $i++) {
	my ($name, $flags) = fix_dbspace_flags($dbspaces[$i]);
	if ($flags !~ /B/) {
	    push(@names, $name);
	}
    }
    return @names;
}


sub add_log_file {
    my $dbspace = param('space');
    my $size = param('size');
    my $cmd = "";

    if ($Major_Version == 8) {
        my $units = param('units');

	if ($size eq "") {
            $cmd = "create log dbspace $dbspace;";
	} else {
            $cmd = "create log dbspace $dbspace size $size $units;";
	}
        my $onutil = &onutil($cmd);
        &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "log.pl");

    } else {
	if ($size eq "") {
	    $cmd = "onparams -a -d $dbspace";
	} else {
	    $cmd = "onparams -a -d $dbspace -s $size";
	}
	my $onparams = &run($cmd);
	&show_output("$cmd", $onparams, $PAGE::NO_DEF_MSG, "log.pl");
    } 

}

sub switch_log_file {
    my $onmode = &run("onmode -l");

    &show_output("onmode -l", $onmode, $log::SWITCH_MSG, "log.pl");
    close($onmode);
}

sub force_checkpoint {
    my $onmode = &run("onmode -c");
    &show_output("onmode -c", $onmode, $log::FORCE_MSG, "log.pl");
    close($onmode);
}

sub drop_log_file {
    my $lognum = param('logfile');
    if ($Major_Version == 8) {
        my $cmd = "drop log $lognum coserver $Coserver;";
        my $onutil = &onutil($cmd);
        &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "log.pl");
    } else {
	my $cmd = "onparams -d -l $lognum -y";
	my $onparams = &run($cmd);
	&show_output("$cmd", $onparams, $Page::NO_DEF_MSG, "log.pl");
    }
}

sub backup_logs {
    my $cmd = "";
    if ($Major_Version == 8) {
        $cmd = "onbar -b -l $Coserver";
    } else {
	$cmd = "onbar -b -l";
    }
    my $onbar = &run($cmd);
    &show_output($cmd, $onbar, $log::BACKUP_LOGS_MSG, "onbar.pl", "activity");
}

sub restore_logs {
    my $cmd = "";
    if ($Major_Version == 8) {
        $cmd = "onbar -r -l $Coserver";
    } else {
	$cmd = "onbar -r -l";
    }
    my $onbar = &run($cmd);
    &show_output($cmd, $onbar, $log::RESTORE_LOGS_MSG, "onbar.pl", "activity");
}

sub get_log_current {
    my ($flags) = $_[0];
    my $current = "";
    if ($flags =~ /C/) { #cvt called
	$current = $log::CURRENT;
    }
    return $current;
}

sub get_log_status {
    my ($flags) = $_[0];
    my $status = "Confused";
    if ($flags =~ /F/) {        # cvt called
	$status = $log::FREE;   
    } elsif ($flags =~ /A/) {   # cvt called
	$status = $log::ADDED;
    } elsif ($flags =~ /U/) {   # cvt called
	$status = $log::INUSE;
    }
    return $status;
}

sub get_log_backup {
    my ($flags) = $_[0];
    my $backedup = $UI::NBSP;
    if ($flags =~ /B/) {        # cvt called
	$backedup = $log::YES;
    }
    return $backedup;
}

sub get_log_special {
    my ($flags) = $_[0];
    my $special = $UI::NBSP;
    if ($flags =~ /L/) {        # cvt called
	$special = $log::CHECKPOINT;
    }
    return $special;
}

sub show_log_file {
    my $lognum = param('logfile');

    # find the entry for this log file in onstat -l output
    my $onstat = onstat("-l", 8);
    my @logfiles = extract($onstat, "number");
    my @mlogfiles = match(1, $lognum, @logfiles);

    # we should only have 1 so it must be the first.
    my $logfile = $mlogfiles[0];

    &cvt_in($logfile);
    my ($address, $number, $flags, $uniqid, $begin, $size, $used, $pused) 
	= split(" ", $logfile); # cvt called
    &cvt_out($address, $number, $flags, $uniqid, $begin, $size, $used, $pused);

    # show it
    print &start_section($log::LOG_DETAILS);

    print &field_row($log::NUMBER, $number . " " . &get_log_current($flags),
		     $log::UNIQID, $uniqid);
    print &field_row($log::STATUS, &get_log_status($flags),
		     $log::BACKUP, &get_log_backup($flags));
    print &field_row($log::SPECIAL, &get_log_special($flags),
		     $log::ADDRESS, $address);
    print &field_row($log::SIZE, $size, $log::BEGIN, $begin);
    print &field_row($log::USED, $used, $log::USEDPCT, $pused);

    print Tr(td({-colspan=>4}, start_form, submit_button('drop', sprintf($log::DROP_BUTTON, $lognum)), &action('drop'), &std_hiddens, hidden("logfile", $lognum), end_form),
       );
    print &end_section();
}

sub show_move_dialog {
    print &start_dialog($log::MOVE_LOG);

    print start_form,

    Tr(td({-align=>'RIGHT'}, "$log::OPTIONAL $log::DBSPACE:"),
       td(popup_menu(-name=>'space', -values=>["", &get_dbspaces()]))),
    
    Tr(td({-align=>'RIGHT'}, "$log::SIZE:"),
       td(textfield('size', "", 8), "KBytes")),

    Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($log::MOVE_LOG),
	  &std_hiddens(),
	  &action("domove"))),

    end_form;

    print &end_dialog();
}

sub do_move_log {
    my $dbspace = param('space');
    my $size = param('size');
    my $cmd = "";
    if ($dbspace eq "") {
	$cmd = "onparams -p -s $size -y";
    } else {
       $cmd = "onparams -p -s $size -d $dbspace -y";
    }
    system("$cmd &");
    &show_output($cmd, $log::MOVING_PHYSICAL_LOG, $Page::NO_DEF_MSG, "log.pl");

}

sub show_physical_log {
    my $onstat = &onstat("-l", 5);
    my $line = <$onstat>;

    # Physical Log Section
    
    &cvt_in($line);
    my ($buffer, $bufused, $bufsize, $numpages, $numwrites, $pageio) = 
	split(" ", $line); # cvt called
    &cvt_out($buffer, $bufused, $bufsize, $numpages, $numwrites, $pageio);

    print &start_section($log::PHY_LOG_SECTION);
    print &field_row($log::BUFFER, $buffer, $log::PAGEIO, $pageio),
    &field_row($log::BUFSIZE, $bufsize, $log::BUFUSED, $bufused),
    &field_row($log::NUMPAGES, $numpages, $log::NUMWRITES, $numwrites);
    &skip($onstat, 1);

    $line = <$onstat>;
    &cvt_in($line);
    my ($phybegin, $physize, $phypos, $phyused, $used) = 
	split(" ", $line); # cvt called
    &cvt_out($phybegin, $physize, $phypos, $phyused, $used);

    print &field_row($log::PHYBEGIN, $phybegin, $log::PHYSIZE, $physize),
    &field_row($log::POSITION, $phypos, $log::PCTUSED, $used);
    
    print &end_section();
}

sub show_phy_buttons {
    print table({-width=>'100%'},
		Tr( td(start_form, submit_button('move', $log::MOVE_BUTTON), &action('move'), &std_hiddens, end_form),
		   ));
}

sub show_physical {
    &show_physical_log();

# Moving the physical log is not in FRD (and not supported
# on XPS)
    if ($Major_Version != 8) {
        print p;
        &show_phy_buttons();
    }
}

sub show_add_log_dialog {
    print &start_dialog($log::ADD_LOG);
    print start_form,
    Tr(td({-align=>'RIGHT'}, "$log::DBSPACE:"), 
       td({-colspan=>3}, popup_menu(-name=>'space', -values=>[&get_dbspaces_no_blobs()])));

    if ($Major_Version == 8) {
        print Tr(td({-align=>'RIGHT'}, "$log::OPTIONAL $log::SIZE:"), 
		td({-colspan=>3}, textfield('size', "", 8),
  		popup_menu(-name=>'units', -values=>['KBytes', 'MBytes', 'GBytes'], -default=>'KBytes')));

    } else {
	print Tr(td({-align=>'RIGHT'}, "$log::OPTIONAL $log::SIZE:"), 
       		td({-colspan=>3}, textfield('size', "", 8), "KBytes"));
    }
    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'}, submit_button($log::ADD_LOG), &std_hiddens(), &action("doadd"))),

    end_form;
    print &end_dialog();
}

sub show_logical_log {
#    Log Section
    my $onstat = $_[0];

    print &start_section($log::LOG_LOG_SECTION);

    &skip($onstat, 3);
    my $line = <$onstat>;

    &cvt_in($line);
    my ($buffer, $bufused, $bufsize, $numrecs, 
	$numpages, $numwrites, $recspages, $pageio) = 
	    split(" ", $line); # cvt called
    &cvt_out($buffer, $bufused, $bufsize, $numrecs, 
	     $numpages, $numwrites, $recspages, $pageio);

#    print &field_row(),
    print &field_row($log::BUFSIZE,   $bufsize,   $log::BUFUSED,   $bufused),
    &field_row($log::NUMRECS,   $numrecs,  $log::NUMWRITES, $numwrites),
    &field_row($log::NUMPAGES,  $numpages, $log::PAGEIO,    $pageio),
    &field_row($log::RECSPAGES, $recspages, $log::BUFFER, $buffer);
    print &end_section;
    if ($Major_Version == 9) {
	&skip($onstat, 1);
	print &start_continuation_section($log::LOG_SUBSYSTEM_SECTION);
	print &start_list($log::SUBSYSTEM=>'LEFT',
			  $log::NUMRECS =>'RIGHT',
			  $log::SPACE_USED=>'RIGHT');
	$line = <$onstat>;
	my @params = split(" ", $line, 3);
	while ($#params == 2) {
	    
	    my ($subsystem, $numrecs, $used) = @params;
	    print &list_row(td($subsystem),
			    td({-align=>'RIGHT'}, $numrecs),
			    td({-align=>'RIGHT'}, $used));
	    $line = <$onstat>;
	    @params = split(" ", $line, 3);
	}
	print &end_list($log::NO_SUBSYSTEMS);
	print &end_section();
	my @lines = 0;
	while ($line !~ m/address/) {
	    push(@lines, $line);
	    $line = <$onstat>;
	}

	if (@lines > 3) {
	    print &start_continuation_section($log::WAITING_BUFFERS);
	    print &start_output();
	    foreach $line (@lines) {
		print $line;
	    }
	    print &end_output();
	    print &end_section();
	}
    }
}

sub show_log_files {

    my $onstat = $_[0];
    print &start_continuation_section($log::LOG_FILES_SECTION);
    my $line = <$onstat>;
    &cvt_in($line);
    while (defined $line && $line !~ m/-/) {
	$line = <$onstat>;
	&cvt_in($line);
    }
    print &start_list($log::NUMBER => "LEFT",
		      $log::UNIQID => "RIGHT",
		      $log::STATUS => "CENTER",
		      $log::BACKUP => "CENTER",
		      $log::SPECIAL => "CENTER",
		      $log::PCTUSED => "CENTER");
    while (<$onstat>) {
	my ($address, $number, $flags, $uniqid, 
	    $begin, $size, $used, $pused) = 
		split(" ", $line); # cvt called
	&cvt_out($address, $number, $flags, $uniqid, 
		 $begin, $size, $used, $pused);

	if (defined $number and $number != 0) {
	    my $current = &get_log_current($flags);
	    my $status = &get_log_status($flags);
	    my $special = &get_log_special($flags);
	    my $backedup = &get_log_backup($flags);
	    print &list_row(td(a({-href=>&std_href("log.pl", "&action=details&logfile=$number")},"$number $current")),
		     td({-align=>'RIGHT'},  $uniqid),
		     td({-align=>'CENTER'}, $status),
		     td({-align=>'CENTER'}, $backedup),
		     td({-align=>'CENTER'}, $special),
		     td({-align=>'CENTER'}, &bar_graph($pused)));
	}
	$line = $_;
    }
    print &end_list();
}

sub show_log_buttons {
    print Tr(
	     td(&std_button('add', $log::ADD_BUTTON)),
	     td(&std_button('switch', $log::SWITCH_BUTTON)), 
	     td({-colspan=>2}, &std_button('force', $log::FORCE_BUTTON)),
	     ),
	Tr(
	   td(&std_button('backup', $log::BACKUP_BUTTON)),
	   td({-colspan=>3}, &std_button('restore', $log::RESTORE_BUTTON)),
	   );
    print &end_section;
}

sub show_logical {
    if ($Server_Up == 1) {
	
	my $onstat = &onstat("-l", 8);
	
	#Logical Log section

	&show_logical_log($onstat);

	#Log Files section

	&show_log_files($onstat);

	&show_log_buttons();
    }
}

sub main {
    &print_normal_start($log::TITLE, "log.pl");

    my $action = param('action');
    my $logfile = param('logfile');
    
    if (&shm_ok()) { 
	if ($Submenu eq "logical") {
	    
	    if ($action eq "add") {
		&show_add_log_dialog();
	    } elsif ($action eq "doadd") {
		&add_log_file();
	    } elsif ($action eq "switch") {
		&switch_log_file();
	    } elsif ($action eq "force") {
		&force_checkpoint();
	    } elsif ($action eq "details") {
		&show_log_file();
	    } elsif ($action eq "drop") {
		&drop_log_file();
	    } elsif ($action eq "backup") {
		&backup_logs();
	    } elsif ($action eq "restore") {
		&restore_logs();
	    } else {
		&show_logical();
	    }
	} else {
	    if ($action eq "move") {
		&show_move_dialog();
	    } elsif ($action eq "domove") {
		&do_move_log();
	    } else {
		&show_physical();
	    }
	}
    }
    
    &print_normal_end();
};
