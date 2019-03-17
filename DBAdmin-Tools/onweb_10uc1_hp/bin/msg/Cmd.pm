# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;

package msg::Cmd;

# Some strings in this file match on* output; therefore, those
# strings MUST be in a charset that is compatible with this onstat's
# output; if needed, a variable like CLIENT_LOCALE or SERVER_LOCALE
# may need to be specified in the 'onwebcfg' file so that the on*
# command will produce output in the expected charset. This charset
# should be compatible with the browser charset, so that the output
# of e.g. dbaccess can be sent straight to the browser without
# interpretation.

# Other strings in this file match OS command output. The same local
# issues apply here, except that OS commands don't pay attention
# to Informix environment variables and GLS locales; however Perl
# can handle POSIX locales, so there may need to be some LC_ or NLS_
# type environment variable set in the 'onwebcfg' file so that
# OS commands produce output in the expected charset.

# A few strings here are platform dependent.

# The Perl locale -- this identifier must match a supported
# locale (on Solaris, try locale -a) for the machine in question.
# The overall default locale is "C", which amounts to US English
# and so forth. This locale specification has to be compatible with
# the GLS locales, and the charset id in the UI strings module.

$Cmd::LOCALE  = "C";

# List of locales that must be converted to UTF8 for regexes to work.

$Cmd::MBCS_LOCALES = "";

### Generic strings

# Path to the 'onwebcfg' file
$Cmd::ONWEBCFG = "../etc/onwebcfg";


### Platform dependent strings

### Informix strings

# These are the strings that onstat reports as modes

$Cmd::ONLINE_MODE       = 'On-Line';
$Cmd::QUIESCENT_MODE    = 'Quiescent';
$Cmd::OFFLINE_MODE      = 'Off-Line';
$Cmd::SHUTDOWN_MODE     = 'Shutting Down';
$Cmd::MICROKERNEL_MODE  = 'Micro Kernel';
$Cmd::READONLY_MODE     = 'Read-Only';	  #to set data replication type in HDR

# The word 'Version' in onstat - output
$Cmd::VERSION_STRING    = 'Version';

### These are user-visible error message
# Error messages; note that $! is sprintfd into the %s location

# In this case the first %s is path to file, second %s is $!
$Cmd::CANT_OPEN_ONWEBCFG = "Unable to open the file %s: %s";
$Cmd::CANT_RUN_COMMAND   = "Unable to run command: %s";
$Cmd::CANT_OPEN_DBACCESS = "Error running dbaccess: %s";

# Serial number part of onstat -V output
$Cmd::SOFTWARE_SERIAL_NUMBER = "Software Serial Number";

$Cmd::CANT_OPEN    = "open '%s' failed: %s";
$Cmd::EMPTY        = "Found END on line %s but section '%s' is empty\n";
$Cmd::EXTRA_END    = "END should be on line by itself on line %s\n";
$Cmd::SYNTAX_ERROR = "General syntax error on line %s\n";
$Cmd::NOVALUE      = "Variable '%s' has no value on line %s\n";
$Cmd::TOOMANY      = "Value must be a single word on line %s\n";
$Cmd::MISSEND      = "Found INFORMIXSERVER but missing END on line %s\n";
$Cmd::NONAME       = "No name for INFORMIXSERVER at line %s\n";
$Cmd::TOOMANYENV   = "Name for INFORMIXSERVER must be single word at line %s\n";
$Cmd::DUPENV       = "Duplicate definition of INFORMIXSERVER '%s' at line %s\n";
$Cmd::UNEXPECTED   = "Unexpected line '%s' found at %s; maybe missing INFORMIXSERVER?\n";
$Cmd::PREMEOF      = "End of file while still in section for '%s' at line %s\n";
$Cmd::NOENVS       = "The file defined no servers\n";
$Cmd::NO_DATABASES = "Unable to retrieve information about databases. If the server is on-line, then the sqlhosts file may be damaged, or perhaps sysmaster didn't build or is still building.";
$Cmd::NOT_SET      = "Reference to empty environment variable %s in definition of %s";

1;

