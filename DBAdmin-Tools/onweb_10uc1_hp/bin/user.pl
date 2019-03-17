#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use OSCmd;
use Cmd;
use UI;
use Page;
use msg::user;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

&main();

1;

# drill down to a particular session and show
# the sql statement etc. Provide the kill button
sub show_session_detail {

    my $lid = param('lid');

    my $btntitle = $user::KILL_TITLE;
    
    print &start_section($user::SESSION_DETAIL);
    
    my $onstat = &onstat("-g ses $lid", 5);

    # After skipping, the first line is the session info

    my $line = <$onstat>;

    &cvt_in($line);
    chomp $line;

    if ($line eq "") {
	print &field_row("", $user::NO_DETAILS),
	&end_section();
	return;
    }

    my ($gid, $lid2, $user, $tty, $pid, $hostname, $rsam, $tot, $used) = ();

    if ($Major_Version == 8) {
	($gid, $lid2, $user, $tty, $pid, $hostname, $rsam, $tot, $used) =
	    split(" ", $line); # cvt called
    
	&cvt_out($gid, $lid2, $user, $tty, $pid, $hostname, $rsam, $tot, $used);
    } else {
	($lid2, $user, $tty, $pid, $hostname, $rsam, $tot, $used) =
	    split(" ", $line); # cvt called
	
	&cvt_out($lid2, $user, $tty, $pid, $hostname, $rsam, $tot, $used);
    }
    
    if ($pid > 0 && ! &is_NT()) {
	$pid = a({-href => &std_sub_href('user.pl', 'proc', "&pid=$pid")},
		       $pid);
    }

    if ($Major_Version == 8) {
	print &field_row($user::GLOBALID,   $gid,
			 $user::LOCAL,      $lid2);
    } else {
	print &field_row($user::ID,         $lid);
    }    
    print &field_row($user::USER,       $user,
		     $user::TTY,        $tty),
    &field_row($user::PID,        $pid,
	       $user::HOSTNAME,   $hostname),
    &field_row($user::TOTMEM,     $tot,
	       $user::USEMEM,     $used),
    &field_row($user::THREADS,    $rsam),
    &end_section;

    # Next line is empty; one after is thread headers

    $line = <$onstat>; 
    $line = <$onstat>; 

    # Then variable number of thread lines

    print &start_continuation_section($user::THREADS_SECTION);
    
    if ($Major_Version == 8) {
	print &start_list($user::TID    => 'LEFT',
			  $user::TCB    => 'LEFT',
			  $user::RSTCB  => 'LEFT',
			  $user::FLAGS  => 'LEFT',
			  $user::CURSTK => 'LEFT',
			  $user::STATUS => 'LEFT',
			  $user::NAME   => 'LEFT');
    } else {
	print &start_list($user::TID    => 'LEFT',
			  $user::RSTCB  => 'LEFT',
			  $user::FLAGS  => 'LEFT',
			  $user::CURSTK => 'LEFT',
			  $user::STATUS => 'LEFT',
			  $user::NAME   => 'LEFT');
    }
    
    while ($line = <$onstat>) {
	chomp $line;
	last if $line eq "";
	&cvt_in($line);
	
	# Sometimes the status field has a space in it, like
	# "sleeping (0 sec)", so we turn any space inside of parens
	# into an underscore before splitting
	$line =~ s/(\(\S*)[\s]+(\S*\))/\1_\2/g;  #cvt called
	
	# cond wait -> cond_wait
	$line =~ s/$user::COND_WAIT_1/$user::COND_WAIT_2/;
	
	# wait 60 -> wait_60
	$line =~ s/$user::WAIT[\s]+/${user::WAIT}_/;
    
	my ($tid, $tcb, $rstcb, $flags, $curstk, $status, $name) = ();
	
        if ($Major_Version == 8) {
	    ($tid, $tcb, $rstcb, $flags, $curstk, $status, $name) = 
    	        split(" ", $line); # cvt called
	} else {
	    ($tid, $name, $rstcb, $flags, $curstk, $status) = 
		split(" ", $line, 6); # cvt called
	}
        $status =~ s/_/ /g;    # i18n safe
        &cvt_out($tid, $tcb, $rstcb, $flags, $curstk, $status, $name);
	
	if ($rstcb ne "") {
	    $rstcb = a({-href => &std_sub_href('user.pl', 'threads', "&addr=$rstcb")},
		       $rstcb);
	}
	
        if ($Major_Version == 8) {
	    print &list_row(td(a{-href=>&std_sub_href("status.pl", 
						      "threads",
						      "&tid=$tid")},
			       $tid),
			    td($tcb),
			    td($rstcb),
			    td($flags),
			    td($curstk),
			    td($status),
			    td($name));
	} else {
	    print &list_row(td(a{-href=>&std_sub_href("status.pl", 
						      "threads",
						      "&tid=$tid")},
			       $tid),
			    td($rstcb),
			    td($flags),
			    td($curstk),
			    td($status),
			    td($name));
        }
    }
    print &end_list($user::NO_THREADS), end_section;
    
    # Next two are some memory pool stuff
    
    $line = <$onstat>;
    $line = <$onstat>;
    
    # Now the pools
    
    print &start_continuation_section($user::POOLS_SECTION),
    
    &start_list($user::NAME      => 'LEFT',
		$user::CLASS     => 'LEFT',
		$user::ADDR      => 'LEFT',
		$user::TOTSIZE   => 'RIGHT',
		$user::FREESIZE  => 'RIGHT',
		$user::ALLOCFRAG => 'RIGHT',
		$user::FREEFRAG  => 'RIGHT');
    
    while ($line = <$onstat>) {
	chomp $line;
	last if $line eq "";
	&cvt_in($line);
	my ($name, $class, $addr, $totsize, $freesize, $allocfrag, $freefrag) =
	    split(" ", $line); # cvt called
	&cvt_out($name, $class, $addr, $totsize, $freesize, $allocfrag, $freefrag);
	
	$name = a({-href => &std_sub_href("shm.pl", "pools", "&context=$name")},
		  $name);
	
	print &list_row(td($name),
			td($class),
			td($addr),
			td({-align=>'RIGHT'},
			   $totsize),
			td({-align=>'RIGHT'},
			   $freesize),
			td({-align=>'RIGHT'},
			   $allocfrag),
			td({-align=>'RIGHT'},
			   $freefrag));
    }
    print &end_list($user::NO_POOLS), end_section;
    
    # one line of header
    $line = <$onstat>;
    
    # then the frags
    
    print &start_continuation_section($user::FRAGS_SECTION),
    
    &start_list($user::NAME      => 'LEFT',
		$user::FREE      => 'RIGHT',
		$user::USED      => 'RIGHT');
    
    while ($line = <$onstat>) {
	chomp $line;
	last if $line eq "";
	&cvt_in($line);
	my ($name1, $free1, $used1, $name2, $free2, $used2) = split(" ", $line); # cvt called
	&cvt_out($name1, $free1, $used1, $name2, $free2, $used2);
	
	print &list_row(td($name1),
			td({-align=>'RIGHT'},
			   $free1),
			td({-align=>'RIGHT'},
			   $used1));
	next if $name2 eq "";
	
	print &list_row(td($name2),
			td({-align=>'RIGHT'},
			   $free2),
			td({-align=>'RIGHT'},
			   $used2));
    }
    
    print &end_list($user::NO_FRAGS), end_section;
    
    # Eat two sql headers
    
    $line = <$onstat>;
    $line = <$onstat>;
    
    # Now the sql header data
    
    $line = <$onstat>;
    &cvt_in($line);
    $line =~ s/$user::NOT_WAIT_SP/$user::NOT_WAIT/;      # cvt called
    my $lid;
    my ($gid2, $type, $db, $iso, $lock, 
	$sqlerr, $isamerr, $fever) = split(' ', $line);  # cvt called

    if ($fever == 0) {
	($gid2, $lid, $type, $db, $iso, $lock, 
	 $sqlerr, $isamerr, $fever) = split(' ', $line);  # cvt called
    }

    $lock =~ s/$user::NOT_WAIT/$user::NOT_WAIT_SP/;      # cvt called
    &cvt_out($gid2, $type, $db, $iso, $lock, 
	     $sqlerr, $isamerr, $fever);
    
    print &start_continuation_section($user::SQL),
    &field_row($user::ID,         $gid2,
	       $user::FE_VERSION, $fever),
    &field_row($user::TYPE,       $type,
	       $user::DATABASE,   $db),
    &field_row($user::ISO_LEVEL,  $iso,
	       $user::LOCK_MODE,  $lock),
    &field_row($user::SQL_ERROR,  $sqlerr,
	       $user::ISAM_ERROR, $isamerr),
    &end_section();
    
    # Everything else is the statement part
    
    my $sql = "";
    
    while ($line = <$onstat>) {
	$sql = $sql . $line;
    }
    
    print &start_continuation_section($user::STATEMENT), 
    &start_output(), 
    $sql, 
    &end_output();
    
    $gid = $lid2 if $gid == "";

    $btntitle = sprintf $btntitle, $gid;
    print Tr(td({-colspan=>4}, 
		&start_form,
		submit_button($btntitle),
		&std_hiddens,
		hidden("sessid", $gid),
		&action("kill"),
		end_form)),
    &end_section;
    
}

# Invoke the command to terminate the session.
sub do_kill_session {
    
    my $sessid = param('sessid');
    my $cmd    = "onmode -z $sessid";
    my $onmode = &run($cmd);
    
    &show_output($cmd, $onmode, $Page::NO_DEF_MSG, "user.pl");
}

# show the sessions connected to this server (or coserver)
sub show_sessions() {

    if ($Server_Up == 1) {
        print &start_section($user::SESSION_SECTION);
        
	if ($Major_Version == 8) {
	    print &start_list($user::LOCAL    => "LEFT",
			      $user::GLOBALID => "LEFT",
			      $user::USER     => "LEFT",
			      $user::TTY      => "LEFT",
			      $user::PID      => "LEFT",
			      $user::HOSTNAME => "LEFT",
			      $user::THREADS  => "RIGHT",
			      $user::TOTMEM   => "RIGHT");
	} else {
	    print &start_list($user::ID       => "LEFT",
			      $user::USER     => "LEFT",
			      $user::TTY      => "LEFT",
			      $user::PID      => "LEFT",
			      $user::HOSTNAME => "LEFT",
			      $user::THREADS  => "RIGHT",
			      $user::TOTMEM   => "RIGHT");
	}

	# call onstat, skip first five lines
        my $onstat = &onstat("-g ses", 5);
        
	my $line = "";

        while ($line = <$onstat>) {

	    # split each line into columns
            &cvt_in($line);

	    my ($gid, $lid, $user, $tty, $pid, $hostname, $threads, $totmem) = ();

	    if ($Major_Version == 8) {
		($gid, $lid, $user, $tty, $pid, $hostname, $threads, $totmem) = 
                    split(" ", $line);  # cvt called
		&cvt_out($gid, $lid, $user, $tty, $pid, $hostname, $threads, $totmem);
	    } else {
		($lid, $user, $tty, $pid, $hostname, $threads, $totmem) = 
                    split(" ", $line);  # cvt called
		&cvt_out($lid, $user, $tty, $pid, $hostname, $threads, $totmem);
		$gid = $lid; # keeps 7 and 9 happy
	    }

	    # Make sure there's a gid
            if ($gid ne "") {

		# If there's a pid, it's a real session, not a user one
		if ($pid != 0) {
		    
		    # So the lid is a drill down to more details
		    $lid = a({-href => 
				 &std_href('user.pl', 
					   "&action=details&lid=$lid&gid=$gid")}, $lid);

		    if ($pid > 0 && ! &is_NT()) {
			# And pid is a drill down to proc info
			$pid = a({-href => 
				      &std_sub_href('user.pl', 'proc', "&pid=$pid")}, $pid);
		    }
		}

		if ($Major_Version == 8) {
		    # Put it all out
		    print &list_row(td($lid),
				    td($gid),
				    td($user),
				    td($tty),
				    td($pid), 
				    td($hostname), 
				    td({-align=>'RIGHT'}, $threads),
				    td({-align=>'RIGHT'}, $totmem));
		} else {
		    print &list_row(td($lid),
				    td($user),
				    td($tty),
				    td($pid), 
				    td($hostname), 
				    td({-align=>'RIGHT'}, $threads),
				    td({-align=>'RIGHT'}, $totmem));
		}
            }
        }
        print &end_list($user::NO_SESSIONS),
        &end_section();
    }
}

sub show_thread_detail {

    my $addr = param('addr');
    my $onstat = &onstat("-u");
    my @threads = extract($onstat, $user::START_THREAD, $user::END_THREAD);
    @threads = match(0, "^$addr\$", @threads);

    &show_some_threads(@threads);
}

sub show_session_thread_detail {

    my $sessid = param('sessid');
    my $onstat = &onstat("-u");
    my @threads = extract($onstat, $user::START_THREAD, $user::END_THREAD);
    @threads = match(2, "^$sessid\$", @threads);

    &show_some_threads(@threads);
}

sub show_some_threads {
    my (@threads) = @_;
    my $thread = "";
    
    foreach $thread (@threads) {
	&cvt_in($thread);
	my ($addr, $flags, $sid, $user, $tty, 
	    $wait, $tout, $locks, $nreads, $nwrites) = split(' ', $thread); # cvt called
	&cvt_out($addr, $flags, $sid, $user, $tty, 
		 $wait, $tout, $locks, $nreads, $nwrites);
	
	my $sessid = param('sessid');
	my $title = $user::THREAD_SECTION;

	if ($sessid ne "") {
	    $title = sprintf($user::SESS_THR_SECT, $sessid);
	}

	my @flags = split('', $flags); # i18n ok

	my $sidtext = $sid;
	if ($sidtext != 0) {
	    $sidtext = a({-href => &std_sub_href('user.pl', 'sessions', "&action=details&lid=$sid")},
		     $sid);
	}
	
	my $flagzero = &u_flag_zero($flags[0]);
        if ($flagzero eq $user::LOCK_WAIT) {
	    $wait = a({-href => &std_sub_href('status.pl',
					      'locks', "&smenu=locks&addr=$wait")},
		      $wait);
	    $flagzero = $flagzero." ".$wait;
        } elsif ($flagzero eq $user::MUTEX_WAIT) {
	    $wait = a({-href => &std_sub_href('status.pl',
					      'locks', "&smenu=latches&addr=$wait")},
		      $wait);
	    $flagzero = $flagzero." ".$wait;
        }  
	
	if ($tout == -1) {
	    $tout = $user::INDEFINITE_WAIT;
	}
	
	print &start_section($title),
	&field_row($user::ADDR,    $addr,
		   $user::ID,      $sidtext),
	&field_row($user::USER,    $user,
		   $user::TTY,     $tty),
	&field_row($user::WAIT,    $wait,
		   $user::TOUT,    $tout),
	&field_row($user::NREADS,  $nreads,
		   $user::NWRITES, $nwrites),
	&field_row($user::LOCKS,   $locks,
		   $user::FLAGS,   $flags),
	&end_section(),

	&start_section(sprintf($user::FLAG_SECTION, $sid, $addr)),
	&start_list($flags[0] => 'LEFT',
		    $flags[1] => 'LEFT',
		    $flags[2] => 'LEFT',
		    $flags[3] => 'LEFT',
		    $flags[4] => 'LEFT',
		    $flags[5] => 'LEFT',
		    $flags[6] => 'LEFT'),
	&list_row(td($flagzero),
		  td(&u_flag_one($flags[1])),
		  td(&u_flag_two($flags[2])),
		  td(&u_flag_three($flags[3])),
		  td(&u_flag_four($flags[4])),
		  td(&u_flag_five($flags[5])),
		  td(&u_flag_six($flags[6]))),
	&end_list($user::NO_FLAGS), end_section;

	# See if we can find some txns

	&show_locks_held($addr);
	&show_locks_needed($addr);
	&show_some_txnovs($addr);
	print &end_section();
    }
    
}

# show the user threads
sub show_threads() {
    if ($Server_Up == 1) {
        my $onstat = &onstat("-u", 5);

        my $active = 0;
	my $total  = 0;
	my $maxcon = 0;

        print &start_section($user::THREADS_SECTION),
        
        &start_list($user::ADDR    => "LEFT",
		    $user::ID      => "LEFT",
		    $user::USER    => "LEFT",
		    $user::TTY     => "LEFT",
		    $user::FLAGS   => "LEFT",
		    $user::WAIT    => "LEFT",
		    $user::TOUT    => "RIGHT",
		    $user::LOCKS   => "RIGHT",
		    $user::NREADS  => "RIGHT",
		    $user::NWRITES => "RIGHT");

        while (<$onstat>) {
            my $line = $_;
            &cvt_in($line);

	    if ($line =~ m/(\d+) $user::ACTIVE_ONSTAT (\d+) $user::TOTAL_ONSTAT (\d+) $user::MAXCON_ONSTAT/) {
		$active = $1;
		$total  = $2;
		$maxcon = $3;
		last;
	    }

            my ($address, $flags, $sessid, $user, $tty, 
                $wait, $tout, $locks, $nreads, $nwrites) = 
                    split(" ", $line); # cvt called
            &cvt_out($address, $flags, $sessid, $user, $tty, 
                     $wait, $tout, $locks, $nreads, $nwrites);
            
            if (defined $nreads and $nreads ne "") {
			
                my @flags = split('', $flags); # i18n ok
                my $flagzero = &u_flag_zero($flags[0]);

                if ($flagzero eq $user::LOCK_WAIT || 
                    $flagzero eq $user::MUTEX_WAIT) {
                    $wait = a({-href => &std_sub_href('status.pl', 
                            'locks', "&smenu=locks&addr=$wait")},
                            $wait);
                }

		my $ses = "";

		if ($sessid == 0) {
		    $ses = $sessid;
		} else {
		    $ses = a({-href=>&std_sub_href("user.pl",
						   "sessions",
						   "&lid=$sessid&action=details")}, $sessid);
		}

                print &list_row(td(a({-href => &std_sub_href("user.pl", 
							     "threads", 
							     "&addr=$address")},
				     $address)),
				td($ses),
				td($user),
				td($tty),
				td($flags), 
				td($wait), 
				td({-align=>'RIGHT'}, $tout),
				td({-align=>'RIGHT'}, $locks),
				td({-align=>'RIGHT'}, $nreads),
				td({-align=>'RIGHT'}, $nwrites));
            }
        }
        print &end_list(),
        &end_section();

	print &start_continuation_section($user::SUMMARY),
	field_row($user::ACTIVE, $active,
		  $user::MAXCON, $maxcon),
	field_row($user::TOTAL,  $total),
	
	&end_section;
    }
}

sub show_session_txn_detail {

    my @txns    = ();
    my @addrs   = ();
    my $thread  = "";
    my $sessid  = param('sessid');
    my $onstat  = &onstat("-u");
    my @threads = extract($onstat, $user::START_THREAD, $user::END_THREAD);

    @threads = match(2, "^$sessid\$", @threads);

    foreach $thread (@threads) {
	&cvt_in($thread);
	my ($address, $flags, $sessid, $user, $tty, 
	    $wait, $tout, $locks, $nreads, $nwrites) = 
		split(" ", $thread); # cvt called
	&cvt_out($address);
	push @addrs, $address;
    }

    # Now make a regex out of those addresses

    my $addrexp = join("|", @addrs);
    
    my $onstat  = &onstat("-x");
    my @txns    = extract($onstat, $user::START_TXN, $user::END_TXN);
    @txns = match(2, "$addrexp", @txns);
    
    &show_some_txns(@txns);
}

sub show_user_txn_detail {

    my $ut      = param('ut');
    my $onstat  = &onstat("-x");
    my @txns    = extract($onstat, $user::START_TXN, $user::END_TXN);

    @txns = match(2, "^$ut\$", @txns);
    
    &show_some_txns(@txns);
}

sub show_txn_detail {

    my $addr = param('addr');
    my $onstat = &onstat("-x");
    my @txns = extract($onstat, $user::START_TXN, $user::END_TXN);
    @txns = match(0, "^$addr\$", @txns);

    if ($#txns > -1) {
	&show_some_txns(@txns);
	
	print p;
	print &start_section("");
	print Tr(td({-colspan=>4},
		    start_form,
		    submit_button($user::KILL_TXN),
		    &std_hiddens,
		    hidden("addr", $addr),
		    &action("killtxn"),
		    end_form
		    ));
	print &end_section();
    } else {
	print &start_section($user::TXN_SECTION),
	&field_row("", $user::NO_TXN_INFO),
	&end_section();
    }
}

sub do_kill_txn {
    my $addr = param('addr');
    my $cmd = "onmode -Z 0x$addr";
    my $output = &run($cmd);
    &show_output($cmd, $output, $Page::NO_DEF_MSG, "user.pl");
}

sub show_some_txns {
    my @txns = @_;
    my $txn  = "";

    foreach $txn (@txns) {
	&cvt_in($txn);
	my ($addr, $flags, $thread, $locks, $log, 
	    $iso, $retries, $coord) = split(' ', $txn); # cvt called
	&cvt_out($addr, $flags, $thread, $locks, $log, 
		 $iso, $retries, $coord);
	
	my @flags = split('', $flags); # i18n ok

	my $sessid = param('sessid');
	my $title = $user::TXN_SECTION;

	if ($sessid ne "") {
	    $title = sprintf($user::SESS_TXN_SECT, $sessid);
	}

	if ($log != 0) {
	    $log = a({-href => &std_sub_href("log.pl",
					     "logical",
					     "&action=details&logfile=$log")},
		     $log);
	}

	print &start_section($title),
	&field_row($user::ADDR,        $addr,
		   $user::THREAD,      a({-href => &std_sub_href("user.pl", 
								 "threads", 
								 "&addr=$thread")},
					 $thread)),
	&field_row($user::LOCKS,       $locks,
		   $user::LOG_BEGIN,   $log),
	&field_row($user::ISO_LEVEL,   $iso,
		   $user::RETRIES,     $retries),
	&field_row($user::COORDINATOR, ($coord eq "") ? "&nbsp;" : $coord,
		   $user::FLAGS,       $flags),
	&end_section(),

	&start_section(sprintf($user::X_FLAG_SECTION, $addr)),
	&start_list($flags[0] => 'LEFT',
		    $flags[1] => 'LEFT',
		    $flags[2] => 'LEFT',
		    $flags[3] => 'LEFT',
		    $flags[4] => 'LEFT'),
	&list_row(td(&x_flag_zero($flags[0])),
		  td(&x_flag_one($flags[1])),
		  td(&x_flag_two($flags[2])),
		  td(&x_flag_three($flags[3])),
		  td(&x_flag_four($flags[4]))),
	&end_list($user::NO_FLAGS),
	&end_section();
    }
    
}

# show the user txns
sub show_txns() {

    &show_some_txnovs();
}
	
sub show_some_txnovs() {

    my ($ut) = @_;

    if ($Server_Up == 1) {
        my $onstat = &onstat("-x");
        
        my @txns = &extract($onstat, $user::START_TXN, $user::END_TXN);
        close($onstat);
	
	if ($ut ne "") {
	    @txns = match(2, "^$ut\$", @txns);
	}
        print &start_section($user::TXNS_SECTION);
        
        print &start_list($user::ADDR        => "LEFT",
			  $user::USERTHREAD  => "LEFT",
                          $user::FLAGS       => "LEFT",
                          $user::LOCKS       => "LEFT",
                          $user::LOG_BEGIN   => "LEFT",
                          $user::ISO_LEVEL   => "LEFT",
                          $user::RETRIES     => "LEFT",
                          $user::COORDINATOR => "LEFT");
        my $i = 0;
        for ($i = 0; $i < @txns; $i++) {
            my $txn = $txns[$i];
            &cvt_in($txn);
            my ($address, $flags, $userthread, $locks, $log, 
                $iso, $retries, $coord) = split(" ", $txn); # cvt called
            &cvt_out($address, $flags, $userthread, 
                     $locks, $log, $iso, $retries, $coord);
            
            if ($coord eq "") {
                $coord = "&nbsp;";
            }
            
	    if ($ut eq "") {
		$userthread = a({-href => &std_sub_href('user.pl', 'threads', "&addr=$userthread")},
				$userthread);
	    }
	    
	    if ($log != 0) {
		$log = a({-href => &std_sub_href("log.pl",
						 "logical",
						 "&action=details&logfile=$log")},
			 $log);
	    }
	    print &list_row(td(a({-href => &std_sub_href("user.pl", "txns", "&addr=$address")},
				 $address)),
			    td($userthread),
			    td($flags), 
			    td($locks),
			    td($log),
			    td($iso),
			    td($retries),
			    td($coord));
        }
        print &end_list($user::NO_TXNS_FOUND);
    	print &end_section();
    }
}
sub show_locks_held {
    my ($al) = @_;

    my $onstat = &onstat("-k");
    my @activelocks = &extract($onstat, $user::START_LOCKS, $user::END_LOCKS);
    close($onstat);

    if ($al ne "") {
        @activelocks = match(2, "^$al\$", @activelocks);
    }

    print &start_section(sprintf($user::LOCKS_HELD_SECTION));

    print &start_list($user::LOCKS_ADDRESS => 'LEFT',
		      $user::LOCKS_WTLIST => 'LEFT',
		      $user::LOCKS_OWNER => 'LEFT',
		      $user::LOCKS_LKLIST => 'LEFT',
		      $user::LOCKS_TYPE => 'LEFT',
		      $user::LOCKS_TBLSNUM => 'LEFT',
		      $user::LOCKS_ROWID => 'LEFT',
		      $user::LOCKS_KEYNUM => 'RIGHT',
		      );
    
    my $i = 0;
    
    for ($i = 0; $i < @activelocks; $i++) {
        my $line = $activelocks[$i];
	&cvt_in($line);
	my ($address, $wtlist, $owner, $lklist, 
	    $type, $tblsnum, $rowid, $keynum) = split(" ", $line); # cvt called
	&cvt_out($address, $wtlist, $owner, $lklist, 
		 $type, $tblsnum, $rowid, $keynum);
	if ($keynum ne "") {
	    if ($rowid eq "0") {
		$rowid = $user::LOCKS_TABLELOCK;
	    } elsif ($rowid =~ m/^(.*)00$/) { # end with 00
		$rowid = $user::LOCKS_PAGELOCK;
	    }
		
	    if ($wtlist ne "0") {
		$wtlist = a({-href => &std_sub_href("user.pl",
						    "threads",
						    "&addr=$wtlist")},
			    $wtlist);
	    }
	    if ($lklist ne "0") {
		$lklist = a({-href => &std_sub_href("status.pl",
						    "locks",
						    "&smenu=locks&addr=$lklist")},
			    $lklist);
	    }
	    
	    print &list_row(td(a({-href => &std_sub_href("status.pl",
							 "locks",
							 "&smenu=locks&addr=$address")},
				 $address)),
			    td($wtlist),
			    td($owner),
			    td($lklist),
			    td($type),
			    td(a({-href => &std_sub_href("status.pl",
							 "tblspaces",
							 "&partnum=$tblsnum")},
				 "0x".$tblsnum)),
			    td($rowid),
			    td({-align=>'RIGHT'}, $keynum)
			    );
	}
    }
    print &end_list($user::LOCKS_HELD_NONE), end_section();
}

sub show_locks_needed {
    my ($al) = @_;

    my $onstat = &onstat("-k");
    my @activelocks = &extract($onstat, $user::START_LOCKS, $user::END_LOCKS);
    close($onstat);

    print &start_section(sprintf($user::LOCKS_NEEDED_SECTION));

    print &start_list($user::LOCKS_ADDRESS => 'LEFT',
		      $user::LOCKS_WTLIST => 'LEFT',
		      $user::LOCKS_OWNER => 'LEFT',
		      $user::LOCKS_LKLIST => 'LEFT',
		      $user::LOCKS_TYPE => 'LEFT',
		      $user::LOCKS_TBLSNUM => 'LEFT',
		      $user::LOCKS_ROWID => 'LEFT',
		      $user::LOCKS_KEYNUM => 'RIGHT',
		      );

    my $i = 0;

    for ($i = 0; $i < @activelocks; $i++) {
        my $line = $activelocks[$i];
	&cvt_in($line);
	my ($address, $wtlist, $owner, $lklist, 
	    $type, $tblsnum, $rowid, $keynum) = split(" ", $line); # cvt called
	&cvt_out($address, $wtlist, $owner, $lklist, 
		 $type, $tblsnum, $rowid, $keynum);
        if ($wtlist ne $al) {
           next;
        }
	if ($keynum ne "") {
	    if ($rowid eq "0") {
		$rowid = $user::LOCKS_TABLELOCK;
	    } elsif ($rowid =~ m/^(.*)00$/)  { # end with 00
		$rowid = $user::LOCKS_PAGELOCK;
	    }
		
	    if ($owner ne $al) {
		$owner = a({-href => &std_sub_href("user.pl",
						   "threads",
						   "&addr=$owner")},
			   $owner);
	    }
	    print &list_row(td(a({-href => &std_sub_href("status.pl",
							 "locks",
							 "&smenu=locks&addr=$address")},
				 $address)),
			    td($wtlist),
			    td($owner),
			    td($lklist),
			    td($type),
			    td(a({-href => &std_sub_href("status.pl",
							 "tblspaces",
							 "&partnum=$tblsnum")},
				 "0x".$tblsnum)),
			    td($rowid),
			    td({-align=>'RIGHT'}, $keynum)
			    );
	}
    }
    print &end_list($user::LOCKS_NEEDED_NONE), end_section;
}

# Show process info
sub show_proc {

    my $pid = param('pid');

    my $info  = &proc_info($pid);
    my @ary  = split(" ", $info);

    print &start_section($user::PROC_DETAIL);
    &cvt_in(@ary);
    
    my $num = $#ary;
    if ($num > 0 and $num < 6) {
	&cvt_out(@ary);
	print 
	    &field_row($user::UID,        $ary[0],
		       $user::TTY,        $ary[3]),
	    &field_row($user::PID,        $ary[1],
		       $user::CMD,        $ary[5]),
	    &field_row($user::STIME,      $ary[2],
		       $user::TIME,       $ary[4]);
	    
    } elsif ($num == 6) {
	print
	    &field_row($user::UID,        $ary[0],
		       $user::TTY,        $ary[4]),
	    &field_row($user::PID,        $ary[1],
		       $user::CMD,        $ary[6]),
	    &field_row($user::STIME,      "$ary[2] $ary[3]",
		       $user::TIME,       $ary[5]);
    } else {
	print &field_row("", $user::NO_PROC_INFO);
    }
    print &end_section();
}

sub main {
    
    
    &print_normal_start($user::TITLE, "user.pl");

    my $action = param('action');
    my $sessid = param('sessid');
    my $addr   = param('addr');
    my $ut     = param('ut');
    
    if (&shm_ok) {
	if ($Submenu eq "sessions") {
	    
	    if ($action eq "details") {
		&show_session_detail();
	    } elsif ($action eq "kill") {
		&do_kill_session();
	    } else {
		&show_sessions();
	    }
	} elsif ($Submenu eq "threads") {
	    if ($addr ne "") {
		&show_thread_detail();                     # then show this thread
	    } elsif ($sessid ne "") {
		&show_session_thread_detail();             # then show the threads of this session
	    } else {      
		&show_threads();                           # then show all threads
	    }
	} elsif ($Submenu eq "txns") {
	    if ($action eq "killtxn") {
		 &do_kill_txn();
	    } elsif ($addr ne "") {
		&show_txn_detail();                        # then show this txn
	    } elsif ($ut ne "") {
		&show_user_txn_detail();                   # then show the threads of this session
	    } elsif ($sessid ne "") {
		&show_session_txn_detail();                # then show the txns of this session
	    } else {      
		&show_txns();                              # then show all txns
	    }
	} elsif ($Submenu eq "proc") {
	    &show_proc();
	}
    }
    
    &print_normal_end();
};

# translate zeroth flag of onstat -u
sub u_flag_zero {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
   
    $msg = $user::DASH        if $flag =~ /^-$/;
    $msg = $user::BUFFER_WAIT if $flag =~ /^B$/;
    $msg = $user::CHECK_WAIT  if $flag =~ /^C$/;
    $msg = $user::LOG_WAIT    if $flag =~ /^G$/;
    $msg = $user::LOCK_WAIT   if $flag =~ /^L$/;
    $msg = $user::MUTEX_WAIT  if $flag =~ /^S$/;
    $msg = $user::TXN_WAIT    if $flag =~ /^T$/;
    $msg = $user::COND_WAIT   if $flag =~ /^Y$/;
    $msg = $user::CLEAN_WAIT  if $flag =~ /^X$/;
    return $msg;
}


# translate 1st flag of onstat -u
sub u_flag_one {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH           if $flag =~ /^-$/;
    $msg = $user::ACTIVE_IO_FAIL if $flag =~ /^\*$/;
    return $msg;
}

# translate 2nd flag of onstat -u
sub u_flag_two {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH           if $flag =~ /^-$/;
    $msg = $user::DBSPACE_BACKUP if $flag =~ /^A$/;
    $msg = &x_flag_two($flag);
    return $msg;
}

# translate 3rd flag of onstat -u
sub u_flag_three {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH    if $flag =~ /^-$/;
    $msg = $user::PRIMARY if $flag =~ /^P$/;
    return $msg;
}

# translate 4th flag of onstat -u
sub u_flag_four {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH    if $flag =~ /^-$/;
    $msg = $user::READING if $flag =~ /^R$/;
    $msg = $user::XAPREP  if $flag =~ /^X$/;
    return $msg;
}

# translate 5th flag of onstat -u
sub u_flag_five {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH    if $flag =~ /^-$/;
    return $msg;
}

# translate 6th flag of onstat -u
sub u_flag_six {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH     if $flag =~ /^-$/;
    $msg = $user::BCLEANER if $flag =~ /^B$/;
    $msg = $user::TERM     if $flag =~ /^C$/;
    $msg = $user::DAEMON   if $flag =~ /^D$/;
    $msg = $user::PCLEANER if $flag =~ /^F$/;
    $msg = $user::MONITOR  if $flag =~ /^M$/;
    return $msg;
}

# translate 0th flag of onstat -x
sub x_flag_zero {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH        if $flag =~ /^-$/;
    $msg = $user::ATTACHED    if $flag =~ /^A$/;
    $msg = $user::XA_SUSP     if $flag =~ /^S$/;
    $msg = $user::XA_WAIT     if $flag =~ /^C$/;
    return $msg;
}

# translate 1st flag of onstat -x
sub x_flag_one {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH           if $flag =~ /^-$/;
    return $msg;
}

# translate 2nd flag of onstat -x
sub x_flag_two {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH           if $flag =~ /^-$/;
    $msg = $user::BEGIN_WORK     if $flag =~ /^B$/;
    $msg = $user::STAR_PREP      if $flag =~ /^P$/;
    $msg = $user::XA_PREP        if $flag =~ /^X$/;
    $msg = $user::COMMITTED      if $flag =~ /^C$/;
    $msg = $user::ROLLBACK       if $flag =~ /^R$/;
    $msg = $user::HEURISTIC      if $flag =~ /^H$/;
    return $msg;
}

# translate 3rd flag of onstat -x
sub x_flag_three {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH    if $flag =~ /^-$/;
    return $msg;
}

# translate 4th flag of onstat -x
sub x_flag_four {
    my ($flag) = @_;
    my $msg    = $user::UNEXPECTED;
    
    $msg = $user::DASH    if $flag =~ /^-$/;
    $msg = $user::GLOBAL  if $flag =~ /^G$/;
    $msg = $user::COORD   if $flag =~ /^C$/;
    $msg = $user::SUBORD  if $flag =~ /^S$/;
    $msg = $user::BOTH    if $flag =~ /^B$/;
    return $msg;
}

