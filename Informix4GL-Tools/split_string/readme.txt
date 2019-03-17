Newsgroups: comp.databases.informix
Subject: Splitting string on blanks in 4GL


From: shj@dknet.dk (Stig Jacobsen)
Date: 14 Aug 1995 17:12:48 GMT

Howdy,

I have a bunch of strings which looks like "500 328 729", that
I'd like to seperate by whitespace and store into integer
variables - basically like:

   define str char(100)
   define counts array[3] of integer

   select value from table into str
   let counts = split(str, ...)

.. after which counts[1] equals 500, counts[2] is 328, etc.

What is the best way to do this?

I thought of unloading str to an ascii file, using run to call
a shell script or somesuch which would massage the unload file
and produce a load file, which is the loaded into a suitable
table created on the fly. Pretty horrible thought, yes? I haven't
tried it yet, but I expect it to be a lot slower than my users
would appreciate.

Any input is welcomed.

I'm running INFORMIX-4GL Version 4.11.UC2 on Solaris 2.3.
--
Stig Jacobsen / shj@dknet.dk		           http://www.dknet.dk/~shj


From: Nils.Myklebust@CCMAIL.telemax.no
Date: 14 Aug 1995 14:28:03 -0400

I know of no way the above syntax can work in 4GL, but why not simply:
      let counts[1] = str[1,3]
      let counts[2] = str[5,7]
      let counts[3] = str[9,11]
if your input data is as well formed as you indicate.

If not a for loop will do it with variables for str[p_start,p_end]
possibly with a whenever any error continue and test on status
or perhaps better, tests inside the for loop on every character
in str.
If you don't have millions of rows with these data even the for
loop approach should be reasonably fast.

Nils.Myklebust@ccmail.telemax.no
NM-data, Dalsbergstien 7, N-0170 Oslo, Norway
My opinions are those of my company


From: perryd@fourgen.com (Perry Dillard)
Date: 14 Aug 1995 17:03:03 -0400

I must warn you that the Informix substring manipulation is
_exteremely_ expensive in the compiled version.  I'd think
about writing a routine in C to split your data.

-perryd (Guru)

====================================================================
= Perry Dillard - CASE Tools Development Team Leader               =
= FourGen Software, Inc.                                           =
= FourGen Building                                                 =
= 115 NE 100th Street                                              =
= Seattle, W.A.  98125-8098                                        =
=                                                                  =
= e-mail: perryd@fourgen.com                                       =
====================================================================


From: steinar@balder.no (Steinar O. Cook)
Date: 14 Aug 1995 17:28:04 -0400

An even better idea would be to use strtok(3c):

1) Write a C function called c_strtok() which basically is only an
   interface to the strtok(3C) call.

2) Now you can do like this:
	
	LET i=1
	WHILE TRUE
		LET array[i] = c_strtok(str)
		IF (array[i] IS NULL) THEN
			EXIT WHILE
		END IF
		LET i = i + 1
		IF (i > max_no_of_elements) THEN
			MESSAGE "Too many numbers ...."
			EXIT WHILE
		END IF
	END WHILE

--
Steinar Overbeck Cook
Balder Programvare AS


From: Nils.Myklebust@CCMAIL.telemax.no
Date: 15 Aug 1995 11:10:26 -0400

A good point, but we use it a lot without any performance problems.
Even things that are "expensive" is often masked completely by
database access.

Most of the time we find 4GL programs easier to write than
C code. Also we want as little C code as possible to avoide problems
should we decide to use RDS. For future compiler technologies from
Informix we do however see it as important that they optimise better
so these problems disappear. I you look at the C-code generated it
can't be fast doing anything.

An example of something that is too expensive is if you use a lot
of sum/group sum in a report. You may see runtimes where these
calculations take most of the time to finish the program.

Nils.Myklebust@ccmail.telemax.no
NM-data, Dalsbergstien 7, N-0170 Oslo, Norway
My opinions are those of my company


From: jparker@hpbs3645.boi.hp.com (Jack Parker)
Date: 15 Aug 1995 19:40:02 -0400

This is an obvious candidate for a 'c' function.  Does one such exist already?
Anyone want to write one?  I'm too busy and my 'c' code stinks, but will do it
if there are no other takers.  I can think of two approachs at the moment,

1 - chop up the entire string and then worry about popping off the stack
upon return to 4gl.

2 - split on the first delimiter and return the first and remainder field,
the caller then calls as many times as necessary.

cheers
j.
_____________________________________________________________________________
Jack Parker - Hewlett Packard, BSMC Boise, Idaho, USA
jparker@hpbs3645.boi.hp.com 
_____________________________________________________________________________

        	Discover America, get lost on a rally.
_____________________________________________________________________________
   Any opinions expressed herein are my own and not those of my employers.
_____________________________________________________________________________


From: marco greco <mar.greco@agora.stm.it>
Date: 16 Aug 1995 09:54:09 GMT


