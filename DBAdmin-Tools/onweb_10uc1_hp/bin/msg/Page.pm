# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;

package msg::Page;

$Page::MENU_LABEL       = "Go To";

# This is the menu
$Page::MENU             = <<EOF;
Check=check.pl
Command=command.pl
Configuration=config.pl
Logs=log.pl
Memory=shm.pl
Message&nbsp;Log=report.pl
Mode=mode.pl
Onbar=onbar.pl
Performance=status.pl
SQL=sql.pl
Storage=storage.pl
Summary=summary.pl
Users=user.pl
VPs=vp.pl
IEDS=xps.pl
Index&nbsp;by&nbsp;Utility=index.pl
Custom=custom.pl
EOF

# This is the hash of submenu options
$Page::SUBMENUITEMS          = <<EOF;
check.pl=Catalogs:catalogs,Data:data,Indexes:indexes,Info:info,Logs:logs,Reserved:reserved,Spaces:space
command.pl=
config.pl=DSS:ds,Effective:effect,infos:infos,ONCONFIG:onconfig,SQLHOSTS:sqlhosts,Replication:replication,Datablades:datablades
log.pl=Logical:logical,Physical:physical
mode.pl=
onbar.pl=Activity:activity,Backup:backup,Restore:restore,Verify:verify,Messages:log,Script:script,ISM:ism
report.pl=
shm.pl=Segments:segments,Pools:pools,Resident:res,Non-Resident:nonres,Dictionary:dict
sql.pl=Query:query,Schema:schema
status.pl=AIO:aio,Buffers:buffers,Cache:cache,Locks:locks,MGM:mgm,Mutexes:mux,Network:net,Partitions:partitions,Profile:profile,Tablespaces:tblspaces,Threads:threads,Coserver:xps
storage.pl=Spaces:spaces,Extspaces:extspaces,Chunks:chunks,Dataskip:dataskip
summary.pl=
user.pl=Sessions:sessions,Threads:threads,Transactions:txns
vp.pl=Global:global,Scheduler:sched
xps.pl=Coservers:coservers,Cogroups:cogroups,Dbslices:dbslices,Logslices:logslices,Logstreams:logstreams,Queries:resources,Sessions:sessions
index.pl=dbaccess:dbaccess,dbschema:dbschema,onbar:onbar,oncheck:oncheck,ondblog:ondblog,oninit:oninit,onmode:onmode,onparams:onparams,onspaces:onspaces,onstat:onstat,onstat&nbsp;-g:onstatg,onutil:onutil
EOF

# Bottom of page buttons

$Page::RETURN_TARGET = "Manage another server";
$Page::HELP_TARGET   = "View Help";
$Page::EXIT_HELP_TARGET  = "Exit Help";
$Page::AOL_TARGET    = "Answers OnLine";
$Page::IDN_TARGET    = "Developer Network";
$Page::IFMX_TARGET   = "Informix";

$Page::RETURN_HREF   = "http:/onweb/bin/allservers.pl";
$Page::AOL_HREF      = "http://www.informix.com/answers";
$Page::IDN_HREF      = "http://www.informix.com/idn";
$Page::IFMX_HREF     = "http://www.informix.com";
$Page::REFRESH       = "See results.";

# Connection checking
$Page::NO_SQL_CONN   = "This feature is not available unless the server is in On-Line mode.";
$Page::NO_SHM_CONN   = "This feature is not available while the server is in Off-Line mode, or in a transient mode.";

$Page::CMD_OUTPUT    = "Command Output";

$Page::YES           = "Yes";

$Page::NO_DEF_MSG    = "There was no output.";
$Page::CONFIRM       = "Confirmation Required";
$Page::NO_BACKUP     = "Unable to make backup copy of file: %s";
$Page::CANT_OPEN_FILE	= "Can't open file %s: %s";

$Page::REPLICATE     = "Replicate file on all coservers";

$Page::MUST_BE_DBA   = "You must be logged on as the user 'informix' to use this function.";

$Page::PERMISSIONS    = "Permission Problem";

$Page::WRONG_VERSION  = "This feature is not available for this server version.";
$Page::WRONG_PLATFORM = "This feature is not available for this server platform.";
$Page::WRONG_MODE     = "The server must be in %s mode.";

$Page::SWITCH_CSVR         = "Switch To Coserver:";
$Page::SWITCH              = "Switch";
$Page::REFRESH_SEC         = "Refresh (sec):";
$Page::REFRESH_BUTTON      = "Refresh";
$Page::STOP_REFRESH_BUTTON = "Stop Refreshing";
$Page::REFRESH_INTERVAL    = "Refreshing every %s sec(s)";

$Page::OUTPUT_REFRESH_WARNING = "CAUTION: The command has completed. Refreshing this page will cause the command to be re-executed against the server.";

1;
