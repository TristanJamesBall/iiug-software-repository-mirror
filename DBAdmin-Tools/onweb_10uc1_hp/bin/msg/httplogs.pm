# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::httplogs;

$httplogs::TITLE             = "HTTP Logs";
$httplogs::ERROR_LOGS        = "Error Logs (Most recent first)";
$httplogs::NO_ERRLOG_INFO    = "No information about the error logs is available";

$httplogs::ACCESS_LOGS       = "Access Logs (Most recent first)";
$httplogs::NO_ACCLOG_INFO    = "No information about the access logs is available";

$httplogs::NAME              = "Name";
$httplogs::CANT_OPEN         = "can't open dir: %s";
$httplogs::CANT_RUN          = "can't run: %s";
$httplogs::DROP              = "Remove File";
$httplogs::CANT_RM           = "Unable to remove file: %s";
