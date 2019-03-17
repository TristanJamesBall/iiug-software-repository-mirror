#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::check;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

sub get_database_names {
    my @databases = &get_databases();

    my $i = 0;
    my @names = ();
    for ($i = 0; $i < @databases; $i++) {
        my ($name, $other) = split(' ',$databases[$i], 2);
        push (@names, "$name");
    }
    return @names;
}

sub display_database_field {
    my $name = $_[0];

    if ($In_Online ==1) {
        my @databases = &get_database_names();
        print Tr(td({-align=>'RIGHT'}, $check::DATABASE),
                 td({-colspan=>3}, popup_menu(-name=>$name,
                                              -values=>\@databases,
                                              -default=>"")));

    } else {
        print Tr(td({-align=>'RIGHT'}, $check::DATABASE),
                 td({-colspan=>3}, textfield(-name=>$name,
                                             -default=>"",
                                             -size=>32)));
    }
}

sub get_coserver_names {
    my @coservers = &get_coservers();
    my @coservernames = ();
    my $i = 0;
    for ($i = 0; $i < @coservers; $i++) {
        push(@coservernames, join(".", $Env, $i + 1));
    }
    return @coservernames;
}

sub display_coserver_field {
    my $name = $_[0];

    my @coservernames = &get_coserver_names();
    print Tr(td({-align=>'RIGHT'}, "$check::COSERVER $check::DEFAULT"),
             td({-colspan=>3}, checkbox_group(-name=>$name,
                                              -value=>[@coservernames],
                                              -cols=>2)));
}

sub display_owner_field {
    my $name = $_[0];

    print Tr(td({-align=>'RIGHT'}, $check::OWNER),
          td({-colspan=>3}, textfield($name, "", 32)));
}

sub display_table_field {
    my $name = $_[0];

    print Tr(td({-align=>'RIGHT'}, $check::TABLE),
             td({-colspan=>3}, textfield($name, "", 32)));
}

sub display_fragdbs_field {
    my $name = $_[0];

    print Tr(td({-align=>'RIGHT'}, $check::DBSPACE),
             td({-colspan=>3}, textfield($name, "", 32)));
}

sub display_partnum_field {
    my $name = $_[0];

    print Tr(td({-align=>'RIGHT'}, $check::PARTNUM),
             td({-colspan=>3}, textfield($name, "", 16)));
}

sub display_pagenum_field {
    my $name = $_[0];

    print Tr(td({-align=>'RIGHT'}, $check::PAGENUM),
             td({-colspan=>3}, textfield($name, "", 16)));
}

sub show_check_catalogs() {

    print &start_dialog($check::CATALOGS);
    print start_form;

    if ($In_Online ==1) {
 	my @names = &get_database_names();

	print Tr(td({-colspan=>4}, $check::OPT_DATABASE . 
		    popup_menu(-name=>'database', 
				-values=>["<all>", @names], 
			       -default=>"" )));
    } else {
	print Tr(td({-colspan=>4}, $check::OPT_DATABASE . 
		    textfield(-name=>'database',-default=>"",-size=>32)));
    }
    print Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, align=>'CENTER'}, 
	  submit($check::CHECK_BUTTON), &std_hiddens(), 
	  &action($check::CATALOGS_ACTION)));

    print end_form, &end_dialog;

}

sub do_check_catalogs() {

    my $database = param('database');
    if ($database eq "<all>") {
	$database = "";
    }

    my $check = 0;
    my $cmd = "";
    if ($Major_Version == 8) {
    	$cmd = "check catalogs $database;";
    	$check = &onutil($cmd);
    	&show_output("onutil $cmd", $check, $PAGE::NO_DEF_MSG);
    } else {
	$cmd = "oncheck -cc $database";
	$check = &run($cmd);
    	&show_output("$cmd", $check, $PAGE::NO_DEF_MSG);
    }
}

#---------------- check space -------------------------------------------
sub show_check_space() {

    print &start_dialog($check::SPACE);
    print start_form;
    
    if ($Major_Version == 8) {
   	&display_coserver_field('coservers');
    }
    
    print Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::CHECK_SPACE_BUTTON), 
	  &std_hiddens(), 
	  &action($check::SPACE_ACTION)));
    
    print end_form, &end_dialog();
}

sub do_check_space() {

    my $cmd = "";
    my $check = 0;

    if ($Major_Version == 8) {
    	my @coservers = param('coservers');
    	my $coserverlist = join(",", @coservers);
    	my $coserver_sec = '';

    	if ($coserverlist) {
	    $coserver_sec = "coserver $coserverlist";
    	}
    	$cmd = "check space $coserver_sec display;";
    	$check = &onutil($cmd);
    	&show_output("onutil $cmd", $check, $PAGE::NO_DEF_MSG);

    } else {
	$cmd = "oncheck -pe";
	$check = &run($cmd);
    	&show_output("$cmd", $check, $PAGE::NO_DEF_MSG);
    }
}

sub do_display_blobstat_dbase {
    my $database = param('database');
    my $cmd = "oncheck -pB $database";
    my $out = &run($cmd);
    &show_output($cmd, $out, $PAGE::NO_DEF_MSG);
}

sub show_display_blobstat_dbase() {
    print &start_dialog($check::BLOBSTAT_DATABASE);
    print start_form;

    &display_database_field('database');

    print Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, align=>'CENTER'},
          submit($check::BLOBSTAT_DATABASE),
          &std_hiddens(),
          &action('disp_blobstat_dbase')));

    print end_form, &end_dialog();
}

sub do_display_blobstat_table {
    my $database = param('tab_database');
    my $owner = param('owner');
    my $table = param('table');
    my $dbspace = param('dbspace');

    if ($owner ne "") {
	$owner = "$owner.";
    }
    if ($dbspace ne "") {
	$dbspace = ",$dbspace";
    }
    my $cmd = "oncheck -pB $database:$owner$table$dbspace";
    my $out = &run($cmd);
    &show_output($cmd, $out, $PAGE::NO_DEF_MSG);
}

sub show_display_blobstat_table() {
    print &start_dialog($check::BLOBSTAT_TABLE);
    print start_form;

    &display_database_field('tab_database');
    &display_owner_field('owner');
    &display_table_field('table');
    &display_fragdbs_field('dbspace');

    print Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, align=>'CENTER'},
          submit($check::BLOBSTAT_TABLE),
          &std_hiddens(),
          &action('disp_blobstat_table')));

    print end_form, &end_dialog();
}

sub show_space_dialogs {
    &show_check_space();
    if ($Major_Version == 9) {
	&show_check_metadata();
    }
    if ($Major_Version != 8) {
	&show_display_blobstat_dbase();
	&show_display_blobstat_table();
    }
}
#------------------ check reserved --------------------------------------------
sub show_check_reserved() {

    print &start_dialog($check::RESERVED);
    print start_form;

    my @page_names = ();
    my %page_labels = ();
    print Tr(td({-colspan=>4}, em('Reserved Pages (Optional)')));
    if ($Minor_Version > 21) {
            @page_names =(
			  $check::PAGE_PZERO, $check::PAGE_CONFIG,
			  $check::PAGE_CKPT,  $check::PAGE_DBSP,
			  $check::PAGE_CHUNKS,$check::PAGE_MCHUNK,
			  $check::PAGE_PCHUNK, $check::PAGE_ARCH,
			  $check::PAGE_SAFEWRITE);
            %page_labels = (
			    $check::PAGE_PZERO => $check::PZERO_LABEL,
			    $check::PAGE_CONFIG=>$check::CONFIG_LABEL, 
			    $check::PAGE_CKPT=>$check::CKPT_LABEL,
			    $check::PAGE_DBSP=>$check::DBSP_LABEL, 
			    $check::PAGE_CHUNKS=>$check::CHUNKS_LABEL,
			    $check::PAGE_MCHUNK=>$check::MCHUNK_LABEL, 
			    $check::PAGE_PCHUNK=>$check::PCHUNK_LABEL,
			    $check::PAGE_ARCH=>$check::ARCH_LABEL, 
			    $check::PAGE_SAFEWRITE=>$check::SAFEWRITE_LABEL);
    } else {
	    @page_names =(
			  $check::PAGE_PZERO, $check::PAGE_CONFIG,
			  $check::PAGE_CKPT,  $check::PAGE_DBSP,
			  $check::PAGE_MCHUNK,
			  $check::PAGE_PCHUNK, $check::PAGE_ARCH,
			  $check::PAGE_SAFEWRITE);
            %page_labels = (
			    $check::PAGE_PZERO => $check::PZERO_LABEL,
			    $check::PAGE_CONFIG=>$check::CONFIG_LABEL,
			    $check::PAGE_CKPT=>$check::CKPT_LABEL,
			    $check::PAGE_DBSP=>$check::DBSP_LABEL,
			    $check::PAGE_MCHUNK=>$check::MCHUNK_LABEL,
			    $check::PAGE_PCHUNK=>$check::PCHUNK_LABEL,
			    $check::PAGE_ARCH=>$check::ARCH_LABEL,
			    $check::PAGE_SAFEWRITE=>$check::SAFEWRITE_LABEL);
    }

    print Tr(td({-colspan=>4}, checkbox_group(-name=>'pages', 
						  -values=>\@page_names,
						  -default=>$check::ALL_PAGES,
						  -labels=>\%page_labels,
						  -columns=>2)));
    &display_coserver_field('coservers');

    print Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::CHECK_BUTTON), 
	  &std_hiddens(), 
	  &action($check::RESERVED_ACTION)));

    print end_form, &end_dialog();
}

sub do_check_reserved() {

    my $cmd = "";
    my $msg = $Page::NO_DEF_MSG;
    my $check = 0;

    if ($Major_Version == 8) {
        my @pages = param('pages');
        my $pagelist = join(",", @pages);

    	my @coservers = param('coservers');
    	my $coserverlist = join(",", @coservers);

    	my $page_sec = "";
    	my $coserver_sec = "";
    	if ($pagelist) {
            $page_sec = "page $pagelist";
        }
        if ($coserverlist) {
            $coserver_sec = "coserver $coserverlist";
        }
        $cmd = "check reserved $page_sec $coserver_sec display;";

        $check = &onutil($cmd);
        &show_output("onutil $cmd", $check, $msg);
    } else {
	$cmd = "oncheck -pr";
	$check = &run($cmd);
	$msg = "";
        &show_output("$cmd", $check, $msg);
    }
}

#------------------- check logs ----------------------------------------------
sub show_check_logs() {

    	print &start_dialog($check::LOGS);
    	print start_form;
	
    	if ($Major_Version == 8) {
	    print Tr(td({-align=>'RIGHT'}, $check::LOG_NUMBER),
	             td({-colspan=>3}, textfield('log_number', "", 8)));
	    
 	    &display_coserver_field('coservers');
    	}
	
	print Tr(td({-colspan=>4}, hr)),
	Tr(td({-colspan=>4, align=>'CENTER'},
	      submit($check::CHECK_BUTTON), 
	      &std_hiddens(), 
	      &action($check::LOGS_ACTION)));
	
	print end_form, &end_dialog();
}

sub do_check_logs() {

    my $cmd = "";
    my $oncmd = "";

    if ($Major_Version == 8) {
        my $log_number = param('log_number');
        my @coservers = param('coservers');
        my $coserverlist = join(",", @coservers);
        my $log_sec = "";
        my $coserver_sec = "";

        if ($log_number ne "") {
 	    $log_sec = "uniqid $log_number";
        }
        if ($coserverlist) {
     	    $coserver_sec = "coserver $coserverlist";
        }
        $cmd = "onutil check logs $log_sec $coserver_sec display;";
	$oncmd = &run($cmd);

    } else {
	$cmd = "oncheck -pR";
	$oncmd = &run($cmd);
	my @oncheck = &extract($oncmd, $check::START_LOG_CHECK_STR,
			       $check::END_LOG_CHECK_STR);

	print &start_dialog($Page::CMD_OUTPUT, $cmd), &start_output();
	print "$check::START_LOG_CHECK_STR \n\n";
    	my $i = 0;
    	for ($i = 0; $i < @oncheck; $i++) {
            next if $i == 0 and $oncheck[0] eq "\n"; # a single newline at the beginning is like nothing
            print $oncheck[$i];
    	}
 	print &end_output, end_dialog();
    }
    &show_output("$cmd", $oncmd, $Page::NO_DEF_MSG);
}

sub do_display_logpage_table {
    my $database = param('database');
    my $owner = param('owner');
    my $table = param('table');
    my $dbspace = param('dbspace');
    my $rowid = param('rowid');

    if ($rowid !~ /^0x/) {
	$rowid = "0x$rowid";
    }
    if ($owner ne "") {
	$owner = "$owner.";
    }
    if ($dbspace ne "") {
	$dbspace = ",$dbspace";
    }
    my $cmd = "oncheck -pp $database:$owner$table$dbspace $rowid";
    my $out = &run($cmd);
    &show_output($cmd, $out, $Page::NO_DEF_MSG);
}

sub show_display_logpage_table {
    print &start_dialog($check::LOGPAGE_TABLE);
    print start_form;

    &display_database_field('database');
    &display_owner_field('owner');
    &display_table_field('table');
    &display_fragdbs_field('dbspace');

    print Tr(td({-align=>'RIGHT'}, $check::ROWID),
             td({-colspan=>3}, textfield('rowid', "", 8)));	

    print Tr(td({-colspan=>4}, hr)),
        Tr(td({-colspan=>4, align=>'CENTER'},
              submit($check::LOGPAGE_TABLE),
              &std_hiddens(),
              &action("disp_logpage_table")));

    print end_form, &end_dialog();
}

sub do_display_logpage_tblspace {
    my $part_chk = param('part_chk');
    my $pagenum = param('pagenum');
    my $chk = param('chk');
    my $cmd = "";
    
    if ($chk eq "on") {
	$cmd = "oncheck -pP $part_chk $pagenum";
    } else {
        $cmd = "oncheck -pp $part_chk $pagenum";
    }
    my $out = &run($cmd);
    &show_output($cmd, $out, $Page::NO_DEF_MSG);
}

sub show_display_logpage_tblspace {
    print &start_dialog($check::LOGPAGE_TBLSPACE);
    print start_form;

    print Tr(td({-align=>'RIGHT'}, $check::PARTNUM_CHKNUM),
             td({-colspan=>3}, textfield('part_chk', "", 10)),
	     td({-align=>'LEFT'}, checkbox(-name=>'chk', -checked=>0,
                        -value=>"on", -label=>$check::CHUNK)));
    print Tr(td({-align=>'RIGHT'}, $check::PAGENUM2),
             td({-colspan=>3}, textfield('pagenum', "", 10)));

    print Tr(td({-colspan=>4}, hr)),
        Tr(td({-colspan=>4, align=>'CENTER'},
              submit($check::LOGPAGE_TBLSPACE),
              &std_hiddens(),
              &action("disp_logpage_tblspace")));

    print end_form, &end_dialog();
}

sub do_display_logpage_chknum {
    my $chknum = param('chknum');
    my $pagenum = param('chk_pagenum');
    my $cmd = "oncheck -pP $chknum $pagenum";
    my $out = &run($cmd);
    &show_output($cmd, $out, $Page::NO_DEF_MSG);
}

sub show_display_logpage_chknum {
    print &start_dialog($check::LOGPAGE_CHKNUM);
    print start_form;

    print Tr(td({-align=>'RIGHT'}, $check::CHKNUM),
             td({-colspan=>3}, textfield('chknum', "", 8)));
    print Tr(td({-align=>'RIGHT'}, $check::PAGENUM2),
             td({-colspan=>3}, textfield('chk_pagenum', "", 8)));

    print Tr(td({-colspan=>4}, hr)),
        Tr(td({-colspan=>4, align=>'CENTER'},
              submit($check::LOGPAGE_CHUNK),
              &std_hiddens(),
              &action("disp_logpage_chunk")));

    print end_form, &end_dialog();
}

#------------------ check data -------------------------------------------------
sub  check_data_database() {

    print &start_dialog($check::DATA . $check::IN_DATABASE, ""),
    start_form;
    
    &display_database_field('data_database');

    my $blob = checkbox(-name=>'database_blobs', -checked=>0,
			-value=>"on", -label=>$check::WITH_BLOBS);
    my $lock = checkbox(-name=>'database_lock', -checked=>0,
			-value=>"on", -label=>$check::LOCK);
    my $repair = checkbox(-name=>'database_repair', -checked=>0,
			  -value=>"on", -label=>$check::REPAIR);

    if ($Major_Version == 8) {
	&display_coserver_field('database_coservers');

    	if ($Minor_Version > 21) {
	    print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		     td({-colspan=>3}, $blob . $lock . $repair));
	} else {
	     print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
                 td({-colspan=>3}, $blob));
	}
    } else {
	print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		 td({-colspan=>3}, $blob));
    }

    print Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::DATA . $check::IN_DATABASE), 
	  &std_hiddens(), 
	  &action($check::DATA_DATABASE_ACTION)));

    print end_form, &end_dialog();
}

sub do_check_data_database() {

    my $database = param('data_database');
    my $blobs = param('database_blobs');
    my $repair = param('database_repair');
    my $cmd = "";
    my $check = 0;
    my $blobs_opt = "";
    my $repair_opt = "";

    if ($Major_Version == 8) {
        my @coservers = param('database_coservers');
        my $coserverlist = join(",", @coservers);

        my $lock_opt = "";
        my $coserver_sec = "";
        if ($coserverlist) {
	    $coserver_sec = "coserver $coserverlist";
        }
        if ($blobs eq "on") {
	    $blobs_opt = "with blobs";
        }
        if ($repair eq "on") {
	    $repair_opt = "repair";
        }
	if ($Minor_Version > 21 ) {
    	    my $lock = param('database_lock');
            if ($lock eq "on") {
	        $lock_opt = "lock";
            }
            $cmd = "check data $blobs_opt in database $database $coserver_sec $lock_opt $repair_opt display;";

	} else {
	    $cmd = qq(check table data $blobs_opt database $database $coserver_sec display data;);
	}

        $check = &onutil($cmd);
    	&show_output("onutil $cmd", $check, $PAGE::NO_DEF_MSG);

    } else {

        $repair_opt = "";	 #only report inconsistency, don't repair
 	my $check_option = "-cd";  #no blobs
	if ($blobs eq "on") {
            $check_option = "-cD";
        }
	$cmd = "oncheck $check_option $repair_opt $database";
	$check = &run($cmd);
    	&show_output("$cmd", $check, $PAGE::NO_DEF_MSG);
    }
}

sub check_data_table() {

    print &start_dialog($check::DATA . $check::IN_TABLE, ""),
    start_form;

    &display_database_field('tab1_database');
    &display_owner_field('tab1_owner');
    &display_table_field('tab1_table');
    &display_coserver_field('tab1_coservers');

    my $blob = checkbox(-name=>'tab1_blobs', -checked=>0,
			-value=>"on", -label=>$check::WITH_BLOBS);
    my $lock = checkbox(-name=>'tab1_lock', -checked=>0,
			-value=>"on", -label=>$check::LOCK);
    my $repair = checkbox(-name=>'tab1_repair', -checked=>0,
			  -value=>"on", -label=>$check::REPAIR);

    if ($Minor_Version > 21) {
    	print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		 td({-colspan=>3}, $blob . $lock . $repair)
		 );
    } else {
	print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
                 td({-colspan=>3}, $blob)
		 );
    }
    
    print Tr(td({-colspan=>4}, hr)),

    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::DATA . $check::IN_TABLE), 
	  &std_hiddens(), 
	  &action($check::DATA_TABLE_1_ACTION)));

    print end_form, &end_dialog();
}

sub do_check_data_table() {

    my $database = param('tab1_database');
    my $owner = param('tab1_owner');
    my $table = param('tab1_table');
    my $blobs = param('tab1_blobs');
    my $repair = param('tab1_repair');
    my @coservers = param('tab1_coservers');
    my $coserverlist = join(",", @coservers);

    my $blobs_opt = "";
    my $lock_opt = "";
    my $repair_opt = "";
    my $coserver_sec = "";
    my $owner_sec = "";
    my $cmd = "";

    if ($owner) {
	$owner_sec = "$owner.";
    }
    if ($coserverlist) {
	$coserver_sec = "coserver $coserverlist";
    }
    if ($blobs eq "on") {
	$blobs_opt = "with blobs";
    }
    if ($repair eq "on") {
	$repair_opt = "repair";
    }
    if ($Minor_Version > 21) {
        my $lock = param('tab1_lock');
        if ($lock eq "on") {
	    $lock_opt = "lock";
        }
        $cmd = "check data $blobs_opt in table $database:$owner_sec$table $coserver_sec $lock_opt $repair_opt display;";
	
    } else {
	$cmd = qq(check table data $blobs_opt $database:$owner_sec$table $coserver_sec display data;);
    }

    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG);

}

sub check_data_table_frag() {

    if ($Major_Version == 8) {
        print &start_dialog($check::DATA . $check::IN_TABLE_FRAG, "");
    } else {
	print &start_dialog($check::DATA . $check::IN_TABLE, "");
    }
    print start_form;
    
    &display_database_field('tab2_database');
    &display_owner_field('tab2_owner');
    &display_table_field('tab2_table');
    &display_fragdbs_field('tab2_space');

    my $blob = checkbox(-name=>'tab2_blobs', -checked=>0,
			-value=>"on", -label=>$check::WITH_BLOBS);
    my $lock = checkbox(-name=>'tab2_lock', -checked=>0,
			-value=>"on", -label=>$check::LOCK);
    my $repair = checkbox(-name=>'tab2_repair', -checked=>0,
			  -value=>"on", -label=>$check::REPAIR);

    if ($Major_Version == 8 && $Minor_Version > 21) {
        print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		 td({-colspan=>3}, $blob . $lock . $repair));
    } else {
	print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		 td({-colspan=>3}, $blob));
    }

    print Tr(td({-colspan=>4}, hr));
    if ($Major_Version == 8) {
    	print Tr(td({-colspan=>4, align=>'CENTER'},
	      submit($check::DATA . $check::IN_TABLE_FRAG), 
	      &std_hiddens(), 
	      &action($check::DATA_TABLE_2_ACTION)));
    } else {
	print Tr(td({-colspan=>4, align=>'CENTER'},
              submit($check::DATA . $check::IN_TABLE),
              &std_hiddens(),
              &action($check::DATA_TABLE_2_ACTION)));
    }

    print end_form, &end_dialog();
}

sub do_check_data_table_frag() {

    my $database = param('tab2_database');
    my $owner = param('tab2_owner');
    my $table = param('tab2_table');
    my $space = param('tab2_space');
    my $blobs = param('tab2_blobs');
    my $repair = param('tab2_repair');

    my $blobs_opt = "";
    my $repair_opt = "";
    my $owner_sec = "";
    my $space_sec = "";

    my $cmd = "";
    my $check = 0;

    if ($owner) {
        $owner_sec = "$owner.";
    }
    if ($space) {
        $space_sec = ",$space";
    }

    if ($Major_Version == 8) {
        my $lock_opt = "";
        if ($blobs eq "on") {
            $blobs_opt = "with blobs";
        }
        if ($repair eq "on") {
            $repair_opt = "repair";
        }
	if ($Minor_Version > 21) {
            my $lock = param('tab2_lock');
            if ($lock eq "on") {
                $lock_opt = "lock";
            }
            $cmd = "check data $blobs_opt in table $database:$owner_sec$table$space_sec $lock_opt $repair_opt display;";

	} else {
	    $cmd = qq(check table data $blobs_opt $database:$owner_sec$table$space_sec display data;);
	}

        $check = &onutil($cmd);
    	&show_output("onutil $cmd", $check, $PAGE::NO_DEF_MSG);

    } else {

  	$repair_opt = "";
	my $check_option = "-cd";
	if ($blobs eq "on") {
	    $check_option = "-cD";
	}
	$cmd = "oncheck $check_option $repair_opt $database";
	if ($owner ne "" || $table ne "" || $space ne "") {
	    $cmd = $cmd . qq(:$owner_sec$table$space_sec);
   	}
	$check = &run($cmd);
    	&show_output("$cmd", $check, $PAGE::NO_DEF_MSG);
    }
}

sub check_data_tablespace() {

    print &start_dialog($check::DATA . $check::IN_TABLESPACE, ""),
    start_form;

    &display_partnum_field('partnum');
    &display_pagenum_field('pagenum');

    my $blob = checkbox(-name=>'tspace_blobs', -checked=>0,
			-value=>"on", -label=>$check::WITH_BLOBS);
    my $lock = checkbox(-name=>'tspace_lock', -checked=>0,
			-value=>"on", -label=>$check::LOCK);
    my $repair = checkbox(-name=>'tspace_repair', -checked=>0,
			  -value=>"on", -label=>$check::REPAIR);

    if ($Major_Version == 8 && $Minor_Version > 21) {
    	    print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		     td({-colspan=>3}, $blob . $lock . $repair)
		     );
    } else {
        print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
                     td({-colspan=>3}, $blob)
		     );
    }
    print Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::DATA . $check::IN_TABLESPACE), 
	  &std_hiddens(), 
	  &action($check::DATA_TABLESPACE_ACTION)));

    print end_form, &end_dialog();
}

sub do_check_data_tablespace() {

    my $partnum = param('partnum');
    my $blobs = param('tspace_blobs');
    my $repair = param('tspace_repair');
    my $pagenum = param('pagenum');

    my $cmd = "";
    my $blobs_opt = "";
    my $lock_opt = "";
    my $repair_opt = "";
    my $check = "";

    if ($Major_Version == 8) {
        if ($blobs eq "on") {
	    $blobs_opt = "with blobs";
        }
        if ($repair eq "on") {
	    $repair_opt = "repair";
        }
 	if ($pagenum ne "") {
	    $pagenum = "PAGE $pagenum";
	}
        if ($Minor_Version > 21) {
    	    my $lock = param('tspace_lock');
    	    if ($lock eq "on") {
	        $lock_opt = "lock";
    	    }
            $cmd = "check data $blobs_opt in tablespace $partnum $pagenum $lock_opt $repair_opt display;";

        } else {
	    $cmd = qq(check table data $blobs_opt in tablespace $partnum $pagenum display data;)
        }
        $check = &onutil($cmd);
    	&show_output("onutil $cmd", $check, $Page::NO_DEF_MSG);
    } else {
	if ($blobs eq "on") {
	    $cmd = "oncheck -pD $partnum $pagenum";
	} else {
	    $cmd = "oncheck -pd $partnum $pagenum";
	}
	$check = &run($cmd);
    	&show_output("$cmd", $check, $Page::NO_DEF_MSG);
    }
}

sub show_check_data() {
    check_data_database();
    if ($Major_Version == 8) {
	print "&nbsp;";
	check_data_table();
    }
    print "&nbsp;";
    check_data_table_frag();
    print "&nbsp;";
    check_data_tablespace();
}

sub get_index_options {
    my $prefix = $_[0];
    my @options = ();
    if ($Minor_Version > 21) {
	push(@options,
	     checkbox(-name=>'$prefixdata', -checked=>0,
		      -value=>"on", -label=>$check::WITH_DATA),
	     checkbox(-name=>'$prefixlock', -checked=>0,
		      -value=>"on", -label=>$check::LOCK));
    } else {
	push(@options,
	     checkbox(-name=>'$prefixdata', -checked=>0,
		      -value=>"on", -label=>$check::WITH_DATA)
	     );
    }
    return @options;
}

#--------------------- check index -----------------------------------------
sub check_index() {

    print &start_dialog($check::INDEXES, ""),
          start_form;

    &display_database_field('dtbase');
    &display_owner_field('owner');

    print Tr(td({-align=>'RIGHT'}, $check::INDEX),
          td({-colspan=>3}, textfield('index', "", 32)));

    print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
	     td({-colspan=>3}, radio_group(-name=>'options',
					   -values=>[$check::WITH_DATA, $check::LOCK],
					   -default=>"-")));

    print Tr(td({-colspan=>4}, hr)),
          Tr(td({-colspan=>4, align=>'CENTER'},
                submit($check::INDEXES), 
			&std_hiddens(), 
			&action($check::INDEX_ACTION)));

    print end_form, &end_dialog();
}

sub do_check_index() {

    my $dtbase = param('dtbase');
    my $owner = param('owner');
    my $index = param('index');
    my $option = param('options');

    my $cmd = "";
    my $data_opt = "";
    my $lock_opt = "";
    my $owner_sec = "";

    if ($option eq "$check::WITH_DATA") {
	$data_opt = "with data";
    } elsif ($option eq "$check::LOCK") {
	$lock_opt = "lock";
    }
    if ($owner) {
	$owner_sec = "$owner.";
    }
    $cmd = "check index $data_opt $dtbase#$owner_sec$index $lock_opt display;";
    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG);
}

sub check_index_database() {

    print &start_dialog($check::INDEXES . $check::IN_DATABASE, ""),
    start_form;

    &display_database_field('db_dtbase');

    my $data = checkbox(-name=>'db_data', -checked=>0,
			-value=>"on", -label=>$check::WITH_DATA);
    my $repair = checkbox(-name=>'db_repair', -checked=>0,
                          -value=>"on", -label=>$check::REPAIR);
    my $lock = "";
    if ($Major_Version == 7 && $Minor_Version > 24) {
        $lock = checkbox(-name=>'db_lock', -checked=>1,
			-value=>"on", -label=>$check::LOCK);
    } else {
        $lock = checkbox(-name=>'db_lock', -checked=>0,
			-value=>"on", -label=>$check::LOCK);
    }
    
    if ($Major_Version == 8) {
    	if ($Minor_Version == 21) {
    	    print Tr(td({-align=>'RIGHT'}, "(Optional) $check::INDEX"),
          	     td({-colspan=>3}, textfield('db_index', "", 32))
		     );
            print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
	             td({-colspan=>3}, $data)
		     );
        } else {
            print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		     td({-colspan=>3}, radio_group(-name=>'db_options',
						   -values=>[$check::WITH_DATA, $check::LOCK],
						   -default=>"-")));
	}
    } else {
	if ($Major_Version == 7 && $Minor_Version <= 24) {
	    print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
                 td({-colspan=>3}, $data .$repair));
	} else {
		print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		         td({-colspan=>3}, $data . $lock . $repair));
	}
    }

    print Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::INDEXES . $check::IN_DATABASE), 
	  &std_hiddens(), 
	  &action($check::INDEX_DATABASE_ACTION)));
    
    print end_form, &end_dialog();
    
}

sub do_check_index_database() {

    my $dtbase = param('db_dtbase');
    my $data = param('db_data');
    my $lock = param('db_lock');
    my $option = param('db_options');
    my $cmd = "";
    my $lock_opt = "";
    my $data_opt = "";
    my $msg = $Page::NO_DEF_MSG;

    my $check = 0;

    if ($Major_Version == 8) {

        if ($data eq "on" || $option eq "$check::WITH_DATA") {
	    $data_opt = "with data";
        }
        if ($lock eq "on" || $option eq "$check::LOCK") {
            $lock_opt = "lock";
        }

	if ($Minor_Version > 21) {
	    $cmd = $cmd . qq(check index $data_opt in database $dtbase $lock_opt display;);
	} else {
	    $cmd = $cmd . qq(check index $data_opt database $dtbase);

	    my $index = param('db_index');
	    if ($index ne "") {
		$cmd = $cmd . qq( index $index);
	    }
	    $cmd = $cmd . qq( display data;);
	}
        $check = &onutil($cmd);
    	&show_output("onutil $cmd", $check, $msg);

    } else {
	my $repair = param('db_repair');
	my $repair_opt = "-n";
	if ($repair eq "on") {
	    $repair_opt = "-y";
	}
	if ($Major_Version == 7 && $Minor_Version > 24) {
	    $lock_opt = "w";   #no shared lock
	}
	if ($lock eq "on") {
	    if ($Major_Version == 9) {
	    	$lock_opt = "x";
	    } else {
		$lock_opt = "";
	    }
	}
	if ($data eq "on") {
	    $cmd = "oncheck -pK$lock_opt $repair_opt $dtbase";
	} else {
    	    $cmd = "oncheck -pk$lock_opt $repair_opt $dtbase";
	}
	$check = &run($cmd);
	$msg = "";
    	&show_output("$cmd", $check, $msg);
    }
    
}

sub check_index_table() {

    print &start_dialog($check::INDEXES . $check::IN_TABLE, ""),
    start_form;
    
    &display_database_field('tab_dtbase');
    &display_owner_field('tab_owner');
    &display_table_field('tab_table');

    if ($Major_Version != 8) {
	print Tr(td({-align=>'RIGHT'}, "$check::OPTIONAL$check::INDEX"),
		 td({-colspan=>3}, textfield('tab_index', "", 32)));
    }
    
    my $data = checkbox(-name=>'tab_data', -checked=>0,
			-value=>"on", -label=>$check::WITH_DATA);
    my $repair = checkbox(-name=>'tab_repair', -checked=>0,
                          -value=>"on", -label=>$check::REPAIR);
    my $lock = "";
    if ($Major_Version == 7 && $Minor_Version > 24) {
	$lock = checkbox(-name=>'tab_lock', -checked=>1,
                        -value=>"on", -label=>$check::LOCK);
    } else {
    	$lock = checkbox(-name=>'tab_lock', -checked=>0,
			-value=>"on", -label=>$check::LOCK);
    }
    
    if ($Major_Version == 8) {
    	if ($Minor_Version > 21) {
            print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		     td({-colspan=>3}, radio_group(-name=>'tab_options',
						   -values=>[$check::WITH_DATA, $check::LOCK],
						   -default=>"-")));
        } else {
            print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		     td({-colspan=>3}, $data)
	            );
	}
    } else {
	if ($Major_Version == 7 && $Minor_Version <= 24) {
	    print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
                 td({-colspan=>3}, $data . $repair));
	} else {
		print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		 	td({-colspan=>3}, $data . $lock . $repair));
	}
    }

    print Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::INDEXES . $check::IN_TABLE), 
	  &std_hiddens(), 
	  &action($check::INDEX_TABLE_ACTION)));

    print end_form, &end_dialog();
}

sub do_check_index_table() {

    my $dtbase = param('tab_dtbase');
    my $owner = param('tab_owner');
    my $table = param('tab_table');
    my $data = param('tab_data');
    my $lock = param('tab_lock');
    my $option = param('tab_options');

    my $cmd = "";
    my $data_opt = "";
    my $lock_opt = "";
    my $owner_sec = "";

    my $check = 0;

    if ($owner) {
        $owner_sec = "$owner.";
    }

    if ($Major_Version == 8) {
	my $in = "";
	my $display = "";
    	if ($lock eq "on" || $option eq "$check::LOCK") {
            $lock_opt = "lock";
        }
        if ($data eq "on" || $option eq "$check::WITH_DATA") {
            $data_opt = "with data";
        }
	if ($Minor_Version > 21) {
	    $in = "in table";
	    $display = "display";
	} else {
	    $in = "";
	    $display = "display data";
	}
        $cmd = "check index $data_opt $in $dtbase:$owner_sec$table $lock_opt $display;";
        $check = &onutil($cmd);
    	&show_output("onutil $cmd", $check, $PAGE::NO_DEF_MSG);

    } else {

	my $index = param('tab_index');
	my $repair = param('tab_repair');
	my $repair_opt = "-n";
	if ($repair eq "on") {
	    $repair_opt = "-y";
	}
	if ($Major_Version == 7 && $Minor_Version > 24) {
	    $lock_opt = "w";
 	}
	if ($lock eq "on") {
	    if ($Major_Version == 9) {
	    	$lock_opt = "x";
	    } else {
	    	$lock_opt = "";
	    }
	}
	my $index_sec = "";
	if ($index ne "") {
	    $index_sec = "#$index";
	}
	my $check_opt = "-pk";
	if ($data eq "on") {	#keys and rowids
	    $check_opt = "-pK";
  	}

	$cmd = "oncheck $check_opt$lock_opt $repair_opt $dtbase";
        if ($owner ne "" || $table ne "" || $index ne "") {
	    $cmd = $cmd . qq(:$owner_sec$table$index_sec);
	}
        $check = &run($cmd);
    	&show_output("$cmd", $check, $PAGE::NO_DEF_MSG);
    }
}

sub check_index_tablespace() {

    print &start_dialog($check::INDEXES . $check::IN_TABLESPACE, ""),
    start_form;
    &display_partnum_field('partnum');

    if ($Minor_Version > 21) {
	print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		 td({-colspan=>3}, checkbox(-name=>'tspace_lock', -checked=>0,
					    -value=>"on", -label=>$check::LOCK)));
    }
    
    print Tr(td({-colspan=>4}, hr)),
    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::INDEXES . $check::IN_TABLESPACE), 
	  &std_hiddens(), 
	  &action($check::INDEX_TABLESPACE_ACTION)));

    print end_form, &end_dialog();
}

sub do_check_index_tablespace() {

    my $partnum = param('partnum');

    my $cmd = "";
    my $lock_opt = "";
    my $data_opt = "";

    my $in = "";
    my $display = "";

    if ($Minor_Version > 21) {
    	my $lock = param('tspace_lock');
        if ($lock eq "on") {
            $lock_opt = "lock";
        }
	$display = "display";
    } else {
	$display = "display data";
    }
    $cmd = "check index in tablespace $partnum $lock_opt $display;";
    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG);
}

sub show_check_indexes() {

    if ($Major_Version == 8 && $Minor_Version > 21) {
        check_index();
	print "&nbsp;";
    }
    check_index_database();
    print "&nbsp;";
    check_index_table();
    if ($Major_Version == 8) {
	print "&nbsp;";
        check_index_tablespace();
    }
}

#--------------------- check info ----------------------------------------
sub check_info_database() {

    print &start_dialog($check::INFO . $check::IN_DATABASE, ""),
    start_form;

    &display_database_field('dtbase');

    my $alloc = checkbox(-name=>'alloc', -checked=>0,
                         -value=>"on", -label=>$check::ALLOCATION);
    my $lock = checkbox(-name=>'lock', -checked=>0,
			-value=>"on", -label=>$check::LOCK);
    my $repair = checkbox(-name=>'repair', -checked=>0,
			  -value=>"on", -label=>$check::REPAIR);

    if ($Major_Version == 8) {
	&display_coserver_field('dtbase_coservers');

    	if ($Minor_Version > 21) {
            print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
	  	 td({-colspan=>3}, $alloc . $lock . $repair)
		 );
	} else {
	     print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
                 td({-colspan=>3}, $alloc)
                 );
	}
    } else {
	print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		 td({-colspan=>3}, $alloc)
	         ); 
    }
    print Tr(td({-colspan=>4}, hr)),

    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::INFO . $check::IN_DATABASE), 
	  &std_hiddens(), 
	  &action($check::INFO_DATABASE_ACTION)));

    print end_form, &end_dialog();
} 

sub do_check_info_database() {

    my $dtbase = param('dtbase');
    my $alloc = param('alloc');
    my $repair = param('repair');
    my $cmd = "";
    my $check = 0;
    if ($Major_Version == 8) {
        my @coservers = param('dtbase_coservers');
        my $coserverlist = join(",", @coservers);
        my $alloc_opt = "";
        my $lock_opt = "";
        my $repair_opt = "";
        my $csvr_sec = "";

        if ($coserverlist) {
            $csvr_sec = "coserver $coserverlist";
        }
        if ($alloc eq "on") {
            $alloc_opt = "allocation";
        }
	if ($Minor_Version > 21) {
            my $lock = param('lock');
            if ($lock eq "on") {
                $lock_opt = "lock";
            }
            if ($repair eq "on") {
                $repair_opt = "repair";
            }
            $cmd = "check $alloc_opt info  in database $dtbase $csvr_sec $lock_opt $repair_opt display;";

	} else {
	    $cmd = qq(check table $alloc_opt info database $dtbase $coserverlist;);
	}

        $check = &onutil($cmd);
    	&show_output("onutil $cmd", $check, $PAGE::NO_DEF_MSG);

    } else {
	
	my $check_option = "-pt";    #TBLspace report
	if ($alloc eq "on") {
	    $check_option = "-pT";    #TBLspace disk utilization report
	}
	$cmd = "oncheck $check_option $dtbase";
 	$check = &run($cmd);
    	&show_output("$cmd", $check, $PAGE::NO_DEF_MSG);
    }

}

sub check_info_table() {

    print &start_dialog($check::INFO . $check::IN_TABLE, ""),
    start_form;

    &display_database_field('tab1_dtbase');
    &display_owner_field('tab1_owner');
    &display_table_field('tab1_table');
    &display_coserver_field('tab1_coservers');

    my $alloc = checkbox(-name=>'tab1_alloc', -checked=>0,
                         -value=>"on", -label=>$check::ALLOCATION);
    my $lock = checkbox(-name=>'tab1_lock', -checked=>0,
			-value=>"on", -label=>$check::LOCK);
    my $repair = checkbox(-name=>'tab1_repair', -checked=>0,
			  -value=>"on", -label=>$check::REPAIR);

    if ($Minor_Version > 21) {
        print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
	         td({-colspan=>3}, $alloc . $lock . $repair)
		 ); 
    } else {
	print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		 td({-colspan=>3}, $alloc)
		 );
    }

    print Tr(td({-colspan=>4}, hr)),

    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::INFO . $check::IN_TABLE), 
	  &std_hiddens(), 
	  &action($check::INFO_TABLE_1_ACTION)));

    print end_form, &end_dialog();
}

sub do_check_info_table() {

    my $dtbase = param('tab1_dtbase');
    my $owner = param('tab1_owner');
    my $table = param('tab1_table');
    my $alloc = param('tab1_alloc');
    my $repair = param('tab1_repair');
    my @coservers = param('tab1_coservers');
    my $coserverlist = join(",", @coservers);

    my $cmd = "";
    my $alloc_opt = "";
    my $lock_opt = "";
    my $repair_opt = "";
    my $csvr_sec = "";
    my $owner_sec = "";

    if ($owner) {
        $owner_sec = "$owner.";
    }
    if ($coserverlist) {
        $csvr_sec = "coserver $coserverlist";
    }
    if ($alloc eq "on") {
        $alloc_opt = "allocation";
    }
    if ($repair eq "on") {
        $repair_opt = "repair";
    }
    if ($Major_Version == 8 && $Minor_Version > 21) {
    	my $lock = param('tab1_lock');
    	if ($lock eq "on") {
            $lock_opt = "lock";
	}
    	$cmd = "check $alloc_opt info  in table $dtbase:$owner_sec$table $csvr_sec $lock_opt $repair_opt display;";
    } else {
	$cmd = qq(check table $alloc_opt info $dtbase:$owner_sec$table $coserverlist display data;);
    }

    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG);

}

sub check_info_table_frag() {

    if ($Major_Version == 8) {
    	print &start_dialog($check::INFO . $check::IN_TABLE_FRAG, "");
    } else {
	 print &start_dialog($check::INFO . $check::IN_TABLE, "");
    }
    print start_form;
    
    &display_database_field('tab2_dtbase');
    &display_owner_field('tab2_owner');
    &display_table_field('tab2_table');
    &display_fragdbs_field('tab2_space');

    my $alloc = checkbox(-name=>'tab2_alloc', -checked=>0,
                         -value=>"on", -label=>$check::ALLOCATION);
    my $lock = checkbox(-name=>'tab2_lock', -checked=>0,
			-value=>"on", -label=>$check::LOCK);
    my $repair = checkbox(-name=>'tab2_repair', -checked=>0,
			  -value=>"on", -label=>$check::REPAIR);

    if ($Major_Version == 8 && $Minor_Version > 21) {
        print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
	     	 td({-colspan=>3}, $alloc . $lock . $repair)
		 );
    } else {
	print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		 td({-colspan=>3}, $alloc)
		 );
    }

    print Tr(td({-colspan=>4}, hr));
    if ($Major_Version == 8) {
    	print Tr(td({-colspan=>4, align=>'CENTER'},
	      submit($check::INFO . $check::IN_TABLE_FRAG), 
	      &std_hiddens(), 
	      &action($check::INFO_TABLE_2_ACTION)));
    } else {
	print Tr(td({-colspan=>4, align=>'CENTER'},
              submit($check::INFO . $check::IN_TABLE),
              &std_hiddens(),
              &action($check::INFO_TABLE_2_ACTION)));
    }

    print end_form, &end_dialog();
}

sub do_check_info_table_frag() {

    my $dtbase = param('tab2_dtbase');
    my $owner = param('tab2_owner');
    my $table = param('tab2_table');
    my $space = param('tab2_space');
    my $alloc = param('tab2_alloc');
    my $repair = param('tab2_repair');
    my $owner_sec = "";
    my $space_sec = "";
    my $cmd = "";
    my $check = 0;

    if ($owner) {
        $owner_sec = "$owner.";
    }
    if ($space) {
        $space_sec = ",$space";
    }

    if ($Major_Version == 8) {
        my $alloc_opt = "";
        my $lock_opt = "";
        my $repair_opt = "";

        if ($alloc eq "on") {
            $alloc_opt = "allocation";
        }
	if ($Minor_Version > 21) {
            my $lock = param('tab2_lock');
            if ($lock eq "on") {
                $lock_opt = "lock";
            }
            if ($repair eq "on") {
                $repair_opt = "repair";
            }
            $cmd = qq(check $alloc_opt info  in table $dtbase:$owner_sec$table$space_sec $lock_opt $repair_opt display;);

	} else {
	    $cmd = qq(check table $alloc_opt info $dtbase:$owner_sec$table$space_sec display data;);
	}

        $check = &onutil($cmd);
    	&show_output("onutil $cmd", $check, $PAGE::NO_DEF_MSG);

    } else {

	my $check_option = "-pt";    #TBLspace report
	if ($alloc eq "on") {
	    $check_option = "-pT";    #TBLspace disk utilization report
	}
	$cmd = "oncheck $check_option $dtbase";
	if ($owner ne "" || $table ne "" || $space ne "") {
	    $cmd = $cmd . qq(:$owner_sec$table$space_sec);
	}
	$check = &run($cmd);
    	&show_output("$cmd", $check, $PAGE::NO_DEF_MSG);
    }
}

sub check_info_tablespace() {

    print &start_dialog($check::INFO . $check::IN_TABLESPACE, ""),
    start_form;
    &display_partnum_field('partnum');

    my $alloc = checkbox(-name=>'tspace_alloc', -checked=>0,
                         -value=>"on", -label=>$check::ALLOCATION);
    my $lock = checkbox(-name=>'tspace_lock', -checked=>0,
			-value=>"on", -label=>$check::LOCK);
    my $repair = checkbox(-name=>'tspace_repair', -checked=>0,
			  -value=>"on", -label=>$check::REPAIR);

    if ($Minor_Version > 21) {
    	print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
		 td({-colspan=>3}, $alloc . $lock . $repair)
		 );
    } else {
	print Tr(td({-align=>'RIGHT'}, $check::OPTIONS),
                 td({-colspan=>3}, $alloc)
		 );
    }

    print Tr(td({-colspan=>4}, hr)),

    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::INFO . $check::IN_TABLESPACE), 
	  &std_hiddens(), 
	  &action($check::INFO_TABLESPACE_ACTION)));

    print end_form, &end_dialog();
}

sub do_check_info_tablespace() {

    my $partnum = param('partnum');
    my $alloc = param('tspace_alloc');

    my $cmd = "";
    my $alloc_opt = "";
    my $lock_opt = "";
    my $repair_opt = "";

    if ($alloc eq "on") {
        $alloc_opt = "allocation";
    }
    if ($Minor_Version > 21) {
        my $lock = param('tspace_lock');
        my $repair = param('tspace_repair');
    	if ($lock eq "on") {
            $lock_opt = "lock";
        }
        if ($repair eq "on") {
            $repair_opt = "repair";
        }
        $cmd = "check $alloc_opt info  in tablespace $partnum $lock_opt $repair_opt display;";

    } else {
	$cmd = qq(check table $alloc_opt info in tablespace $partnum display data;);
    }

    my $onutil = &onutil($cmd);
    &show_output("onutil $cmd", $onutil, $Page::NO_DEF_MSG);
}

sub show_check_info() {
    check_info_database();
    if ($Major_Version == 8) {
	print "&nbsp;";
    	check_info_table();
    }

    print "&nbsp;";
    check_info_table_frag();

    if ($Major_Version == 8) {
	print "&nbsp;";
        check_info_tablespace();
    } 

    if ($Major_Version != 8) {
	print "&nbsp;";
	&show_display_logpage_table();
	print "&nbsp;";
	&show_display_logpage_tblspace();
#	&show_display_logpage_chknum();
    }
}

sub show_check_metadata {
    
    print &start_dialog($check::METADATA_SECTION);
    print start_form;

    print Tr(td({-align=>'RIGHT'}, $check::SBSPACE),
	     td({-colspan=>3}, textfield(-name=>'sbspace',
					 -default=>"",
					 -size=>32))
	     );
    print Tr(td({-align=>'RIGHT'}, "Options:"),
	     td({-colspan=>3}, checkbox(-name=>'lo_extents',
			 -value=>"on",
			 -label=>$check::LO_EXTENTS))
	    );
    print Tr(td({-align=>'RIGHT'}, "$check::OPTIONAL$check::PARTNUM"),
             td({-colspan=>3}, textfield(-name=>'partnum',
                                         -default=>"",
                                         -size=>32))
             );
    &display_pagenum_field('pagenum');

    print Tr(td({-colspan=>4}, hr)),

    Tr(td({-colspan=>4, align=>'CENTER'},
	  submit($check::METADATA_BUTTON),
	  &std_hiddens(),
	  &action("do_check_metadata"))
       );

    print end_form,
    &end_dialog();
}

sub do_check_metadata {
    my $space = param('sbspace');
    my $lo = param('lo_extents');
    my $partnum = param('partnum');
    my $pagenum = param('pagenum');
    my $cmd = "";

    $cmd = "oncheck -ps $space";
    if ($lo eq "on") {
        $cmd = "oncheck -pS $space $partnum $pagenum";
    }
    my $oncmd = &run($cmd);
    &show_output($cmd, $oncmd, $Page::NO_MSG_DEF, "");
}

sub indexes_actions {
    my $action = param('action');

    if ($action eq $check::INDEX_ACTION) {
        &do_check_index();
    } elsif ($action eq $check::INDEX_DATABASE_ACTION) {
        &do_check_index_database();
    } elsif ($action eq $check::INDEX_TABLE_ACTION) {
        &do_check_index_table();
    } elsif ($action eq $check::INDEX_TABLESPACE_ACTION) {
        &do_check_index_tablespace();
    } else {
        &show_check_indexes();
    }
}

sub data_actions {
    my $action = param('action');

    if ($action eq $check::DATA_DATABASE_ACTION) {
        &do_check_data_database();
    } elsif ($action eq $check::DATA_TABLE_1_ACTION) {
        &do_check_data_table();
    } elsif ($action eq $check::DATA_TABLE_2_ACTION) {
        &do_check_data_table_frag();
    } elsif ($action eq $check::DATA_TABLESPACE_ACTION) {
        &do_check_data_tablespace();
    } else {
	&show_check_data();
    }  
}

sub info_actions {
    my $action = param('action');

    if ($action eq $check::INFO_DATABASE_ACTION) {
        &do_check_info_database();
    } elsif ($action eq $check::INFO_TABLE_1_ACTION) {
        &do_check_info_table();
    } elsif ($action eq $check::INFO_TABLE_2_ACTION) {
        &do_check_info_table_frag();
    } elsif ($action eq $check::INFO_TABLESPACE_ACTION) {
        &do_check_info_tablespace();

    } elsif ($action eq "disp_logpage_table") {
	&do_display_logpage_table();
    } elsif ($action eq "disp_logpage_tblspace") {
	&do_display_logpage_tblspace();

    } else {
        &show_check_info();
    }
}

sub logs_actions {
    my $action = param('action');
    
    if (($Major_Version == 8 && $Minor_Version <= 21) ||
	($Major_Version == 7 && $Minor_Version <= 24)) {
	 print &wrong_version();
    } elsif ($Major_Version == 8) {
	if (&shm_ok()) {
	    if ($action eq $check::LOGS_ACTION) {
		&do_check_logs();
	    } else {
		&show_check_logs();
	    }
 	}
    } else {   # for 7.31 & 9.2 display command output directly
	&do_check_logs();
    }
}

sub space_actions {
    my $action = param('action');

    if ($action eq $check::SPACE_ACTION) {
        &do_check_space();
    } elsif ($action eq "disp_blobstat_dbase") {
        &do_display_blobstat_dbase();
    } elsif ($action eq "disp_blobstat_table") {
        &do_display_blobstat_table();

    } elsif ($action eq "do_check_metadata") {
	&do_check_metadata();

    } else {
        &show_space_dialogs();
    }
}

sub reserved_actions {
    my $action = param('action');
    if ($Major_Version == 8) {
	if (&shm_ok()) {
	    if ($action eq $check::RESERVED_ACTION) {
    	        &do_check_reserved();
	    } else {
	        &show_check_reserved();
	    }
	}
    } else {
	&do_check_reserved();
    }
}

sub main {

    my $action = param('action');

    &print_normal_start($check::TITLE, "check.pl");

    if (&ifmx_ok) {
	if ($Submenu eq "reserved") {
	    &reserved_actions();
	} elsif ($Submenu eq "logs") {
	    &logs_actions();
	} elsif (&shm_ok()) {
	    if ($Submenu eq "catalogs") {
		if ($action eq $check::CATALOGS_ACTION) {
		    &do_check_catalogs();
		} else {
		    &show_check_catalogs();
		}
	    } elsif ($Submenu eq "indexes") {
		&indexes_actions();
	    } elsif ($Submenu eq "space") {
		&space_actions();
	    } elsif ($Submenu eq "data") {
		&data_actions();
	    } elsif ($Submenu eq "info") {
		&info_actions();
	    }
	} 
    }
    &print_normal_end($Page::NO_MAGIC); 
}




