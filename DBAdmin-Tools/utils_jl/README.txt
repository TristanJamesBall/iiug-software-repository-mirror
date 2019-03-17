Subject: parsing oncheck output
From: johnl@informix.com (Jonathan Leffler)
Date: Tue, 17 Jun 1997 11:26:30 -0700


>I've written a short script to run all of the consistency checks
>recommended in chapter 31 of the Administrator's Guide:
>
>[...script deleted...]

(I'd say in the interests of brevity if it weren't for the volume of this message:-)

>What I'd like to do is run it from crontab and have it mail its output
>to a few people.  But, oncheck is really verbose!  I'd like it to send
>mail only if there's an actual problem that someone needs to worry
>about.  It would be trivial for me to change those backtick calls into
>opens of pipes, and have perl parse the output to figure out if it's
>worth mailing out.  Unfortunately, I have no clue what to look for.
>There doesn't seem to be any regular format for what oncheck spews
>out, nor is the format of its messages and error indications
>documented anywhere that I can find.
>
>One possible rule might be:
>  Look for the word "error".  Starting with the line that has the word
>"error", continue until you reach a blank line.  That block of text is
>the entire error message for an actual problem.
>
>If that were true, I could write my script accordingly.  It seems like
>a plausible rule to me, based on what I've seen of oncheck output so
>far, but without documentation I just don't *know*.  I don't want to
>make a guess that will end up suppressing actual error messages that
>we need to see, leading to a false sense of confidence.  But I also
>don't want to mail out the entire output every day, because people
>will stop reading it.
>
>Can anyone help?

Well, I've not tested this code on databases later than about 5.01, but
this is an Informix Administration package I put together a few years ago.
Don't let the recent dates on the changes fool you; it is rather
long-toothed code.  It includes ixcheck (a shell script to run oncheck,
pretty much as you asked), with a set of sed filters ixcheck-cX where the X
is one of the oncheck options.  You will probably need to adjust the
filters -- let me know about the changes.  It is designed to be run by
cron; there is an outgoing mail filter which only send non-empty emails.
There are also the startup scripts which I use to run ODS and IUS on my
machine at boot time, and which take ODS and IUS down when the machine is
shutdown gracefully (as opposed to disgracefully just switching it off:-)
And there are the current versions of the scripts I use to copy parts of
Informix installations around.

Yours,
Jonathan Leffler (johnl@informix.com) #include <disclaimer.h>

