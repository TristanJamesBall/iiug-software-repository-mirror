From: johnl@informix.com (Jonathan Leffler)
Newsgroups: comp.databases.informix
Subject: Re:  ESQL/C: List of databases
Date: 1 Feb 1994 14:28:32 -0500
X-Informix-List-ID: <list.3451>

>Date: Tue, 1 Feb 1994 16:29:37 +0100 (GMT+0100)
>From: "Centr. Instytut Ochrony Pracy" <cinsop@frodo.nask.org.pl>
>Subject: ESQL/C: List of databases
>X-Informix-List-Id: <list.3449>
>
>Hi,
>Is there a way of determinig the names of all created databases
>from within an esql/c program?
>
>Pawel Pietrusinski
>Centralny Instytut Ochrony Pracy
>Warsaw, Poland,
>cinsop@frodo.nask.org.pl

The code below covers your requirements.  It is packaged as a free-standing
program, but won't take long to disembowel into some sort of function you
can use.  Note that this works regardless of which version of ESQL/C you
have -- it includes routines which are occasionally missing from the ESQL/C
libraries but which are needed to make this work.

Yours,
Jonathan Leffler (johnl@informix.com) #include <disclaimer.h>

:	"%W% %E%"
