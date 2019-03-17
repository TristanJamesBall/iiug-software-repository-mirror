# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::user;

$user::ACTIVE_IO_FAIL  	      = "Transaction active during I/O failure";
$user::ADDR            	      = "Address";
$user::ALLOCFRAG       	      = "Allocated Frags";
$user::ATTACHED        	      = "User thread attached to transaction";
$user::BCLEANER        	      = "Btree cleaner thread";
$user::BEGIN_WORK      	      = "Begin work";
$user::BOTH            	      = "Both INFORMIX-STAR coordinator and subordinate";
$user::BUFFER_WAIT     	      = "Waiting on a buffer";
$user::CHECK_WAIT      	      = "Waiting on a checkpoint";
$user::CLASS           	      = "Class";
$user::CLEAN_WAIT      	      = "Waiting on a transaction cleanup (rollback)";
$user::CMD             	      = "Command";
$user::COMMITTED       	      = "Commmitting or committed";
$user::COND_WAIT       	      = "Waiting on a condition";
$user::COND_WAIT_1     	      = "cond wait";
$user::COND_WAIT_2     	      = "cond_wait";
$user::COORD           	      = "INFORMIX-STAR coordinator";
$user::COORDINATOR     	      = "Coordinator";
$user::CURRENT_SQL     	      = "Current SQL";
$user::CURSTK     	      = "Stack";
$user::CUR_STMT_NAME   	      = "Current statement name";
$user::DAEMON          	      = "Daemon thread";
$user::DASH            	      = "&nbsp;";
$user::DATABASE        	      = "Database";
$user::DBSPACE_BACKUP  	      = "Dbspace backup thread";
$user::DESCR           	      = "Description";
$user::FE_VERSION      	      = "FE Version";
$user::FLAG            	      = "Flag";
$user::FLAGS           	      = "Flags";
$user::FLAG_SECTION    	      = "Flag Details (session %s, address %s)";
$user::FRAGS_SECTION 	      = "Fragments";
$user::FREE          	      = "Free";
$user::FREEFRAG      	      = "Free Frags";
$user::FREESIZE      	      = "Free Size";
$user::GLOBAL          	      = "Global transaction";
$user::GLOBALID 	      = "Global ID";
$user::ID    	              = "ID";
$user::HEURISTIC       	      = "Heuristically rolling back or rolled back";
$user::HOSTNAME 	      = "Hostname";
$user::ID       	      = "Session ID";
$user::INDEFINITE_WAIT        = "Indefinite Wait";
$user::NOT_WAITING            = "Not Waiting";
$user::ISAM_ERROR      	      = "ISAM Error";
$user::ISO_LEVEL       	      = "Isolation Level";
$user::KILLING_TITLE  	      = "Killing Session %s. %s";
$user::KILL_SESSION    	      = "Kill Session";
$user::KILL_TXN    	      = "Kill Transaction";
$user::KILL_TITLE  	      = "Kill Session %s";
$user::LOCAL    	      = "Local ID";
$user::LOCKS 	       	      = "Locks";
$user::LOCK_MODE       	      = "Lock Mode";
$user::LOCK_WAIT       	      = "Waiting on lock";
$user::LOG_BEGIN       	      = "Log Begin";
$user::LOG_WAIT        	      = "Waiting on write of logical log buffer";
$user::MEMORY 	       	      = "Memory Pool";
$user::MONITOR         	      = "Special ON-Monitor thread";
$user::MUTEX_WAIT      	      = "Waiting on mutex";
$user::NAME       	      = "Name";
$user::NONE        	      = "None";
$user::NO_DETAILS      	      = "Unable to find detailed information about this session";
$user::NO_FLAGS        	      = "No flags were found.";
$user::NO_FRAGS      	      = "No fragments found for this session";
$user::NO_POOLS      	      = "No pools found for this session";
$user::NO_PROC_INFO    	      = "No information was found about this process";
$user::NO_THREADS 	      = "No threads found for this session";
$user::NO_TXN_INFO    	      = "No transaction detail information was found";
$user::NO_TXNS_FOUND   	      = "No transactions for this thread";
$user::NREADS 	       	      = "Reads";
$user::NWRITES 	       	      = "Writes";
$user::PCLEANER        	      = "Page cleaner thread";
$user::PID      	      = "PID";
$user::POOLS_SECTION 	      = "Memory Pools";
$user::PRIMARY         	      = "Primary thread";
$user::PROC_DETAIL 	      = "Process Details";
$user::READING         	      = "Reading (RSAM call)";
$user::RETRIES         	      = "Retries";
$user::ROLLBACK        	      = "Rolling back or rolled back";
$user::RSTCB      	      = "Address";
$user::SESSION_DETAIL 	      = "Session Detail";
$user::SESSION_SECTION 	      = "Sessions";
$user::SESS_THR_SECT   	      = "Thread Details (session %s)";
$user::SESS_TXN_SECT   	      = "Transaction Detail (session %s)";
$user::SQL             	      = "SQL";
$user::SQL_ERROR       	      = "SQL Error";
$user::STAR_PREP       	      = "Informix-STAR prepared for commmit";
$user::STATEMENT       	      = "Statement";
$user::STATUS     	      = "Status";
$user::STIME           	      = "Start Time";
$user::SUBORD          	      = "INFORMIX-STAR subordinate";
$user::TCB        	      = "TCB";
$user::TERM            	      = "Terminated user thread waiting for cleanup";
$user::THREAD          	      = "Thread Address";
$user::THREADS 	       	      = "Threads";
$user::THREADS  	      = "RSAM Threads";
$user::THREADS_SECTION 	      = "Threads";
$user::THREAD_SECTION  	      = "Thread Details";
$user::TID        	      = "ID";
$user::TIME            	      = "Cumulative Time";
$user::TITLE    	      = "Users";
$user::TOTMEM   	      = "Total Memory";
$user::TOTSIZE       	      = "Total Size";
$user::TOUT 	       	      = "Timeout";
$user::TTY             	      = "TTY";
$user::TTY      	      = "TTY";
$user::TXNS_SECTION    	      = "Transactions";
$user::TXN_SECTION     	      = "Transaction Details";
$user::TXN_WAIT        	      = "Waiting on a transaction";
$user::TYPE 	       	      = "Type";
$user::UID             	      = "User";
$user::UNEXPECTED      	      = "Unexpected flag value";
$user::USED          	      = "Used";
$user::USEMEM   	      = "Used Memory";
$user::USER     	      = "User";
$user::USERTHREAD      	      = "Userthread";
$user::WAIT 	       	      = "Wait";
$user::XAPREP          	      = "Transaction is XA-prepared";
$user::XA_PREP         	      = "Informix-TP/XA prepared for commmit";
$user::XA_SUSP         	      = "INFORMIX-TP/XA suspended transaction";
$user::XA_WAIT         	      = "INFORMIX-TP/XA waiting for rollback";
$user::X_FLAG_SECTION  	      = "Flag Details (address %s)";

# in onstat -g sess sessid output, we need to remove the space here
# so that we can split; then we put it back:
$user::NOT_WAIT_SP = "Not Wait";
$user::NOT_WAIT    = "NotWait";

# Strings to look for that bracket the interesting part of onstat -u
# output--that is, everything after the line that begins with "address" and
# before the line that begins with a space. '^' means 'at beginning of line'.
$user::START_THREAD  = "^address"; 
$user::END_THREAD    = "^ ";       

# Same for onstat -x
$user::START_TXN     = "^address"; 
$user::END_TXN       = "^ ";       

$user::NO_SESSIONS   = "No session information was found.";

$user::LOCKS_HELD_SECTION = "Locks Held";
$user::LOCKS_NEEDED_SECTION = "Locks Needed";
$user::LOCKS_ADDRESS = "Lock Address";
$user::LOCKS_WTLIST = "Waiting Thread";
$user::LOCKS_OWNER = "Owner Thread";
$user::LOCKS_LKLIST = "Next Lock";
$user::LOCKS_TYPE = "Type";
$user::LOCKS_TBLSNUM = "Table Number";
$user::LOCKS_ROWID = "Row ID";
$user::LOCKS_KEYNUM = "Key#/BSiz";

$user::LOCKS_TABLELOCK = "table lock";
$user::LOCKS_PAGELOCK = "page lock";
$user::START_LOCKS = "^address";
$user::END_LOCKS = "^ ";
$user::LOCKS_HELD_NONE = "Not holding any locks.";
$user::LOCKS_NEEDED_NONE = "Not waiting on any locks.";
$user::LOCKS_VIEWALL = "View all locks";

$user::ACTIVE = "Active";
$user::TOTAL  = "Total";
$user::MAXCON = "Max Concurrent";
$user::SUMMARY = "Summary";

# These next three have to match the onstat -u output
# The whole phrase needs to be NN active, NN total, NN maximum concurrent

$user::ACTIVE_ONSTAT = "active,";
$user::TOTAL_ONSTAT  = "total,";
$user::MAXCON_ONSTAT = "maximum concurrent";
