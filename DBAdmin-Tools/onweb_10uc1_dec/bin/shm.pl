#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::shm;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

sub show_dict {

    if (param('tabname')) {
	show_dict_for_table();
    } else {
	show_dict_for_all();
    }
}

sub show_dict_for_table {

    my $tabname = param('tabname');

    my $onstat = &onstat("-g dic $tabname", 2);
    print &start_section(sprintf($shm::DICT_DETAILS, $tabname));
    print &start_output();
    while (<$onstat>) {
	print $_;
    }
    print &end_output();
    print &end_section();
}

sub show_dict_for_all {

    my $onstat = &onstat("-g dic");
    my @lines  = &extract($onstat, $shm::START_DICT_REGEX, $shm::END_DICT_REGEX);
    
    print &start_section($shm::DICT_SECTION);

    if ($Major_Version == 8) {
	print &start_list($shm::LIST       => 'LEFT',
			  $shm::SIZE       => 'LEFT',
			  $shm::TYPE       => 'LEFT',
			  $shm::DIRTY      => 'LEFT',
			  $shm::LOCKED     => 'LEFT',
			  $shm::FRAGMENT   => 'LEFT',
			  $shm::REFCOUNT   => 'LEFT',
			  $shm::REM        => 'LEFT',
			  $shm::LID        => 'LEFT',
			  $shm::BLK        => 'LEFT',
			  $shm::MEMSIZE    => 'LEFT',
			  $shm::TABLE      => 'LEFT');
    } else {
	print &start_list($shm::LIST       => 'LEFT',
			  $shm::SIZE       => 'LEFT',
			  $shm::REFCOUNT   => 'LEFT',
			  $shm::DIRTY      => 'LEFT',
			  $shm::HEAPADDR   => 'LEFT',
			  $shm::TABLE      => 'LEFT');
    }
    
    my $line = "";

    foreach $line (@lines) {
	chomp $line;
	next if $line eq "";
	last if $line eq $shm::EMPTY;
	
	&cvt_in($line);
	my @ary = split(' ', $line);

	my ($list, $size, $flags, $ref, $rem, $lid, $blk, $memsize, $table) = ();

	if (@ary == 9) {
	    ($list, $size, $flags, $ref, $rem, $lid, $blk, $memsize, $table) = @ary;
	} elsif (@ary == 7) {
	    ($flags, $ref, $rem, $lid, $blk, $memsize, $table) = @ary;
	    $list = "&nbsp;";
	    $size = "&nbsp;";
	} elsif (@ary == 6) {
	    ($list, $size, $ref, $rem, $blk, $table) = @ary;
	} elsif (@ary == 4) {
	    ($ref, $rem, $blk, $table) = @ary;
	    $list = "&nbsp;";
	    $size = "&nbsp;";
	} else {
	    $list = "error: unexpected format";
	}

	$table =~ m/\.(\w*)$/;
	my $tabname = $1;
	&cvt_out($table);
	$table = a({-href=>&std_href("shm.pl", "&tabname=$tabname")}, $table);

	if ($Major_Version == 8) {
	    my ($type, $dirty, $locked, $fragment) = split('', $flags);
	    &cvt_out($list, $size, $flags, $ref, $rem, $lid, $blk, $memsize);
	    
	    # T=temp R=raw C=static O=operational E=external S=standard V=view
	    $type = $shm::TEMP     if $type eq "T";
	    $type = $shm::RAW      if $type eq "R";
	    $type = $shm::STATIC   if $type eq "C";
	    $type = $shm::OPERAT   if $type eq "O";
	    $type = $shm::EXTERN   if $type eq "E";
	    $type = $shm::STANDARD if $type eq "S";
	    $type = $shm::VIEW     if $type eq "V";
	    
	    # D=dirty
	    $dirty  = ($dirty eq "D") ? $shm::YES : $shm::NO;
	    
	    # X=locked
	    $locked = ($locked eq "X") ? $shm::YES : $shm::NO;
	    
	    # F=Fragmented L=Fragment-Locally

	    if ($fragment eq "F") {
		$fragment = $shm::FRAGMENTED;
	    } elsif ($fragment eq "L") {
		$fragment = $shm::FRAGLOCAL;
	    } else {
		$fragment = "&nbsp;";
	    }

	    print &list_row(td($list),
			    td($size),
			    td($type),
			    td($dirty),
			    td($locked),
			    td($fragment),
			    td($ref),
			    td($rem),
			    td($lid),
			    td($blk),
			    td($memsize),
			    td($table));
	} else {
	    print &list_row(td($list),
			    td($size),
			    td($ref),
			    td($rem),
			    td($blk),
			    td($table));

	}
    }
    print &end_list($shm::NO_DICT),
    &end_section();
    
}

sub do_force_resident {
    my $onmode = &run("onmode -ry");
    &show_output("onmode -ry", $onmode, $shm::FORCE_MSG, "shm.pl");
    close($onmode);
}

sub do_unforce_resident {
    my $onmode = &run("onmode -ny");
    &show_output("onmode -ny", $onmode, $shm::UNFORCE_MSG, "shm.pl");
    close($onmode);
}

sub do_free_unused {
    my $onmode = &run("onmode -F");
    &show_output("onmode -F", $onmode, $shm::FREE_MSG, "shm.pl");
    close($onmode);
}

sub do_add_segment {
    my $size = param('size');
    my $onmode = &run("onmode -a $size");
    &show_output("onmode -a $size", $onmode, $shm::ADD_MSG, "shm.pl");
    close($onmode);
}

sub show_add_segment_dialog {
    print &start_dialog($shm::ADD_SEGMENT);

    print start_form,

    Tr(td({-align=>'RIGHT'}, "$shm::SIZE"),
       td({-colspan=>3}, textfield('size', "", 8), "KBytes")),

    Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit_button($shm::ADD_SEGMENT),
	  &std_hiddens(),
	  &action("doadd"))),

    end_form;

    print &end_dialog();
}

sub show_segments {
    my $onstat = &onstat("-g seg");
    my @segs = ();
    @segs = &extract($onstat, "key", "segment");
    my $nsegs = @segs;

    if ($Major_Version == 8 && $Minor_Version <= 21) {
        # no totals in onstat output for 8.21
    } else {
        my ($totid, $totkey, $totaddr, $totsize, $totovhd, $totclass, $totused, $totfree) = split(" ", $segs[$nsegs - 2]);

        print &start_section($shm::SEGMENT_TOTALS_SECTION);
        print &field_row($shm::TOTAL_SIZE, $totsize);
        print &field_row($shm::BLOCKS_USED, $totused, $shm::BLOCKS_FREE, $totfree);

        print &end_section;
    }

    print &start_continuation_section($shm::SEGMENTS_SECTION);
    print &start_list($shm::ID =>'LEFT',
		      $shm::KEY => 'LEFT',
		      $shm::ADDRESS => 'LEFT',
		      $shm::SIZE => 'RIGHT',
		      $shm::OVERHEAD => 'RIGHT',
		      $shm::CLASS => 'LEFT',
		      $shm::BLOCKS_USED => 'RIGHT',
		      $shm::BLOCKS_FREE => 'RIGHT');

    my $i = 0;
    my $num = $nsegs - 2;
    if ($Major_Version == 8 && $Minor_Version <= 21) {
        $num = $nsegs;
    } 

    for ($i = 0; $i < $num; $i++) {
	my ($id, $key, $addr, $size, $ovhd, $class, $used, $free) = split(" ", $segs[$i]);
	print &list_row(td($id),
			td($key),
			td($addr),
			td({-align=>'RIGHT'}, $size),
			td({-align=>'RIGHT'}, $ovhd),
			td($class),
			td({-align=>'RIGHT'}, $used),
			td({-align=>'RIGHT'}, $free));
    }

    print &end_list($shm::NO_SEGMENTS);
    print p;
    print table({-width=>'100%'},
		Tr(td(start_form,
		      submit_button('add', $shm::ADD_BUTTON),
		      &action('add'),
		      &std_hiddens,
		      end_form),
		   td(start_form,
		      submit_button('free', $shm::FREE_BUTTON),
		      &action('free'),
		      &std_hiddens,
		      end_form),
		   ));
    print &end_section();
}

sub show_pool_detail_stats {
    my $poolid = param('context');
    my $onstat = &onstat("-g mem \"$poolid\"", 2);
    
    print &start_output();
    while (<$onstat>) {
	print $_;
    }
    print &end_output();

}

sub show_pool_detail_alloc {
    my $poolid = param('context');
    my $onstat = &onstat("-g afr \"$poolid\"", 2);
    
    print &start_output();
    while (<$onstat>) {
	print $_;
    }
    print &end_output();
}

sub show_pool_detail_free {
    my $poolid = param('context');
    my $onstat = &onstat("-g ffr \"$poolid\"", 2);
    
    print &start_output();
    while (<$onstat>) {
	print $_;
    }
    print &end_output();
}

sub show_pool_detail_usage {
    my $poolid = param('context');
    my $onstat = &onstat("-g ufr \"$poolid\"", 2);
    
    print &start_output(); 
    while (<$onstat>) {
	print $_;
    }
    print &end_output();
}

sub show_pool_detail {
    my ($poolid, $pooldetail) = @_;

    if ($pooldetail eq "") {
	$pooldetail = "stats";
    }

    
    print &start_section(sprintf($shm::POOL_DETAIL, $poolid));
    
    my @items = 0;
    push(@items, &section_menu_item("shm.pl", "stats", $poolid, $shm::STATS_DETAIL));
    push(@items, &section_menu_item("shm.pl", "alloc", $poolid, $shm::ALLOC_DETAIL));
    push(@items, &section_menu_item("shm.pl", "free", $poolid, $shm::FREE_DETAIL));
    push(@items, &section_menu_item("shm.pl", "usage", $poolid, $shm::USAGE_DETAIL));

    &section_menu($pooldetail, @items);

    if ($pooldetail eq "stats") {
	show_pool_detail_stats();
    } elsif ($pooldetail eq "alloc") {
	show_pool_detail_alloc();
    } elsif ($pooldetail eq "free") {
	show_pool_detail_free();
    } else {
	show_pool_detail_usage();
    }
    print &end_section();
    
    
}

sub show_pools {
    my $onstat = &onstat("-g mem");
    my @pools = &extract($onstat, "allocfrag", "Blkpool");
    my $npools = @pools;
    print &start_section($shm::POOLS_SECTION);
    print &start_list($shm::NAME =>'LEFT',
		      $shm::CLASS => 'LEFT',
		      $shm::ADDRESS => 'LEFT',
		      $shm::TOTAL_SIZE => 'RIGHT',
		      $shm::FREE_SIZE => 'RIGHT',
		      $shm::FRAG_ALLOC => 'RIGHT',
		      $shm::FRAG_FREE => 'RIGHT');

    my $i = 0;

    for ($i = 0; $i < $npools - 1; $i++) {
	my @items = split(" ", $pools[$i]);
	my $nitems = @items;
	if ($nitems == 8) {
	    $items[0] = join(" ", $items[0], $items[1]);
	    splice(@items, 1, 1);
	}

	my ($name, $class, $addr, $totsize, $freesize, $allocfrag, $freefrag) = @items;
	print &list_row(td(a({-href=>&std_href("shm.pl", "&context=$name")}, $name)),
			td($class),
			td($addr),
			td({-align=>'RIGHT'}, $totsize),
			td({-align=>'RIGHT'}, $freesize),
			td({-align=>'RIGHT'}, $allocfrag),
			td({-align=>'RIGHT'}, $freefrag));
    }

    print &end_list($shm::NO_POOLS);

    print &end_section();
    print p;

    my $onstat2 = onstat("-g mem");
    @pools = &extract($onstat2, "#blks");

    print &start_section($shm::BLKPOOLS_SECTION);
    print &start_list($shm::NAME =>'LEFT',
		      $shm::CLASS => 'LEFT',
		      $shm::ADDRESS => 'LEFT',
		      $shm::TOTAL_SIZE => 'RIGHT',
		      $shm::BLOCKS => 'RIGHT');
    for ($i = 0; $i < $#pools; $i++) {
	my ($name, $class, $addr, $size, $blks,) = split(" ", $pools[$i]);
	print &list_row(td($name),
			td($class),
			td($addr),
			td({-align=>'RIGHT'}, $size),
			td({-align=>'RIGHT'}, $blks));
    }
    
    print &end_list($shm::NO_POOLS);
    print &end_section();

}

sub show_resident {
    print &start_section($shm::RESIDENT_SECTION);
    my $onstat = &onstat("-g rbm", 2);
    print &start_output();
    while (<$onstat>) {
	print $_;
    }
    print &end_output();

    if ($Major_Version != 8) {
	print Tr(td({-colspan=>2}, start_form,
		    submit_button('force', $shm::FORCE_BUTTON),
		    &action('force'),
		    &std_hiddens,
		    end_form),
		 td({-colspan=>2, -align=>'left'}, start_form,
		    submit_button('unforce', $shm::UNFORCE_BUTTON),
		    &action('unforce'),
		    &std_hiddens,
		    end_form));
    }
    print &end_section();
}

sub show_nonresident {
    print &start_section($shm::NONRESIDENT_SECTION);
    my $onstat = &onstat("-g nbm", 2);
    print &start_output();
    while (<$onstat>) {
	print $_;
    }
    print &end_output();
    print &end_section(1);
}

sub main {

    &print_normal_start($shm::TITLE, "shm.pl");

    if (&shm_ok()) {
	my $action = param('action');
	if ($Submenu eq "segments") {
	    if ($action eq "add") {
		&show_add_segment_dialog();
	    } elsif ($action eq "doadd") {
		&do_add_segment();
	    } elsif ($action eq "free") {
		&do_free_unused();
	    } else {
		&show_segments();
	    }
	} elsif ($Submenu eq "pools") {
	    my $context = param('context');
	    if (defined $context) {
		my $smenu = param('smenu');
		&show_pool_detail($context, $smenu);
	    } else {
		&show_pools();
	    }
	} elsif ($Submenu eq "res") {
	    if ($action eq "force") {
		&confirm($shm::CONFIRM_FORCE);
	    } elsif ($action eq "unforce") {
		&confirm($shm::CONFIRM_UNFORCE);
	    } elsif ($action eq "doforce") {
		&do_force_resident();
	    } elsif ($action eq "dounforce") {
		&do_unforce_resident();
	    } else {
		&show_resident();
	    }
	} elsif ($Submenu eq "nonres") {
	    &show_nonresident();
	} elsif ($Submenu eq "dict") {
	    &show_dict();
	} else {
	    print em("Unsupported menu option");
	}
    }

    &print_normal_end();
};




