# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::mode;

$mode::CHANGE_MODE   	      = "Change Mode To";
$mode::CHANGING_MODE 	      = "The server is changing mode (command returned %s).";
$mode::ERROR_CHANGING_MODE    = "There was an error while changing mode (%s)";
$mode::IN_MODE       	      = "The server is in %s mode.";
$mode::IN_TRANSIENT_MODE      = "The server is in a transient mode. Please wait. %s";
$mode::MICROKERNEL   	      = "Microkernel";
$mode::MODE          	      = "Mode";
$mode::MODE_TITLE    	      = "Mode";
$mode::OFFLINE       	      = "Off-Line";
$mode::ONLINE        	      = "On-Line";
$mode::QUIESCENT     	      = "Quiescent";
$mode::QUIESCENT_GR  	      = "Quiescent (Graceful)";
$mode::QUIESCENT_IM  	      = "Quiescent (Immediate)";
$mode::STATUS        	      = "Status";
$mode::ONLINE_INIT            = "On-Line (Initialize Disks)";
$mode::QUIES_INIT             = "Quiescent (Initialize Disks)";
$mode::ONLINE_NOTEMP          = "On-Line (Don't reclaim temp tables)";
$mode::QUIES_NOTEMP           = "Quiescent (Don't reclaim temp tables)";
$mode::CANT_OPEN              = "Unable to open file: %s: %s";

$mode::NT723_WARNING = <<EOD; 
Warning: ONWeb will execute the command 'NET START "INFORMIX-OnLine
Dynamic Server"'.  This will execute oninit with any startup
parameters you have specified in the Services Control Panel for this
service. These startup parameters may initialize server disk storage
or leave the server in Quiescent mode.
EOD

$mode::CONFIRM_FORCEFUL       = <<EOD;
Are you sure you want to put the server immediately into quiescent mode?
This will terminate any user sessions.
EOD

$mode::CONFIRM_OFFLINE        = <<EOD;
Are you sure you want to put the server immediately into off-line mode?
This will terminate any user sessions.
EOD

$mode::CONFIRM_INIT           = <<EOD;
Are you sure you want to initialize disk storage for this instance?
This will destroy any data that may have been stored in the database.
EOD

$mode::ONLINE_DESC   	      = <<EOD;
On-Line mode allows users full access to their databases.
EOD

$mode::OFFLINE_DESC  	      = <<EOD;
Off-Line mode indicates that no IDS processes are running and the server is unavailable.
EOD

$mode::MICROKERNEL_DESC       = <<EOD;
Microkernel mode is a special AD/XP mode that allows onbar to perform cold restores.
EOD

1;
