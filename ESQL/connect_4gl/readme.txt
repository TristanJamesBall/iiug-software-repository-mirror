Newsgroups: comp.databases.informix
Subject: Connect support in 4GL??

From: jvemo@cyberspace.com (Jon C. Vemo)
Date: 7 Jul 1995 13:23:07 -0400

I have a logging database and a non-logging database. I want to be able to 
access data on one, from the other, with 4GL. Because of the differences in 
logging, I seem to be forced into using the "connect" feature of OnLine 7.1.

However according to TFM, the "connect" statement appears to only be 
supported with the embedded language products, and dbaccess. Can anyone 
confirm or deny, that the current version of 4GL (6.01) does not support 
"connect"?? Will there be a version of 4GL that supports "connect"?? and when??



From: johnl@informix.com (Jonathan Leffler)
Date: 7 Jul 1995 15:43:05 -0400

There is no direct support for CONNECT, DISCONNECT or SET CONNECTION in
version 6.0x I4GL, nor are there any plans for it to be supported.
However, one of the components of the I4GL compilation system is the 6.0x
ESQL/C compiler, and it does understand CONNECT et al, and therefore you
can write I4GL-callable ESQL/C functions to handle the connections for you.
You can compile these with the c4gl script and build them into a general
purpose library and link them into programs as required.

Note that the CONNECT, DISCONNECT and SET CONNECTION statements are not
preparable, so the normal ruse of doing PREPARE and EXECUTE will not work.

Also note that CONNECT et al were introduced in Version 6.00 and are
therefore available in all later versions too.



From: johnl@informix.com (Jonathan Leffler)
Date: 7 Jul 1995 18:18:04 -0400

Here is a set of I4GL callable ESQL/C code for handling CONNECT, etc.  It
has been tested and seems to work -- but the connect_dbase_by_name_user()
or connect_dbase_by_name_user_wct() routines both failed consistently with
error -952, which I think simply means that some portion of my machine
setup is wrong, rather than the code is not working.  There is the sample
piece of I4GL code included, though I've changed the login name and
password embedded in the code.  I haven't provided code for building this
into a custom p-code runner.  Note that the SET CONNECTION 'db-environment'
operation is not supported by this code because I couldn't get it to work.

Read the README file for version information, etc.

This has been needed for a while, which is why I did it...

Yours,
Jonathan Leffler (johnl@informix.com) #include <disclaimer.h>

:	"@(#)shar.sh	1.9"
