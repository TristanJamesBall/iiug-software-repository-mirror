From: aburt@mnemosyne.cs.du.edu (Andrew Burt)
Message-Id: <1993Dec14.162903.6448@mnemosyne.cs.du.edu>
Subject: Simple Editor, utils
Date: Tue, 14 Dec 93 16:29:03 GMT
Reply-To: aburt@mnemosyne.cs.du.edu (Andrew Burt)
Organization: University of Denver, Dept. of Math & Comp. Sci.
X-Informix-List-Id: <news.5099>

After various delays and fits of code cleanup, here is the simple editor
I mentioned and had various requests to post.  Alas, wordwrap was not as
trivial to add as I expected; it *could* be done, but I don't have the
time to work on it (our users aren't computer literate enough to even know
they're missing wordwrap).  Someday when I have nothing better to do I'll
tinker with it again (i.e., don't hold your breath).

Anyway, here it is.  I've tossed in a bunch of utility functions mainly
because it was easier to document them briefly than to weed out which ones
aren't used, etc. :-)

I highly suggest you test it a bit before placing into production.  I may
well have broken something as I cleaned up.  (Not to destroy all your
confidence, it did build & run from this shar on our system.)

---- Cut Here and unpack ----
