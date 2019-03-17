# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::index;

# This becomes the "PAGE" part of the title, for the summary page
$index::TITLE    = "Index by utility";

$index::I7 = "IDS";
$index::I9 = "IDS 2000";
$index::I8 = "IEDS";
$index::OPTION = "Option";
$index::FUNCTION = "Function";

$index::DBACCESS = "dbaccess Options";

$index::DBACCESS_OPTION = "database filename";
$index::DBACCESS_OPTION_DESC = "Executes the SQL in the specified file against the specified database";

$index::DBSCHEMA = "dbschema Options";

$index::DBSCHEMA_F_DESC = "Stored Procedures";
$index::DBSCHEMA_HD_DESC = "Histograms of the distribution of columns";
$index::DBSCHEMA_P_DESC = "Permissions";
$index::DBSCHEMA_S_DESC = "Synonyms";
$index::DBSCHEMA_SS_DESC = "Server specific syntax";
$index::DBSCHEMA_T_DESC = "DDL for a table";

$index::ONBAR = "onbar Options";

$index::ONBAR_B_DESC = "Backup";
$index::ONBAR_BF_DESC = "Fake Backup"; 
$index::ONBAR_BL_DESC = "Log Backup";
$index::ONBAR_L_DESC = "Log Backup";
$index::ONBAR_R_DESC = "Restore";
$index::ONBAR_RL_DESC = "Log only restore";
$index::ONBAR_RP_DESC = "Physical only restore";
$index::ONBAR_RW_DESC = "Whole system restore";
$index::ONBAR_RESTART_DESC = "Restart restore";
$index::ONBAR_V_DESC = "Verify most recent backup";
$index::ONBAR_D_DESC = "Destroy a session";
$index::ONBAR_OFF_DESC = "Suspend a session";
$index::ONBAR_ON_DESC = "Resume a suspended session";

$index::ONCHECK = "oncheck Options";

$index::ONCHECK_CC_DESC = "Check system catalog tables";
$index::ONCHECK_CD_DESC = "Check pages";
$index::ONCHECK_CE_DESC = "Check and display chunk free list";
$index::ONCHECK_PK_DESC = "Check and display index node links";
$index::ONCHECK_PR_DESC = "Check and display reserved pages";
$index::ONCHECK_CR_DESC = "Check and display physical and logical log pages";
$index::ONCHECK_PS_DESC = "Check and display sbspace information";
$index::ONCHECK_PB_DESC = "Display blobspace statistics";
$index::ONCHECK_PP_DESC = "Display the contents of a logical page";
$index::ONCHECK_PT_DESC = "Display Tblspace information for a particular table or fragment";
$index::ONCHECK_U_DESC = "Sending special arguments to an access method";

$index::ONDBLOG = "ondblog Options";

$index::ONDBLOG_ANSI_DESC = "Changes database logging so that it is ANSI compliant";
$index::ONDBLOG_BUF_DESC = "Sets logging mode so that transaction information is written to a buffer before it is written to the logical log";
$index::ONDBLOG_CANCEL_DESC = "Cancels the logging mode change request before the next level 0 backup occurs";
$index::ONDBLOG_NOLOG_DESC = "Sets logging mode so that no transactions are logged";
$index::ONDBLOG_UNBUF_DESC = "Sets logging mode so that transaction information is not written to a buffer before it is written to the logical log";

$index::ONINIT = "oninit Options";

$index::ONINIT_DESC = "Initialize shared memory, go to on-line mode";
$index::ONINIT_I_DESC = "Initialize disk and shared memory, go to on-line mode";
$index::ONINIT_IS_DESC = "Initialize disk and shared memory, go to quiescent mode";
$index::ONINIT_M_DESC = "Initialize shared memory, go to micro-kernel mode";
$index::ONINIT_P_DESC = "Don't reclaim temp tables";
$index::ONINIT_S_DESC = "Initialize shared memory, go to quiescent mode";

$index::ONMODE = "onmode Options";

$index::ONMODE_a_DESC = "Add a shared memory segment";
$index::ONMODE_c_DESC = "Force a checkpoint";
$index::ONMODE_d_DESC = "Set data-replication types";
$index::ONMODE_k_DESC = "Go to off-line mode";
$index::ONMODE_l_DESC = "Switch the logical log file";
$index::ONMODE_m_DESC = "Go from quiescent to on-line mode";
$index::ONMODE_n_DESC = "End forced residency";
$index::ONMODE_p_DESC = "Add/remove vps";
$index::ONMODE_r_DESC = "Start forced residency";
$index::ONMODE_s_DESC = "Go to quiescent gracefully";
$index::ONMODE_u_DESC = "Go to quiescent immediately";
$index::ONMODE_z_DESC = "Kill a database server session";
$index::ONMODE_D_DESC = "Change MAX_PDQPRIORITY";
$index::ONMODE_F_DESC = "Free unused memory segments";
$index::ONMODE_M_DESC = "Change DS_TOTAL_MEMORY";
$index::ONMODE_O_DESC = "Override ONDBSPDOWN";
$index::ONMODE_Q_DESC = "Change DS_MAX_QUERIES";
$index::ONMODE_R_DESC = "Regenerate .infos file";
$index::ONMODE_S_DESC = "Change DS_MAX_SCANS";
$index::ONMODE_Z_DESC = "Kill a database server transaction";

$index::ONPARAMS = "onparams Options";

$index::ONPARAMS_A_DESC = "Add logical log file";
$index::ONPARAMS_D_DESC = "Drop logical log file";
$index::ONPARAMS_P_DESC = "Change physical log size or location";

$index::ONSPACES = "onspaces Options";
$index::ONSPACES_A_DESC = "Add a chunk to a space";
$index::ONSPACES_C_DESC = "Create a space";
$index::ONSPACES_D_DESC = "Drop a space or a chunk";
$index::ONSPACES_F_DESC = "Specify DATASKIP parameter";
$index::ONSPACES_M_DESC = "Start mirroring";
$index::ONSPACES_R_DESC = "End mirroring";
$index::ONSPACES_S_DESC = "Change status of a mirrored chunk";

$index::ONSTAT = "onstat Options";
$index::ONSTAT_a = "Summary of user-oriented options";
$index::ONSTAT_b = "Buffers in use";
$index::ONSTAT_B = "All buffers";
$index::ONSTAT_c = "Configuration file information";
$index::ONSTAT_C = "BTree cleaner requests";
$index::ONSTAT_d = "Dbspace chunks, general information";
$index::ONSTAT_D = "Dbspace chunks, page reads and writes";
$index::ONSTAT_f = "DATASKIP information";
$index::ONSTAT_F = "Write type statistics";
$index::ONSTAT_g = "Monitoring information";
$index::ONSTAT_h = "Buffer hash chain information";
$index::ONSTAT_i = "Interactive mode";
$index::ONSTAT_k = "Locks held";
$index::ONSTAT_l = "Logging information";
$index::ONSTAT_m = "Database server message log";
$index::ONSTAT_o = "Shared-memory segment";
$index::ONSTAT_O = "Optical Subsystem memory cache and staging-area blobspace information";
$index::ONSTAT_p = "Database server profile of activity";
$index::ONSTAT_P = "Partition number and buffer pool pages that belong to the partition";
$index::ONSTAT_r = "Repetition of the onstat command";
$index::ONSTAT_R = "LRU Queues";
$index::ONSTAT_s = "Latches";
$index::ONSTAT_t = "Tablespaces, active";
$index::ONSTAT_u = "User threads and transactions";
$index::ONSTAT_x = "Transaction information";
$index::ONSTAT_X = "Buffers, includes addresses of waiting threads";
$index::ONSTAT_z = "Resetting of statistic counts";

$index::ONSTAT_G = "onstat Monitoring Options (-g)";
$index::ONSTAT_G_ACT = "Prints active threads";
$index::ONSTAT_G_AFR = "Prints allocated memory fragments";
$index::ONSTAT_G_ALL = "Prints all multithreading information";
$index::ONSTAT_G_ATH = "Prints all threads";
$index::ONSTAT_G_BUS = "Prints current backup scheduler sessions";
$index::ONSTAT_G_BUS_SESSION = "Prints current backup scheduler sessions";
$index::ONSTAT_G_BUS_SM = "Prints current storage manager configuration";
$index::ONSTAT_G_CAC_AGG = "Prints the definitions of user defined aggregates that are currently in the cache";
$index::ONSTAT_G_CAC_STMT = "Prints the contents of the SQL statement cache";
$index::ONSTAT_G_CON = "Prints conditions with waiters";
$index::ONSTAT_G_DFM = "Prints data flow information between coservers";
$index::ONSTAT_G_DIC = "Prints information for each table cached in the shared-memory dictionary";
$index::ONSTAT_G_DLL = "Prints a list of dynamic libraries that have loaded";
$index::ONSTAT_G_DRI = "Prints data-replication information";
$index::ONSTAT_G_DSC = "Prints data-distribution cache information";
$index::ONSTAT_G_FFR = "Prints free fragments for a pool of shared memory";
$index::ONSTAT_G_GLO = "Prints global multi-threading information";
$index::ONSTAT_G_IOA = "Prints combined information from -g ioq, -g iov, and -g iob";
$index::ONSTAT_G_IOB = "Prints big-buffer use by I/O virtual processor class";
$index::ONSTAT_G_IOF = "Prints asynchronous I/O statistics by chunk or file";
$index::ONSTAT_G_IOG = "Prints AIO global information";
$index::ONSTAT_G_IOQ = "Prints pending I/O operations for the queue";
$index::ONSTAT_G_IOV = "Prints asynchronous I/O statistics by virtual processor";
$index::ONSTAT_G_LMX = "Prints all locked mutexes";
$index::ONSTAT_G_MEM = "Prints memory statistics for a pool";
$index::ONSTAT_G_MGM = "Prints Memory Grant Manager resource information";
$index::ONSTAT_G_NBM = "Prints block bit map for the nonresident segments";
$index::ONSTAT_G_NSC = "Prints shared memory status by client";
$index::ONSTAT_G_NSD = "Prints network shared-memory data for poll threads";
$index::ONSTAT_G_NSS = "Prints network shared-memory status by session";
$index::ONSTAT_G_NTA = "Prints combined network statistics from -g ntd, -g ntm, -g ntt, and -g ntu";
$index::ONSTAT_G_NTD = "Prints network statistics by server";
$index::ONSTAT_G_NTM = "Prints network mail statistics";
$index::ONSTAT_G_NTT = "Prints network user times";
$index::ONSTAT_G_NTU = "Prints network user statistics";
$index::ONSTAT_G_POS = "Prints \$INFORMIXDIR/etc/.infos.DBSERVERNAME file";
$index::ONSTAT_G_PPF = "Prints partition profile for partition";
$index::ONSTAT_G_PRC = "Prints stored-procedure cache information";
$index::ONSTAT_G_RBM = "Prints block bit map for the resident segment";
$index::ONSTAT_G_REA = "Prints ready threads";
$index::ONSTAT_G_RGM = "Prints Resource Grant Manager information";
$index::ONSTAT_G_SCH = "Prints the number of semaphore operations, spins, & busy waits for each virtual processor";
$index::ONSTAT_G_SEG = "Prints shared-memory-segment statistics";
$index::ONSTAT_G_SES = "Prints session information by session id";
$index::ONSTAT_G_SLE = "Prints all sleeping threads";
$index::ONSTAT_G_SPI = "Prints spin locks that virtual processors have spun more the 10,000 times to acquire";
$index::ONSTAT_G_SQL = "Prints SQL information by session id";
$index::ONSTAT_G_STK = "Dumps stack of thread specified by thread ID";
$index::ONSTAT_G_STS = "Prints maximum and current stack use per thread";
$index::ONSTAT_G_TPF = "Prints thread profile for tid";
$index::ONSTAT_G_UFR = "Prints allocated fragments by use";
$index::ONSTAT_G_WAI = "Prints waiting threads";
$index::ONSTAT_G_WMX = "Prints all mutexes with waiters";
$index::ONSTAT_G_XMF = "Prints communication beween coservers";
$index::ONSTAT_G_XMP = "Prints information about the query segments and SQL operators that are currently executing on a coserver";
$index::ONSTAT_G_XQP = "Prints information about a specific query plan";
$index::ONSTAT_G_XQS = "Prints query statistics for an active plan";

$index::ONUTIL = "onutil Options";
$index::ONUTIL_ALTER_DBSLICE = "Change dbslice characteristics";
$index::ONUTIL_ALTER_DBSPACE = "Change dbspace characteristics";
$index::ONUTIL_CHECK_CATALOGS = "Check integrity of system catalogs";
$index::ONUTIL_CHECK_DATA = "Check pages and rows of a table";
$index::ONUTIL_CHECK_INDEX = "Check ordering of node values and the consistency of node links that are associated with the specified table";
$index::ONUTIL_CHECK_INDEX_KEYS = "Check ordering of node values and the consistency of node links that are associated with the specified table";
$index::ONUTIL_CHECK_INFO = "Check space usage for a table";
$index::ONUTIL_CHECK_LOGS = "Check log pages";
$index::ONUTIL_CHECK_RESERVED = "Check root dbspace reserved pages";
$index::ONUTIL_CHECK_SPACE = "Check chunk-free list and corresponding free space and each tblspace extent";
$index::ONUTIL_CREATE_COGROUP = "Create a cogroup";
$index::ONUTIL_CREATE_DBSLICE = "Create a dbslice";
$index::ONUTIL_CREATE_DBSPACE = "Create a dbspace";
$index::ONUTIL_CREATE_LOGICAL_LOG = "Add a logical log file";
$index::ONUTIL_CREATE_LOGICAL_LOGSLICE = "Create a logical logslice";
$index::ONUTIL_DROP_COGROUP = "Drop a cogroup";
$index::ONUTIL_DROP_DBSLICE = "Drop a dbslice";
$index::ONUTIL_DROP_DBSPACE = "Drop a dbspace";
$index::ONUTIL_DROP_LOGICAL_LOG = "Drop a logical log file";
$index::ONUTIL_DROP_LOGICAL_LOGSLICE = "Drop a logical logslice";
