# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

package UI;
use Exporter ();
@ISA = qw(Exporter);

use msg::UI;
use CGI qw/:standard /;
use CGI::Carp qw(carpout fatalsToBrowser);
use Config;

@EXPORT = qw($DATACLR $SECTCLR $HEADCLR $LABELCLR $INTROCLR $LINKCLR $MENUTXTCLR $MENUBGCLR $MENUSELCLR $BODYCLR $HILITCLR &htmlhead &start_section &start_continuation_section &start_border_section &end_section &end_border_section &start_list &end_list &list_row &end_tr &end_td &end_table &field_row &start_output &end_output &end_output_with_text &bar_graph &bigfont &start_data_table &end_data_table &submit_button &start_dialog &end_dialog &is_dba);

# The version of this module
$VERSION          = 1.00;

# Use this color for 'data' things
$DATACLR      = "#FFFFFF"; # white

#This is the section background color
$SECTCLR      = "#CCCCCC"; # light gray

#This is the list header color
$HEADCLR      = "#666666"; # dark gray

#This is the field label color
$LABELCLR     = "#003366"; # dark blue

#This is the server intro box background color
$INTROCLR     = "#336699"; # medium blue

# This is the link color ('blue')
$LINKCLR      = '#0033CC'; # informix blue

# The color of menu item text (white)
$MENUTXTCLR   = '#FFFFFF';

# The normal background color of the menu
$MENUBGCLR    = '#003366'; # dark blue

# The background color of a selected menu item
$MENUSELCLR   = '#336699'; # medium blue

# This is the body page background ('white')
$BODYCLR      = '#FFFFFF';

# Special intro text clr
$HILITCLR     = '#99CCFF';

# Alert color
$ALERTCLR     = '#CC0000';

# This is used by start_list/list_row/end_list to figure
# out if we received any data
$List_Rows    = 0;

# This is used by start_list/list_row/end_list to figure
# out how many columns are in the list
$List_Cols    = 0;

# If there is a URL arg, make sure that any embedded args
# are added to param. Any args with the same name should
# have duplicate values.
sub fix_params {

    if (defined param('url')) {
	my $url = param('url');
	
	my ($script, $args) = split('\?', $url);
	my (@args) = split('&', $args);

	my $arg = "";
	foreach $arg (@args) {
	    my ($name, $value) = split('=', $arg);
	    if ($name ne "intvl") {
		param(-name=>$name, -value=>$value);
	    }
	}
    }

    if (defined param('newcsvr')) {
	param(-name=>'csvr', -value=>param('newcsvr'));
    }
}
	
# Sends out our normal header, with charset decoration
sub htmlhead {
    my ($intvl) = @_;

    &CGI::default_dtd($DTD);

    if ($intvl == 0) {

	&fix_params();
	
	# This is the normal case: no interval

	return header(-type=>"text/html; charset=$CHARSET");

    } else {

	# Use requested an interval

	my $url = "";
	
	# Get the newly requested URL and sub in the interval
	# Although -1 is magic; we don't put it in. We use -1
	# to mean that the user has requested a new coserver
	# and doesn't want to change the interval, which might
	# be zero or might be something.
	
	if (defined param('url')) {
	    $url = param('url');
	    $url =~ s!&amp;!&!;

	    # And same for intvl
	    
	    if ($url =~ m/intvl=/) {
		$url =~ s!^(.*intvl=)\w+(.*)$!\1$intvl\2!;
	    } else {
		$url = $url . "&intvl=$intvl";
	    }
	    
	    &fix_params();

	} else {

	    # Weird, but play it safe and redirect to myself.

	    $url = &url({-full=>1, -query=>1});
	}

	$intvl = 0 if $intvl == -1;

	# Do the refresh
	return header(-Refresh=>"$intvl; URL=$url");
    }
}

# This starts a 'section'. Call with 1 or 2 args;
# the first arg is the "title" of the section;
# optional second arg is a "blurb" to appear along
# with the title
sub start_section {
    my ($title, $blurb) = @_;

    return &internal_start_section($title, $blurb, 0, 0);
}

sub start_continuation_section {
    my ($title, $blurb) = @_;

    return &internal_start_section($title, $blurb, 1, 0);
}

sub internal_start_section {
    
    my ($title, $blurb, $continuation, $wantborder) = @_;

    my $name, $val = "";
    my @hiddens = ();

    foreach $name (param) {
	push @hiddens, hidden(-name=>$name, -value=>param('$name'));
    }

    my $html = "";

    $html = table({-width=>'100%', 
		   border=>$wantborder,
		   cellspacing=>0, 
		   cellpadding=>4, 
		   bgcolor=>$SECTCLR});

    if ($wantborder) {

	$html = $html . Tr() . td() .
	    
	    table({-width=>'100%', 
		   border=>0, 
		   cellspacing=>4, 
		   cellpadding=>0, 
		   bgcolor=>$SECTCLR});
    
    }

    if ($continuation) {
	$html = $html . Tr(td({-align=>'right', colspan=>4}, ["&nbsp;"]));
    }

    if ($title ne "") {
	$html = $html . Tr({-align=>'CENTER'},
			   td({-align=>'left', colspan=>4}, [b($title)]));
    }
    
    if ($blurb ne "") {
	$blurb = $blurb . "&nbsp;";
	$html = $html . Tr(td({-align=>'right', colspan=>4}, [$blurb]));
    }
    return $html;
}

# This just ends a section
sub end_section {
    my ($spaciously) = @_;
    
    if ($spaciously != 1) {
	return end_table();
    } else {
	return end_table(), "&nbsp;";
    }
}

sub start_dialog {
    my ($title, $blurb) = @_;

    return &internal_start_section($title, $blurb, 0, 1);
}

sub end_dialog {
    return &end_table(), &end_table(), p;
}

# Start a 'list'
sub start_list {
    my @heads = @_;
    my $html = 
        
	Tr(). td({-bgcolor=>$SECTCLR, -colspan=>4}) .
        table({-width=>'100%', 
               border=>0, 
               cellspacing=>2, 
               cellpadding=>2,
               bgcolor=>$SECTCLR}) .
        Tr();
    
    # Initialize these module variables!
    $List_Cols = 0;
    $List_Rows = 0;

    while (1) {
        my $text  = shift(@heads);
        my $align = shift(@heads);
        
        last if not defined($text) or $text eq "";
        $List_Cols++;
        $html = $html . th({-align=>$align, bgcolor=>$HEADCLR}, 
			   [font({-color=>"#FFFFFF"}, $text)]);
    }
    
    $html = $html;
    return $html;
}

# Use this to add a row to a list. Don't use Tr()
# directly or it will mess up our count.
sub list_row {
    my (@row) = @_;

    $List_Rows++;
    return Tr({-bgcolor=>$DATACLR}, @row);
}

# This just ends a list; takes one argument, the string
# to show if no data was received.
sub end_list {
    my ($msg) = @_;

    my $end_row = "";
    if ($List_Rows == 0 and $msg ne "") {
        $end_row = &list_row(td({-colspan=>$List_Cols}, $msg));
    }
    $List_Rows = 0;
    $List_Cols = 0;
    return $end_row . end_table();
}

# ends a <TR>
sub end_tr {
    return "</TR>";
}

# ends a <TD>
sub end_td {
    return "</TD>";
}

# ends a <TABLE>
sub end_table {
    return "</TABLE>";
}

# Return a 'row'--pass one or two label/value pairs
# like field_row('Foo', &foo);
sub field_row {
    my $i = 0;
    my $html = Tr();
    
    for ($i = 0; $i < 4; $i++) {
        my $tmp = "";
        my $align = 'LEFT';
	
        # If the field isn't defined, make it blank;
        # if it's defined and at index 0 or 2, give it
        # label decorations; else give it field decorations
        
	if ($i % 2 == 0) {
	    my $val = $_[$i];
	    if ($val ne "") {
		$val = $val . ":";
	    } else {
		$val = "&nbsp;";
	    }
	    $tmp = b(font({-color=>$LABELCLR}, $val));
            $align = 'RIGHT';
        } else {
	    my $val = $_[$i];
	    $align = 'LEFT';
	    if ($val ne "") {
		$tmp = table({-width=>'75%', 
			      -cellspacing=>0, 
			      -cellpadding=>4, 
			      -border=>0,
			      -bgcolor=>$DATACLR}, 
			     Tr(td{-align=>'left'}, tt($val)));
            } else {
		$tmp = "&nbsp";
            }
        }
        $html = $html . td({-align=>$align}, $tmp);
    }

    $html = $html;
    
    return $html;
}

# starts an 'output box', used for collecting multiline output
# where the internal formatting should be preserved, and not
# mucked with by the browser
sub start_output {
    return "<TR><TD COLSPAN=4><TABLE WIDTH=100% CELLSPACING=0 CELLPADDING=2 BORDER=0 BGCOLOR=$DATACLR><TR><TD CELLPADDING=10><XMP>";
}

# Ends an output box
sub end_output {
    return "</XMP></TD></TR></TABLE></TD></TR>";
}

# Ends an output box
sub end_output_with_text {
    my $end_text = $_[0];
    return "</XMP>$end_text</TD></TR></TABLE></TD></TR>";
}

# Displays a bar graph; requires one argument, the percent
# to graph
sub bar_graph {
    my $val = $_[0];
    my $alttext = sprintf($UI::PERCENTAGE, $val);
    return qq(<IMG SRC="/onweb/bin/graph.pl?type=pctbar&val=$val" ALT="$alttext">);
}

# Wrap the passed in argument in "big font" tags
sub bigfont {
    return "<FONT SIZE=+1><B>$_[0]</B></FONT>";
}

# This returns the string that begins a 
# "data table"--used for server overview
# box--not normally used otherwise.
sub start_data_table {

    my ($color) = @_;

    $color = $DATACLR if not defined $color;

    return table({-width=>'100%', 
                  border=>0, 
                  cellspacing=>0, 
                  cellpadding=>2, 
                  bgcolor=>$color}),
    Tr(),
    td(),
    table({-width=>'100%', 
           border=>0, 
           cellspacing=>0, 
           cellpadding=>0}),
}

# And this ends the data table
sub end_data_table {
    return end_table, end_table;
}

# Generate a submit button, if we're
# logged on as informix
sub submit_button {

    if (&is_dba) {
	return submit(@_);
    } else {
	return "";
    }
}

# Returns 1 if DBA ('informix'), 0 if not.
sub is_dba {

    return 1 if ($ENV{'REMOTE_USER'} eq "informix");
    return 0;
}

1;

__END__

=head1 NAME

UI - Implements utility routines for dealing with the user interface

=head1 INTRODUCTION

The UI module plays a role similar to a widget library in a normal
GUI. In principle it could be used by other web based applications. It
does not have dependencies on other onweb modules such as Cmd or Page.

In effect the UI module functions as an HTML helper, primarily for the
Page module, although there's no reason other pages can't use it. Thus
the main point of functions in UI is to output some HTML. These
functions don't make any calls to underlying OS utilities or anything
else. They just function as wrappers for common UI elements in onweb.

The primary elements provided by UI are:

=over 4

=item C<section>

A section is a colored box, with a title and optional blurb. Data
elements go in sections on the page. 

=item C<field_row>

A 'field' is analogous to a Label + Textfield pair in a normal GUI. A
'field row' is a row with one or more of them; normally onweb uses
rows with one or two fields.

=item C<list>

A list is like a list control in a normal GUI. 

=item C<output box>

An output box is very much like a field, except that the data within
it is not reformatted by the browser. This is the place to show
multiline output received from command line programs where we need to
reflect the format just as we received it from the underlying program.

=back

=head1 DESCRIPTION

=head2 CONSTANTS

=over 4

=item B<CHARSET>

Actually this is in msg::UI; it identifies the HTML charset of the
data. See the i18n whitepaper for more information.

=item B<$DATACLR>

The color used for widgets that contain data; currently white.

=item B<$SECTCLR>

The background color of a section; currently light gray.

=item B<$HEADCLR>

The color of the title row of a list control; currently dark gray.

=item B<$LABELCLR>

The color of ink used in the label text of fields; currently dark blue.

=item B<$INTROCLR>

The color of ink used in the server intro box; currently medium blue.

=item B<$LINKCLR>

The color of ink used in links; currently Informix blue.

=item B<$MENUTXTCLR>

The color of the menu item text; currently white.

=item B<$MENUBGCLR>

The color of the menu background; currently dark blue.

=item B<$MENUSELCLR>

The color of ink used in the currently selected link in a menu;
currently medium blue.

=item B<$BODYCLR>

The background color of a page; currently white.

=item B<$HILITCLR>

Special intro text color; currently light blue

=item B<$ALERTCLR>

Warning text color; currently red.

=back

=head2 MODULE VARIABLES

=over 4

=item B<$List_Rows>

Used by C<start_list()>, C<list_row()>, and C<end_list()> to figure
out how many rows are in the list (to faciliate adding a special
message if the list is empty).

=item B<$List_Cols>

Used by C<start_list()>, C<list_row()>, and C<end_list()> to figure
out how many columns are in the list (to faciliate adding a special
message if the list is empty).

=back

=head2 SUBROUTINES

=over 4

=item B<fix_params>
If there is a URL arg, make sure that any embedded args
are added to param. Any args with the same name should
have duplicate values.

=item B<htmlhead>

Returns some basic HTML header information, including the HTML DTD and
the charset. Used by the Page module.

=item B<start_section>

Begins a section. Requires one argument, which is the title of the
section. An optional second argument allows a "blurb" to be specified,
which appears below the title and is right-aligned.

=item B<start_subsection>

Adds a subsection header. No need to end subsections.

=item B<end_section>

Ends a section. 

=item B<start_list>

Begins a list. Requires one argument, which is a list of pairs of strings, each
of which is a column title followed by an alignment string.

=item B<list_row>

Adds a row to a list; it's really just a wrapper for Tr(), but it
keeps track of how many rows were added.

=item B<end_list>

Ends a list. Requires an argument which is the string to show if no
rows were put in the list.

=item B<end_tr>

A convenience to return "</TR>".

=item B<end_td>

A convenience to return "</TD>".

=item B<end_table>

A convenience to return "</TABLE>".

=item B<start_data_table>

A data table is a plain table with a data color background. This
function is used to implement the special server overview table that
appears on "normal" pages; see the Page module. Not for normal use.

=item B<end_data_table>

Ends a data table. Not for normal use.

=item B<bigfont>

Wraps its argument in an appropriate HTML tag to make the font bigger,
in a uniform way.

=item B<field_row>

This is what creates a field row; see above for more information about
that. Requires an argument which is a list of label/value
pairs. Normally we have one or two such pairs.

=item B<start_output>

Creates an output box. There are no arguments. Call this, then print
out any output you have, then call end_output.

=item B<end_output>

Ends an output box.

=item B<bar_graph>

Returns an image tag for a bar graph. Requires one argument, which is
the percent to show in the bar (0 - 100).

=item B<start_fields>

Starts a field area after a section menu

=item B<submit_button>

Generate a submit button, if we're logged on as informix

=back

=cut

