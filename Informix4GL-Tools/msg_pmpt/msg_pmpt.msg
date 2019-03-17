Newsgroups: comp.databases.informix
Subject: A message-in-a-box-and-give-the-user-choice 4gl function
From: kerry@kcbbs.gen.nz (Kerry Sainsbury)
Date: Tue, 15 Mar 1994 00:01:40 -0500


                 ----------------------------------------------
                | CHOOSE: Yes  No                              |
                |                                              |
                | message_prompt.4gl is a really handy little  |
                | routine which lets you create cute message   |
                | boxes for your users, without YOU having to  |
                | do very much thinking at all.                |
                |                                              |
                | Try it, you'll like it!                      |
                 ----------------------------------------------


eg: LET l_text = "WARNING:<",
                 "This option will delete all stock records ",
                 "for this warehouse, are you SURE that this ",
                 "is REALLY what you want to do?"
    IF message_prompt(l_text,"Yes,No")="Yes" THEN
       CALL delete_everything()
    END IF

or, for when you just want to tell the user something happened:

    CALL message_prompt("Batch updated successfully!","")

Note that a null second parameter means that nothing is returned.

Enjoy!
Kerry Sainsbury
kerry@kcbbs.gen.nz

BTW: If you have any code that hogs temporary string space
     you can guarantee that this routine will find it!
