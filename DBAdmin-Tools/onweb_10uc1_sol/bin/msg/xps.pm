# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::xps;

# This becomes the "PAGE" part of the title, for the summary page
$xps::TITLE    = "XPS";

$xps::CANT_OPEN_XCTL = "Error running xctl: %s";

$xps::COSERVERS = "Coservers";
$xps::COSERVER = "Coserver";
$xps::NODE = "Node";
$xps::MODE = "Mode";
$xps::MEMORY = "Memory";
$xps::UP = "Up Time";
$xps::NO_COSERVERS = "There are no coservers.";

$xps::COGROUPS = "Cogroups";
$xps::COGROUP = "Cogroup";
$xps::COGROUP_LABEL = "Cogroup:";
$xps::COGROUP_NUM = "Cogroup Number";
$xps::NUM_COSERVERS = "#Coservers";
$xps::NO_COGROUPS = "There are no cogroups.";
$xps::NO_COGROUPS_Q = "Information about cogroups is not available in quiescent mode.";

$xps::ADD_COGROUP_BUTTON = "Add Cogroup...";
$xps::DROP_COGROUP_BUTTON = "Drop Cogroup %s";

$xps::ADD_COGROUP = "Add Cogroup";
$xps::COGROUP_DETAILS = "Coservers in Cogroup: %s";
$xps::ADD_NAME = "Name:";
$xps::ADD_COSERVERS = "Coservers:";

$xps::DBSLICES = "Dbslices";
$xps::DBSLICE = "Dbslice";
$xps::DBSLICE_LABEL = "Dbslice:";
$xps::DBSLICE_NUM = "Dbslice Number";
$xps::NUM_DBSPACES = "Dbspaces in Dbslice";
$xps::IS_ROOT = "Rootslice";
$xps::IS_MIRRORED = "Mirrored";
$xps::IS_TEMP = "Temp";
$xps::NO_DBSLICES = "There are no dbslices.";
$xps::NO_DBSLICES_Q = "Information about dbslices is not available in quiescent mode.";
$xps::NO_DBSPACES = "There are no dbspaces in this dbslice.";

$xps::ADD_DBSLICE_BUTTON = "Add Dbslice...";
$xps::DROP_DBSLICE_BUTTON = "Drop Dbslice %s";
$xps::ALTER_DBSLICE_BUTTON = "Add Dbspaces...";

$xps::CONFIRM_DROP_DBSLICE = "This action will cause the dbslice to become unavailable. Are you sure you want to drop the dbslice?";

$xps::DBSLICE_DETAILS = "Dbspaces in Dbslice: %s";

$xps::DBSPACE = "Dbspace";
$xps::NUMBER = "Number";
$xps::ORDINAL = "Ordinal";
$xps::NO_DBSPACES = "No dbspaces in this dbslice";

$xps::ADD_DBSLICE = "Add Dbslice";
$xps::ADD_TEMP = "Temporary:";

$xps::PREVIEW_NOT_AVAILABLE = "Dbspace preview is only available in on-line mode.";

$xps::DBSPACE_PREVIEW = "Previewing Dbspaces for Dbslice: %s";
$xps::CHUNK = "Chunk";
$xps::MIRROR = "Mirror";

$xps::ADD_PRIMARY = "Dbspace Component";
$xps::ADD_PATH = "Path:";
$xps::ADD_OFFSET = "Offset:";
$xps::ADD_SIZE = "Size:";
$xps::ADD_PREVIEW = "Preview Dbspaces";
$xps::ADD_MIRROR = "Mirror (Optional)";

$xps::ALTER_DBSLICE = "Alter Dbslice";

$xps::LOGSLICES = "Logslices";
$xps::LOGSLICE = "Logslice";
$xps::LOGSLICE_NUM = "Logslice Number";

$xps::NO_LOGSLICES = "There are no logslices.";
$xps::NO_LOGSLICES_Q = "Information about logslices is not available in quiescent mode.";
$xps::ADD_LOGSLICE_BUTTON = "Add Logslice...";

$xps::NAME = "Logslice:";
$xps::ADD_LOGSLICE = "Add Logslice";
$xps::NOT_AVAILABLE = "The server must be in quiescent mode.";
$xps::LOGSLICE_DETAILS = "Logslice %s";
$xps::DROP_LOGSLICE_BUTTON = "Drop Logslice...";
$xps::DROP_LOGSLICE = "Drop Logslice";
$xps::ADD_LOGFILES_BUTTON  = "Add Logfiles To Logslice...";
$xps::ADD_LOGFILES  = "Add Logfiles";
$xps::RGM_SECTION  = "Resource Grant Manager";
$xps::ADM_POLICY   = "ADM Policy";
$xps::MAX_QUERIES  = "DS_MAX_QUERIES";
$xps::MAX_PDQPRIORITY = "MAX_PDQPRIORITY";
$xps::PDQ_PRIORITY = "PDQ Priority";
$xps::COSERVER_MEM = "DS_TOTAL_MEMORY (KB)";
$xps::TOTAL_MEM    = "Total Memory Across Coservers (KB)";
$xps::WAITING      = "Waiting Queries";
$xps::FREE_MEM     = "Free Memory (KB)";
$xps::ACTIVE       = "Active Queries";
$xps::NO_ACTIVE    = "No active queries";
$xps::LEVEL        = "Level";
$xps::SESSION      = "Session";
$xps::PLAN_ID      = "Plan ID";
$xps::LOCAL_CSVR   = "Local Coserver";
$xps::CANDIDATE    = "Candidate";
$xps::WAIT_TIME    = "Wait Time";
$xps::NO_WAITING   = "No waiting queries.";

$xps::MEMORY       = "Memory (KB)";
$xps::NO_ACTIVE    = "No active queries.";

$xps::SESSIONS_SECTION = "External Sessions";
$xps::SESS_GLOBAL_ID = "Global ID";
$xps::SESS_NAME = "Name";
$xps::SESS_TYPE = "Type";
$xps::SESS_STATUS = "Status";
$xps::SESS_ACTIVITY = "Activity";
$xps::SESS_MEMORY = "Memory";
$xps::SESS_CONNECTED = "Connected";
$xps::SESS_HOST = "Host";
$xps::NO_SESSIONS = "No external sessions connected.";
$xps::NO_SESSIONS_Q = "Information about external sessions is not available in quiescent mode.";

$xps::SESSION_DETAILS = "Local Sessions for Global Session: %s";
$xps::SESS_LOCAL_ID = "Local ID";
$xps::SESS_TTY = "TTY";
$xps::SESS_PID = "PID";
$xps::SESS_THREADS = "Threads";
$xps::SESS_HOST = "Host";

$xps::NO_LOCAL_SESSIONS = "No local sessions for this global sessions.";

$xps::LOGSTREAMS_SECTION = "Logstreams";
$xps::LOGSTREAM_STATUS = "Status";
$xps::LOGSTREAM_USED = "%Used";
$xps::LOGSTREAM_SIZE = "Size";

$xps::NO_LOGSTREAMS = "No logstreams.";
$xps::SHM_NOT_INIT = "shared memory not initialized";

$xps::NOT_SUPPORTED = "This menu is not supported for this server version.";
