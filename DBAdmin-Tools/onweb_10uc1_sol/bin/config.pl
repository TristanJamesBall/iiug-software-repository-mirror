#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::config;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);
use OSCmd;

# There's only one mode, the basic display mode
&main();

1;

sub show_repl_stat {
    print &start_section($config::REPLICATION);
    print &start_output();
    my $cmd = "onstat -g dri";
    my $output = &run($cmd);
    &skip($output, 4);
    while (<$output>) {
        print;
    }
    print &end_output();
    print &end_section;

    print &start_section("");
    print p;
    print table(Tr(td(&std_button('settype', $config::SET_TYPE_BUTTON))));
    print &end_section;
}

sub show_set_repl_type {

    if ($In_Online || $In_Quiescent || $In_ReadOnly) {
        print &start_dialog($config::SET_TYPE);
        print start_form;

        if ($In_Quiescent) {
            print Tr(td({-align=>'RIGHT'}, $config::REPL_TYPE),
                     td(radio_group(-name=>'type',
			    -value=>[$config::STANDARD, $config::PRIMARY, $config::SECONDARY],
			    -default=>$config::STANDARD)));
    	    print Tr(td({-align=>'RIGHT'}, $config::SERVERNAME), 
	             td(textfield('server', "", 30)));    

        } else {
            print Tr(td({-align=>'RIGHT'}, $config::REPL_TYPE),
		     td($config::STANDARD));
        }

        print Tr(td({-colspan=>4}, hr)),
              Tr(td({-colspan=>4, align=>'CENTER'}, 
	        submit_button($config::SET_TYPE), &std_hiddens(),
		&action('dosettype')));

        print end_form;
        print &end_dialog();
    } else {
	print sprintf($Page::WRONG_MODE, $config::RIGHT_MODES);
    }
}

sub do_set_repl_type {
    my $type = param('type');
    my $server = param('server');
    if ($In_Online) {
        $type = 'standard';
    }
    my $msg = sprintf($config::REPL_MSG, $type);

    if ($type eq $config::STANDARD) {
        $type = 'standard';
    } elsif ($type eq $config::PRIMARY) {
        $type = 'primary';
    } elsif ($type eq $config::SECONDARY) {
        $type = 'secondary';
    }

    my $cmd = "onmode -d $type";
    if ($type eq 'primary' || $type eq 'secondary') {
	$cmd = $cmd . qq( $server);
    }
    my $output = &run($cmd);
    &show_output($cmd, $output, $msg, "config.pl");
}

sub show_dll {
    print &start_section($config::DLL);
    my $cmd = "onstat -g dll";
    my $output = &run($cmd);
    &skip($output, 2);
    print &start_output();
    while (<$output>) {
        print;
    }
    print &end_output();
    print &end_section;
}

sub regen_infos {
    my $onmode = &run("onmode -Ry");
    &show_output("onmode -Ry", $onmode, $config::REGEN_MSG, "config.pl");
    close($onmode);
}

sub show_infos {
    
    my $onstat = &onstat("-g pos", 2);
    
    print &start_section($config::INFOS);
    print &start_list($config::COUNT   => 'LEFT',
		      $config::TYPE    => 'LEFT',
		      $config::KEY     => 'LEFT',
		      $config::VALUE   => 'LEFT');

    my $line = "";

    while ($line = <$onstat>) {
	chomp $line;
	next if $line eq "";
	&cvt_in($line);
	my ($count, $type, $key, $value) = split(' ', $line, 4);
	&cvt_out($count, $type, $key, $value);
	
	print &list_row(td($count),
			td($type),
			td($key),
			td($value));
    }
    
    print &end_list($config::NO_INFOS);
    if ($Major_Version != 8) {

	print p,
	table(Tr(td(&std_button('regen', $config::REGEN_BUTTON))));
    }
    print &end_section();
}

sub show_onconfig() {

    my $file = $Dir;
    $file = remove_trail_slash($file);
    $file = $file . "/etc/" . $ENV{"ONCONFIG"};
    $file = fix_slashes($file);

    open(ONCONFIG, $file) or whinge(sprintf($config::CANT_OPEN_FILE, $file, $!));

    print &start_section($config::ONCONFIG, $file),
    &start_list($config::PARAMETER => 'LEFT',
		$config::VALUE     => "LEFT",
		$config::COMMENT   => "LEFT");
    
    my $line = "";

    while($line = <ONCONFIG>) {
	
	my ($param, $value, $comment) = split(' ',$line,3);
	my $html = "";
	if ($line eq "\n") {
	    #blank line
	    $html = &list_row(td({-colspan=>'3'}, $UI::NBSP ));
	} elsif ($param =~ /^#/) {
	    # comment line
	    $html = &list_row(td({-colspan=>'3'},i($line)));
        } else {
	    if ($value =~ /^#/) {
		# line with param & comment
	        $html = &list_row(td(b($param)),
			   td($UI::NBSP),
			   td(i("$value $comment")));
	    } elsif ($value eq "" && $comment eq "") {
		# line with just param
	        $html = &list_row(td({-colspan=>'3'}, b($param)));
	    } elsif ($comment eq "") {
		# line with just param & value
		$html = &list_row(td(b($param)),
			   td({-colspan=>'2'}, b("$value")));
	    } else {
		# line with param, value & comment
	        $html = &list_row(td(b($param)),
			   td(b($value)),
			   td(i($comment)));
	    }
	}
	print $html;

    }
    print &end_list();
    
    print p;
    print table(Tr(td(&std_button('edit', $config::EDIT))));
    print &end_section();
}

sub show_sqlhosts() {
    
    my $file = "";
    
    if (!($file = $ENV{"INFORMIXSQLHOSTS"})) {
        $file = $Dir;
        $file = remove_trail_slash($file);
        $file = $file . "/etc/sqlhosts";
        $file = fix_slashes($file);

    }
    
    open(SQLHOSTS, $file) or whinge(sprintf($config::CANT_OPEN_FILE, $file, $!));
    
    print &start_section($config::SQLHOSTS, $file), 
    &start_list($config::DBSERVERNAME => 'LEFT',
		$config::NETTYPE      => 'LEFT',
		$config::HOSTNAME     => 'LEFT',
		$config::SERVICENAME  => 'LEFT',
		$config::OPTIONS      => 'LEFT');
    
    my $line = "";
    my $svc  = "";
    my $host = "";
    my $opts = "";
    
    while($line = <SQLHOSTS>) {

  	my ($dbserv, $prot, $host, $svc, $opts) = split(' ', $line, 5);
	if (($prot cmp "group") == 0) {
	    if ($opts eq "") {
		if ($svc) {
		    $opts = $svc;
		} elsif ($host) {
		    $opts = $host;
		}
	    }
	}
        my $html = "";
        if ($line eq "\n") {
            $html = td({-colspan=>5}, $UI::NBSP );
        } elsif ($dbserv =~ /^#/) {
   	     $html = td({-colspan=>5}, i($line));
        } else {
	    $html = td(b($dbserv));
	    if ($prot eq "group") {
		$opts = "&nbsp;" unless $opts ne "";
		$html = $html . td($prot);
		$html = $html . td("-");
		$html = $html . td("-");
		$html = $html . td($opts);
	    } else {
		$html = $html . td($prot);
		$html = $html . td($host);
		if ($opts eq "") {
		    $html = $html . td({-colspan=>'2'}, $svc);
		} else {       
		    $html = $html . td($svc);
		    $html = $html . td($opts);
		}
	    }
	}
	
        print &list_row($html);
    }
    print &end_list(),
    p,
    table(Tr(td(&std_button('edit', $config::EDIT))));
    print &end_section();
    
}


sub show_edit_onconfig() {
    
    my $title = $_[0];
    my @onconfig = ();
    
    my $file = $Dir . "/etc/" . $ENV{"ONCONFIG"};
    open(ONCONFIG, $file) or whinge(sprintf($config::CANT_OPEN_FILE, "$file \n $!"));
    @onconfig = <ONCONFIG>;
    
    print &start_section($title, $file);
    print start_form,
    Tr(td({-colspan=>4}, textarea(-name=>'onconfig',
		   -default=>join("",@onconfig),
		   -rows=>20,
		   -columns=>80))),
    Tr(td({-colspan=>4}, hr));
    
    print Tr(td({-align=>'CENTER', -colspan=>4},
		&submit_button($config::SAVE),
		&std_hiddens(), 
	      	&action('save onconfig'),
		&replicate_check())),
    end_form(),
    &end_section;
    
}

sub show_edit_sqlhosts() {
    
    my $title = $_[0];
    my @sqlhosts = ();
    my $file = "";
    
    if (!($file = $ENV{"INFORMIXSQLHOSTS"})) {
	$file = $Dir . "/etc/sqlhosts" ;
    }
    open(SQLHOSTS, $file) or whinge(sprintf($config::CANT_OPEN_FILE, $file, $!));
    @sqlhosts = <SQLHOSTS>;
    
    print &start_section($title, $file);
    print start_form,
    Tr(td({-colspan=>4}, textarea(-name=>'sqlhosts',
				  -default=>join("",@sqlhosts),
				  -rows=>20,
				  -columns=>80))),
    Tr(td({-colspan=>4}, hr));
    
    print Tr(td({-align=>'CENTER',
		 -colspan=>4},
		&submit_button($config::SAVE),
		&std_hiddens(), 
	      	&action('save sqlhosts'),
		&replicate_check())),
    end_form(),
    &end_section;
    
}

sub save_sqlhosts() {
    
    my $file = "";
    
    if (!($file = $ENV{"INFORMIXSQLHOSTS"})) {
	$file = $Dir . "/etc/sqlhosts" ;
    }
    &save_file("sqlhosts", $file);

    &show_sqlhosts();
}

sub save_onconfig() {
    
    my $file = $Dir. "/etc/" . $ENV{"ONCONFIG"};
    
    &save_file("onconfig", $file);

    &show_onconfig();
}

sub get_ds_settings {
    my $max_queries = "";
    my $total_memory = "";
    my $pdqpriority = "";
    my $max_scans = "";
    my $line = "";
    my $onstat = "";

    if ($Major_Version == 8) {
        $onstat = &onstat("-g rgm", 6);
    } else {
	$onstat = &onstat("-g mgm", 6);
    }
    while ($line = <$onstat>) {
	
	&cvt_in($line);
	
	my ($param, $value) = split(': ', $line);     #cvt called
	if ($param eq $config::DS_MAX_QUERIES) {     
	    $max_queries = $value;
	    &cvt_out($param, $max_queries);
	    
	} elsif ($param eq $config::DS_TOTAL_MEMORY) {      
 	    my $units;
	    ($value, $units) = split(" ", $value);
	    $total_memory = $value;
	    &cvt_out($param, $total_memory);

	} elsif ($param eq  $config::MAX_PDQPRIORITY) {     
	    $pdqpriority = $value;
	    &cvt_out($param, $pdqpriority);

	} elsif ($param eq $config::DS_MAX_SCANS) {
	    $max_scans = $value;
	    &cvt_out($param, $max_scans);
	}
    }
    return ($max_queries, $total_memory, $pdqpriority, $max_scans);
}

# Get the ds params from reserved pages or from "onstat -g rgm"

# when a ds param is changed using "onmode", this changed value only 
#  appears in onstat and not in the reserved pages.
# For now, using onstat to display values of available params.
#
sub show_ds() {
    
    if ($In_Online == 1) {
	
	my ($max_queries, $total_memory, $pdqpriority, $max_scans) = &get_ds_settings();
	my $current = "";

	$current = &field_row($config::CURRENT, $max_queries),
	print &start_dialog($config::DS_MAX_QUERIES, ""),
	start_form,
	$current, 
	Tr(td({-align=>'RIGHT'}, b("$config::CHANGE_TO:")),
	   td({-colspan=>3}, textfield('query value', "", 10))),
	
	Tr(td({-colspan=>4}, hr)),
	Tr(td({-colspan=>4, align=>'CENTER'}, 
		submit_button($config::CHG_MAX_QUERIES), 
		&std_hiddens(), 
	      	&action($config::CHG_MAX_QUERIES)));
	print end_form, &end_dialog();

	$current = &field_row($config::CURRENT . $config::KBYTES, $total_memory),
	print &start_dialog($config::DS_TOTAL_MEMORY, ""),
	start_form,
	$current,
	Tr(td({-align=>'RIGHT'}, b("$config::CHANGE_TO $config::KBYTES:")),
	   td({-colspan=>3}, textfield('mem value', "", 10))),
	Tr(td({-colspan=>4}, hr)),
	Tr(td({-colspan=>4, align=>'CENTER'}, 
		submit_button($config::CHG_TOT_MEMORY), 
		&std_hiddens(), 
	      	&action($config::CHG_TOT_MEMORY)));
	print end_form, &end_dialog();

	$current = &field_row($config::CURRENT, $pdqpriority),
	print &start_dialog($config::MAX_PDQPRIORITY, ""),
	start_form,
	$current,
	Tr(td({-align=>'RIGHT'}, b("$config::CHANGE_TO:")),
	   td({-colspan=>3}, textfield('priority value', "", 10))),
	Tr(td({-colspan=>4}, hr)),
	Tr(td({-colspan=>4, align=>'CENTER'}, 
		submit_button($config::CHG_MAX_PRIORITY), 
		&std_hiddens(), 
	      	&action($config::CHG_MAX_PRIORITY)));
	print end_form, &end_dialog();

        # current value for DS_MAX_SCANS not available thro' "onstat -g rgm".
        # So not displaying current value, only providing field to change  
        # value for 8.x.

	if ($Major_Version == 8) {
	    $current = "";
	} else {
            $current = &field_row($config::CURRENT, $max_scans),
	}
        print &start_dialog($config::DS_MAX_SCANS, ""),
	start_form,
	$current,
	Tr(td({-align=>'RIGHT'}, b("$config::CHANGE_TO:")),
	   td({-colspan=>3}, textfield('scans value', "", 10))),
	Tr(td({-colspan=>4}, hr)),
	Tr(td({-colspan=>4, align=>'CENTER'}, 
		submit_button($config::CHG_MAX_SCANS), 
		&std_hiddens(),
	      	&action($config::CHG_MAX_SCANS)));

        print end_form, &end_dialog();
    } # if In_Online 
}

sub change_max_queries() {
    
    my $val = param('query value');
    
    my $cmd = "onmode -Q $val";
    my $onmode = &run($cmd);
    
    &show_output($cmd, $onmode, $Page::NO_DEF_MSG, "config.pl");
}

sub change_tot_memory() {
    
    my $val = param('mem value');
    
    my $cmd = "onmode -M $val";
    my $onmode = &run($cmd);
    
    &show_output($cmd, $onmode, $Page::NO_DEF_MSG, "config.pl");
}

sub change_max_scans() {
    
    my $val = param('scans value');
    
    my $cmd = "onmode -S $val";
    my $onmode = &run($cmd);
    
    &show_output($cmd, $onmode, $Page::NO_DEF_MSG, "config.pl");
}

sub change_max_priority() {
    
    my $val = param('priority value');
    
    my $cmd = "onmode -D $val";
    my $onmode = &run($cmd);
    
    &show_output($cmd, $onmode, $Page::NO_DEF_MSG, "config.pl");
}

sub get_effect_params() {
    my $output = 0;
    my $cmd = "";
    if ($Major_Version == 8) {
	my $name = $Cmd::Env;
	$name =~ s/\.\d+$//;
	$name = "$name.$Coserver";

	$cmd = "check reserved page config coserver $name display;";
	$output = &onutil($cmd);
        &skip($output, 1);
    } else {
	$cmd = "oncheck -pr -y";
	$output = &run($cmd);
	my (@junk) = &extract($output, $config::EFFECT_START_STR, $config::EFFECT_END_STR);
    }
    return($cmd, $output);
}


sub show_effective() {
    
    if ($In_Online == 1) {
	my $warnfile = "";
        my ($cmd, $onutil) = &get_effect_params();
	print &start_section($config::EFFECTIVE, $cmd), 
	&start_list($config::PARAMETER=>'LEFT',
		     $config::VALUE=>'LEFT');
	
        my $line = '';
        while ($line = <$onutil>) {
            &cvt_in($line);
            my ($param, $value) = split(' ',$line, 2);   #cvt called

	    &trim($line);
            next if ($line  =~ /Consistency warnings/ and $Major_Version == 8);
            next if ($line  =~ /Contents of reserved/ and $Major_Version == 8);
            next if ($param =~ /^\(file/ and $Major_Version == 8);
            next if ($param =~ /Reserved/);
	    next if ($param =~ /Validating/ and $Major_Version == 8); 
	    next if ($param =~ /Total/ and $value =~ m/Warnings:/ and $Major_Version == 8); 
	    last if ($param =~ /Validating/ and $Major_Version != 8); # exit for 7 & 9 oncheck output
            next if ($line eq "\n");
            next if ($line eq "");
            next if ($line eq "");

	    if ($param eq 'See:') {
		$warnfile = $value;
		next;
	    }

            my $html = "";
            if ($param eq "***") {
		# effective different from ONCONFIG so highlight
		($param, $value) = split(" ", $value);
		&cvt_out($param, $value);
                $html = td(b("*** ",$param)) . td(font({-color=>$UI::ALERTCLR}, b($value)));
	    } elsif ($param eq "ONCONFIG") {
		my $reserved = <$onutil>;
		my $config = <$onutil>;
		&cvt_out($line, $reserved, $config);
		my $msg = "$line<br>$reserved<br>$config";
                $html = td("&nbsp;") . td(font({-color=>$UI::ALERTCLR}, b($msg)));
	    } elsif ($value eq "") {
		&cvt_out($param);
                $html = td({-colspan=>'2'}, b($param));
            } else {
		&cvt_out($param, $value);
                $html = td(b($param)) . td(b($value));
            }
            print &list_row($html);
	    
        } 
	print &end_list($config::NO_EFFECTIVE_CONFIG);
	print &end_section();

	if ($warnfile ne "" and $Major_Version == 8) {
	    open XCTL, "xctl -H -c $Coserver cat $warnfile|" or last;
	    print &start_section($config::WARNINGS, $warnfile),
	    &start_output();

	    my $line = "";
	    while ($line = <XCTL>) {
		print $line;
	    }
	    print &end_output(), &end_section();
	}
    } # if In_Online
}


sub main {
    

    my $magic = $Page::ALL_MAGIC; 

    &print_normal_start($config::TITLE, "config.pl");

    my $action = param('action');
    
    if ($Submenu eq "onconfig") {
        if ($action eq "edit") {
            &show_edit_onconfig($config::ONCONFIG);
        } elsif ($action eq "save onconfig") {
	    &save_onconfig();
        } else {
	    &show_onconfig();
        }
    } elsif ($Submenu eq "infos") {
	if (&shm_ok) {
	    if ($action eq "regen") {
		&confirm($config::CONFIRM_INFOS);
	    } elsif ($action eq "doregen") {
		&regen_infos();
	    } else {
		&show_infos();
	    }
	}
    } elsif ($Submenu eq "sqlhosts") {
        if (&is_NT()) {
            print &wrong_platform();
        } else {
            if ($action eq "edit") {
                &show_edit_sqlhosts($config::SQLHOSTS);
            } elsif ($action eq "save sqlhosts") {
                &save_sqlhosts();
            } else {
                &show_sqlhosts();
            }
        }
    } elsif ($Submenu eq "effect") {
	if (&sql_ok()) {
            &show_effective();
	}
    } elsif ($Submenu eq "ds") {
	if (&sql_ok()) {
            if ($action eq $config::CHG_MAX_QUERIES) {
                &change_max_queries();
            } elsif ($action eq $config::CHG_TOT_MEMORY) {
                &change_tot_memory();
            } elsif ($action eq $config::CHG_MAX_SCANS) {
                &change_max_scans();
            } elsif ($action eq $config::CHG_MAX_PRIORITY) {
                &change_max_priority();
            } else {
		$magic = $Page::NO_MAGIC;
                &show_ds() if &ifmx_ok;
            }
	}

    } elsif ($Submenu eq "replication") {
	if ($Major_Version == 8) {
	    print &wrong_version();
	} elsif (&shm_ok()) {
	    if ($action eq "settype") {
	        &show_set_repl_type();
	    } elsif ($action eq "dosettype") {
	        &do_set_repl_type();
	    } else {
	        &show_repl_stat();
	    }
	}
    } elsif ($Submenu eq "datablades") {
	if ($Major_Version == 9) {
	    if (&shm_ok()) {
	    	&show_dll();
	    }
	} else {
	    print &wrong_version();
	}

    } else {
        em("Unknown submenu option");
    }
    
    &print_normal_end($magic);
};




