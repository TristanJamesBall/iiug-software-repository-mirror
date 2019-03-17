# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::status;

# This becomes the "PAGE" part of the title, for the summary page
$tblspace::TITLE    = "Status";
$tblspace::TBLSPACES_SECTION = "Tablespaces";
$tblspace::ACTIVE = "Active";
$tblspace::ALL = "All";

$tblspace::COUNTER = "Tablespace ID";
$tblspace::ADDRESS = "Shared-Memory Address";
$tblspace::FLAGS = "Status";
$tblspace::USAGE = "Usage Count";
$tblspace::TABLENUM ="Table Number";
$tblspace::PHYSADDR = "Physical Address";
$tblspace::NPAGES = "Allocated Pages";
$tblspace::NUSED = "Used Pages";
$tblspace::NPDATA = "Used Data Pages";
$tblspace::NROWS = "Used Data Rows";
$tblspace::NEXTNS = "Allocated Extents";
$tblspace::RESIDENTS = "Residents";
$tblspace::LOCKID = "Lock id";

$tblspace::DBSNAME = "Database Name";
$tblspace::OWNER = "Owner";
$tblspace::TABNAME = "Table Name";
$tblspace::DETAIL_SECTION = "Tablespace Details (partnum %s)";
$tblspace::START_TBLSPACES = "^ n";
$tblspace::END_TBLSPACES = "^    ";

# in onstat -t, we need to translate flags as such:
# 0x01  Busy
# 0x02  Dirty
$tblspace::BUSY = "Busy";
$tblspace::DIRTY    = "Dirty";

# This becomes the "PAGE" part of the title, for the summary page
$profile::PROFILE_TITLE    = "Profile";

$profile::DISK_SECTION  = "Disk";
$profile::DSKREADS      = "Disk Reads";
$profile::DSKWRITS      = "Disk Writes";
$profile::PAGREADS      = "Page Reads";
$profile::PAGWRITS      = "Page Writes";
$profile::BUFREADS      = "Buffer Reads";
$profile::BUFWRITS      = "Buffer Writes";
$profile::CACHEDR       = "Cache Read %";
$profile::CACHEDW       = "Cache Write %";

$profile::ISAM_SECTION  = "ISAM";
$profile::ISAMTOT       = "Calls";
$profile::OPEN          = "Open";
$profile::START         = "Start";
$profile::READ          = "Read";
$profile::WRITE         = "Write";
$profile::REWRITE       = "Rewrite";
$profile::DELETE        = "Delete";
$profile::COMMIT        = "Commit";
$profile::ROLLBK        = "Rollback";

$profile::GP_SECTION    = "Generic Page";
$profile::GPREAD        = "Read";
$profile::GPWRITE       = "Write";
$profile::GPREWRITE     = "Rewrite";
$profile::GPDELETE      = "Delete";
$profile::GPFREE       = "Free";
$profile::GPALLOC       = "Alloc";
$profile::GPCURSOR      = "Cursor";

$profile::RESOURCE_SECTION = "Resources";
$profile::OVLOCK           = "Lock Overflows";
$profile::OVUSERTHREAD     = "Userthread Overflows";
$profile::OVBUFF           = "Buffer Overflows";
$profile::USERCPU          = "User CPU";
$profile::SYSCPU           = "System CPU";
$profile::NUMCKPTS         = "Checkpoints";
$profile::FLUSHES          = "Flushes";

$profile::MISC_SECTION  = "Miscellaneous";
$profile::BUFWAITS      = "Buffer Waits";
$profile::LOKWAITS      = "Lock Waits";
$profile::LOCKREQS      = "Lock Requests";
$profile::DEADLKS       = "Deadlocks";
$profile::DLTOUTS       = "DD Timeouts";
$profile::CKPWAITS      = "Checkpoint Waits";
$profile::COMPRESS      = "Compresses";
$profile::SEQSCANS      = "Sequential Scans";

$profile::RA_SECTION    = "Read Ahead";
$profile::IXDA_RA       = "Index Leaves To Data (ixda)";
$profile::IDX_RA        = "Index Leaves Only (idx)";
$profile::DA_RA         = "Datapath Only (da)";
$profile::RA_PGSUSED    = "Pages Used";
$profile::LCHWAITS      = "Shmem Waits";

$profile::RESET_BUTTON      = "Reset Statistics";

# The statistics have been reset.
$profile::RESET_MODE = "The statistics have been reset to zeros. %s";

# First section title on Profile page, reset statistics
$profile::RESET_STATISTICS          = "Reset Statistics";

# The status field
$profile::STATUS        = "Status";

$status::AIO_SECTION = "Asynchronous I/O (AIO)";
$status::IOG_STATUS = "Global Information";
$status::IOV_STATUS = "Disk I/O by VP";
$status::IOF_STATUS = "Disk I/O by File";
$status::IOQ_STATUS = "Disk I/O by Queue";

$status::AIO_CLASSES = "AIO Classes";
$status::AIO_FILES = "Open Files";
$status::AIO_MAXFILES = "Max Global Files";

$status::AIO_GFD = "Global FD";
$status::AIO_PATHNAME = "Pathname";
$status::AIO_NAME = "Name";
$status::AIO_ID = "ID";
$status::AIO_LENGTH = "Length";
$status::AIO_MAXLEN = "Max";
$status::AIO_STATE = "State";
$status::AIO_IO = "IO/sec";
$status::AIO_TOTALOPS = "Total Ops";
$status::AIO_DISKREAD = "Disk Reads";
$status::AIO_DISKWRITE = "Disk Writes";
$status::AIO_DISKCOPY = "Disk Copies";
$status::AIO_WAKEUPS = "Wake ups";
$status::AIO_IOWUP = "IO/Wake up";
$status::AIO_POLLTRIES = "Poll Tries";
$status::AIO_POLLFND = "Poll Found";
$status::AIO_KAIOPEND = "KAIO Pending";

$status::IOB_STATUS = "Big Buffers";

$status::BUFFERS_SECTION = "Buffers";

$status::BUF_INUSE_STATUS = "In Use";
$status::BUF_START_EXTRACT = "address";
$status::BUF_END_EXTRACT = "modified";
$status::BUF_MODIFIED = "Modified";
$status::BUF_RESIDENT = "Resident";
$status::BUF_ADDRESS = "Address";
$status::BUF_FLAGS = "Flags";
$status::BUF_PAGENUM = "Page Num";
$status::BUF_MEMADDR = "Memory Address";
$status::BUF_NSLOTS = "N Slots";
$status::BUF_PGFLGS = "Page Flags";
$status::BUF_XFLGS  = "X Flags";
$status::BUF_OWNER = "Owner";
$status::BUF_WAITLIST = "Wait List";

$status::BUF_NO_INUSE = "No Buffers In Use.";

$status::BUF_HASH_STATUS = "Hash Chain";
$status::BUF_ALL_STATUS = "All";
$status::BUF_NONE = "No Buffers.";

$status::BUF_PART_STATUS = "Partitions";
$status::BUF_TREE_STATUS = "BTree Cleaners";
$status::BUF_PAGE_STATUS = "Page Flushers";
$status::BUF_LRU_STATUS = "LRU Queues";

$status::LRU_START_EXTRACT = "length";
$status::LRU_END_EXTRACT = "dirty";
$status::LRU_DIRTY = "Dirty";
$status::LRU_QUEUED = "Queued";
$status::LRU_TOTAL = "Total";
$status::LRU_BUCKETS = "Buckets";
$status::LRU_BUFFER_SIZE = "Buffer Size (b)";
$status::LRU_FREE_QUEUE = "Free LRU Queue";
$status::LRU_WITH_FEWEST = "With Fewest";
$status::LRU_LENGTH = "Length";
$status::LRU_USED = "% Pair Total";
$status::LRU_MODIFIED_QUEUE = "Modified LRU Queue";
$status::LRU_BEING_CLEANED = "Being Cleaned";
$status::LRU_PAIR_TOTAL = "Pair Total";
$status::LRU_NO_QUEUES = "No LRU Queues.";

$status::BUF_SHWT_STATUS = "Sharers/Waiters";

$status::LOCKS_LATCHES_SECTION = "Locks & Latches";
$status::LOCKS_STATUS = "Locks";
$status::SPIN_STATUS = "Spin Locks";
$status::LATCHES_STATUS = "Latches";

$status::START_LATCHES = "^name";
$status::END_LATCHES = "^ ";
$status::LATCHES_NO_ACTIVE = "No latches.";
$status::LATCHES_NAME	= "Name";
$status::LATCHES_ADDRESS = "Latch Address";
$status::LATCHES_LOCK	= "Lock";
$status::LATCHES_WAIT	= "Waiting Thread";
$status::LATCHES_THREAD = "TCB Address";
$status::LATCHES_RSTCB  = "RSTCB Address";

$status::LATCHES_DETAILS_SECTION = "Latch Details (address %s)";

$tblspace::START_THREADS = "^ tid";
$tblspace::END_THREADS = "^ ";

$status::LOCKS_ADDRESS = "Lock Address";
$status::LOCKS_WTLIST = "Waiting Thread";
$status::LOCKS_OWNER = "Owner Thread";
$status::LOCKS_LKLIST = "Next Lock";
$status::LOCKS_TYPE = "Type";
$status::LOCKS_TBLSNUM = "Table Number";
$status::LOCKS_ROWID = "Row ID";
$status::LOCKS_KEYNUM = "Key#/BSiz";

$status::LOCKS_TABLELOCK = "table lock";
$status::LOCKS_PAGELOCK = "page lock";
$status::START_LOCKS = "^address";
$status::END_LOCKS = "^ ";
$status::LOCKS_NO_ACTIVE = "No active locks.";
$status::LOCKS_HELD_SESSION = "Active Locks for This Tablespace";
$status::LOCKS_HELD_NONE = "No active locks";

$status::LOCKS_DETAILS_SECTION	= "Lock Details (address %s)";
$status::LOCKS_TYPE_SIX		= "shared, intent-exclusive";
$status::LOCKS_TYPE_IX		= "intent-exclusive";
$status::LOCKS_TYPE_IS		= "intent-shared";
$status::LOCKS_TYPE_S		= "shared";
$status::LOCKS_TYPE_X		= "exclusive";
$status::LOCKS_TYPE_B		= "bytes lock";
$status::LOCKS_TYPE_U		= "update";

$status::MUX_SECTION = "Mutexes";
$status::MUX_LOCKED_STATUS = "Locked";
$status::MUX_WAITERS_STATUS = "Waiters";
$status::MUX_COND_STATUS = "Conditions";
$status::MUX_RW_STATUS = "Read/Write";

$status::NET_SECTION = "Network";
$status::NET_PROFILE_STATUS = "User Stats";
$status::NET_ACCESS_STATUS = "User Times";
$status::NET_MSG_STATUS = "Messages";
$status::NET_DISPATCH_STATUS = "Service Stats";
$status::NET_SHMEM_STATUS = "Session Memory";
$status::NET_DATA_STATUS = "Poll Thread Memory";
$status::NET_CLIENT_STATUS = "Client Memory";
$status::NET_QUEUE_STATUS = "Queue Stats";

$status::PARTITION_SECTION = "Partitions";
$status::PARTITION_PROFILE_STATUS = "Profile";
$status::PARTITION_CALL_STATUS = "Call Profile";

$status::THD_SECTION = "Threads";
$status::THD_ACTIVE_STATUS = "Active";
$status::THD_WAITING_STATUS = "Waiting";
$status::THD_READY_STATUS = "Ready";
$status::THD_SLEEPING_STATUS = "Sleeping";
$status::NO_THD_SLEEPING = "No sleeping threads.";
$status::THD_PROFILES_STATUS = "Profiles";
$status::THD_STACK_STATUS = "Stack Usage";
$status::THD_ALL_STATUS = "All";

$status::QUERY_PLAN = "Query Plan: %d";
$status::XQP_STATUS = "Plan Information";
$status::XQS_STATUS = "Statistics";

$status::SEGMENT_ID = "Segment ID";
$status::WIDTH = "Width";
$status::NUMBER= "Number";
$status::QUERY_ID = "Query ID";
$status::SESSION = "Session";
$status::FLAGS = "Flags";
$status::SEQ_NO = "Sequence #";
$status::NO_SEGMENTS = "No segments.";

$status::OPERATOR = "Operator";
$status::BRANCH = "Branch";
$status::BRTID = "BRTID";
$status::NAME = "Name";
$status::PHASE = "Phase";
$status::ROWS = "Rows";
$status::IN1  = "In1";
$status::IN2  = "In2";
$status::NO_OPERATORS = "No operators.";

$status::COSERVER_STATUS = "Coserver Status";
$status::XMP_STATUS = "XPlans";
$status::DFM_STATUS = "Dataflow";
$status::XMF_STATUS = "Messaging";

$status::TID     = "TID";
$status::TCB     = "TCB Address";
$status::RSTCB   = "RSTCB Address";
$status::PRTY    = "Priority";
$status::STATUS  = "Status";
$status::VPCLASS = "VP Class";
$status::VPDASHCLASS = "VP-Class";
$status::NAME    = "Name";
$status::TOTAL_BYTES = "Total Bytes";
$status::MAX_USED = "Max Used";
$status::CUR_USED = "Current Used";
$status::STS_START = "bytes";
$status::VP       = "VP ID";
$status::SLEEPING = "sleeping";
$status::SECS     = "secs:";
$status::COND     = "cond";
$status::WAIT     = "wait";
$status::TIME     = "Time";

$status::NO_THREADS = "No thread information is available.";
$status::STACK_TRACE = "Stack Trace";

$status::REPLICATION	= "Data Replication";

$status::CACHE_SECTION	= "Cache";
$status::USER_AGG	= "User Defined Aggregate Cache";
$status::DSC	        = "Data Distribution Cache";
$status::OPTICAL        = "Optical Cache";
$status::STMT		= "Statement Cache";
$status::STORED_PROC	= "Stored Procedure Cache";
$status::MGM		= "Memory Grant Manager";
$status::NOT_SUPPORTED  = "This menu is not supported for this server version.";

$status::PDQ_PRIORITY	= "MAX_PDQPRIORITY";
$status::MAX_QUERIES	= "DS_MAX_QUERIES";
$status::MAX_SCANS	= "DS_MAX_SCANS";
$status::TOTAL_MEM	= "DS_TOTAL_MEMORY (KB)";
