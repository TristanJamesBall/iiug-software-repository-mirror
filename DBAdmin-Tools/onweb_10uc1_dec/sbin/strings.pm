#
#                          INFORMIX SOFTWARE, INC.
#
#                             PROPRIETARY DATA
#
#       THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF
#       INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
#       CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR
#       DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT
#       SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
#
#       THIS MATERIAL IS ALSO COPYRIGHTED AS AN UNPUBLISHED WORK UNDER
#       SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE.
#       UNAUTHORIZED USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW.

# Strings file for onweb phase 2 installation.

package strings;

$BANNER             = "This is the Informix onweb install program.\n\n\n";
$EMAIL_PROMPT 	    = "E-mail address";
$NOARG 		    = "Usage: configure <instdir>\n";
$CANT_OPEN_READ     = "Unable to open %s for read access: %s.\n";
$CANT_OPEN_WRITE    = "Unable to open %s for write access: %s.\n";
$MODIFYING_CONF     = "Modifying configuration files...   ";
$MODIFYING_ACCESS   = "Modifying access files...   ";
$DONE 		    = "done\n";
$CANT_OPEN_ACCESS   = "Unable to open %s for write access: %s\n";
$CONTROL_PROG 	    = "Generating control program...   ";
$SAVE_CONFIG_FILE   = "Preserving existing onwebcfg file...   ";
$GEN_CONFIG_FILE    = "Generating onwebcfg file...   ";
$ENV_PROG 	    = "Generating environment setting program...   ";
$CANT_OPEN_CTL 	    = "Unable to open %s for write access: %s\n";
$PORT_PROMPT 	    = "Port number: ";
$USER_PROMPT 	    = "Username";
$HOSTNAME_PROMPT    = "Hostname";
$CANT_RENAME        = "Unable to rename %s to %s: %s\n";
$MANIFEST           = "Checking manifest...   ";
$PERMS              = "Unable to change mode for file %s to %s\n";
$CHOWN              = "Unable to change owner, group for file %s to informix, informix\n";
$NOT_FOUND          = "Unable to find file %s\n";
$UID                = "Unable to determine Informix user id: %s\n";
$GID                = "Unable to determine Informix group id: %s\n";
$AUTO_PROMPT        = "Start onweb server";
$NO                 = "no";
$LONG_YES           = "yes";  # We tell the user this is "yes"
$SHORT_YES          = "[Yy]"; # But we accept anything matching this expression
$IS_SERVICE         = "Port %s is used by the %s service.\n";
$NO_HOST            = "No such host: %s";
$NO_ADDR            = "No address";
$NO_PROTO           = "No such protocol: %s";
$NO_SOCK            = "Unable to create socket: %s";
$IN_USE             = "Port %s is in use.\n";
$ACCEPT_PORT	    =  "Do you still want to use this port?";
$IS_RESERVED        = "Port %s is reserved by the %s service.\n";
$IS_RESERVED_USED   = "Port %s is reserved and in use by the %s service.\n";
$USERNAME	    = "Username: %s\n";
$PORT_INTRO 	    = <<EOF;

First, onweb needs to know what port number the onweb server should
use. This port number must be not already be in use on this machine, and
should be above 1024 and below 16384. A list of port numbers that are
probably in use is available from /etc/services, but this list may not
be complete for your installation.

EOF

$PASSWORD_INTRO     = <<EOF;

Next, you will need to enter the HTTP password for user informix. You
will have to enter it twice. The username and password are stored in
<installation-directory>/httpd/etc/passwd.

When users access onweb via their browsers, the browser will prompt
them to enter a username and password. The user should login as
"informix" and the password as supplied below. The HTTP password you
choose does not have to be the same as the system password for user
informix. However, anyone who can access onweb with this name and
password will be able to do anything that user informix can do from
the command line.

EOF

$HOSTNAME_INTRO     = <<EOF;

Next, onweb needs to know the correct name of this
machine. If the value that appears in [square brackets]
is correct, just hit the ENTER key to use it.

EOF

$EMAIL_INTRO 	    = <<EOF;

Next, onweb needs an e-mail address for
certain problem reports. Informix recommends
you create an alias "onweb-admin" for this
purpose.

EOF

$ENV_PROG_TXT_1	    = <<'EOF';
# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

EOF

$ENV_PROG_TXT_2     = <<'EOF';
use strict;
use Cmd;

my $olddir = `pwd`;
chomp $olddir;

EOF

$ENV_PROG_TXT_3     = <<'EOF';

# This undoes the fatalsToBrowser that Cmd does by default
$CGI::Carp::WRAP--;

die "usage: onwebenv env-name" if $#ARGV < 0;

my $env = shift;

&Cmd::setifmxenv($env);

chdir($olddir);

my $cmd = "";

if ($#ARGV == -1) {
    my @ary = getpwuid($<);
    $cmd  = $ary[$#ary];

    print "use 'exit' to leave this shell ($env, $ary[0], $cmd)\n";
    exec $cmd;
} else {
    exec @ARGV;
}

EOF

$ALL_DONE           = <<EOF;

----------------------------------------------------------------------

INFORMIX-onweb is now installed. To start the onweb server, become
informix (or root) and run the command 

    %s/sbin/onwebctl start

Or by answering %s to the question below. You can finish configuration
by using your web browser to access the URL:

  http://%s:%s/

Login with the username and password you provided earlier.

----------------------------------------------------------------------

EOF


1;
