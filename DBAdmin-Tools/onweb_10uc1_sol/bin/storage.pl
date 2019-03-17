#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use OSCmd;
use UI;
use Page;
use msg::storage;
use msg::onbar;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

&main();

1;

sub get_chunks {
    my $onstat = $_[0];
    my $dbsnum = $_[1];
    my @all_chunks = &extract($onstat,
			      $storage::START_CHUNK_TAG, 
			      $storage::END_CHUNK_TAG);
    close($onstat);
    my @chunks = ();
    if (defined $dbsnum) {
	@chunks = &match(2, "^$dbsnum\$", @all_chunks);
    } else {
	@chunks = @all_chunks;
    }

    return @chunks;
}

sub get_chunks_usage {
    my $onstat = &onstat("-d");
    my $dbsnum = $_[0];
    my @chunks = &get_chunks($onstat, $dbsnum);
    close($onstat);
    my $i = 0;
    for ($i = 0; $i < @chunks; $i++ ) {
	$chunks[$i] = &fix_chunk($chunks[$i]);
    }
    return @chunks;
}

sub get_chunk_page_size {
    my $page_size = 4;
    my $onstat = &onstat("-b");
    while (<$onstat>) {
	if ($_ =~ m/modified/) {
	    my @fields = split(",", $_);
	    my $page_field = $fields[$#fields];
	    my ($size, $stuff) = split(" ", $page_field);
	    $page_size = $size / 1024;
	}
    }
    return $page_size;
}

sub get_chunks_io {
    my $onstat = &onstat("-D");
    my $dbsnum = $_[0];
    my @chunks = &get_chunks($onstat, $dbsnum);
    close($onstat);
    return @chunks;
}

sub get_chunk_status {
    my @flags = split //, $_[0];
    my $status = $UI::NBSP;
    if ($flags[1] eq 'O') { # cvt called
	$status = $storage::ONLINE;
    } elsif ($flags[1] eq 'D') {
	$status = $storage::DOWN;
    } elsif ($flags[1] eq 'X') {
	$status = $storage::NEWLY_MIRRORED;
    } elsif ($flags[1] eq 'I') {
	$status = $storage::INCONSISTENT;
    }
    return $status;
}

sub join_pm {
    my ($primary, $mirror) = @_;

    my ($address, $chknum, $dbsnum, $offset, $size, 
	$free, $blob, $flags, $pathname, $fullpct) = 
	    split(' ', $primary);  # cvt called
    
    my ($maddress, $mchknum, $mdbsnum, $moffset, 
	$msize, $mfree, $mblob, $mflags, $mpathname, $mfullpct) = split(' ', $mirror); # cvt called

    return join(" ",  $address, $chknum, $dbsnum, $offset, $size, 
	    $free, $blob, $flags, $pathname, $fullpct, $mpathname, $moffset, $maddress, $mfree, $mflags, $mfullpct);
}

sub fix_chunk {
    my $chunk = $_[0];
    my $fixed_chunk = "";

    &cvt_in($chunk);

    if ($chunk !~ m/^0x/) {   # cvt called
	s/^/0x/;          # cvt called
    }

    my @chkary  = split(' ', $chunk);  # cvt called

    if (@chkary == 8) {
	# fix missing blob info		    
	splice(@chkary, 6,0, "&nbsp;");
    } elsif ((@chkary == 5) && ($chkary[1] eq "Metadata")) {
	# fix 9 metadata.
	splice(@chkary, 1, 0, "&nbsp;", "&nbsp;");
    }
	    
    # make size element > 0
    if ($chkary[4] == 0) {
	$chkary[4] = 1;
    }
	
    # calculate pct full
    my $fullpct = 0;
    if ($chkary[7] =~ /M/) {
	$fullpct = 100; # mirrored chunks are always full
    } else {
	if ($chkary[7] =~ /B/) {
	    # remove ~ from size for blobspaces
	    # The value under "free" is the number of free blobpages (not 
	    # disk pages). Therefore, %used = (bpages - free)*100/bpages
	    
	    $chkary[5] =~ s/^~//;
	    
	    if ($chkary[6] != 0) {
		$fullpct = (($chkary[6] - $chkary[5]) / $chkary[6]) * 100;
	    }
	} else {
	    if ($chkary[4] != 0) {
		$fullpct  = (($chkary[4] - $chkary[5]) / $chkary[4]) * 100;
	    }
	}
    }

    $fixed_chunk = join(' ', @chkary, $fullpct);
    return $fixed_chunk;
}

#fixes up the chunk contents and joins mirrored pairs.
sub fix_chunks {
    my (@chunks) = @_;
    my @fixed_chunks = ();

    my $i = 0;
    for ($i = 0; $i < @chunks; $i++) {
	my @line = split(' ', $chunks[$i]);
	next if ($line[0] eq 'Metadata');
	my @line = split(' ', $chunks[$i]);
	next if ($line[0] eq 'Metadata');
	push(@fixed_chunks, &fix_chunk($chunks[$i]));
    }
    my $jchunks = 0;
    my @joined_chunks = ();
    while (@fixed_chunks) {
	my $chunk1 = shift @fixed_chunks;
	my $chunk2 = shift @fixed_chunks;

	# only 1 chunk left so return it.
	if (! defined $chunk2 ) {
	    push(@joined_chunks, $chunk1);
	} else {
	    # got two chunks so let's figure out it they're mirrored
	    my @chunk1 = split(" ", $chunk1); # cvt called
	    my @chunk2 = split(" ", $chunk2); # cvt called

	    if ($chunk1[1] == $chunk2[1]) {
		#if the chunks are a mirrored pair
		push(@joined_chunks, &join_pm($chunk1, $chunk2));
	    } else {
		#not a mirrored pair
		push(@joined_chunks, $chunk1);
		unshift @fixed_chunks, $chunk2;
	    }
	}
    }
    return @joined_chunks;
}

sub get_dbspace_list {
    my $onstat = &onstat("-d");
 
    my @dbspaces = &extract($onstat,
			    $storage::START_DBSPACE_TAG,
			    $storage::END_DBSPACE_TAG);

    close($onstat);
    return @dbspaces;
}

sub get_dbspace_by_number {
    my ($dbsnum, @dbspaces) = @_;
    my @matched_dbspaces = &match(1, "^$dbsnum\$", @dbspaces);
    return @matched_dbspaces[0];
}


#returns fixed up space details
sub split_dbspace {
    my $dbspace = $_[0];
    &cvt_in($dbspace);
    my ($address, $number, $flags1, $fchunk, $nchunks, $rest) = split(" ", $dbspace, 6); # cvt called

    my @fixed_fields = ($address, $number, $flags1, $fchunk, $nchunks);

    my (@variable_fields) = split(" ", $rest);
    # get the last two fields because these are fixed;
    my $name = pop @variable_fields;
    my $owner = pop @variable_fields;

    my $flags = "---";
    if (@variable_fields > 1) {
	$flags = @variable_fields[0] . "-" . @variable_fields[1];
    } else {
	my (@chars) = split("", @variable_fields[0]);
	if (@chars < 2) {
	    $flags = @variable_fields[0] . "--";
	} elsif (@chars < 3) {
	    $flags = @variable_fields[0] . "-";
	} else {
	    $flags = @variable_fields[0];
	}
    }

    push(@fixed_fields, $flags, $owner, $name);
    return @fixed_fields;
}

sub get_chunk_by_number {
    my ($chknum, @chunks) = @_;

    my @matched_chunks = &match(1, "^$chknum\$", @chunks);

    if (@matched_chunks == 2) {
	return join_pm($matched_chunks[0], $matched_chunks[1]);
    }
    else {
	return $matched_chunks[0];
    }
}

sub get_metadata_info {
    my ($chknum, @chunks) = @_;

    my @meta = ();
    my $i = 0;
    for ($i = 0; $i < @chunks; $i++) {
	my @line = split(' ', $chunks[$i]);
	if ($line[1] == $chknum) {
	    if ($line[7] =~ /^P/ && $line[7] =~ /S$/) {
	    	@meta = split(' ', $chunks[$i + 1]);
		return @meta;
	    }
	}
    }
}
	
	
sub get_chunks_by_dbspace_number {
    my ($dbsnum, @chunks) = @_;
    my @matched_chunks = &match(2, "^$dbsnum\$", @chunks);
    
    return @matched_chunks;
}

sub split_chunk {
    my $chunk = $_[0];
    return split(' ', $chunk);  # cvt called
}

sub do_add_chunk {

    my $dbsname = param('dbsname');
    my $dbsnum = param('dbsnum');
    my $chunk   = param('chunk');
    my $mchunk  = param('mchunk');
    my $coffset = param('coffset');
    my $moffset = param('moffset');
    my $size    = param('size');
    my $cmd = "";

    if ($Major_Version == 8) {
        my $card    = param('card');
    
        $cmd     = qq(alter dbspace $dbsname add chunk \"$chunk\" offset $coffset size $size $card);

        if ($mchunk ne "") {
	    $cmd = $cmd . qq( mirror \"$mchunk\" offset $moffset);
        }

 	$cmd = $cmd . ";";
        my $onutil = &onutil($cmd);
        show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "storage.pl","spaces", "&action=details&dbsnum=$dbsnum&dbsname=$dbsname");

    } else {
        &create_cooked_file($chunk);
	$cmd = qq(onspaces -a $dbsname -p \"$chunk\" -o $coffset -s $size);
	if ($mchunk ne "") {
            &create_cooked_file($mchunk);
	    $cmd = $cmd . qq( -m \"$mchunk\" $moffset);
	}
	my $oncmd = &run($cmd);
	&show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl", "spaces", "&action=details&dbsnum=$dbsnum&dbsname=$dbsname");
    }
}

sub show_add_chunk {
    
    my $dbsname = param('dbsname');
    my $dbsnum = param('dbsnum');
  
    print &start_dialog($storage::ADD_CHUNK);
    
    print start_form;
    
    &space_path_dialog();

    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'}, 
	  submit_button($storage::ADD_CHUNK), 
	  &std_hiddens(),
	  &hidden("dbsname", $dbsname),
	  &hidden("dbsnum", $dbsnum),
	  &action("doaddchk"))),

    end_form;
    
    print &end_dialog();
};

sub do_add_chk2sbspace {

    my $name = param('dbsname');
    my $num = param('dbsnum');
    my $chunk   = param('chunk');
    my $mchunk  = param('mchunk');
    my $coffset = param('coffset');
    my $moffset = param('moffset');
    my $size    = param('size');
    my $mdsize  = param('mdata_size');
    my $mdoffset = param('mdata_offset');
    my $userdata = param('userdata');
    my $deflist  = param('def_list');
    $deflist =~ s/ /,/g;
    my $cmd = "";

    &create_cooked_file($chunk);
    $cmd = qq(onspaces -a $name -p $chunk -o $coffset -s $size);
    if ($mchunk ne "") {
        &create_cooked_file($mchunk);
	$cmd = $cmd . qq( -m $mchunk $moffset);
    }

    if ($userdata eq "on") {
	$cmd = $cmd . qq( -U);
    } else {
   	if ($mdsize ne "") {
	    $cmd = $cmd . qq( -Ms $mdsize);
        }
        if ($mdoffset ne "") {
	    $cmd = $cmd . qq( -Mo $mdoffset);
        }
    }

    if ($deflist ne "") {
	$cmd = $cmd . qq( -df "$deflist");
    }
    
    my $oncmd = &run($cmd);
    &show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl", "spaces", "&action=details&dbsnum=$num&dbsname=$name");
}

sub show_add_chk2sbspace {

    my $dbsname = param('dbsname');
    my $dbsnum = param('dbsnum');

    print &start_dialog($storage::ADD_CHUNK);
   
    print start_form;
   
    &space_path_dialog();

 
    print Tr(td({-colspan=>4},
          i($storage::ADD_DLG_MDATA)));

    print Tr(td({-align=>'RIGHT'}, "$storage::MDATA_SIZE"),
          td(textfield('mdata_size', "", 8), "KBytes"),
          td({-align=>'RIGHT'}, "$storage::MDATA_OFFSET"),
          td(textfield('mdata_offset', "", 8)));

    print Tr(
	     td({-colspan=>'4', -align=>'LEFT'}, 
		checkbox(-name=>'userdata', -value=>"on",
		         -label=>$storage::NO_METADATA))
	    );

    print Tr(td({-align=>'RIGHT'}, "$storage::OPTIONAL $storage::DEFAULT"),
          td({-colspan=>'3'}, textfield('def_list', "", 50)));

    print Tr(td({-colspan=>4}, hr)),
          Tr(td({-colspan=>4, align=>'CENTER'},
          submit_button($storage::ADD_CHUNK),
          &std_hiddens(),
          &hidden("dbsname", $dbsname),
          &hidden("dbsnum", $dbsnum),
          &action("doaddchk2sbspace"))),

    end_form;
   
    print &end_dialog();
}

sub do_chg_defspecs {

    my $sbname = param('sbname');
    my $specslist = param('def_list');
    $specslist =~ s/ /,/g;

    my $cmd = qq(onspaces -ch $sbname -Df "$specslist" -y);
    my $oncmd = &run($cmd);
    &show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");

}

sub show_chg_defspecs {

    my $sbname = param("sbname");
    print &start_dialog($storage::CHG_DEF_SPECS);
    print start_form;

    print Tr(td({-align=>'RIGHT'}, $storage::DEFAULT),
          td({-colspan=>'3'}, textfield('def_list', "", 50)));

    print Tr(td({-colspan=>'4'}, hr)),
          Tr(td({-colspan=>'4', align=>'CENTER'},
          submit_button($storage::CHG_DEF_SPECS),
          &std_hiddens(),
          &hidden("sbname", $sbname),
          &action("do_chg_defspecs")));

    print  end_form,
           &end_dialog();

}


sub show_dbspace_details() {

    my $dbsnum = $_[0];

    my @dbspaces = &get_dbspace_list();

    my $dbspace = &get_dbspace_by_number($dbsnum, @dbspaces);

    my ($address, $dbsnum2, $flags1, $fchunk, $nchunks, 
	    $flags2, $owner, $dbsname)  = &split_dbspace($dbspace);
    
    my $mirrored = &is_dbspace_mirrored($flags2);
    my $status = &get_dbspace_status($flags2);
    my $type = &get_dbspace_type($flags2);

    print &start_section($storage::DBSPACE_DETAILS);

    print &field_row($storage::NAME, $dbsname,
		     $storage::OWNER, $owner);

    print &field_row($storage::MIRRORED, $mirrored,
		     $storage::FLAGS, $flags2);

    print &field_row($storage::STATUS,  $status,
		     $storage::TYPE,  $type);

    print &field_row($storage::FCHUNK, a({-href=>&std_sub_href("storage.pl", "chunks", "&action=details&chknum=$fchunk")},$fchunk),
		     $storage::NCHUNKS, $nchunks);

    print &field_row($storage::NUMBER, $dbsnum2,
		     $storage::ADDRESS, $address);

    print &field_row($storage::FLAGS, $flags1);

    print &end_section();

    print &start_section(sprintf($storage::CHUNKS_SECTION));
    print &start_list(
		      $storage::NUMBER   => "RIGHT",
		      $storage::FILENAME => "LEFT",
		      $storage::OFFSET   => "RIGHT",
		      $storage::SIZE     => "RIGHT",
		      $storage::USED     => "CENTER",
		      $storage::READS    => "RIGHT",
		      $storage::WRITES   => "RIGHT",
		      $storage::STATUS   => "CENTER",
		      );

    my $onstat = &onstat("-d");
    my @all_chunk_usage = &get_chunks($onstat);
    close($onstat);

    $onstat = &onstat("-D");
    my @all_chunk_io = &get_chunks($onstat);
    close($onstat);

    my @chunk_usage = &get_chunks_by_dbspace_number($dbsnum, @all_chunk_usage);
    my @chunk_io = &get_chunks_by_dbspace_number($dbsnum, @all_chunk_io);

    my @fixed_chunks = &fix_chunks(@chunk_usage);
    
    my $i = 0;

    for ($i = 0; $i < @fixed_chunks; $i++) {	
	my ($address, $chknum, $dbsnum, $offset, $size, 
	    $free, $blob, $flags, $pathname, $fullpct, $mpathname, $moffset) = split(" ", $fixed_chunks[$i]);  # cvt called
	my $chunkio = &get_chunk_by_number($chknum, @chunk_io);
	my @chkioary = split(' ' , $chunkio);  # cvt called

	my $status = &get_chunk_status($flags);

	&cvt_out($address, $chknum, $dbsnum, $offset, $size, 
	    $free, $blob, $flags, $pathname, $fullpct, $mpathname, $moffset, $status, @chkioary);

	print &list_row(
			td({-align=>'RIGHT'}, a({-href=>&std_sub_href("storage.pl", "chunks", "&action=details&chknum=$chknum")},$chknum)),
			td($pathname),
			td({-align=>'RIGHT'}, $offset),
			td({-align=>'RIGHT'}, $size),
			td({-align=>'CENTER'}, &bar_graph($fullpct)),
			td({-align=>'RIGHT'}, $chkioary[4]),
			td({-align=>'RIGHT'}, $chkioary[5]),
			td({-align=>'CENTER'}, $status),
			);
    }
    
    print &end_list();

    my $addchk = td(&std_button('addchk', $storage::ADD_CHUNK_BUTTON, 
			     "dbsname=$dbsname dbsnum=$dbsnum"));
    my $drop = td(&std_button('dropspace', $storage::DROP_DBSPACE_BUTTON,
                             "dbsname=$dbsname"));

    my $specs = "";
    if ($Major_Version == 9) {

        my $sbspace = ($flags2 =~ /S$/) ? 1 : 0 ;
	if ($sbspace == 1) {

	    $addchk = td(&std_button('addchk2sbspace', $storage::ADD_CHUNK_BUTTON, "dbsname=$dbsname dbsnum=$dbsnum"));
	    $specs = td({-colspan=>'3'}, 
			&std_button('chg_defspecs', $storage::CHG_DEF_SPECS_BUTTON, "sbname=$dbsname"));
	    $drop = td(&std_button('dropsbspace', $storage::DROP_SBSPACE_BUTTON1, "dbsname=$dbsname"));
        }
    }

    print p;
    print table({-width=>'100%'},
	     Tr($addchk, 
		$drop, 
		td(&std_button('dobackup', $storage::BACKUP, 
		   	"dbspaces=$dbsname")),
		td(&std_button('dorestore', $storage::RESTORE,
                            "dbspaces=$dbsname")) 
	       ),
	     Tr(
		td(&std_button('startmir', $storage::START_MIRROR_BUTTON,"dbsname=$dbsname dbsnum=$dbsnum")),
		td(&std_button('stopmir', $storage::STOP_MIRROR_BUTTON,"dbsname=$dbsname dbsnum=$dbsnum")),
		$specs
	       )
	   );
    print &end_section();
}

sub show_drop_sbspace {
    my $space = param('dbsname');
    print &start_dialog(sprintf($storage::DROP_SBSPACE, $space));
    
    print start_form,
    Tr(
	td({-align=>'CENTER', -colspane=>4}, checkbox(-name=>'force', -checked=>0, 
		   -value=>'on', -label=>$storage::FORCE_DROP))
      );
    
    print Tr(td({-colspan=>4}, hr)),
     Tr(td({-colspan=>4, align=>'CENTER'}, 
	  submit_button(sprintf($storage::DROP_SBSPACE_BUTTON2, "")), 
	  &std_hiddens(), 
	  hidden('dbsname', $space),
	  &action("dodropspace")));

    print end_form,
	  &end_dialog();
}

sub do_backup {
    my $dbspaces = param('dbspaces');
    $dbspaces =~ s/,/ /g;

    my $cmd = "onbar -b -L 0 $dbspaces";
    my $onbar = &run($cmd);
    &show_output($cmd, $onbar, $onbar::BACKUP_SPACES_MSG, "onbar.pl", "activity");
}

sub do_restore {
    my $dbspaces = param('dbspaces');
    $dbspaces =~ s/,/ /g;

    my $cmd = "onbar -r $dbspaces";
    my $onbar = &run($cmd);
    &show_output($cmd, $onbar, $onbar::RESTORE_SPACES_MSG, "onbar.pl", "activity");

}

sub do_ondbspdown {
    my $cmd = "onmode -O -y";
    my $onmode = &run($cmd);
    &show_output($cmd, $onmode, $storage::ONDBSPDOWN_MSG, "storage.pl");    
}

sub is_dbspace_mirrored {
    my $status = $UI::NO;
    my (@flags) = split //, $_[0];
    if (@flags[0] eq "M") {
	$status = $UI::YES;
    }
    return $status;
}

sub get_dbspace_status {
    my (@flags) = split //, $_[0];
    my $status = @flags[1];
    if ($status eq '-') {
	$status = $storage::ONLINE;
    } elsif ($status eq 'X') {
	$status = $storage::NEWLY_MIRRORED;
    } elsif ($status eq 'P') {
	$status = $storage::WAITING_LOGICAL;
    } elsif ($status eq 'L') {
	$status = $storage::LOGICAL_RECOVERY;
    } else {
	$status = $storage::RECOVERY;
    }
    return $status;
}

sub get_dbspace_type {
    my (@flags) = split //, $_[0];
    my $type = @flags[2];
    if ($type eq '-') {
	$type = $storage::DBSPACE;
    } elsif ($type eq 'B') {
	$type = $storage::BLOBSPACE;
    } elsif ($type eq 'S' && $Major_Version == 9) {
	$type = $storage::SBSPACE;
    } elsif ($type eq 'S' && $Major_Version == 8) {
	$type = $storage::SKIP_LOG_REPLAY;
    } elsif ($type eq 'T') {
	$type = $storage::TEMPSPACE;
    }

    return $type;
}


sub show_dbspaces() {
    
    print &start_section($storage::DBSPACE_SECTION);
    print &start_list($storage::NAME     => "LEFT",
		      $storage::NUMBER   => "RIGHT",
		      $storage::MIRRORED => "CENTER",
		      $storage::STATUS   => "CENTER",
		      $storage::TYPE     => "CENTER",
		      $storage::CHUNKS   => "RIGHT",
		      $storage::OWNER    => "LEFT",
		      );

    my @dbspaces = &get_dbspace_list();
    
    my $i = 0;

    my @dbspacenames = ();
    for ($i = 0; $i < @dbspaces; $i++) {

	my ($address, $dbsnum, $flags1, $fchunk, $nchunks, 
	    $flags2, $owner, $dbsname)  = &split_dbspace($dbspaces[$i]);
	push(@dbspacenames, $dbsname);

	my $mirrored = &is_dbspace_mirrored($flags2);
	my $type     = &get_dbspace_type($flags2);
	my $status   = &get_dbspace_status($flags2);

	&cvt_out($address, $dbsnum, $flags1, $fchunk, $nchunks, 
		 $owner, $dbsname);
	
	print &list_row(td(a({-href=>&std_href("storage.pl", 
					       "&action=details&dbsnum=$dbsnum&dbsname=$dbsname")},
			     $dbsname)),
			td({-align=>"RIGHT"},  $dbsnum),
			td({-align=>"CENTER"}, $mirrored),
			td({-align=>"CENTER"}, $status),
			td({-align=>"CENTER"}, $type),
			td({-align=>"RIGHT"},  $nchunks),
			td($owner),
			);
    }
    
    my $names = join(",", @dbspacenames);
    print &end_list();

    print p;
    print table({-width=>'100%'});
    
    if ($Major_Version == 8) {
        print Tr(td(&std_button('add', $storage::ADD_SPACE_BUTTON)));
	
    } elsif ($Major_Version == 9) {
	print Tr(td(&std_button('add', $storage::ADD_SPACE_BUTTON)),
		 td(&std_button('add_blob', $storage::ADD_BLOB_BUTTON)),
		 td(&std_button('add_sbspace', $storage::ADD_SBSPACE_BUTTON)),
		 );
    } else {
        print Tr(td(&std_button('add', $storage::ADD_SPACE_BUTTON)),
		 td(&std_button('add_blob', $storage::ADD_BLOB_BUTTON))
		 );
    }
    print Tr(
	     td(&std_button('dobackup', $storage::BACKUP, "dbspaces=$names")),
	     td(&std_button('dorestore', $storage::RESTORE, "dbspaces=$names"))
	     );
    print Tr(
	     td({-colspan=>2}, &std_button('ondbspdown', $storage::ONDBSPDOWN_BUTTON)),
	     );
    print end_table;
    print &end_section();
}

sub do_add_dbspace {

    my $name    = param('space');
    my $chunk   = param('chunk');
    my $mchunk  = param('mchunk');
    my $coffset = param('coffset');
    my $moffset = param('moffset');
    my $size    = param('size');
    my $temp 	= param('temp');
    my $cmd = "";

    if ($Major_Version == 8) {
        my $card    = param('card');
        my $cosvr   = $Coserver;
    
	if ($temp eq "on") {
	    $cmd = qq( create temp );
	} else {
	    $cmd = qq( create );
	}
        $cmd     = $cmd . qq(dbspace $name chunk \"$chunk\" offset $coffset size $size $card);

        if ($mchunk ne "") {
	    $cmd = $cmd . qq( mirror \"$mchunk\" offset $moffset);
        }

        $cmd = $cmd . qq( coserver $cosvr;);
        my $onutil = &onutil($cmd);
        show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG, "storage.pl");

    } else {
	if ($temp eq "on") {
	    $cmd = qq(onspaces -c -d $name -t);
	} else {
	    $cmd = qq(onspaces -c -d $name);
	}
        &create_cooked_file($chunk);

	$cmd = $cmd . qq( -p \"$chunk\" -o $coffset -s $size);
	if ($mchunk ne "") {
            &create_cooked_file($mchunk);
	    $cmd = $cmd . qq( -m \"$mchunk\" $moffset);
	}
	my $oncmd = &run($cmd);
	show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");
    }
}

sub create_cooked_file {
    my ($filename) = @_;
    if (&is_NT()) {
        if (! -e $filename) {
            open(OUT, ">$filename") 
            or whinge(sprintf($Page::CANT_OPEN_FILE, $filename, $!));
            close(OUT);
        }
    }
}

sub space_path_dialog {

    print Tr(td({-colspan=>4},
	  i($storage::ADD_DLG_PRIMARY))),

    Tr(td({-align=>'RIGHT'}, 
	  $storage::ADD_DLG_PATH), 
       td(textfield('chunk', "", 32)),
       td({-align=>'RIGHT'}, 
	  $storage::ADD_DLG_OFFSET), 
       td(textfield('coffset', "", 8)));

    my $card = "";
    if ($Major_Version == 8) {
	$card = popup_menu(-name=>'card',
                     -values=>['KBytes', 'MBytes', 'GBytes'],
                     -default=>'KBytes');
    } else {
	$card = "KBytes";
    }
    print Tr(td({-align=>'RIGHT'}, 
		$storage::ADD_DLG_SIZE), 
	     td({-colspan=>3, -align=>'LEFT'}, textfield('size', "", 8),
		$card)),

    Tr(td({-colspan=>4}, 
	  i($storage::ADD_DLG_MIRROR))),

    Tr(td({-align=>'RIGHT'}, 
	  $storage::ADD_DLG_PATH), 
       td(textfield("mchunk", "", 32)),
       td({-align=>'RIGHT'}, 
	  $storage::ADD_DLG_OFFSET), 
       td(textfield("moffset", "", 8))),

    
}

sub show_add_dbspace {
    
    print &start_dialog($storage::ADD_DLG);
    
    print start_form,
    
    Tr(td({-align=>'RIGHT'}, 
	  $storage::ADD_DLG_NAME), 
       td(textfield('space', "", 32)), 
       td({-align=>'RIGHT'}, 
	  $storage::ADD_DLG_TEMP),
       td(checkbox('temp', 0, "on", "")));

    &space_path_dialog();
    print Tr(td({-colspan=>4}, hr)),
     Tr(td({-colspan=>4, align=>'CENTER'}, 
	  submit_button($storage::ADD_DLG), 
	  &std_hiddens(), 
	  &action("doadd")));

    print end_form;
    
    print &end_dialog();
};

sub do_add_blobspace {
    my $name = param('space');
    my $pagesize = param('pagesize');
    my $pchunk = param('chunk');
    my $poffset = param('coffset');
    my $moffset = param('moffset');
    my $size = param('size');
    my $mirror = param('mchunk');

    my $cmd = "";
    &create_cooked_file($pchunk);
    $cmd = qq(onspaces -c -b $name -g $pagesize -p \"$pchunk\" -o $poffset -s $size);
    if ($mirror ne "") {
        &create_cooked_file($mirror);
	$cmd = $cmd . qq( -m \"$mirror\" $moffset);
    }
    my $oncmd = &run($cmd);
    &show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");
}
 
sub do_add_sbspace {

    my $name = param('space');
    my $pchunk = param('chunk');
    my $poffset = param('coffset');
    my $moffset = param('moffset');
    my $size = param('size');
    my $mirror = param('mchunk');
    my $mdata_size = param('mdata_size');
    my $mdata_offset = param('mdata_offset');
    my $def_list   = param('def_list');
    $def_list =~ s/ /,/g;

    my $cmd = "";
    &create_cooked_file($pchunk);
    $cmd = qq(onspaces -c -S $name -p \"$pchunk\" -o $poffset -s $size);
    if ($mirror ne "") {
        &create_cooked_file($mirror);
        $cmd = $cmd . qq( -m \"$mirror\" $moffset);
    }
    if ($mdata_size ne "") {
	$cmd = $cmd . qq( -Ms $mdata_size);
    }
    if ($mdata_offset ne "") {
	$cmd = $cmd . qq( -Mo $mdata_offset);
    }
    if ($def_list ne "") {
	$cmd = $cmd . qq( -Df "$def_list");
    }

    my $oncmd = &run($cmd);
    &show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");
}

sub show_add_blobspace {
	
    print &start_dialog($storage::ADD_BLOB_DLG);
    print start_form,

    Tr(td({-align=>'RIGHT'},
          $storage::ADD_DLG_NAME),
       td(textfield('space', "", 32)),
       td({-align=>'RIGHT'}, $storage::PAGESIZE),
	td(textfield('pagesize', "", 8)));

    &space_path_dialog();
    print Tr(td({-colspan=>4}, hr));
    print Tr(td({-colspan=>4, align=>'CENTER'}, 
	  submit_button($storage::ADD_BLOB_DLG), 
	  &std_hiddens(), 
	  &action("do_add_blob")));

    print end_form,
    &end_dialog();
}

sub show_add_sbspace {
    
    print &start_dialog($storage::ADD_SBSPACE_DLG);
    print start_form,

    Tr(td({-align=>'RIGHT'},
          $storage::ADD_DLG_NAME),
       td(textfield('space', "", 32)));

    &space_path_dialog();

    print Tr(td({-colspan=>4}, 
	  i($storage::ADD_DLG_MDATA)));

    print Tr(td({-align=>'RIGHT'}, $storage::MDATA_SIZE),
	  td(textfield('mdata_size', "", 8), "KBytes"),
          td({-align=>'RIGHT'}, $storage::MDATA_OFFSET),
	     td(textfield('mdata_offset', "", 8)));

    print Tr(td({-colspan=>4}, 
	  i($storage::ADD_DLG_SMART_OBJECT))),
    Tr(td({-align=>'RIGHT'}, $storage::DEFAULT),
       td({-colspan=>3}, textfield('def_list', "", 60)));

    print Tr(td({-colspan=>4}, hr)),

    Tr(td({-colspan=>4, align=>'CENTER'},
          submit_button($storage::ADD_SBSPACE_DLG),
          &std_hiddens(),
          &action("do_add_sbspace")));

    print end_form,
    &end_dialog();

}

sub do_add_extspace {
    my $name = param('space');
    my $location = param('location');

    my $cmd = "onspaces -c -x $name -l $location";
    my $oncmd = &run($cmd);
    &show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");
}

sub show_drop_extspace {
    print &start_dialog($storage::DROP_EXTSPACE_DLG);
    print start_form,

    Tr(td({-align=>'RIGHT'},
	"$storage::SPACE:"),
       td({-colspan=>3}, textfield('dbsname', "", 32)));
	
    print Tr(td({-colspan=>4}, hr)),

    Tr(td({-colspan=>4, align=>'CENTER'},
          submit_button($storage::DROP_EXTSPACE_DLG),
          &std_hiddens(),
          &action("do_drop_extspace")));

    print end_form,
    &end_dialog();
}

sub show_add_extspace {

    print &start_dialog($storage::ADD_EXTSPACE_DLG);
    print start_form,

    Tr(td({-align=>'RIGHT'},
          $storage::ADD_DLG_NAME),
       td({-colspan=>3}, textfield('space', "", 32))),
    Tr(td({-align=>'RIGHT'},
          $storage::ADD_DLG_LOCATION),
       td({-colspan=>3}, textfield('location', "", 32)));

    print Tr(td({-colspan=>4}, hr)),

    Tr(td({-colspan=>4, align=>'CENTER'},
          submit_button($storage::ADD_EXTSPACE_DLG),
          &std_hiddens(),
          &action("do_add_extspace")));

    print end_form,
    &end_dialog();

}

sub show_extspace_details {
    my $name = param('name');
    my $owner = param('owner');
    my $location = param('loc');

    print &start_section($storage::EXTSPACE_DETAILS);
    print &field_row($storage::NAME, $name,
		     $storage::OWNER, $owner);
    print &field_row($storage::LOCATION, $location);
    print &end_section();
    print p,
        table({-width=>'100%'},
	   Tr(
             td(&std_button('do_drop_extspace', $storage::DROP_EXTSPACE_BUTTON_2, "dbsname=$name"))
             ));


}

sub show_extspaces {

    print &start_section($storage::EXTSPACE_SECTION);
    print &start_list($storage::NAME     => "LEFT",
		      $storage::OWNER    => "LEFT",
		      $storage::LOCATION => "LEFT"
		    );

    my $dbaccess = &sysmaster("select name,owner,locsize,locatio from sysextspaces");

    my @extspaces = &extract($dbaccess, "", "retrieved");
    my @extspaces = extract_dbaccess(4, @extspaces);
    my $i = 0;
    for ($i = 0; $i < @extspaces; $i++) {
        my ($name, $owner, $locsize, $location) = split(' ', $extspaces[$i]);
	if ($name ne "") {
	    print &list_row(
		     td(a({-href=>&std_sub_href("storage.pl","extspaces", "&action=extdetails&name=$name&owner=$owner&loc=$location")}, $name)),
		     td({-align=>'LEFT'}, $owner),
		     td({-align=>'LEFT'}, $location)
		    );
	}
    }
    print &end_list($storage::NO_EXT_SPACES),
    
    Tr(td({-colspan=>2}, &std_button('add_extspace', $storage::ADD_EXTSPACE_BUTTON)),
       td({-colspan=>2}, &std_button('drop_extspace', $storage::DROP_EXTSPACE_BUTTON_1))),
    &end_section;
}
    
sub extract_dbaccess {
	my ($num, @in_rows) = @_;

    my $i = 0;
    my $j = 0;
    my $k = 0;
    my @tmp = ();
    my @rows = ();
    for ($i = 0; $i < @in_rows; $i++) {
        next if $in_rows[$i] =~ m/^\s/;
        my ($col, $val) = split(' ', $in_rows[$i]);
        $tmp[$j++] = $val;
        if ($j == $num) {
            $rows[$k++] = join(' ', @tmp);
            $j = 0;
        }
    }
    return @rows;
}

# drop a dbspace, blobspace or sbspace, pass 1 if dropping an sbspace.
sub do_drop_space {
    my $dbsname = param('dbsname');
    if ($Major_Version == 8) {
        my $onucmd = "drop dbspace $dbsname;";
        my $onutil = &onutil($onucmd);
        show_output("onutil $onucmd", $onutil, $Page::NO_DEF_MSG, "storage.pl");

    } else {
	my $cmd = "onspaces -d $dbsname -y";
	if (param('force') eq "on") {
	    $cmd = "onspaces -d $dbsname -f -y";
	}
	my $oncmd = &run($cmd);
	&show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");
    }
}

sub do_stop_dbspace_mirroring {
    
    my $dbsname = param('dbsname');
    if ($Major_Version == 8) {
        my $onucmd = "alter dbspace $dbsname stop mirroring;";
        my $onutil = &onutil($onucmd);
        show_output("onutil $onucmd", $onutil, $Page::NO_DEF_MSG, "storage.pl");
    
    } else {
	my $cmd = "onspaces -r $dbsname -y";
	my $oncmd = &run($cmd);
	&show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");
    }
}


sub do_start_dbspace_mirroring {
    
    my $dbsname = param('dbsname');
    my $dbsnum = param('dbsnum');
    my $file = param('file');

    my $onstat = &onstat("-d");
    my @all_chunk_usage = &get_chunks($onstat);
    close($onstat);

    my @chunk_usage = &get_chunks_by_dbspace_number($dbsnum, @all_chunk_usage);

    my @fixed_chunks = &fix_chunks(@chunk_usage);

    my $page_size = &get_chunk_page_size();
    my $i = 0;
    my $mchunks = "";

    if ($file eq "") {

        my @mchunkary = ();
        for ($i = 0; $i < @fixed_chunks; $i++) {	
	    my ($address, $chknum, $dbsnum, $offset, $size, 
	        $free, $blob, $flags, $pathname, $fullpct, $mpathname, $moffset) = split(" ", $fixed_chunks[$i]);  # cvt called
	    my $mpathname = param("mchunk$i");
	    my $moffset = param("moffset$i");
	    $offset *= $page_size;

	    if ($Major_Version == 8) {
	        push(@mchunkary, qq(chunk \"$pathname\" offset $offset mirror \"$mpathname\" offset $moffset));

                $mchunks = join(",",@mchunkary);
	    } else {
                &create_cooked_file($mpathname);
	        push(@mchunkary, qq( -p \"$pathname\" -o $offset -m \"$mpathname\" $moffset));
	  	$mchunks = join("", @mchunkary);
	    }
    
        }
    }

    if ($Major_Version == 8) {
    	my $onucmd = "alter dbspace $dbsname start mirroring $mchunks;";
    	my $onutil = &onutil($onucmd);
    	show_output("onutil $onucmd", $onutil, $Page::NO_DEF_MSG, "storage.pl");

    } else {
	my $cmd = "";
 	if ($file ne "") {
	    $cmd = "onspaces -m $dbsname -f $file";
	} else {
	    $cmd = "onspaces -m $dbsname $mchunks -y";
	}
	my $oncmd = &run($cmd);
	show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");
    }
}

sub start_dbspace_mirroring {
    my $dbsname = param('dbsname');
    my $dbsnum = param('dbsnum');

    my $onstat = &onstat("-d");
    my @all_chunk_usage = &get_chunks($onstat);
    close($onstat);

    my @chunk_usage = &get_chunks_by_dbspace_number($dbsnum, @all_chunk_usage);

    my @fixed_chunks = &fix_chunks(@chunk_usage);

    my $page_size = &get_chunk_page_size();

    my $i = 0;

    if ($Major_Version == 8) {
    	print &start_dialog($storage::START_MIRROR_DLG);
    	print start_form;
    } else {
    	print &start_dialog($storage::START_MIRROR_DLG, "$storage::MSG");
    	print start_form;
        print Tr(td({-align=>'RIGHT'}, $storage::FILE),
	         td(textfield('file', "", 30))
	        );
    	print Tr(td({-colspan=>4}, hr));
    }
    

    for ($i = 0; $i < @fixed_chunks; $i++) {	
	my ($address, $chknum, $dbsnum, $offset, $size, 
	    $free, $blob, $flags, $pathname, $fullpct, $mpathname, $moffset) = split(" ", $fixed_chunks[$i]);  # cvt called
    
	$offset *= $page_size;

	print Tr(td({-colspan=>4}, em($storage::ADD_DLG_PRIMARY)));
	print Tr(td({-align=>'RIGHT'}, $storage::ADD_DLG_PATH), td($pathname),
		 td({-align=>'RIGHT'}, $storage::ADD_DLG_OFFSET), td($offset));
	print Tr(td({-colspan=>4}, em($storage::START_MIRROR_NAME)));
	print Tr(td({-align=>'RIGHT'}, 
		    $storage::ADD_DLG_PATH), 
		 td(textfield("mchunk$i", "", 32)),
		 td({-align=>'RIGHT'}, 
		    $storage::ADD_DLG_OFFSET), 
		 td(textfield("moffset$i", "", 8)));
    }
    print Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'}, 
	  submit_button($storage::START_MIRROR_DLG), 
	  &std_hiddens(), hidden("dbsnum", $dbsnum), 
	  hidden("dbsname", $dbsname),
	  &action("dostartmir"))
       );

    print end_form;
    print &end_dialog();
    
}

sub do_drop_chunk {
    my $dbsname = param('dbsname');
    my $chknum = param('chknum');

    my @chunks = &get_chunks_usage();
    my $chunk = &get_chunk_by_number($chknum, @chunks);
    my $page_size = &get_chunk_page_size();

    my ($address, $chknum2, $dbsnum, $offset, $size, 
	$free, $blob, $flags, $pathname, $fullpct, $mpathname, $moffset) = &split_chunk($chunk);
    $offset = $offset * $page_size;

    if ($Major_Version == 8) {
    	my $onucmd = qq(ALTER DBSPACE $dbsname DROP CHUNK \"$pathname\" OFFSET $offset;);
    	my $onutil = &onutil($onucmd);
    	show_output("onutil $onucmd", $onutil, $Page::NO_DEF_MSG, "storage.pl");

    } else {
	my $cmd = qq(onspaces -d $dbsname -p \"$pathname\" -o $offset);
	$cmd = $cmd . qq( -y);
	my $oncmd = &run($cmd);
	show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");
    }
}

sub do_offline_chunk {
    my $dbsname = param('dbsname');
    my $chknum = param('chknum');
    
    my @chunks = &get_chunks_usage();
    my $chunk = &get_chunk_by_number($chknum, @chunks);
    my $page_size = &get_chunk_page_size();

    my ($address, $chknum2, $dbsnum, $offset, $size, 
	$free, $blob, $flags, $pathname, $fullpct, $mpathname, $moffset) = &split_chunk($chunk);
    
    $offset = $offset * $page_size;

    if ($Major_Version == 8) {
    	my $onucmd = qq(ALTER DBSPACE $dbsname OFFLINE CHUNK \"$pathname\" OFFSET $offset;);
    	my $onutil = &onutil($onucmd);
    	show_output("onutil $onucmd", $onutil, $Page::NO_DEF_MSG, "storage.pl");

    } else {
	my $cmd = qq(onspaces -s $dbsname -p \"$pathname\" -o $offset -D -y);
	my $oncmd = &run($cmd);
	show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");
    }
}


sub do_online_chunk {
    my $dbsname = param('dbsname');
    my $chknum = param('chknum');

    my @chunks = &get_chunks_usage();
    my $chunk = &get_chunk_by_number($chknum, @chunks);
    my $page_size = &get_chunk_page_size();

    my ($address, $chknum2, $dbsnum, $offset,  $size, 
	$free, $blob, $flags, $pathname, $fullpct, $mpathname, $moffset) = &split_chunk($chunk);
    
    $offset = $offset * $page_size;

    if ($Major_Version == 8) {
    	my $onucmd = qq(ALTER DBSPACE $dbsname ONLINE CHUNK \"$pathname\" OFFSET $offset;);
    	my $onutil = &onutil($onucmd);
    	show_output("onutil $onucmd", $onutil, $Page::NO_DEF_MSG, "storage.pl");

    } else {
        my $cmd = qq(onspaces -s $dbsname -p \"$pathname\" -o $offset -O -y);
        my $oncmd = &run($cmd);
        show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "storage.pl");
    }
}

sub show_chunk_details {
    my $chknum = param('chknum');

    my @chunks = &get_chunks_usage();
    my @chunk_io = &get_chunks_io();

    my $chunk = &get_chunk_by_number($chknum, @chunks);
    my ($address, $chknum2, $dbsnum, $offset, $size, $free, $blob, $flags,
	$pathname, $fullpct, $mpathname, $moffset, $maddress, $mfree, 
	$mflags, $mfullpct) = &split_chunk($chunk);

    my @dbspaces = &get_dbspace_list();

    my $dbspace = &get_dbspace_by_number($dbsnum, @dbspaces);

    my (@dbsarray) = &split_dbspace($dbspace);
    my $dbsname = $dbsarray[$#dbsarray];

    my $chunkio = &get_chunk_by_number($chknum, @chunk_io);
    my @chkioary = split(' ' , $chunkio);  # cvt called

    &cvt_out($address, $chknum, $dbsnum, $offset, $size, $free, $blob, 
	$flags, $pathname, $fullpct, $mpathname, $moffset, $maddress, 
	$mfree, $mflags, $mfullpct, @chkioary);
    
    print &start_section($storage::CHUNK_DETAILS);

    print &field_row($storage::NUMBER, $chknum,
		     $storage::SPACE, a({-href=>&std_sub_href("storage.pl", "spaces", "&action=details&dbsnum=$dbsnum")}, $dbsname));

    print &field_row($storage::FILENAME, $pathname,
		     $storage::OFFSET, $offset);

    print &field_row($storage::SIZE, $size,
		     $storage::FREE, $free);

    print &field_row($storage::STATUS, &get_chunk_status($flags),
		     $storage::USED, &bar_graph($fullpct));

    print &field_row($storage::READS, $chkioary[4],
		     $storage::WRITES, $chkioary[5]);

    print &field_row($storage::FLAGS, $flags,
		     $storage::ADDRESS, $address);


    if (defined $mpathname) {
    	print &end_section();
	print &start_section($storage::MIRROR_CHUNK_SECTION);

	print &field_row($storage::FILENAME,
			 $mpathname, $storage::OFFSET, $moffset);
	print &field_row($storage::FREE,
			 $mfree, $storage::USED, &bar_graph($mfullpct));
	print &field_row($storage::FLAGS,
			 $mflags, $storage::ADDRESS, $maddress);
    }

    if ($Major_Version == 9) {
	if ($flags =~ /^P.S$/) {
    	    my @meta = &get_metadata_info($chknum, @chunks);
	    if ($meta[0] eq "Metadata") {
		print &end_section();
		print &start_section($storage::METADATA_SECTION);
    	        print &field_row($storage::SIZE, $meta[1],
				 $storage::FREE, $meta[2]);
	    }
	}
    }
	
    print Tr(td({-colspan=>4}, ""));
    my $extras = "dbsname=$dbsname chknum=$chknum";
    print Tr(
	     td({-colspan=>2, -align=>'center'},
		&std_button('drop', $storage::DROP_CHUNK_BUTTON,$extras)),
	     td(&std_button('offline', $storage::OFFLINE_CHUNK_BUTTON,$extras)),
	     td(&std_button('online', $storage::ONLINE_CHUNK_BUTTON, $extras))
	    );

    print &end_section();
}

sub show_chunks {
    my @dbspaces = &get_dbspace_list();
    my @chunks = &get_chunks_usage();
    my @chunkio = &get_chunks_io();

    my @fixed_chunks = &fix_chunks(@chunks);
    
    my $i = 0;
    print &start_section(sprintf($storage::CHUNKS_SECTION));
    print &start_list($storage::NUMBER   => "RIGHT",
		      $storage::DBSPACE  => "LEFT",
		      $storage::FILENAME => "LEFT",
		      $storage::OFFSET   => "RIGHT",
		      $storage::SIZE     => "RIGHT",
		      $storage::USED     => "CENTER",
		      $storage::READS    => "RIGHT",
		      $storage::WRITES   => "RIGHT",
		      $storage::STATUS   => "CENTER"
		      );


    for ($i = 0; $i < @fixed_chunks; $i++) {
	my ($address, $chknum, $dbsnum, $offset, $size, 
	    $free, $blob, $flags, $pathname, $fullpct, $mpathname, $moffset)
	    = &split_chunk($fixed_chunks[$i]);
	my $dbspace = &get_dbspace_by_number($dbsnum, @dbspaces);
	my $chunkio = &get_chunk_by_number($chknum, @chunkio);
	my @chkioary = split(' ', $chunkio);
	my (@dbsarray) = &split_dbspace($dbspace);
	my $dbsname = $dbsarray[$#dbsarray];

	my $status = &get_chunk_status($flags);

	&cvt_out($address, $chknum, $dbsnum, $offset, $size, $blob, $pathname, $fullpct, $mpathname, $moffset, $dbsname);

	print &list_row(
			td({-align=>'RIGHT'},a({-href=>&std_sub_href("storage.pl", "chunks", "&action=details&chknum=$chknum")},$chknum)),
			td(a({-href=>&std_sub_href("storage.pl", "spaces", "&action=details&dbsnum=$dbsnum")}, $dbsname)),
			td($pathname),
			td({-align=>'RIGHT'}, $offset),
			td({-align=>'RIGHT'},$size),
			td({-align=>'CENTER'}, &bar_graph($fullpct)),
			td({-align=>'RIGHT'}, $chkioary[4]),
			td({-align=>'RIGHT'}, $chkioary[5]),
			td({-align=>'CENTER'}, $status),
			);
    }
    
    print &end_list();
    print &end_section();
}

sub do_dataskip_off {
    my $which = param('which');
    my $dbspaces = param('dbspaces');
    if ($which eq $storage::DATASKIP_ALL) {
	$dbspaces = "";
    }
    my $cmd = "onspaces -fy OFF $dbspaces";

    #dataskip can only be run on coserver 1

    my $tmpcoserver;
    if ($Major_Version == 8) {
    	$tmpcoserver = $Coserver;
    	&Cmd::set_active_coserver(1);
    }
    my $onspaces = &run($cmd);
    if ($Major_Version == 8) {
    	&Cmd::set_active_coserver($tmpcoserver);
    }
    show_output($cmd, $onspaces, $Page::NO_DEF_MSG, "storage.pl");
}

sub show_dataskip_off {
    print &start_dialog($storage::DATASKIP_OFF);
    
    print start_form,
    
    Tr(td({-align=>'RIGHT'}, 
	  $storage::WHICH_DBSPACES), 
       td(radio_group(-name=>'which',
		      -value=>[$storage::DATASKIP_ALL, $storage::DATASKIP_SEL],
		      -default=>$storage::DATASKIP_ALL))),
    Tr(td({-align=>'RIGHT'}, 
	  $storage::SELECTED_DBSPACES), 
       td(textfield('dbspaces', "", 60))),
    Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'}, 
	  submit_button($storage::DATASKIP_OFF), 
	  &std_hiddens(), 
	  &action("dooff"))),

    end_form;
    
    print &end_dialog();
       
}

sub do_dataskip_on {
    my $which = param('which');
    my $dbspaces = param('dbspaces');
    if ($which eq $storage::DATASKIP_ALL) {
	$dbspaces = "";
    }
    my $cmd = "onspaces -fy ON $dbspaces";

    #dataskip can only be run on coserver 1

    my $tmpcoserver;
    if ($Major_Version == 8) {
    	$tmpcoserver = $Coserver;
    	&Cmd::set_active_coserver(1);
    }
    my $onspaces = &run($cmd);
    if ($Major_Version == 8) {
    	&Cmd::set_active_coserver($tmpcoserver);
    }
    show_output($cmd, $onspaces, $Page::NO_DEF_MSG, "storage.pl");
}

sub show_dataskip_on {
    print &start_dialog($storage::DATASKIP_ON);
    
    print start_form,
    
    Tr(td({-align=>'RIGHT'}, 
	  $storage::WHICH_DBSPACES), 
       td(radio_group(-name=>'which',
		      -value=>[$storage::DATASKIP_ALL, $storage::DATASKIP_SEL],
		      -default=>$storage::DATASKIP_ALL))),
    Tr(td({-align=>'RIGHT'}, 
	  $storage::SELECTED_DBSPACES), 
       td(textfield('dbspaces', "", 60))),
    Tr(td({-colspan=>4}, hr)),
    
    Tr(td({-colspan=>4, align=>'CENTER'}, 
	  submit_button($storage::DATASKIP_ON), 
	  &std_hiddens(), 
	  &action("doon"))),

    end_form;
    
    print &end_dialog();
}

sub show_dataskip {
    my $onstat = &onstat("-f", 3);
    print &start_section($storage::DATASKIP);
    print &start_output();
    while (<$onstat>) {
	print $_;
    }
    print &end_output();
    print p;
    if ($Major_Version != 8) {
	print Tr(td({-colspan=>2}, &std_button('off', $storage::DATASKIP_OFF_BUTTON)),
		 td({-colspan=>2}, &std_button('on', $storage::DATASKIP_ON_BUTTON)),
		 );
    }
    print &end_section();
}

sub dbspaces_actions {
    my $action = param('action');
    if ($action eq "addchk") {
	&show_add_chunk();
    } elsif ($action eq "doaddchk") {
	&do_add_chunk();

    } elsif ($action eq "addchk2sbspace") {
	&show_add_chk2sbspace();
    } elsif ($action eq "doaddchk2sbspace") {
	&do_add_chk2sbspace();

    } elsif ($action eq "add") {
	&show_add_dbspace();
    } elsif ($action eq "dropspace") {
	&confirm($storage::CONFIRM_DROP_SPACE);
    } elsif ($action eq "dropsbspace") {
	&show_drop_sbspace();
    } elsif ($action eq "dodropspace") {
	&do_drop_space();

    } elsif ($action eq "doadd") {
	&do_add_dbspace();
    } elsif ($action eq "details") {
	&show_dbspace_details(param('dbsnum'));
    } elsif ($action eq "startmir") {
	&start_dbspace_mirroring();
    } elsif ($action eq "dostartmir") {
	&do_start_dbspace_mirroring();
    } elsif ($action eq "stopmir") {
	&do_stop_dbspace_mirroring();
    } elsif ($action eq "dobackup") {
	&do_backup();
    } elsif ($action eq "dorestore") {
	&do_restore();
    } elsif ($action eq "ondbspdown") {
	&confirm($storage::ONDBSPDOWN_QTN);
    } elsif ($action eq "doondbspdown") {
	&do_ondbspdown();

    } elsif ($action eq "add_blob") {
	&show_add_blobspace();
    } elsif ($action eq "do_add_blob") {
	&do_add_blobspace();
    } elsif ($action eq "add_sbspace") {
	&show_add_sbspace();
    } elsif ($action eq "do_add_sbspace") {
	&do_add_sbspace();
    } elsif ($action eq "chg_defspecs") {
        &show_chg_defspecs();
    } elsif ($action eq "do_chg_defspecs") {
        &do_chg_defspecs();

    } else {
	&show_dbspaces();
    }
}

sub chunks_actions {
    my $action = param('action');
    if ($action eq "drop") {
	&confirm($storage::CONFIRM_DROP_CHUNK);
    } elsif($action eq "dodrop") {
	&do_drop_chunk();
    } elsif ($action eq "offline") {
	&do_offline_chunk();
    } elsif ($action eq "online") {
	&do_online_chunk();
    } elsif ($action eq "details") {
	&show_chunk_details();
    } else {
	&show_chunks();
    }
}

sub dataskip_actions {
    my $action = param('action');
    if ($action eq "doon") {
	&do_dataskip_on();
    } elsif ($action eq "dooff") {
	&do_dataskip_off();
    } elsif ($action eq "off") {
	&show_dataskip_off();
    } elsif ($action eq "on") {
	&show_dataskip_on();
    } else {
	&show_dataskip();
    }
}

sub extspaces_actions {
    my $action = param('action');
    if ($action eq "add_extspace") {
 	&show_add_extspace();
    } elsif ($action eq "do_add_extspace") {
	    &do_add_extspace();
    } elsif ($action eq "drop_extspace") {
	&show_drop_extspace();
    } elsif ($action eq "do_drop_extspace") {
	&do_drop_space();
    } elsif ($action eq "extdetails") {
	&show_extspace_details();
    } else {
	&show_extspaces();
    }
}

sub main {
    
    &print_normal_start($storage::TITLE, "storage.pl");
    
    if (&shm_ok()) {
	if ($Submenu eq "spaces") {
	    &dbspaces_actions();
	} elsif ($Submenu eq "chunks") {
	    &chunks_actions();
	} elsif ($Submenu eq "dataskip") {
	    &dataskip_actions();
	} elsif ($Submenu eq "extspaces") {
	    if ($Major_Version == 9) {
	        &extspaces_actions();
	    } else {
		print &wrong_version();
	    }
	} else {
	    print em("Unknown submenu!");
	}
    }

    &print_normal_end();
};


