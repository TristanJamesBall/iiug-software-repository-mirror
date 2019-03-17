# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

package Cmd;

use Exporter ();
@ISA = qw(Exporter);

use CGI qw(:standard);
use CGI::Carp qw(carpout fatalsToBrowser);
use msg::Cmd;
use OSCmd;
use POSIX qw(locale_h tmpnam);
use IO::File;
use IPC::Open2;

@EXPORT = qw($Env $Dir $In_Online $In_Quiescent $Server_Up $In_Offline $In_Microkernel $In_Shutdown $In_Transient $In_ReadOnly $Major_Version $Minor_Version $Release_Version $Version $Mode $Memory $Up $Blocked &onstat &skip &run &get_databases &get_dbspaces &get_oncfgvar &extract &match &onutil &cvt_in &cvt_out &trim &get_coservers &run_no_err &temp_script &dbaccess &dbaccess_with_stderr &sysmaster &whinge &run_bg &num_sessions &tail);

@EXPORT_OK = qw(%Ifmxenv &setifmxenv &core_cvt_out);

$VERSION   = 1.00;

# Important global variables

# These next ones are set in setifxmenv()

# Hash of environment info from etc/onwebcfg
%Ifmxenv = ();

# Hash of previous env values we need to preserve, so we can restore
# them in the next call to setifmxenv().
%Saveenv = ();

# The name of our 'environment'; key into %Ifmxenv
$Env     = "";

# The value of $INFORMIXDIR in this environment
$Dir     = "";

# These are set in server_status

# Are we online?
$In_Online    = 0;

# Are we quiescent?
$In_Quiescent = 0;

# Are we up and stable? (online or quiescent? or shutting down?)
$Server_Up    = 0;

# Are we offline?
$In_Offline   = 0;

# Are we microkernel?
$In_Microkernel = 0;

# Are we shutting down?
$In_Shutdown  = 0;

# Are we in some transient mode?
$In_Transient = 0;

# Are we in Read-Only mode?
$In_ReadOnly = 0;

# The major version number of the server ('8' in '8.30.UD1')
$Major_Version  = 0;

# The minor version number of the server ('30' in '8.30.UD1')
$Minor_Version  = 0;

# The release code of the server ('UD1' in '8.30.UD1')
$Release_Version  = 0;

# Status variables for this server
$Version          = "";
$Mode             = ""; 
$Up               = ""; 
$Memory           = "";
$Blocked          = "";

# Set in set_active_coserver
$Coserver         = 0;

# Parses the ../etc/onwebcfg file and builds the %Ifmxenv hash.
# Typical format looks like:
#
# INFORMIXSERVER xps_qa                   # Name must be unique in file,
#    INFORMIXDIR       /usr/informix      # this is a comment
#
#    # Blank lines are ok too
# END
#
# Multiple INFORMIXSERVER sections are OK.
#
# Procedure is to scan through file, discarding blank lines
# and comments. When INFORMIXSERVER is found, remember <name> in $env.
# and collect any lines like "INFORMIXDIR /usr/informix". Each of 
# these pairs are turned into "INFORMIXDIR=/usr/informix" and pushed
# onto the $vals variable. When END is found, the %Ifmxenv hash is
# updated to record $env => $vals (i.e., 
# "xps_qa" => "INFORMIXSERVER=xps_qa INFORMIXDIR=/usr/informix".
# The initial INFORMIXSERVER line gets turned into "INFORMIXSERVER=whatever"
# for environmental purposes.
#
# Note that any value that contains multiple words, even if 
# enclosed in quotes, is a syntax error:
#
#    FOO   "My multiword value"   # this is a syntax error
#
# And neither names nor values can contain '#' characters.
#
# This type of construction:
#
#    ONCONFIG    onconfig.$INFORMIXSERVER
#
# Is definitely OK.
#
# Pass the name of the file ("../etc/onwebcfg") as first (and only)
# argument. Any errors cause program termination via Whinge.
sub read_onwebcfg {
    my ($fname)    = @_; # name of file to open
    my $in_section = 0;  # True if we're in an ENVIRONMENT section
    my $line       = ""; # The text of the line
    my $count      = 0;  # Line number count
    my $env        = ""; # The name of the environment
    my $vals       = ""; # The line containing the values for this environment

    open(FILE, $fname) or whinge(sprintf($Cmd::CANT_OPEN, $fname, $!));

    while($line = <FILE>) {
	chomp($line);
	&cvt_in($line);
	&trim($line);  # leading and trailing whitespace trimmed

	$count++;
	
	# Discard blank lines & comments
	next if $line eq ""; 
	next if $line =~ m/^#/;  # cvt called.
	$line =~ s/\s*#.*$//;    # cvt called

	if ($in_section == 1) {
	    
	    # Here we are between INFORMIXSERVER and END
	    
	    if (uc($line) eq "END") {
		
		# Unless END has just arrived
		
		$in_section = 0;
		
		# Make sure we got some stuff in this section
		return sprintf($Cmd::EMPTY, $count, $env) if ($vals eq "");
		
		# If so, stuff the whole $vals line into the hash
		# Using $env as key
		&cvt_out($env, $vals);
		$Ifmxenv{$env} = $vals;

		#print qq($env => "$vals"\n);
		
		# Reset for next go around
		$env  = "";
		$line = "";
		$vals = "";
		
	    } elsif (uc($line) =~ m/^END/) {   # cvt called
		
		# Line starts with END but followed by extra tokens
		return sprintf($Cmd::EXTRA_END, $count);
		
	    } else {

		# It seems like a regular line

		# Split into name & val. val can have spaces.
		my ($name, $val) = split(" ", $line, 2);

		if ($name eq "") {        # No name; probably can't happen
		    return sprintf($Cmd::SYNTAX_ERROR, $count);
		} elsif ($val eq "") {    # No value. Name by itself.
		    return sprintf($Cmd::NOVALUE, $name, $count);
		} elsif ($name eq "INFORMIXSERVER") { # Unexpected start of new section
		    return sprintf($Cmd::MISSEND, $count);
		}
		
		# If we get here, it's a good looking name/value pair;
		# splice together with '=' and plop onto the end of $vals
		# so we can save it for later. We use the ASCII NUL
		# character (0x00) as a separator between values; presumably
		# no one will attempt to use \0 as a character inside
		# an environment variable value!
		
		# We used to use a space (0x20) here, but that became
		# a problem on NT when we had to deal with INFORMIXDIR
		# (and others) that could have a space in them.

		$vals = $vals . $name . '=' . $val . "\000";
	    }

	} else {
	    
	    # We are looking for 'INFORMIXSERVER' line

	    my ($keyword, $name, $stuff) = split(' ', $line); # cvt called
	    
	    if ($keyword eq "INFORMIXSERVER") {    # Got 'INFORMIXSERVER'...
		if (not defined($name)) {              # but no name!
		    return sprintf($Cmd::NONAME, $count);
		} elsif ($stuff ne "") {             # or else extra tokens
	 	    return sprintf($Cmd::TOOMANYENV, $count);
		} elsif (exists($Ifmxenv{$name})) {    # or else we've already seen this name
		    return sprintf($Cmd::DUPENV, $name, $count);
		} else {                               # or else... It's valid!
		    $in_section = 1;                   # Remember we're in section
		    $env = $name;                      # and remember its name 
		}
	    } else { 
		# Got a non-INFORMIXSERVER line here (comments and blanks already stripped out)
		return sprintf($Cmd::UNEXPECTED, $line, $count);
	    }
	}
    }

    # If the loop has ended, but $in_section is 1, 
    # that means premature EOF

    if ($in_section) {
	return sprintf($Cmd::PREMEOF, $env, $count);
    }

    # Or if the hash is empty, we didn't get 
    # anything useful

    if ((keys %Ifmxenv) == 0) {
	&whinge($NOENVS);
    }
    close FILE;
    return ""; # empty string means success. Weird, eh?
}

# This function retrieves Informix environment information
# from the 'onwebcfg' text file, and then sets up the correct
# environment based on the 'environment name' passed in
# as the first argument.
#
# As important side effects, it sets the module variables
# Dir, Env, Ifmxenv, and Saveenv.
#
# call as '&setifmxenv('prod');
#
sub setifmxenv()
{
    my ($env)  = @_;    
    my $line = "";

    # Very first thing: set the locale
    setlocale(LC_ALL, $Cmd::LOCALE);

    # Remember that this is our 'environment'
    $Env = $env;  

    # Read onwebcfg file, if not read already

    my $err = &read_onwebcfg($Cmd::ONWEBCFG) 
	unless defined($Ifmxenv{$env});

    return $err if $err ne "";

    # Next, using the 'env' name the user passed in as the key
    # in the hash, we'll get the RHS back out; then, we'll
    # split the RHS up on each whitespace character, then split
    # the results on the each '=', and then poke into the 
    # environment.
    
    # We also set the Dir variable, and we add $Dir/bin to the
    # path if it's not already there; likewise with LD_LIBRARY_PATH.

    # After this, command line programs that are spawned by the web
    # server will run with the correct environment.

    if (defined($env)) {
        my @vars    = {};
        my $var     = "";
        my $val     = "";
        my $name    = "";

        # Get RHS

        $line = $Ifmxenv{$env};

        # First set INFORMIXSERVER
	$ENV{'INFORMIXSERVER'} = $env;

        # Next we go through and restore anything
        # from Saveenv (thereby undoing any previous
        # environment fiddling we've been up to)
        # We also clean up Saveenv while we're at it.

        foreach $var (keys %Saveenv) {
            $ENV{$var} = $Saveenv{$var};
            delete $Saveenv{$var};
        }
	
        # Split on \0, then equals, and poke env
        # Make sure to keep a copy of any env
        # var we poke, so we can unpoke it later

        @vars = split("\000", $line); # i18n safe

	my $have_ifmxdir  = 0;
	my $have_onconfig = 0;

	foreach $var (@vars) {
	    $have_ifmxdir  = 1 if $var =~ m/^INFORMIXDIR/;
	    $have_onconfig = 1 if $var =~ m/^ONCONFIG/;
	}

	if ($have_onconfig == 0) {
	    if (&is_NT()) {
		push @vars, "ONCONFIG=onconfig.std";
	    } else {
		push @vars, "ONCONFIG=onconfig";
	    }
	}

	if ($have_ifmxdir == 0) {
	    if (&is_NT()) {
		; # what to do?
	    } else {
		push @vars, "INFORMIXDIR=/usr/informix";
	    }
	}

        for $var (@vars) {
            ($name, $val) = split("=", $var);   # i18n safe
            $Saveenv{$name} = $ENV{$name};      # save the old

	    # Watch out for a $val that contains a '$',
	    # as in onconfig.$INFORMIXSERVER

	    my $subs = "";

	    $val =~ m/\$(\w+)/;                 # cvt called
	    $subs = $1 if $1 ne "";

	    if ($subs eq "") {
		$val =~ m/\${(\w+)}/;               # cvt called
		$subs = $1 if $1 ne "";
	    }

	    if ($subs eq "") {
		$val =~ m/%(\w+)%/;               # cvt called
		$subs = $1 if $1 ne "";
	    }

	    # if $val contains a '$', then the word following '$'
	    # is now in $1. If that's not "", substitute in 
	    # real value from ENV
	    
	    if ($subs ne "") {     # cvt called
		my $fromenv = $ENV{$subs};
		if ($fromenv eq "") {
		    return sprintf($Cmd::NOT_SET, $subs, $name); 
		}
		$val =~ s/\$$subs/$fromenv/;
		$val =~ s/\${$subs}/$fromenv/;
		$val =~ s/%$subs%/$fromenv/;
	    }
            $ENV{$name} = $val;                 # and poke it in
        }
        
        # Set Dir

        $Dir = $ENV{'INFORMIXDIR'};
        
        &fixpaths($Dir);
    }
    return "";
}

# Run an onstat command. First arg, required,
# is the option. Second arg, optional, is
# the number of lines to skip. Returns
# reference to file handle that's reading
# from a pipe from that command, having already
# skipped the relevant number of lines.
# 
# On 8, this will run on whatever the 'active'
# coserver is ($Coserver)
#
# Example:
#
# $onstat = &onstat("-");
#
# $onstat = &onstat("-g ses", 5);
#
# If it turns out that we're skipping more than one line,
# and the second line is not blank, then we actually
# end up skipping one more line than the user asked for,
# because that means onstat spat out an extra line
# like "BLOCKED: LBU"
sub onstat {

    my ($opt, $skip) = @_;
    my $i            = 0;
    my $onstat       = "";
    my $line         = "";
    
    $skip = 0 unless defined $skip;
    $onstat = &run("onstat $opt");
    
    for ($i = 0; $i < $skip; $i++) {
        $line = <$onstat>;
	chomp $line;

	if ($i == 2 and $line ne "") {
	    $skip++;
	}
    }
    
    return $onstat;
}

# Run a command, maybe on another coserver. Pass the 
# command to run as the argument. Pass the stderr direction
# as an argument, and whether to run in the background.

sub _run {
    my ($cmd, $err, $bg) = @_;
    if ($Coserver < 2) {
        open(CMD, "$cmd 2>$err $bg |") or whinge(sprintf($Cmd::CANT_RUN, $!));
    } else {
        open(CMD, "xctl -d$ENV{'INFORMIXDIR'} -c $Coserver \' $cmd \' 2>$err $bg |")
             or whinge(sprintf($Cmd::CANT_RUN, $!));
        skip(\*CMD, 1);
    }
    return \*CMD;
}

sub run {
    my ($cmd) = @_;

    my $output = &_run($cmd, "&1");
    return $output;
}

# Sends stderr to $NULL_DEV.
sub run_no_err {
    my ($cmd) = @_;

    my $output = &_run($cmd, $NULL_DEV);
    return $output;
}

# kicks off the process and closes output to ensure that browser
# returns.

sub run_bg {
    my ($cmd) = @_;
    my ($bg) = "&";

    if (is_NT()) {
        $cmd = "start /B cmd /c @_";
        $bg = "";	
    }
    my $output = &_run($cmd, "&1", $bg);
    close($output);
    return $output;
}

# Skips the specified number of lines
# from the filehandle; (skip == read and discard)
# Call as skip(VMSTAT, 2);
sub skip() {
    my ($fh, $lines) = @_;
    my ($line, $i)   = ();
    
    for ($i = 0; $i < $lines; $i++) {
        $line = <$fh>;
    }
}

# Gets server status via onstat - and sets module variable
sub server_status {
    my $onstat  = "";
    my $line    = "";
    my $scratch = "";
    
    # We have to run onstat - and parse out the output
    $onstat = &onstat("-", 1);
    $line = <$onstat>;
    
    if (defined $line) {
        ($Version, $Mode, $Up, $Memory) = 
	    split("--", $line); #i18n safe
	&trim($Version, $Mode, $Up, $Memory);
	$scratch = <$onstat>;
	chomp $scratch;
	trim($scratch);
	$Blocked = $Blocked . $scratch;
    } else {
        $Mode = $OFFLINE_MODE;
        
        $onstat = &onstat("-V", 0);
        $Version = <$onstat>;
        
        # get rid of 'software serial number' part
        $Version =~ s/${SOFTWARE_SERIAL_NUMBER}.*$//; #i18n safe
        &trim($Version); 
    }
    
    # Set some important global variables; first the modes
    
    $In_Online      = 0;
    $In_Quiescent   = 0;
    $In_Offline     = 0;
    $In_Shutdown    = 0;
    $In_Microkernel = 0;
    $In_Transient   = 0;
    $In_ReadOnly    = 0;
    $Server_Up      = 0;

    if ($Mode =~ m/^$ONLINE_MODE/) {         
        $In_Online = 1;
        $Server_Up = 1;
    } elsif ($Mode =~ m/^$QUIESCENT_MODE/) {  
        $In_Quiescent = 1;
        $Server_Up = 1;
    } elsif ($Mode =~ m/^$SHUTDOWN_MODE/) {
        $In_Shutdown = 1;
        $Server_Up   = 1;
    } elsif ($Mode =~ m/$MICROKERNEL_MODE/) {
        $In_Microkernel = 1;
    } elsif ($Mode =~ m/$OFFLINE_MODE/) {
        $In_Offline = 1;
    } elsif ($Mode =~ m/$READONLY_MODE/) {
        $In_ReadOnly = 1;
    } else {
        $In_Transient = 1;
    }

    # then the version

    $scratch = $Version;
    $scratch =~ s/^.*$VERSION_STRING\s*//; # (i18n safe) get rid of everything up 'Version '

    # Split on '.'
    ($Major_Version, $Minor_Version, $Release_Version) =
        split('\.', $scratch);   # i18n safe
    &trim($Release_Version);
}

# Sets the active coserver (called from other
# modules)
sub set_active_coserver {
    ($Coserver) = @_;
}

# Retrieves the list of databases in the server.
sub get_databases() {
    my @databases = ();
    
    my $query = "select name, owner, is_logging, is_buff_log, is_ansi, is_nls from sysdatabases";

    # sysdatabases Schema was different in 8.21
    if ($Major_Version == 8 && $Minor_Version == 21) {
	$query = "select name, owner, is_unbuff_log, is_buff_log, is_ansi, is_nls from sysdatabases";
    }
    my $db = &sysmaster($query);

    if ($Major_Version != 9) {
        my $i = 0;
        my $j = 0;
        while (<$db>) {
            if ($i > 3) {
                chop;
                my $name = $_;
		if ($name =~ / error/i or $name =~ /error /i) {
		    whinge ($Cmd::NO_DATABASES);
		}
                if ($name ne "") {
                    $databases[$j] = $name;
                    $j++;
                }
            }
            $i++;
        }
        whinge ($Cmd::NO_DATABASES) unless $j != 0;
    } else {
        my $i = 0;
        my $j = 0;
	my @values = ();
        while (<$db>) {
	    next if ($_ eq "UI::NBSP");
            my ($col, $value) = split(" ",$_);
	    if ($col =~ /Error/ and $value =~ /in/) {
		whinge($Cmd::NO_DATABASES);
	    }
	    if ($col eq "is_nls") {
	        $values[$i] = $value;
	        $databases[$j++] = join(" ", @values);
	        $i = 0;
		@values = ();
	    } elsif (/^\s/ and /\S/) { # starts with blank, but is not all blanks
		if ($i > 0) {
		    $values[$i - 1] .= $col;
		}
	    } else {
		$values[$i] = $value;
		$i++;
	    }
        }
        whinge ($Cmd::NO_DATABASES) unless $j != 0;
    }
    return @databases;
}

# Gets the list of dbspaces
sub get_dbspaces() {
    my $onstat = &onstat("-d");
    my @dbspacerows = &extract($onstat, "number", "active");
    my @dbspaces = ();
    my $i = 0;
    for ($i = 0; $i < @dbspacerows; $i++) {
	&cvt_in($dbspacerows[$i]);
	my @dbspacedata = split(" ", $dbspacerows[$i]); # cvt called
	&cvt_out($dbspacerows[$i]);
	push(@dbspaces, $dbspacedata[$#dbspacedata]);
    }
    return @dbspaces;
}

# Get an onconfig variable--pass in the name
sub get_oncfgvar {
    my ($var) = @_;
    my $value = "";
    my $line  = "";

    my $onconfig = open(ONCONFIG, "$Dir/etc/$ENV{'ONCONFIG'}");
    
    while ($line = <ONCONFIG>) {
        my ($ovar, $oval, $comment) = split(" ", $line); # i18n safe
        if ($ovar eq $var) {
            $value = $oval;
        }
    }
    close(ONCONFIG);
    return $value;
}

# return the lines from fd that are between the start and end patterns.
# Pass in the fd, the start patterm and the end pattern.
sub extract {
    my ($fd, $start, $end) = @_;
    my @rows = ();
    my $extracting = 0;
    my $line = "";
    
    while ($line = <$fd>) {
	&cvt_in($line);
        if ($extracting) {
	    if (defined $end) {
		last if ($line =~ /$end/); # i18n safe
		&cvt_out($line);
		push(@rows, $line);
	    } else {
		if ($line ne "") {
		    &cvt_out($line);
		    push(@rows, $line);
		}
	    }
        }
        else {
            if ($line =~ /$start/) { # i18n safe
                $extracting = 1;
            }
        }
    }
    $_ = $line;
    return @rows;
}

# find all the rows that match the pattern in a particular column
# Pass in the list of rows, the column number, and the pattern
# to search for
sub match {
    my ($column, $pattern, @rows) = @_;
    my (@matchedrows) = ();
    my $i = 0;
    
    for ($i = 0; $i < @rows; $i++) {
	&cvt_in($rows[$i]);
        my @items = split(" ", $rows[$i]);     # cvt called
        if ($items[$column] =~ /$pattern/) {   # cvt called
	    &cvt_out($rows[$i]);
            push(@matchedrows, $rows[$i]);
        }
    }
    
    return @matchedrows;
}

# create a temp file for the script to avoid the command
# line truncation error, use the END facility to ensure that the
# file sticks around until the end of the process.

my @temp_scripts = ();

sub temp_script {
    my ($cmd) = @_;
    my $scriptname = "";
    my $tmpdir = "";
    my $temp_scr = 0;

    do { 
        $scriptname = tmpnam(); 
        if (&is_NT()) {
            $tmpdir = $ENV{TMP} || $ENV{TEMP};
            $scriptname = "$tmpdir$scriptname";
        }
    }
    until $temp_scr = IO::File->new($scriptname, O_RDWR|O_CREAT|O_EXCL);
	
    print $temp_scr $cmd;
    close $temp_scr;
    push(@temp_scripts, $scriptname);
    END { unlink(@temp_scripts) }
    return $scriptname;
}

# Runs an onutil command. Coserver is unimportant, for once. Anyway,
# pass in the command as first argument. Accepts an optional flag as 
# second argument, pass 1 to run onutil in Off-line mode.
# Returns reference  to filehandle.
sub onutil {
    my ($cmd, $off) = @_;
    
    my $script = &temp_script($cmd);

    my $INFORMIXSERVER = $ENV{'INFORMIXSERVER'};
    my $name = $Env;
    $name =~ s/\.\d+$//;
    
    $ENV{'INFORMIXSERVER'} = "$name.1";
    if ($off) {
	open(ONUTIL, "onutil -o $script |");     # in off-line mode
    } else {
    	open(ONUTIL, "onutil < $script |");
    }
    $ENV{'INFORMIXSERVER'} = $INFORMIXSERVER;

    return \*ONUTIL;
}

# Runs a SQL query. Always on coserver 1's node.
sub dbaccess {
    my ($query, $database) = @_;

    my $script = &temp_script($query);

    open(DBACCESS, "dbaccess $database < $script 2> $NULL_DEV |") or whinge(sprintf($Cmd::CANT_OPEN_DBACCESS, $!));
    return \*DBACCESS;
}

# Same as dbaccess, but passes stderr back, too.
sub dbaccess_with_stderr {
    my ($query, $database) = @_;

    my $script = &temp_script($query);

    open(DBACCESS, "dbaccess $database < $script 2>&1 |") or whinge(sprintf($Cmd::CANT_OPEN_DBACCESS, $!));
    return \*DBACCESS;
}

# dbaccess on sysmaster
sub sysmaster {
    my ($query) = @_;

    return dbaccess($query, "sysmaster");
}

# The input conversion hook, converts from the "input character encoding",
# which is whatever the Informix or OS utilities are producing
# their output in, to UTF8, if required. Currently this is a placeholder
# but if will be filled in later.
#
# "If required" means "if the input character encoding is multibyte
# and not already UTF8".
sub cvt_in {

    if ($Cmd::LOCALE =~ m/$Cmd::MBCS_LOCALES/) { # i18n safe
	# Convert each item in @_, (which are references),
	# from $Cmd::LOCALE to UTF8
    }
}

# The real output conversion hook--used by SQL
# directly.
sub core_cvt_out {

    if ($Cmd::LOCALE =~ m/$Cmd::MBCS_LOCALES/) { # i18n safe
	# Convert each item in @_, (which are references),
	# from UTF8 to $Cmd::LOCALE
    }
}

# The output conversion hook, which reverses whatever the input
# conversion hook did.
sub cvt_out {

    &core_cvt_out(@_);

    # Make any < and > chars safe
    my $thing;

    foreach $thing (@_) {
	$thing =~ s/</&lt;/g;
	$thing =~ s/>/&gt;/g;
    }
}

# Trims leading and trailing whitespace off of strings.
# Pass as many as you like
sub trim {

    for $str (@_) {
	$str =~ s/^[\s]+//; # i18n safe
	$str =~ s/[\s]+$//; # i18n safe
    }
}

# Return a list of coservers (in the form foo.1 foo.2 foo.3);
# works when server is off-line, too
sub get_coservers {

    my @nums     = ();
    my $server   = get_oncfgvar("DBSERVERNAME");
    my $onconfig = open(ONCONFIG, "$Dir/etc/$ENV{'ONCONFIG'}");
    
    while ($line = <ONCONFIG>) {
        my ($ovar, $oval, $comment) = split(" ", $line); # i18n safe
        if ($ovar eq "COSERVER") {
	    push @nums, "$server.$oval";
	}
    }
    close(ONCONFIG);
    return @nums;
}

# Just like whinge, but prints out some extra "</TABLE>"s in hopes
# of getting Netscape to display us. (Netscape seems not to print
# anything if a table isn't ended, and if we die in the middle
# of printing out a table, an error message can get lost unless you
# view source).
sub whinge {
    
    print "</TABLE></TABLE></TABLE></TABLE></TABLE>";
    croak @_;
}

# This function returns a string representing
# the number of sessions.
sub num_sessions {

    my $onstat = &onstat("-g ses", 5);

    my $count = 0;

    while (<$onstat>) {
	chomp;
	next if $_ eq "";
	$count++;
    }

    return $count;
}

#
# Works like unix tail utility
#
sub tail {
    my ($file, $num) = @_;

    open FILE, $file or whinge sprintf "open: %s: %s", $file, $!;
    
    my @lines = <FILE>; # this could get big

    my $stop  = $#lines + 1;
    my $start = ($#lines - $num) + 1;
    my $i;

    $start = 0 if $start < 0;

    my @ret = ();

    for ($i = $start; $i < $stop; $i++) {
	push @ret, $lines[$i];
    }
    return @ret;
}

1;

__END__

=head1 NAME

Cmd - Command Utility Module

=head1 INTRODUCTION

Cmd makes it easier to call Informix command line programs such as
onstat. It is also responsible for establishing the proper environment
for running those commands.

Cmd does not deal with operating system specific commands; see OSCmd
for that.

=head1 DESCRIPTION

=head2 EXTERNAL FILES

=over 4

=item B<onwebcfg>

Cmd reads the 'onwebcfg' file, in the HTTP server's root document
directory (assumed to be '../etc/onwebcfg' from Cmd's point of
view). This text file contains environment variable settings for each
Informix instance managed by this onweb server.

In the file, each "environment" (i.e., server instance) is represented
by multiline section. The section begins with an INFORMIXSERVER line
(with the name of the environment); it ends with an END line. In
between come variable names and values to be placed in the environment
for this server. Blank lines and comments beginning with # are
ignored. 


 INFORMIXSERVER     xps_qa
    INFORMIXIDIR       /usr/informix     # this is a comment
 
    # Blank lines are ok too

 END

Multiple INFORMIXSERVER sections are fine, and values of the form

    ONCONFIG          onconfig.$INFORMIXSERVER 

Are OK. But just as you would in a shell script, make sure
the variable is set on a line before another variable refers
to it.

=back

=head2 CONSTANTS

=over 4

=item B<LOCALE>

This constant (actually in the msg::Cmd module, where customizable
strings are) identifies the Perl locale.

=back

=head2 MODULE VARIABLES

=over 4

=item B<%Ifmxenv>

Hash of environment info from etc/onwebcfg

=item B<%Saveenv>

Whenever C<setifmxenv> modifies an environment variable, it saves a
copy of the previous value, so it can be restored later. C<%Saveenv>
is a hash of the previous values by the variable name.

=item B<$Env>

The name of our 'environment'; key into %IFMXENV

=item B<$Dir>

The value of $INFORMIXDIR in this environment

=item B<$In_Online>

Whether or not the server is in on-line mode. This is the only mode in
which new SQL connections can be made.

=item B<$In_Quiescent>

Whether or not the server is in quiescent mode. Commands like onstat
are still ok to run.

=item B<$Server_Up>

Whether or not the server is up enough for onstat to run; true if the
server is on-line, quiescent, or shutting down.

=item B<$In_Offline>

Whether or not the server is in off-line mode. The only command that
can be run against an off-line server is 'oninit'.

=item B<$In_Microkernel>

Whether or not the server is in microkernel mode. The only thing that
can be done to a server in microkernel mode is to make it
off-line. This is XPS specific, and used during the cold restore
process.

=item B<$In_Shutdown>

Whether or not the server is in shutting down mode. A server is
"shutting down" after a DBA requests a "graceful" transition to
quiescent mode. The server is effectively on-line except that new SQL
connections are not allowed, and once the last user session exits, the
server will become quiescent.

=item B<$In_Transient>

Whether or not the server is in a transient mode like "initialization"
or "fast recovery". If so, it is not in a stable state, but soon will
be.

=item B<$Major_Version>

The major version number of the server ('8' in '8.30.UD1')

=item B<$Minor_Version>

The minor version number of the server ('30' in '8.30.UD1')

=item B<$Release_Version>

The release code of the server ('UD1 in '8.30.UD1')

=item B<$Version>

The version string from 'onstat -'

=item B<$Mode>

The mode string from 'onstat -'

=item B<$Up>

The uptime string from 'onstat -'

=item B<$Memory>

The memory string from 'onstat -'

=item B<$Blocked>

The 'blocked' string from 'onstat -' (not always present)

=item B<$Coserver>

The current coserver number. XPS specific.

=back

=head2 SUBROUTINES

=over 4

=item B<read_onwebcfg>

Parses the ../etc/onwebcfg file and builds the %Ifmxenv hash.
Typical format looks like:

INFORMIXSERVER     xps_qa
   INFORMIXIDIR       /usr/informix     # this is a comment
   ONCONFIG           onconfig.$INFORMIXSERVER

    # Blank lines are ok too
END

Multiple INFORMIXSERVER sections are OK.

Procedure is to scan through file, discarding blank lines
and comments. When INFORMIXSERVER <name> is found, remember <name> in $env.
and collect any lines like "INFORMIXDIR /usr/informix". Each of 
these pairs are turned into "INFORMIXDIR=/usr/informix" and pushed
onto the $vals variable. When END is found, the %Ifmxenv hash is
updated to record $env => $vals (i.e., 
"xps_qa" => "INFORMIXSERVER=xps_qa INFORMIXDIR=/usr/informix"

Note that any value that contains multiple words, even if 
enclosed in quotes, is a syntax error:

   FOO   "My multiword value"   # this is a syntax error

And neither names nor values can contain '#' characters.

This type of construction:

   ONCONFIG    onconfig.$INFORMIXSERVER

Is definitely OK.

Pass the name of the file ("../etc/onwebcfg") as first (and only)
argument. Any errors cause program termination via Whinge.

=item B<setifmxenv>

Establishes the environment so that command line programs can
run. Takes one argument, the name of the environment. This name is a
key into the C<%Ifmxenv> hash, and ultimately is drawn from the
C<onwebcfg> file. This function will initialize the hash from the file
if necessary. When switching to an environment, any values that are to
be modified are saved first. If any old values have been saved, they
are restored before being modified.

=item B<onstat>

Runs onstat. The first argument, which is required, is the option to
pass to onstat; the second, which is optional, is the number of lines
of output to skip before returning (usually used to get past the
standard onstat banner). This function returns a reference to a
filehandle which has munched the specified number of lines.

On XPS, onstat is run on the current coserver.

Example: C<&onstat("-g", 5);>.

If it turns out that we're skipping more than one line, and the second
line is not blank, then we actually end up skipping one more line than
the user asked for, because that means onstat spat out an extra line
like "BLOCKED: LBU"

=item B<run>

Runs a command. Pass the command itself (along with any arguments) as
the first parameter. On XPS, the command will run on the current
coserver.

Example: C<&run("ls | wc -l");>

=item B<run_bg>

Runs a command in the background. This behaves in the same manner
as 'run' except that it is detached from the parent process and
the output is closed. Therefore no output is displayed in the
browser. This allows long running processes such as backup and
restore jobs to be started from the browser.

=item B<skip>

Skips the specified number of lines from the filehandle which is
passed as the first argument ('skip' means 'read and discard'). The
number of lines to skip is the second argument.

Example: C<&skip(VMSTAT, 2);>.

=item B<server_status>

Sets the basic server status module variables. This function first
calls C<&onstat("-", 1)>. If the next line can be read, the module
variables are set. If not, the server must be offline, so the C<$Mode>
is set to offline and C<$Version> is set to the version number from
C<&onstat("-V");>.

=item B<set_active_coserver>

Sets the current coserver, which affects where subsequent commands are
run. Pass the coserver id as first argument.

=item B<get_databases>

A convenience function to return the list of databases in the current
instance.

=item B<get_dbspaces>

A convenience function to return the list of dbspaces in the current
instance.

=item B<get_oncfgvar>

Returns the value of the onconfig parameter named by the first
argument, by reading from C<$Dir/etc/$ENV{'ONCONFIG'}>.

=item B<extract>

Returns the lines between a start and end pattern. Pass in a
filehandle, a start pattern, and an end pattern. This function reads
from the filehandle and discards lines until it reads a line which
matches the start expression. Then, it reads lines and saves them
until it reads a line matching the end pattern or, if no end pattern
is specified, until the end of the output. The saved lines are
returned. 

The lines containing the start pattern and end pattern are not saved. 

=item B<match>

Finds all rows that match the pattern in a particular column. Pass in
the list of rows, the column number, and the pattern. This function
iterates through the rows, saving any row that matches the expression
in the specified column. The saved rows are returned.

Each row is split into columns on " ".

=item B<cvt_in>

The input conversion hook, converts from the "input character encoding",
which is whatever the Informix or OS utilities are producing
their output in, to UTF8, if required. Currently this is a placeholder
but if will be filled in later.

"If required" means "if the input character encoding is multibyte
and not already UTF8".

=item B<cvt_out>

The output conversion hook, which reverses whatever the input
conversion hook did.

=item B<trim>

Trims leading and trailing whitespace off of strings.
Pass as many as you like

=item B<get_coservers>

Return a list of coservers (in the form foo.1 foo.2 foo.3); works when
server is off-line, too

=item B<run_no_err>

Run a command, maybe on another coserver. Pass the 
command to run as the argument. Sends stderr to $NULL_DEV.

=item B<dbaccess>

Runs a dbaccess query. Always on coserver 1's node. Pass in
query text and database name:

&dbaccess("select * from foo", "dbfoo");

=item B<dbaccess_with_stderr>

Just like &dbaccess, but doesn't send stderr to $NULL_DEV

=item B<sysmaster>

Just like dbaccess, but always on sysmaster.
			       
=item B<whinge>

Just like croak, but prints out some extra "</TABLE>"s in hopes
of getting Netscape to display us. (Netscape seems not to print
anything if a table isn't ended, and if we die in the middle
of printing out a table, an error message can get lost unless you
view source).

=item B<num_sessions>

This simply returns the current number of sessions.

=item B<tail>

Works like unix tail utility

=back

=cut


