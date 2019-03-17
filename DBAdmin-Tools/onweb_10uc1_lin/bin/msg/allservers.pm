# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::allservers;

$allservers::TITLE            = "Informix Servers on %s";
$allservers::SERVERS          = "Servers";
$allservers::NO_SERVERS       = "Unable to find any servers on this machine.";
$allservers::SERVER           = "Server";
$allservers::MODE             = "Mode";
$allservers::UP               = "Up Time";
$allservers::MEM              = "Memory";
$allservers::VERSION          = "Version";
$allservers::CLICK_ON_SERVER  = "Click on a server's name to manage it";
$allservers::CANT_OPEN_FILE   = "Can't open file %s: %s";
$allservers::NO_BACKUP        = "Unable to make backup copy of file: %s";
$allservers::EDIT             = "Configure...";
$allservers::NO_VERSION       = "Unable to obtain version number. Click Configure... to check for incorrect values.";
$allservers::NO_ONCONFIG      = "Unable to open onconfig file %s: %s";
$allservers::NO_NODE          = "Unable to determine node of coserver 1.";
$allservers::BAD_NODE         = "Informix-onweb must be installed on the same node as coserver 1. Try setting the NODE parameter in the onconfig file to be exactly the same as the value returned by 'hostname' or 'uname'.";

