Subject: Random number in 4gl
From: marcog@ctonline.it (Marco Greco)
Newsgroups: comp.databases.informix
Date: 19 Nov 1996 06:28:24 -0500

> Does anyone know of a random number generator in 4gl (Informix? (Not using c 
> func call)

	4gl doesn't have a built in random number generator, as you have 
guessed, so your only chance is to write one in c, and call that from within 
4gl. Enclosed find my own.

