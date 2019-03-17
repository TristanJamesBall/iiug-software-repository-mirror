#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::status;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

&main();

1;

sub show_onstat_output {
    my ($option, $skip) = @_;
    my $onstat = &onstat($option, $skip);

    print &start_output();
    while (<$onstat>) {
	&cvt_out($_);
	print $_;
    }
    print &end_output();
    
}

sub show_iov {
    my $onstat = &onstat("-g iov", 5);
    my $line = "";
    my @headers = ($status::VPCLASS => 'LEFT',
		   $status::VP => 'LEFT',
		   $status::AIO_STATE => 'CENTER',
		   $status::AIO_IO => 'RIGHT',
		   $status::AIO_TOTALOPS => 'RIGHT',
		   $status::AIO_DISKREAD => 'RIGHT',
		   $status::AIO_DISKWRITE => 'RIGHT',
		   $status::AIO_DISKCOPY => 'RIGHT',
		   $status::AIO_WAKEUPS => 'RIGHT',
		   $status::AIO_IOWUP => 'RIGHT',
		   );
    if ($Major_Version == 8 && $Minor_Version != 21) {
        push(@headers,$status::AIO_POLLTRIES => 'RIGHT',
		      $status::AIO_POLLFND => 'RIGHT',
		      $status::AIO_KAIOPEND => 'RIGHT');
    }

    print &start_list(@headers);
    while ($line = <$onstat>) {
	&cvt_in($line);
	chomp $line;
	next if $line eq "";
	my ($class, $id, $state, $io, $totalops, $dskread, $dskwrite, $dskcopy, $wakeups, $iowup, $polltries, $pollfound, $kaio_pend) = split(" ", $line); # cvt called
	&cvt_out($class, $id, $state, $io, $totalops, $dskread, $dskwrite, $dskcopy, $wakeups, $iowup, $polltries, $pollfound, $kaio_pend);
	my @cells = (td($class),
			td($id),
			td({-align=>'CENTER'}, $state),
			td({-align=>'RIGHT'}, $io),
			td({-align=>'RIGHT'}, $totalops),
			td({-align=>'RIGHT'}, $dskread),
			td({-align=>'RIGHT'}, $dskwrite),
			td({-align=>'RIGHT'}, $dskcopy),
			td({-align=>'RIGHT'}, $wakeups),
			td({-align=>'RIGHT'}, $iowup));
	if ($Major_Version == 8 && $Minor_Version != 21) {
	    push(@cells, (
			  td({-align=>'RIGHT'}, $polltries),
			  td({-align=>'RIGHT'}, $pollfound),
			  td({-align=>'RIGHT'}, $kaio_pend)));
	}		
	print &list_row(@cells);
    }
    print &end_list($status::NO_VPS);
}

sub show_iog {
    my $onstat = &onstat("-g iog", 4);

    my $line = <$onstat>;
    
    my ($aio, $aiostuff) = split(" ", $line);

    my $line = <$onstat>;
    
    my ($openfiles, $ofstuff) = split(" ", $line);

    print &field_row($status::AIO_CLASSES, $aio,
		     $status::AIO_FILES, $openfiles);
    my $line = <$onstat>;
    
    my ($maxfiles, $mfstuff) = split(" ", $line);
    print &field_row($status::AIO_MAXFILES, $maxfiles);
}

sub show_iof {
    my $onstat = &onstat("-g iof", 5);
    my $line = "";
    print &start_list($status::AIO_GFD => 'LEFT',
		      $status::AIO_PATHNAME => 'LEFT',
		      $status::AIO_TOTALOPS => 'RIGHT',
		      $status::AIO_DISKREAD => 'RIGHT',
		      $status::AIO_DISKWRITE => 'RIGHT',
		      $status::AIO_IO => 'RIGHT',
		      );
    while ($line = <$onstat>) {
	&cvt_in($line);
	chomp $line;
	next if $line eq "";
	my ($gfd, $pathname, $totalops, $dskread, $dskwrite, $io) = split(" ", $line); # cvt called
	&cvt_out($gfd, $pathname, $totalops, $dskread, $dskwrite, $io);
	print &list_row(td($gfd),
			td($pathname),
			td({-align=>'RIGHT'}, $totalops),
			td({-align=>'RIGHT'}, $dskread),
			td({-align=>'RIGHT'}, $dskwrite),
			td({-align=>'RIGHT'}, $io),
			);
    }
    print &end_list($status::NO_VPS);
}

sub show_ioq {
    my $onstat = &onstat("-g ioq", 5);
    my $line = "";
    print &start_list($status::AIO_NAME => 'LEFT',
		      $status::AIO_ID => 'LEFT',
		      $status::AIO_LENGTH => 'RIGHT',
		      $status::AIO_MAXLEN => 'RIGHT',
		      $status::AIO_TOTALOPS => 'RIGHT',
		      $status::AIO_DISKREAD => 'RIGHT',
		      $status::AIO_DISKWRITE => 'RIGHT',
		      $status::AIO_DISKCOPY => 'RIGHT',
		      );

    while ($line = <$onstat>) {
	&cvt_in($line);
	chomp $line;
	next if $line eq "";
	my ($name, $id, $len, $maxlen, $totalops, $dskread, $dskwrite, $dskcopy) = split(" ", $line); # cvt called
	&cvt_out($name, $id, $len, $maxlen, $totalops, $dskread, $dskwrite, $dskcopy);
	print &list_row(td($name),
			td($id),
			td({-align=>'RIGHT'}, $len),
			td({-align=>'RIGHT'}, $maxlen),
			td({-align=>'RIGHT'}, $totalops),
			td({-align=>'RIGHT'}, $dskread),
			td({-align=>'RIGHT'}, $dskwrite),
			td({-align=>'RIGHT'}, $dskcopy),
			);
    }
    print &end_list($status::NO_QUEUES);
    

}

sub show_iob {
    &show_onstat_output("-g iob", 2);
}

sub show_aio {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "ioq";
    }

    my @items = 0;
    push(@items, &section_menu_item("status.pl", "ioq", "", $status::IOQ_STATUS));
    push(@items, &section_menu_item("status.pl", "iog", "", $status::IOG_STATUS));
    push(@items, &section_menu_item("status.pl", "iov", "", $status::IOV_STATUS));
    push(@items, &section_menu_item("status.pl", "iof", "", $status::IOF_STATUS));
    push(@items, &section_menu_item("status.pl", "iob", "", $status::IOB_STATUS));

    print &start_section($status::AIO_SECTION);
    
    &section_menu($detail, @items);

    if ($detail eq "iov") {
	&show_iov();
    } elsif ($detail eq "iog") {
	&show_iog();
    } elsif ($detail eq "iof") {
	&show_iof();
    } elsif ($detail eq "ioq") {
	&show_ioq();
    } elsif ($detail eq "iob") {
	&show_iob();
    } else {
	print em("Unknown option $detail");
    }
    print &end_section();

}

sub show_buffers_common {
    my ($onstat, $empty_msg) = @_;

    my @buffers = &extract($onstat, $status::BUF_START_EXTRACT, $status::BUF_END_EXTRACT);
    my $line = $_;
    &cvt_in($line);
    my ($modified, $resident, $total, $buckets, $buffersize) = ();

    # No resident field in 8.21 & 7.2x
    if (($Major_Version == 7 && $Minor_Version <= 24) ||
	($Major_Version == 8 && $Minor_Version == 21)) {
        ($modified, $total, $buckets, $buffersize) = split(",", $line); #cvt called
    } else {
        ($modified, $resident, $total, $buckets, $buffersize) = split(",", $line); #cvt called
    }

    my $stuff = "";
    
    ($modified, $stuff) = split(" ", $modified); #cvt called
    ($resident, $stuff) = split(" ", $resident); #cvt called
    ($total, $stuff) = split(" ", $total); #cvt called
    ($buckets, $stuff) = split(" ", $buckets); #cvt called
    ($buffersize, $stuff) = split(" ", $buffersize); #cvt called

    &cvt_out($modified, $resident, $total, $buckets, $buffersize);

    # No resident field in 8.21 & 7.2x
    if (($Major_Version == 7 && $Minor_Version <= 24) || 
    	($Major_Version == 8 && $Minor_Version == 21)) {
         print &field_row($status::BUF_MODIFIED, $modified);
    } else {
         print &field_row($status::BUF_MODIFIED, $modified, $status::BUF_RESIDENT, $resident);
    }

    print &field_row($status::LRU_TOTAL, $total, $status::LRU_BUCKETS, $buckets);
    print &field_row($status::LRU_BUFFER_SIZE, $buffersize);

    print &start_list($status::BUF_ADDRESS=>'LEFT',
		      $status::BUF_FLAGS=>'CENTER',
		      $status::BUF_PAGENUM=>'LEFT',
		      $status::BUF_MEMADDR=>'LEFT',
		      $status::BUF_NSLOTS=>'LEFT',
		      $status::BUF_PGFLGS=>'CENTER',
		      $status::BUF_XFLGS=>'CENTER',
		      $status::BUF_OWNER=>'CENTER',
		      $status::BUF_WAITLIST=>'LEFT');
    my $i = 0;
    for ($i = 0;$i < @buffers; $i++) {
	my ($address, $flags, $pagenum, $memaddr, $nslots, $pgflgs, $xflgs, $owner, $waitlist) = split(" ", $buffers[$i]); #cvt called

	&cvt_out($address, $flags, $pagenum, $memaddr, $nslots, $pgflgs, $xflgs, $owner, $waitlist);

	print &list_row(
			td($address),
			td({-align=>'CENTER'}, $flags),
			td($pagenum),
			td($memaddr),
			td($nslots),
			td({-align=>'CENTER'}, $pgflgs),
			td({-align=>'CENTER'}, $xflgs),
			td({-align=>'CENTER'}, $owner),
			td($waitlist),
			);
    }
    print &end_list($empty_msg);
}

sub show_buffers_inuse {
    my $onstat = &onstat("-b", 2);
    &show_buffers_common($onstat, $status::BUF_NO_INUSE);
}

sub show_buffers_hash {
    &show_onstat_output("-h", 2);
}

sub show_buffers_all {
    my $onstat = &onstat("-B", 2);
    &show_buffers_common($onstat, $status::BUF_NONE);
}

sub show_buffers_part {
    if (($Major_Version == 8 && $Minor_Version == 21) ||
	   ($Major_Version == 7 && $Minor_Version <= 24)) {
	print &wrong_version();
    } else {
    	&show_onstat_output("-P", 2);
    }
}

sub show_buffers_btree {
    &show_onstat_output("-C", 2);
}

sub show_buffers_page {
    &show_onstat_output("-F", 2);
}

sub show_buffers_lru {
    my $onstat = &onstat("-R", 2);
    my @queues = &extract($onstat, $status::LRU_START_EXTRACT, $status::LRU_END_EXTRACT);
    my $line = $_;
    &cvt_in($line);
    my ($dirty, $queued, $total, $buckets, $buffersize) = split(",", $line); #cvt called

    my $stuff = "";
    
    ($dirty, $stuff) = split(" ", $dirty); #cvt called
    ($queued, $stuff) = split(" ", $queued); #cvt called
    ($total, $stuff) = split(" ", $total); #cvt called
    ($buckets, $stuff) = split(" ", $buckets); #cvt called
    ($buffersize, $stuff) = split(" ", $buffersize); #cvt called

    &cvt_out($dirty, $queued, $total, $buckets, $buffersize);

    print &field_row($status::LRU_DIRTY, $dirty, $status::LRU_QUEUED, $queued);
    print &field_row($status::LRU_TOTAL, $total, $status::LRU_BUCKETS, $buckets);
    print &field_row($status::LRU_BUFFER_SIZE, $buffersize);

    print &start_list($status::LRU_FREE_QUEUE=>'LEFT',
		      $status::LRU_WITH_FEWEST=>'CENTER',
		      $status::LRU_LENGTH=>'RIGHT',
		      $status::LRU_USED=>'CENTER',
		      $status::LRU_MODIFIED_QUEUE=>'LEFT',
		      $status::LRU_BEING_CLEANED=>'CENTER',
		      $status::LRU_LENGTH=>'RIGHT',
		      $status::LRU_USED=>'CENTER',
		      $status::LRU_PAIR_TOTAL=>'RIGHT');
    my $i = 0;
    for ($i = 0;$i < @queues; $i+=2) {
	my ($id, $type, $total, $percent, $length) = split(" ", $queues[$i]); #cvt called
	
	if (($Major_Version == 8 && $Minor_Version == 21) || 
	    ($Major_Version == 7 && $Minor_Version <= 24)) {
            my $temp = $total;
	    $total = $length;
	    $length = $temp;
	}
	my ($did, $dtype, $dpercent, $dlength) = split(" ", $queues[$i+1]); #cvt called
	if (($Major_Version == 8 && $Minor_Version == 21) || 
	    ($Major_Version == 7 && $Minor_Version <= 24)) {
            my $temp = $dpercent;
	    $dpercent = $dlength;
	    $dlength = $temp;
        }

	if ($type eq "F") {
	    $type = $UI::YES;
	} else {
	    $type = $UI::NBSP;
	}
	if ($dtype eq "M") {
	    $dtype = $UI::YES;
	} else {
	    $dtype = $UI::NBSP;
	}

	&cvt_out($id, $type, $length, $percent, 
		 $did, $dtype, $dlength, $dpercent, $total);

	print &list_row(
			td($id),
			td({-align=>'CENTER'}, $type),
			td({-align=>'RIGHT'}, $length),
			td({-align=>'CENTER'}, &bar_graph($percent)),
			td($did),
			td({-align=>'CENTER'}, $dtype),
			td({-align=>'RIGHT'}, $dlength),
			td({-align=>'CENTER'}, &bar_graph($dpercent)),
			td({-align=>'RIGHT'}, $total),
			);
    }
    print &end_list($status::LRU_NO_QUEUES);
}

sub show_buffers_shwt {
    &show_onstat_output("-X", 2);
}


sub show_buffers {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "lru";
    }

    print &start_section($status::BUFFERS_SECTION);
    
    my @items = 0;
    push(@items, &section_menu_item("status.pl", "lru", "", $status::BUF_LRU_STATUS));
    push(@items, &section_menu_item("status.pl", "inuse", "", $status::BUF_INUSE_STATUS));
    push(@items, &section_menu_item("status.pl", "all", "", $status::BUF_ALL_STATUS));
    push(@items, &section_menu_item("status.pl", "hash", "", $status::BUF_HASH_STATUS));
    if (($Major_Version == 7 and $Minor_Version >= 30) or
	($Major_Version == 8 and $Minor_Version >= 30) or
	($Major_Version == 9)) {
	push(@items, &section_menu_item("status.pl", "part", "", $status::BUF_PART_STATUS));
    }
    push(@items, &section_menu_item("status.pl", "btree", "", $status::BUF_TREE_STATUS));
    push(@items, &section_menu_item("status.pl", "page", "", $status::BUF_PAGE_STATUS));
    push(@items, &section_menu_item("status.pl", "shwt", "", $status::BUF_SHWT_STATUS));

    &section_menu($detail, @items);

    if ($detail eq "inuse") {
	&show_buffers_inuse();
    } elsif ($detail eq "hash") {
	&show_buffers_hash();
    } elsif ($detail eq "all") {
	&show_buffers_all();
    } elsif ($detail eq "part") {
	&show_buffers_part();
    } elsif ($detail eq "btree") {
	&show_buffers_btree();
    } elsif ($detail eq "page") {
	&show_buffers_page();
    } elsif ($detail eq "lru") {
	&show_buffers_lru();
    } elsif ($detail eq "shwt") {
	&show_buffers_shwt();
    } else {
	print em("Unknown option $detail");
    }
    print &end_section();
}

sub show_locks {

    my ($al) = @_;

    my $onstat = &onstat("-k", 2);
    my @activelocks = &extract($onstat, $status::START_LOCKS, $status::END_LOCKS);
    close($onstat);

    if ($al ne "") {
       @activelocks = match(2, "^$al\$", @activelocks);
    }
    print &start_list($status::LOCKS_ADDRESS => 'LEFT',
		      $status::LOCKS_WTLIST => 'LEFT',
		      $status::LOCKS_OWNER => 'LEFT',
		      $status::LOCKS_LKLIST => 'LEFT',
		      $status::LOCKS_TYPE => 'LEFT',
		      $status::LOCKS_TBLSNUM => 'LEFT',
		      $status::LOCKS_ROWID => 'LEFT',
		      $status::LOCKS_KEYNUM => 'RIGHT',
		      );

    my $i = 0;

    for ($i = 0; $i < @activelocks; $i++) {
        my $line = $activelocks[$i];
	&cvt_in($line);
	my ($address, $wtlist, $owner, $lklist, $type, $tablenum, $rowid, $keynum) = split(" ", $line); # cvt called
	&cvt_out($address, $wtlist, $owner, $lklist, $type, $tablenum, $rowid, $keynum);
	if ($keynum ne "") {
	    if ($rowid eq "0") {
		$rowid = $status::LOCKS_TABLELOCK;
	    } elsif ($rowid =~ m/^(.*)00$/)  { # end with 00
		$rowid = $status::LOCKS_PAGELOCK;
	    }
		
	    if ($tablenum ne "") {
		$tablenum = a({-href => &std_sub_href("status.pl",
						      "tblspaces",
						      "&partnum=$tablenum")},
			      "0x".$tablenum);
	    }
	    if ($wtlist ne "0") {
		$wtlist = a({-href => &std_sub_href("user.pl",
						    "threads",
						    "&addr=$wtlist")},
			    $wtlist);
	    }
	    if ($owner ne "0") {
		$owner = a({-href => &std_sub_href("user.pl",
						   "threads",
						   "&addr=$owner")},
			   $owner);
	    }
	    
	    print &list_row(
			    td(a({-href => &std_sub_href("status.pl",
							 "locks",
							 "&smenu=locks&addr=$address")},
				 $address)),
			    td($wtlist),
			    td($owner),
			    td($lklist),
			    td($type),
			    td($tablenum),
			    td($rowid),
			    td({-align=>'RIGHT'}, $keynum)
			    );
	}
    }
    print &end_list($status::LOCKS_NO_ACTIVE);
}

sub show_spin_locks {
    &show_onstat_output("-g spi", 2);
}

sub show_latches {

    my ($al) = @_;

    my $onstat = &onstat("-s", 2);
    my @activelatches = &extract($onstat, $status::START_LATCHES, $status::END_LATCHES);
    close($onstat);

    if ($al ne "") {
       @activelatches = match(2, "^$al\$", @activelatches);
    }
    print &start_list($status::LATCHES_NAME => 'LEFT',
		      $status::LATCHES_ADDRESS => 'LEFT',
		      $status::LATCHES_LOCK => 'LEFT',
		      $status::LATCHES_WAIT => 'LEFT',
		      $status::LATCHES_THREAD => 'LEFT',
		      );

    my $i = 0;

    for ($i = 0; $i < @activelatches; $i++) {
        my $line = $activelatches[$i];
	&cvt_in($line);
	my ($name, $address, $lock, $wait, $tcb) = split(" ", $line); # cvt called
	&cvt_out($name, $address, $lock, $wait, $tcb);
	if ($tcb ne "")
	{
            $name = &latch_name($name);

            $address = a({-href => &std_sub_href("status.pl",
                                               "locks",
                                               "&smenu=latches&addr=$address")},
                                               $address);
            
            if ($wait ne "0") {
                $wait = a({-href => &std_sub_href("user.pl",
                                    "threads",
                                    "&addr=$wait")},
                                    $wait);
             
            }

            print &list_row(td($name),
                            td($address),
                            td($lock),
                            td($wait),
                            td($tcb),
                            );
        }
    }
    print &end_list($status::LATCHES_NO_ACTIVE);
}

sub show_locks_latches {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "locks";
    }

    print &start_section($status::LOCKS_LATCHES_SECTION);
    
    my @items = 0;
    push(@items, &section_menu_item("status.pl", "locks", "", $status::LOCKS_STATUS));
    push(@items, &section_menu_item("status.pl", "spin", "", $status::SPIN_STATUS));
    push(@items, &section_menu_item("status.pl", "latches", "", $status::LATCHES_STATUS));

    &section_menu($detail, @items);

    if ($detail eq "locks") {
	&show_locks();
    } elsif ($detail eq "spin") {
	&show_spin_locks();
    } elsif ($detail eq "latches") {
	&show_latches();
    } else {
	print em("Unknown option $detail");
    }
    print &end_section();

}

sub show_mutexes {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "lmx";
    }

    print &start_section($status::MUX_SECTION);
    
    my @items = 0;
    push(@items, &section_menu_item("status.pl", "lmx", "", $status::MUX_LOCKED_STATUS));
    push(@items, &section_menu_item("status.pl", "wmx", "", $status::MUX_WAITERS_STATUS));
    push(@items, &section_menu_item("status.pl", "con", "", $status::MUX_COND_STATUS));
    if ($Major_Version == 8 && $Minor_Version != 21) {
       push(@items, &section_menu_item("status.pl", "rwm", "", $status::MUX_RW_STATUS));
    }

    &section_menu($detail, @items);

    &show_onstat_output("-g $detail", 2);

    print &end_section();

}

sub show_net {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "ntu";
    }

    print &start_section($status::NET_SECTION);
    
    my @items = 0;
    push(@items, &section_menu_item("status.pl", "ntu", "", $status::NET_PROFILE_STATUS));
    push(@items, &section_menu_item("status.pl", "ntt", "", $status::NET_ACCESS_STATUS));
    push(@items, &section_menu_item("status.pl", "ntm", "", $status::NET_MSG_STATUS));
    push(@items, &section_menu_item("status.pl", "ntd", "", $status::NET_DISPATCH_STATUS));
    push(@items, &section_menu_item("status.pl", "nss", "", $status::NET_SHMEM_STATUS));
    if ($Major_Version != 9) {
	push(@items, &section_menu_item("status.pl", "nsd", "", $status::NET_DATA_STATUS));
    }
    push(@items, &section_menu_item("status.pl", "nsc", "", $status::NET_CLIENT_STATUS));

    &section_menu($detail, @items);

    &show_onstat_output("-g $detail", 2);

    print &end_section();
}

# Sub-section:  Tablespaces
sub show_tblspaces() {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "active";
    }

    print &start_section($tblspace::TBLSPACES_SECTION);
    
    my @items = 0;
    push(@items, &section_menu_item("status.pl", "active", "", $tblspace::ACTIVE));
    push(@items, &section_menu_item("status.pl", "all", "", $tblspace::ALL));

    &section_menu($detail, @items);

    my $cmd;
    my $mintablenum = hex("10001");

    if ($detail eq "all") {
        $cmd = "-T";
    } else {
        $cmd = "-t";
    }

    if ($Server_Up == 1) {
	my $onstat = &onstat($cmd, 5);
	
        print &start_list($tblspace::COUNTER => "LEFT",
			  $tblspace::FLAGS => "LEFT",
			  $tblspace::USAGE => "LEFT",
			  $tblspace::TABLENUM => "LEFT",
			  $tblspace::PHYSADDR => "LEFT",
			  $tblspace::NPAGES => "RIGHT",
			  $tblspace::NUSED => "RIGHT");
        while (<$onstat>) {
            my $line = $_;
	    &cvt_in($line);

            my ($counter, $address, $flags, $usage, $tablenum, $lockid, 
                $physaddr, $npages, $nused, $npdata, $nrows, $nextns, 
                $residents);

            if ($Major_Version == 8 && $Minor_Version >= 30) {
                ($counter, $address, $flags, $usage, $tablenum, $lockid, 
                 $physaddr, $npages, $nused, $npdata, $nrows, $nextns) = 
                    split(" ", $line); # cvt called

                &cvt_out($counter, $address, $flags, $usage, $tablenum, $lockid,
                         $physaddr, $npages, $nused, $npdata, $nrows, $nextns);
	    } elsif (($Major_Version == 9) || 
                     ($Major_Version == 7 && $Minor_Version >= 30)) { 
                ($counter, $address, $flags, $usage, $tablenum, $physaddr, 
                 $npages, $nused, $npdata, $nrows, $nextns, $residents) = 
                    split(" ", $line); # cvt called

                &cvt_out($counter, $address, $flags, $usage, $tablenum, 
                         $physaddr, $npages, $nused, $npdata, $nrows, 
                         $nextns, $residents);
            } else {
                ($counter, $address, $flags, $usage, $tablenum, 
                 $physaddr, $npages, $nused, $npdata, $nrows, $nextns) = 
                    split(" ", $line); # cvt called

                &cvt_out($counter, $address, $flags, $usage, $tablenum, 
                         $physaddr, $npages, $nused, $npdata, $nrows, $nextns);
            }
	    
            if (defined $counter and $counter ne "" and $tablenum ne "") {
		my $flagsdesc = "";
		if ($flags & "0x01") {
		    $flagsdesc = "Busy";
		}
		if ($flags & "0x02") {
		    if ($flagsdesc ne "") {
			$flagsdesc = $flagsdesc . ", ";
		    }
		    $flagsdesc = $flagsdesc . "Dirty";
		}
		if ($flagsdesc eq "") {
		    $flagsdesc = "-";
		}
                if ($tablenum ne "") {
                    if (hex($tablenum) >= $mintablenum) {  # less than 0x100001
                        $tablenum = a({-href => &std_sub_href("status.pl",
                                    "tblspaces",
                                    "&partnum=$tablenum")},
                                    "0x".$tablenum);
                    } else {  # no link
                        $tablenum = "0x".$tablenum;
                    }
                }
		print &list_row(td($counter),
				td($flagsdesc),
				td($usage),
				td($tablenum),
				td($physaddr),
				td({-align=>"RIGHT"}, $npages),
				td({-align=>"RIGHT"}, $nused));
            }
        }
	
	print &end_list(),
    }

    print &end_section();
}

sub show_thd_active {
    &show_thd_really("-g act");
}

sub show_thd_waiting {
    &show_thd_really("-g wai");
}

sub show_thd_ready {
    &show_thd_really("-g rea");
}

sub show_thd_sleeping {
    my $onstat = &onstat("-g sle", 3);
    
    my $line = <$onstat>;
    my ($label1, $value1) = split(":", $line);
    $value1 = "&nbsp;" unless $value1 ne "";

    my $label2 = "";
    my $value2 = "";

    if ($Major_Version == 8 && $Minor_Version > 21) {
	my $line = <$onstat>;
	($label2, $value2) = split(":", $line);
	$value2 = "&nbsp;" unless $value2 ne "";
    }
    print &field_row($label1, $value1, $label2, $value2);

    &skip($onstat, 1);

    print &start_list($status::TID => 'LEFT',
		      $status::VP => 'LEFT',
		      $status::RSTCB => 'LEFT',
		      $status::NAME => 'LEFT',
		      $status::TIME => 'RIGHT');

    while ($line = <$onstat>) {
	chomp $line;
	last if $line eq "";
	$line =~ s/Cosvr Avail Mgr/Cosvr_Avail_Mgr/;
	my ($tid, $vproc, $rsamtcb, $name, $time) = split(" ", $line);
        if ($rsamtcb ne "0")
        {
	    $rsamtcb = a({-href => &std_sub_href("user.pl",
					     "threads",
					     "&addr=$rsamtcb")},
		     $rsamtcb);
        }
	print &list_row(td(a({-href=>&std_href("status.pl", "&tid=$tid")}, $tid)),
			td($vproc),
			td($rsamtcb),
			td($name),
			td({-align=>'RIGHT'}, $time));
    }
    print &end_list($status::NO_THD_SLEEPING);
}

sub show_thd_profiles {
    &show_onstat_output("-g tpf", 2);
}

sub show_thd_stack {
    my $onstat = &onstat("-g sts", 2);
    my @threads = &extract($onstat, $status::STS_START);
    print &start_list(
		      $status::TID=>'LEFT',
		      $status::TOTAL_BYTES=>'RIGHT',
		      $status::MAX_USED=>'CENTER',
		      $status::CUR_USED=>'CENTER',
		      $status::NAME=>'LEFT',
		      );
    my $i = 0;
    for ($i = 0; $i <@threads; $i++) {
	my ($tid, $total, $max, $mpct, $cur, $curpct, $name) = split(" ", $threads[$i], 7); #cvt called
	if ($tid ne "") {
	    &cvt_out($tid, $total, $max, $mpct, $cur, $curpct, $name);
	    print &list_row(td(a({-href=>&std_href("status.pl", "&tid=$tid")}, $tid)),
			    td({-align=>'RIGHT'}, $total),
			    td({-align=>'CENTER'}, &bar_graph($mpct)),
			    td({-align=>'CENTER'}, &bar_graph($curpct)),
			    td($name)
			    );
	}
    }
    print &end_list();

		     
}

sub show_thd_all {
    &show_thd_really("-g ath");
}

sub show_thd_really {
    my ($option) = @_;

    my $skip = 5;

    #extra blank line in 8.21 & 7.2x
    if (($Major_Version == 8 && $Minor_Version == 21) ||
	($Major_Version == 7 && $Minor_Version <= 24)) {
       $skip = 6;
    }
    my $onstat = &onstat($option, $skip);

    print &start_list($status::TID         => 'LEFT',
		      $status::TCB         => 'LEFT',
		      $status::RSTCB       => 'LEFT',
		      $status::PRTY        => 'LEFT',
		      $status::STATUS      => 'LEFT',
		      $status::VPDASHCLASS => 'LEFT',
		      $status::NAME        => 'LEFT');

    my $line = "";

    while ($line = <$onstat>) {
	chomp $line;
	last if $line eq "";
	&cvt_in($line);
	$line =~ s/${status::SLEEPING}\s*/${status::SLEEPING}_/g;
        $line =~ s/${status::SECS}\s*/${status::SECS}_/g;
        $line =~ s/${status::COND}\s*/${status::COND}_/g;
        $line =~ s/${status::WAIT}\s*/${status::WAIT}_/g;
        my ($tid, $tcb, $rstcb, $prty, $status, $vpclass, $name) =
          split(' ', $line, 7); # cvt called
        $status =~ s/_/ /g;
        &cvt_out($tid, $tcb, $rstcb, $prty, $status, $vpclass, $name);
        if ($rstcb ne "0")
        {
	    $rstcb = a({-href => &std_sub_href("user.pl",
					     "threads",
					     "&addr=$rstcb")},
		     $rstcb);
        }
        print &list_row(td(a({-href=>&std_href("status.pl", "&tid=$tid")}, $tid)),
			td($tcb),
			td($rstcb),
			td($prty),
			td($status),
			td($vpclass),
			td($name));
    }
    print &end_list($status::NO_THREADS);
}

sub show_a_thread {
    my $tid = param('tid');
    print &start_section($status::STACK_TRACE);
    show_onstat_output("-g stk $tid", 2);
    print &end_section(1);
}

sub show_threads {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "active";
    }

    print &start_section($status::THD_SECTION);
    
    my @items = 0;
    push(@items, &section_menu_item("status.pl", "active", "", $status::THD_ACTIVE_STATUS));
    push(@items, &section_menu_item("status.pl", "waiting", "", $status::THD_WAITING_STATUS));
    push(@items, &section_menu_item("status.pl", "ready", "", $status::THD_READY_STATUS));
    push(@items, &section_menu_item("status.pl", "sleeping", "", $status::THD_SLEEPING_STATUS));
    push(@items, &section_menu_item("status.pl", "profiles", "", $status::THD_PROFILES_STATUS));
    push(@items, &section_menu_item("status.pl", "sts", "", $status::THD_STACK_STATUS));
    push(@items, &section_menu_item("status.pl", "ath", "", $status::THD_ALL_STATUS));

    &section_menu($detail, @items);

    if ($detail eq "active") {
	&show_thd_active();
    } elsif ($detail eq "waiting") {
	&show_thd_waiting();
    } elsif ($detail eq "ready") {
	&show_thd_ready();
    } elsif ($detail eq "sleeping") {
	&show_thd_sleeping();
    } elsif ($detail eq "profiles") {
	&show_thd_profiles();
    } elsif ($detail eq "sts") {
	&show_thd_stack();
    } elsif ($detail eq "ath") {
	&show_thd_all();
    } else {
	print em("Unknown option $detail");
    }
    print &end_section();
}

sub show_partition_profile {
    &show_onstat_output("-g ppf", 2);
}

sub show_partition_call {
    if ($Major_Version == 8) {
	&show_onstat_output("-g ptc", 2);
    } else {
	print &wrong_version();
    }
}

sub show_partitions {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "profile";
    }

    print &start_section($status::PARTITION_SECTION);
    
    my @items = 0;
    push(@items, &section_menu_item("status.pl", "profile", "", $status::PARTITION_PROFILE_STATUS));

    if ($Major_Version == 8 && $Minor_Version != 21) {
        push(@items, &section_menu_item("status.pl", "call", "", $status::PARTITION_CALL_STATUS));
    }

    &section_menu($detail, @items);

    if ($detail eq "profile") {
	&show_partition_profile();
    } elsif ($detail eq "call") {
	&show_partition_call();
    } else {
	print em("Unknown option $detail");
    }
    print &end_section();
}

# Sub-section: Profile
sub show_profile {
    my $line = "";
    my $onstat = ();
    
    if ($Server_Up == 1) {
	
	$onstat = &onstat("-p", 5);

	$line = <$onstat>;
	diskinfo($line);
	
	&skip($onstat, 2);
	$line = <$onstat>;
	isaminfo($line);
	
	if (($Major_Version == 7 and $Minor_Version >= 30) or $Major_Version == 9) {
	    &skip($onstat, 2);
	    $line = <$onstat>;
	    gpinfo($line);
	}

	&skip($onstat, 2);
	$line = <$onstat>;
	ovinfo($line);
	
	&skip($onstat, 2);
	$line = <$onstat>;
	bufinfo($line);
	
	&skip($onstat, 2);
	$line = <$onstat>;
	rainfo($line);
    }
}

sub diskinfo {
    
    &cvt_in($_[0]);
    my ($dr, $pr, $br, $cr, $dw, $pw, $bw, $cw) = 
	split(' ', $_[0]); # cvt called
    &cvt_out($dr, $pr, $br, $cr, $dw, $pw, $bw, $cw);
    
    print &start_section($profile::DISK_SECTION),
    &field_row($profile::DSKREADS,      $dr,
	       $profile::DSKWRITS,      $dw),
    &field_row($profile::PAGREADS,      $pr,
	       $profile::PAGWRITS,      $pw),
    &field_row($profile::BUFREADS,      $br,
	       $profile::BUFWRITS,      $bw),
    &field_row($profile::CACHEDR,       $cr,
	       $profile::CACHEDW,       $cw),
    &end_section;
}

sub isaminfo {
    
    &cvt_in($_[0]);
    my ($tot, $open, $start, $read, $write, 
	$rew, $del, $com, $roll) = split(' ', $_[0]); # cvt called
    &cvt_out($tot, $open, $start, $read, $write, $rew, $del, $com, $roll);
    
    print &start_continuation_section($profile::ISAM_SECTION),
    &field_row($profile::OPEN,         $open,
	       $profile::START,        $start),
    &field_row($profile::READ,         $read,
	       $profile::WRITE,        $write),
    &field_row($profile::REWRITE,      $rew,
	       $profile::DELETE,       $del),
    &field_row($profile::COMMIT,       $com,
	       $profile::ROLLBK,       $roll),
    &field_row($profile::ISAMTOT,      $tot),
    &end_section;
}

sub gpinfo {

    &cvt_in($_[0]);
    my ($gpread, $gpwrite, $gprewrite, $gpdel, 
	$gpalloc, $gpfree, $gpcurs) = split(' ', $_[0]); # cvt called
    &cvt_out($gpread, $gpwrite, $gprewrite, $gpdel, 
	     $gpalloc, $gpfree, $gpcurs);
    
    print &start_continuation_section($profile::GP_SECTION),
    &field_row($profile::GPREAD,            $gpread,
	       $profile::GPWRITE,           $gpwrite),
    &field_row($profile::GPREWRITE,         $gprewrite,
	       $profile::GPDELETE,          $gpdel),
    &field_row($profile::GPALLOC,           $gpalloc,
	       $profile::GPFREE,            $gpfree),
    &field_row($profile::GPCURSOR,          $gpcurs),
    &end_section;
}

sub ovinfo {

    &cvt_in($_[0]);
    my ($lock, $ut, $buf, $ucpu, 
	$scpu, $ckpts, $flush) = split(' ', $_[0]); # cvt called
    &cvt_out($lock, $ut, $buf, $ucpu, $scpu, $ckpts, $flush);

    print &start_continuation_section($profile::RESOURCE_SECTION),
    &field_row($profile::USERCPU,           $ucpu,
	       $profile::SYSCPU,            $scpu),
    &field_row($profile::NUMCKPTS,          $ckpts,
	       $profile::FLUSHES,           $flush),
    &field_row($profile::OVLOCK,            $lock,
	       $profile::OVUSERTHREAD,      $ut),
    &field_row($profile::OVBUFF,            $buf),
    &end_section;

}

sub bufinfo {

    &cvt_in($_[0]);
    my ($bw, $lw, $lr, $dl, $dt, $cw, $co, $ss) = 
	split(' ', $_[0]); # cvt called
    &cvt_out($bw, $lw, $lr, $dl, $dt, $cw, $co, $ss);

    print &start_continuation_section($profile::MISC_SECTION),
    &field_row($profile::LOKWAITS,     $lw,
	       $profile::LOCKREQS,     $lr),
    &field_row($profile::BUFWAITS,     $bw,
	       $profile::CKPWAITS,     $cw),
    &field_row($profile::DEADLKS,      $dl,
	       $profile::DLTOUTS,      $dt),
    &field_row($profile::COMPRESS,     $co,
	       $profile::SEQSCANS,     $ss),
    &end_section;
}

sub rainfo {

    &cvt_in($_[0]);
    my ($ixda, $idx, $da, $pgsused, $lchwaits) = 
	split(' ', $_[0]); # cvt called
    &cvt_out($ixda, $idx, $da, $pgsused, $lchwaits);

    print &start_continuation_section($profile::RA_SECTION),
    &field_row($profile::IXDA_RA,      $ixda,
		   $profile::IDX_RA,       $idx),
    &field_row($profile::DA_RA,        $da,
		   $profile::RA_PGSUSED,   $pgsused),
    &field_row($profile::LCHWAITS,     $lchwaits);
    &show_profile_buttons();
    print &end_section;
}

sub reset_profile {
    my $line = "";
    my $onstat = ();
    my $msg = "";

    if ($Server_Up == 1) {
	$onstat = &onstat("-z", 5);

	$line = <$onstat>;
	$msg = sprintf $profile::RESET_MODE, &refresh("status.pl", "profile");
        print &start_section($profile::RESET_STATISTICS, "onstat -z"),
        &field_row($profile::STATUS, $msg),
        &end_section;
    }
}

sub show_profile_buttons() {

    print Tr(td({-colspan=>4},
		start_form, 
		submit_button('Reset', $profile::RESET_BUTTON), 
		&action('Reset'), 
		&std_hiddens, end_form));
}

sub show_profiles() {

    &show_profile();
}

sub show_xqp {
    my $planid = param('context');
    &show_onstat_output("-g xqp $planid", 2);
}

sub show_xqs {
    my $planid = param('context');
    &show_onstat_output("-g xqs $planid", 2);
}

sub show_plan {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "info";
    }
    my $planid = param('context');

    print &start_section(sprintf($status::QUERY_PLAN, $planid));
    
    my @items = ();
    push(@items, &section_menu_item("status.pl", "stats", "$planid&action=plan", $status::XQS_STATUS));
    push(@items, &section_menu_item("status.pl", "info", "$planid&action=plan", $status::XQP_STATUS));

    &section_menu($detail, @items);

    if ($detail eq "info") {
	&show_xqp();
    } elsif ($detail eq "stats") {
	&show_xqs();
    } else {
	print em("Unknown option $detail");
    }
    print &end_section(1);
    
}

sub show_xmp {
    my $onstat = &onstat("-g xmp", 2);

    my @segments = &extract($onstat, "segid", "XMP");
    my @operators = &extract($onstat, "opaddr");

    my $i = 0;

    print &start_list($status::SEGMENT_ID=>'LEFT',
		      $status::WIDTH=>'LEFT',
		      $status::NUMBER=>'LEFT',
		      $status::QUERY_ID=>'LEFT',
		      $status::SESSION=>'LEFT',
		      $status::FLAGS=>'CENTER',
		      $status::SEQ_NO=>'LEFT',
		      );

    for ($i = 0; $i < @segments; $i++) {
	&cvt_in($segments[$i]);
	my ($segid, $width, $number, $qryid, $sessid, $flags, $seqno) = split(" ", $segments[$i]);
	if ($segid ne "") {
	    my ($csvr, $lid) = split('\.', $sessid);
	    &cvt_out($segid, $width, $number, $qryid, $sessid, $flags, $seqno);
	    print &list_row(td($segid),
			    td($width),
			    td($number),
			    td(a({-href=>&csvr_sub_href("status.pl", $csvr, "xps", "&action=plan&context=$qryid")}, $qryid)),
			    td(a({-href=>&csvr_href("user.pl", $csvr,  "&action=details&lid=$lid&gid=$sessid")},$sessid)),
			    td({-align=>'CENTER'}, $flags),
			    td($seqno),
			    );
	}
    }
    print &end_list($status::NO_SEGMENTS);

    print p;
    print &start_list($status::OPERATOR=>'LEFT',
		      $status::QUERY_ID=>'LEFT',
		      $status::SEGMENT_ID=>'LEFT',
		      $status::BRANCH=>'CENTER',
		      $status::BRTID=>'LEFT',
		      $status::NAME=>'LEFT',
		      $status::PHASE=>'CENTER',
		      $status::ROWS=>'RIGHT',
		      $status::IN1=>'RIGHT',
		      $status::IN2=>'RIGHT',
		      );
    for ($i = 0; $i < @operators; $i++) {
	&cvt_in($operators[$i]);

	my ($opaddr, $qry, $segid, $branch, $brtid, $itname, $phase, $rows, $in1, $in2) = split(" ", $operators[$i]);

	if ($opaddr ne "") {
	    &cvt_out($opaddr, $qry, $segid, $branch, $brtid, $itname, $phase, $rows, $in1, $in2);
	    print &list_row(td($opaddr),
			    td($qry),
			    td($segid),
			    td({-align=>'CENTER'}, $branch),
			    td($brtid),
			    td($itname),
			    td({-align=>'CENTER'}, $phase),
			    td({-align=>'RIGHT'}, $rows),
			    td({-align=>'RIGHT'}, $in1),
			    td({-align=>'RIGHT'}, $in2),
			    );
	}
    }
    print &end_list($status::NO_OPERATORS);
    
}

sub show_xps_status {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "xmp";
    }

    print &start_section($status::COSERVER_STATUS);
    
    my @items = 0;
    push(@items, &section_menu_item("status.pl", "xmp", "", $status::XMP_STATUS));
    push(@items, &section_menu_item("status.pl", "dfm", "", $status::DFM_STATUS));
    push(@items, &section_menu_item("status.pl", "xmf", "", $status::XMF_STATUS));

    &section_menu($detail, @items);

    if ($detail eq "xmp") {
	&show_xmp();
    } else {
	&show_onstat_output("-g $detail", 2);
    }
    print &end_section(1);

}

sub show_optical_cache {
    &show_onstat_output("-O", 2);
}

sub show_distribution_cache {
    &show_onstat_output("-g dsc", 2);
}

sub show_user_cache {
    if ($Major_Version == 9) {
    	&show_onstat_output("-g cac agg", 2);
    } else {
	print &wrong_version();
    }
}

sub show_stmt_cache {
    if ($Major_Version == 9) {
    	&show_onstat_output("-g cac stmt", 2);
    } else {
        print &wrong_version();
    }
}

sub show_stored_proc_cache {
    &show_onstat_output("-g prc", 2);
}

sub show_cache {
    my ($detail) = param('smenu');

    if ($detail eq "") {
	$detail = "proc";
    }

    print &start_section($status::CACHE_SECTION);

    my @items = 0;
    push(@items, &section_menu_item("status.pl", "proc", "", $status::STORED_PROC));

    if ($Major_Version == 9) {
	push(@items, &section_menu_item("status.pl", "stmt", "", $status::STMT));
	push(@items, &section_menu_item("status.pl", "user", "", $status::USER_AGG));
    }

    push(@items, &section_menu_item("status.pl", "dsc",  "", $status::DSC));
    push(@items, &section_menu_item("status.pl", "opt",  "", $status::OPTICAL));

    &section_menu($detail, @items);

    if ($detail eq "user") {
	&show_user_cache();
    } elsif ($detail eq "stmt") {
	&show_stmt_cache();
    } elsif ($detail eq "proc") {
	&show_stored_proc_cache();
    } elsif ($detail eq "dsc") {
	&show_distribution_cache();
    } elsif ($detail eq "opt") {
	&show_optical_cache();
    }

    print &end_section();
}

sub show_mgm {
    print &start_section($status::MGM);
    &show_onstat_output("-g mgm", 5);
    print &end_section;
}

sub main {

    my $submenu = param('sub');
    my $help = "status";
    if ($submenu ne "") {
	$help = "status_$submenu";
    }

    &print_normal_start($tblspace::TITLE, "status.pl");
    
    if (($Submenu eq "xps" && $Major_Version != 8) ||
        ($Submenu eq "mgm" && $Major_Version == 8)) {
        print &wrong_version();
    }
    elsif (&shm_ok()) {
        my $action = param('action');
	my $partnum = param('partnum');

	if ($Submenu eq "aio") {
	    &show_aio();
	} elsif ($Submenu eq "buffers") {
	    &show_buffers();
	} elsif ($Submenu eq "locks") {
		my ($detail) = param('smenu');
		my ($addr) = param('addr');

		if ($detail eq "locks" && $addr ne "") {
			&show_lock_detail($addr);
		} else {
			&show_locks_latches();
		}
	} elsif ($Submenu eq "mux") {
	    &show_mutexes();
	} elsif ($Submenu eq "net") {
	    &show_net();
	} elsif ($Submenu eq "partitions") {
	    &show_partitions();
	} elsif ($Submenu eq "profile") {
	    if ($action eq "Reset") {
		&reset_profile();
	    } else {
		&show_profiles();
	    }
	} elsif ($Submenu eq "tblspaces") {
            if ($partnum ne "") {
                &show_tblspace_detail($partnum);
            } else {
                &show_tblspaces();
            }
	} elsif ($Submenu eq "threads") {
	    if (param('tid')) {
		&show_a_thread();
	    } else {
		&show_threads();
	    }

	} elsif ($Submenu eq "cache") {
	    &show_cache();
	} elsif ($Submenu eq "mgm") {
	    &show_mgm();
	} elsif ($Submenu eq "xps") {
            my $action = param('action');
            if ($action eq "plan") {
                &show_plan();
            } else {
                &show_xps_status();
            }
	}
    }
    
    &print_normal_end();
};

sub show_lock_detail {

    my ($addr) = @_;
    my $onstat = &onstat("-k", 2);
    my @locks = extract($onstat, $status::START_LOCK, $status::END_LOCK);
    @locks = match(0, "^$addr\$", @locks);

    my $lock = "";

    foreach $lock (@locks) {
	&cvt_in($lock);
	my ($address, $wtlist, $owner, $lklist, $type, $tablenum, $rowid, $keynum) = split(" ", $lock); # cvt called
	&cvt_out($address, $wtlist, $owner, $lklist, $type, $tablenum, $rowid, $keynum);
	
	my $title = $status::LOCKS_DETAILS_SECTION;

	if ($wtlist ne "0") {
	    $wtlist = a({-href => &std_sub_href("user.pl",
					     "threads",
					     "&addr=$wtlist")},
		     $wtlist);
	}

	$owner = a({-href => &std_sub_href("user.pl",
					      "threads",
					      "&addr=$owner")},
		    $owner);

	if ($lklist ne "0") {
	   $lklist = a({-href => &std_sub_href("status.pl",
					      "locks",
					      "&smenu=locks&addr=$lklist")},
		    $lklist);
	}


	my $typedesc = "";

	if ($type =~ m/^(.*)HDR/) { $typedesc = "header"; }
	if ($type =~ m/^(.*)SIX/)
	{
		$typedesc = $typedesc.",".$status::LOCKS_TYPE_SIX;
	}
	elsif ($type =~ m/^(.*)IX/)
	{
		$typedesc = $typedesc.",".$status::LOCKS_TYPE_IX;
	}
	elsif ($type =~ m/^(.*)IS/)
	{
		$typedesc = $typedesc.",".$status::LOCKS_TYPE_IS;
	}
	elsif ($type =~ m/^(.*)S/)
	{
		$typedesc = $typedesc.",".$status::LOCKS_TYPE_S;
	}
	elsif ($type =~ m/^(.*)X/)
	{
		$typedesc = $typedesc.",".$status::LOCKS_TYPE_X;
	}
	if ($type =~ m/^(.*)B/) 
	{ 
		$typedesc = $typedesc.",".$status::LOCKS_TYPE_B;
	}
	if ($type =~ m/^(.*)U/)
	{
		$typedesc = $typedesc.",".$status::LOCKS_TYPE_U;
	}

	if ($typedesc =~ m/^,(.*)/)
	{
		$type = substr($typedesc, 1, -1);
	}
	else
	{
		$type = $typedesc;
	}

	if ($rowid eq "0")
	{
		$rowid = $status::LOCKS_TABLELOCK;
	}
    	elsif ($rowid =~ m/^(.*)00$/) # end with 00
	{  
    		$rowid = $status::LOCKS_PAGELOCK;
	}

	if ($tablenum ne "") {
	    $tablenum = a({-href => &std_sub_href("status.pl",
				"tblspaces",
			     "&partnum=$tablenum")},
		     	"0x".$tablenum);
    	}
	print &start_section(sprintf($title, $addr)),
	&field_row($status::LOCKS_ADDRESS,      $addr,
		   $status::LOCKS_WTLIST,       $wtlist),
	&field_row($status::LOCKS_OWNER,        $owner,
		   $status::LOCKS_LKLIST,       $lklist),
	&field_row($status::LOCKS_TYPE,         $type,
		   $status::LOCKS_TBLSNUM,      $tablenum),
	&field_row($status::LOCKS_ROWID,        $rowid,
		   $status::LOCKS_KEYNUM,       $keynum),
	&end_section(),

    }
    
}

sub show_tblspace_detail {

    if (&sql_ok()) {
	my ($partnum) = @_;
	my $dbaccess;
	
	my $tablenum = hex($partnum);
	
	my $query;
	
	if ($Major_Version == 8) {
	    $query = "select dbsname, owner, tabname, coserver_id from systabnames where partnum = $tablenum";
	} else {
	    $query = "select dbsname, owner, tabname from systabnames where partnum = $tablenum";
	}
	
	my $db = &sysmaster($query);
	
	my ($dbsname, $owner, $tabname, $coserver_id);
	
	# 7.2 and 7.3 generate column output instead of row output
	if ($Major_Version == 7) {
	    &skip($db, 4);
	    my $line = <$db>;
	    ($dbsname, $owner, $tabname) = split(" ", $line);
	} elsif ($Major_Version == 8) {
	    &skip($db, 4);
	    my $line = <$db>;
	    ($dbsname, $owner, $tabname, $coserver_id) = split(" ", $line);

	    # fix values when tabname is blank.
	    if ($coserver_id eq "") {
		$coserver_id = $tabname;
		$tabname = "";
	    } 
	} else {
	    while (<$db>) {
		next if ($_ eq "UI::NBSP");
		my ($col, $value) = split(" ", $_);
		if ($col eq "dbsname") {
		    $dbsname = $value;
		} elsif ($col eq "owner") {
		    $owner = $value;
		} elsif ($col eq "tabname") {
		    $tabname = $value;
		} elsif ($col eq "coserver_id") {
		    $coserver_id = $value;
		} elsif (m/^\s/ and m/\S/) {
		    $tabname .= $col; # continuation of long id
		}
	    }
	}
        
	if ($dbsname ne "sysmaster") {
	    my @databases = &get_databases();
	    my $i = 0;
	    for ($i = 0; $i < @databases; $i++) {
		my ($name, $rest) = split(' ', $databases[$i], 2);
		if ($name eq $dbsname) {
		    if ($tabname ne "") {
			$tabname = a({-href => &std_sub_href("sql.pl","schema",
							     "&context=$dbsname&table=$tabname")},
				     $tabname);
		    }
		    $dbsname = a({-href => &std_sub_href("sql.pl","schema",
							 "&context=$dbsname&first=no")},
				 $dbsname);
		    last;
		}
	    }
	}
	
	print &start_section(sprintf($tblspace::DETAIL_SECTION,"0x".$partnum));
	
	my $onstat = &onstat("-T", 5);
	while (<$onstat>) {
	    my $line = $_;
	    &cvt_in($line);
	    
	    my ($counter, $address, $flags, $usage, $tablenum, $lockid, $physaddr, 
		$npages, $nused, $npdata, $nrows, $nextns, $residents);
	    
	    if ($Major_Version == 8 && $Minor_Version >= 30) {
		($counter, $address, $flags, $usage, $tablenum, $lockid, 
		 $physaddr, $npages, $nused, $npdata, $nrows, $nextns) = 
		     split(" ", $line); # cvt called
		
		&cvt_out($counter, $address, $flags, $usage, $tablenum, $lockid,
			 $physaddr, $npages, $nused, $npdata, $nrows, $nextns);
	    } elsif (($Major_Version == 9) || 
                     ($Major_Version == 7 && $Minor_Version >= 30)) { 
		($counter, $address, $flags, $usage, $tablenum, $physaddr, 
		 $npages, $nused, $npdata, $nrows, $nextns, $residents) = 
		     split(" ", $line); # cvt called
		
		&cvt_out($counter, $address, $flags, $usage, $tablenum, $physaddr,
			 $npages, $nused, $npdata, $nrows, $nextns, $residents);
	    } else {
		($counter, $address, $flags, $usage, $tablenum, 
		 $physaddr, $npages, $nused, $npdata, $nrows, $nextns) = 
		     split(" ", $line); # cvt called
		
		&cvt_out($counter, $address, $flags, $usage, $tablenum, 
			 $physaddr, $npages, $nused, $npdata, $nrows, $nextns);
	    }
	    
	    
	    if ($tablenum eq $partnum) {
		my $flagsdesc = "";
		if ($flags & "0x01") {
		    $flagsdesc = "Busy";
		}
		if ($flags & "0x02") {
		    if ($flagsdesc ne "") {
			$flagsdesc = $flagsdesc . ", ";
		    }
		    $flagsdesc = $flagsdesc . "Dirty";
		}
		if ($flagsdesc eq "") {
		    $flagsdesc = "-";
		}
		
		print &field_row($tblspace::TABLENUM,      "0x".$partnum,
				 $tblspace::FLAGS,         $flags);
		print &field_row($tblspace::OWNER,         $owner,
				 $tblspace::NPAGES,        $npages);
		print &field_row($tblspace::COUNTER,       $counter,
				 $tblspace::NUSED,         $nused);
		print &field_row($tblspace::PHYSADDR,      $physaddr,
				 $tblspace::NPDATA,        $npdata);
		print &field_row($tblspace::ADDRESS,       $address,
				 $tblspace::NROWS,         $nrows);
		print &field_row($tblspace::DBSNAME,       $dbsname,
				 $tblspace::NEXTNS,        $nextns);
		
		if ($Major_Version == 8 && $Minor_Version >= 30) {
		    print &field_row($tblspace::TABNAME,       $tabname,
				     $tblspace::LOCKID,        $lockid);
		} elsif (($Major_Version == 9) || 
			 ($Major_Version == 7 && $Minor_Version >= 30)) { 
		    print &field_row($tblspace::TABNAME,       $tabname,
				     $tblspace::RESIDENTS,     $residents);
		} else {
		    print &field_row($tblspace::TABNAME,       $tabname);
		}
	    }
	}
	
	print &end_section();
	&show_tblspace_locks_held($partnum);
	
    }
}

sub show_tblspace_locks_held {
    my ($partnum) = @_;

    my $onstat = &onstat("-k");
    my @activelocks = &extract($onstat, $status::START_LOCKS, $status::END_LOCKS);
    close($onstat);

    print &start_section(sprintf($status::LOCKS_HELD_SESSION));

    print &start_list($status::LOCKS_ADDRESS => 'LEFT',
		      $status::LOCKS_WTLIST => 'LEFT',
		      $status::LOCKS_OWNER => 'LEFT',
		      $status::LOCKS_LKLIST => 'LEFT',
		      $status::LOCKS_TYPE => 'LEFT',
		      $status::LOCKS_TBLSNUM => 'LEFT',
		      $status::LOCKS_ROWID => 'LEFT',
		      $status::LOCKS_KEYNUM => 'RIGHT',
		      );

    my $i = 0;

    for ($i = 0; $i < @activelocks; $i++) {
        my $line = $activelocks[$i];
	&cvt_in($line);
	my ($address, $wtlist, $owner, $lklist, $type, $tblsnum, $rowid, $keynum) = split(" ", $line); # cvt called
	&cvt_out($address, $wtlist, $owner, $lklist, $type, $tblsnum, $rowid, $keynum);
        if ($tblsnum ne $partnum) 
        {
           next;
        }
	if ($keynum ne "")
	{
		if ($rowid eq "0")
		{
			$rowid = $status::LOCKS_TABLELOCK;
		}
    		elsif ($rowid =~ m/^(.*)00$/) # end with 00
		{  
    			$rowid = $status::LOCKS_PAGELOCK;
		}
		$owner = a({-href => &std_sub_href("user.pl",
					    "threads",
					     "&addr=$owner")},
					     $owner);
		if ($wtlist ne "0") {
			$wtlist = a({-href => &std_sub_href("user.pl",
					    "threads",
					     "&addr=$wtlist")},
					     $wtlist);
		}
		print &list_row(td(a({-href => &std_sub_href("status.pl",
						    "locks",
						     "&smenu=locks&addr=$address")},
						     $address)),
			td($wtlist),
			td($owner),
			td($lklist),
			td($type),
                        td("0x".$tblsnum),
			td($rowid),
			td({-align=>'RIGHT'}, $keynum)
			);
	}
    }
    print &end_list($status::LOCKS_HELD_NONE);
    print &end_section();
}

sub show_latch_detail {

    my ($addr) = @_;
    my $onstat = &onstat("-s", 2);
    my @latches = extract($onstat, $status::START_LATCHES, $status::END_LATCHES);
    @latches = match(0, "^$addr\$", @latches);

    my $onstatath = &onstat("-g ath", 2);
    my @aths = extract($onstatath, $status::START_THREAD, $status::END_THREAD);
    @aths = match(2, "[^0]", @aths);

    my $latch = "";

    foreach $latch (@latches) {
	&cvt_in($latch);
	my ($name, $address, $lock, $wait, $tcb) = split(" ", $latch); # cvt called
	&cvt_out($name, $address, $lock, $wait, $tcb);
	
	my $title = $status::LATCHES_DETAILS_SECTION;

        $name = &latch_name($name);

        if ($wait ne "0") {
            $wait = a({-href => &std_sub_href("user.pl",
                                              "threads",
                                              "&addr=$wait")},
                                              $wait);
        }

        my $rstcb = "0";
        if (@aths > 0) {
            my @thisath = match(2, "^$tcb\$", @aths);
            if (@thisath > 0) {
	        my ($col0, $col1);
                ($col0, $col1, $rstcb) = split(" ", $thisath[0]); #cvt called
	        &cvt_out($col0, $col1, $rstcb);
            }
        }

	if ($rstcb ne "0") {
            $rstcb = a({-href => &std_sub_href("user.pl",
                                               "threads",
                                               "&addr=$rstcb")},
                                               $rstcb);
        }

	print &start_section(sprintf($title, $address)),
	&field_row($status::LATCHES_ADDRESS,    $address,
	           $status::LATCHES_NAME,       $name),
        &field_row($status::LATCHES_THREAD,     $tcb,
		   $status::LATCHES_LOCK,       $lock),
	&field_row($status::LATCHES_RSTCB,      $rstcb,
                   $status::LATCHES_WAIT,       $wait),
	&end_section(),

    }
    
}

# translate latch names
sub latch_name {
    my ($abbre) = @_;
    my $name    = $abbre;
   
    if ($name eq "archive") {
        $name = "dbspace backup";
    } elsif ($name eq "bf") {
        $name = "buffers";
    } elsif ($name eq "bh") {
        $name = "hash buffers";
    } elsif ($name eq "chunks") {
        $name = "chunk table";
    } elsif ($name eq "ckpt") {
        $name = "checkpoints";
    } elsif ($name eq "dbspace") {
        $name = "dbspace table";
    } elsif ($name eq "flushctl") {
        $name = "page-flusher control";
    } elsif ($name eq "flushr") {
        $name = "page cleaners";
    } elsif ($name eq "locks") {
        $name = "lock table";
    } elsif ($name eq "loglog") {
        $name = "logical log";
    } elsif ($name eq "LRU") {
        $name = "LRU queues";
    } elsif ($name eq "physb1") {
        $name = "first physical-log buffer";
    } elsif ($name eq "physb2") {
        $name = "second physial-log buffer";
    } elsif ($name eq "physlog") {
        $name = "physical log";
    } elsif ($name eq "pt") {
        $name = "tblspace tblspace";
    } elsif ($name eq "tblsps") {
        $name = "tblspace table";
    } elsif ($name eq "users") {
        $name = "user table";
    }

    return $name;
}

