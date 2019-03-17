# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

package OSCmd;
use Config;
use Exporter ();
@ISA = qw(Exporter);

@EXPORT = qw(&fixpaths &is_NT &cpu_usage &hostname &proc_info &remove_trail_slash &fix_slashes $NULL_DEV);

# The version of this module
$VERSION  = 1.00;

# Remember the previous path so we can restore it
$SavePath = "";

# Remember the previous libpath so we can restore it
$SaveLibPath = "";

# Set the variable to specify where output garbage should go
if (&is_NT()) {
    # The webserver is on NT
    $NULL_DEV   = "NUL:";
} else {
    $NULL_DEV   = "/dev/null";
}

# Fix path and libpath. Pass in INFORMIXDIR as first arg.
sub fixpaths {
    my ($dir) = @_;
    my $libpath = "";
    my $path = "";
    my $libpath = "";

    $libpath = "LD_LIBRARY_PATH"; # set libpath default value

    $libpath = "LD_LIBRARY_PATH" if $Config{'archname'} =~ m/solaris/;
    $libpath = "LIBPATH"         if $Config{'archname'} =~ m/aix/;
    $libpath = "SHLIBPATH"       if $Config{'archname'} =~ m/PA-RISC/;
	
    # Restore old path, libpath if they have been set before

    $ENV{'PATH'} = $SavePath 
        unless $SavePath eq "";

    $ENV{$libpath} = $SaveLibPath 
        unless $SaveLibPath eq "";

    # Save the paths for next time

    $SavePath    = $ENV{'PATH'};
    $SaveLibPath = $ENV{$libpath};

    # Add to the paths
    
    if (&is_NT()) {
        # The webserver is on NT so adjust variables for NT
        $ENV{'PATH'}   = "$dir\\bin;$dir\\lib;$dir\\lib\\esql;$ENV{'PATH'}";
    } else {
        $ENV{'PATH'}   = "$dir/bin:$ENV{'PATH'}";
        $ENV{$libpath} = "$dir/lib:$ENV{$libpath}";
        $ENV{$libpath} = "$dir/lib/esql:$ENV{$libpath}";
    }
}

# This function returns a 0/1 depending upon if
# the OS is Windows NT or not.  A 0 is returned if the
# OS is not NT.
sub is_NT {
    
    if ($Config{'osname'} =~ m/Windows_NT/ || $Config{'osname'} =~ m/MSWin32/) {
        return 1;
    } else {
        return 0;
    }
}

# This function removes any trailing slash in the input string.
# An attempt is made to remove both types of slashes.
sub remove_trail_slash {

    my ($path) = @_;
    $path =~ s!\\$!!;
    $path =~ s!/$!!;

    return $path;
}

# This function converts one type of slash to the other
# depending on the platform.
sub fix_slashes {

    my ($path) = @_;
    if (&is_NT ()) {
        $path =~ s!/!\\!g;
    } else {
        $path =~ s!\\!/!g;
    }

    return $path;
}

# This function returns a string representing
# the CPU usage, using vmstat, which must be in the path
sub cpu_usage {
    my $line = "";
    my @ary  = ();
    my $cpu  = 0;
    my $vmstat = "";
    
    $vmstat = &Cmd::run("vmstat");
    
    if ($Config{'archname'} =~ m/aix/) {
	&Cmd::skip($vmstat, 3);
    } elsif ($Config{'archname'} =~ m/dec/i) { # archname is 'alpha-dec_osf'
        &Cmd::skip($vmstat, 3);
    } else {
	&Cmd::skip($vmstat, 2);
    }

    $line = <$vmstat>;
    &Cmd::cvt_in($line);
    @ary = split(' ', $line); # cvt called
    &Cmd::cvt_out($line);
    close($vmstat);
 
    my $idle_index = $#ary;

    if ($Config{'archname'} =~ m/aix/) {
	$idle_index = $#ary - 1;
    } elsif ($Config{'archname'} =~ m/rm600/i) {
	$idle_index = $#ary - 1;
    }

    $cpu = 100 - $ary[$idle_index];
    $cpu = sprintf("%.2f", $cpu);
    
    return $cpu;
}

# Returns the hostname on a Unix system using 'hostname'
sub hostname {
    my $name = `hostname`;
    chomp $name;
    return $name;
}

# Gets information about a process given pid as first argument.
# The returned row contains 
#
# UID PID STIME TTY TIME CMD
#
# All of which is available on NT, too.
sub proc_info {
    my ($pid)  = @_;
    my $line    = "";

    open(PS, "ps -fp $pid |"); # caller must handle empty return 
    $line = <PS>;
    $line = <PS>;
    &Cmd::cvt_in($line);
    chomp $line;
    
    return "" if $line eq "";

    my $stime = "";
    my $time = "";
    my $cmd = "";
    my $tty = "";
    my $mon = "";
    my $day = "";

    # take care of space in the START TIME column (eg. Jun 10)
    my @ary = split(" ", $line, 5); # cvt called
    if ($ary[4] =~ /[A-Z][a-z]{2}\s[0-9]{2}/) {
	($mon, $day, $tty, $time, $cmd) = split(" ", $ary[4]);
	$stime = "$mon $day";

    } else {
	($stime, $tty, $time, $cmd) = split(" ", $ary[4]);
    }
 
    &Cmd::cvt_out(@ary, $stime, $tty, $time, $cmd);
    return "$ary[0] $ary[1] $stime $tty $time $cmd";
}

1;

__END__

=head1 NAME

OSCmd - Operating System Specific Command Utility Module

=head1 INTRODUCTION

OSCmd contains utility functions that make it easier to execute
operating system commands. The implementation of OSCmd is OS-specific
and will require porting, especially between Unix and NT. There should
be only minor differences between different versions of Unix.

In theory everything in this module could be part of the Cmd
module. These functions are placed here to simplify the porting
process and isolate platform dependencies.

=head1 DESCRIPTION

=head2 MODULE VARIABLES

=over 4

=item B<$SavePath>

Holds the previous value of the PATH environment variable. Maintained
by C<fixpaths>.

=item B<$SaveLibPath>

Holds the previous value of the library path environment
variable. Maintained by C<fixpaths>.

=back

=head2 SUBROUTINES

=over 4

=item B<fixpaths>

This function is helper for the general environment setting function,
C<setifmxenv()>. While most environment variables (such as
C<INFORMIXDIR>) can simply be set, others, like C<PATH>,
have some content that must be preserved.

The basic function of B<fixpaths> is to prepend
C<$INFORMIXDIR/bin> to C<PATH>, as well as prepending
C<$INFORMIXDIR/lib> to the shared library path variable (e.g.
C<LD_LIBRARY_PATH> on Solaris or C<LIBPATH> on AIX).

On NT, there is no separate shared library path variable, so both
directories (maybe) are prepended to C<PATH>.

The values of PATH and the library path are preserved, so that they
can be restablished if the CGI program needs to change the
environment. This will prevent the environment variables from growing
infinitely long.

=item B<is_NT>

This function returns a 0/1 depending upon if
the OS is Windows NT or not.  A 0 is returned if the
OS is not NT.

=item B<remove_trail_slash>

This function removes any trailing slash in the input string.
An attempt is made to remove both types of slashes.

=item B<fix_slashes>

This function converts one type of slash to the other
depending on the platform.

=item B<cpu_usage>

This function returns the CPU usage as a percentage. The Unix
implementation calls C<vmstat> and subtracts the value in the
rightmost column of the third line (the CPU idle percentage) from 100,
to compute the CPU "busy percentage".

=item B<hostname>

This simply returns the hostname of the computer.

=item B<proc_info>

Gets information about a process given pid as first argument.
The returned row contains 

UID PID STIME TTY TIME CMD

All of which is available on NT, too.

=item B<NULL_DEV>

This is the name of the null device on the platform.

=back

=cut
