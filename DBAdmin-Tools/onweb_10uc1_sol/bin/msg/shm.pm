# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::shm;

# This becomes the "PAGE" part of the title, for the summary page
$shm::TITLE    = "Memory";

$shm::SEGMENT_TOTALS_SECTION = "Segment Totals";
$shm::TOTAL_SIZE = "Total Size (b)";
$shm::BLOCKS_USED = "Blocks Used";
$shm::BLOCKS_FREE = "Blocks Free";

$shm::SEGMENTS_SECTION = "Segments";
$shm::ID               = "ID";
$shm::KEY              = "Key";
$shm::ADDRESS          = "Address";
$shm::OVERHEAD         = "Overhead";
$shm::CLASS            = "Class";
$shm::NO_SEGMENTS      = "No shared memory segments.";

$shm::FREE_BUTTON = "Free Unused Segments";
$shm::FREE_MSG = "Freeing unused segments";
$shm::ADD_BUTTON = "Add Segment...";
$shm::ADD_SEGMENT = "Add Segment";
$shm::ADD_MSG = "Added memory segment.";
$shm::SIZE = "Size";

$shm::POOLS_SECTION = "Pools";
$shm::NAME          = "Name";
$shm::FREE_SIZE     = "Free Size";
$shm::FRAG_ALLOC    = "Allocated Fragments";
$shm::FRAG_FREE     = "Free Fragments";

$shm::BLKPOOLS_SECTION = "Block Pools";
$shm::BLOCKS        = "Blocks";

$shm::RESIDENT_SECTION = "Resident Map";
$shm::NONRESIDENT_SECTION = "Non-resident Map";

$shm::POOL_DETAIL = "Details of pool: %s";
$shm::STATS_DETAIL = "Statistics";
$shm::ALLOC_DETAIL = "Allocated";
$shm::FREE_DETAIL = "Free";
$shm::USAGE_DETAIL = "Usage";

$shm::FORCE_BUTTON = "Force Buffer Cache Residency";
$shm::UNFORCE_BUTTON = "End Forced Buffer Cache Residency";
$shm::FORCE_MSG = "Forcing buffer cache residency";
$shm::UNFORCE_MSG = "Ending buffer cache residency";
$shm::CONFIRM_FORCE = "Do you really want to force shared memory buffer cache residency?";
$shm::CONFIRM_UNFORCE = "Do you really want to end shared memory buffer cache residency?";

$shm::START_DICT_REGEX = "^-";
$shm::END_DICT_REGEX   = "^Total";

$shm::LIST         = "List";
$shm::SIZE         = "Size";
$shm::FLAGS        = "Flags";
$shm::TYPE         = "Type";
$shm::TEMP         = "Temp";
$shm::RAW          = "Raw";
$shm::STATIC       = "Static";
$shm::OPERAT       = "Operational";
$shm::EXTERNAL     = "External";
$shm::STANDARD     = "Standard";
$shm::VIEW         = "View";
$shm::DIRTY        = "Dirty";
$shm::YES          = "Yes";
$shm::NO           = "No";
$shm::LOCKED       = "Locked";
$shm::FRAGMENT     = "Fragment";
$shm::FRAGMENTED   = "Fragmented";
$shm::FRAGLOCAL    = "Fragment-Locally";
$shm::REFCOUNT     = "Refcount";
$shm::REM          = "Rem";
$shm::LID          = "Lid";
$shm::BLK          = "Blk";
$shm::MEMSIZE      = "MemSize";
$shm::DIRTY        = "Dirty";
$shm::HEAPADDR     = "Heap Address";
$shm::TABLE        = "Table";
$shm::DICT_SECTION = "Dictionary Cache";

$shm::NO_DICT      = "No dictionary cache information is available";
$shm::EMPTY        = "Dictionary cache is empty";

$shm::DICT_DETAILS = "Dictionary Entry for Table: %s";



