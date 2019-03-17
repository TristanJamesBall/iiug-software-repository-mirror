# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::sql;

# This becomes the "PAGE" part of the title, for the summary page
$sql::TITLE    = "SQL";

$sql::DDL_SECTION = "DDL for table:";

$sql::TABLE_SECTION = "Tables in database:";

$sql::NAME = "Name";
$sql::OWNER = "Owner";
$sql::COLUMNS = "Columns";
$sql::ROWS = "Rows";
$sql::CREATED = "Created";

$sql::DATABASE_SECTION = "Databases";
$sql::LOGGING = "Logging";
$sql::BUFFERED = "Buffered";
$sql::ANSI = "ANSI";
$sql::NLS = "NLS";

$sql::DATABASE_DETAIL = "Database: %s";
$sql::TABLES_DETAIL = "Tables";
$sql::PERMS_DETAIL = "Permissions";
$sql::PROCS_DETAIL = "Procedures";
$sql::SYNS_DETAIL = "Synonyms";
$sql::DDL_DETAIL = "DDL";
$sql::HIST_DETAIL = "Histograms";

$sql::TABLE_DETAIL = "Table: %s.%s";

$sql::YES = "Yes";
$sql::NO = "No";

$sql::SQL_SECTION  = "SQL Statement";

$sql::DATABASE_LABEL = "Database:";

$sql::OUTPUT_SECTION = "Output of [%s]";

$sql::SUBMIT_BUTTON     = "Submit";
$sql::CHANGE_LOG_MODE_BUTTON   = "Change Logging Mode...";
$sql::CHANGE_LOG_MODE   = "Change Logging Mode";
$sql::CANCEL_LOG_MODE_BUTTON   = "Cancel Logging Request...";
$sql::CANCEL_LOG_MODE   = "Cancel Logging Request";
$sql::DATABASES		= "Databases:";
$sql::FILE		= "File";
$sql::CHANGE		= "Change";
$sql::BUF		= "buf";
$sql::UNBUF		= "unbuf";
$sql::ANSI		= "ansi";
$sql::NOLOG		= "nolog";
$sql::CANCEL		= "Cancel Logging";
$sql::MODE		= "Mode:";
$sql::BACKUP		= "Level 0 Backup";

$sql::START_TABLES_EXPR = "^tabname";
$sql::END_TABLES_EXPR = "row(s)\w*retrieved";
$sql::NO_TABLES = "No tables were found matching that expression.";
$sql::OUTPUT_MSG 	= "Changing Database Logging Mode."; 
$sql::NO_DATABASES_Q	= "Information about databases not available in quiescent mode.";
$sql::NO_DBSCHEMA_OUTPUT = "There was no output.";
1;
