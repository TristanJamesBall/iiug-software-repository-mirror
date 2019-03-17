#!../perl/bin/perl -I../perl/lib
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
use Cmd;
use UI;
use Page;
use msg::sql;
use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);

# There's only one mode, the basic display mode
&main();

1;

sub show_dbschema_output {
    my ($options, $skip) = @_;
    my $dbschema = &run("dbschema $options");
    my $i = 0;

    &skip($dbschema, $skip);
    print &start_output();
    while (<$dbschema>) {
	&Cmd::core_cvt_out($_);
	print $_;
	$i++;
    }
    if ($i == 0) {
	print "onweb: $sql::NO_DBSCHEMA_OUTPUT";
    }
    print &end_output();
}


sub show_ddl {
    my $database = param('context');
    my $table = param('table');

    my $title = "";
    my $tbopt = "";
    if (not defined $table) {
	$title = "$sql::DDL_SECTION $database";
	$tbopt = "-t all ";
    } else {
	$title = "$sql::DDL_SECTION $database.$table";
	$tbopt = "-t $table ";
    }
    
    &show_dbschema_output("$tbopt -d $database -ss", 4);
}

sub show_tables {
    my $database = param('context');
    my $matches  = param('matches');

    $matches = "*" if $matches eq "";

    print &start_form(),
    Tr(td({-colspan=>4}, hr())),
    Tr(td({-colspan=>4}, "WHERE tabname MATCHES", 
	  textfield(-name=>'matches',
		    -size=>16,
		    -value=>'*'), 
	  submit($sql::SUBMIT_BUTTON))),
    &std_hiddens(),
    &hidden("context", $database),
    &hidden("sub", "schema"),
    &hidden("first", "no"),
    end_form;
    
    if (param('first') ne "") {
	print &start_list($sql::NAME => "LEFT",
		    $sql::OWNER => "LEFT",
		    $sql::COLUMNS => "RIGHT",
		    $sql::ROWS => "RIGHT",
		    $sql::CREATED => "LEFT");
	my $dbaccess = &dbaccess("select tabname, owner, ncols, nrows, created from systables where tabname matches \'$matches\' and tabid > 99", $database);
	
	my @tables = ();
	
	if ($Major_Version != 9) {
	    @tables = &extract($dbaccess, $sql::START_TABLES_EXPR, $sql::END_TABLES_EXPR);
	    my $table;
	    for $table (@tables) {
	        next if $table =~ m/^\s/;
	        my ($name, $owner, $ncols, $nrows, $created) = split(' ', $table);
	        if ($name ne "") {
		    my $href = &std_href("sql.pl", "&context=$database&table=$name");
		    print &list_row(td(a({-href=>$href}, $name)),
				td($owner),
				td({-align=>"RIGHT"}, $ncols),
				td({-align=>"RIGHT"}, $nrows),
				td( $created ));
	        }
	    }
	} else {		
	    @tables = &extract($dbaccess, "", $sql::END_TABLES_EXPR);
	    my @rows = extract_table_info(@tables);
 	    my $i = 0;
	    for ($i = 0; $i < @rows; $i++) {
		my ($name, $owner, $ncols, $nrows, $created) = split(' ',$rows[$i]);
		if ($name ne "") {
                my $href = &std_href("sql.pl", "&context=$database&table=$name")
;
                print &list_row(td(a({-href=>$href}, $name)),
                                td($owner),
                                td({-align=>"RIGHT"}, $ncols),
                                td({-align=>"RIGHT"}, $nrows),
                                td( $created ));
		}
            }
	}
	print &end_list($sql::NO_TABLES);
    }
}

sub extract_table_info {
    my @tables = @_;
    
    my $i = 0;
    my $j = 0;
    my $k = 0;
    my @tmp = ();
    my @rows = ();
    
    for ($i = 0; $i < @tables; $i++) {
	next if $tables[$i] =~ m/^\s*$/;
     	my ($col, $val) = split(' ', $tables[$i]);
	if ($tables[$i] =~ m/^\s/ and $tables[$i] =~ m/\S/) {
	    # continuation of long tabnames
	    $tmp[$j - 1] .= $col if ($j > 0);
	} else {
	    $tmp[$j++] = $val;
	}
	if ($col eq 'created') {
	    $rows[$k++] = join(' ', @tmp);
	    $j = 0;
	}
    }
    return @rows;
}

	    
sub show_procs {
    my $database = param('context');
    &show_dbschema_output("-f all -d $database", 4);
}

sub show_perms {
    my $database = param('context');
    &show_dbschema_output("-p all -d $database", 4);
}

sub show_synonyms {
    my $database = param('context');
    &show_dbschema_output("-s all -d $database", 4);
}

sub show_histograms {
    my $database = param('context');
    my $table = param('table');
    if (not defined $table) {
	$table = "all";
    }
    &show_dbschema_output("-hd $table -d $database", 4);
}

sub show_tbdetail {
    my ($database, $table, $smenu) = @_;

    if ($smenu eq "") {
	$smenu = "ddl";
    }
    
    print &start_section(sprintf($sql::TABLE_DETAIL, a({-href=>&std_sub_href("sql.pl", "schema", "&context=$database")}, $database), $table));
    
    my @items = 0;
    push(@items, &section_menu_item("sql.pl", "ddl", "$database&table=$table", $sql::DDL_DETAIL));
    push(@items, &section_menu_item("sql.pl", "hist", "$database&table=$table", $sql::HIST_DETAIL));
    
    &section_menu($smenu, @items);

    if ($smenu eq "hist") {
	show_histograms();
    } else {
	show_ddl($table);
    }
    print &end_section(1);
}


sub show_dbdetail {
    my ($database, $smenu) = @_;

    if ($smenu eq "") {
	$smenu = "tables";
    }
    
    print &start_section(sprintf($sql::DATABASE_DETAIL, $database));
    
    my @items = 0;
    push(@items, &section_menu_item("sql.pl", "tables", $database, $sql::TABLES_DETAIL));
    push(@items, &section_menu_item("sql.pl", "DDL", $database, $sql::DDL_DETAIL));
    push(@items, &section_menu_item("sql.pl", "perms", $database, $sql::PERMS_DETAIL));
    push(@items, &section_menu_item("sql.pl", "procs", $database, $sql::PROCS_DETAIL));
    push(@items, &section_menu_item("sql.pl", "synonyms", $database, $sql::SYNS_DETAIL));

    push(@items, &section_menu_item("sql.pl", "hist", "$database", $sql::HIST_DETAIL));
    
    &section_menu($smenu, @items);

    if ($smenu eq "perms") {
	show_perms();
    } elsif ($smenu eq "procs") {
	show_procs();
    } elsif ($smenu eq "synonyms") {
	show_synonyms();
    } elsif ($smenu eq "DDL") {
	show_ddl();
    } elsif ($smenu eq "hist") {
	show_histograms();
    } else {
	show_tables();
    }
    print &end_section(1);
}


sub show_databases {
    print &start_section($sql::DATABASE_SECTION);
    print &start_list($sql::NAME => "LEFT",
		      $sql::OWNER => "LEFT",
		      $sql::LOGGING => "LEFT",
		      $sql::BUFFERED => "LEFT",
		      $sql::ANSI => "LEFT",
		      $sql::NLS => "LEFT");

    if ($In_Online) {
        my @databases = &get_databases();
        my $i = 0;
        for ($i = 0; $i < @databases; $i++) {
	    my ($name, $owner, $logging, $buffered, $ansi, $nls) = split(' ', $databases[$i]);
	    my $href = "";
	    if ($name eq "sysmaster") {
	        $href = $name;
	    } else {
	        $href = a({-href=>&std_href("sql.pl", "&context=$name")}, $name);
	    }
	    if ($logging == 1) { $logging = $sql::YES; } else { $logging = $sql::NO; }
	    if ($buffered == 1) { $buffered = $sql::YES; } else { $buffered = $sql::NO; }
	    if ($ansi == 1) { $ansi = $sql::YES; } else { $ansi = $sql::NO; }
	    if ($nls == 1) { $nls = $sql::YES; } else { $nls = $sql::NO; }
	    print &list_row(
			td($href),
			td($owner),
			td($logging),
			td($buffered),
			td($ansi),
			td($nls));
        }
    } 
    my $err = ($In_Quiescent == 1) ? $sql::NO_DATABASES_Q : "";
    print &end_list($err);

    my $cancel = "";
    if ($Major_Version != 8) {
 	$cancel = td(&std_button('cancel_log_mode', $sql::CANCEL_LOG_MODE_BUTTON));
    }
    print p;
    if ($Major_Version != 8 || $Minor_Version != 21) {
	print table({-width=>'100%'},
		    Tr(td(&std_button('change_log_mode', $sql::CHANGE_LOG_MODE_BUTTON)),
		       $cancel));
    }

    print &end_section();

}

#show the query command section

sub show_query {
    my $command = $_[0];
    my $database = $_[1];

    print &start_section($sql::SQL_SECTION);

    if ($In_Online == 1) {
	# Only do these things if the server is up
	my @databases = &get_databases();
	my $i = 0;
	my $selected = "";
	my @options = ();
	
	for ($i = 0; $i < @databases; $i++) {
	    my ($name, $rest) = split(' ', $databases[$i], 2);
	    push (@options, "$name");
	}

	print start_form,
	Tr(td({-colspan=>4}, $sql::DATABASE_LABEL, 
	      &popup_menu(-name=>'database',-values=>\@options, -default=>$database))),
	Tr(td({-colspan=>4}, textarea(-name=>'command',
				      -default=>$command,
				      -rows=>4,
				      -columns=>45), submit($sql::SUBMIT_BUTTON))),
	&std_hiddens,
	end_form;
	
    }
    else {
	
    }
    print &end_section;
    
}

sub show_query_output {

    my $command = param('command');
    
    my $database = param('database');
    
    my $output = &dbaccess_with_stderr($command, $database);
    &show_output($command, $output, $Page::NO_DEF_MSG);
}

sub do_log_mode_change {
    my $databases = param('databases');
    my $file = param('file');
    my $mode = param('mode');
    my $cmd = "";

    if ($file eq "on") {
	$file = "-f";
    } else {
	$file = "";
	$databases =~ s/,/ /;
    }
    $cmd = "ondblog $mode $file $databases";
    my $oncmd = &run($cmd);
    &show_output($cmd, $oncmd, $sql::OUTPUT_MSG, "sql.pl");
}

sub show_change_log_mode {
    
    print &start_dialog($sql::CHANGE_LOG_MODE);
    print start_form;
    
    print Tr(td({-align=>'RIGHT'}, "$sql::DATABASES"),
       td({-colspan=>2}, textfield(-name=>'databases', -default=>"", -size=>50)),
       td(checkbox(-name=>'file', -checked=>0, 
		   -value=>"on", -label=>$sql::FILE)));
    
    my @values = ();
    if ($Major_Version == 8) {
    	@values = ("$sql::BUF", "$sql::UNBUF");
    } else {
	@values = ("$sql::BUF", "$sql::UNBUF", "$sql::NOLOG", "$sql::ANSI");
    }
    print p;
    print Tr(td({-align=>'RIGHT'}, $sql::MODE), 
	     td({-colspan=>3}, radio_group(-name=>'mode',
					   -values=>[@values])));
    
    print Tr(td({-colspan=>4}, hr)),
	  Tr(td({-colspan=>4 ,-align=>'CENTER'}, 
		&std_button('dochange', $sql::CHANGE_LOG_MODE)));

    print end_form,
     	  &end_dialog();
}

sub do_log_mode_cancel {
    my $databases = param('databases');
    my $file = param('file');
    my $cmd = "";

    # "ondblog cancel" not supported, instead using ontape to cancel
    #logging request on 7 & 9.

    $cmd = "ontape -N $databases";
    my $oncmd = &run($cmd);
    &show_output($cmd, $oncmd, $Page::NO_DEF_MSG, "sql.pl");
}


sub show_cancel_log_mode {
    print &start_dialog($sql::CANCEL_LOG_MODE);
    print start_form,
   
    Tr(td({-align=>'RIGHT'}, $sql::DATABASES),
        td(textfield(-name=>'databases', -default=>"", -size=>50)));

    print Tr(td({-colspan=>4}, hr)),
          Tr(td({-colspan=>4 ,-align=>'CENTER'},
                &std_button('docancel', $sql::CANCEL_LOG_MODE)));
    print end_form,
          &end_dialog;
}


sub main {

    &print_normal_start($sql::TITLE, "sql.pl");
    my $action = param('action');

    if ($Submenu eq "query") {
    	if (&sql_ok()) {
	    my $command = param('command');
	    &show_query();
	    if ($command ne "") {
		&show_query_output();
	    }
    	}
    } elsif ($Submenu eq "schema") {
	if ($Major_Version == 8 && $Minor_Version == 21) {
	    if (&sql_ok()) {
      	        my $database = param('context');
                my $table = param('table');
                my $smenu = param('smenu');
                if ($database ne "") {
                    if ($table ne "") {
                        &show_tbdetail($database, $table, $smenu);
                    } else {
                        &show_dbdetail($database, $smenu);
                    }
                } else {
                    &show_databases();
                }
	    }
	} else {
	    if (&shm_ok()) {
	        if ($action eq "change_log_mode") {
		    &show_change_log_mode();
	        } elsif ($action eq "dochange") {
		    &do_log_mode_change();
	        } elsif ($action eq "cancel_log_mode") {
		    &show_cancel_log_mode();
	        } elsif ($action eq "docancel") {
		    &do_log_mode_cancel();
	        } else {
		    my $database = param('context');
		    my $table = param('table');
		    my $smenu = param('smenu');
	    	    if ($database ne "") {
		        if ($table ne "") {
		            &show_tbdetail($database, $table, $smenu);
		        } else {
		            &show_dbdetail($database, $smenu);
		        }
	            } else {
		        &show_databases();
	            }
	        }
	    }
    	}
    }

    &print_normal_end($Page::NO_MAGIC);
}



