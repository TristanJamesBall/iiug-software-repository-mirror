# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::check;

# This becomes the "PAGE" part of the title, for the summary page
$check::TITLE    = "Check";

$check::CATALOGS	= "Check Catalogs";
$check::INDEXES		= "Check Index";
$check::SPACE		= "Check Space";
$check::RESERVED	= "Check Reserved Pages";
$check::INFO		= "Check Info";
$check::LOGS		= "Check Logs";
$check::DATA		= "Check Data";

$check::IN_DATABASE	= " In Database"; 
$check::IN_TABLE	= " In Table";
$check::IN_TABLE_FRAG	= " In Table Fragment";
$check::IN_TABLESPACE	= " In Tablespace";


$check::ALL_PAGES	= "All";
$check::PAGE_PZERO	= "PZERO";
$check::PAGE_CONFIG	= "CONFIG";
$check::PAGE_CKPT	= "CKPT";
$check::PAGE_DBSP	= "DBSP";
$check::PAGE_CHUNKS	= "CHUNKS";
$check::PAGE_MCHUNK	= "MCHUNK";
$check::PAGE_PCHUNK	= "PCHUNK";
$check::PAGE_ARCH	= "ARCH";
$check::PAGE_SAFEWRITE	= "SAFEWRITE";

$check::PZERO_LABEL	= "System identification(PZERO)";
$check::CONFIG_LABEL    = "ONCONFIG file(CONFIG)";
$check::CKPT_LABEL	= "Checkpoint/logical log tracking(CKPT)";
$check::DBSP_LABEL      = "Dbspace descriptions(DBSP)";
$check::CHUNKS_LABEL    = "Chunk descriptions(CHUNKS)";
$check::MCHUNK_LABEL	= "Mirrored chunk descriptions(MCHUNK)";
$check::PCHUNK_LABEL	= "Primary chunk descriptions(PCHUNK)";
$check::ARCH_LABEL	= "Dbspace backup tracking(ARCH)";
$check::SAFEWRITE_LABEL	= "Coserver configuration(SAFEWRITE)";


$check::WITH_DATA 	= "With data";
$check::WITH_BLOBS 	= "With blobs";
$check::LOCK 		= "Lock";
$check::REPAIR	 	= "Repair";
$check::OPTIONAL	= "(Optional) ";
$check::DATABASE	= "Database:";
$check::OPT_DATABASE	= "(Optional) Database:";
$check::COSERVER	= "(Optional) Coserver";
$check::DEFAULT		= "(default:all):";
$check::LOG_NUMBER	= "(Optional) Log Number:";
$check::TABLESPACE	= "Tablespace";
$check::ALLOCATION	= "Page Allocation";
$check::DBSPACE		= "(Optional) Fragment Dbspace:";
$check::OWNER		= "(Optional) Owner:";
$check::TABLE		= "Table:";
$check::PARTNUM		= "Partnum:";
$check::PAGENUM		= "(Optional) Pagenum:";
$check::PAGENUM2	= "Pagenum:";
$check::INDEX		= "Index:";
$check::RESERVED_PAGES	= "Reserved Pages";
$check::CHECK_BUTTON	= "Check";
$check::CHECK_SPACE_BUTTON	= "Check Space";

$check::CATALOGS_ACTION = "check catalogs";
$check::SPACE_ACTION 	= "check space";
$check::RESERVED_ACTION = "check reserved";
$check::LOGS_ACTION 	= "check logs";
$check::DATA_DATABASE_ACTION 	= "check data_database";
$check::DATA_TABLE_1_ACTION 	= "check data_table_1";
$check::DATA_TABLE_2_ACTION 	= "check data_table_2";
$check::DATA_TABLESPACE_ACTION 	= "check data_tablespace";
$check::INDEX_ACTION		= "check index";
$check::INDEX_DATABASE_ACTION 	= "check index_database";
$check::INDEX_TABLE_ACTION 	= "check index_table";
$check::INDEX_TABLESPACE_ACTION 	= "check index_tablespace";
$check::INFO_DATABASE_ACTION 	= "check info_database";
$check::INFO_TABLE_1_ACTION 	= "check info_table_1";
$check::INFO_TABLE_2_ACTION 	= "check info_table_2";
$check::INFO_TABLESPACE_ACTION 	= "check info_tablespace";

$check::OPTIONS = "Options:";

$check::RESERVED_WITH_LOGS	= "Check Logs?";
$check::YES		= "Yes";
$check::NO		= "No";
$check::REFER_RESERVED	= " Refer Check->Reserved to check logs on this server.";
$check::NOT_SUPPORTED = "This menu is not supported in this server version.";

$check::METADATA_SECTION	= "Check Metadata Partitions";
$check::METADATA_BUTTON	= "Check Metadata Partitions";
$check::SBSPACE		= "(Optional) Sbspace:";
$check::LO_EXTENTS		= "LO Extents";

$check::START_LOG_CHECK_STR	= "Validating physical log pages ...";
$check::END_LOG_CHECK_STR	= " PAGE_1DBSP";

$check::BLOBSTAT_DATABASE	= "Display Blobspace Statistics For Database";
$check::BLOBSTAT_TABLE	= "Display Blobspace Statistics For Table";
$check::ROWID	= "Rowid:";
$check::LOGPAGE_TABLE 	= "Display Page In Table";
$check::LOGPAGE_TBLSPACE	= "Display Page In Tablespace or Chunk";
$check::LOGPAGE_CHKNUM		= "Display  Page In Chunk";
$check::PARTNUM_CHKNUM		= "Partnum or Chunk Num:";
$check::CHUNK			= "Chunk";

