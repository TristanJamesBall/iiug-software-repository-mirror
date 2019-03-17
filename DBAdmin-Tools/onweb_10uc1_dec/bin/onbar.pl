#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use OSCmd;
use UI;
use Page;
use msg::onbar;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

my @backup_levels = ($onbar::LEVEL0,
		     $onbar::LEVEL1,
		     $onbar::LEVEL2);

my $ONBAR_SCRIPT = "/bin/onbar";

# There's only one mode, the basic display mode
&main();

1;

sub do_salvage_logs {
    my $cmd = "";

    if ($Major_Version == 8) {
        my $logstreams = param('logstreams');
    
        my $file = param('file');

        if ($file eq "on") {
	    $logstreams = "-f $logstreams";
        }
        my $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }
        $cmd = "onbar -b -l $session -s $logstreams";

    } else {
	my $override = "";
	if ($Major_Version == 9) {
	    $override = param('override');
	    if ($override eq "on") {
		$override = "-O";
	    }
	}
	$cmd = "onbar -l -s $override";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::SALVAGE_LOGS_MSG, "onbar.pl", "activity");
}

sub show_salvage_logs {
    print &start_dialog($onbar::SALVAGE_LOGS, "", 1);

    print start_form;

    if ($Major_Version == 9) {
	print Tr(td({-align=>'RIGHT'}, $onbar::OVERRIDE),
		 td({-colspan=>3}, checkbox(-name=>'override', -checked=>0, -value=>"on", -label=>"")));
    }

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::SALVAGE_LOGS),
	  &std_hiddens(),
	  &action("salvage"))),

    end_form;

    print &end_dialog();
}

sub show_salvage_8_logs {
    print &start_dialog($onbar::SALVAGE_LOGS, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::LOGSTREAMS),
	     td(textfield('logstreams', "", 40)),
	     td({-colspan=>2},checkbox(-name=>'file', -checked=>0, -value=>"on", -label=>$onbar::FILE)));
    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::SALVAGE_LOGS),
	  &std_hiddens(),
	  &action("salvage"))),

    end_form;

    print &end_dialog();
}

sub do_backup_server {
    my $level = param('level');
    my $cmd = "";

    $level = substr($level, 0, 1);

    if ($Major_Version == 8) {
        my $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }
	my $verify = param('verify');
        if ($verify eq "on") {
	    $verify = "-v";
        }
        $cmd = "onbar -b $verify $session -L $level";
    } else {
	my $override = param('override');
        if ($override eq "on") {
	    $override = "-O";
        }
	$cmd = "onbar -b -w -L $level $override";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::BACKUP_SERVER_MSG, "onbar.pl", "activity");
}

sub show_backup_server {
    print &start_dialog($onbar::BACKUP_SERVER, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, 
		$onbar::LEVEL),
	     td({-colspan=>3}, 
		popup_menu(-name=>'level', -values=>[@backup_levels])));
    
    if ($Major_Version == 9) {
	print Tr(td({-align=>'RIGHT'}, $onbar::OVERRIDE),
		 td({-colspan=>3}, checkbox(-name=>'override', -checked=>0, -value=>"on", -label=>"")));
    }

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::BACKUP_SERVER),
	  &std_hiddens(),
	  &action("all"))),

    end_form;

    print &end_dialog();

}


sub show_backup_8_server {
    print &start_dialog($onbar::BACKUP_SERVER, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, 
		$onbar::LEVEL),
	     td({-colspan=>3}, 
		popup_menu(-name=>'level', -values=>[@backup_levels])));

    if ($Minor_Version > 21) {
	print Tr(td({-align=>'RIGHT'}, $onbar::VERIFY),
		 td({-colspan=>3}, checkbox(-name=>'verify', -checked=>0, -value=>"on", -label=>"")));
    }

    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::BACKUP_SERVER),
	  &std_hiddens(),
	  &action("all"))),

    end_form;

    print &end_dialog();

}

sub do_backup_logs {
    my $cmd = "";

    if ($Major_Version == 8) {
        my $logstreams = param('logstreams');
    
        my $file = param('file');

        if ($file eq "on") {
	    $logstreams = "-f $logstreams";
        }
        my $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }
        $cmd = "onbar -b -l $session $logstreams";

    } else {
	my $override = param('override');
        if ($override eq "on") {
	    $override = "-O";
        }
	my $type = "";
	my $current = param('current');
	my $continuous = param('continuous');
	if ($current eq "on") {
	    $type = "-c";
	} elsif ($continuous eq "on") {
	    $type = "-C";
	} else {
	    $type = "";
	}
	
	$cmd = "onbar -l $type $override";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::BACKUP_LOGS_MSG, "onbar.pl", "activity");
    
}

sub show_backup_logs {
    print &start_dialog($onbar::BACKUP_LOGS, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::CURRENT),
	     td({-colspan=>3}, checkbox(-name=>'current', -checked=>0, -value=>"on", -label=>"")));

    if ($Major_Version == 9) {
	print Tr(td({-align=>'RIGHT'}, $onbar::CONTINUOUS),
		 td({-colspan=>3}, checkbox(-name=>'continuous', -checked=>0, -value=>"on", -label=>"")));
	print Tr(td({-align=>'RIGHT'}, $onbar::OVERRIDE),
		 td({-colspan=>3}, checkbox(-name=>'override', -checked=>0, -value=>"on", -label=>"")));
    }

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::BACKUP_LOGS),
	  &std_hiddens(),
	  &action("logs"))),

    end_form;

    print &end_dialog();
}

sub show_backup_8_logs {
    print &start_dialog($onbar::BACKUP_LOGS, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::LOGSTREAMS),
	     td(textfield('logstreams', "", 40)),
	     td({-colspan=>2},checkbox(-name=>'file', -checked=>0, -value=>"on", -label=>$onbar::FILE)));
    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::BACKUP_LOGS),
	  &std_hiddens(),
	  &action("logs"))),

    end_form;

    print &end_dialog();
}

sub do_backup_spaces {
    my $level = param('level');
    $level = substr($level, 0, 1);

    my $spaces = param('dbspaces');
    
    my $file = param('file');
    my $cmd = "";

    if ($file eq "on") {
	$spaces = "-f $spaces";
    }
    if ($Major_Version == 8) {
        my $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }
	my $verify = param('verify');
        if ($verify eq "on") {
	    $verify = "-v";
        }
        $cmd = "onbar -b $verify $session -L $level $spaces";
    } else {
	my $override = param('override');
        if ($override eq "on") {
	    $override = "-O";
        }
	$cmd = "onbar -b -L $level $spaces $override";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::BACKUP_SPACES_MSG, "onbar.pl", "activity");
    
}

sub show_backup_spaces {
    print &start_dialog($onbar::BACKUP_SPACES, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::LEVEL),
       td({-colspan=>3}, 
	  popup_menu(-name=>'level', -values=>[@backup_levels])));
    
    print Tr(td({-align=>'RIGHT'}, $onbar::DBSPACES),
       td(textfield('dbspaces', "", 40)),
       td({-colspan=>2}, checkbox(-name=>'file', -checked=>0, -value=>"on", -label=>$onbar::FILE)));
    
    if ($Major_Version == 9) {
	print Tr(td({-align=>'RIGHT'}, $onbar::OVERRIDE),
		 td({-colspan=>3}, checkbox(-name=>'override', -checked=>0, -value=>"on", -label=>"")));
    }

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::BACKUP_SPACES),
	  &std_hiddens(),
	  &action("spaces"))),

    end_form;

    print &end_dialog();
}

sub show_backup_8_spaces {
    print &start_dialog($onbar::BACKUP_SPACES, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::LEVEL),
	     td({-colspan=>3}, 
		popup_menu(-name=>'level', -values=>[$onbar::LEVEL0,$onbar::LEVEL1,$onbar::LEVEL2])));
    
    print Tr(td({-align=>'RIGHT'}, $onbar::DBSPACES_DBSLICES),
	     td(textfield('dbspaces', "", 40)),
	     td({-colspan=>2}, checkbox(-name=>'file', -checked=>0, -value=>"on", -label=>$onbar::FILE)));
    
    if ($Minor_Version > 21) {
	print Tr(td({-align=>'RIGHT'}, $onbar::VERIFY),
		 td({-colspan=>3}, checkbox(-name=>'verify', -checked=>0, -value=>"on", -label=>"")));
    }

    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::BACKUP_SPACES),
	  &std_hiddens(),
	  &action("spaces"))),

    end_form;

    print &end_dialog();
}

sub do_fake_backup {
    my $cmd = "onbar -b -F";
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::BACKUP_FAKE_MSG, "onbar.pl", "activity");
}


sub show_fake_backup {
    print &start_dialog($onbar::BACKUP_FAKE, "", 1);

    print start_form,

    Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::BACKUP_FAKE),
	  &std_hiddens(),
	  &action("fake"))),

    end_form;

    print &end_dialog();

}

sub show_backup_8 {
    if ($Server_Up) {
	&show_backup_8_server();
	print p;
	&show_backup_8_logs();
	print p;
	&show_backup_8_spaces();
    } elsif ($In_Microkernel) {
	&show_salvage_8_logs();
    } else {
	&shm_ok();
    }
}

sub show_backup_79 {
    if ($Server_Up) {
	&show_backup_server();
	print p;
	&show_backup_logs();
	print p;
	&show_backup_spaces();
	print p;
	&show_fake_backup();
    } elsif ($In_Offline) {
	&show_salvage_logs();
    } else {
	&shm_ok();
    }
}

sub show_backup {
    if ($Major_Version == 8) {
	show_backup_8();
    } else {
	show_backup_79();
    }
}

sub get_cold_restore_options {
    my $time = param('time');
    if ($time ne "") {
	$time = qq(-t "$time");
    }
    my $ext = param('external');
    if ($ext eq "on") {
	$ext = "-e";
    }

    my $phys = param('physical');

    if ($phys eq "on") {
	$phys = "-p";
    }
    my $options = "$phys $ext $time";
    return $options;
}

sub do_cold_restore_server {
    my $cmd = "";
    
    my $options = &get_cold_restore_options();

    if ($Major_Version == 8) {
	my $session = param('session');
	if ($session ne "") {
	    $session = qq(-q "$session");
	}
        $cmd = "onbar -r $options $session";
    } else {
	my $override = param('override');
	if ($override eq "on") {
	    $override = "-O";
	}

	my $log = param('log');
	if ($log ne "") {
	    $log = "-n $log";
	}
	$cmd = "onbar -r -w $options $log $override";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::RESTORE_SERVER_MSG, "onbar.pl", "activity");
}

sub show_cold_restore_server {
    print &start_dialog($onbar::RESTORE_SERVER, "", 1);
    
    print start_form;
    
    print Tr(td({-align=>'RIGHT'}, $onbar::PHYSICAL),
	     td( checkbox(-name=>'physical', -checked=>0, 
			  -value=>"on", -label=>"")));

    if ($Major_Version != 7 || $Minor_Version >= 30) { # only show for 9 & 7.3x
	print Tr(td({-align=>'RIGHT'}, $onbar::EXTERNAL),
		 td( checkbox(-name=>'external', -checked=>0, 
			      -value=>"on", -label=>"")));
    }
    
    print Tr(td({-align=>'RIGHT'}, $onbar::POINT_IN_TIME),
	     td({-colspan=>3}, textfield('time', "", 30)));
    print Tr(td({-align=>'RIGHT'}, $onbar::POINT_IN_LOG),
	     td({-colspan=>3}, textfield('log', "", 30)));
    
    if ($Major_Version == 9) {
	print Tr(td({-align=>'RIGHT'}, $onbar::OVERRIDE),
		 td( checkbox(-name=>'override', -checked=>0, 
			      -value=>"on", -label=>"")));
    }

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_SERVER),
	  &std_hiddens(),
	  &action("call"))),

    end_form;

    print &end_dialog();
}

sub show_cold_restore_8_server {
    print &start_dialog($onbar::RESTORE_SERVER, "", 1);

    print start_form;

    
    print Tr(td({-align=>'RIGHT'}, $onbar::PHYSICAL),
	     td( checkbox(-name=>'physical', -checked=>0, 
			  -value=>"on", -label=>"")));

    print Tr(td({-align=>'RIGHT'}, $onbar::EXTERNAL),
	     td( checkbox(-name=>'external', -checked=>0, -value=>"on", -label=>"")));

    print Tr(td({-align=>'RIGHT'}, $onbar::POINT_IN_TIME),
	     td({-colspan=>3}, textfield('time', "", 30)));

    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_SERVER),
	  &std_hiddens(),
	  &action("call"))),

    end_form;

    print &end_dialog();
}

sub do_cold_restore_logs {
    my $time = param('time');
    if ($time ne "") {
	$time = qq(-t "$time");
    }
    my $cmd= "";
    if ($Major_Version == 8) {
	my $session = "";
        $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }
	my $logstreams = param('logstreams');
	
	my $file = param('file');
	
	if ($file eq "on") {
	    $logstreams = "-f $logstreams";
	}
        $cmd = "onbar -r -l $session $time $logstreams";
    } else {
	my $log = param('log');
	if ($log ne "") {
	    $log = "-n $log";
	}
	$cmd = "onbar -r -l $time $log";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::RESTORE_LOGS_MSG, "onbar.pl", "activity");
}


sub show_cold_restore_logs {
    print &start_dialog($onbar::RESTORE_LOGS, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::POINT_IN_TIME),
	     td({-colspan=>3}, textfield('time', "", 30)));
    print Tr(td({-align=>'RIGHT'}, $onbar::POINT_IN_LOG),
	     td({-colspan=>3}, textfield('log', "", 5)));
    
    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_LOGS),
	  &std_hiddens(),
	  &action("clogs"))),

    end_form;

    print &end_dialog();
    
}

sub show_cold_restore_8_logs {
    print &start_dialog($onbar::RESTORE_LOGS, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::POINT_IN_TIME),
	     td({-colspan=>3}, textfield('time', "", 30)));

    print Tr(td({-align=>'RIGHT'}, $onbar::LOGSTREAMS),
	     td(textfield('logstreams', "", 40)),
	     td({-colspan=>2}, checkbox(-name=>'file', -checked=>0, -value=>"on", -label=>$onbar::FILE)));

    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));
    
    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_LOGS),
	  &std_hiddens(),
	  &action("clogs"))),

    end_form;

    print &end_dialog();
    
}

sub do_cold_restore_spaces {
    my $options = &get_cold_restore_options();

    my $spaces = param('dbspaces');
    
    my $file = param('file');

    if ($file eq "on") {
	$spaces = "-f $spaces";
    }

    my $cmd = "";
    if ($Major_Version == 8) {
	my $session = "";
        $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }
        $cmd = "onbar -r -p $options $session $spaces";
    } else {
	my $override = param('override');
	
	if ($override eq "on") {
	    $override = "-O";
	}
    
	$cmd = "onbar -r -p $options $override $spaces";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::RESTORE_SPACES_MSG, "onbar.pl", "activity");
}

sub show_cold_restore_spaces {
    print &start_dialog($onbar::RESTORE_SPACES, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::DBSPACES),
	     td(textfield('dbspaces', "", 40)),
	     td({-colspan=>2}, checkbox(-name=>'file', -checked=>0,
					-value=>"on", -label=>$onbar::FILE)));

    print Tr(td({-align=>'RIGHT'}, $onbar::POINT_IN_TIME),
	     td({-colspan=>3}, textfield('time', "", 30)));
    
    if ($Major_Version != 7 || $Minor_Version >=30) {
	print Tr(td({-align=>'RIGHT'}, $onbar::EXTERNAL),
		 td( checkbox(-name=>'external', -checked=>0, -value=>"on", -label=>"")));
    }

    if ($Major_Version == 9) {
	print Tr(td({-align=>'RIGHT'}, $onbar::OVERRIDE),
		 td({-colspan=>3}, checkbox('override', 0, "on", "")));
    }

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_SPACES),
	  &std_hiddens(),
	  &action("cspaces"))),

    end_form;

    print &end_dialog();
}

sub show_cold_restore_8_spaces {
    print &start_dialog($onbar::RESTORE_SPACES, "", 1);

    print start_form;

    if ($Minor_Version >= 30) {
	print Tr(td({-align=>'RIGHT'}, $onbar::EXTERNAL),
		 td( checkbox(-name=>'external', -checked=>0, -value=>"on", -label=>"")));
    }

    print Tr(td({-align=>'RIGHT'}, $onbar::POINT_IN_TIME),
	     td({-colspan=>3}, textfield('time', "", 30)));

    print Tr(td({-align=>'RIGHT'}, $onbar::DBSPACES_DBSLICES),
	     td(textfield('dbspaces', "", 40)),
	     td({-colspan=>2}, checkbox(-name=>'file', -checked=>0,
					-value=>"on", -label=>$onbar::FILE)));

    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));
    
    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_SPACES),
	  &std_hiddens(),
	  &action("cspaces"))),

    end_form;

    print &end_dialog();
}

sub do_restore_server {

    my $phys = param('physical');
    if ($phys eq "on") {
	$phys = "-p";
    }

    my $ext = param('external');
    if ($ext eq "on") {
	$ext = "-e";
    }

    my $cmd = "";

    if ($Major_Version == 8) {
        my $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }
        $cmd = "onbar -r $phys $ext $session";
    } else {
	my $override = param('override');
	if ($override eq "on") {
	    $override = "-O";
	}
	$cmd = "onbar -r $phys $ext $override";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::RESTORE_SERVER_MSG, "onbar.pl", "activity");
}


sub show_restore_server {
    print &start_dialog($onbar::RESTORE_SERVER, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::PHYSICAL),
	     td( checkbox(-name=>'physical', -checked=>0,
			  -value=>"on", -label=>"")));

    if ($Major_Version != 7 || $Minor_Version >=30) {
	print Tr(td({-align=>'RIGHT'}, $onbar::EXTERNAL),
		 td( checkbox(-name=>'external', -checked=>0, 
			      -value=>"on", -label=>"")));
    }

    if ($Major_Version == 9) {
	print Tr(td({-align=>'RIGHT'}, $onbar::OVERRIDE),
		 td( checkbox(-name=>'override', -checked=>0, 
			      -value=>"on", -label=>"")));
    }

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_SERVER),
	  &std_hiddens(),
	  &action("all"))),

    end_form;

    print &end_dialog();
}

sub show_restore_8_server {
    print &start_dialog($onbar::RESTORE_SERVER, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::PHYSICAL),
	     td( checkbox(-name=>'physical', -checked=>0,
			  -value=>"on", -label=>"")));

    if ($Minor_Version >= 30) {
	print Tr(td({-align=>'RIGHT'}, $onbar::EXTERNAL),
		 td( checkbox(-name=>'external', -checked=>0,
			      -value=>"on", -label=>"")));
    }

    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_SERVER),
	  &std_hiddens(),
	  &action("all"))),

    end_form;

    print &end_dialog();
}

sub do_restore_logs {
    my $cmd= "";
    if ($Major_Version == 8) {
	my $session = "";
        $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }
	my $logstreams = param('logstreams');
	
	my $file = param('file');
	
	if ($file eq "on") {
	    $logstreams = "-f $logstreams";
	}
        $cmd = "onbar -r -l $session $logstreams";
    } else {
	$cmd = "onbar -r -l";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::RESTORE_LOGS_MSG, "onbar.pl", "activity");
}


sub show_restore_logs {
    print &start_dialog($onbar::RESTORE_LOGS, "", 1);

    print start_form;

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_LOGS),
	  &std_hiddens(),
	  &action("logs"))),

    end_form;

    print &end_dialog();
    
}

sub show_restore_8_logs {
    print &start_dialog($onbar::RESTORE_LOGS, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::LOGSTREAMS),
	     td(textfield('logstreams', "", 40)),
	     td({-colspan=>2}, checkbox(-name=>'file', -checked=>0, -value=>"on", -label=>$onbar::FILE)));

    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));
    
    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_LOGS),
	  &std_hiddens(),
	  &action("logs"))),

    end_form;

    print &end_dialog();
    
}

sub do_restore_spaces {
    my $override = param('override');

    if ($override eq "on") {
	$override = "-O";
    }
    
    my $spaces = param('dbspaces');
    
    my $file = param('file');

    if ($file eq "on") {
	$spaces = "-f $spaces";
    }
    my $ext = param('external');
    if ($ext eq "on") {
	$ext = "-e";
    }

    my $cmd = "";
    if ($Major_Version == 8) {
	my $session = "";
        $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }
        $cmd = "onbar -r -p $ext $session $override $spaces";
    } else {
	$cmd = "onbar -r -p $ext $override $spaces";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::RESTORE_SPACES_MSG, "onbar.pl", "activity");
}

sub show_restore_spaces {
    print &start_dialog($onbar::RESTORE_SPACES, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::DBSPACES),
	     td(textfield('dbspaces', "", 40)),
	     td({-colspan=>2}, checkbox(-name=>'file', -checked=>0,
					-value=>"on", -label=>$onbar::FILE)));

    if ($Major_Version != 7 || $Minor_Version >= 30) {
	print Tr(td({-align=>'RIGHT'}, $onbar::EXTERNAL),
		 td( checkbox(-name=>'external', -checked=>0, -value=>"on", -label=>"")));
    }

    if ($Major_Version == 9) {
	print Tr(td({-align=>'RIGHT'}, $onbar::OVERRIDE),
		 td({-colspan=>3}, checkbox('override', 0, "on", "")));
    }

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_SPACES),
	  &std_hiddens(),
	  &action("spaces"))),

    end_form;

    print &end_dialog();
}

sub show_restore_8_spaces {
    print &start_dialog($onbar::RESTORE_SPACES, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::DBSPACES_DBSLICES),
	     td(textfield('dbspaces', "", 40)),
	     td({-colspan=>2}, checkbox(-name=>'file', -checked=>0,
					-value=>"on", -label=>$onbar::FILE)));

    if ($Minor_Version >= 30) {
	print Tr(td({-align=>'RIGHT'}, $onbar::EXTERNAL),
		 td( checkbox(-name=>'external', -checked=>0,
			      -value=>"on", -label=>"")));
	print Tr(td({-align=>'RIGHT'}, $onbar::OVERRIDE),
		 td( checkbox(-name=>'override', -checked=>0,
			      -value=>"on", -label=>"")));
    }

    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_SPACES),
	  &std_hiddens(),
	  &action("spaces"))),

    end_form;

    print &end_dialog();
}

sub do_restore_restart {
    my $cmd = "onbar -RESTART";
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::RESTORE_RESTART_MSG, "onbar.pl", "activity");
}

sub show_restart {
    print &start_dialog($onbar::RESTORE_RESTART, $onbar::RESTART_WARNING, 1);

    print start_form,
    Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::RESTORE_RESTART),
	  &std_hiddens(),
	  &action("restart"))),
    end_form;

    print &end_dialog();
}

sub show_restore_8 {
    if ($In_Microkernel) {
	&show_cold_restore_8_server();
	print p;
	&show_cold_restore_8_logs();
	print p;
	&show_cold_restore_8_spaces();
    } elsif ($In_Transient) {
	&show_restore_8_logs();
    } elsif (!$In_Offline) {
	&show_restore_8_server();
	print p;
	&show_restore_8_logs();
	print p;
	&show_restore_8_spaces();
    }
}

sub show_restore_79 {
    if ($In_Offline) {
	&show_cold_restore_server();
	print p;
	&show_cold_restore_logs();
	print p;
	&show_cold_restore_spaces();
	print p;
    } elsif ($In_Transient) {
	&show_restore_logs();
    } elsif (!$In_Offline) {
	&show_restore_server();
	print p;
	&show_restore_logs();
	print p;
	&show_restore_spaces();
	print p;
    }
    if ($Major_Version != 7 || $Minor_Version >= 30) {
	&show_restart();
    }
}

sub show_restore {
    if ($Major_Version == 8) {
	&show_restore_8();
    } else {
	&show_restore_79();
    }
}

sub do_verify_server {
    my $phys = param('physical');
    if ($phys eq "on") {
	$phys = "-p";
    }

    my $cmd = "";
    if ($Major_Version == 8) {
	my $level = param('level');
	
	$level = substr($level, 0, 1);

        my $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }

        my $time = param('time');
        if ($time ne "") {
	    $time = qq(-t "$time");
        }

	$cmd = "onbar -v $phys $session -L $level $time";
    } else {
	$cmd = "onbar -v -w $phys";
    }
    
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::VERIFY_SERVER_MSG, "onbar.pl", "activity");
}

sub do_verify_spaces {

    my $cmd = "";

    my $spaces = param('dbspaces');
    
    my $file = param('file');
    if ($file eq "on") {
	$spaces = "-f $spaces";
    }

    if ($Major_Version == 8) {
	my $level = param('level');
	$level = substr($level, 0, 1);

        my $session = param('session');
        if ($session ne "") {
	    $session = qq(-q "$session");
        }
        my $time = param('time');
        if ($time ne "") {
	    $time = qq(-t "$time");
        }
        $cmd = "onbar -v -p $session $time -L $level $spaces";
    } else {
	$cmd = "onbar -v $spaces";
    }
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::VERIFY_SPACES_MSG, "onbar.pl", "activity");

}

sub show_verify_9_server {
    print &start_dialog($onbar::VERIFY_SERVER, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::PHYSICAL),
	     td( checkbox(-name=>'physical', -checked=>0,
			  -value=>"on", -label=>"")));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::VERIFY_SERVER),
	  &std_hiddens(),
	  &action("all"))),

    end_form;

    print &end_dialog();
}

sub show_verify_8_server {
    print &start_dialog($onbar::VERIFY_SERVER, "", 1);

    print start_form;

    
    print Tr(td({-align=>'RIGHT'}, $onbar::PHYSICAL),
	     td( checkbox(-name=>'physical', -checked=>0, 
			  -value=>"on", -label=>"")));

    print Tr(td({-align=>'RIGHT'}, 
		$onbar::LEVEL),
	     td({-colspan=>3}, 
		popup_menu(-name=>'level', -values=>[@backup_levels])));
    
    print Tr(td({-align=>'RIGHT'}, $onbar::POINT_IN_TIME),
	     td({-colspan=>3}, textfield('time', "", 30)));

    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::VERIFY_SERVER),
	  &std_hiddens(),
	  &action("all"))),

    end_form;

    print &end_dialog();
}

sub show_verify_9_spaces {
    print &start_dialog($onbar::VERIFY_SPACES, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::DBSPACES),
	     td(textfield('dbspaces', "", 40)),
	     td({-colspan=>2}, checkbox(-name=>'file', -checked=>0,
					-value=>"on", -label=>$onbar::FILE)));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::VERIFY_SPACES),
	  &std_hiddens(),
	  &action("spaces"))),

    end_form;

    print &end_dialog();
}

sub show_verify_8_spaces {

    print &start_dialog($onbar::VERIFY_SPACES, "", 1);

    print start_form;

    print Tr(td({-align=>'RIGHT'}, $onbar::LEVEL),
	     td({-colspan=>3}, 
		popup_menu(-name=>'level', -values=>[$onbar::LEVEL0,$onbar::LEVEL1,$onbar::LEVEL2])));
    
    print Tr(td({-align=>'RIGHT'}, $onbar::DBSPACES_DBSLICES),
	     td(textfield('dbspaces', "", 40)),
	     td({-colspan=>2}, checkbox(-name=>'file', -checked=>0, -value=>"on", -label=>$onbar::FILE)));
    
    print Tr(td({-align=>'RIGHT'}, $onbar::POINT_IN_TIME),
	     td({-colspan=>3}, textfield('time', "", 30)));

    print Tr(td({-align=>'RIGHT'}, $onbar::SESSION),
	     td({-colspan=>3}, textfield('session', "", 30)));

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($onbar::BACKUP_SPACES),
	  &std_hiddens(),
	  &action("spaces"))),

    end_form;

    print &end_dialog();
}

sub show_verify {
    if ($Major_Version == 8) {
	&show_verify_8_server();
	print p;
	&show_verify_8_spaces();
    } else {
	&show_verify_9_server();
	print p;
	&show_verify_9_spaces();
    }
}

sub show_activity_detail {
    my $onstat = &onstat("-g bus", 3);
    my $session = param('session');
    my @rows = &extract($onstat, $session, "Session");
    &cvt_in(@rows);
    print &start_section(sprintf($onbar::DETAIL_SECTION, $session));
    print &start_list($onbar::ITEM=>'LEFT',
		      $onbar::OPERATION=>'LEFT',
		      $onbar::STATUS=>'LEFT');
    my $i = 0;
    for ($i = 0; $i < @rows; $i++) {
	next if ($rows[$i] eq "\n");
	my ($item, $remainder) = split(' ', $rows[$i], 2); # cvt called
	my ($op, $status) = split(',', $remainder);
	print &list_row(td($item),
			td($op),
			td($status));
    }
    print &end_list($onbar::NO_DETAIL);

    print p;
    print  table({-width=>'100%'},
		 Tr(td( start_form, submit_button($onbar::SUSPEND_BUTTON), &std_hiddens,
		       hidden("session", $session), &action("suspend"), end_form),
		    td( start_form, submit_button($onbar::RESUME_BUTTON), &std_hiddens,
		       hidden("session", $session), &action("resume"), end_form),
		    td( start_form, submit_button($onbar::STOP_BUTTON), &std_hiddens,
		       hidden("session", $session), &action("stop"), end_form),
		    ));

    print &end_section();
}

sub do_suspend_activity {
    my $session = param('session');
    my $cmd = qq(onbar off "$session");
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::SUSPEND_MSG, "onbar.pl");
    close($onbar);
}

sub do_resume_activity {
    my $session = param('session');
    my $cmd = qq(onbar on "$session");
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::RESUME_MSG, "onbar.pl");
    close($onbar);
}

sub do_stop_activity {
    my $session = param('session');
    my $cmd = qq(onbar -d "$session");
    my $onbar = &run_bg($cmd);
    &show_output($cmd, $onbar, $onbar::STOP_MSG, "onbar.pl");
    close($onbar);
}

sub show_activity {
    if ($Major_Version == 8) {
    my $onstat = &onstat("-g bus", 3);
    my @rows = &extract($onstat, "-------------------------");
    &cvt_in(@rows);
    my @sessions = &match(0, "Session", @rows);
    print &start_section($onbar::ACTIVITY_SECTION);
    print &start_list($onbar::SESS=>'LEFT',
		      $onbar::STATE=>'LEFT',
		      $onbar::ERROR=>'LEFT');
    my $i = 0;
    for ($i = 0; $i < @sessions; $i++) {
	my ($sessiontag, $session, $remainder) = split('\"', $sessions[$i]); # cvt called
	my ($statetag, $state, $errortag, $error) = split(' ', $remainder); # cvt called
	&cvt_out($session, $state, $error);
	print &list_row(td(a({-href=>&std_href("onbar.pl", "&action=detail&session=$session")}, $session)),
			td($state),
			td($error));
    }

    print &end_list($onbar::NO_SESSIONS);
    print &end_section();

    } else {
	&show_baract_log(20);
    }
}

sub ask_line_count {
    if (param('lines') eq "") {
        param(-name => 'lines', -value => 20);
    }
    my $lines = param('lines');
    my $logfile = "";
    my $onconfigvar = "BAR_ACT_LOG";
    $logfile = &get_oncfgvar($onconfigvar);
    print &start_section(sprintf($onbar::ASK_SECTION, $onconfigvar), $logfile);

    print start_form, 
    Tr(td({-align=>'right'}, $onbar::HOW_MANY),
       td({-align=>'left', -colspan=>3}, 
	  textfield(-name=>'lines', -size=>16), submit_button($onbar::SHOW_BUTTON))), 
    &std_hiddens(), end_form;
    print UI::end_section;
}


sub show_baract_log {
    my ($lines) = $_[0];
    my $log = &get_oncfgvar("BAR_ACT_LOG");
    my $line   = "";

    print &start_section($onbar::BAR_ACT_SECTION);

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
    print &start_list($onbar::PROCESS => 'LEFT',
		      $onbar::PID => 'LEFT',
		      $onbar::DATE => 'LEFT',
		      $onbar::TIME => 'LEFT',
		      $onbar::MESSAGE => 'LEFT');
    foreach $line (@lines) {
        &cvt_in($line);
        my ($date, $time, $pid, $ppid, $process, $message) = split(" ", $line, 6); # cvt called
        $date    = "&nbsp;" if $date    eq "";
        $time    = "&nbsp;" if $time    eq "";
        $pid     = "&nbsp;" if $pid     eq "";
        $ppid    = "&nbsp;" if $ppid    eq "";
        $process = "&nbsp;" if $process eq "";
        $message = "&nbsp;" if $message eq "";

        if ($date =~ m/-\d/) {
            my $dirseparator = "/";
            if (&is_NT) {
                $dirseparator = "\\\\";
            }
	    
            my @pathelems  = split($dirseparator, $process);
            if (@pathelems == 1) {
                $message = "$process $message";
                $process = $UI::NBSP;
            } else {
                $process = $pathelems[$#pathelems];
            }
            &cvt_out($date, $time, $pid, $ppid, $process, $message);
            print &list_row(td($process),
                td($pid),
                td($date),
                td($time),
                td($message));
        } else {
            $message = $line;
            $message = "&nbsp;" if $message eq "\n";
            $message = "&nbsp;" if $message =~ m/^\s+$/;;
            &cvt_out($message);
            print &list_row(td({-colspan=>4}, $UI::NBSP),
                td($message));
        }
    }
    print &end_list($onbar::NO_ENTRIES);
    print &end_section;
}

sub show_bar_log {
    &ask_line_count();
    my $lines = param('lines');
    &show_baract_log($lines);
}

sub edit_script {
    my @script = ();
    
    print &start_section($onbar::SCRIPT_SECTION);
    my $onbar = $ENV{INFORMIXDIR} . $ONBAR_SCRIPT;
    open(SCRIPT, $onbar) or whinge("$onbar: $!");
    @script = <SCRIPT>;
    
    print start_form, Tr(td(textarea(-name=>'script',
				     -default=>join("",@script),
				     -rows=>20,
				     -columns=>80))),
    Tr(td(hr)),
    Tr(td({-align=>'CENTER'},
		&submit_button($onbar::SAVE_BUTTON),
		&std_hiddens(), 
	      	&action('save'),
		&replicate_check())),
    end_form(),
    &end_section;
}

sub do_save_script {
    my $onbar = $ENV{INFORMIXDIR} . $ONBAR_SCRIPT;
    &save_file("script", $onbar, 0755);
}

sub show_script {
    if ($Major_Version != 7 || $Minor_Version > 24) {
	print &start_section($onbar::SCRIPT_SECTION);
	my $onbar = $ENV{INFORMIXDIR} . $ONBAR_SCRIPT;
	open(SCRIPT, $onbar) or whinge("$onbar: $!");
	print &start_output();
	while (<SCRIPT>) {
	    print $_;
	}
	print &end_output();
	print Tr(td({-colspan=>4}, &std_button('edit', $onbar::EDIT_BUTTON)));
	print &end_section(0);
    } else {
	print &wrong_version();
    }
}

sub show_ism {
    print &start_section($onbar::ISM_SECTION);
    my $onstat = &onstat("-g bus_sm", 2);
    print &start_output();
    while (<$onstat>) {
	print $_;
    }
    print &end_output();
    print &end_section(1);
}

sub activity {
    my $action = param('action');
    if ($Major_Version == 8) {
	if ($In_Microkernel || &shm_ok) {
	    if ($action eq "suspend") {
		&do_suspend_activity();
	    } elsif ($action eq "resume") {
		&do_resume_activity();
	    } elsif ($action eq "stop") {
		&do_stop_activity();
	    } elsif ($action eq "detail") {
		&show_activity_detail();
	    } else {
		&show_activity();
	    }
	}
    } else {
	&show_activity();
    }
}

sub backup {
    my $action = param('action');
    if ($action eq "all") {
	&do_backup_server();
    } elsif ($action eq "logs") {
	&do_backup_logs();
    } elsif ($action eq "spaces") {
	&do_backup_spaces();
    } elsif ($action eq "fake") {
	&do_fake_backup();
    } elsif ($action eq "salvage") {
	&do_salvage_logs();
    } else {
	&show_backup();
    }
}

sub restore {
    my $action = param('action');
    if ($action eq "all") {
	&do_restore_server();
    } elsif ($action eq "call") {
	&do_cold_restore_server();
    } elsif ($action eq "logs") {
	&do_restore_logs();
    } elsif ($action eq "clogs") {
	&do_cold_restore_logs();
    } elsif ($action eq "spaces") {
	&do_restore_spaces();
    } elsif ($action eq "cspaces") {
	&do_cold_restore_spaces();
    } elsif ($action eq "restart") {
	&do_restore_restart();
    } else {
	&show_restore();
    }
}

sub verify {
    # only show dialogs for 8.30 & 9.20

    if (($Major_Version != 7) && 
	($Major_Version != 8 || $Minor_Version >= 30)) {
	my $action = param('action');
	
	if ($action eq "all") {
	    &do_verify_server();
	} elsif ($action eq "spaces") {
	    &do_verify_spaces();
	} else {
	    &show_verify();
	}
    } else {
	print &wrong_version();
    }
}

sub script {
    my $action = param('action');
    if ($action eq "edit") {
	&edit_script();
    } elsif ($action eq "save") {
	&do_save_script();
	&show_script();
    } else {
	&show_script();
    }
}

sub ism {
    if ($Major_Version == 8) {
	if ($In_Microkernel || &shm_ok) {
	    &show_ism();
	}
    } else {
	print &wrong_version;
    }
}

sub main {

    my $no_magic = 0; # by default, magic
    my $submenu = param('sub');
    my $help = "onbar";
    if (defined $submenu) {
	$help = "onbar_$submenu";
    }

    if (&is_NT()) {
        $ONBAR_SCRIPT = "/bin/onbar.bat";
    }

    &print_normal_start($onbar::TITLE, "onbar.pl");

    if (&ifmx_ok) {
	
	if ($Submenu eq "backup") {
	    $no_magic = 1;
	    &backup();
	} elsif ($Submenu eq "restore") {
	    $no_magic = 1;
	    &restore();
	} elsif ($Submenu eq "verify") {
	    $no_magic = 1;
	    &verify();
	} elsif ($Submenu eq "activity") {
	    &activity();
	} elsif ($Submenu eq "log") {
	    $no_magic = 1;
	    &show_bar_log();
	} elsif ($Submenu eq "script") {
	    &script();
	} elsif ($Submenu eq "ism") {
	    &ism();
	}
	
    }
    
    &print_normal_end($no_magic);
};
