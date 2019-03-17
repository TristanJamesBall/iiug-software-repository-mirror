# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::log;

# This becomes the "PAGE" part of the title, for the summary page
$log::TITLE    = "Logs";

$log::PHY_LOG_SECTION  = "Physical Log";

$log::LOG_LOG_SECTION  = "Logical Log";

$log::LOG_FILES_SECTION = "Logical Log Files";

$log::ADD_BUTTON = "Add Log File...";

$log::SWITCH_BUTTON = "Advance Log File";

$log::FORCE_BUTTON = "Force Checkpoint";
$log::FORCE_STATUS = "Forcing Checkpoint";

$log::MOVE_BUTTON = "Move Physical Log...";

$log::CHECK_BUTTON = "Check Physical Log";

$log::BACKUP_BUTTON = "Backup Logs";
$log::BACKUP_LOGS_MSG = "Backing up logs";

$log::RESTORE_BUTTON = "Restore Logs";
$log::RESTORE_LOGS_MSG = "Restoring logs";

$log::BUFFER = "Buffer";

$log::PAGEIO = "Pages/Write";

$log::BUFSIZE = "Buffer Size (Pages)";

$log::BUFUSED = "Buffer Used (Pages)";

$log::NUMPAGES = "Pages Written";

$log::NUMWRITES = "Writes";

$log::PHYBEGIN = "Begin";
$log::PHYSIZE = "Size";
$log::POSITION = "Position";
$log::PHYUSED = "Used";
$log::PCTUSED = "Used";
$log::NUMRECS = "Records Written";
$log::RECSPAGES = "Records/Page";

$log::LOG_SUBSYSTEM_SECTION = "Subsystem Usage";

$log::SUBSYSTEM = "Subsystem";
$log::NUMRECS = "Number of Records";
$log::SPACE_USED = "Log space used";
$log::NO_SUBSYSTEMS = "No subsystems";

$log::WAITING_BUFFERS = "Waiting buffers";

$log::NUMBER = "Number";
$log::UNIQID = "Uniq ID";
$log::STATUS = "Status";
$log::BACKUP = "Backed Up";
$log::SPECIAL = "Special";
$log::CURRENT = "(Current)";
$log::FREE = "Free";
$log::ADDED = "New, Inactive";
$log::INUSE = "Used";
$log::CHECKPOINT = "Last Checkpoint";
$log::BEGIN = "Begin";
$log::ADDRESS = "Address";
$log::USED = "Used";
$log::USEDPCT = "%Used";
$log::ADD_LOG = "Add Log File";
$log::DBSPACE = "Dbspace";
$log::SIZE = "Size";
$log::YES = "Yes";

$log::SWITCH_MSG = "Advanced log file.";
$log::FORCE_MSG = "Forced checkpoint.";

$log::MOVE_LOG = "Move Physical Log";

$log::LOG_DETAILS = "Log File Details";
$log::DROP_BUTTON = "Drop Log File %d";
$log::START_DBSPACE_TAG = "number";
$log::END_DBSPACE_TAG  = "active,";

$log::OPTIONAL = "(Optional)";

$log::MOVING_PHYSICAL_LOG = "Moving Physical Log";
