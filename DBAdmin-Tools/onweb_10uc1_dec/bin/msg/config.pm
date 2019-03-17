# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::config;

# This becomes the "PAGE" part of the title, for the summary page
$config::TITLE    = "Configuration";
$config::ONCONFIG = "ONCONFIG File";
$config::WARNINGS = "Warnings";
$config::SQLHOSTS = "SQLHOSTS File";
$config::DSS 	  = "Decision Support Parameters";
$config::EFFECTIVE 	  = "Effective Configuration";

$config::PARAMETER = "Parameter";
$config::VALUE = "Value";
$config::COMMENT = "Comment";

$config::DBSERVERNAME = "Dbserver Name";
$config::NETTYPE = "Nettype";
$config::HOSTNAME = "Host Name";
$config::SERVICENAME = "Service Name";
$config::OPTIONS = "Options";

$config::DS_MAX_QUERIES = "DS_MAX_QUERIES";
$config::DS_TOTAL_MEMORY = "DS_TOTAL_MEMORY";
$config::MAX_PDQPRIORITY = "MAX_PDQPRIORITY";
$config::DS_MAX_SCANS = "DS_MAX_SCANS";

$config::CHG_MAX_QUERIES = "Change Max Queries";
$config::CHG_TOT_MEMORY = "Change Total Memory";
$config::CHG_MAX_SCANS = "Change Max Scans";
$config::CHG_MAX_PRIORITY = "Change Max Pdqpriority";

$config::CURRENT 	= "Current Value";
$config::CHANGE_TO	= "Change Value To";
$config::KBYTES		= " (KB)";

$config::CANT_OPEN_FILE	= "Can't open file %s: %s";
$config::EDIT           = "Edit...";
$config::SAVE           = "Save";


$config::CONFIRM_INFOS  = "Do you really want to regenerate the .infos file?";

$config::COUNT    = "Line";
$config::TYPE     = "Type";
$config::KEY      = "Key";
$config::VALUE    = "Value";
$config::INFOS    = ".infos file";
$config::NO_INFOS = "No information about the .infos file is available";
$config::REGEN_BUTTON = "Regenerate .infos file";
$config::REGEN_MSG    = "Regenerating .infos file";
$config::REPLICATION	= "Replication Status";
$config::SET_TYPE_BUTTON	= "Set Data Replication Type...";
$config::SET_TYPE	= "Set Data Replication Type";
$config::SERVERNAME	= "Primary / Secondary Server:";
$config::REPL_TYPE     = "Type:";
$config::REPL_MSG	= "Setting Data-Replication type to %s.";
$config::STANDARD	= "Standard";
$config::PRIMARY	= "Primary";
$config::SECONDARY	= "Secondary";
$config::DLL		= "Dynamic Libraries";
$config::EFFECT_START_STR	= "PAGE_PZERO";
$config::EFFECT_END_STR	= "PAGE_CONFIG";

$config::RIGHT_MODES = "On-Line, Quiescent or Read-Only";
$config::NO_EFFECTIVE_CONFIG = "No effective configuration parameters.";
