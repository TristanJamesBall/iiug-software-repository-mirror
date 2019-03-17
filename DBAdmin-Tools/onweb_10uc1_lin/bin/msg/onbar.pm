# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::onbar;

# This becomes the "PAGE" part of the title, for the summary page
$onbar::TITLE    = "Onbar";

$onbar::BACKUP_SERVER = "Backup Server";
$onbar::LEVEL = "Level:";
$onbar::LEVEL0 = "0: Complete backup";
$onbar::LEVEL1 = "1: Changes since last level-0 backup";
$onbar::LEVEL2 = "2: Changes since last level-1 backup";
$onbar::SESSION = "(Optional) Session Name:";
$onbar::OVERRIDE = "Override Internal Error Checks:";
$onbar::BACKUP_SERVER_MSG = "Backing up server";
$onbar::VERIFY = "Verify:";

$onbar::BACKUP_LOGS = "Backup Logical Logs";
$onbar::SALVAGE_LOGS = "Salvage Logs";
$onbar::LOGSTREAMS = "(Optional) Logstreams:";
$onbar::OPT_LOG = "(Optional) Last log file:";
$onbar::FILE = "File";
$onbar::TYPE = "Type:";
$onbar::CONTINUOUS = "or Start Continuous Log Backup:";
$onbar::CURRENT = "Current Log File:";

$onbar::BACKUP_LOGS_MSG = "Back up full logical logs";

$onbar::BACKUP_SPACES = "Backup Storage Spaces";
$onbar::DBSPACES = "Dbspaces:";
$onbar::DBSPACES_DBSLICES = "Dbspaces/Dbslices:";
$onbar::BACKUP_SPACES_MSG = "Backing up storage spaces";

$onbar::BACKUP_FAKE = "Fake Backup";
$onbar::BACKUP_FAKE_MSG = "Performing a fake back up";

$onbar::RESTORE_SERVER = "Restore Server";
$onbar::POINT_IN_TIME = "(Optional) Point In Time:";
$onbar::POINT_IN_LOG = "or (Optional) Point In Log:";
$onbar::RESTORE_SERVER_MSG = "Restoring server";
$onbar::EXTERNAL = "External:";
$onbar::PHYSICAL = "Physical Only:";
$onbar::ALL = "All";
$onbar::PHYS = "Physical";
$onbar::LOG = "Up to log:";
$onbar::RESTORE_LOGS = "Restore Logical Logs";
$onbar::RESTORE_LOGS_MSG = "Restoring logical logs";
$onbar::RESTORE_SPACES = "Restore Storage Spaces";
$onbar::ONLINE = "On-line Spaces:";
$onbar::RESTORE_SPACES_MSG = "Restoring storage spaces";

$onbar::RESTORE_RESTART = "Restart Restore";
$onbar::RESTORE_RESTART_MSG = "Restarting restore";
$onbar::RESTART_WARNING = "<b>Warning:</b> The ONCONFIG parameter RESTARTABLE_RESTORE must have
been set<br>before the previously failed restore.";

$onbar::VERIFY_SERVER = "Verify Server Backup";
$onbar::VERIFY_SERVER_MSG = "Verifying Server Backup";

$onbar::VERIFY_SPACES = "Verify Storage Spaces Backup";
$onbar::VERIFY_SPACES_MSG = "Verifying Storage Spaces Backup";

$onbar::SUSPEND_BUTTON = "Suspend Session";
$onbar::SUSPEND_MSG = "Suspending session";
$onbar::RESUME_BUTTON = "Resume Session";
$onbar::RESUME_MSG = "Resuming session";
$onbar::STOP_BUTTON = "Stop Session";
$onbar::STOP_MSG = "Stopping session";

$onbar::DETAIL_SECTION = "Details of session: %s";
$onbar::ITEM = "Item";
$onbar::OPERATION = "Operation";
$onbar::STATUS = "Status";
$onbar::NO_DETAIL = "No detail available for this session.";
$onbar::ACTIVITY_SECTION = "Onbar Sessions";
$onbar::STATE = "State";
$onbar::ERROR = "Error";

$onbar::NO_SESSIONS = "No onbar sessions.";

$onbar::ASK_SECTION = "Activity Log";
$onbar::SHOW_BUTTON = "Show";

$onbar::BAR_ACT_SECTION = "Onbar Activity Log";

$onbar::PROCESS = "Worker";
$onbar::PID     = "PID";
$onbar::DATE    = "Date";
$onbar::TIME    = "Time";
$onbar::MESSAGE  = "Message";
$onbar::SESS    = "Session";

$onbar::NO_ENTRIES = "No entries in the log.";
$onbar::SCRIPT_SECTION = "Onbar script";
$onbar::SAVE_BUTTON = "Save";
$onbar::EDIT_BUTTON = "Edit...";

$onbar::ISM_SECTION = "Storage Managers";
$onbar::HOW_MANY = "Lines to show:";

$onbar::NOT_AVAILABLE = "This menu is not supported for this server version.";
