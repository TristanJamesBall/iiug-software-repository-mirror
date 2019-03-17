#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use OSCmd;
use Cmd qw(:DEFAULT %Ifmxenv &setifmxenv);
use UI;
use Page;
use msg::allservers;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);
use Sys::Hostname;

# non-localized text

&main();

1;

sub show_header {
    
    my $title = sprintf($Page::TITLE, $allservers::SERVERS, hostname());
    
    #print out the html header + logo, hyperlink
    print htmlhead, start_html({-link=>$LINKCLR, 
				vlink=>$LINKCLR, 
				bgcolor=>$BODYCLR,
				title=>$title},
			       $title);
    &print_server_intro("allservers.pl", "/bin/", "over");
    print &end_table();
}

sub show_footer {
    &print_end_links($Page::NO_MAGIC);
}

sub show_servers {
    my $count = 0;
    my $key   = "";
    my $title = $_[0];

    # This is a little sneaky in that we'll call the function
    # without an environment name, which will get the Ifmxenv
    # hash built up, first.
    
    my $err = &setifmxenv();
    
    # Then we start the section & list
    
    print &start_section($title), 
    
    &start_list($allservers::SERVER  => 'LEFT', 
		$allservers::MODE    => 'LEFT',
		$allservers::UP      => 'LEFT',
		$allservers::MEM     => 'LEFT',
		$allservers::VERSION => 'LEFT');
    
    if ($err ne "") {
	print &list_row(td({-colspan=>5}, $err));
    } else {
	
	# Now for every item in the list, call onstat
	# and print all the results out
	
	foreach $key (sort keys %Ifmxenv) {
	    
	    my $line   = "";
	    my $onstat = "";
	    my $href   = "";
	    my ($version, $mode, $up, $mem) = ();
	    
	    # exit loop if we get ""
	    last if $key eq "";
	    
	    # Set the environment for this key
	    $err = &setifmxenv($key);
	    
	    if ($err ne "") {
		print &list_row(td({-colspan=>5}, $err));
		next;
	    }
	    
	    
	    # Call onstat, get a line, split it.
	    $onstat = &onstat("-", 1);
	    $line = <$onstat>;
	    &cvt_in($line);
	    ($version, $mode, $up, $mem) = split("--", $line); # cvt called
	    &trim($version, $mode, $up, $mem);
	    &cvt_out($version, $mode, $up, $mem);
	    
	    # Bail out if something didn't work!
	    if (!($version =~ m/^Informix/i)) {
		$up  = $UI::NBSP;
		$mem = $UI::NBSP;
		$mode = $UI::NBSP;
		
		
		$onstat = &onstat("-V", 0);
		$version = <$onstat>;
		
		if ($version =~ m/${Cmd::SOFTWARE_SERIAL_NUMBER}/) {
  	            # get rid of 'software serial number' part
	            $version =~ s/${Cmd::SOFTWARE_SERIAL_NUMBER}.*$//; # i18n safe
    	            $mode = $Cmd::OFFLINE_MODE;
  	        } else {
                    # No serial number so assume we could not obtain version
                    $version = $allservers::NO_VERSION;
                }
	    } elsif ($version =~ m/ 8\./) {
		my $node = &coserver_one_node();
		if ($node ne "") {
		    my $name  = hostname();
		    my $addr  = gethostbyname($name);
		    my $oaddr = gethostbyname($node);
		    
		    my ($a1, $b1, $c1, $d1) = unpack('C4', $addr);
		    my ($a2, $b2, $c2, $d2) = unpack('C4', $oaddr);
		    
		    croak $allservers::BAD_NODE unless 
			($a1 == $a2 && $b1 == $b2 && $c1 == $c2 && $d1 == $d2);
		}
	    }
	    
	    # Build an href for drilling down
	    if ($version =~ m/ 8\./) {
		$href = a({-href=>"/onweb/bin/xps.pl?env=$key"}, b($key));
	    } else {
		$href = a({-href=>"/onweb/bin/summary.pl?env=$key"}, b($key));
	    }
	    
	    # Put it out in a row
	    print &list_row(td($href), td($mode), td($up), td($mem), td($version));
	}
    }
    
    # all done
    print &end_list($allservers::NO_SERVERS),
    p,
    table(Tr(td(&std_button('edit', $allservers::EDIT))));
print &end_section();

}

sub coserver_one_node {

    my $node = "";
    my $file = "$ENV{INFORMIXDIR}/etc/$ENV{ONCONFIG}";

    open ONCONFIG, "<$file" or croak(sprintf($allservers::NO_ONCONFIG, $file, $!));

    my $line = "";

    my $want_coserver = 1;
    my $want_node     = 0;

    while ($line = <ONCONFIG>) {
	my ($name, $val, $stuff) = split(" ", $line);

	if ($want_coserver) {
	    if ($name eq "COSERVER" and $val == 1) {
		$want_coserver = 0;
		$want_node     = 1;
	    }
	} elsif ($want_node) {
	    if ($name eq "NODE") {
		$node = $val;
		last;
	    }
	}
    }
    return $node;
}

sub show_edit {
    my $title = $_[0];
    my @servers = ();
    
    print &start_section($title);
    open(SERVERS, "../etc/onwebcfg") or croak("onwebcfg: $!");
    @servers = <SERVERS>;
    
    print start_form, Tr(td(textarea(-name=>'servers',
				     -default=>join("",@servers),
				     -rows=>10,
				     -columns=>80))),
    Tr(td(hr)),
    Tr(td({-align=>'CENTER'}, 
	submit_button("Save"), &std_hiddens(),
	&action('save'))
      );
    print end_form(),
    &end_section;
    
}

sub save_servers {
    
    my $title = $_[0];
    my @values = param('servers');
    my $file = "../etc/onwebcfg";
    
    # make a  backup copy of the file  before saving changes
    my $backup = $file . ".bak";
    rename $file, $backup or croak(sprintf($allservers::NO_BACKUP, $!)); 
    
    open(OUT, ">$file") or croak(sprintf($allservers::CANT_OPEN_FILE, $file, $!));
    my $str = join("", @values);
    $str =~ s/\r//g;
    print OUT $str;
    close OUT;
    
    &show_servers($title);
}

sub main {
    my $title = $allservers::TITLE;
    my $host  = "";
    
    # Build the page title, using the hostname, which
    # gets substituted in to the right location
    $host = &hostname;
    $title = sprintf $title, $host;

    show_header();
    
    my $action = param('action');
    if ($action eq "edit") {
	show_edit($title);
    } elsif ($action eq "save") {
	save_servers($title);
    } else {
	show_servers($title);
    }
    &show_footer;
};

