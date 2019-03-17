# Copyright (C) 1999 Informix Software, Inc. All rights reserved.

use strict;

package msg::UI;

# This DTD is included with every page. We just externalize here for
# flexibility
$UI::DTD              = '-//IETF//DTD HTML//EN';

# This is the charset pages are delivered in. Every string in this file
# had better be in this charset!
$UI::CHARSET          = "iso-8859-1";

# A non-breaking space, often needed in HTML!
$UI::NBSP             = "&nbsp;";
$UI::PERCENTAGE       = "%d%%";

# Common words
$UI::YES              = "Yes";
$UI::NO               = "No";

1;
