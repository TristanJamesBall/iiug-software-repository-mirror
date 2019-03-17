#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::xps;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

&main();

1;

sub get_coserver_status {
    my @coservers = ();
    my $line = "";
    my $id   = "";
    my $node = "";

    open(XCTL, "xctl onstat - |") or croak(sprintf($xps::CANT_OPEN_XCTL, $!));
    
    # First line is from xctl, and has id= and node= info.
    # Second line is blank.
    # Third line is onstat -.
    # Then blank again.
    # Then repeat.
    # We'll use $i to remember which line in sequence we're on
    while ($line = <XCTL>) {
	my @ary = ();

	&cvt_in($line);

	if ($line =~ m/onstat -/) {

	    # First line of sequence
	    $line =~ m/^.*id=         # Skip over everything through 'id=' (cvt called)
		(\d+)                 # remember the next digit string (up to whitespace) (cvt called)
	        \s+node=              # skip over whitespace, 'node=' (cvt called)
   	        (\w+)                 # remember the next alphanumeric string (cvt called)
		.*$                   # munch rest of line (cvt called)
		/x;                   # cvt called
 	    $id   = $1;               # this is what came after id=
	    $node = $2;               # this is what came after node=

	} elsif ($line =~ m/$xps::SHM_NOT_INIT/) {
	    # the server is offline.
	    my $coserver = join("--", $id, $node, $Cmd::Version, $Cmd::OFFLINE_MODE, "", "", ""); #cvt called
	    &cvt_out($coserver);
	    push(@coservers, $coserver);
	
	} elsif ($line =~ m/^Informix/) {

	    # third line of sequence;
	    # get mode out of onstat
	    my $coserver = join("--", $id, $node, split("--", $line)); #cvt called
	    &cvt_out($coserver);
	    push(@coservers, $coserver);
	    
	}
    }
    return @coservers;
}

sub get_cogroups {
    my @cogroups = ();
    my $dbaccess = &sysmaster("select name from syscogroups");
    my $i = 0;
    while (<$dbaccess>) {
	if ($i > 2) {
	    my ($name) = split(' ');
	    if (defined $name) {
		push(@cogroups, $name);
	    }
	}
	$i++;
    }

    return @cogroups;
}

sub get_dbslices {
    my @dbslices = ();
    my $dbaccess = &sysmaster("select name from sysdbslices");
    my $i = 0;
    while (<$dbaccess>) {
	if ($i > 2) {
	    my ($name, $stuff) = split(' ');
	    if (defined $name) {
		push(@dbslices, $name);
	    }
	}
	$i++;
    }

    return @dbslices;
}

sub get_logstreams {
    my @logstreams = ();
    my $onutil = &onutil("info cogroup cogroup_all;");
    my @rows = <$onutil>;
    &cvt_in(@rows);
    my @coservers = &match(0, "^coserver_id:", @rows);
    my @log_free = &match(0, "^log_free:", @rows);
    my @log_used = &match(0, "^log_used:", @rows);

    my $i = 0;
    for ($i = 0; $i < @coservers; $i++) {
	my $logstream = join("|", $coservers[$i], $log_free[$i], $log_used[$i]);
	$logstream =~ s/\|[^:]*:[ ]*/|/g;
	$logstream =~ s/[^:]*:[ ]*//;
	push(@logstreams, $logstream);
    }

    return @logstreams;

}

sub get_sessions {
    my @sessions = ();
    my $onutil = &onutil("info session cogroup_all;");
    my @rows = <$onutil>;
    &cvt_in(@rows);
    my @sessionid = &match(0, "^Session:", @rows);
    my @name = &match(0, "^name:", @rows);
    my @host = &match(0, "^hostname:", @rows);
    my @tty = &match(0, "^tty:", @rows);
    my @status = &match(0, "^status:", @rows);
    my @activity = &match(0, "^activity:", @rows);
    my @mem_used = &match(0, "^mem_used:", @rows);
    my @conn_time = &match(0, "^conn_time:", @rows);
    my $i = 0;
    for ($i = 0; $i < @sessionid; $i++) {
	my $session = join("|",
			     $sessionid[$i],
			     $name[$i],
			     $host[$i],
			     $tty[$i],
			     $status[$i],
			     $activity[$i],
			     $mem_used[$i],
			     $conn_time[$i]);
	$session =~ s/\|[^:]*:[ ]*/|/g;
	$session =~ s/[^:]*:[ ]*//;

	push(@sessions, $session);
    }
    return @sessions;
}

sub get_cogroup_num {
    my ($cgname) = @_;
    my $dbaccess = &sysmaster(qq(select cogroup_num from syscogroups where name = "$cgname";));
    my $i = 0;
    while (<$dbaccess>) {
	if ($i > 2) {
	    my ($cogroup_num) = split(' ');
	    if (defined $cogroup_num) {
		return $cogroup_num;
	    }
	}
	$i++;
    }
    return 0;
}

sub get_coservers_in_cogroup {
    my ($cgname) = @_;
    my @allcoservers = &get_coserver_status();
    my @cgcoservers = ();
    my $cgnum = &get_cogroup_num($cgname);

    my $dbaccess = &sysmaster("select member from syscogroupmembers where cogroup_num = $cgnum");
    my $i = 0;
    while (<$dbaccess>) {
	if ($i > 2) {
	    my ($member) = split(' ');
	    if ($member ne "") {
		push(@cgcoservers, match(0, $member, @allcoservers));
	    }
	}
	$i++;
    }
    return @cgcoservers;
}
    
sub show_cogroup_details {
    my $cgname = param('cgname');
    my $cgnum = param('cgnum');

    print &start_section(sprintf($xps::COGROUP_DETAILS, $cgname));
    my @cgcoservers = &get_coservers_in_cogroup($cgname);

    &show_coservers(@cgcoservers);

    if ($cgname ne 'cogroup_all') {
	print p,
	table({-width=>'100%'},
	      Tr(
		 td(start_form, submit_button('drop', sprintf($xps::DROP_COGROUP_BUTTON, $cgname)), &action('drop'), &std_hiddens, hidden("cgname", $cgname), end_form),
		 ));
	print &end_section();
    }
}
    
sub do_drop_cogroup {
    my $cgname = param('cgname');
    my $cmd = "drop cogroup $cgname;";
    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "xps.pl");
}

sub show_cogroups {
    print &start_section($xps::COGROUPS);
    print &start_list($xps::COGROUP => "LEFT",
		      $xps::COGROUP_NUM => "RIGHT",
		      $xps::NUM_COSERVERS => "RIGHT");
    my $dbaccess = &sysmaster("select cogroup_num, name, nmembers from syscogroups");
    my $i = 0;
    while (<$dbaccess>) {
	if ($i > 2) {
	    my ($cogroup_num, $name, $nmembers) = split(' ');
	    if (defined $cogroup_num) {
		print &list_row(
			 td(a({-href=>&std_href("xps.pl",
						"&action=details&cgname=$name&cgnum=$cogroup_num")}, $name)),
			 td({-align=>"RIGHT"}, $cogroup_num),
			 td({-align=>"RIGHT"}, $nmembers)
			 );
	    }
	}
	$i++;
    }
    my $err = ($In_Quiescent != 1) ? $xps::NO_COGROUPS : $xps::NO_COGROUPS_Q;
    print &end_list($err);
    print p,
    table({-width=>'100%'},
	  Tr(td(&std_button('add', $xps::ADD_COGROUP_BUTTON)),
	     ));
    print &end_section();

}		     

sub do_add_cogroup {
    my @coservers = param('coservers');
    my $coserverlist = join(",", @coservers);
    my $cgname = param('cogroup');
    my $cmd = "create cogroup $cgname from $coserverlist;";
    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "xps.pl");
}

sub add_cogroup_dialog {
    print &start_dialog($xps::ADD_COGROUP);
    my @coservers = &get_coservers();
    my @coservernames = ();
    my $i = 0;
    for ($i = 0; $i < @coservers; $i++) {
	push(@coservernames, join(".", $Env, $i + 1));
    }
    
    print start_form,
    Tr(td({-align=>'RIGHT'},
	  $xps::ADD_NAME),
       td({-colspan=>3}, textfield('cogroup', "", 32))),
    Tr(td({-align=>'RIGHT'},
	  $xps::ADD_COSERVERS),
       td({-colspan=>3}, checkbox_group(-name=>'coservers',
					-value=>[@coservernames],
					-cols=>2))),
    
    Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, -align=>'CENTER'},
       submit_button($xps::ADD_COGROUP),
       &std_hiddens(),
       &action("doadd"))),
    end_form;
       
    print &end_dialog();

}

sub show_dbslice_details {
    my $dbslice_name = param('slname');
    my $dbslice_num = param('slnum');

    print &start_section(sprintf($xps::DBSLICE_DETAILS, $dbslice_name));
    print &start_list($xps::DBSPACE =>"LEFT",
		      $xps::NUMBER => "RIGHT",
		      $xps::COSERVER => "RIGHT",
		      $xps::ORDINAL => "RIGHT");

    
    my $dbaccess = &sysmaster("select name, dbsnum, current_cosvr, dbslice_ordinal from syscmdbspaces where dbslice_num = $dbslice_num and fchunk != -1");
    my $i = 0;
    while (<$dbaccess>) {
	if ($i > 2) {
	    my ($spname, $spnum, $cur_csvr, $ordinal) = split(' ');
	    if ($spnum ne "") {
		print &list_row(
			 td(a({-href=>&csvr_href("storage.pl", $cur_csvr,
						"&sub=spaces&action=details&dbsnum=$spnum")}, $spname)),
			 td({-align=>"RIGHT"}, $spnum),
			 td({-align=>"RIGHT"}, $cur_csvr),
			 td({-align=>"RIGHT"}, $ordinal)
			 );
	    }
	}
	$i++;
    }
    print &end_list($xps::NO_DBSPACES);

    my @buttons = ();
    if ($Minor_Version >= 30) {
        push(@buttons, td(start_form, submit_button('alter', sprintf($xps::ALTER_DBSLICE_BUTTON, $dbslice_name)), &action('alter'), &std_hiddens, hidden("slname", $dbslice_name), hidden("slnum", $dbslice_num), end_form));
    }
    push(@buttons, td(start_form, submit_button('drop', sprintf($xps::DROP_DBSLICE_BUTTON, $dbslice_name)), &action('drop'), &std_hiddens, hidden("slname", $dbslice_name), end_form));

    print p, table({-width=>'100%'}, Tr(@buttons));
    print &end_section();
}

sub do_drop_dbslice {
    my $slname = param('slname');
    my $cmd = "drop dbslice $slname;";
    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "xps.pl");
}

sub do_alter_dbslice {
    my $cgname = param('cogroup');
    my $slname = param('dbslice');
    my $slnum = param('slnum');

    my $path = param('chunk');
    my $size = param('size');
    my $offset = param('coffset');
    my $units = param('card');

    my $mpath = param('mchunk');

    if ($mpath ne "") {
	$mpath = "mirror \"$mpath\"";
	my $moffset = param('moffset');
	if ($moffset ne "") {
	    $mpath = $mpath . " offset $moffset";
	}
    }
    my $cmd = qq(alter dbslice $slname add dbspace from cogroup $cgname chunk \"$path\" offset $offset size $size $units $mpath;);
    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "xps.pl", "dbslices", "&action=details&slname=$slname&slnum=$slnum");
}
    
sub alter_dbslice_dialog {
    print &start_dialog($xps::ALTER_DBSLICE);
    my $dbslice_name = param('slname');
    my $dbslice_num = param('slnum');

    print start_form,
    Tr(td({-align=>'RIGHT'}, $xps::ADD_NAME),
       td({-colspan=>3}, $dbslice_name)),

    Tr(td({-colspan=>4},i($xps::ADD_PRIMARY))),
    
    Tr(td({-align=>'RIGHT'}, $xps::ADD_PATH), 
       td(textfield('chunk', "", 32)),
       td({-align=>'RIGHT'}, $xps::ADD_OFFSET), 
       td(textfield('coffset', "", 8)));

    print Tr,
    td({-align=>'RIGHT'}, $xps::ADD_SIZE), 
    td(textfield('size', "", 8),
       popup_menu(-name=>'card', 
		  -values=>['KBytes', 'MBytes', 'GBytes'], 
		  -default=>'KBytes')),
    
    td({-align=>'RIGHT'}, $xps::COGROUP_LABEL);
    
    if ($In_Online) {
	my @cogroups = get_cogroups();
	push(@cogroups, get_coservers());
	print td(popup_menu(-name=>'cogroup', -value=>[@cogroups]));
    } else {
	print td(textfield(-name=>'cogroup', "", 12));
    }
    print &end_tr;

    print Tr(td({-colspan=>4},i($xps::ADD_MIRROR))),
    
    Tr(td({-align=>'RIGHT'}, $xps::ADD_PATH), 
       td(textfield('mchunk', "", 32)),
       td({-align=>'RIGHT'}, $xps::ADD_OFFSET), 
       td(textfield('moffset', "", 8)));
    
    print Tr(td({-colspan=>4}, hr)),

    Tr(td({-colspan=>4, -align=>'CENTER'},
#	  submit_button(-name=>'button', -value=>$xps::ADD_PREVIEW),
#	  &std_hiddens(), &action("alter"),
	  submit_button(-name=>'button', -value=>$xps::ALTER_DBSLICE),
	  &std_hiddens(), hidden("dbslice", $dbslice_name), 
	  hidden("slnum", $dbslice_num),
	  &action("alter"))),
    
    end_form;
    
    print &end_dialog();
}

sub show_dbslices {
    print &start_section($xps::DBSLICES);
    print &start_list($xps::DBSLICE => "LEFT",
			  $xps::DBSLICE_NUM => "RIGHT",
			  $xps::NUM_DBSPACES => "RIGHT",
			  $xps::IS_ROOT => "CENTER",
			  $xps::IS_MIRRORED => "CENTER",
			  $xps::IS_TEMP => "CENTER");
    my $dbaccess = &sysmaster("select dbslice_num, name, ndbspaces, is_rootslice, is_mirrored,  is_temp from sysdbslices");
    my $i = 0;
    while (<$dbaccess>) {
	if ($i > 2) {
	    my ($dbslice_num, $name, $ndbspaces, $is_root, $is_mirrored, $is_temp) = split(' ');
	    if ($is_root == 0) {$is_root = $UI::NO;} else {$is_root = $UI::YES;}
	    if ($is_mirrored == 0) {$is_mirrored = $UI::NO;} else {$is_mirrored = $UI::YES;}
	    if ($is_temp == 0) {$is_temp = $UI::NO;} else {$is_temp = $UI::YES;}

	    if ($dbslice_num ne "") {
		print &list_row(
			 td(a({-href=>&std_href("xps.pl",
						"&action=details&slname=$name&slnum=$dbslice_num")}, $name)),
			 td({-align=>"RIGHT"}, $dbslice_num),
			 td({-align=>"RIGHT"}, $ndbspaces),
			 td({-align=>"CENTER"}, $is_root),
			 td({-align=>"CENTER"}, $is_mirrored),
			 td({-align=>"CENTER"}, $is_temp)
			 );
	    }
	}
	$i++;
    }
    my $err = ($In_Quiescent != 1) ? $xps::NO_DBSLICES : $xps::NO_DBSLICES_Q;
    print &end_list($err);
    print p,
    table({-width=>'100%'},
	  Tr(td(&std_button('add', $xps::ADD_DBSLICE_BUTTON)),
	     ));
    print &end_section();
}

# show the add dbslice dialog
sub add_dbslice_dialog {
    print &start_dialog($xps::ADD_DBSLICE);
    print start_form,
    Tr(td({-align=>'RIGHT'},
	  $xps::ADD_NAME),
       td(textfield('dbslice', "", 32)),
       td({-align=>'RIGHT'}, 
	  $xps::ADD_TEMP),
       td(checkbox('temp', 0, "on", ""))),


    Tr(td({-colspan=>4},i($xps::ADD_PRIMARY))),
    
    Tr(td({-align=>'RIGHT'}, $xps::ADD_PATH), 
       td(textfield('chunk', "", 32)),
       td({-align=>'RIGHT'}, $xps::ADD_OFFSET), 
       td(textfield('coffset', "", 8)));

    print Tr,
    td({-align=>'RIGHT'}, $xps::ADD_SIZE), 
    td(textfield('size', "", 8),
       popup_menu(-name=>'card', 
		  -values=>['KBytes', 'MBytes', 'GBytes'], 
		  -default=>'KBytes')),
    td({-align=>'RIGHT'}, $xps::COGROUP_LABEL);
    
    if ($In_Online) {
	my @cogroups = get_cogroups();
	print td(popup_menu(-name=>'cogroup', -value=>[@cogroups]));
    } else {
	print td(textfield(-name=>'cogroup', "", 12));
    }
    print &end_tr;

    print Tr(td({-colspan=>4},i($xps::ADD_MIRROR))),
    
    Tr(td({-align=>'RIGHT'}, $xps::ADD_PATH), 
       td(textfield('mchunk', "", 32)),
       td({-align=>'RIGHT'}, $xps::ADD_OFFSET), 
       td(textfield('moffset', "", 8)));
    
    print Tr(td({-colspan=>4}, hr)),

    Tr(td({-colspan=>4, -align=>'CENTER'},
	  submit_button(-name=>'button', -value=>$xps::ADD_PREVIEW),
	  &std_hiddens(), &action("add"),
	  submit_button(-name=>'button', -value=>$xps::ADD_DBSLICE),
	  &std_hiddens(), &action("add"))),
    
    end_form;
    
    print &end_dialog();
}

sub split_path {
    my ($path) = @_;
    my @chars = split(/ */, $path);
    my $i = 0;
    my @wordchars = ();
    my @pathary = ();
    my $paren = ')';
    for ($i = 0; $i < @chars; $i++) {
	if ($chars[$i] eq '%') {
	    my $word = join("", @wordchars);
	    if ($word ne "") {
		push(@pathary, $word);
	    }
	    @wordchars = ();
	    $i++;
	    if ($chars[$i] eq 'c') {
		push(@pathary, "%c");
	    } elsif ($chars[$i] eq 'n') {
		push(@pathary, "%n");
	    } elsif ($chars[$i] eq 'o') {
		push(@pathary, "%o");
	    } elsif ($chars[$i] eq 'r') {
		while ($chars[$i] ne $paren && $i < @chars) {
		    $i++;
		}
		push(@pathary, "%r");
	    }
	} else {
	    push(@wordchars, $chars[$i]);
	}
    }
    my $word = join("", @wordchars);
    if ($word ne "") {
	push(@pathary, $word);
    }
    return @pathary;
}

sub get_range {
    my ($path) = @_;
    my @range = (0,0);
    if ($path =~ m/%r/) {
	$path =~ s/.*\(//;
	$path =~ s/\).*//;
	@range = split("[..]", $path);
	my $i = @range;
	my @tmprange = ($range[0], $range[2]);
	@range = @tmprange;
    }
    return @range;
}

# Show the set of derived dbspaces and the associated chunks needed
sub do_dbspace_preview {
    if ($In_Online) {
	my $cgname = param('cogroup');
	my $slname = param('dbslice');
	my $temp = param('temp');
	my $chunk = param('chunk');
	my $size = param('size');
	my $offset = param('coffset');
	my $mchunk = param('mchunk');

	print &start_section(sprintf($xps::DBSPACE_PREVIEW, $slname));
	print &start_list($xps::COSERVER => 'LEFT',
			  $xps::DBSPACE => 'LEFT',
			  $xps::CHUNK => 'LEFT',
			  $xps::MIRROR => 'LEFT');
	my $i = 0;
	my $ord = 0;
	
	my @coservers = &get_coservers_in_cogroup($cgname);
	if ($chunk =~ m/%/) {
	    my ($coserver, $node, $stuff) = split("--", $coservers[$i]); 
	    my @pathary = &split_path($chunk);
	    my @mpathary = &split_path($mchunk);

	    my ($low, $high) = &get_range($chunk);
	    my ($mlow, $mhigh) = &get_range($mchunk);

	    for ($i = 0; $i < @coservers; $i++) {
		my $csvr = join(".", $Env,$i + 1);
		my $r = $low;
		for ($r = $low; $r < $high+1; $r++) {
		    $ord++;
		    my $dpath = "";
		    my $word = 0;
		    for ($word = 0; $word < @pathary; $word++) {
			if ($pathary[$word] eq "%c") {
			    $dpath = $dpath . ($i + 1);
			} elsif ($pathary[$word] eq "%n") {
			    $dpath = $dpath . $node;
			} elsif ($pathary[$word] eq "%o") {
			    $dpath = $dpath . $ord;
			} elsif ($pathary[$word] eq "%r") {
			    $dpath = $dpath . $r;
			} else {
			    $dpath = $dpath . $pathary[$word];
			}
		    }
		    
		    my $mpath = "&nbsp;";
		    if ($mchunk ne "") {
			for ($word = 0; $word < @mpathary; $word++) {
			    if ($mpathary[$word] eq "%c") {
				$mpath = $mpath . ($i + 1);
			    } elsif ($mpathary[$word] eq "%n") {
				$mpath = $mpath . $node;
			    } elsif ($mpathary[$word] eq "%o") {
				$mpath = $mpath . $ord;
			    } elsif ($mpathary[$word] eq "%r") {
				my $mr = ($mlow + $r - $low);
				$mpath = $mpath . $mr;
			    } else {
				$mpath = $mpath . $mpathary[$word];
			    }
			}
		    }
		    my $dbspace = join(".", $slname, $ord);
		    print &list_row(td($csvr),
				    td($dbspace),
				    td($dpath),
				    td($mpath));
		    
		}
	    }
	}
	else {
	    for ($i = 0; $i < @coservers; $i++, $ord++) {
		my $csvr = join(".", $Env,$i + 1);
		my $dbspace = join(".", $slname, $ord+1);
		if ($mchunk eq "") {
		    $mchunk = "&nbsp;";
		}
		print &list_row(td($csvr),
				td($dbspace),
				td($chunk),
				td($mchunk));
	    }
	}
	print &end_list($xps::NO_DBSPACES);
	print &end_section();
    } else {
	print $xps::PREVIEW_NOT_AVAILABLE;
    }
}

# run the onutil command to add the dbslice
sub do_add_dbslice {
    my $cgname = param('cogroup');
    my $slname = param('dbslice');
    my $temp = param('temp');
    if ($temp eq "on") {
	$temp = "temp";
    } else {
	$temp = "";
    }
    my $path = param('chunk');
    my $size = param('size');
    my $offset = param('coffset');
    my $units = param('card');

    my $mpath = param('mchunk');

    if ($mpath ne "") {
	$mpath = "mirror \"$mpath\"";
	my $moffset = param('moffset');
	if ($moffset ne "") {
	    $mpath = $mpath . " offset $moffset";
	}
    }
    my $cmd = qq(create $temp dbslice $slname from cogroup $cgname chunk \"$path\" offset $offset size $size $units $mpath;);
    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "xps.pl");
}

# show the set of logslices already defined in the server
sub show_logslices {
    print &start_section($xps::LOGSLICES);
    print &start_list($xps::LOGSLICE => "LEFT",
		      $xps::LOGSLICE_NUM => "RIGHT",
		      $xps::DBSLICE_NUM => "RIGHT");

    my $dbaccess = &sysmaster("select name, logslice_num, dbslice_num from syslogslices");
    my $i = 0;
    my $line = "";
    while ($line = <$dbaccess>) {
	if ($i > 2) {
	    &cvt_in($line);
	    my ($name, $logslice_num, $dbslice_num) = split(' ', $line);
	    &cvt_out($name, $logslice_num, $dbslice_num);
	    if ($logslice_num ne "") {
		print &list_row(
			 td($name),
			 td({-align=>"RIGHT"}, $logslice_num),
			 td({-align=>"RIGHT"}, $dbslice_num)
			 );
	    }
	}
	$i++;
    }
    my $err = ($In_Quiescent != 1) ? $xps::NO_LOGSLICES : $xps::NO_LOGSLICES_Q;
    print &end_list($err);

    print p,
	  Tr(
	     td(&std_button('add', $xps::ADD_LOGSLICE_BUTTON)),
	     td(&std_button('droplogslice', $xps::DROP_LOGSLICE_BUTTON)),
	     td({-colspan=>'2'}, &std_button('addlogfiles', $xps::ADD_LOGFILES_BUTTON))
	     
	    );

    print &end_section();
}

sub show_drop_logslice {
    if ($In_Quiescent) {
        print &start_dialog($xps::DROP_LOGSLICE);
        print start_form;
        print Tr(td({-colspan=>'3', -align=>'RIGHT'}, $xps::NAME),
	         td(textfield("lsname", "", 20))
	        );

        print Tr(td({-colspan=>4}, hr));

        print Tr(td({-colspan=>4, -align=>'CENTER'},
	         submit_button($xps::DROP_LOGSLICE),
	         &std_hiddens(), &action("dodroplogslice")),
          	);

        print end_form;
        print &end_dialog();
    } else {
	print &wrong_mode($Cmd::QUIESCENT_MODE);
    }
}

sub show_add_logfiles {
    if ($In_Quiescent) {
        print &start_dialog($xps::ADD_LOGFILES);
        print start_form;
        print Tr(td({-colspan=>'3', -align=>'RIGHT'}, $xps::NAME),
	         td(textfield("lsname", "", 20))
	        );

        print Tr(td({-colspan=>4}, hr)),
         Tr(td({-colspan=>4, -align=>'CENTER'},
	         submit_button($xps::ADD_LOGFILES),
	         &std_hiddens(), &action("doaddlogfiles")),
          );

        print end_form;
        print &end_dialog();
    } else {
        print &wrong_mode($Cmd::QUIESCENT_MODE);
    }
}


sub do_drop_logslice {
    if ($In_Quiescent) {
        my $logslice = param('lsname');
        my $cmd = "drop logslice $logslice;";

        my $onutil = &onutil($cmd);
        &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "xps.pl", "logslices");
    } else {
	print &wrong_mode($Cmd::QUIESCENT_MODE);
    }

}

sub do_add_logfiles {
    if ($In_Quiescent) {
        my $logslice = param('lsname');
        my $cmd = "alter logslice $logslice add logs;";

        my $onutil = &onutil($cmd);
        &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "xps.pl", "logslices");
    } else {
	print &wrong_mode($Cmd::QUIESCENT_MODE);
    }
}

# show the add logslice dialog
sub add_logslice_dialog {
    if ($In_Quiescent) {
	print &start_dialog($xps::ADD_LOGSLICE);
	print start_form;
	print Tr(td({-align=>'RIGHT'},
		    $xps::ADD_NAME),
		 td({-colspan=>3}, textfield('logslice', "", 32)));
	
	print Tr();
	print td({-align=>'RIGHT'}, $xps::ADD_SIZE), 
	td(textfield('size', "", 8),
	   popup_menu(-name=>'card', 
		      -values=>['KBytes', 'MBytes', 'GBytes'], 
		      -default=>'KBytes'));
	
	print td({-align=>'RIGHT'}, $xps::DBSLICE_LABEL);
	
	print td(textfield('dbslice', "", 10));	
	
	print &end_tr;
	
	print Tr(td({-colspan=>4}, hr)),
	
	Tr(td({-colspan=>4, -align=>'CENTER'},
	      submit_button(-name=>'button', -value=>$xps::ADD_LOGSLICE),
	      &std_hiddens(), &action("add"))),
	
	end_form;
	print &end_dialog();
    } else {
	print &wrong_mode($Cmd::QUIESCENT_MODE);
    }
}

# run the onutil command to add a logslice
sub do_add_logslice {
    my $lsname = param('logslice');
    my $slname = param('dbslice');
    my $size = param('size');
    my $units = param('card');

    my $cmd = "create logical logslice $lsname in dbslice $slname size $size $units;";
    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "xps.pl", "logslices");

}

sub show_coservers {
    my (@coservers) = @_;

    print &start_list($xps::COSERVER => "LEFT",
		      $xps::NODE => "LEFT",
		      $xps::MODE => "CENTER",
		      $xps::UP => "CENTER",
		      $xps::MEMORY => "CENTER"
		      );
    my $i = 0;

    for ($i = 0; $i < @coservers; $i++) {
	
	my ($id, $node, $version, $mode, $up, $mem) = split("--", $coservers[$i]); # i18n safe
	if ($up eq "") {
	    $up = $UI::NBSP;
	}
	if ($mem eq "") {
	    $mem = $UI::NBSP;
	}
	&cvt_out($id, $node, $version, $mode, $up, $mem);
	# Now that we have all info, we can print out
	my $name = $Env;
	$name =~ s/\.\d+$//;
	print &list_row(td(a({-href=>&csvr_href("summary.pl",$id)}, 
		      "$name.$id")),
		 td($node),
		 td({-align=>"CENTER"}, a({-href=>&csvr_href("mode.pl", $id)},$mode)),
		 td({-align=>"CENTER"}, $up),
		 td({-align=>"CENTER"}, $mem)
		 );
    }
    print &end_list($xps::NO_COSERVERS);
}

sub show_coserver {
    print &start_section($xps::COSERVERS);
    my @coservers = &get_coserver_status();
    &show_coservers(@coservers);
    print &end_section();
}

sub show_logstreams {
    my @logstreams = &get_logstreams();
    print &start_section($xps::LOGSTREAMS_SECTION);
    print &start_list($xps::COSERVER=>'LEFT',
		      $xps::LOGSTREAM_STATUS=>'CENTER',
		      $xps::LOGSTREAM_USED=>'RIGHT',
		      $xps::LOGSTREAM_SIZE=>'RIGHT');
    my $i = 0;
    for ($i = 0; $i < @logstreams; $i++) {
	my ($id, $free, $used) = split('\|', $logstreams[$i]);
	my $total = $used + $free;
	my $pused = 0;
	if ($total != 0 && $used != 0) {
	    $pused = int(($used * 100) / $total);
	}
	&cvt_out($id, $pused, $total);
	my $name = $Env;
	$name =~ s/\.\d+$//;
	
	print &list_row(td(a({-href=>&csvr_href("log.pl", $id,  "")},"$name.$id")),
			td({-align=>'CENTER'}, &bar_graph($pused)),
			td({-align=>'RIGHT'}, $pused),
			td({-align=>'RIGHT'}, $total));

    }

    print &end_list($xps::NO_LOGSTREAMS);
    print &end_section();
}

sub show_resources {
    print &start_section($xps::RGM_SECTION);
    my $coserver = $Coserver;
    $Cmd::Coserver = 1;
    my $onstat = &onstat("-g rgm", 1);
    $Cmd::Coserver = $coserver;
    my @lines = &extract($onstat, "RGM", "Wait Queue");

    &cvt_in(@lines);
    my @line0 = split(" ", $lines[2]); #cvt called
    my @line1 = split(" ", $lines[3]); #cvt called
    my @line2 = split(" ", $lines[4]); #cvt called
    my @line3 = split(" ", $lines[5]); #cvt called
    my @line4 = split(" ", $lines[6]); #cvt called
    my @line5 = split(" ", $lines[7]); #cvt called
    
    my ($qwaiting, $qactive) = split(" ", $lines[10]);
    my ($units, $totalmem, $freemem) = split(" ", $lines[13]);
    
    print &field_row($xps::ADM_POLICY, $line0[$#line0],
		     $xps::MAX_QUERIES, $line1[$#line1]);

    print &field_row($xps::MAX_PDQPRIORITY, $line2[$#line2],
		     $xps::COSERVER_MEM, $line3[($#line3) -1 ]);

    print &field_row($xps::NUM_COSERVERS, $line4[$#line4],
		     $xps::TOTAL_MEM, $line5[($#line5) -1 ]);

    print &field_row($xps::WAITING, $qwaiting,
		     $xps::FREE_MEM, $freemem);

    print &field_row($xps::ACTIVE, $qactive),
    &end_section;

    print &start_section($xps::WAITING);
    print &start_list($xps::LEVEL=>'RIGHT',
		      $xps::SESSION=>'LEFT',
		      $xps::PLAN_ID=>'RIGHT',
		      $xps::PDQ_PRIORITY=>'CENTER',
		      $xps::LOCAL_CSVR=>'LEFT',
		      $xps::CANDIDATE=>'CENTER');
    my $i = 0;
    @lines = extract($onstat, "------", "RGM");

    shift @lines;

    for ($i = 0; $i < $qwaiting; $i++) {
	my ($level, $session, $plan, $pdq, $lcsvr, $candidate) = split(" ", $lines[$i]); # cvt called

	# check for missing lcsvr info and shift.
	if (! defined $candidate) {
	    $candidate = $lcsvr;
	    $lcsvr = $UI::NBSP;
	}

	my ($csvr, $lid) = split('\.', $session);

	&cvt_out($level, $session, $plan, $pdq, $lcsvr, $candidate);
	print &list_row(
		 td({-align=>'RIGHT'}, $level),
		 td(a({-href=>&csvr_href("user.pl", $csvr,  "&action=details&lid=$lid&gid=$session")}, $session)),
		 td({-align=>'RIGHT'}, $plan),
		 td({-align=>'CENTER'}, $pdq),
		 td({-align=>'LEFT'}, $lcsvr),
		 td({-align=>'CENTER'}, $candidate),
		 );
    }
    print &end_list($xps::NO_WAITING), &end_section();

    print &start_section($xps::ACTIVE);
    print &start_list($xps::LEVEL=>'RIGHT',
		      $xps::SESSION=>'LEFT',
		      $xps::PLAN_ID=>'RIGHT',
		      $xps::PDQ_PRIORITY=>'CENTER',
		      $xps::MEMORY=>'RIGHT',
		      $xps::NUM_COSERVERS=>'RIGHT',
		      $xps::LOCAL_CSVR=>'LEFT');

    @lines = extract($onstat, "------");

    shift @lines;

    for ($i = 0; $i < $qactive; $i++) {
	my ($level, $session, $plan, $pdq, $mem, $csvrs, $lcsvr) =
	    split(" ", $lines[$i]); # cvt called

	if (! defined $lcsvr) {
	    $lcsvr = $UI::NBSP;
	}
	my ($csvr, $lid) = split('\.', $session);

	&cvt_out($level, $session, $plan, $pdq, $mem, $csvrs, $lcsvr);

	print &list_row(
		 td({-align=>'RIGHT'}, $level),
		 td(a({-href=>&csvr_href("user.pl", $csvr,  "&action=details&lid=$lid&gid=$session")}, $session)),
		 td({-align=>'RIGHT'}, a({-href=>&csvr_sub_href("status.pl", $csvr, "xps", "&action=plan&context=$plan")}, $plan)),
		 td({-align=>'CENTER'}, $pdq),
		 td({-align=>'RIGHT'}, $mem),
		 td({-align=>'RIGHT'}, $csvrs),
		 td($lcsvr),
		 );
    }
    print &end_list($xps::NO_ACTIVE);
    print &end_section();
    
}

#shows all the local sessions on all the coservers for the specified global
#session
sub show_session_details {
    my $mgid = param('gid');
    my $i = 0;
    my $curCoserver = $Cmd::Coserver;

    my @coservers = &get_coservers();

    print &start_section(sprintf($xps::SESSION_DETAILS, $mgid));
    print &start_list($xps::COSERVER    => "LEFT",
		      $xps::SESS_LOCAL_ID => "LEFT",
		      $xps::SESS_NAME   => "LEFT",
		      $xps::SESS_TTY    => "LEFT",
		      $xps::SESS_PID    => "LEFT",
		      $xps::SESS_HOST   => "LEFT",
		      $xps::SESS_THREADS    => "RIGHT",
		      $xps::SESS_MEMORY => "RIGHT");
    for ($i = 1; $i <= @coservers; $i++) {
	$Cmd::Coserver = $i;
	my $onstat = &onstat("-g ses", 5);
        my @all_sessions = <$onstat>;

	my @sessions = &match(0, "^$mgid\$", @all_sessions);

        while (@sessions) {
            my $line = shift @sessions;
            &cvt_in($line);
            my ($gid, $lid, $user, $tty, 
                $pid, $hostname, $threads, $totmem) = 
                    split(" ", $line);  # cvt called
            &cvt_out($gid, $lid, $user, $tty, $pid, $hostname, $threads, $totmem);
            
            if (defined $gid and $gid ne "") {
                my $id = "";
                
		if ($pid == 0) {
		    $id = $lid;
		} else {
		    $id = a({-href=>&csvr_href("user.pl",
					       $i,
					       "&action=details&lid=$lid&gid=$gid")}, 
			    $lid);
		}
		
                print &list_row(
				td($i),
				td($id),
				td($user),
				td($tty),
				td($pid), 
				td($hostname), 
				td({-align=>'RIGHT'}, $threads),
				td({-align=>'RIGHT'}, $totmem));
            }
        }
    }
    $Cmd::Coserver = $curCoserver;
    print &end_list($xps::NO_LOCAL_SESSIONS);
    print &end_section();

}

sub show_sessions {
    my @sessions = &get_sessions();
    print &start_section($xps::SESSIONS_SECTION);
    my $i = 0;
    print &start_list($xps::SESS_GLOBAL_ID=>'LEFT',
		      $xps::SESS_NAME=>'LEFT',
		      $xps::SESS_TYPE=>'CENTER',
		      $xps::SESS_STATUS=>'CENTER',
		      $xps::SESS_ACTIVITY=>'RIGHT',
		      $xps::SESS_MEMORY=>'RIGHT',
		      $xps::SESS_CONNECTED=>'CENTER',
		      $xps::SESS_HOST=>'LEFT');
    for ($i = 0; $i < @sessions; $i++) {
	my ($id, $name, $host, $tty, $status, $activity, $mem, $conn) 
= split('\|', $sessions[$i]);
	if ($id =~ m/External/) {
	    my ($gid, $type) = split('\(', $id);
	    my ($csvr, $lid) = split('\.', $gid);
	    $type =~ s/\)//;
	    
	    my $hours = int($conn / 3600);
	    my $mins = int(($conn % 3600) / 60);
	    my $secs = $conn % 60;
	    $conn = join(":", $hours, $mins, $secs);
	    
	    my ($code, $statustext) = split('\(', $status);
	    $statustext =~ s/\)//;
	    
	    &cvt_out($lid, $gid, $type, $name, $host, $statustext, $activity, $mem, $conn);
	    print &list_row(td(a({-href=>&std_sub_href("xps.pl", "sessions", "&action=details&gid=$gid")}, $gid)),
			    td($name),
			    td({-align=>'CENTER'},$type),
			    td({-align=>'CENTER'}, $statustext),
			    td({-align=>'RIGHT'}, $activity),
			    td({-align=>'RIGHT'}, $mem),
			    td({-align=>'CENTER'}, $conn),
			    td($host));
	}
    }
    my $err = ($In_Quiescent != 1) ? $xps::NO_SESSIONS : $xps::NO_SESSIONS_Q;
    print &end_list($err);
    print &end_section();
}

sub main {

    &print_normal_start($xps::TITLE, "xps.pl");

    my $action = param('action');

    if ($Major_Version == 8) {
	if ($Submenu eq "coservers") {
	    &show_coserver();
	} elsif ($Submenu eq "cogroups") {
	    if (&shm_ok) {
		if ($action eq "drop") {
		    &do_drop_cogroup();
		} elsif ($action eq "doadd") {
		    &do_add_cogroup();
		} elsif ($action eq "add") {
		    &add_cogroup_dialog();
		} elsif ($action eq "details") {
		    &show_cogroup_details();
		} else {
		    &show_cogroups();
		}
	    }
	} elsif ($Submenu eq "dbslices") {
	    if (&shm_ok) {
		if ($action eq "add") {
		    my $button = param('button');
		    if ($button eq $xps::ADD_DBSLICE) {
			&do_add_dbslice();
		    } elsif ($button eq $xps::ADD_PREVIEW) {
			&do_dbspace_preview();
		    } else {
			&add_dbslice_dialog();
		    }
		} elsif ($action eq "drop") {
		    &confirm($xps::CONFIRM_DROP_DBSLICE);
		} elsif ($action eq "dodrop") {
		    &do_drop_dbslice();
		} elsif ($action eq "alter") {
		    my $button = param('button');
		    if ($button eq $xps::ALTER_DBSLICE) {
			&do_alter_dbslice();
		    } else {
			&alter_dbslice_dialog();
		    }
		} elsif ($action eq "details") {
		    &show_dbslice_details();
		} else {
		    &show_dbslices();
		}
	    }
	} elsif ($Submenu eq "logslices") {
	    if (&shm_ok) {
		if ($action eq "add") {
		    my $button = param('button');
		    if ($button eq $xps::ADD_LOGSLICE) {
			&do_add_logslice();
		    } else {
			&add_logslice_dialog();
		    }

		} elsif ($action eq "droplogslice") { 
		    &show_drop_logslice();
		} elsif ($action eq "addlogfiles") {
		    &show_add_logfiles();
		} elsif ($action eq "dodroplogslice") {
		    &do_drop_logslice();
		} elsif ($action eq "doaddlogfiles") {
		    &do_add_logfiles();

		} else {
		    &show_logslices();
		}
	    }
	} elsif ($Submenu eq "logstreams") {
	    if (&shm_ok) {
		&show_logstreams();
	    }
	} elsif ($Submenu eq "resources") {
	    if (&shm_ok) {
		&show_resources();
	    }
	} elsif ($Submenu eq "sessions") {
	    if (&shm_ok) {
		my $action = param('action');
		if ($action eq "details") {
		    &show_session_details();
		} else {
		    &show_sessions();
		}
	    }
	}
    } else {
	print &wrong_version();
    }
    &print_normal_end($Page::REFRESH_ONLY_MAGIC);
};




