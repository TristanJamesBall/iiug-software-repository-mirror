# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

package Page;
use Exporter ();
@ISA = qw(Exporter);

use FileHandle;
use File::Basename;
use File::Copy;
use Sys::Hostname;

use msg::Page;
use CGI qw/:standard /;
use CGI::Carp qw(carpout fatalsToBrowser);
use Cmd qw(:DEFAULT $Env %Ifmxenv $Version $Mode $Memory $Up $Blocked &setifmxenv);
use UI;
use OSCmd;
use POSIX qw(locale_h strftime);
use Build;

@EXPORT = qw($Action $Submenu $Coserver $Std_Args &ourlogo &page_title &print_server_intro &print_normal_start  &print_end_links &print_normal_end &Menu &std_hiddens &std_href &std_sub_href &custom_href &csvr_href &csvr_sub_href &std_button &action &refresh &section_menu &section_menu_item &sql_ok &shm_ok &ifmx_ok &show_output &confirm &save_file &replicate_check &wrong_version &wrong_platform &wrong_mode);

#non-localized text

$Page::PRODUCT_NAME     = "ONWeb";
$Page::PRODUCT_VERSION  = "1.00.UC1";

# page title, so that the result will look like "Informix ONWeb - sales7 [sessions]"
$Page::TITLE            = "Informix ONWeb - %s [%s]";

# What our action is
$Action           = "";

# What the selected menu/submenu text is
$Selected_Item        = "";

# What our submenu is
$Submenu          = "";

# What our coserverid is
$Coserver         = 0;

# What the standard cgi args are
$Std_Args = "";

# Just the auto-refresh box should be shown
$REFRESH_ONLY_MAGIC  = 3;

# Just the coserver switcher should beshown
$COSERVER_ONLY_MAGIC = 2;

# Don't show any 'magic' (see &print_magic)
$NO_MAGIC            = 1;

# Show all the 'magic' (see &print_magic)
$ALL_MAGIC           = 0;

# This just returns our logo with a hyperlink
sub ourlogo {
    return a({-href=>'/'},
	     img{-src=>'/onweb/images/logo.gif', border=>0});
}

# Makes a 'normal' title out of the first arg, which
# is the subtitle of the page. Uses global variable $Env
# to build the whole title string. Call as $title = &title('sessions');
sub page_title {
    return sprintf $TITLE, $Env, $_[0];
}

# The "normal" top of page generating function.
# Displays the logo + the "server context info box".
# Call with one arg, the 'action' (e.g.
# &print_server_intro('sessions.pl') (this is used
# to seed the menu & the STD_ARGS
sub print_server_intro {
    my ($action, $actiondir, $help) = @_;
    my $up     = "";
    my $mode   = "";
    my $version = "";
    my $memory = "";
    my $name   = $Cmd::Env;

    $Std_Args="env=$Cmd::Env";

    # Set submenu if passed in
    if (defined(param('sub'))) {
	$Submenu = param('sub');
	$Std_Args= $Std_Args . "&sub=$Submenu";
    } else {
	$Submenu = "";
    }

    # Set action if passed in
    if (defined(param('action'))) {
	$Action = param('action');
    } else {
	$Action = "";
    }

    # Set coserver if passed in.
    # There are some tricky sequence requirements here.
    # $Cmd::Major_Version is set by server_status,
    # but we have to be careful about calling server_status
    # with the correct coserver. So, if we've been passed
    # a coserver id, then we set $Coserver, set_active_coserver,
    # and call server_status; we know we're XPS if we have a coserver!
    # If we're not passed a coserver, then we might be XPS (in which
    # case we assume coserver 1), or we're not XPS at all (coserver 0).
    # Given the way server_status invokes onstat, it's safe to assume
    # "coserver 0" here, run onstat, then figure out our version number
    # and really set coserver to 1 (if XPS) or 0 (otherwise). It's 'safe'
    # because down in Cmd::run(), there's a check if ($Coserver < 2),
    # in which case onstat is run directly, else use xctl to run onstat.
    # This is one of the areas that requires our HTTP server to be installed
    # on the same node as coserver 1. Otherwise we wouldn't know
    # what coserver to default to!

    if (param('env') ne "") {
	if (defined(param('csvr'))) {
	    $Coserver = param('csvr');
	    $Std_Args= $Std_Args . "&csvr=$Coserver";
	    &Cmd::set_active_coserver($Coserver);
	    &Cmd::server_status(); 
	} else {
	    &Cmd::set_active_coserver(0); 
	    &Cmd::server_status(); 
	    if ($Cmd::Major_Version == 8) {
		$Coserver = 1;
	    } else {
		$Coserver = 0;
	    }
	    &Cmd::set_active_coserver($Coserver); 
	}
    }

    if ($Coserver != 0) {
	$name =~ s/\.\d+$//;
	$name = "$name.$Coserver";
    }

    $up   = $Cmd::Up;
    $mode = $Cmd::Mode;
    $version = $Cmd::Version;
    $memory = $Cmd::Memory;

    # The server may be down; on CKPT_REQUEST, the output
    # of onstat is in a different format
    if (not defined($Cmd::Up) or $up eq "") { # 
	$up = "$UI::NBSP";
    }
    
    if (defined($Cmd::Blocked) and $Cmd::Blocked ne "") {
	$mode = "$Cmd::Mode ($Cmd::Blocked)";
    }

    my $helphref = "";
    my $helptxt  = "";

    if (param('help') eq 'true') {
	my $exitaction = param('exit');
	my $actdir     = param('actdir');
	$helphref = &url({-full=>1, -query=>1});
	$helphref =~ s!&help=true!!;
	$helphref =~ s!&sub=[^&]*!!;
	$helphref =~ s!&oldsub!&sub!;
	$helphref =~ s!/bin/help.pl!$actdir$exitaction!;
	$helphref =~ s/[&?]help=[^&]*//g;
	$helphref =~ s/[&?]stub=[^&]*//g;
	$helphref =~ s/[&?]actdir=[^&]*//g;
	$helphref =~ s/[&?]exit=[^&]*//g;
	$helphref =~ s!/onweb/bin/allservers.pl&sub=$!/onweb/bin/allservers.pl!;
	$helptxt = $EXIT_HELP_TARGET;
    } else {
	$helphref = &url({-full=>1, -query=>1});
	
	# Remove anything we may have placed there previously:
	$helphref =~ s/[&?]help=[^&]*//g;
	$helphref =~ s/[&?]stub=[^&]*//g;
	$helphref =~ s/[&?]actdir=[^&]*//g;
	$helphref =~ s/[&?]exit=[^&]*//g;

	my $firstchar = "&";
	if ($helphref !~ m/\?/) {
	    $firstchar = "?";
	}
	$helphref = $helphref . 
	    "${firstchar}stub=$help&help=true&actdir=$actiondir&exit=$action&oldsub=$Submenu";
	$helphref =~ s!$actiondir\w+\.pl!/bin/help.pl!;
	$helptxt = $HELP_TARGET;
    }

    # We print out: 1 invisible table to keep the intro block + logo
    # together; then the 'data table'; then the two rows of the table,
    # then we end that and put out the logo, and then close the
    # invisible table
    print
	table({-width=>'100%', 
	       border=>0,
	       cellspacing=>0,
	       cellpadding=>0}), 
	Tr(td({-align=>'CENTER'},&ourlogo()),
	   td({-align=>'RIGHT', -valign=>'bottom'},
	      table({-width=>"100%"}, 
		    Tr(td(a({-href=>$RETURN_HREF}, 
			    img{-src=>'/onweb/images/arrowr.gif', 
				border=>0, alt=>$RETURN_TARGET})),
		       td(a({-href=>$RETURN_HREF}, 
			    b($Page::RETURN_TARGET))),
		       td(a({-href=>$helphref}, 
			    img{-src=>'/onweb/images/arrowr.gif',       
				border=>0, alt=>$helptxt})),
		       td(a({-href=>$helphref}, 
			    b($helptxt))),
		       td(a({-href=>$AOL_HREF}, 
			    img{-src=>'/onweb/images/arrowr.gif',        
				border=>0, alt=>$AOL_TARGET})),
		       td(a({-href=>$AOL_HREF}, 
			    b($Page::AOL_TARGET))),
		       td(a({-href=>$IDN_HREF}, 
			    img{-src=>'/onweb/images/arrowr.gif',        
				border=>0, alt=>$IDN_TARGET})),
		       td(a({-href=>$IDN_HREF}, 
			    b($Page::IDN_TARGET))),
		       
		       td({-align=>'RIGHT'}, a({-href=>$IFMX_HREF},
					       img{-src=>'/onweb/images/informix.gif',
						   border=>0, alt=>$IFMX_TARGET}))))));
    if ($Env eq "") {
	$name = "&nbsp;";
	$up = "&nbsp;";
	$mode = "&nbsp;";
	$version = "&nbsp;";
	$memory = "&nbsp;";
    }
    print Tr(td({-colspan=>2},
		&UI::start_data_table($INTROCLR),
		 Tr(td({-align=>'LEFT'},   
		       font({-size=>'+2', -color=>$MENUTXTCLR}, 
			    b($name))), 
		    td({-align=>'CENTER'}, 
		       font({-size=>'+2', -color=>$MENUTXTCLR}, 
			    b($up))),
		    td({-align=>'RIGHT'},  
		       font({-size=>'+2', -color=>$MENUTXTCLR}, 
			    b($mode)))),
		
		Tr(td({-align=>'LEFT', colspan=>2}, 
		      font({-color=>$HILITCLR},  
			   b($version))),
		   td({-align=>'RIGHT'},  
		      font({-color=>$HILITCLR}, 
			   b($memory)))),
		&UI::end_data_table));
}


# This is the 'normal' start of page function;
# pass in the page subtitle (e.g. 'sessions')
# and the associated menu script (e.g.
# 'sessions.pl'
sub print_normal_start {
    my ($subtitle, $script, $dir) = @_;
    my $title    = "";

    $dir = "/bin/" if $dir eq "";

    # Establish the Informix environment based on
    # what 'env' got passed in.
    my $err = &Cmd::setifmxenv(url_param("env"));
    
    whinge($err) if $err ne "";

    $title = &page_title($subtitle);

    my $interval = param('intvl');

    if (param('stoprefresh') == 1) {
	$interval = 0;
	param(-name=>'intvl', -value=>0);
    }

    print UI::htmlhead($interval), 
    start_html({-link=>$UI::LINKCLR, 
		vlink=>$UI::LINKCLR, 
		bgcolor=>$UI::BODYCLR,
		title=>$title},
	       $title);

    $script =~ m/(.*)\.pl/;
    my $help = $1;

    &print_server_intro($script, $dir, $help);

    &Menu($script, $help);

    my $color = $SECTCLR;
    $color = $DATACLR if param('help') eq 'true';

    print td({-bgcolor=>$color, -valign=>'top', -align=>'left'});
}

# Print the links at the bottom of a normal page
# Requires one argument, the base name of the page
# which is used to generate the help link
sub print_end_links {
    my ($magic) = @_; # like "sessions"
    
    my $v = $PRODUCT_VERSION;

    if (&is_NT) {
	$v =~ s/\.U/\.T/;
	$v .= 'B1'; # special hack till we sync again
    }

    &print_magic($magic);
    print table({-width=>"100%"}),
    Tr(td($NBSP)),
    Tr, td({-colspan=>2}, em("$PRODUCT_NAME $v"));
    
    print td({-align=>'right', colspan=>2}, em(strftime("%c", localtime))),
    end_tr, end_table;
    print "\n\n", 
    comment("built $Build::BUILDDATE by $Build::BUILDER on $Build::BUILDHOST"),
    "\n\n",
    end_html;
}

# Prints out the 'normal' end of page;
# pass the basic page name ('summary') so
# we can build the help reference
# coserver switcher and refresher
sub print_normal_end {
    my ($magic) = @_;

    print end_td(), end_tr(), end_table();
    &print_end_links( $magic);
}

# Prints out our 'magic': the autorefresh form and the coserver switcher
sub print_magic {

    my ($magic) = @_;
    
    return if $ENV{'REQUEST_METHOD'} eq "POST";
    return if $magic == $Page::NO_MAGIC;
    
    if (defined(param('env'))) {
	print table({-width=>'100%'}), 
	Tr(), 
	td(),
	table({-align=>'right'}),
	Tr({-valign=>'baseline'});
	
	if ($Major_Version == 8) {
	    if ($magic == $Page::ALL_MAGIC or $magic == $Page::COSERVER_ONLY_MAGIC) {
		print 
		    td($Page::SWITCH_CSVR),
		    td(start_form({-method=>'GET'}), 
		       textfield('newcsvr', ($Coserver > 0) ? $Coserver : 1, 2),
		       submit($Page::SWITCH),
		       &std_hiddens(),
		       end_form);
		if ($magic == $Page::ALL_MAGIC) {
		    print td("&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;");
		}
	    }
	}
	
	if ($magic == $ALL_MAGIC 
	    or $magic == $REFRESH_ONLY_MAGIC) {
	    if (param('intvl') == 0) {
		print
		    td($Page::REFRESH_SEC),
		    td(start_form({-method=>'GET'}), 
		       textfield('intvl', 0, 2),
		       hidden('url', url(-full=>1, -query=>1)),
		       submit($Page::REFRESH_BUTTON),
		       &std_hiddens(),
		       end_form);
	    } else {
		print
		    td(start_form({-method=>'GET'}), 
		       hidden('url', url(-full=>1, -query=>1)),
		       sprintf($Page::REFRESH_INTERVAL, param('intvl')),
		       submit($Page::STOP_REFRESH_BUTTON),
		       &std_hiddens(),
		       &hidden('stoprefresh', '1'),
		       end_form);
	    }
	}
	
	print end_tr, end_table, end_td, end_tr, end_table;
    }
}

# Prints out the menu
# Currently selected 'action' (e.g 'summary.pl' if summary is 
# the active page) is passed as first arg.
sub Menu {
    my ($curaction, $help) = @_;
    my $coserver = "";

    my $item = "";

    print td({-bgcolor=>$MENUBGCLR, valign=>'top'}),
    table({-bgcolor=>$MENUBGCLR, -width=>'100%', -cellspacing=>0}),
    Tr, td, table({-width=>'100%'});

    if ($Coserver != 0) {
	$coserver = "&csvr=$Coserver";
    }

    my $bgcolor = $MENUBGCLR; # the normal cell background

    &cvt_in($MENU);
    &cvt_in($SUBMENUITEMS);

    # Here we loop over every item in the main menu...

    foreach $item (split(" ", $MENU)) {            # cvt called
	my ($title, $href)  = split("=", $item);   # cvt called
	my $basehref = "";
	my $extra_help_bits = "";
	my $oldhref = $href;
	$basehref = $href;

	if (param('help') eq 'true') {
	    my $exit   = param('exit');
	    my $actdir = param('actdir');
	    my $oldsub = param('oldsub');
	    $href =~ s/\.pl//;
	    $extra_help_bits = "&stub=$href&help=true&exit=$exit&actdir=$actdir&oldsub=$oldsub";
	    $href = "/onweb/bin/help.pl";
	} elsif ($href eq "custom.pl") {
	    $href = "/onweb/local-bin/$href";
	} else {
	    $href = "/onweb/bin/$href";
	}
	&cvt_out($title);

	# And if it's the selected item, we do its submenus

	$bgcolor = $MENUBGCLR;
	my $list = "";

	if (param('help') eq 'true') {
	    $curaction = param('stub') . ".pl";
	}

	if ($basehref eq $curaction) {

	    $list = &get_submenu_items($curaction);

	    if ($list eq "") {
                $Selected_Item = $title; # Save text of selected menu
		$bgcolor = $MENUSELCLR;
	    }
	}

	# And print it out.
	print Tr(td({-bgcolor=>$bgcolor},
		    a({-href=>"$href?env=${Cmd::Env}${coserver}${extra_help_bits}"}, 
		      font({-color=>$MENUTXTCLR}, b($title)))));
	
	# Now do submenu items if any

	my $i = 0;
	
	# All the submenu items
	
	foreach $subitem (split(",", $list)) { # cvt called
	    my ($text, $submenu) = split(":", $subitem); # cvt called
	    
	    &cvt_out($submenu);
	    
	    if ($Submenu eq "" and $i == 0) {
		$Submenu = $submenu;
		param(-name=>'sub', -value=>$submenu);
	    }
	    
	    if ($Submenu eq $submenu) {
		$bgcolor = $MENUSELCLR; # Highlight this cell
                $Selected_Item = $text;  # Save text of selected submenu
	    } else {
		$bgcolor = $MENUBGCLR;  # no, it's a regular cell
	    }
	    
	    &cvt_out($text);
	    
	    if (param('help') eq 'true') {
		$curaction = 'help.pl';
	    }

	    print Tr(td({-bgcolor=>$bgcolor}, "&nbsp;",
			a({-href=>
			       "/onweb/bin/$curaction?env=${Cmd::Env}&sub=${submenu}${coserver}${extra_help_bits}"}, 
			  b(font({-color=>$MENUTXTCLR}, "-$text")))));
	    $i++;
	}
    }

    print &end_table, &end_td, &end_table;
}

# Return the submenu items for this action
sub get_submenu_items {

    my ($curaction) = @_;
    my $item = "";

    foreach $item (split(" ", $SUBMENUITEMS)) {    # cvt called
	my ($action, $list)  = split("=", $item);  # cvt called
	
	next if $action ne $curaction; # skip over the ones that aren't ours
	
	return $list;
    }
    return "";
}

# Returns the hiddens used on most pages
sub std_hiddens {
    return hidden('env', $Env) . 
	   hidden('sub', $Submenu) . 
	   hidden('csvr', $Coserver);
}

# Makes a part of "standard" href; pass in the basic 
# program name ('session.pl') and any extra arguments
# that are required.
sub std_href {
    my ($prog, $args) = @_;
    return "/onweb/bin/${prog}?${Std_Args}${args}";
}

# Just like std_href, but allows specifying the 'sub'
sub std_sub_href {
    my ($prog, $submenu, $args) = @_;

    my $href = &std_href($prog, $args);

    if ($href =~ m/sub=/) {
	$href =~ s/sub=\w+/sub=$submenu/;
    } else {
	$href = $href . "&sub=$submenu";
    }
    
    return $href;
}

# Same as std_href, except the program is assumed to
# be in /local-bin--for site customizations
sub custom_href {
    my ($prog, $args) = @_;
    return "/onweb/local-bin/${prog}?${Std_Args}${args}";
}

# Same as std_href, except the coserver can be changed.
sub csvr_href {
    my($prog, $csvr, $args) = @_;
    return "/onweb/bin/${prog}?env=$Cmd::Env&csvr=${csvr}$args";
}

# Same as std_href, except the coserver can be changed.
sub csvr_sub_href {
    my($prog, $csvr, $submenu, $args) = @_;
    my $href = &csvr_href($prog, $csvr, $args);

    if ($href =~ m/sub=/) {
	$href =~ s/sub=\w+&/sub=$submenu&/;
    } else {
	$href = $href . "&sub=$submenu";
    }
    return $href;
}

# Makes a "standard" button. Pass in the action URL to
# invoke and the label of the button. Optional third
# argument is list of pairs, used for additional hiddens,
# e.g. "foo=bar" meaning a hidden named foo with value bar.
# As many pairs as you like, separated by whitespace
sub std_button {
    my ($action, $label, $extras) = @_;

    return unless &is_dba;

    my @ret = ();

    push(@ret, start_form, submit($action, $label), &action($action),
	 &std_hiddens);

    if (defined($extras)) {
	&cvt_in($extras);
	foreach $pair (split(" ", $extras)) {     # cvt called
	    my ($name, $val) = split("=", $pair); # cvt called
	    &cvt_out($name, $val);                
	    push(@ret, hidden($name, $val));
	}
    }
    push(@ret, end_form);
    return @ret;
}

# This only exists to subvert CGI.pm's sticky hidden fields
# (see the CGI.pm docs)
sub action {
    return qq/<INPUT TYPE="hidden" NAME="action" VALUE="$_[0]">/;
}

# Returns a string suitable for use in the refresh message.
# First arg is the page ('user.pl') to drill back to; optional
# second arg is any URL decoration required besides the standard
sub refresh {
    my ($prog, $sub, $extras) = @_;

    return a({-href=>&std_sub_href($prog, $sub, $extras)}, $REFRESH);
}

# Prints out a "section menu", which is a third level menu that
# appears along the top of a section. Pass in the selected item,
# and the items themselves in a list of 3 tuples "item, label, href",
# where 'item' is the internal name, 'label' is the actual text to
# display, and 'href' is the href to invoke when clicked on.
sub section_menu {
    my ($selected, @items) = @_;
    
    print Tr(), td({-colspan=>4, -bgcolor=>$SECTCLR}),
    table({-width=>"100%"}), Tr(), td();
    my $i = 0;
    my $count = @items;
    
    for ($i=0; $i < $count; $i++) {
	&cvt_in($items[$i]);
	my ($item, $label, $href) = split(",", $items[$i]); # cvt called
	&cvt_out($item, $label, $href);
	my $color   = $LINKCLR;
	my $bgcolor = $SECTCLR;
	if ($item eq $selected) {
	    $bgcolor = $MENUSELCLR;
	    $color   = $MENUTXTCLR;
	}
	print td({-align=>'CENTER', -bgcolor=>$bgcolor}, 
		 a({-href=>$href}, 
		   font({-color=>$color}, 
			b($label))));
    }
    print &end_tr, &end_table, &end_tr;
    
}

# A convenience function for building section menus. The section menu items
# are pushed onto the array that is then passed to section_menu.
sub section_menu_item {
    my ($program, $menu, $context, $label) = @_;
    my $item = "";
    $item = join(",", $menu, $label, &std_href($program,"&context=$context&smenu=$menu"));
    return $item;
}

# Any page that requires the user to be logged on as
# informix should call this function. This is basically
# for pages like check, or config->dss, that show a bunch
# of dialogs. This will draw its own section so it can
# be called early in a page's main function.

sub ifmx_ok {

    if (&is_dba) {
	return 1;
    } else {
	print &start_section($Page::PERMISSIONS),
	&field_row("", $Page::MUST_BE_DBA),
	&end_section();
	return 0;
    }
}

# Any page that requires a SQL connection should call this
# function. If a SQL connection would not be possible,
# this function prints out an appropriate message and
# returns 0. Otherwise returns 1. This will draw its
# own section and everything, so it can be called early
# in page's main function.
sub sql_ok {

    if ($In_Online) {
	return 1;
    } else {
	print &start_section($Selected_Item),
	Tr(td({-colspan=>4, -bgcolor=>$DATACLR}, $Page::NO_SQL_CONN)),
	&end_section();
	return 0;
    }
}

# Any page that requires a shared memory connection (for example
# to run onstat) should call this
# function. If a connection would not be possible, this function
# prints out an appropriate message and returns 0. Otherwise returns
# 1. This function is appropriate for onutil as well. This will draw its
# own section and everything, so it can be called early
# in page's main function.
sub shm_ok {

    if ($Server_Up) {
	return 1;
    } else {
	print &start_section($Selected_Item),
	Tr(td({-colspan=>4, -bgcolor=>$DATACLR}, $Page::NO_SHM_CONN)),
	&end_section();
	return 0;
    }
}

# Shows the output of a command. Pass in the text of the command
# and a filehandle to read the command's output from. Also include
# a default string (in case of no output) and a target (like 'log.pl')
# to use for the refresh link. This will make its own section, too. 
#
# If the target is "", no refresh link is supplied.
sub show_output {
    my ($text, $fh, $default, $target, $sub, $extras) = @_;

    my $output = "";

    print &start_section($Page::CMD_OUTPUT, $text), &start_output();
    my $i = 0;
    while (<$fh>) {
	next if $i == 0 and $_ eq "\n"; # a single newline at the beginning is like nothing
	print;
	$i++;
    }

    $default = $Page::NO_DEF_MSG if $default eq "";
    

    if ($i == 0) {
	print "onweb: $default ";
    }
    
    if ($sub eq "") {
	$sub = $Submenu;
    }
    my $refresh = &refresh($target, $sub, $extras) if $target ne "";
    print &end_output_with_text($refresh), 
    Tr(td({-colspan=>4},$Page::OUTPUT_REFRESH_WARNING)),
    &end_section();
}

# Show a confirmation dialog. Pass in the question text
# as first arg. If the user clicks the Yes button, 
# execute the very same URL we started with, but change
# the action from 'foo' to 'dofoo'.
#
# We assume that this function is wrapped in a normal
# page start and end; it will drawn its own section
sub confirm {
    my ($query) = @_;
    my $url     = "";
    my $frag    = "";

    $url = self_url();
    $url =~ s/^.*\?//;
    
    print
	&start_section($Page::CONFIRM), 
	Tr(td({-colspan=>4, -bgcolor=>$DATACLR}, $query)),
	&start_form();
    
    foreach $frag (split("&", $url)) {
	my ($name, $val) = split("=", $frag);
	if ($name eq "action") {
	    $val = "do" . $val;
	    print &action($val);
	} else {
	    print &hidden($name, $val);
	}
    }
    print
	Tr(td({-colspan=>4}, "&nbsp;"),
	   Tr(td({-colspan=>4}, hr())),
	   Tr(td({-align => 'CENTER', -colspan=>4}, submit("submit", $Page::YES)))),
	      &end_form(),
	      &end_section();
}

# saves the file & renames the original to $file.bak.

sub save_file() {
    my ($name, $file, $perms) = @_;

    if (not defined $perms) {
	$perms = 0644;
    }

    my @values = param($name);

    #make a  backup copy of the file in $INFORMIXDIR/etc before saving changes
    
    my $backup = $ENV{INFORMIXDIR} . "/etc/" . basename($file) . ".bak";

    copy($file, $backup) or whinge(sprintf($Page::NO_BACKUP, $!)); 
    
    sysopen(OUT, "$file", O_WRONLY|O_TRUNC|O_CREAT, $perms) or whinge(sprintf($Page::CANT_OPEN_FILE, $file, $!));
    my $str = join("", @values);
    $str =~ s/\r//g;
    print OUT $str;
    close OUT;
    # duplicate file on all coservers if requested
    if ($Major_Version == 8) {
	my $replicate = param('replicate');
	if ($replicate eq "on") {
	    my $hostname = &hostname();
	    open(XCTL, "xctl rcp $hostname:$file $file |");
	    while (<XCTL>) {
	    }
	    close XCTL;
	}
    }
}

sub replicate_check() {
    my $check = "";
    if ($Major_Version == 8) {

	$check = checkbox(-name=>'replicate', -value=>"on",
			     -label=>$Page::REPLICATE);
    }
    return $check;
}

# Returns the 'not supported for this server version' message.
# Makes its own section.
sub wrong_version {
    
    return &start_section($Selected_Item),
    Tr(td({-colspan=>4, -bgcolor=>$DATACLR}, $Page::WRONG_VERSION)), 
    &end_section;
}

# Returns the 'not supported for this server platform' message.
# Makes its own section.
sub wrong_platform {
    
    return &start_section($Selected_Item),
    Tr(td({-colspan=>4, -bgcolor=>$DATACLR}, $Page::WRONG_PLATFORM)), 
    &end_section;
}

# Returns the 'must be in XXX mode' message.
# Makes its own section.
sub wrong_mode {
    my ($modename) = @_;

    my $msg = sprintf($Page::WRONG_MODE, $modename);

    return &start_section($Selected_Item),
    Tr(td({-colspan=>4, -bgcolor=>$DATACLR},     $msg)),
    &end_section;
}

1;

__END__

=head1 NAME

Page - Framework For onweb Pages

=head1 INTRODUCTION

The Page module provides a framework for creating onweb pages. A
typical onweb page contains a standard header (with information about
the instance), a menu down the left hand side, and a standard
footer. The Page module automates this work and allows any specific
page to concentrate on providing its particular data.

The Page module makes heavy use of the terms "action" and "submenu".
While the user might reasonably consider a "page" to be whatever is
showing in their browser, we will often use the term to identify the
top organizational level of the onweb user interface. A page
corresponds to a single C<.pl> file and to a single top-level menu
item. For example, there is a "sessions" page and a "Performance" page.

Some pages have "submenus". For example, the "Performance" page has many
submenu items. Perhaps "subsection" would be a better name. At any
rate, a page only shows one subsection at a time. For example, the
"Performance" page has a "Tablespace" submemu.

Finally, many pages (or subsections) can move through a sequence of
states relating to the user's activity. If the user has selected the
Performance page and the Tablespace submenu, the code may respond by
displaying a list of information about tblspaces. If the user clicks
on a button, though, the code may run a check utility against the
tblspace. This sequence state is the "action".

It is assumed that for every page 'foo.pl', there is a file
'help_foo.html' which provides help for that page, in the help file
directory.

=head1 DESCRIPTION

=head2 MODULE VARIABLES

=over 4

=item B<$Action>

The "action" of the page (set by a URL parameter) specifies where we
are in a sequence of states. Given a page relating to sessions, the
"action" specifies whether we should show a list of sessions, or show
the details of some particular session, or kill a session.

=item B<$Submenu>

The "submenu" specifies which submenu item is selected. An alternative
way of saying this is that the "submenu" identifies which subsection
of a page is on display. This is set by a URL parameter.

=item B<$Coserver>

The current coserver, as set by URL parameter.

=item B<$Std_Args>

Used to create the "standard arguments" which are passed along with
every form submission.

=back

=head2 SUBROUTINES

=over 4

=item B<ourlogo()>

Returns an image of the onweb logo with a hyperlink to www.informix.com

=item B<page_title()>

Makes a 'normal' title out of the first arg, which is the subtitle of
the page. Uses global variable C<$Cmd::Env> to build the whole title
string. Call as C<$title = &title('sessions');>

=item B<print_server_intro()>

The "normal" top of page generating function. Displays the logo + the
"server context info box".  Call with one arg, the 'action' (e.g.
C<&print_server_intro('sessions.pl')> (this is used to seed the
menu & Std_Args).

=item B<print_normal_start()> 

This is the 'normal' start of page function; pass in the page subtitle
(e.g. 'sessions') and the currently selected menu action (e.g.
'sessions.pl'. Most users will call this function.

=item B<print_end_links()>

Print the links at the bottom of a normal page. Requires one argument,
the base name of the page which is used to generate the help link.

=item B<print_normal_end()>

Prints out the 'normal' end of page;

=item B<Menu()>

Prints out the menu Currently selected 'action' (e.g 'summary.pl' if
summary is the active page) is passed as first arg.

The text of the menu is stored in the msg::Page module, as a simple
list of ordered pairs mapping the top-level menu item to a perl
program. An example is:

Check=check.pl
Command=command.pl

And so forth.

Submenu items are a separate list, keyed off the name of the perl
program. For example:

command.pl=Shell:sh,SQL:sql

This indicates that the Command menu item (which triggers the
command.pl program) has two submenu items. The names that will appear
on the menu are 'Shell' and 'SQL'; when invoked, the strings 'sh' and
'sql' will be passed to 'command.pl' as the 'submenu'.

=item B<std_hiddens()>

Returns the hiddens used on most pages.

=item B<std_href()>

Makes a part of "standard" href; pass in the basic program name
('session.pl') and any extra arguments that are required.

Example:

    $foo = a({-href=>&std_href("user.pl", 
			       "&action=details&lid=$lid&gid=$gid")},
	     tt($lid));

=item B<std_sub_href()>

Just like std_href, but allows you to specify the submenu option
as the middle argument.

Example:

    $rstcb = a({-href => &std_sub_href('user.pl', 'threads', "&addr=$rstcb")},
	       $rstcb);

=item B<custom_href()>

Same as std_href, except the program is assumed to be in
/local-bin. This is for site customizations.

=item B<std_button()>

Makes a "standard" button. Pass in the action URL to invoke and the
label of the button. Optional third argument is list of pairs, used
for additional hiddens, e.g. "foo=bar" meaning a hidden named foo with
value bar.  As many pairs as you like, separated by whitespace

=item B<action()>

This only exists to subvert CGI.pm's sticky hidden fields (see the
CGI.pm docs)

=item B<refresh()>

Returns a string suitable for use in the refresh message. First arg is
the page ('user.pl') to drill back to; optional second arg is any URL
decoration required besides the standard

=item B<section_menu()>

Prints out a "section menu", which is a third level menu that appears
along the top of a section. Pass in the selected item, and the items
themselves in an of 4 tuples (see section_menu_item) "program, menu, context,
label", where 'program' is the perl script, 'menu' is the internal name,
'context' is the context for this section menu and label is the actual text
to display.

=item B<section_menu_item()>

A convenience function for building section menus. Returns a string
that can be pushed onto the section_menu array.
 
=item B<sql_ok>

Any page that requires a SQL connection should call this function. If
a SQL connection would not be possible, this function prints out an
appropriate message and returns 0. Otherwise returns 1. This will draw
its own section and everything, so it can be called early in page's
main function.

=item B<shm_ok>

Any page that requires a shared memory connection (for example to run
onstat) should call this function. If a connection would not be
possible, this function prints out an appropriate message and returns
0. Otherwise returns 1. This function is appropriate for onutil as
well. This will draw its own section and everything, so it can be
called early in page's main function.

=item B<show_output>

Shows the output of a command. Pass in the text of the command and a
filehandle to read the command's output from. Also include a default
string (in case of no output) and a target (like 'log.pl') to use for
the refresh link. This will make its own section, too.

=item B<confirm>

Show a confirmation dialog. Pass in the question text as first arg. If
the user clicks the Yes button, execute the very same URL we started
with, but change the action from 'foo' to 'dofoo'.

We assume that this function is wrapped in a normal page start and
end; it will drawn its own section

=item B<save_file>

Saves a file & copies the original to $file.bak in $INFORMIXDIR/etc
optionally replicates the file to all coservers for 8 servers.

=item B<replicate_check>

Provides the standard tag for providing the replication check box.

=item B<wrong_version>

Returns the 'not supported for this server version' message.
Makes its own section.

=item B<wrong_platform>
Returns the 'not supported for this server platform' message.
Makes its own section.

=back

=cut
