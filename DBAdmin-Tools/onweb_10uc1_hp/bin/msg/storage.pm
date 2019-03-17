# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::storage;

# This becomes the "PAGE" part of the title, for the summary page
$storage::TITLE    = "Storage";

$storage::ADD_DLG = "Add Dbspace";
$storage::ADD_DLG_NAME = "Name:";
$storage::ADD_DLG_TEMP = "Temporary?";
$storage::ADD_DLG_PRIMARY = "Primary Chunk";
$storage::ADD_DLG_PATH = "Path:";
$storage::ADD_DLG_OFFSET = "Offset:";
$storage::ADD_DLG_SIZE = "Size:";
$storage::ADD_DLG_MIRROR = "Mirror Chunk (Optional)";

$storage::DBSPACE_DETAILS = "Space Details";
$storage::CHUNKS_SECTION =  "Chunks";
$storage::FILENAME = "Pathname";
$storage::MFILENAME = "Mirror";
$storage::NUMBER = "Number";
$storage::SIZE = "Size (Pages)";
$storage::FREE = "Free (Pages)";
$storage::USED = "Used";
$storage::FLAGS = "Flags";
$storage::OFFSET = "Offset (Pages)";
$storage::STATUS = "Status";
$storage::MIRROR = "Mirror";
$storage::READS = "Page Reads";
$storage::WRITES = "Page Writes";
$storage::START_CHUNK_TAG = "chk/";
$storage::END_CHUNK_TAG = "active,";

$storage::ONLINE = "Online";
$storage::NOT_MIRRORED = "None";

$storage::DBSPACE_SECTION = "Spaces";
$storage::NAME = "Name";
$storage::CHUNKS = "Chunks";
$storage::OWNER = "Owner";
$storage::MIRRORED = "Mirrored";
$storage::TEMP = "Temp";
$storage::TYPE = "Type";
$storage::ADDRESS = "Address";
$storage::FCHUNK = "First Chunk";
$storage::NCHUNKS = "Chunks";
$storage::DBSNUM = "Dbspace Number";
$storage::DBSPACE = "Dbspace";
$storage::START_DBSPACE_TAG = "nchunks";
$storage::END_DBSPACE_TAG = "active,";
$storage::DOWN = "Down";
$storage::UP = "Online";
$storage::ADD_CHUNK = "Add Chunk";
$storage::ONLINE = "Online";
$storage::NEWLY_MIRRORED = "Newly Mirrored";
$storage::WAITING_LOGICAL = "Waiting Logical Recovery";
$storage::LOGICAL_RECOVERY = "In Logical Recovery";
$storage::RECOVERY = "In Recovery";
$storage::BLOBSPACE = "Blobspace";
$storage::TEMPSPACE = "Tempspace";
$storage::INCONSISTENT = "Inconsistent";

$storage::CHUNK_DETAILS = "Chunk Details";
$storage::PRIMARY_CHUNK_SECTION	= "Primary";
$storage::MIRROR_CHUNK_SECTION	= "Mirror";
$storage::METADATA_SECTION	= "Metadata";

$storage::DROP_CHUNK_BUTTON = "Drop Chunk";
$storage::DROP_SBCHUNK_BUTTON = "Drop Chunk...";
$storage::OFFLINE_CHUNK_BUTTON = "Offline";
$storage::ONLINE_CHUNK_BUTTON = "Online";

$storage::ADD_SPACE_BUTTON = "Add Dbspace...";
$storage::ADD_CHUNK_BUTTON = "Add Chunk...";
$storage::DROP_DBSPACE_BUTTON = "Drop Space";
$storage::DROP_SBSPACE_BUTTON1 = "Drop Sbspace...";
$storage::DROP_SBSPACE 	= "Drop Sbspace: %s";
$storage::DROP_SBSPACE_BUTTON2 	= "Drop Sbspace";
$storage::CONFIRM_DROP_SPACE = "This action will cause the space to become unavailable. Are you sure you want to drop the space?";
$storage::CONFIRM_DROP_CHUNK = "This action will cause the chunk to become unavailable. Are you sure you want to drop the chunk?";
$storage::START_MIRROR_BUTTON = "Start Mirroring...";
$storage::STOP_MIRROR_BUTTON = "Stop Mirroring";

$storage::START_MIRROR_DLG = "Start Space Mirroring";
$storage::START_MIRROR_NAME = "Mirror Chunk";

$storage::DROP_DLG = "Drop Space";


$storage::DATASKIP_SECTION = "Dataskip";

$storage::DATASKIP_OFF_BUTTON = "Turn Dataskip Off...";
$storage::DATASKIP_ON_BUTTON = "Turn Dataskip On...";
$storage::DATASKIP_OFF = "Turn Dataskip Off";
$storage::SELECTED_DBSPACES = "Dbspaces:";

$storage::WHICH_DBSPACES = "For:";

$storage::DATASKIP_ON = "Turn Dataskip On";

$storage::BACKUP = "Level 0 Backup";
$storage::RESTORE = "Restore";

$storage::ONDBSPDOWN_BUTTON = "Override ONDBSPDOWN...";

$storage::ONDBSPDOWN_MSG = "Marking dbspaces with I/O errors as down.";

$storage::ONDBSPDOWN_QTN = "This will render any dbspaces which have incurred disabling I/O errors unusable and require them to be restored from an archive. Do you wish to continue?";

$storage::ADD_BLOB_BUTTON = "Add Blobspace...";
$storage::ADD_SBSPACE_BUTTON = "Add Sbspace...";
$storage::EXTSPACE_BUTTON = "Extspaces";
$storage::EXTSPACE_SECTION = "External Spaces";
$storage::EXTSPACE_DETAILS = "External Space Details";
$storage::ADD_BLOB_DLG = "Add Blobspace";
$storage::ADD_SBSPACE_DLG = "Add Sbspace";
$storage::ADD_EXTSPACE_DLG = "Add Extspace";
$storage::DROP_EXTSPACE_DLG = "Drop Extspace";
$storage::PAGESIZE	= "Page Size:";
$storage::ADD_DLG_MDATA	= "Metadata Partition (All fields optional)";
$storage::MDATA_SIZE	= "Size:";
$storage::MDATA_OFFSET  = "Offset:";
$storage::DEFAULT	= "Default Specifications:";
$storage::OPTIONAL	= "(Optional) ";
$storage::LOGGING	= "Logging:";
$storage::ACCESSTIME	= "Access Time:";
$storage::ACCESSTIME	= "Access Time:";
$storage::ADD_DLG_LOCATION = "Location:";
$storage::LOCSIZE	= "Size (Bytes)";
$storage::LOCATION	= "Location";
$storage::ADD_EXTSPACE_BUTTON = "Add Extspace...";
$storage::DROP_EXTSPACE_BUTTON_1 = "Drop Extspace...";
$storage::DROP_EXTSPACE_BUTTON_2 = "Drop Extspace";
$storage::SBSPACE 	= "Sbspace";
$storage::SPACE 	= "Space";
$storage::METADATA_SIZE	= "Metadata Size (Pages)";
$storage::USERDATA	= "User Data Only";
$storage::METADATA	= "Metadata";
$storage::NO_METADATA	= "No Metadata (user data only)";
$storage::NO_EXT_SPACES = "There are no extspaces.";
$storage::CHG_DEF_SPECS_BUTTON = "Change Default Specifications...";
$storage::CHG_DEF_SPECS = "Change Default Specifications";
$storage::FILE		= "(Optional) File:";
$storage::MSG		= "Fill in the filename or the mirroring information";
$storage::ADD_DLG_SMART_OBJECT = "Smart Large Object (Optional)";
$storage::FORCE_DROP 	= "Force Drop";

$storage::DATASKIP_ALL = "All";
$storage::DATASKIP_SEL = "Selected";
$storage::DATASKIP = "Dataskip";
