# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::vp;

# This becomes the "PAGE" part of the title, for the summary page
$vp::TITLE    = "VPs";

$vp::ADD_BUTTON = "Add VPs...";
$vp::ADD_VP = "Add VPs";
$vp::ADD = "Add:";
$vp::ADD_MSG = "Adding VPs";

$vp::REMOVE_BUTTON = "Remove VPs...";
$vp::REMOVE_VP = "Remove VPs";
$vp::REMOVE = "Remove:";
$vp::REMOVE_MSG = "Removing VPs";

$vp::STATISTICS_SECTION = "VP Scheduler Statistics";
$vp::VP = "VP";
$vp::PID = "PID";
$vp::CLASS = "Class";
$vp::SEMAPHORE = "Semaphore Ops";
$vp::BUSY_WAITS = "Busy Waits";
$vp::SPINSWAIT = "Spins/Wait";

$vp::MIGRATION_SECTION = "Thread Migration Statistics";
$vp::STEALAT = "Steal-At";
$vp::STEALSC = "Steal-Sc";
$vp::IDLEAT = "Idle VP-At";
$vp::IDLESC = "Idle VP-Sc";
$vp::QLN    = "Q-ln";
$vp::POLLS  = "Polls";
$vp::INLPOLLS  = "Inl-Polls";
$vp::IDLES  = "Idles";
$vp::IDLESEC = "Idle Sec";

$vp::GLOBAL_SECTION = "MT Global Information";
$vp::SESSIONS = "Sessions";
$vp::THREADS = "Threads";
$vp::VPS = "VPs";
$vp::LONGSPINS = "Longspins";

$vp::PERFORMANCE_SECTION = "Performance";
$vp::SCHEDULER_CALLS = "Scheduler Calls";
$vp::THREAD_SWITCHES = "Thread Switches";
$vp::YIELD0          = "Yield 0";
$vp::YIELDN          = "Yield N";
$vp::YIELDFOREVER    = "Yield Forever";
$vp::TOTAL           = "Total:";
$vp::PERSEC          = "Per Sec:";

$vp::VPCLASSES_SECTION = "VP Classes";
$vp::NUMBER          = "Number";
$vp::USERCPU         = "User CPU";
$vp::SYSTEMCPU       = "System CPU";
$vp::TOTALCPU        = "Total CPU";

$vp::PROCESSORS_SECTION = "VP Processors";
$vp::USER_DEFINED_VPCLASS = "Or User Defined Class";

