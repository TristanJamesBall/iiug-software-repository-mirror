# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;
package msg::summary;

# This becomes the "PAGE" part of the title, for the summary page
$summary::SUMMARY_TITLE    = "Summary";

# First section title on summary page
$summary::SUMMARY_SECTION  = "Summary";

# CPU usage field on summary page
$summary::CPU_FIELD        = "CPU %";

# number of sessions field on summary page
$summary::NUMSESS_FIELD    = "Sessions";

# cache read % field on summary page
$summary::CACHE_R_FIELD    = "Cache Read %";

# cache write % field on summary page
$summary::CACHE_W_FIELD    = "Cache Write %";

# The title of the coserver section
$summary::COSERVER_SECTION = "Coserver Status";

# The title of the message log section
$summary::MESSAGE_LOG_SECTION = "Recent Message Log Entries (onstat -m)";

# The title of the message log section
$summary::MESSAGE_LOG_SECTION_2 = "Recent Message Log Entries";

# "Coserver"
$summary::COSERVER         = "Coserver";

# "Time"
$summary::TIME             = "Time";

# "Message"
$summary::MESSAGE          = "Message";

# "Node"
$summary::NODE             = "Node";

# "Mode"
$summary::MODE             = "Mode";

# Error messages; note that $! is sprintfd into the %s location

$summary::CANT_OPEN_XCTL    = "Unable to open xctl: %s";

$summary::WRONG_MODE        = "Summary information is not available in this server mode.";

